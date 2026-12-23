extends RefCounted

const Data = preload("res://ui/lingli_data.gd")

# ---------- XiaoheiAvatar ----------
class XiaoheiAvatar extends Control:
	var compact: bool = false
	var _time: float = 0.0
	var _hover: bool = false
	var _talk_timer: float = 0.0
	var _line_idx: int = 0
	const LINES := ["嗯？叫我吗？", "我在听。", "休息一下也没关系。", "再试试，一定可以的。"]
	signal poked(message: String)

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	func _ready() -> void:
		mouse_entered.connect(func(): _hover = true)
		mouse_exited.connect(func(): _hover = false)

	func _gui_input(ev: InputEvent) -> void:
		if compact:
			return
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			var line := String(LINES[_line_idx % LINES.size()])
			_line_idx += 1
			_talk_timer = 2.6
			poked.emit(line)
			accept_event()

	func _process(dt: float) -> void:
		_time += dt
		if _talk_timer > 0.0:
			_talk_timer = maxf(0.0, _talk_timer - dt)
		queue_redraw()

	func _draw() -> void:
		var w := size.x
		var h := size.y
		if w <= 2.0 or h <= 2.0:
			return
		if compact:
			var c := size * 0.5
			var rad := minf(w, h) * 0.46
			draw_circle(c, rad, Data.PAPER)
			draw_arc(c, rad, 0.0, TAU, 36, Data.INK, 2.4, true)
			var sc := rad / 74.0
			draw_set_transform(c - Vector2(113.0, 88.0) * sc, 0.0, Vector2(sc, sc))
			_draw_cat_head_only()
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			return
		var sc := minf(w / 220.0, h / 180.0)
		var ox := (w - 220.0 * sc) * 0.5
		var oy := (h - 180.0 * sc) * 0.5
		var bob := (-4.0 * sc if _hover else sin(_time * 1.9) * 1.5 * sc)
		var rot := -0.045 if _hover else 0.0
		var pivot := Vector2(ox + 110.0 * sc, oy + 100.0 * sc)
		draw_set_transform_matrix(Transform2D(rot, pivot + Vector2(0.0, bob)).scaled_local(Vector2(sc, sc)).translated_local(Vector2(-110.0, -100.0)))
		_draw_cat_full()
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		if _talk_timer > 0.0 or _hover:
			var txt := String(LINES[maxi(0, _line_idx - 1) % LINES.size()]) if _talk_timer > 0.0 else "嗯？"
			var font := Data.get_font(400)
			var fsz := 12
			var ts := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz)
			var bw := ts.x + 20.0
			var bh := 28.0
			var bx := clampf(w - bw + 8.0, 4.0, w - bw + 12.0)
			var by := 2.0
			var sb := StyleBoxFlat.new()
			sb.bg_color = Data.PAPER
			sb.border_color = Data.LINE
			sb.set_border_width_all(2)
			sb.corner_radius_top_left = 10
			sb.corner_radius_top_right = 10
			sb.corner_radius_bottom_right = 10
			sb.corner_radius_bottom_left = 2
			draw_style_box(sb, Rect2(bx, by, bw, bh))
			draw_string(font, Vector2(bx + 10.0, by + bh * 0.5 + 4.5), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, Data.INK)

	func _draw_cat_eyes(blink_scale: float) -> void:
		for eye in [[Vector2(88.0, 89.0), Vector2(92.0, 91.0)], [Vector2(139.0, 89.0), Vector2(135.0, 91.0)]]:
			var ec: Vector2 = eye[0]
			var pc: Vector2 = eye[1]
			var sclera := Data.ellipse_pts(ec, 16.0, maxf(1.6, 20.0 * blink_scale), 20)
			draw_colored_polygon(sclera, Color("#e0e9ba"))
			if blink_scale > 0.25:
				var pupil := Data.ellipse_pts(pc, 6.0, maxf(1.2, 11.0 * blink_scale), 16)
				draw_colored_polygon(pupil, Color("#30463c"))

	func _draw_cat_head_only() -> void:
		var cat := Color("#30463c")
		var ear_in := Color("#637564")
		var head := PackedVector2Array()
		head.append_array([Vector2(62, 91), Vector2(64, 30), Vector2(92, 51)])
		head.append_array(Data.quad_pts(Vector2(92, 51), Vector2(114, 42), Vector2(134, 50), 6))
		head.append_array([Vector2(163, 29), Vector2(164, 93)])
		head.append_array(Data.cubic_pts(Vector2(164, 93), Vector2(161, 121), Vector2(138, 136), Vector2(111, 136), 8))
		head.append_array(Data.cubic_pts(Vector2(111, 136), Vector2(83, 136), Vector2(61, 120), Vector2(62, 91), 8))
		draw_colored_polygon(head, cat)
		draw_colored_polygon(PackedVector2Array([Vector2(72, 47), Vector2(89, 59), Vector2(72, 65)]), ear_in)
		draw_colored_polygon(PackedVector2Array([Vector2(141, 59), Vector2(156, 46), Vector2(155, 65)]), ear_in)
		var bt := fmod(_time, 7.5)
		var bs := 0.08 if (bt > 3.2 and bt < 3.42) else 1.0
		_draw_cat_eyes(bs)
		draw_polyline(PackedVector2Array([Vector2(109, 111), Vector2(114, 114), Vector2(119, 111)]), Color("#d8e1bd"), 2.4, true)
		var scarf := PackedVector2Array([Vector2(82, 126), Vector2(134, 125), Vector2(124, 136), Vector2(98, 137)])
		draw_colored_polygon(scarf, Color("#83b6ad"))

	func _draw_cat_full() -> void:
		var cat := Color("#30463c")
		var ear_in := Color("#637564")
		draw_colored_polygon(Data.ellipse_pts(Vector2(111, 161), 65.0, 9.0, 24), Color(0.38, 0.49, 0.34, 0.16))
		# Tail
		var tail := PackedVector2Array()
		tail.append_array(Data.cubic_pts(Vector2(140, 133), Vector2(195, 131), Vector2(194, 89), Vector2(170, 97), 10))
		tail.append_array(Data.cubic_pts(Vector2(170, 97), Vector2(155, 102), Vector2(169, 117), Vector2(177, 108), 8))
		draw_polyline(tail, cat, 13.0, true)
		draw_circle(tail[tail.size() - 1], 6.5, cat)
		# Body & legs
		var body := PackedVector2Array()
		body.append_array(Data.quad_pts(Vector2(77, 116), Vector2(66, 133), Vector2(71, 156), 6))
		body.append_array(Data.quad_pts(Vector2(71, 156), Vector2(79, 163), Vector2(93, 159), 5))
		body.append_array([Vector2(96, 144), Vector2(103, 161), Vector2(135, 161)])
		body.append_array(Data.quad_pts(Vector2(135, 161), Vector2(150, 141), Vector2(139, 116), 6))
		draw_colored_polygon(body, cat)
		# Head
		var head := PackedVector2Array()
		head.append_array([Vector2(62, 91), Vector2(64, 30), Vector2(92, 51)])
		head.append_array(Data.quad_pts(Vector2(92, 51), Vector2(114, 42), Vector2(134, 50), 6))
		head.append_array([Vector2(163, 29), Vector2(164, 93)])
		head.append_array(Data.cubic_pts(Vector2(164, 93), Vector2(161, 121), Vector2(138, 136), Vector2(111, 136), 8))
		head.append_array(Data.cubic_pts(Vector2(111, 136), Vector2(83, 136), Vector2(61, 120), Vector2(62, 91), 8))
		draw_colored_polygon(head, cat)
		# Ears
		draw_colored_polygon(PackedVector2Array([Vector2(72, 47), Vector2(89, 59), Vector2(72, 65)]), ear_in)
		draw_colored_polygon(PackedVector2Array([Vector2(141, 59), Vector2(156, 46), Vector2(155, 65)]), ear_in)
		# Eyes with blink
		var bt := fmod(_time, 8.0)
		var bs := 0.08 if (bt > 3.55 and bt < 3.72) else 1.0
		_draw_cat_eyes(bs)
		# Mouth
		draw_polyline(PackedVector2Array([Vector2(109, 111), Vector2(114, 114), Vector2(119, 111)]), Color("#d8e1bd"), 2.2, true)
		# Scarf
		var scarf := PackedVector2Array([
			Vector2(80, 130), Vector2(135, 128), Vector2(124, 139), Vector2(104, 138),
			Vector2(96, 156), Vector2(86, 150), Vector2(92, 137)
		])
		draw_colored_polygon(scarf, Color("#83b6ad"))

# ---------- SlantedMeter ----------
class SlantedMeter extends Control:
	var value: float = 0.72:
		set(v):
			value = clampf(v, 0.0, 1.0)
			queue_redraw()
	var target_value: float = 0.72
	var bar_color: Color = Data.BAR_HP:
		set(c):
			bar_color = c
			queue_redraw()
	var skew_px: float = 4.0

	func _init() -> void:
		custom_minimum_size = Vector2(80, 10)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func set_ratio(r: float, immediate: bool = false) -> void:
		target_value = clampf(r, 0.0, 1.0)
		if immediate:
			value = target_value
		queue_redraw()

	func _process(dt: float) -> void:
		if absf(value - target_value) > 0.002:
			value = lerpf(value, target_value, 1.0 - exp(-dt * 12.0))
			queue_redraw()

	func _draw() -> void:
		var w := size.x
		var h := size.y
		var sk := minf(skew_px, h * 0.45)
		var bg_pts := PackedVector2Array([
			Vector2(sk, 0.0), Vector2(w, 0.0),
			Vector2(w - sk, h), Vector2(0.0, h),
		])
		draw_colored_polygon(bg_pts, Color(0.21, 0.31, 0.21, 0.14))
		if value > 0.005:
			var fw := (w - sk) * value
			var fill_pts := PackedVector2Array([
				Vector2(sk, 1.0), Vector2(sk + fw, 1.0),
				Vector2(fw, h - 1.0), Vector2(1.0, h - 1.0),
			])
			draw_colored_polygon(fill_pts, bar_color)
			draw_line(Vector2(sk + fw, 1.0), Vector2(fw, h - 1.0), Color(1, 1, 1, 0.65), 1.6, true)
		Data.draw_closed_outline(self, bg_pts, Color(0.42, 0.49, 0.31, 0.42), 1.2)

# ---------- ForestBackdrop ----------
class ForestBackdrop extends Control:
	var theme_mode: String = "forest":
		set(v):
			theme_mode = v
			queue_redraw()

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var w := size.x
		var h := size.y
		if theme_mode == "white":
			draw_rect(Rect2(Vector2.ZERO, size), Color.WHITE, true)
			return
		if theme_mode == "live":
			draw_rect(Rect2(Vector2.ZERO,size), Color("#1028268c"))
			for i in 72:
				var shade := Color(0.03,0.11,0.12,0.48*pow(1.-i/72.,2.))
				draw_rect(Rect2(0,i*2,w,2),shade)
				draw_rect(Rect2(0,h-2-i*2,w,2),shade)
			return
		# "forest" theme replicating 01-forest-elements.png / index.html landscape SVG
		var sx := w / 1600.0
		var sy := h / 1000.0
		var pt := func(x: float, y: float) -> Vector2: return Vector2(x * sx, y * sy)
		draw_rect(Rect2(Vector2.ZERO, size), Color("#dde5ce"), true)
		# Upper misty hills
		var hill1 := PackedVector2Array([pt.call(0, 0), pt.call(1600, 0), pt.call(1600, 55)])
		for p in [[1250, 95], [1043, 102], [690, 66], [355, 95], [180, 48], [0, 92]]:
			hill1.append(pt.call(p[0], p[1]))
		draw_colored_polygon(hill1, Color("#b5c7a5"))
		var hill2 := PackedVector2Array([pt.call(0, 0), pt.call(383, 0), pt.call(270, 56), pt.call(195, 110), pt.call(88, 195), pt.call(0, 240)])
		draw_colored_polygon(hill2, Color("#8fa97e"))
		# Terracotta landmass sweep
		var terra := PackedVector2Array([pt.call(1600, 0), pt.call(1600, 1000)])
		for p in [[215, 1000], [260, 820], [290, 618], [348, 445], [375, 281], [418, 165], [440, 75], [482, -20], [1600, -20]]:
			terra.append(pt.call(p[0], p[1]))
		draw_colored_polygon(terra, Color("#b88e70"))
		# Contour curves
		var contour_col := Color(0.60, 0.48, 0.35, 0.42)
		var c1 := PackedVector2Array()
		for p in [[537, -10], [492, 115], [435, 266], [398, 415], [376, 581], [344, 790], [329, 1010]]:
			c1.append(pt.call(p[0], p[1]))
		draw_polyline(c1, contour_col, 6.0 * minf(sx, sy), true)
		var c2 := PackedVector2Array()
		for p in [[1120, -10], [990, 85], [934, 164], [912, 265], [774, 389], [860, 495], [903, 588], [855, 760], [878, 1010]]:
			c2.append(pt.call(p[0], p[1]))
		draw_polyline(c2, contour_col, 5.5 * minf(sx, sy), true)
		var c3 := PackedVector2Array()
		for p in [[1610, 210], [1440, 270], [1322, 364], [1220, 430], [1288, 511], [1455, 535], [1610, 569]]:
			c3.append(pt.call(p[0], p[1]))
		draw_polyline(c3, contour_col, 5.5 * minf(sx, sy), true)
		# Lower left rolling meadow & grass leaves
		var low1 := PackedVector2Array([pt.call(0, 1000), pt.call(0, 907), pt.call(180, 875), pt.call(369, 903), pt.call(560, 922), pt.call(769, 1000)])
		draw_colored_polygon(low1, Color("#859e70"))
		var low2 := PackedVector2Array([pt.call(0, 1000), pt.call(0, 966), pt.call(190, 945), pt.call(369, 1000)])
		draw_colored_polygon(low2, Color("#6d885e"))
		var leaves_l := [
			[pt.call(36, 900), pt.call(-4, 830), pt.call(24, 781), pt.call(64, 835)],
			[pt.call(43, 925), pt.call(34, 832), pt.call(87, 798), pt.call(106, 868)],
			[pt.call(72, 939), pt.call(95, 864), pt.call(143, 841), pt.call(128, 912)],
		]
		for lf in leaves_l:
			draw_colored_polygon(PackedVector2Array(lf), Color("#809a6a"))
		# Top right bush cluster
		var tr := PackedVector2Array([pt.call(1600, 0), pt.call(1372, 0), pt.call(1435, 76), pt.call(1497, 135), pt.call(1558, 198), pt.call(1600, 211)])
		draw_colored_polygon(tr, Color("#7f986c"))
		var tr_l := [
			[pt.call(1456, 0), pt.call(1400, 0), pt.call(1395, 96), pt.call(1442, 62)],
			[pt.call(1514, 45), pt.call(1458, 22), pt.call(1427, 48), pt.call(1476, 63)],
			[pt.call(1580, 109), pt.call(1522, 82), pt.call(1490, 117), pt.call(1542, 126)],
		]
		for lf in tr_l:
			draw_colored_polygon(PackedVector2Array(lf), Color("#a7ba8d"))
		# Left cream diamond accent
		draw_colored_polygon(PackedVector2Array([pt.call(31, 362), pt.call(78, 337), pt.call(119, 360), pt.call(77, 383)]), Color(0.94, 0.94, 0.85, 0.78))

# ---------- WuxingAnimatedIcon ----------
class WuxingAnimatedIcon extends Control:
	var element_id: String = "metal":
		set(v):
			element_id = v
			_anim_t = 0.0
			_active = false
			queue_redraw()
	var _anim_t: float = 0.0
	var _idle_t: float = 0.0
	var _active: bool = false
	var _playing: bool = false

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func set_active(on: bool, replay: bool = false) -> void:
		if on and (not _active or replay):
			_playing = true
			_anim_t = 0.0
		_active = on
		if not on:
			_playing = false
		queue_redraw()

	func trigger() -> void:
		_active = true
		_playing = true
		_anim_t = 0.0
		queue_redraw()

	func _process(dt: float) -> void:
		_idle_t += dt
		if _playing:
			_anim_t += dt
			if _anim_t >= 1.65:
				_playing = false
				_anim_t = 1.65
		if _playing or _active:
			queue_redraw()

	func _draw_tex_xform(tex: Texture2D, center: Vector2, sz: Vector2, rot: float, sc: Vector2, alpha: float = 1.0) -> void:
		if tex == null or alpha <= 0.01:
			return
		draw_set_transform(center, rot, sc)
		draw_texture_rect(tex, Rect2(-sz * 0.5, sz), false, Color(1, 1, 1, clampf(alpha, 0.0, 1.0)))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	func _draw() -> void:
		var base_sz := size
		var c := base_sz * 0.5
		var s := minf(base_sz.x, base_sz.y)
		var sq := Vector2(s, s)
		var t := _anim_t if _playing else (1.65 if _active else 0.0)
		var squash := 1.0
		if _playing and t < 0.24:
			var k := t / 0.24
			squash = 1.0 - 0.14 * sin(k * PI)
		var base_sc := Vector2.ONE * squash
		match element_id:
			"earth":
				var tb := Data.get_tex("res://ui/assets/wuxing/earth_base.png")
				var ts := Data.get_tex("res://ui/assets/wuxing/earth_shards.png")
				_draw_tex_xform(tb, c, sq, 0.0, base_sc)
				if _active or _playing:
					var pop := clampf((t - 0.08) / 0.34, 0.0, 1.0)
					var ease_p := 1.0 - pow(1.0 - pop, 3.0)
					var bob := sin(_idle_t * 2.4) * (s * 0.024)
					_draw_tex_xform(ts, c + Vector2(0.0, (1.0 - ease_p) * s * 0.09 + bob), sq, 0.0, Vector2.ONE * lerpf(0.58, 1.0, ease_p), ease_p)
			"fire":
				var tb := Data.get_tex("res://ui/assets/wuxing/fire_base.png")
				var tsw := Data.get_tex("res://ui/assets/wuxing/fire_swoosh.png")
				var tem := Data.get_tex("res://ui/assets/wuxing/fire_embers.png")
				if _playing and t < 0.52:
					var sw := t / 0.52
					_draw_tex_xform(tsw, c, sq, lerpf(-0.9, 0.45, sw), Vector2.ONE * lerpf(0.75, 1.06, sw), sin(sw * PI) * 0.95)
				_draw_tex_xform(tb, c, sq, 0.0, base_sc)
				if _active or _playing:
					var pop := clampf((t - 0.18) / 0.34, 0.0, 1.0)
					var flicker := sin(_idle_t * 3.8) * (s * 0.018)
					_draw_tex_xform(tem, c + Vector2(0.0, flicker), sq, sin(_idle_t * 2.2) * 0.03, Vector2.ONE * lerpf(0.84, 1.0, pop), pop)
			"water":
				var tb := Data.get_tex("res://ui/assets/wuxing/water_base.png")
				var tsp := Data.get_tex("res://ui/assets/wuxing/water_splash.png")
				if _active or _playing:
					var pop := clampf((t - 0.06) / 0.40, 0.0, 1.0)
					var ease_p := 1.0 - pow(1.0 - pop, 3.0)
					var sway := sin(_idle_t * 2.0) * 0.075
					_draw_tex_xform(tsp, c, sq, lerpf(-0.8, sway, ease_p), Vector2.ONE * lerpf(0.65, 1.0, ease_p), ease_p)
				_draw_tex_xform(tb, c, sq, 0.0, base_sc)
			"wood":
				var tb := Data.get_tex("res://ui/assets/wuxing/wood_base.png")
				_draw_tex_xform(tb, c, sq, 0.0, base_sc)
				if _active or _playing:
					var sway := sin(_idle_t * 1.9) * 0.022
					var tv := Data.get_tex("res://ui/assets/wuxing/wood_vine.png")
					var vine_p := clampf((t - 0.12) / 0.42, 0.0, 1.0)
					if tv != null and vine_p > 0.01:
						var th := float(tv.get_height())
						var tw := float(tv.get_width())
						var crop_top := th * (1.0 - vine_p)
						var dst_y := c.y - s * 0.5 + s * (1.0 - vine_p)
						draw_texture_rect_region(tv, Rect2(c.x - s * 0.5, dst_y, s, s * vine_p), Rect2(0.0, crop_top, tw, th * vine_p), Color(1, 1, 1, 1.0))
					var leaves := [["wood_leaf1.png", 0.24], ["wood_leaf2.png", 0.34], ["wood_leaf3.png", 0.44]]
					for lf in leaves:
						var lp := clampf((t - float(lf[1])) / 0.22, 0.0, 1.0)
						if lp > 0.01:
							var ltex := Data.get_tex("res://ui/assets/wuxing/" + String(lf[0]))
							_draw_tex_xform(ltex, c, sq, sway, Vector2.ONE * lerpf(0.68, 1.0, lp), lp)
					var flowers := [["wood_flower1.png", 0.56], ["wood_flower2.png", 0.66]]
					for fl in flowers:
						var fp := clampf((t - float(fl[1])) / 0.24, 0.0, 1.0)
						if fp > 0.01:
							var ftex := Data.get_tex("res://ui/assets/wuxing/" + String(fl[0]))
							_draw_tex_xform(ftex, c, sq, -sway * 1.4, Vector2.ONE * lerpf(0.4, 1.0, 1.0 - pow(1.0 - fp, 2.0)), fp)
			"metal":
				var tb := Data.get_tex("res://ui/assets/wuxing/metal_base.png")
				var tc := Data.get_tex("res://ui/assets/wuxing/metal_coin.png")
				var tsp := Data.get_tex("res://ui/assets/wuxing/metal_sparkles.png")
				var orbit_p := clampf((t - 0.08) / 0.58, 0.0, 1.0)
				var behind := orbit_p < 0.45
				var coin_offset := Vector2.ZERO
				if _playing and orbit_p < 1.0:
					var ang := lerpf(-PI * 0.35, PI * 1.18, orbit_p)
					coin_offset = Vector2(cos(ang) * s * 0.28 + s * 0.14, sin(ang) * s * 0.18 - s * 0.14)
				elif _active:
					coin_offset = Vector2(0.0, sin(_idle_t * 2.2) * s * 0.014)
				if behind and _playing:
					_draw_tex_xform(tc, c + coin_offset, sq, 0.0, Vector2.ONE * lerpf(0.75, 0.96, orbit_p), orbit_p)
				_draw_tex_xform(tb, c, sq, 0.0, base_sc)
				if (_active or _playing) and not (behind and _playing):
					_draw_tex_xform(tc, c + coin_offset, sq, 0.0, Vector2.ONE, 1.0)
				if _active or _playing:
					var sp_cycle := fmod(_idle_t * 0.62, 1.0)
					var drift := Vector2(sp_cycle * s * 0.08, -sp_cycle * s * 0.12)
					var sp_alpha := sin(sp_cycle * PI) * 0.92 * clampf((t - 0.5) / 0.3, 0.0, 1.0)
					_draw_tex_xform(tsp, c + drift, sq, 0.0, Vector2.ONE, sp_alpha)
			_:
				var fallback := Data.get_tex("res://ui/assets/badges/%s.png" % element_id)
				_draw_tex_xform(fallback, c, sq, 0.0, Vector2.ONE)

# ---------- LingliChartCanvas ----------
class LingliChartCanvas extends Control:
	signal rune_selected(rune_id: String)
	signal core_clicked()

	var mode: String = "elements"
	var selected_id: String = "metal"
	var values: Dictionary = {}
	var _nodes: Array = []
	var _core_btn: Button
	var _core_wuxing: WuxingAnimatedIcon
	var _core_tex: TextureRect
	var _core_lbl: Label
	var _resonate_t: float = 0.0
	var _resonating: bool = false
	var _switch_t: float = 0.0
	var _particles: Array = []
	const TILTS := [-4.0, 3.0, -3.0, 4.0, -2.0, 2.0]

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_PASS

	func _ready() -> void:
		_build_core()
		resized.connect(_layout_nodes)
		rebuild()

	func _build_core() -> void:
		_core_btn = Button.new()
		_core_btn.flat = true
		_core_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_core_btn.focus_mode = Control.FOCUS_ALL
		var empty_sb := StyleBoxEmpty.new()
		_core_btn.add_theme_stylebox_override("normal", empty_sb)
		_core_btn.add_theme_stylebox_override("hover", Data.make_panel_box(Color(1, 0.97, 0.87, 0.45), Color.TRANSPARENT, 0, 56, 0, Color.TRANSPARENT, 0, 0))
		_core_btn.add_theme_stylebox_override("pressed", Data.make_panel_box(Color(0.95, 0.92, 0.80, 0.55), Color.TRANSPARENT, 0, 56, 0, Color.TRANSPARENT, 0, 0))
		_core_btn.add_theme_stylebox_override("focus", Data.make_panel_box(Color.TRANSPARENT, Data.GOLD, 2, 56, 0, Color.TRANSPARENT, 0, 0))
		_core_btn.pressed.connect(func(): core_clicked.emit())
		add_child(_core_btn)
		var vb := VBoxContainer.new()
		vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_theme_constant_override("separation", 2)
		_core_btn.add_child(vb)
		var holder := CenterContainer.new()
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(holder)
		_core_wuxing = WuxingAnimatedIcon.new()
		_core_wuxing.custom_minimum_size = Vector2(58, 58)
		holder.add_child(_core_wuxing)
		_core_tex = TextureRect.new()
		_core_tex.custom_minimum_size = Vector2(56, 56)
		_core_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_core_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_core_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.add_child(_core_tex)
		_core_lbl = Label.new()
		_core_lbl.text = "共 鸣"
		_core_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_core_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		Data.style_label(_core_lbl, 12, Data.INK, 500)
		vb.add_child(_core_lbl)

	func set_state(new_mode: String, new_selected: String, new_values: Dictionary, trigger_anim: bool = false) -> void:
		var mode_changed := (mode != new_mode) or _nodes.is_empty()
		mode = new_mode
		selected_id = new_selected
		values = new_values
		if mode_changed:
			_switch_t = 0.0
			rebuild()
		else:
			_update_node_states(trigger_anim)
			_update_core()
			queue_redraw()

	func trigger_resonance() -> void:
		_resonating = true
		_resonate_t = 0.0
		_particles.clear()
		for i in 12:
			var a := float(i) * PI / 6.0
			var dist := 96.0 + float(i % 3) * 28.0
			_particles.append({"dir": Vector2(cos(a), sin(a)), "dist": dist, "delay": float(i % 3) * 0.035})
		if mode == "elements" and _core_wuxing != null:
			_core_wuxing.trigger()
			for entry in _nodes:
				if entry.id == selected_id and entry.wuxing != null:
					entry.wuxing.trigger()
		queue_redraw()

	func rebuild() -> void:
		for entry in _nodes:
			if is_instance_valid(entry.btn):
				entry.btn.queue_free()
		_nodes.clear()
		var ids: Array = Data.ELEMENTS_ORDER if mode == "elements" else Data.SCHOOLS_ORDER
		for i in ids.size():
			var rid: String = String(ids[i])
			var btn := Button.new()
			btn.flat = true
			btn.focus_mode = Control.FOCUS_ALL
			btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			var emp := StyleBoxEmpty.new()
			btn.add_theme_stylebox_override("normal", emp)
			btn.add_theme_stylebox_override("hover", emp)
			btn.add_theme_stylebox_override("pressed", emp)
			btn.add_theme_stylebox_override("focus", Data.make_panel_box(Color.TRANSPARENT, Data.GOLD, 2, 16, 0, Color.TRANSPARENT, 0, 0))
			btn.size = Vector2(96, 102)
			btn.pressed.connect(func(): rune_selected.emit(rid))
			add_child(btn)
			var plaque := Panel.new()
			plaque.name = "Plaque"
			plaque.size = Vector2(68, 68)
			plaque.position = Vector2(14, 4)
			plaque.pivot_offset = Vector2(34, 34)
			plaque.mouse_filter = Control.MOUSE_FILTER_IGNORE
			btn.add_child(plaque)
			var dot := Panel.new()
			dot.size = Vector2(14, 14)
			dot.position = Vector2(58, -5)
			dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
			dot.add_theme_stylebox_override("panel", Data.make_panel_box(Data.GOLD, Color("#f5edcc"), 2, 7, 0, Color.TRANSPARENT, 0, 0))
			plaque.add_child(dot)
			var wx: WuxingAnimatedIcon = null
			var tx: TextureRect = null
			if mode == "elements":
				wx = WuxingAnimatedIcon.new()
				wx.element_id = rid
				wx.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				wx.offset_left = 6; wx.offset_top = 6; wx.offset_right = -6; wx.offset_bottom = -6
				plaque.add_child(wx)
			else:
				tx = TextureRect.new()
				tx.texture = Data.get_tex("res://ui/assets/dark/%s.png" % rid)
				tx.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				tx.offset_left = 10; tx.offset_top = 10; tx.offset_right = -10; tx.offset_bottom = -10
				tx.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				tx.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				tx.mouse_filter = Control.MOUSE_FILTER_IGNORE
				plaque.add_child(tx)
			var lbl_panel := PanelContainer.new()
			lbl_panel.position = Vector2(20, 74)
			lbl_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
			btn.add_child(lbl_panel)
			var lbl := Label.new()
			lbl.text = String(Data.RUNE_DATA[rid].name)
			lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			Data.style_label(lbl, 13, Data.INK, 500)
			lbl_panel.add_child(lbl)
			_nodes.append({
				"id": rid,
				"index": i,
				"btn": btn,
				"plaque": plaque,
				"dot": dot,
				"wuxing": wx,
				"tex": tx,
				"lbl_panel": lbl_panel,
				"lbl": lbl,
				"tilt": float(TILTS[i % TILTS.size()]),
			})
		_update_node_states(false)
		_update_core()
		_layout_nodes()
		queue_redraw()

	func _update_core() -> void:
		if _core_btn == null:
			return
		var col: Color = Data.RUNE_COLORS.get(selected_id, Data.SAGE)
		_core_lbl.add_theme_color_override("font_color", col)
		if mode == "elements":
			_core_wuxing.visible = true
			_core_tex.visible = false
			if _core_wuxing.element_id != selected_id:
				_core_wuxing.element_id = selected_id
			_core_wuxing.set_active(true, false)
		else:
			_core_wuxing.visible = false
			_core_tex.visible = true
			_core_tex.texture = Data.get_tex("res://ui/assets/dark/%s.png" % selected_id)
			_core_tex.modulate = col

	func _update_node_states(trigger_anim: bool) -> void:
		for entry in _nodes:
			var is_sel: bool = (entry.id == selected_id)
			var col: Color = Data.RUNE_COLORS.get(entry.id, Data.SAGE)
			var plaque: Panel = entry.plaque
			var dot: Panel = entry.dot
			var lbl_p: PanelContainer = entry.lbl_panel
			var lbl: Label = entry.lbl
			if is_sel:
				var sb := Data.make_panel_box(Color("#f5edcc"), col, 3, 15, 4, Color(0.20, 0.30, 0.24, 0.22), 0, 0)
				sb.shadow_color = Color(0.77, 0.63, 0.36, 0.55)
				sb.shadow_size = 3
				sb.shadow_offset = Vector2(0, 0)
				plaque.add_theme_stylebox_override("panel", sb)
				plaque.rotation = 0.0
				dot.visible = true
				lbl_p.add_theme_stylebox_override("panel", Data.make_panel_box(col, col, 1, 6, 0, Color.TRANSPARENT, 9, 2))
				lbl.add_theme_color_override("font_color", Color("#fff7df"))
			else:
				var bg := Color("#f3efdc") if mode == "elements" else col
				plaque.add_theme_stylebox_override("panel", Data.make_panel_box(bg, Color("#344b3c"), 2, 15, 4, Color(0.20, 0.30, 0.24, 0.24), 0, 0))
				plaque.rotation = deg_to_rad(entry.tilt)
				dot.visible = false
				lbl_p.add_theme_stylebox_override("panel", Data.make_panel_box(Color("#f3efdce8"), Color(0.49, 0.55, 0.39, 0.40), 1, 6, 0, Color.TRANSPARENT, 9, 2))
				lbl.add_theme_color_override("font_color", Data.INK)
			if entry.wuxing != null:
				entry.wuxing.set_active(is_sel, trigger_anim and is_sel)
			if entry.tex != null:
				entry.tex.modulate = col if is_sel else Data.PAPER
			lbl_p.reset_size()
			var lw := maxf(40.0, lbl_p.get_combined_minimum_size().x)
			lbl_p.position = Vector2((96.0 - lw) * 0.5, 76.0)

	func _chart_metrics() -> Dictionary:
		var s := minf(size.x, size.y)
		var c := size * 0.5 + Vector2(0.0, -s * 0.015)
		return {"center": c, "size": s, "node_r": s * 0.39, "outer_r": s * 0.30}

	func _node_point(idx: int, n: int, c: Vector2, r: float) -> Vector2:
		var a := -PI * 0.5 + float(idx) * TAU / float(n)
		return c + Vector2(cos(a) * r, sin(a) * r)

	func _layout_nodes() -> void:
		if size.x < 10.0 or size.y < 10.0:
			return
		var m := _chart_metrics()
		var c: Vector2 = m.center
		var nr: float = m.node_r
		var n := _nodes.size()
		for entry in _nodes:
			var p := _node_point(entry.index, n, c, nr)
			entry.btn.position = p - Vector2(48.0, 44.0)
		if _core_btn != null:
			var cs := clampf(m.size * 0.165, 84.0, 118.0)
			_core_btn.size = Vector2(cs, cs)
			_core_btn.position = c - Vector2(cs, cs) * 0.5
		queue_redraw()

	func _process(dt: float) -> void:
		var dirty := false
		if _switch_t < 0.35:
			_switch_t += dt
			dirty = true
		if _resonating:
			_resonate_t += dt
			if _resonate_t >= 1.45:
				_resonating = false
				_particles.clear()
			dirty = true
		if dirty:
			queue_redraw()

	func _draw() -> void:
		if size.x < 40.0 or size.y < 40.0:
			return
		var m := _chart_metrics()
		var c: Vector2 = m.center
		var s: float = m.size
		var outer_r: float = m.outer_r
		var ids: Array = Data.ELEMENTS_ORDER if mode == "elements" else Data.SCHOOLS_ORDER
		var n := ids.size()
		var sel_idx := maxi(0, ids.find(selected_id))
		var sel_col: Color = Data.RUNE_COLORS.get(selected_id, Data.SAGE)
		var paper_col := Color("#f1f0d9")
		if _resonating and _resonate_t < 0.55:
			paper_col = paper_col.lerp(Color("#fff9d8"), sin((_resonate_t / 0.55) * PI) * 0.65)
		var line_col := Color(0.55, 0.62, 0.42, 0.52)

		# Shadow under main shape
		var shape := PackedVector2Array()
		if mode == "elements":
			for i in 10:
				var a := -PI * 0.5 + float(i) * PI / 5.0
				var r := outer_r if i % 2 == 0 else outer_r * 0.42
				shape.append(c + Vector2(cos(a) * r, sin(a) * r))
		else:
			for i in n:
				shape.append(_node_point(i, n, c, outer_r))
		var sh_pts := PackedVector2Array()
		for p in shape:
			sh_pts.append(p + Vector2(0.0, 6.0))
		Data.draw_fan(self, c + Vector2(0.0, 6.0), sh_pts, Color(0.39, 0.29, 0.14, 0.13))
		Data.draw_fan(self, c, shape, paper_col)
		Data.draw_closed_outline(self, shape, Color("#617950"), 2.2)

		# Nested grid lines
		if mode == "elements":
			for sc in [0.86, 0.94]:
				var inner := PackedVector2Array()
				for p in shape:
					inner.append(c + (p - c) * sc)
				Data.draw_closed_outline(self, inner, line_col, 1.5)
		else:
			for sc in [0.34, 0.67]:
				var inner := PackedVector2Array()
				for i in n:
					inner.append(_node_point(i, n, c, outer_r * sc))
				Data.draw_closed_outline(self, inner, line_col, 1.5)

		# Radial spokes
		for i in n:
			var tip := _node_point(i, n, c, outer_r)
			draw_line(c, tip, line_col, 1.4, true)

		# Energy polygon (using triangle fan so concave star never breaks)
		var energy := PackedVector2Array()
		for i in n:
			var rid: String = String(ids[i])
			var v: float = float(values.get(rid, 50.0))
			var er := outer_r * (0.17 + (v / 100.0) * 0.69)
			energy.append(_node_point(i, n, c, er))
		var fill_e := Color(sel_col.r, sel_col.g, sel_col.b, 0.16)
		var stroke_e := Color(sel_col.r, sel_col.g, sel_col.b, 0.72)
		Data.draw_fan(self, c, energy, fill_e)
		Data.draw_closed_outline(self, energy, stroke_e, 2.1)
		for p in energy:
			draw_circle(p, 3.6, stroke_e)

		# Highlighted active axis (dashed)
		var axis_end := _node_point(sel_idx, n, c, outer_r * 1.12)
		draw_dashed_line(c, axis_end, Color(sel_col.r, sel_col.g, sel_col.b, 0.62), 2.4, 6.0, true)

		# Center disc and petals
		draw_circle(c, s * 0.088, paper_col)
		var petal_r := s * 0.091
		for i in n:
			var pc := _node_point(i, n, c, petal_r)
			var pcol := sel_col if i == sel_idx else Color(0.73, 0.77, 0.59, 0.58)
			draw_circle(pc, 4.4 if i == sel_idx else 3.2, pcol)

		# Sparkle ornaments
		Data.draw_star_sparkle(self, c + Vector2(-s * 0.22, -s * 0.24), 9.0, Color("#e4ddb8"), Color("#7e895b"))
		Data.draw_star_sparkle(self, c + Vector2(s * 0.22, s * 0.23), 7.0, Color("#e4ddb8"), Color("#7e895b"))

		# Resonance expanding rings & diamond particles
		if _resonating:
			for ring_i in 3:
				var rt := _resonate_t - float(ring_i) * 0.14
				if rt > 0.0 and rt < 1.15:
					var rk := rt / 1.15
					var rr := lerpf(s * 0.09, s * 0.42, 1.0 - pow(1.0 - rk, 2.0))
					var ra := (1.0 - rk) * 0.72
					draw_arc(c, rr, 0.0, TAU, 48, Color(sel_col.r, sel_col.g, sel_col.b, ra), 2.8, true)
			for pt_info in _particles:
				var pt_t := _resonate_t - float(pt_info.delay)
				if pt_t > 0.0 and pt_t < 1.0:
					var pk := pt_t
					var pos: Vector2 = c + pt_info.dir * (float(pt_info.dist) * (1.0 - pow(1.0 - pk, 2.2)) * (s / 620.0))
					var pa := 1.0 - pk
					var pr := lerpf(4.0, 6.2, pk)
					var dpts := PackedVector2Array([
						pos + Vector2(0, -pr), pos + Vector2(pr, 0),
						pos + Vector2(0, pr), pos + Vector2(-pr, 0),
					])
					draw_colored_polygon(dpts, Color(sel_col.r, sel_col.g, sel_col.b, pa))

# ---------- WorldMapCanvas ----------
class WorldMapCanvas extends Control:
	signal marker_selected(info: Dictionary)
	signal zoom_changed(value: float)
	const INK := Color("#112d2b")
	const GOLD := Color("#f4d596")
	const LIGHT := Color("#fff9e5")
	const JADE := Color("#8fdec1")
	var mini_mode := false
	var show_fields := true
	var player_pos := Vector2.ZERO
	var player_yaw := 0.0
	var selected_name := ""
	var zoom := 1.0
	var center := Vector2(.5,.5)
	var _markers: Array = []
	var _labels := {}
	var _hover := ""
	var _press := Vector2.ZERO
	var _origin := Vector2.ZERO
	var _drag := false
	var _held := false
	var _map_texture: Texture2D

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		_markers.append_array(Data.SITES)
		_markers.append_array(Data.LANDMARKS)
		_map_texture = Data.get_tex("res://ui/assets/world_map.jpg")
		mouse_exited.connect(func():
			_hover = ""
			queue_redraw()
		)
		visibility_changed.connect(func(): _held = false)

	func update_player(x: float, d: float, yaw: float) -> void:
		var next := Vector2(x,d)
		if player_pos.distance_squared_to(next) < .04 and absf(yaw-player_yaw)<.002:
			return
		player_pos = next
		player_yaw = yaw
		queue_redraw()

	func _world_to_uv(w: Vector2) -> Vector2:
		var pct := (w-Vector2(Data.WORLD_MIN_X,Data.WORLD_MIN_D))/Data.WORLD_SIZE
		return Vector2(pct.x,1.-pct.y).clamp(Vector2.ZERO,Vector2.ONE)

	func _side() -> float:
		return minf(size.x,size.y)-10.

	func _limit(v: Vector2) -> Vector2:
		var h := Vector2.ONE*.5/zoom
		return v.clamp(h,Vector2.ONE-h)

	func set_zoom(value: float, pivot := Vector2.INF) -> void:
		var delta := Vector2.ZERO if pivot == Vector2.INF else (pivot-size*.5)/maxf(1.,_side())
		var fixed := center+delta/zoom
		zoom = clampf(value,1.,4.)
		center = _limit(fixed-delta/zoom)
		zoom_changed.emit(zoom)
		queue_redraw()

	func focus_point(w: Vector2) -> void:
		center = _limit(_world_to_uv(w))
		queue_redraw()

	func _project(w: Vector2) -> Vector2:
		return size*.5+(_world_to_uv(w)-center)*(_side()*zoom)

	func _at(p: Vector2) -> Dictionary:
		var closest := 15.
		var hit := {}
		for m in _markers:
			var gap := _project(Vector2(m.x,m.d)).distance_to(p)
			if gap < closest:
				closest = gap
				hit = m
		if not hit.is_empty(): return hit
		for m in _markers:
			if _labels.has(m.name) and _labels[m.name].has_point(p): return m
		return {}

	func _gui_input(ev: InputEvent) -> void:
		if mini_mode: return
		if ev is InputEventMouseButton:
			if ev.pressed and ev.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
				set_zoom(zoom*(1.25 if ev.button_index == MOUSE_BUTTON_WHEEL_UP else .8),ev.position)
				accept_event()
			elif ev.button_index == MOUSE_BUTTON_LEFT:
				if ev.pressed:
					_press = ev.position
					_origin = center
					_drag = false
					_held = true
				elif _held:
					_held = false
					if not _drag:
						var info := _at(ev.position)
						if not info.is_empty():
							selected_name = info.name
							marker_selected.emit(info)
							queue_redraw()
				accept_event()
		elif ev is InputEventMouseMotion:
			if _held and ev.position.distance_to(_press)>4.:
				_drag = true
				center = _limit(_origin-(ev.position-_press)/(_side()*zoom))
				queue_redraw()
			var title := String(_at(ev.position).get("name",""))
			if title != _hover:
				_hover = title
				queue_redraw()
			mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if title!="" else (Control.CURSOR_MOVE if zoom>1. else Control.CURSOR_ARROW)

	func _arrow(at: Vector2, scale_px: float) -> void:
		# Camera forward is (-sin(yaw),0,-cos(yaw)); north is screen up.
		var nose := Vector2(-sin(player_yaw),-cos(player_yaw))*scale_px
		var wing := nose.orthogonal()*.76
		var points := PackedVector2Array([at+nose*1.31,at-nose*.91+wing,at-nose*.53,at-nose*.91-wing])
		draw_circle(at,scale_px*1.74,Color("#07242480"))
		draw_colored_polygon(points,Color("#fffdf2"))
		Data.draw_closed_outline(self,points,INK,1.65)
		draw_colored_polygon(PackedVector2Array([points[0],points[1],points[2]]),JADE)

	func _pin(p: Vector2, kind: String, on: bool, small: bool) -> void:
		var c := GOLD if kind=="city" else (Color("#ffab78") if kind=="landmark" else JADE)
		var r := 4. if small else (8. if on else 6.)
		if on:
			draw_circle(p,r+8.,Color("#1328208c"))
			draw_arc(p,r+7.,0,TAU,40,GOLD,1.7,true)
		if kind=="city":
			var points := PackedVector2Array([p+Vector2.UP*r*1.34,p+Vector2.RIGHT*r*1.34,p+Vector2.DOWN*r*1.34,p+Vector2.LEFT*r*1.34])
			draw_colored_polygon(points,c)
			Data.draw_closed_outline(self,points,INK,2.)
		else:
			draw_circle(p,r+2.,INK,true,-1,true)
			draw_circle(p,r,c,true,-1,true)
			if not small:draw_circle(p,2.,INK)

	func _mini() -> void:
		var mid := size*.5
		var r := minf(mid.x,mid.y)-12.
		var uv := _world_to_uv(player_pos)
		var radius := .117
		var vertices := PackedVector2Array()
		var coords := PackedVector2Array()
		for i in 96:
			var v := Vector2.from_angle(i*TAU/96.)
			vertices.append(mid+v*r)
			coords.append(uv+v*radius)
		draw_circle(mid,r+8.,Color("#0d2423d9"),true,-1,true)
		draw_arc(mid,r+7.,0.,TAU,100,Color("#edd9a6b0"),1.,true)
		if _map_texture != null:
			draw_polygon(vertices,PackedColorArray([Color.WHITE]),coords,_map_texture)
		draw_circle(mid,r,Color("#102e2a38"))
		draw_arc(mid,r,0,TAU,96,GOLD,1.5,true)
		for i in 32:
			var dir := Vector2.from_angle(TAU*i/32.)
			draw_line(mid+dir*(r+1.),mid+dir*(r+(6. if i%4==0 else 3.)),GOLD,1.3,true)
		for m in _markers:
			var off := (_world_to_uv(Vector2(m.x,m.d))-uv)*r/radius
			if off.length()<r-5. and off.length()>12.: _pin(mid+off,m.kind,false,true)
		var n := Vector2(mid.x,12)
		draw_circle(n,11.,INK)
		draw_string(Data.get_font(650),n+Vector2(-6,5),"北",HORIZONTAL_ALIGNMENT_LEFT,-1,12,GOLD)
		_arrow(mid,9.)

	func _draw() -> void:
		if size.x<40. or size.y<40.:return
		if mini_mode:
			_mini()
			return
		var side := _side()
		var frame := Rect2((size-Vector2.ONE*side)*.5,Vector2.ONE*side)
		var font := Data.get_font(550)
		draw_rect(frame.grow(4.),Color("#112924"))
		if _map_texture:
			var tex_size := _map_texture.get_size()
			draw_texture_rect_region(_map_texture,frame,Rect2((center-Vector2.ONE*.5/zoom)*tex_size,tex_size/zoom))
		draw_rect(frame,Color("#092d2526"))
		draw_rect(frame.grow(2.),Color("#eddcb4b0"),false,1.25)
		for i in range(1,5):
			var point := size*.5+(Vector2.ONE*(i*.2)-center)*side*zoom
			if point.x>frame.position.x and point.x<frame.end.x:draw_line(Vector2(point.x,frame.position.y),Vector2(point.x,frame.end.y),Color("#fff8dc47"))
			if point.y>frame.position.y and point.y<frame.end.y:draw_line(Vector2(frame.position.x,point.y),Vector2(frame.end.x,point.y),Color("#fff8dc47"))
		if show_fields:
			for i in Data.FIELDS.size():
				var f: Array = Data.FIELDS[i]
				var at := _project(Vector2(f[0],f[1]))
				var rx := side*zoom*float(f[2])/Data.WORLD_SIZE
				var ry := side*zoom*float(f[3])/Data.WORLD_SIZE
				if not frame.grow(maxf(rx,ry)).has_point(at): continue
				var oval := Data.ellipse_pts(at,rx,ry,52)
				draw_colored_polygon(oval,Color("#f7df8947"))
				Data.draw_closed_outline(self,oval,Color("#ffeda8"),1.5)
				draw_string_outline(font,at+Vector2(-4,5),str(i+1),HORIZONTAL_ALIGNMENT_LEFT,-1,13,4,INK)
				draw_string(font,at+Vector2(-4,5),str(i+1),HORIZONTAL_ALIGNMENT_LEFT,-1,13,LIGHT)
		var player := _project(player_pos)
		var occupied: Array[Rect2] = [Rect2(player-Vector2.ONE*16.,Vector2.ONE*32.)]
		_labels.clear()
		var ordered: Array = []
		for m in _markers:
			var point := _project(Vector2(m.x,m.d))
			if not frame.has_point(point):continue
			occupied.append(Rect2(point-Vector2.ONE*10.,Vector2.ONE*20.))
			if m.name==selected_name:ordered.push_front(m)
			else:ordered.append(m)
			_pin(point,m.kind,m.name==selected_name,false)
		var fs := 15 if side>680. else 13
		for m in ordered:
			var pt := _project(Vector2(m.x,m.d))
			var active: bool = m.name==selected_name
			var title := String(m.name)
			var dim := Vector2(font.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x+18.,fs+10.)
			var base := pt-dim*.5
			var gap := 19. if active else 11.
			var x := dim.x*.5+gap
			var y := dim.y*.5+gap
			var found := Rect2()
			for off in [Vector2(0,-y),Vector2(x,0),Vector2(-x,0),Vector2(0,y),Vector2(x,-y),Vector2(-x,y),Vector2(x,y),Vector2(-x,-y),Vector2(0,-y*2.4),Vector2(-x*1.6,0)]:
				var box := Rect2((base+off).round(),dim)
				if not frame.encloses(box):continue
				var busy := false
				for area in occupied:
					if area.intersects(box):busy=true;break
				if not busy:
					found = box
					break
			if found.size.x==0.:continue
			_labels[title]=found
			occupied.append(found.grow(2.))
			var light := active or _hover==title
			draw_style_box(Data.make_panel_box(GOLD if light else Color("#102e2aec"),Color("#faeac173"),1,6,0),found)
			draw_string(font,found.position+Vector2(9,fs+3),title,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,INK if light else LIGHT)
		if frame.has_point(player):_arrow(player,11.)
		var origin := frame.position+Vector2(14,side-17)
		var meters := 500. if zoom<2. else 200.
		var len_px := meters*side*zoom/Data.WORLD_SIZE
		draw_rect(Rect2(origin+Vector2(-6,-20),Vector2(len_px+14.,30.)),Color("#0d2725ca"))
		draw_string(font,origin+Vector2(1,-5),"%d m"%int(meters),HORIZONTAL_ALIGNMENT_LEFT,-1,12,LIGHT)
		draw_line(origin,origin+Vector2(len_px,0),LIGHT,2.)
		for a in [origin,origin+Vector2(len_px,0)]:draw_line(a-Vector2(0,3),a+Vector2(0,3),LIGHT,2.)

