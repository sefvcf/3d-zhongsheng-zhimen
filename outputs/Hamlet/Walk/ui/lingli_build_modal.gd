extends Control

signal closed()
signal build_saved(profile_id: String, revision: int)

const Data = preload("res://ui/lingli_data.gd")

var state_ref: Dictionary = {}
var _profile_id: String = "xiaohei-tv"
var _saved: Dictionary = {}
var _draft: Dictionary = {}
var _drafts: Dictionary = {}
var _undo: Array = []
var _status_msg: String = "已读取已保存方案"
var _dirty: bool = false

var _char_opt: OptionButton
var _profile_title: Label
var _profile_desc: Label
var _profile_source: Label
var _profile_note: Label
var _lvl_val: Label
var _pts_val: Label
var _state_lbl: Label
var _axes_box: VBoxContainer
var _sec_opt: OptionButton
var _els_box: HBoxContainer
var _attr_box: VBoxContainer
var _new_nodes_lbl: Label
var _lost_nodes_lbl: Label
var _all_nodes_lbl: Label
var _err_panel: PanelContainer
var _err_lbl: Label
var _undo_btn: Button
var _save_btn: Button
var _dirty_hint: Label
var _sound_player: AudioStreamPlayer

func _init() -> void:
	visible = false
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP

func setup(state: Dictionary, sfx_player: AudioStreamPlayer) -> void:
	state_ref = state
	_sound_player = sfx_player
	_build_ui()

func _play_sfx(kind: String) -> void:
	if bool(state_ref.get("sound", false)) and _sound_player != null:
		Data.play_chime(_sound_player, kind)

func open_modal() -> void:
	visible = true
	_load_profile(_profile_id)

func close_modal() -> void:
	visible = false
	closed.emit()

func _build_ui() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0.15, 0.23, 0.20, 0.58)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)
	dim.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			close_modal()
	)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(1040, 690)
	card.add_theme_stylebox_override("panel", Data.make_panel_box(Data.PAPER, Data.LINE, 2, 16, 7, Color(0.17, 0.28, 0.19, 0.25), 26, 18))
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	center.add_child(card)

	var root_v := VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 12)
	card.add_child(root_v)

	# Header
	var top := HBoxContainer.new()
	root_v.add_child(top)
	var title_v := VBoxContainer.new()
	title_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_v.add_theme_constant_override("separation", 2)
	top.add_child(title_v)
	var kicker := Label.new()
	kicker.text = "修行手记"
	Data.style_label(kicker, 11, Data.MUTED, 400)
	title_v.add_child(kicker)
	var h2 := Label.new()
	h2.text = "把灵力，修成自己的模样"
	Data.style_label(h2, 22, Data.INK, 500)
	title_v.add_child(h2)
	var close_btn := Button.new()
	close_btn.text = "×"
	close_btn.custom_minimum_size = Vector2(36, 36)
	Data.style_button_font(close_btn, 20, 500)
	Data.apply_button_style(close_btn, Data.CREAM, Color("#dce2c4"), Color("#cdd6b1"), Data.LINE, Data.INK, 9, 2, 1, 0, 0)
	close_btn.pressed.connect(func():
		_play_sfx("tap")
		close_modal()
	)
	top.add_child(close_btn)

	var sep := HSeparator.new()
	var sbs := StyleBoxLine.new()
	sbs.color = Color(0.64, 0.70, 0.55, 0.65)
	sep.add_theme_stylebox_override("separator", sbs)
	root_v.add_child(sep)

	# Scroll body so 720p stays clean too
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size = Vector2(980, 520)
	root_v.add_child(scroll)

	var body := VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 12)
	scroll.add_child(body)

	# Picker row
	var picker := HBoxContainer.new()
	picker.add_theme_constant_override("separation", 12)
	body.add_child(picker)
	var pk_lbl := Label.new()
	pk_lbl.text = "演武身份"
	Data.style_label(pk_lbl, 13, Data.INK, 500)
	picker.add_child(pk_lbl)
	_char_opt = OptionButton.new()
	_char_opt.custom_minimum_size = Vector2(240, 36)
	Data.style_button_font(_char_opt, 13, 400)
	Data.apply_button_style(_char_opt, Color("#fffdf0"), Data.CREAM, Data.PAPER_ALT, Data.LINE, Data.INK, 7, 1, 1, 10, 4)
	for pid in Data.PROFILE_ORDER:
		_char_opt.add_item(String(Data.PROFILES[pid].name))
	_char_opt.item_selected.connect(func(idx: int):
		_save_draft_cache()
		_play_sfx("tap")
		_load_profile(String(Data.PROFILE_ORDER[idx]))
	)
	picker.add_child(_char_opt)
	var local_hint := Label.new()
	local_hint.text = "本机模拟存档（user://lingli_ui_v2.json）"
	Data.style_label(local_hint, 11, Data.MUTED, 400)
	picker.add_child(local_hint)

	# Profile info
	var prof_row := HBoxContainer.new()
	prof_row.add_theme_constant_override("separation", 12)
	body.add_child(prof_row)
	var prof_v := VBoxContainer.new()
	prof_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	prof_v.add_theme_constant_override("separation", 3)
	prof_row.add_child(prof_v)
	_profile_title = Label.new()
	Data.style_label(_profile_title, 15, Data.INK, 600)
	prof_v.add_child(_profile_title)
	_profile_desc = Label.new()
	_profile_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Data.style_label(_profile_desc, 12, Data.MUTED, 400)
	prof_v.add_child(_profile_desc)
	_profile_note = Label.new()
	_profile_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Data.style_label(_profile_note, 11, Data.MUTED, 400)
	prof_v.add_child(_profile_note)
	var badge_p := PanelContainer.new()
	badge_p.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	badge_p.add_theme_stylebox_override("panel", Data.make_panel_box(Color("#e3e7ce"), Color.TRANSPARENT, 0, 5, 0, Color.TRANSPARENT, 9, 4))
	prof_row.add_child(badge_p)
	_profile_source = Label.new()
	Data.style_label(_profile_source, 11, Data.INK, 500)
	badge_p.add_child(_profile_source)

	# Summary strip
	var sum_p := PanelContainer.new()
	sum_p.add_theme_stylebox_override("panel", Data.make_panel_box(Color("#e7ead3"), Color("#a1ae87"), 1, 9, 0, Color.TRANSPARENT, 16, 12))
	body.add_child(sum_p)
	var sum_h := HBoxContainer.new()
	sum_h.add_theme_constant_override("separation", 36)
	sum_p.add_child(sum_h)
	var s1 := _make_summary_col("等级")
	_lvl_val = s1[1]
	Data.style_label(_lvl_val, 24, Data.INK, 600)
	sum_h.add_child(s1[0])
	var s2 := _make_summary_col("可用修行点")
	_pts_val = s2[1]
	Data.style_label(_pts_val, 24, Data.INK, 600)
	sum_h.add_child(s2[0])
	var s3 := _make_summary_col("方案状态")
	_state_lbl = s3[1]
	_state_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	Data.style_label(_state_lbl, 13, Data.INK, 500)
	sum_h.add_child(s3[0])

	# Main two columns
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 20)
	body.add_child(cols)

	# Left column: 6 axes + choices
	var left_v := VBoxContainer.new()
	left_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_v.size_flags_stretch_ratio = 1.42
	left_v.add_theme_constant_override("separation", 8)
	cols.add_child(left_v)
	var lh := HBoxContainer.new()
	left_v.add_child(lh)
	var lh1 := Label.new()
	lh1.text = "六系修行"
	lh1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	Data.style_label(lh1, 15, Data.INK, 600)
	lh.add_child(lh1)
	var lh2 := Label.new()
	lh2.text = "4 基础 · 10 进阶 · 18 高阶"
	Data.style_label(lh2, 11, Data.MUTED, 400)
	lh.add_child(lh2)
	_axes_box = VBoxContainer.new()
	_axes_box.add_theme_constant_override("separation", 6)
	left_v.add_child(_axes_box)

	var choices := GridContainer.new()
	choices.columns = 2
	choices.add_theme_constant_override("h_separation", 14)
	choices.add_theme_constant_override("v_separation", 10)
	left_v.add_child(choices)
	var c_sec_l := Label.new()
	c_sec_l.text = "辅修系"
	Data.style_label(c_sec_l, 12, Data.INK, 500)
	choices.add_child(c_sec_l)
	_sec_opt = OptionButton.new()
	_sec_opt.custom_minimum_size = Vector2(180, 34)
	Data.style_button_font(_sec_opt, 12, 400)
	Data.apply_button_style(_sec_opt, Color("#fffdf0"), Data.CREAM, Data.PAPER_ALT, Data.LINE, Data.INK, 7, 1, 1, 10, 4)
	_sec_opt.item_selected.connect(func(idx: int):
		var sid := String(_sec_opt.get_item_metadata(idx))
		_edit(func(d: Dictionary): d.secondarySystem = sid)
	)
	choices.add_child(_sec_opt)
	var c_el_l := Label.new()
	c_el_l.text = "御灵属性（18 点双修）"
	Data.style_label(c_el_l, 12, Data.INK, 500)
	choices.add_child(c_el_l)
	_els_box = HBoxContainer.new()
	_els_box.add_theme_constant_override("separation", 6)
	choices.add_child(_els_box)

	# Right column: live impact
	var right_p := PanelContainer.new()
	right_p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_p.size_flags_stretch_ratio = 1.0
	right_p.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	right_p.add_theme_stylebox_override("panel", Data.make_panel_box(Color("#e8ebd6"), Color("#b7c09f"), 1, 10, 0, Color.TRANSPARENT, 18, 16))
	cols.add_child(right_p)
	var right_v := VBoxContainer.new()
	right_v.add_theme_constant_override("separation", 8)
	right_p.add_child(right_v)
	var rh := Label.new()
	rh.text = "应用后的变化"
	Data.style_label(rh, 15, Data.INK, 600)
	right_v.add_child(rh)
	_attr_box = VBoxContainer.new()
	_attr_box.add_theme_constant_override("separation", 2)
	right_v.add_child(_attr_box)
	var nh1 := Label.new()
	nh1.text = "新解锁"
	Data.style_label(nh1, 12, Data.INK, 600)
	right_v.add_child(nh1)
	_new_nodes_lbl = Label.new()
	_new_nodes_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Data.style_label(_new_nodes_lbl, 12, Data.SAGE, 400)
	right_v.add_child(_new_nodes_lbl)
	var nh2 := Label.new()
	nh2.text = "将失去"
	Data.style_label(nh2, 12, Data.INK, 600)
	right_v.add_child(nh2)
	_lost_nodes_lbl = Label.new()
	_lost_nodes_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Data.style_label(_lost_nodes_lbl, 12, Data.DANGER, 400)
	right_v.add_child(_lost_nodes_lbl)
	var nh3 := Label.new()
	nh3.text = "已解锁节点"
	Data.style_label(nh3, 12, Data.INK, 600)
	right_v.add_child(nh3)
	_all_nodes_lbl = Label.new()
	_all_nodes_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Data.style_label(_all_nodes_lbl, 11, Data.MUTED, 400)
	right_v.add_child(_all_nodes_lbl)
	var note_p := Label.new()
	note_p.text = "注：这里仅预览培养属性与技能资格，未接入战斗伤害公式与术式装配。"
	note_p.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Data.style_label(note_p, 11, Data.MUTED, 400)
	right_v.add_child(note_p)

	# Validation error bar
	_err_panel = PanelContainer.new()
	_err_panel.visible = false
	_err_panel.add_theme_stylebox_override("panel", Data.make_panel_box(Color("#f6e7ce"), Color("#a6754c"), 2, 7, 0, Color.TRANSPARENT, 12, 8))
	root_v.add_child(_err_panel)
	_err_lbl = Label.new()
	_err_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Data.style_label(_err_lbl, 12, Color("#775638"), 500)
	_err_panel.add_child(_err_lbl)

	# Footer action bar
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 10)
	root_v.add_child(foot)
	_undo_btn = Button.new()
	_undo_btn.text = "↶ 撤销"
	Data.style_button_font(_undo_btn, 12, 500)
	Data.apply_button_style(_undo_btn, Data.CREAM, Color("#dce4c3"), Color("#cdd6b1"), Data.LINE, Data.INK, 7, 1, 1, 12, 7)
	_undo_btn.pressed.connect(func():
		if not _undo.is_empty():
			_draft = _undo.pop_back()
			_play_sfx("tap")
			_refresh()
	)
	foot.add_child(_undo_btn)
	var rst_btn := Button.new()
	rst_btn.text = "重置草稿"
	Data.style_button_font(rst_btn, 12, 500)
	Data.apply_button_style(rst_btn, Data.CREAM, Color("#dce4c3"), Color("#cdd6b1"), Data.LINE, Data.INK, 7, 1, 1, 12, 7)
	rst_btn.pressed.connect(func():
		_edit(func(d: Dictionary):
			for s in Data.SYSTEMS:
				d.training[String(s[0])] = 0
			d.branches.yuling = [String(d.branches.yuling[0])]
		)
	)
	foot.add_child(rst_btn)
	_dirty_hint = Label.new()
	_dirty_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_dirty_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	Data.style_label(_dirty_hint, 11, Data.MUTED, 400)
	foot.add_child(_dirty_hint)
	_save_btn = Button.new()
	_save_btn.text = "应用方案  →"
	_save_btn.custom_minimum_size = Vector2(150, 40)
	Data.style_button_font(_save_btn, 13, 500)
	Data.apply_button_style(_save_btn, Data.SAGE, Data.SAGE_HOVER, Data.SAGE_DARK, Data.SAGE_DARK, Data.PAPER, 8, 3, 2, 16, 8)
	_save_btn.pressed.connect(_save_build)
	foot.add_child(_save_btn)

func _make_summary_col(title: String) -> Array:
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 3)
	var t := Label.new()
	t.text = title
	Data.style_label(t, 11, Data.MUTED, 400)
	vb.add_child(t)
	var v := Label.new()
	vb.add_child(v)
	return [vb, v]

func _fingerprint(b: Dictionary) -> String:
	return JSON.stringify([b.get("secondarySystem", ""), b.get("training", {}), b.get("branches", {})])

func _save_draft_cache() -> void:
	if _draft.is_empty():
		return
	if _dirty:
		_drafts[_profile_id] = _draft.duplicate(true)
	else:
		_drafts.erase(_profile_id)

func _load_profile(pid: String) -> void:
	_profile_id = pid
	var p_idx := Data.PROFILE_ORDER.find(pid)
	if p_idx >= 0 and _char_opt.selected != p_idx:
		_char_opt.selected = p_idx
	var builds: Dictionary = state_ref.get("builds", {})
	if not builds.has(pid):
		builds[pid] = Data.initial_build(pid)
	_saved = (builds[pid] as Dictionary).duplicate(true)
	if _drafts.has(pid):
		_draft = (_drafts[pid] as Dictionary).duplicate(true)
		_status_msg = "已恢复未应用草稿"
	else:
		_draft = _saved.duplicate(true)
		_status_msg = "已读取已保存方案"
	_undo.clear()
	_refresh()

func _edit(mutator: Callable) -> void:
	_undo.append(_draft.duplicate(true))
	if _undo.size() > 30:
		_undo.pop_front()
	mutator.call(_draft)
	_status_msg = ""
	_play_sfx("tap")
	_refresh()

func _save_build() -> void:
	var prev := Data.preview_build(_profile_id, _draft, _saved)
	if not prev.valid:
		_play_sfx("error")
		return
	_draft.revision = int(_saved.get("revision", 0)) + 1
	_saved = _draft.duplicate(true)
	state_ref.builds[_profile_id] = _saved.duplicate(true)
	Data.save_state(state_ref)
	_drafts.erase(_profile_id)
	_undo.clear()
	_status_msg = "已应用 · 已保存到本机"
	_play_sfx("resonate")
	_refresh()
	build_saved.emit(_profile_id, int(_saved.revision))

func _refresh() -> void:
	var prof: Dictionary = Data.PROFILES[_profile_id]
	var prev := Data.preview_build(_profile_id, _draft, _saved)
	_dirty = _fingerprint(_draft) != _fingerprint(_saved)
	_save_draft_cache()

	_profile_title.text = String(prof.name)
	_profile_desc.text = String(prof.description)
	_profile_source.text = String(prof.sourceLabel)
	_profile_note.text = String(prof.note)
	_lvl_val.text = str(int(prof.level))
	_pts_val.text = "%d / %d" % [int(prev.budget.remaining), int(prev.budget.total)]
	_state_lbl.text = _status_msg if _status_msg != "" else ("草稿未应用" if _dirty else "已读取已保存方案")

	# Rebuild 6 axes
	for ch in _axes_box.get_children():
		ch.queue_free()
	for ax in prev.axes:
		var is_ok: bool = bool(ax.allowed)
		var ap := PanelContainer.new()
		var bg := Color("#f9f7e9") if is_ok else Color("#e8e7dc")
		var bd := Color("#a1af88") if is_ok else Color("#b6b3a5")
		ap.add_theme_stylebox_override("panel", Data.make_panel_box(bg, bd, 1, 8, 0, Color.TRANSPARENT, 10, 5))
		_axes_box.add_child(ap)
		var av := VBoxContainer.new()
		av.add_theme_constant_override("separation", 3)
		ap.add_child(av)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		av.add_child(row)
		var ico := TextureRect.new()
		ico.texture = Data.get_tex("res://ui/assets/dark/%s.png" % String(ax.icon))
		ico.custom_minimum_size = Vector2(28, 28)
		ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ico.modulate = Color(0.32, 0.42, 0.28, 1.0 if is_ok else 0.52)
		row.add_child(ico)
		var name_l := Label.new()
		name_l.text = "%s  ·  %s" % [String(ax.name), String(ax.role)]
		name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		Data.style_label(name_l, 13, Data.INK if is_ok else Data.MUTED, 600)
		row.add_child(name_l)

		var minus := Button.new()
		minus.text = "−"
		minus.custom_minimum_size = Vector2(32, 30)
		minus.disabled = not bool(ax.canDecrease)
		Data.style_button_font(minus, 16, 600)
		Data.apply_button_style(minus, Color("#e5eacd"), Color("#cddcb6"), Color("#bfd0a6"), Color("#83946b"), Data.INK, 6, 0, 1, 0, 0)
		var sid := String(ax.id)
		minus.pressed.connect(func(): _edit(func(d: Dictionary): d.training[sid] = int(d.training[sid]) - 1))
		row.add_child(minus)
		var val_l := Label.new()
		val_l.text = "%d / %d" % [int(ax.value), int(ax.cap)]
		val_l.custom_minimum_size = Vector2(64, 24)
		val_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		Data.style_label(val_l, 14, Data.INK, 600)
		row.add_child(val_l)
		var plus := Button.new()
		plus.text = "＋"
		plus.custom_minimum_size = Vector2(32, 30)
		plus.disabled = not bool(ax.canIncrease)
		Data.style_button_font(plus, 15, 600)
		Data.apply_button_style(plus, Color("#e5eacd"), Color("#cddcb6"), Color("#bfd0a6"), Color("#83946b"), Data.INK, 6, 0, 1, 0, 0)
		plus.pressed.connect(func(): _edit(func(d: Dictionary): d.training[sid] = int(d.training[sid]) + 1))
		row.add_child(plus)

		var reason := Label.new()
		var rtxt := String(ax.reason)
		if rtxt == "":
			rtxt = String(ax.increaseReason)
		if rtxt == "":
			rtxt = ("距离下个节点还差 %d 点" % (int(ax.next) - int(ax.value))) if int(ax.next) > 0 else "当前节点已完成"
		reason.text = rtxt
		Data.style_label(reason, 11, Data.MUTED, 400)
		av.add_child(reason)

	# Secondary system dropdown
	_sec_opt.clear()
	var sel_sec := 0
	for i in prev.secondaryOptions.size():
		var opt: Dictionary = prev.secondaryOptions[i]
		_sec_opt.add_item(String(opt.name))
		_sec_opt.set_item_metadata(i, String(opt.id))
		if String(opt.id) == String(_draft.secondarySystem):
			sel_sec = i
	if _sec_opt.item_count > 0:
		_sec_opt.selected = sel_sec

	# Element buttons
	for ch in _els_box.get_children():
		ch.queue_free()
	var cur_els: Array = _draft.branches.yuling
	var el_lim: int = int(prev.elementLimit)
	for eo in prev.elementOptions:
		var eid := String(eo.id)
		var is_on := cur_els.has(eid)
		var eb := Button.new()
		eb.text = String(eo.name)
		eb.custom_minimum_size = Vector2(44, 34)
		Data.style_button_font(eb, 12, 500)
		if is_on:
			Data.apply_button_style(eb, Data.SAGE, Data.SAGE_HOVER, Data.SAGE_DARK, Data.SAGE_DARK, Data.PAPER, 6, 1, 1, 10, 4)
		else:
			Data.apply_button_style(eb, Color("#e7ebd4"), Color("#d6dec0"), Color("#c8d2af"), Color("#8c9b75"), Data.INK, 6, 1, 1, 10, 4)
		eb.pressed.connect(func():
			_edit(func(d: Dictionary):
				var arr: Array = d.branches.yuling
				if arr.has(eid):
					if arr.size() > 1:
						arr.erase(eid)
				elif el_lim == 1:
					d.branches.yuling = [eid]
				else:
					if arr.size() < el_lim:
						arr.append(eid)
					else:
						d.branches.yuling = [arr[0], eid]
			)
		)
		_els_box.add_child(eb)

	# Attributes diff list
	for ch in _attr_box.get_children():
		ch.queue_free()
	var attrs_def := [
		["attack", "攻击"], ["defense", "防御"], ["maxHealth", "最大生命"],
		["speed", "速度"], ["mind", "心灵强度"],
	]
	for ad in attrs_def:
		var k := String(ad[0])
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		_attr_box.add_child(row)
		var dl := Label.new()
		dl.text = String(ad[1])
		dl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		Data.style_label(dl, 12, Data.INK, 400)
		row.add_child(dl)
		var dv := Label.new()
		dv.text = "%.1f" % float(prev.attributes[k])
		Data.style_label(dv, 13, Data.INK, 600)
		row.add_child(dv)
		var diff_v := float(prev.attributeDiff[k])
		var dd := Label.new()
		dd.custom_minimum_size = Vector2(56, 18)
		dd.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		if absf(diff_v) > 0.001:
			dd.text = ("%+.1f" % diff_v)
			Data.style_label(dd, 12, Data.SAGE if diff_v > 0.0 else Data.DANGER, 600)
		else:
			dd.text = "—"
			Data.style_label(dd, 12, Data.MUTED, 400)
		row.add_child(dd)
		var line := ColorRect.new()
		line.color = Color(0.72, 0.75, 0.62, 0.65)
		line.custom_minimum_size = Vector2(0, 1)
		_attr_box.add_child(line)

	var new_names: Array = []
	for nn in prev.newlyUnlocked:
		new_names.append(String(nn.name))
	_new_nodes_lbl.text = "、".join(new_names) if not new_names.is_empty() else "暂无新增节点"
	var lost_names: Array = []
	for ln in prev.lost:
		lost_names.append(String(ln.name))
	_lost_nodes_lbl.text = "、".join(lost_names) if not lost_names.is_empty() else "暂无失效节点"
	var all_names: Array = []
	for an in prev.nodes:
		if bool(an.unlocked):
			all_names.append(String(an.name))
	_all_nodes_lbl.text = "、".join(all_names) if not all_names.is_empty() else "尚未解锁节点"

	# Errors
	if prev.errors.is_empty():
		_err_panel.visible = false
	else:
		_err_panel.visible = true
		var msgs: Array = []
		for er in prev.errors:
			msgs.append("· " + String(er.message))
		_err_lbl.text = "应用前需要处理：\n" + "\n".join(msgs)

	_undo_btn.disabled = _undo.is_empty()
	_dirty_hint.text = "编辑不会覆盖已保存方案" if _dirty else "当前方案没有未应用修改"
	_save_btn.disabled = not _dirty or not bool(prev.valid)
