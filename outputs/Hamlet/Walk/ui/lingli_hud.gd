extends CanvasLayer

const Data = preload("res://ui/lingli_data.gd")
const Widgets = preload("res://ui/lingli_widgets.gd")
const AtlasPanelScript = preload("res://ui/lingli_atlas_panel.gd")
const BuildModalScript = preload("res://ui/lingli_build_modal.gd")

var _host: Node = null
var _mode: String = "march"
var _ready_ui: bool = false
var _state: Dictionary = {}
var _sfx: AudioStreamPlayer

# Persistent corner HUD controls
var _hud_root: Control
var _interactive_panels: Array = []
var _region_lbl: Label
var _coord_lbl: Label
var _hp_bar: Gauge
var _sp_bar: Gauge
var _st_bar: Gauge
var _hp_val: Label
var _sp_val: Label
var _st_val: Label
var _enemy_panel: PanelContainer
var _enemy_name: Label
var _enemy_bar: Gauge
var _status_pill: PanelContainer
var _status_lbl: Label
var _mini_map: Widgets.WorldMapCanvas
var _mini_region_btn: Button
var _quick_box: HBoxContainer
var _hints_panel: PanelContainer
var _hints_visible: bool = false

# Full-screen modals
var _atlas_panel: Control
var _build_modal: Control
var _map_modal: Control
var _map_canvas: Widgets.WorldMapCanvas
var _map_sel_title: Label
var _map_sel_meta: Label
var _map_sel_desc: Label
var _map_fields_chk: CheckButton
var _cur_player_x: float = 0.0
var _cur_player_d: float = 0.0
var _cur_player_yaw: float = 0.0

func _init() -> void:
	layer = 20

func setup(host_node: Node, mode_name: String) -> void:
	_host = host_node
	_mode = mode_name
	if DisplayServer.get_name() == "headless":
		visible = false
		return
	_state = Data.load_state()
	_sfx = AudioStreamPlayer.new()
	add_child(_sfx)
	_build_hud()
	_build_modals()
	_ready_ui = true
	_refresh_quick_slots()

func is_modal_open() -> bool:
	if not _ready_ui:
		return false
	return _atlas_panel.visible or _build_modal.visible or _map_modal.visible

func is_point_on_hud(pos: Vector2) -> bool:
	if not _ready_ui or not visible:
		return false
	if is_modal_open():
		return true
	for ctrl in _interactive_panels:
		if is_instance_valid(ctrl) and ctrl.is_visible_in_tree():
			if ctrl.get_global_rect().has_point(pos):
				return true
	return false

func _open_atlas() -> void:
	_build_modal.visible = false
	_map_modal.visible = false
	_atlas_panel.open_panel()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _open_build() -> void:
	_atlas_panel.visible = false
	_map_modal.visible = false
	_build_modal.open_modal()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _open_map() -> void:
	if _mode != "march":
		return
	_atlas_panel.visible = false
	_build_modal.visible = false
	_map_canvas.update_player(_cur_player_x, _cur_player_d, _cur_player_yaw)
	_map_modal.visible = true
	_select_map_marker({})
	_map_canvas.focus_point(Vector2(_cur_player_x,_cur_player_d))
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _close_all_modals() -> void:
	_atlas_panel.visible = false
	_build_modal.visible = false
	_map_modal.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func handle_input(ev: InputEvent) -> bool:
	if not _ready_ui or not visible:
		return false
	if ev is InputEventKey and ev.pressed and not ev.echo:
		if ev.keycode == KEY_TAB or ev.keycode == KEY_U:
			if _atlas_panel.visible:
				_close_all_modals()
			else:
				_open_atlas()
			return true
		if ev.keycode == KEY_K:
			if _build_modal.visible:
				_close_all_modals()
			else:
				_open_build()
			return true
		if ev.keycode == KEY_M and _mode == "march":
			if _map_modal.visible:
				_close_all_modals()
			else:
				_open_map()
			return true
		if ev.keycode == KEY_F1 and not is_modal_open():
			_hints_visible = not _hints_visible
			if _hints_panel != null:
				_hints_panel.visible = _hints_visible
			return true
		if _atlas_panel.visible:
			return _atlas_panel.handle_key(ev)
		if _build_modal.visible:
			if ev.keycode == KEY_ESCAPE:
				_close_all_modals()
				return true
			return true
		if _map_modal.visible:
			if ev.keycode == KEY_ESCAPE:
				_close_all_modals()
				return true
			return true
	return false

func _process(_dt: float) -> void:
	if not _ready_ui or _host == null:
		return
	if _mode == "march":
		var hide_it: bool = bool(_host.touring) or bool(_host.film) or not _host.ui.visible
		visible = not hide_it
	else:
		var hide_v: bool = bool(_host.test) or bool(_host.vista) or not _host.ui.visible
		visible = not hide_v
	if _hud_root != null:
		_hud_root.visible = not is_modal_open()

func sync_march(host: Node, _dt: float) -> void:
	if not _ready_ui or not visible:
		return
	var ppos: Vector3 = host.player.position
	_cur_player_x = ppos.x
	_cur_player_d = -ppos.z
	_cur_player_yaw = float(host.yaw)
	_region_lbl.text = Data.region_name(_cur_player_x, _cur_player_d)
	_coord_lbl.text = "X %.0f · D %.0f" % [_cur_player_x, _cur_player_d]

	var hp_i := clampi(int(host.hp), 0, 100)
	_hp_bar.set_ratio(float(hp_i) / 100.0)
	_hp_val.text = str(hp_i)
	var sp_i := clampi(int(_state.status.get("spirit", 72)), 0, 100)
	_sp_bar.set_ratio(float(sp_i) / 100.0)
	_sp_val.text = str(sp_i)
	var st_i := clampi(int(_state.status.get("stamina", 64)), 0, 100)
	_st_bar.set_ratio(float(st_i) / 100.0)
	_st_val.text = str(st_i)

	if _mini_map != null:
		_mini_map.update_player(_cur_player_x, _cur_player_d, _cur_player_yaw)
	if _map_modal.visible and _map_canvas != null:
		_map_canvas.update_player(_cur_player_x, _cur_player_d, _cur_player_yaw)

	var aim = host.aim
	if aim != null:
		_enemy_panel.visible = true
		var ename := "训练靶" if bool(aim.get("dev_dummy", false)) else ("霜鬃狼王" if bool(aim.boss) else "荒原狼")
		_enemy_name.text = "%s    %d / %d" % [ename, int(aim.hp), int(aim.full)]
		_enemy_bar.set_ratio(float(aim.hp) / maxf(1.0, float(aim.full)))
	else:
		_enemy_panel.visible = false

	var st_txt := String(host.status.text)
	if st_txt != "":
		_status_pill.visible = true
		_status_lbl.text = st_txt
	else:
		_status_pill.visible = false

func sync_village(host: Node, _dt: float) -> void:
	if not _ready_ui or not visible:
		return
	var ppos: Vector3 = host.p.position
	_cur_player_x = ppos.x
	_cur_player_d = -ppos.z
	var loc := "听溪村落"
	if String(host.last_name) != "":
		loc = String(host.last_name)
	elif ppos.z < -21.0:
		loc = "村北山门"
	_region_lbl.text = loc
	_coord_lbl.text = "X %.0f · Z %.0f" % [ppos.x, ppos.z]

	var hp_i := clampi(int(host.wild.hp), 0, 100)
	_hp_bar.set_ratio(float(hp_i) / 100.0)
	_hp_val.text = str(hp_i)
	var sp_i := clampi(int(_state.status.get("spirit", 72)), 0, 100)
	_sp_bar.set_ratio(float(sp_i) / 100.0)
	_sp_val.text = str(sp_i)
	var st_i := clampi(int(_state.status.get("stamina", 64)), 0, 100)
	_st_bar.set_ratio(float(st_i) / 100.0)
	_st_val.text = str(st_i)

	_enemy_panel.visible = false
	var utxt := String(host.ui.text)
	if utxt.contains("接取") or utxt.contains("已接取"):
		_status_pill.visible = true
		_status_lbl.text = utxt
	else:
		_status_pill.visible = false

const INK := Color("#102b2be8")
const GOLD := Color("#f5d794")
const MINT := Color("#99decb")
const EDGE := Color("#e7d29c66")

func box(parent, vertical=false, gap=9):
	var b: BoxContainer = VBoxContainer.new() if vertical else HBoxContainer.new()
	parent.add_child(b)
	b.add_theme_constant_override("separation",gap)
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return b

func card(parent):
	var c := PanelContainer.new()
	parent.add_child(c)
	c.add_theme_stylebox_override("panel", Data.make_panel_box(INK,EDGE,1,16,3))
	return c

func label(parent,txt,fs=14,col=Data.PAPER):
	var l := Label.new()
	parent.add_child(l)
	l.text=txt
	Data.style_label(l,fs,col,500)
	return l

func action(parent,txt,cb,r=10):
	var b := Button.new()
	parent.add_child(b)
	b.text=txt
	Data.style_button_font(b,14,500)
	Data.apply_button_style(b,INK,Color("#325655"),Color("#507668"),EDGE,Data.PAPER,r,0,1,10,7)
	b.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	b.pressed.connect(cb)
	return b

func dock(c,p,x,y):
	c.set_anchors_and_offsets_preset(p,Control.PRESET_MODE_MINSIZE)
	c.position+=Vector2(x,y)
	if p in [Control.PRESET_BOTTOM_RIGHT,Control.PRESET_BOTTOM_LEFT,Control.PRESET_CENTER_BOTTOM]:
		c.grow_vertical=Control.GROW_DIRECTION_BEGIN
	if p==Control.PRESET_BOTTOM_RIGHT:
		c.grow_horizontal=Control.GROW_DIRECTION_BEGIN
	if p in [Control.PRESET_CENTER_TOP,Control.PRESET_CENTER_BOTTOM]:
		c.grow_horizontal=Control.GROW_DIRECTION_BOTH

class Gauge extends Control:
	var ratio := 1.
	var tint:Color
	func set_ratio(v):
		if ratio!=v:
			ratio=clampf(v,0,1)
			queue_redraw()
	func _draw():
		var a:=Vector2(3,size.y*.5)
		var d:=Vector2(size.x-6,0)
		draw_line(a,a+d,Color("#ffffff29"),6,true)
		draw_line(a,a+d*ratio,tint,6,true)
		for i in range(1,4):
			var pt:=a+d*i*.25
			draw_line(pt-Vector2(0,3),pt+Vector2(0,3),Color("#12393377"),1.)

func meter(parent,tint,w=138):
	var bar:=Gauge.new()
	bar.tint=tint
	bar.custom_minimum_size=Vector2(w,10)
	parent.add_child(bar)
	return bar

func _build_hud():
	_hud_root=Control.new()
	add_child(_hud_root)
	_hud_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_hud_root.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var profile=card(_hud_root)
	var row=box(profile,false,14)
	var portrait=action(row,"",_open_atlas,42)
	portrait.custom_minimum_size=Vector2(76,76)
	portrait.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	var av=Widgets.XiaoheiAvatar.new()
	av.compact=true
	portrait.add_child(av)
	av.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	av.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var info=box(row,true,2)
	var bars=[]
	var nums=[]
	for item in [["气血",Color("#fcaa89")],["灵力",MINT],["体力",GOLD]]:
		var line=box(info)
		label(line,item[0],13)
		bars.append(meter(line,item[1]))
		var n=label(line,"100",13,item[1])
		n.custom_minimum_size.x=30
		n.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
		nums.append(n)
	_hp_bar=bars[0]
	_sp_bar=bars[1]
	_st_bar=bars[2]
	_hp_val=nums[0]
	_sp_val=nums[1]
	_st_val=nums[2]
	dock(profile,Control.PRESET_TOP_LEFT,26,24)
	_interactive_panels.append(profile)
	var left=box(_hud_root,true,6)
	if _mode=="march":
		_mini_map=Widgets.WorldMapCanvas.new()
		_mini_map.mini_mode=true
		_mini_map.texture_repeat=CanvasItem.TEXTURE_REPEAT_DISABLED
		_mini_map.custom_minimum_size=Vector2(178,178)
		_mini_map.size_flags_horizontal=Control.SIZE_SHRINK_CENTER
		left.add_child(_mini_map)
		_mini_map.gui_input.connect(func(ev):
			if ev is InputEventMouseButton and ev.pressed and ev.button_index==MOUSE_BUTTON_LEFT:
				_open_map()
		)
		_interactive_panels.append(_mini_map)
	var loc=box(card(left),true,0)
	_region_lbl=label(loc,"",18,GOLD)
	_coord_lbl=label(loc,"",12,MINT)
	for l in [_region_lbl,_coord_lbl]:
		l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		l.custom_minimum_size.x=148
	dock(left,Control.PRESET_BOTTOM_LEFT,26,-24)
	var right=box(_hud_root,true,12)
	right.minimum_size_changed.connect(func(): right.reset_size())
	_hints_panel=card(right)
	label(_hints_panel,"WASD  移动    Shift  疾行    空格  闪避    左键  齐射    1–8  地点    H  溪谷" if _mode=="march" else "WASD  移动    V  全景    N  昼夜    B  狼王    Esc  释放鼠标")
	_hints_panel.visible=_hints_visible
	_quick_box=box(right)
	_quick_box.alignment=BoxContainer.ALIGNMENT_END
	_quick_box.size_flags_horizontal=Control.SIZE_SHRINK_END
	var keys=box(right)
	keys.size_flags_horizontal=Control.SIZE_SHRINK_END
	action(keys,"Tab   图谱",_open_atlas)
	action(keys,"K   修行",_open_build)
	if _mode=="march": action(keys,"M   舆图",_open_map)
	action(keys,"F1   键位",_toggle_hints)
	_interactive_panels.append_array([keys,_quick_box])
	dock(right,Control.PRESET_BOTTOM_RIGHT,-26,-24)
	_enemy_panel=card(_hud_root)
	var enemy=box(_enemy_panel,true)
	_enemy_name=label(enemy,"",17)
	_enemy_name.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	_enemy_bar=meter(enemy,Color("#fc9777"),310)
	dock(_enemy_panel,Control.PRESET_CENTER_TOP,0,28)
	_enemy_panel.hide()
	_status_pill=card(_hud_root)
	_status_lbl=label(_status_pill,"",15,GOLD)
	dock(_status_pill,Control.PRESET_CENTER_BOTTOM,0,-42)
	_status_pill.hide()

func _toggle_hints():
	_hints_visible=not _hints_visible
	_hints_panel.visible=_hints_visible

func _refresh_quick_slots():
	for child in _quick_box.get_children():
		_quick_box.remove_child(child)
		child.queue_free()
	for sid in _state.slots.slice(0,2)+["lock"]:
		var b=action(_quick_box,"",func():
			_open_atlas()
			_atlas_panel.select_rune(sid,false)
		,30)
		Data.apply_button_style(b,Data.PAPER,GOLD,MINT,INK,INK,28,2,2,0,0)
		b.custom_minimum_size=Vector2(56,56)
		if sid=="lock":
			b.disabled=true
			b.add_theme_stylebox_override("disabled",b.get_theme_stylebox("normal"))
			b.modulate.a=.74
		var icon:=TextureRect.new()
		b.add_child(icon)
		icon.texture=Data.get_tex("res://ui/assets/dark/%s.png"%sid)
		icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.mouse_filter=Control.MOUSE_FILTER_IGNORE
		icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT,Control.PRESET_MODE_MINSIZE,11)
		icon.modulate=Color.WHITE



func _build_modals() -> void:
	# Atlas panel
	_atlas_panel = AtlasPanelScript.new()
	_atlas_panel.setup(_state, _sfx)
	_atlas_panel.closed.connect(_close_all_modals)
	_atlas_panel.open_build_requested.connect(_open_build)
	_atlas_panel.state_changed.connect(_refresh_quick_slots)
	add_child(_atlas_panel)

	# Build modal
	_build_modal = BuildModalScript.new()
	_build_modal.setup(_state, _sfx)
	_build_modal.closed.connect(func():
		_build_modal.visible = false
		if not _atlas_panel.visible and not _map_modal.visible:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	)
	_build_modal.build_saved.connect(func(pid: String, rev: int):
		if _atlas_panel.visible:
			_atlas_panel.show_toast("已保存 %s 方案（v%d）" % [String(Data.PROFILES[pid].name), rev])
	)
	add_child(_build_modal)

	_map_modal=ColorRect.new()
	_map_modal.color=Color("#081d20d9")
	add_child(_map_modal)
	_map_modal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_map_modal.hide()
	var center:=CenterContainer.new()
	_map_modal.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var page=box(card(center),true,12)
	var header=box(page,false,10)
	var title=label(header,"青岚溪谷   /   舆图",23,GOLD)
	title.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	action(header,"－",func(): _map_canvas.set_zoom(_map_canvas.zoom*.8))
	var mag=label(header,"100%",15)
	mag.custom_minimum_size.x=50
	mag.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	action(header,"＋",func(): _map_canvas.set_zoom(_map_canvas.zoom*1.25))
	action(header,"全境",func(): _map_canvas.set_zoom(1.))
	action(header,"我的位置",func():
		_map_canvas.set_zoom(2.)
		_map_canvas.focus_point(Vector2(_cur_player_x,_cur_player_d))
		_select_map_marker({})
	)
	action(header,"Esc   返回",_close_all_modals)
	var body=box(page,false,20)
	_map_canvas=Widgets.WorldMapCanvas.new()
	body.add_child(_map_canvas)
	_map_canvas.clip_contents=true
	_map_canvas.zoom_changed.connect(func(v): mag.text="%d%%"%roundi(v*100))
	_map_canvas.marker_selected.connect(_select_map_marker)
	var resize_map=func():
		var s=clampf(minf(center.size.y-150,center.size.x-390),310,980)
		_map_canvas.custom_minimum_size=Vector2(s,s)
	center.resized.connect(resize_map)
	resize_map.call()
	var side=box(body,true,10)
	side.custom_minimum_size.x=296
	_map_sel_title=label(side,"",26,GOLD)
	_map_sel_meta=label(side,"",14,MINT)
	_map_sel_desc=label(side,"",15)
	_map_sel_desc.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	_map_sel_desc.custom_minimum_size.y=58
	side.add_child(HSeparator.new())
	var line=box(side)
	var index=label(line,"地点索引",16,GOLD)
	index.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_map_fields_chk=CheckButton.new()
	line.add_child(_map_fields_chk)
	_map_fields_chk.text="平地"
	Data.style_button_font(_map_fields_chk,14,500)
	_map_fields_chk.button_pressed=true
	_map_fields_chk.toggled.connect(func(on):
		_map_canvas.show_fields=on
		_map_canvas.queue_redraw()
	)
	var scroll:=ScrollContainer.new()
	scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	side.add_child(scroll)
	var list=box(scroll,true,5)
	list.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	for m in Data.SITES+Data.LANDMARKS:
		var kind={"city":"城镇","forest":"林地","meadow":"草甸","landmark":"地标"}[m.kind]
		var b=action(list,kind+"     "+m.name,func():
			_select_map_marker(m)
			_map_canvas.focus_point(Vector2(m.x,m.d))
		)
		b.alignment=HORIZONTAL_ALIGNMENT_LEFT
		_places[m.name]=b
	label(page,"北向上      ·      滚轮缩放      ·      放大后拖动      ·      点击地标查看详情",14,MINT)

var _places:Dictionary={}
const NOTES={
	"青松城":"西南城内，摊街围着广场展开，沿街可入三层民居。",
	"北部雪山垭口":"迎风坡碎岩裸露，山口背风处积着厚雪。",
	"西岭峡谷":"河水沿两级断崖跌落。循水声可见跨河拱桥，崖下有一条穿山洞道。",
	"西南湿地栈桥":"沿泥径走到岸边，两岸之间架着木栈桥。",
	"风车磨坊":"顺着麦田间的小路走，便能到达风车下的磨坊。",
	"北隘":"北部高地的山口，两侧山岭之间是一片宽阔平地。"
}

func _select_map_marker(m:Dictionary):
	var here=m.is_empty()
	var name_text=String(m.get("name",""))
	_map_canvas.selected_name=name_text
	_map_canvas.queue_redraw()
	for key in _places:
		_places[key].add_theme_color_override("font_color",GOLD if key==name_text else Data.PAPER)
		_places[key].text=("◆  " if key==name_text else "")+_places[key].text.trim_prefix("◆  ")
	if here:
		_map_sel_title.text=Data.region_name(_cur_player_x,_cur_player_d)
		_map_sel_meta.text="当前位置     X %.0f    D %.0f"%[_cur_player_x,_cur_player_d]
		_map_sel_desc.text="白色箭头指向当前朝向。选择地图上的标记，查看它与你的距离。"
		return
	var diff=Vector2(m.x-_cur_player_x,m.d-_cur_player_d)
	var bearing=["北","东北","东","东南","南","西南","西","西北"][posmod(roundi(atan2(diff.x,diff.y)*4/PI),8)]
	_map_sel_title.text=name_text
	_map_sel_meta.text=("就在脚下" if diff.length()<1 else "%s   %.0f 米"%[bearing,diff.length()])+"      X %.0f   D %.0f"%[m.x,m.d]
	_map_sel_desc.text=NOTES.get(name_text,m.desc)

