extends Control

signal closed()
signal open_build_requested()
signal state_changed()

const Data = preload("res://ui/lingli_data.gd")
const Widgets = preload("res://ui/lingli_widgets.gd")

var state_ref: Dictionary = {}
var _history: Array = []
var _sound_player: AudioStreamPlayer
var _undo_cb: Callable = Callable()
var _toast_timer: float = 0.0
var _shake_timer: float = 0.0
var _gallery_mode: String = "badges"

var _backdrop: Widgets.ForestBackdrop
var _tab_el: Button
var _tab_sc: Button
var _theme_btn: Button
var _sound_btn: Button
var _avatar: Widgets.XiaoheiAvatar
var _status_bars: Dictionary = {}
var _status_vals: Dictionary = {}
var _chart_caption: Label
var _chart: Widgets.LingliChartCanvas
var _chart_hint: Label
var _detail_cat: Label
var _detail_idx: Label
var _detail_mini_bg: Panel
var _detail_mini_tex: TextureRect
var _detail_name: Label
var _detail_sub: Label
var _detail_desc: Label
var _intensity_val: Label
var _intensity_slider: HSlider
var _slots_box: HBoxContainer
var _locked_slot_btn: Button
var _page_num: Label
var _page_title: Label
var _quick_title_lbl: Label
var _quick_hint_lbl: Label
var _demo_note_lbl: Label
var _toast_panel: PanelContainer
var _toast_lbl: Label
var _toast_undo_btn: Button
var _sub_overlay: Control
var _sub_title: Label
var _sub_kicker: Label
var _sub_body: VBoxContainer

func _init() -> void:
	visible = false
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP

func setup(state: Dictionary, sfx_player: AudioStreamPlayer) -> void:
	state_ref = state
	_sound_player = sfx_player
	_build_ui()
	_refresh_all(false)

func _play_sfx(kind: String) -> void:
	if bool(state_ref.get("sound", false)) and _sound_player != null:
		Data.play_chime(_sound_player, kind)

func open_panel() -> void:
	visible = true
	_refresh_all(true)

func close_panel() -> void:
	_close_sub_modal()
	visible = false
	closed.emit()

func handle_key(ev: InputEventKey) -> bool:
	if not visible:
		return false
	if ev.keycode == KEY_ESCAPE:
		if _sub_overlay.visible:
			_close_sub_modal()
		else:
			_go_back()
		return true
	if _sub_overlay.visible:
		return false
	if ev.keycode == KEY_1:
		set_mode("elements")
		return true
	if ev.keycode == KEY_2:
		set_mode("schools")
		return true
	if ev.keycode == KEY_R:
		trigger_resonance()
		return true
	if ev.keycode == KEY_RIGHT or ev.keycode == KEY_DOWN:
		_step_selected(1)
		return true
	if ev.keycode == KEY_LEFT or ev.keycode == KEY_UP:
		_step_selected(-1)
		return true
	return false

func _cur_id() -> String:
	var m := String(state_ref.get("mode", "elements"))
	return String(state_ref.selected.get(m, "metal" if m == "elements" else "spirit"))

func _remember() -> void:
	_history.append({
		"mode": String(state_ref.mode),
		"selected": (state_ref.selected as Dictionary).duplicate(true),
	})
	if _history.size() > 30:
		_history.pop_front()

func set_mode(new_mode: String, notify: bool = true) -> void:
	if not (new_mode in ["elements", "schools"]):
		return
	if String(state_ref.mode) != new_mode:
		_remember()
		state_ref.mode = new_mode
		Data.save_state(state_ref)
		_refresh_all(true)
	if notify:
		show_toast("已打开五行图谱" if new_mode == "elements" else "已打开六系图谱")
	_play_sfx("tap")
	state_changed.emit()

func select_rune(rid: String, notify: bool = true) -> void:
	if not Data.RUNE_DATA.has(rid):
		return
	var m := "elements" if Data.ELEMENTS_ORDER.has(rid) else "schools"
	if String(state_ref.mode) != m or _cur_id() != rid:
		_remember()
		state_ref.mode = m
		state_ref.selected[m] = rid
		Data.save_state(state_ref)
		_refresh_all(true)
	else:
		_chart.set_state(m, rid, state_ref.values, true)
	if notify:
		show_toast("已选中「%s」 · 试着调整强度或触发共鸣" % String(Data.RUNE_DATA[rid].name))
	_play_sfx("tap")
	state_changed.emit()

func _step_selected(dir: int) -> void:
	var ids: Array = Data.ELEMENTS_ORDER if state_ref.mode == "elements" else Data.SCHOOLS_ORDER
	var idx := maxi(0, ids.find(_cur_id()))
	idx = (idx + dir + ids.size()) % ids.size()
	select_rune(String(ids[idx]), false)
	show_toast("已选择 %s" % String(Data.RUNE_DATA[String(ids[idx])].name))

func trigger_resonance() -> void:
	var rid := _cur_id()
	var rname := String(Data.RUNE_DATA[rid].name)
	if int(state_ref.values[rid]) <= 0:
		show_toast("先调高一点预览强度吧")
		_play_sfx("error")
		return
	if int(state_ref.status.spirit) < 8:
		show_toast("灵力不足，休息一下再试吧")
		_play_sfx("error")
		_open_status_modal()
		return
	state_ref.status.spirit = maxi(0, int(state_ref.status.spirit) - 8)
	state_ref.resonances = int(state_ref.resonances) + 1
	Data.save_state(state_ref)
	_update_status()
	_chart.trigger_resonance()
	_chart_hint.text = "%s的灵力正在回应你" % rname
	show_toast("%s · 共鸣成功，灵力 −8" % rname)
	_play_sfx("resonate")
	state_changed.emit()

func rest_all() -> void:
	var old_st: Dictionary = (state_ref.status as Dictionary).duplicate(true)
	state_ref.status = {"health": 100, "spirit": 100, "stamina": 100}
	Data.save_state(state_ref)
	_update_status()
	_close_sub_modal()
	show_toast("休息好了，生命、灵力和体力已恢复", func():
		state_ref.status = old_st
		Data.save_state(state_ref)
		_update_status()
		state_changed.emit()
	)
	_play_sfx("resonate")
	state_changed.emit()

func _go_back() -> void:
	if not _history.is_empty():
		var prev: Dictionary = _history.pop_back()
		state_ref.mode = String(prev.mode)
		state_ref.selected = (prev.selected as Dictionary).duplicate(true)
		Data.save_state(state_ref)
		_refresh_all(true)
		show_toast("已返回上一步")
		_play_sfx("tap")
		state_changed.emit()
	else:
		close_panel()

func show_toast(msg: String, undo_cb: Callable = Callable()) -> void:
	_toast_lbl.text = msg
	_undo_cb = undo_cb
	_toast_undo_btn.visible = undo_cb.is_valid()
	_toast_panel.visible = true
	_toast_timer = 5.5 if undo_cb.is_valid() else 2.8

func _process(dt: float) -> void:
	if _toast_timer > 0.0:
		_toast_timer -= dt
		if _toast_timer <= 0.0:
			_toast_panel.visible = false
	if _shake_timer > 0.0 and _locked_slot_btn != null:
		_shake_timer -= dt
		_locked_slot_btn.position.x = sin(_shake_timer * 48.0) * 5.0 if _shake_timer > 0.0 else 0.0

func _build_ui() -> void:
	_backdrop = Widgets.ForestBackdrop.new()
	_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_backdrop)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 42)
	margin.add_theme_constant_override("margin_right", 42)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_bottom", 14)
	add_child(margin)

	var root_v := VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 10)
	margin.add_child(root_v)

	# --- Top bar ---
	var top := HBoxContainer.new()
	top.custom_minimum_size = Vector2(0, 56)
	top.add_theme_constant_override("separation", 16)
	root_v.add_child(top)

	var brand_p := PanelContainer.new()
	brand_p.add_theme_stylebox_override("panel", Data.make_panel_box(Color(0.96, 0.95, 0.87, 0.82), Color(0.39, 0.46, 0.32, 0.25), 1, 10, 0, Color.TRANSPARENT, 12, 6))
	top.add_child(brand_p)
	var brand_h := HBoxContainer.new()
	brand_h.add_theme_constant_override("separation", 10)
	brand_p.add_child(brand_h)
	var door := TextureRect.new()
	door.texture = Data.get_tex("res://ui/assets/dark/spirit.png")
	door.custom_minimum_size = Vector2(28, 28)
	door.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	door.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	brand_h.add_child(door)
	var bv := VBoxContainer.new()
	bv.add_theme_constant_override("separation", 0)
	brand_h.add_child(bv)
	var b1 := Label.new()
	b1.text = "众生之门"
	Data.style_label(b1, 17, Data.INK, 600)
	bv.add_child(b1)
	var b2 := Label.new()
	b2.text = "灵 力 图 谱"
	Data.style_label(b2, 10, Data.MUTED, 400)
	bv.add_child(b2)

	var sp_l := Control.new()
	sp_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(sp_l)

	var tabs_wrap := PanelContainer.new()
	tabs_wrap.add_theme_stylebox_override("panel", Data.make_panel_box(Color(0.96, 0.95, 0.87, 0.84), Color(0.48, 0.53, 0.40, 0.52), 2, 13, 3, Color(0.34, 0.40, 0.27, 0.14), 5, 5))
	top.add_child(tabs_wrap)
	var tabs_h := HBoxContainer.new()
	tabs_h.add_theme_constant_override("separation", 6)
	tabs_wrap.add_child(tabs_h)
	_tab_el = Button.new()
	_tab_el.text = "五行图谱  [1]"
	_tab_el.custom_minimum_size = Vector2(146, 38)
	Data.style_button_font(_tab_el, 14, 500)
	_tab_el.pressed.connect(func(): set_mode("elements"))
	tabs_h.add_child(_tab_el)
	_tab_sc = Button.new()
	_tab_sc.text = "六系图谱  [2]"
	_tab_sc.custom_minimum_size = Vector2(146, 38)
	Data.style_button_font(_tab_sc, 14, 500)
	_tab_sc.pressed.connect(func(): set_mode("schools"))
	tabs_h.add_child(_tab_sc)

	var sp_r := Control.new()
	sp_r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(sp_r)

	var util_h := HBoxContainer.new()
	util_h.add_theme_constant_override("separation", 8)
	top.add_child(util_h)
	_theme_btn = Button.new()
	_theme_btn.custom_minimum_size = Vector2(78, 36)
	Data.style_button_font(_theme_btn, 12, 500)
	Data.apply_button_style(_theme_btn, Color(0.96, 0.95, 0.87, 0.9), Data.PAPER, Data.CREAM, Color(0.39, 0.46, 0.32, 0.55), Data.INK, 8, 2, 1, 12, 6)
	_theme_btn.pressed.connect(func():
		var order := ["forest", "live", "white"]
		var cur := order.find(String(state_ref.get("theme", "forest")))
		state_ref.theme = String(order[(cur + 1) % order.size()])
		Data.save_state(state_ref)
		_refresh_theme()
		var names := {"forest": "回到林间，继续感受灵力", "live": "已切换实景 · 透视青岚大世界", "white": "已切换白底 · 图标底块与轮廓清晰"}
		show_toast(String(names[state_ref.theme]))
		_play_sfx("tap")
		state_changed.emit()
	)
	util_h.add_child(_theme_btn)
	_sound_btn = Button.new()
	_sound_btn.custom_minimum_size = Vector2(44, 36)
	Data.style_button_font(_sound_btn, 13, 500)
	_sound_btn.pressed.connect(func():
		state_ref.sound = not bool(state_ref.get("sound", false))
		Data.save_state(state_ref)
		_refresh_theme()
		show_toast("轻触音效已开启" if state_ref.sound else "音效已关闭")
		_play_sfx("tap")
	)
	util_h.add_child(_sound_btn)
	var help_btn := Button.new()
	help_btn.text = "?"
	help_btn.custom_minimum_size = Vector2(36, 36)
	Data.style_button_font(help_btn, 15, 600)
	Data.apply_button_style(help_btn, Color(0.96, 0.95, 0.87, 0.9), Data.PAPER, Data.CREAM, Color(0.39, 0.46, 0.32, 0.55), Data.INK, 8, 2, 1, 0, 0)
	help_btn.pressed.connect(func():
		_play_sfx("tap")
		_open_help_modal()
	)
	util_h.add_child(help_btn)
	var close_btn := Button.new()
	close_btn.text = "×"
	close_btn.custom_minimum_size = Vector2(36, 36)
	Data.style_button_font(close_btn, 18, 600)
	Data.apply_button_style(close_btn, Data.CREAM, Color("#dce2c4"), Color("#cdd6b1"), Data.LINE, Data.INK, 8, 2, 1, 0, 0)
	close_btn.pressed.connect(func():
		_play_sfx("tap")
		close_panel()
	)
	util_h.add_child(close_btn)

	# --- Workspace 3-column body ---
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 22)
	root_v.add_child(body)

	# Left column: Traveler card
	var left_p := PanelContainer.new()
	left_p.custom_minimum_size = Vector2(236, 0)
	left_p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	left_p.add_theme_stylebox_override("panel", Data.make_panel_box(Color(0.96, 0.95, 0.87, 0.78), Color(0.41, 0.48, 0.32, 0.38), 1, 14, 3, Color(0.20, 0.30, 0.24, 0.10), 16, 16))
	body.add_child(left_p)
	var left_v := VBoxContainer.new()
	left_v.add_theme_constant_override("separation", 8)
	left_p.add_child(left_v)

	var lh := HBoxContainer.new()
	left_v.add_child(lh)
	var ey := Label.new()
	ey.text = "行旅手记"
	ey.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	Data.style_label(ey, 12, Data.MUTED, 500)
	lh.add_child(ey)
	var star := Label.new()
	star.text = "✧"
	Data.style_label(star, 15, Data.MUTED, 400)
	lh.add_child(star)
	var lline := ColorRect.new()
	lline.color = Color(0.38, 0.48, 0.30, 0.28)
	lline.custom_minimum_size = Vector2(0, 1)
	left_v.add_child(lline)

	_avatar = Widgets.XiaoheiAvatar.new()
	_avatar.custom_minimum_size = Vector2(180, 142)
	_avatar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_avatar.poked.connect(func(_msg: String): _play_sfx("tap"))
	left_v.add_child(_avatar)

	var name_h := HBoxContainer.new()
	left_v.add_child(name_h)
	var nm := Label.new()
	nm.text = "小黑"
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	Data.style_label(nm, 26, Data.INK, 600)
	name_h.add_child(nm)
	var sp_tag := Label.new()
	sp_tag.text = "黑猫妖精"
	sp_tag.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	Data.style_label(sp_tag, 12, Data.MUTED, 400)
	name_h.add_child(sp_tag)

	var tags_h := HBoxContainer.new()
	tags_h.add_theme_constant_override("separation", 6)
	left_v.add_child(tags_h)
	for tg in [["御灵 · 金", "metal"], ["空间 · 传送", "space"]]:
		var tb := Button.new()
		tb.text = String(tg[0])
		var tid := String(tg[1])
		Data.style_button_font(tb, 11, 500)
		Data.apply_button_style(tb, Color(0.94, 0.94, 0.86, 0.86), Data.PAPER, Data.CREAM, Color("#80936a"), Data.INK, 5, 0, 1, 8, 3)
		tb.pressed.connect(func(): select_rune(tid))
		tags_h.add_child(tb)

	# 3 clickable status rows
	for sinfo in [["health", "生命", Data.BAR_HP], ["spirit", "灵力", Data.BAR_SP], ["stamina", "体力", Data.BAR_ST]]:
		var sid := String(sinfo[0])
		var sb := Button.new()
		sb.flat = true
		sb.focus_mode = Control.FOCUS_ALL
		sb.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		sb.custom_minimum_size = Vector2(0, 26)
		sb.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		sb.add_theme_stylebox_override("hover", Data.make_panel_box(Color(0.96, 0.95, 0.86, 0.65), Color.TRANSPARENT, 0, 5, 0, Color.TRANSPARENT, 4, 2))
		sb.pressed.connect(func():
			_play_sfx("tap")
			_open_status_modal()
		)
		left_v.add_child(sb)
		var sh := HBoxContainer.new()
		sh.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		sh.add_theme_constant_override("separation", 8)
		sh.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sb.add_child(sh)
		var sl := Label.new()
		sl.text = String(sinfo[1])
		sl.custom_minimum_size = Vector2(28, 0)
		sl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		Data.style_label(sl, 12, Data.INK, 400)
		sh.add_child(sl)
		var meter := Widgets.SlantedMeter.new()
		meter.bar_color = sinfo[2]
		meter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		meter.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		meter.custom_minimum_size = Vector2(88, 10)
		sh.add_child(meter)
		var sv := Label.new()
		sv.custom_minimum_size = Vector2(26, 0)
		sv.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		sv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		Data.style_label(sv, 12, Data.INK, 500)
		sh.add_child(sv)
		_status_bars[sid] = meter
		_status_vals[sid] = sv

	var note_l := Label.new()
	note_l.text = "慢慢来，\n感受灵力的流动。"
	Data.style_label(note_l, 12, Data.MUTED, 400)
	left_v.add_child(note_l)

	var rest_btn := Button.new()
	rest_btn.text = "休息一下                      ↗"
	rest_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	Data.style_button_font(rest_btn, 12, 500)
	Data.apply_button_style(rest_btn, Color.TRANSPARENT, Color(0.96, 0.95, 0.87, 0.72), Data.CREAM, Color(0.45, 0.53, 0.36, 0.35), Data.INK, 6, 0, 1, 8, 6)
	rest_btn.pressed.connect(rest_all)
	left_v.add_child(rest_btn)

	var build_btn := Button.new()
	build_btn.text = "修行分配                      ＋"
	build_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	Data.style_button_font(build_btn, 13, 500)
	Data.apply_button_style(build_btn, Color(0.96, 0.95, 0.87, 0.92), Color("#e2e9c9"), Color("#d2ddb5"), Data.LINE, Data.INK, 8, 2, 1, 10, 8)
	build_btn.pressed.connect(func():
		_play_sfx("tap")
		open_build_requested.emit()
	)
	left_v.add_child(build_btn)

	# Center column: Chart
	var mid_v := VBoxContainer.new()
	mid_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid_v.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mid_v.alignment = BoxContainer.ALIGNMENT_CENTER
	mid_v.add_theme_constant_override("separation", 4)
	body.add_child(mid_v)

	_chart_caption = Label.new()
	_chart_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Data.style_label(_chart_caption, 12, Data.INK, 500)
	mid_v.add_child(_chart_caption)

	_chart = Widgets.LingliChartCanvas.new()
	_chart.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_chart.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_chart.custom_minimum_size = Vector2(420, 420)
	_chart.rune_selected.connect(func(rid: String): select_rune(rid))
	_chart.core_clicked.connect(trigger_resonance)
	mid_v.add_child(_chart)

	_chart_hint = Label.new()
	_chart_hint.text = "·  点选图标，查看对应的灵力设定    [R] 共鸣"
	_chart_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Data.style_label(_chart_hint, 12, Data.INK, 400)
	mid_v.add_child(_chart_hint)

	# Right column: Details card + Quick slots
	var right_v := VBoxContainer.new()
	right_v.custom_minimum_size = Vector2(278, 0)
	right_v.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	right_v.add_theme_constant_override("separation", 12)
	body.add_child(right_v)

	var detail_p := PanelContainer.new()
	detail_p.add_theme_stylebox_override("panel", Data.make_panel_box(Color(0.96, 0.95, 0.87, 0.88), Color(0.41, 0.48, 0.32, 0.56), 2, 14, 5, Color(0.41, 0.32, 0.22, 0.14), 20, 18))
	right_v.add_child(detail_p)
	var dv := VBoxContainer.new()
	dv.add_theme_constant_override("separation", 10)
	detail_p.add_child(dv)

	var ov := HBoxContainer.new()
	dv.add_child(ov)
	_detail_cat = Label.new()
	_detail_cat.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	Data.style_label(_detail_cat, 11, Data.MUTED, 400)
	ov.add_child(_detail_cat)
	_detail_idx = Label.new()
	Data.style_label(_detail_idx, 11, Data.MUTED, 400)
	ov.add_child(_detail_idx)
	var dl1 := ColorRect.new()
	dl1.color = Color(0.61, 0.67, 0.49, 0.55)
	dl1.custom_minimum_size = Vector2(0, 1)
	dv.add_child(dl1)

	var dt_h := HBoxContainer.new()
	dt_h.add_theme_constant_override("separation", 12)
	dv.add_child(dt_h)
	_detail_mini_bg = Panel.new()
	_detail_mini_bg.custom_minimum_size = Vector2(46, 46)
	dt_h.add_child(_detail_mini_bg)
	_detail_mini_tex = TextureRect.new()
	_detail_mini_tex.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_detail_mini_tex.offset_left = 4
	_detail_mini_tex.offset_top = 4
	_detail_mini_tex.offset_right = -4
	_detail_mini_tex.offset_bottom = -4
	_detail_mini_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_detail_mini_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_detail_mini_bg.add_child(_detail_mini_tex)
	var title_v := VBoxContainer.new()
	title_v.add_theme_constant_override("separation", 1)
	dt_h.add_child(title_v)
	_detail_name = Label.new()
	Data.style_label(_detail_name, 25, Data.INK, 600)
	title_v.add_child(_detail_name)
	_detail_sub = Label.new()
	Data.style_label(_detail_sub, 11, Data.MUTED, 400)
	title_v.add_child(_detail_sub)

	_detail_desc = Label.new()
	_detail_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail_desc.custom_minimum_size = Vector2(0, 58)
	Data.style_label(_detail_desc, 13, Color("#596b4c"), 400)
	dv.add_child(_detail_desc)

	var lore_btn := Button.new()
	lore_btn.text = "设定笔记  ↗"
	lore_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	Data.style_button_font(lore_btn, 11, 500)
	Data.apply_button_style(lore_btn, Color.TRANSPARENT, Color("#dce4c5"), Color("#cfd8b4"), Color.TRANSPARENT, Color("#596f45"), 5, 0, 0, 4, 3)
	lore_btn.pressed.connect(func():
		_play_sfx("tap")
		_open_lore_modal()
	)
	dv.add_child(lore_btn)

	var int_h := HBoxContainer.new()
	dv.add_child(int_h)
	var il := Label.new()
	il.text = "预览强度"
	il.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	Data.style_label(il, 12, Data.INK, 400)
	int_h.add_child(il)
	_intensity_val = Label.new()
	Data.style_label(_intensity_val, 18, Data.INK, 600)
	int_h.add_child(_intensity_val)

	_intensity_slider = HSlider.new()
	_intensity_slider.min_value = 0
	_intensity_slider.max_value = 100
	_intensity_slider.step = 1
	_intensity_slider.value_changed.connect(func(v: float):
		var rid := _cur_id()
		state_ref.values[rid] = int(v)
		_intensity_val.text = "%d / 100" % int(v)
		_chart.set_state(String(state_ref.mode), rid, state_ref.values, false)
		Data.save_state(state_ref)
	)
	dv.add_child(_intensity_slider)
	var scale_h := HBoxContainer.new()
	dv.add_child(scale_h)
	var w_lbl := Label.new()
	w_lbl.text = "弱"
	w_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	Data.style_label(w_lbl, 10, Data.MUTED, 400)
	scale_h.add_child(w_lbl)
	var s_lbl := Label.new()
	s_lbl.text = "强"
	Data.style_label(s_lbl, 10, Data.MUTED, 400)
	scale_h.add_child(s_lbl)

	var res_btn := Button.new()
	res_btn.text = "共鸣演示                            →"
	res_btn.custom_minimum_size = Vector2(0, 44)
	Data.style_button_font(res_btn, 13, 500)
	Data.apply_button_style(res_btn, Data.SAGE, Data.SAGE_HOVER, Data.SAGE_DARK, Data.SAGE_DARK, Data.PAPER, 8, 3, 2, 14, 10)
	res_btn.pressed.connect(trigger_resonance)
	dv.add_child(res_btn)

	var eq_btn := Button.new()
	eq_btn.text = "加入快捷收藏                       ＋"
	Data.style_button_font(eq_btn, 12, 500)
	Data.apply_button_style(eq_btn, Color.TRANSPARENT, Color("#dfe4c5"), Color("#cfd8b4"), Color.TRANSPARENT, Data.SAGE, 6, 0, 0, 8, 6)
	eq_btn.pressed.connect(func():
		_play_sfx("tap")
		_open_equip_modal()
	)
	dv.add_child(eq_btn)

	# Quick slots section
	var qh := HBoxContainer.new()
	right_v.add_child(qh)
	_quick_title_lbl = Label.new()
	_quick_title_lbl.text = "图谱收藏"
	_quick_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	Data.style_label(_quick_title_lbl, 12, Data.INK, 600)
	qh.add_child(_quick_title_lbl)
	_quick_hint_lbl = Label.new()
	_quick_hint_lbl.text = "点击查看"
	Data.style_label(_quick_hint_lbl, 11, Data.MUTED, 400)
	qh.add_child(_quick_hint_lbl)

	_slots_box = HBoxContainer.new()
	_slots_box.add_theme_constant_override("separation", 9)
	right_v.add_child(_slots_box)

	_demo_note_lbl = Label.new()
	_demo_note_lbl.text = "全系图鉴 · 数值与共鸣为演示"
	_demo_note_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Data.style_label(_demo_note_lbl, 10, Data.MUTED, 400)
	right_v.add_child(_demo_note_lbl)

	# --- Bottom bar ---
	var foot_line := ColorRect.new()
	foot_line.color = Color(0.32, 0.42, 0.28, 0.35)
	foot_line.custom_minimum_size = Vector2(0, 1)
	root_v.add_child(foot_line)

	var foot := HBoxContainer.new()
	foot.custom_minimum_size = Vector2(0, 44)
	foot.add_theme_constant_override("separation", 16)
	root_v.add_child(foot)
	var back_btn := Button.new()
	back_btn.text = "↶  返回  [Esc]"
	back_btn.custom_minimum_size = Vector2(138, 38)
	Data.style_button_font(back_btn, 13, 500)
	Data.apply_button_style(back_btn, Color(0.96, 0.94, 0.86, 0.85), Data.PAPER, Data.CREAM, Color("#687b52"), Data.INK, 8, 2, 1, 14, 6)
	back_btn.pressed.connect(_go_back)
	foot.add_child(back_btn)

	var fsp1 := Control.new()
	fsp1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	foot.add_child(fsp1)
	var pm := HBoxContainer.new()
	pm.add_theme_constant_override("separation", 12)
	pm.alignment = BoxContainer.ALIGNMENT_CENTER
	foot.add_child(pm)
	_page_num = Label.new()
	Data.style_label(_page_num, 14, Data.INK, 500)
	pm.add_child(_page_num)
	var pml := ColorRect.new()
	pml.color = Color(0.20, 0.30, 0.24, 0.5)
	pml.custom_minimum_size = Vector2(42, 1)
	pml.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pm.add_child(pml)
	_page_title = Label.new()
	Data.style_label(_page_title, 13, Data.INK, 500)
	pm.add_child(_page_title)
	var fsp2 := Control.new()
	fsp2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	foot.add_child(fsp2)

	var gal_btn := Button.new()
	gal_btn.text = "图标图鉴  ⊞"
	Data.style_button_font(gal_btn, 12, 500)
	Data.apply_button_style(gal_btn, Color.TRANSPARENT, Color(0.96, 0.95, 0.87, 0.78), Data.CREAM, Color.TRANSPARENT, Data.INK, 7, 0, 0, 10, 6)
	gal_btn.pressed.connect(func():
		_play_sfx("tap")
		_open_gallery_modal("badges")
	)
	foot.add_child(gal_btn)
	var rst_btn := Button.new()
	rst_btn.text = "↺"
	rst_btn.custom_minimum_size = Vector2(36, 36)
	rst_btn.tooltip_text = "重置图谱与状态（可撤销）"
	Data.style_button_font(rst_btn, 17, 600)
	Data.apply_button_style(rst_btn, Color.TRANSPARENT, Color(0.96, 0.95, 0.87, 0.78), Data.CREAM, Color(0.39, 0.46, 0.32, 0.45), Data.INK, 8, 0, 1, 0, 0)
	rst_btn.pressed.connect(func():
		var old_st := state_ref.duplicate(true)
		var def := Data.default_state()
		for k in ["mode", "selected", "values", "status", "slots", "theme", "resonances"]:
			state_ref[k] = def[k]
		_history.clear()
		Data.save_state(state_ref)
		_refresh_all(true)
		show_toast("已恢复初始图谱与状态", func():
			for k in ["mode", "selected", "values", "status", "slots", "theme", "resonances"]:
				state_ref[k] = old_st[k]
			Data.save_state(state_ref)
			_refresh_all(true)
			state_changed.emit()
		)
		_play_sfx("tap")
		state_changed.emit()
	)
	foot.add_child(rst_btn)
	_live_footer=[gal_btn,rst_btn]
	for btn in _live_footer:
		btn.set_meta("original_normal",btn.get_theme_stylebox("normal"))

	# Toast bar (placed neatly under topbar so it never overlaps chart hint or bottom bar)
	var toast_anchor := CenterContainer.new()
	toast_anchor.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	toast_anchor.offset_top = 80
	toast_anchor.offset_bottom = 128
	toast_anchor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(toast_anchor)
	_toast_panel = PanelContainer.new()
	_toast_panel.visible = false
	_toast_panel.add_theme_stylebox_override("panel", Data.make_panel_box(Data.INK, Color("#b2bf96"), 1, 10, 4, Color(0.14, 0.23, 0.19, 0.25), 16, 10))
	toast_anchor.add_child(_toast_panel)
	var th := HBoxContainer.new()
	th.add_theme_constant_override("separation", 12)
	_toast_panel.add_child(th)
	var ti := Label.new()
	ti.text = "✧"
	Data.style_label(ti, 15, Color("#d9c183"), 500)
	th.add_child(ti)
	_toast_lbl = Label.new()
	Data.style_label(_toast_lbl, 13, Data.PAPER, 400)
	th.add_child(_toast_lbl)
	_toast_undo_btn = Button.new()
	_toast_undo_btn.text = "撤销"
	_toast_undo_btn.visible = false
	Data.style_button_font(_toast_undo_btn, 12, 600)
	Data.apply_button_style(_toast_undo_btn, Color.TRANSPARENT, Color(1, 1, 1, 0.12), Color(1, 1, 1, 0.2), Color.TRANSPARENT, Data.GOLD_LIGHT, 5, 0, 0, 8, 2)
	_toast_undo_btn.pressed.connect(func():
		if _undo_cb.is_valid():
			_undo_cb.call()
			_undo_cb = Callable()
			show_toast("已恢复到上一步")
			_play_sfx("tap")
	)
	th.add_child(_toast_undo_btn)

	# Sub-modal overlay (lore / status / equip / gallery / help)
	_sub_overlay = Control.new()
	_sub_overlay.visible = false
	_sub_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_sub_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_sub_overlay)
	var sub_dim := ColorRect.new()
	sub_dim.color = Color(0.16, 0.23, 0.20, 0.56)
	sub_dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_sub_overlay.add_child(sub_dim)
	sub_dim.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			_close_sub_modal()
	)
	var sc := CenterContainer.new()
	sc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sub_overlay.add_child(sc)
	var sub_card := PanelContainer.new()
	sub_card.custom_minimum_size = Vector2(620, 0)
	sub_card.add_theme_stylebox_override("panel", Data.make_panel_box(Data.PAPER, Color("#61764f"), 2, 16, 8, Color(0.17, 0.28, 0.19, 0.22), 26, 22))
	sub_card.mouse_filter = Control.MOUSE_FILTER_STOP
	sc.add_child(sub_card)
	var sv := VBoxContainer.new()
	sv.add_theme_constant_override("separation", 14)
	sub_card.add_child(sv)
	var st := HBoxContainer.new()
	sv.add_child(st)
	var stv := VBoxContainer.new()
	stv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	st.add_child(stv)
	_sub_kicker = Label.new()
	Data.style_label(_sub_kicker, 11, Data.MUTED, 400)
	stv.add_child(_sub_kicker)
	_sub_title = Label.new()
	Data.style_label(_sub_title, 22, Data.INK, 600)
	stv.add_child(_sub_title)
	var sx := Button.new()
	sx.text = "×"
	sx.custom_minimum_size = Vector2(34, 34)
	Data.style_button_font(sx, 19, 500)
	Data.apply_button_style(sx, Color("#e5e8cd"), Color("#d8dec0"), Color("#c8d0af"), Data.LINE, Data.INK, 8, 1, 1, 0, 0)
	sx.pressed.connect(_close_sub_modal)
	st.add_child(sx)
	var sline := ColorRect.new()
	sline.color = Color("#a4b28c")
	sline.custom_minimum_size = Vector2(0, 1)
	sv.add_child(sline)
	_sub_body = VBoxContainer.new()
	_sub_body.add_theme_constant_override("separation", 12)
	sv.add_child(_sub_body)

var _live_footer: Array[Button] = []

func _refresh_theme() -> void:
	var th := String(state_ref.get("theme", "forest"))
	_backdrop.theme_mode = th
	var labels := {"forest": "● 林间", "live": "◐ 实景", "white": "○ 白底"}
	_theme_btn.text = String(labels.get(th, "● 林间"))
	var snd := bool(state_ref.get("sound", false))
	_sound_btn.text = "♫" if snd else "🔇"
	if snd:
		Data.apply_button_style(_sound_btn, Data.SAGE, Data.SAGE_HOVER, Data.SAGE_DARK, Data.SAGE_DARK, Data.PAPER, 8, 2, 1, 0, 0)
	else:
		Data.apply_button_style(_sound_btn, Color(0.96, 0.95, 0.87, 0.9), Data.PAPER, Data.CREAM, Color(0.39, 0.46, 0.32, 0.55), Data.INK, 8, 2, 1, 0, 0)
	for btn in _live_footer:
		var base: StyleBoxFlat = btn.get_meta("original_normal")
		var skin := base
		if th=="live":
			skin=base.duplicate()
			skin.bg_color=Color("#faf5e1ec")
		btn.add_theme_stylebox_override("normal",skin)
	var cap_col := Data.PAPER if th == "live" else Data.INK
	var sub_col := Color(0.95, 0.94, 0.87, 0.85) if th == "live" else Data.MUTED
	_chart_caption.add_theme_color_override("font_color", cap_col)
	_chart_hint.add_theme_color_override("font_color", cap_col)
	_page_num.add_theme_color_override("font_color", cap_col)
	_page_title.add_theme_color_override("font_color", cap_col)
	if _quick_title_lbl != null:
		_quick_title_lbl.add_theme_color_override("font_color", cap_col)
	if _quick_hint_lbl != null:
		_quick_hint_lbl.add_theme_color_override("font_color", sub_col)
	if _demo_note_lbl != null:
		_demo_note_lbl.add_theme_color_override("font_color", sub_col)

func _update_status() -> void:
	for sid in ["health", "spirit", "stamina"]:
		var v: int = clampi(int(state_ref.status.get(sid, 0)), 0, 100)
		(_status_bars[sid] as Widgets.SlantedMeter).set_ratio(float(v) / 100.0)
		(_status_vals[sid] as Label).text = str(v)

func _update_slots() -> void:
	for ch in _slots_box.get_children():
		ch.queue_free()
	var cur := _cur_id()
	for i in 2:
		var sid := String(state_ref.slots[i])
		var col: Color = Data.RUNE_COLORS.get(sid, Data.SAGE)
		var is_sel := (sid == cur)
		var btn := Button.new()
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.custom_minimum_size = Vector2(78, 86)
		var bg := Color("#f6efcd") if is_sel else Color(0.95, 0.93, 0.84, 0.72)
		var bd := Data.GOLD if is_sel else Color("#6a7d51")
		Data.apply_button_style(btn, bg, Color("#f5f0d8"), Data.CREAM, bd, Data.INK, 8, 3, 2, 4, 6)
		btn.pressed.connect(func():
			select_rune(sid, false)
			show_toast("已通过快捷栏打开「%s」" % String(Data.RUNE_DATA[sid].name))
		)
		_slots_box.add_child(btn)
		var vb := VBoxContainer.new()
		vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_theme_constant_override("separation", 4)
		btn.add_child(vb)
		var tr := TextureRect.new()
		tr.texture = Data.get_tex("res://ui/assets/dark/%s.png" % sid)
		tr.modulate = col
		tr.custom_minimum_size = Vector2(36, 36)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(tr)
		var nl := Label.new()
		nl.text = String(Data.RUNE_DATA[sid].name)
		nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		Data.style_label(nl, 11, Data.INK, 500)
		vb.add_child(nl)
		var idx_l := Label.new()
		idx_l.text = str(i + 1)
		idx_l.position = Vector2(6, 3)
		idx_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		Data.style_label(idx_l, 10, Data.MUTED, 500)
		btn.add_child(idx_l)

	_locked_slot_btn = Button.new()
	_locked_slot_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_locked_slot_btn.custom_minimum_size = Vector2(78, 86)
	var lk_bg := Color(0.93, 0.91, 0.82, 0.72) if String(state_ref.get("theme", "forest")) == "live" else Color(0.64, 0.58, 0.42, 0.28)
	Data.apply_button_style(_locked_slot_btn, lk_bg, Color(0.90, 0.87, 0.76, 0.78), Color(0.84, 0.80, 0.68, 0.82), Color("#76663f"), Color("#515f43"), 8, 2, 1, 4, 6)
	_locked_slot_btn.pressed.connect(func():
		_shake_timer = 0.35
		show_toast("这个位置还未解锁，先试试前两个快捷栏吧")
		_play_sfx("error")
	)
	_slots_box.add_child(_locked_slot_btn)
	var lvb := VBoxContainer.new()
	lvb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	lvb.alignment = BoxContainer.ALIGNMENT_CENTER
	lvb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lvb.add_theme_constant_override("separation", 4)
	_locked_slot_btn.add_child(lvb)
	var ltr := TextureRect.new()
	ltr.texture = Data.get_tex("res://ui/assets/dark/lock.png")
	ltr.modulate = Color("#76663f")
	ltr.custom_minimum_size = Vector2(30, 30)
	ltr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ltr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ltr.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	ltr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lvb.add_child(ltr)
	var ll := Label.new()
	ll.text = "未解锁"
	ll.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ll.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Data.style_label(ll, 11, Color("#515f43"), 400)
	lvb.add_child(ll)

func _refresh_all(trigger_anim: bool) -> void:
	var m := String(state_ref.mode)
	var rid := _cur_id()
	var info: Dictionary = Data.RUNE_DATA[rid]
	var ids: Array = Data.ELEMENTS_ORDER if m == "elements" else Data.SCHOOLS_ORDER
	var col: Color = Data.RUNE_COLORS.get(rid, Data.SAGE)

	# Tabs
	if m == "elements":
		Data.apply_button_style(_tab_el, Data.SAGE, Data.SAGE_HOVER, Data.SAGE_DARK, Data.SAGE_DARK, Data.PAPER, 8, 2, 0, 14, 6)
		Data.apply_button_style(_tab_sc, Color.TRANSPARENT, Color("#d5ddbe"), Color("#c8d2af"), Color.TRANSPARENT, Data.INK, 8, 0, 0, 14, 6)
	else:
		Data.apply_button_style(_tab_sc, Data.SAGE, Data.SAGE_HOVER, Data.SAGE_DARK, Data.SAGE_DARK, Data.PAPER, 8, 2, 0, 14, 6)
		Data.apply_button_style(_tab_el, Color.TRANSPARENT, Color("#d5ddbe"), Color("#c8d2af"), Color.TRANSPARENT, Data.INK, 8, 0, 0, 14, 6)

	_chart_caption.text = "——  古法御灵 · 五系图鉴  ——" if m == "elements" else "——  灵的运用 · 六系图鉴  ——"
	_page_num.text = "一" if m == "elements" else "二"
	_page_title.text = "五 行" if m == "elements" else "六 系"
	_detail_cat.text = "五行 · 御灵" if m == "elements" else "六系 · 灵力"
	_detail_idx.text = "0%d / 0%d" % [ids.find(rid) + 1, ids.size()]
	_detail_mini_bg.add_theme_stylebox_override("panel", Data.make_panel_box(col, Color("#344b3c"), 2, 10, 0, Color.TRANSPARENT, 0, 0))
	_detail_mini_tex.texture = Data.get_tex("res://ui/assets/dark/%s.png" % rid)
	_detail_mini_tex.modulate = Data.PAPER
	_detail_name.text = String(info.name)
	_detail_sub.text = String(info.subtitle)
	_detail_desc.text = String(info.text)
	var v: int = int(state_ref.values.get(rid, 50))
	_intensity_slider.set_value_no_signal(v)
	_intensity_val.text = "%d / 100" % v

	_chart.set_state(m, rid, state_ref.values, trigger_anim)
	_update_status()
	_update_slots()
	_refresh_theme()

func _open_sub_modal(kicker: String, title: String) -> void:
	for ch in _sub_body.get_children():
		ch.queue_free()
	_sub_kicker.text = kicker
	_sub_title.text = title
	_sub_overlay.visible = true

func _close_sub_modal() -> void:
	_sub_overlay.visible = false

func _open_lore_modal() -> void:
	var rid := _cur_id()
	var info: Dictionary = Data.RUNE_DATA[rid]
	_open_sub_modal("世界观资料", "%s · 设定笔记" % String(info.name))
	var p1 := Label.new()
	p1.text = String(info.text)
	p1.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Data.style_label(p1, 14, Data.INK, 400)
	_sub_body.add_child(p1)
	var p2 := Label.new()
	p2.text = "公开来源分类：%s\n原作出处索引：%s" % [String(info.source), String(info.ref)]
	p2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Data.style_label(p2, 13, Color("#5b6e4e"), 400)
	_sub_body.add_child(p2)
	var note := Label.new()
	note.text = "说明：此处为全系图鉴展示，不代表小黑拥有全部能力。强度数值、共鸣消耗（8 点）与锁定收藏槽为原型演示机制，图标依据原始设计分层重绘。"
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Data.style_label(note, 11, Data.MUTED, 400)
	_sub_body.add_child(note)
	var btn := Button.new()
	btn.text = "知道了"
	Data.style_button_font(btn, 13, 500)
	Data.apply_button_style(btn, Data.SAGE, Data.SAGE_HOVER, Data.SAGE_DARK, Data.SAGE_DARK, Data.PAPER, 8, 2, 1, 16, 8)
	btn.pressed.connect(_close_sub_modal)
	_sub_body.add_child(btn)

func _open_status_modal() -> void:
	_open_sub_modal("角色状态", "照顾好自己")
	for sinfo in [["health", "生命"], ["spirit", "灵力"], ["stamina", "体力"]]:
		var sid := String(sinfo[0])
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		_sub_body.add_child(row)
		var lb := Label.new()
		lb.text = String(sinfo[1])
		lb.custom_minimum_size = Vector2(56, 0)
		Data.style_label(lb, 14, Data.INK, 500)
		row.add_child(lb)
		var sl := HSlider.new()
		sl.min_value = 0
		sl.max_value = 100
		sl.value = int(state_ref.status[sid])
		sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(sl)
		var vl := Label.new()
		vl.text = str(int(state_ref.status[sid]))
		vl.custom_minimum_size = Vector2(36, 0)
		vl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		Data.style_label(vl, 15, Data.INK, 600)
		row.add_child(vl)
		sl.value_changed.connect(func(v: float):
			state_ref.status[sid] = int(v)
			vl.text = str(int(v))
			_update_status()
			Data.save_state(state_ref)
			state_changed.emit()
		)
	var note := Label.new()
	note.text = "可拖动数值体验充足或不足时的反馈。每次共鸣演示消耗 8 点灵力。"
	Data.style_label(note, 11, Data.MUTED, 400)
	_sub_body.add_child(note)
	var acts := HBoxContainer.new()
	acts.add_theme_constant_override("separation", 10)
	_sub_body.add_child(acts)
	var rb := Button.new()
	rb.text = "休息一下 · 全部恢复"
	rb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	Data.style_button_font(rb, 13, 500)
	Data.apply_button_style(rb, Data.SAGE, Data.SAGE_HOVER, Data.SAGE_DARK, Data.SAGE_DARK, Data.PAPER, 8, 2, 1, 12, 8)
	rb.pressed.connect(rest_all)
	acts.add_child(rb)
	var db := Button.new()
	db.text = "调整好了"
	db.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	Data.style_button_font(db, 13, 500)
	Data.apply_button_style(db, Data.CREAM, Color("#dce4c3"), Color("#cdd6b1"), Data.LINE, Data.INK, 8, 1, 1, 12, 8)
	db.pressed.connect(_close_sub_modal)
	acts.add_child(db)

func _open_equip_modal() -> void:
	var rid := _cur_id()
	_open_sub_modal("图谱收藏", "收藏「%s」图谱" % String(Data.RUNE_DATA[rid].name))
	var gh := HBoxContainer.new()
	gh.add_theme_constant_override("separation", 14)
	_sub_body.add_child(gh)
	for i in 2:
		var slot_id := String(state_ref.slots[i])
		var card := Button.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.custom_minimum_size = Vector2(200, 128)
		Data.apply_button_style(card, Color("#e5e8cb"), Color("#d8e1b9"), Color("#cdd6b1"), Color("#82936b"), Data.INK, 10, 3, 2, 12, 14)
		card.pressed.connect(func():
			var prev_slot := String(state_ref.slots[i])
			state_ref.slots[i] = rid
			Data.save_state(state_ref)
			_update_slots()
			_close_sub_modal()
			show_toast("「%s」已放入快捷栏 %d" % [String(Data.RUNE_DATA[rid].name), i + 1], func():
				state_ref.slots[i] = prev_slot
				Data.save_state(state_ref)
				_update_slots()
				state_changed.emit()
			)
			_play_sfx("tap")
			state_changed.emit()
		)
		gh.add_child(card)
		var vb := VBoxContainer.new()
		vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_theme_constant_override("separation", 6)
		card.add_child(vb)
		var tr := TextureRect.new()
		tr.texture = Data.get_tex("res://ui/assets/dark/%s.png" % slot_id)
		tr.modulate = Data.RUNE_COLORS.get(slot_id, Data.SAGE)
		tr.custom_minimum_size = Vector2(46, 46)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(tr)
		var l1 := Label.new()
		l1.text = "快捷栏 %d" % (i + 1)
		l1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l1.mouse_filter = Control.MOUSE_FILTER_IGNORE
		Data.style_label(l1, 14, Data.INK, 600)
		vb.add_child(l1)
		var l2 := Label.new()
		l2.text = "当前：%s" % String(Data.RUNE_DATA[slot_id].name)
		l2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l2.mouse_filter = Control.MOUSE_FILTER_IGNORE
		Data.style_label(l2, 11, Data.MUTED, 400)
		vb.add_child(l2)
	var note := Label.new()
	note.text = "选择收藏位置即可在 HUD 右下角快速直达对应图鉴；收藏不代表小黑获得该系能力。"
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Data.style_label(note, 11, Data.MUTED, 400)
	_sub_body.add_child(note)

func _open_gallery_modal(mode: String) -> void:
	_gallery_mode = mode
	_open_sub_modal("图标图鉴", "每一种灵力，都看得清")
	var tb := HBoxContainer.new()
	tb.add_theme_constant_override("separation", 8)
	_sub_body.add_child(tb)
	for g in [["badges", "白底 · 底块"], ["dark", "白底 · 深色"], ["night", "深底 · 底块"]]:
		var gm := String(g[0])
		var b := Button.new()
		b.text = String(g[1])
		Data.style_button_font(b, 12, 500)
		if gm == mode:
			Data.apply_button_style(b, Data.SAGE, Data.SAGE_HOVER, Data.SAGE_DARK, Data.SAGE_DARK, Data.PAPER, 6, 0, 1, 12, 6)
		else:
			Data.apply_button_style(b, Data.CREAM, Color("#dce4c3"), Color("#cdd6b1"), Color("#94a17b"), Data.INK, 6, 0, 1, 12, 6)
		b.pressed.connect(func(): _open_gallery_modal(gm))
		tb.add_child(b)
	var bg_p := PanelContainer.new()
	var is_dark := (mode == "night")
	bg_p.add_theme_stylebox_override("panel", Data.make_panel_box(Data.INK if is_dark else Color.WHITE, Color("#c8ceb9"), 1, 8, 0, Color.TRANSPARENT, 14, 14))
	_sub_body.add_child(bg_p)
	var grid := GridContainer.new()
	grid.columns = 6
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 10)
	bg_p.add_child(grid)
	var folder := "dark" if mode == "dark" else "badges"
	var all_ids := Data.ELEMENTS_ORDER + Data.SCHOOLS_ORDER
	for rid in all_ids:
		var ib := Button.new()
		ib.flat = true
		ib.custom_minimum_size = Vector2(82, 76)
		ib.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		ib.add_theme_stylebox_override("hover", Data.make_panel_box(Color(0.84, 0.87, 0.74, 0.35), Color.TRANSPARENT, 0, 7, 0, Color.TRANSPARENT, 0, 0))
		ib.pressed.connect(func():
			_close_sub_modal()
			select_rune(String(rid))
		)
		grid.add_child(ib)
		var vb := VBoxContainer.new()
		vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ib.add_child(vb)
		var tr := TextureRect.new()
		tr.texture = Data.get_tex("res://ui/assets/%s/%s.png" % [folder, String(rid)])
		tr.custom_minimum_size = Vector2(46, 46)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(tr)
		var il := Label.new()
		il.text = String(Data.RUNE_DATA[String(rid)].name)
		il.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		il.mouse_filter = Control.MOUSE_FILTER_IGNORE
		Data.style_label(il, 11, Data.PAPER if is_dark else Data.INK, 500)
		vb.add_child(il)
	# Lock slot preview
	var lbtn := Button.new()
	lbtn.flat = true
	lbtn.custom_minimum_size = Vector2(82, 76)
	lbtn.pressed.connect(func(): show_toast("锁定图标用于尚未开放的收藏位置"))
	grid.add_child(lbtn)
	var lvb := VBoxContainer.new()
	lvb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	lvb.alignment = BoxContainer.ALIGNMENT_CENTER
	lvb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbtn.add_child(lvb)
	var ltr := TextureRect.new()
	ltr.texture = Data.get_tex("res://ui/assets/%s/lock.png" % folder)
	ltr.custom_minimum_size = Vector2(46, 46)
	ltr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ltr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ltr.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	ltr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lvb.add_child(ltr)
	var ll := Label.new()
	ll.text = "锁定"
	ll.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ll.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Data.style_label(ll, 11, Data.PAPER if is_dark else Data.INK, 500)
	lvb.add_child(ll)

func _open_help_modal() -> void:
	_open_sub_modal("操作说明", "让灵力回应你")
	var txt := Label.new()
	txt.text = "· Tab / U：开关全屏灵力图谱　　· K：打开修行分配　　· M：展开 25 km² 舆图\n· 1 / 2：切换五行 / 六系图谱　　· ← →：切换外围图标　　· R：触发共鸣\n· 右上角切换「林间 / 实景 / 白底」三种底色，检验图标可读性。"
	txt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Data.style_label(txt, 13, Color("#5b6e4e"), 400)
	_sub_body.add_child(txt)
	var note := Label.new()
	note.text = "提示：五行节点已接入分层动态图标（点击「金/木/水/火/土」触发碎石、火焰、水花、藤蔓花叶、绕飞金币动效）。界面状态与修行方案均保存在 user://lingli_ui_v2.json。"
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Data.style_label(note, 11, Data.MUTED, 400)
	_sub_body.add_child(note)
	var ok := Button.new()
	ok.text = "开始探索"
	Data.style_button_font(ok, 13, 500)
	Data.apply_button_style(ok, Data.SAGE, Data.SAGE_HOVER, Data.SAGE_DARK, Data.SAGE_DARK, Data.PAPER, 8, 2, 1, 16, 8)
	ok.pressed.connect(_close_sub_modal)
	_sub_body.add_child(ok)
