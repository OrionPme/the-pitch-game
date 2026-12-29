class_name SceneBackdrop
extends Control
## Layered animated 2D vector environments for THE PITCH.
## Features subtle pointer parallax, drifting spotlights, floating dust motes,
## window rain streaks, and pulsing screens. Respects reduced-motion settings.

var current_scene_type: String = "menu"
var _anim_time: float = 0.0
var _parallax := Vector2.ZERO
var _target_parallax := Vector2.ZERO
var _motes: Array[Dictionary] = []
var _rain: Array[Dictionary] = []


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	resized.connect(queue_redraw)
	_init_particles()


func _init_particles() -> void:
	_motes.clear()
	for i in range(26):
		_motes.append({
			"x": randf(),
			"y": randf(),
			"r": randf_range(1.4, 3.2),
			"spd": randf_range(0.008, 0.022),
			"drift": randf_range(0.4, 1.4),
			"phase": randf_range(0.0, TAU),
			"warm": (i % 3 == 0)
		})
	_rain.clear()
	for i in range(22):
		_rain.append({
			"x": randf(),
			"y": randf(),
			"len": randf_range(14.0, 26.0),
			"spd": randf_range(0.45, 0.85)
		})


func set_scene_type(scene_type: String) -> void:
	if current_scene_type != scene_type:
		current_scene_type = scene_type
		queue_redraw()


func _process(delta: float) -> void:
	if bool(GameState.settings.get("reduced_motion", false)):
		return
	_anim_time += delta
	var vp := get_viewport_rect().size
	if vp.x > 1.0 and vp.y > 1.0:
		var mp := get_viewport().get_mouse_position()
		_target_parallax = Vector2(
			clampf((mp.x / vp.x) - 0.5, -0.5, 0.5) * 18.0,
			clampf((mp.y / vp.y) - 0.5, -0.5, 0.5) * 10.0
		)
	_parallax = _parallax.lerp(_target_parallax, minf(delta * 3.5, 1.0))

	for m in _motes:
		m["y"] = fmod(float(m["y"]) - float(m["spd"]) * delta + 1.0, 1.0)
	for r in _rain:
		r["y"] = fmod(float(r["y"]) + float(r["spd"]) * delta, 1.0)
	queue_redraw()


func _draw() -> void:
	var w := size.x
	var h := size.y
	if w <= 1.0 or h <= 1.0:
		return

	var top_col := Color("#0d1022")
	var mid_col := Color("#171936")
	var bot_col := Color("#101122")
	match current_scene_type:
		"workspace":
			top_col = Color("#10142a")
			mid_col = Color("#1b1f3b")
			bot_col = Color("#11121f")
		"incubator":
			top_col = Color("#0e1328")
			mid_col = Color("#191e3b")
			bot_col = Color("#0f1122")
		"hackathon":
			top_col = Color("#0f122b")
			mid_col = Color("#201c42")
			bot_col = Color("#101124")
		"team_meeting":
			top_col = Color("#16152c")
			mid_col = Color("#241e3c")
			bot_col = Color("#131120")
		"auditorium":
			top_col = Color("#0b0c1b")
			mid_col = Color("#16132e")
			bot_col = Color("#090915")
		"judges_panel":
			top_col = Color("#0e0f23")
			mid_col = Color("#1d1838")
			bot_col = Color("#0b0b18")
		"results":
			top_col = Color("#12142b")
			mid_col = Color("#251c47")
			bot_col = Color("#0e0f20")

	var bands := 16
	for i in range(bands):
		var t0 := float(i) / float(bands)
		var c := top_col.lerp(mid_col, t0 * 1.4) if t0 < 0.55 else mid_col.lerp(bot_col, (t0 - 0.55) / 0.45)
		draw_rect(Rect2(0.0, h * t0, w, h / float(bands) + 2.0), c)

	match current_scene_type:
		"menu":
			_draw_city_skyline(w, h, 0.72)
			var sway := sin(_anim_time * 0.45) * 28.0
			_draw_spotlight(w * 0.52 + sway * 0.25, -20.0, w * 0.24 + sway * 0.4, w * 0.80 + sway * 0.4, h, Color(0.55, 0.48, 0.96, 0.085))
			_draw_spotlight(w * 0.82, -20.0, w * 0.62, w * 1.05, h, Color(0.92, 0.70, 0.40, 0.055))
		"workspace":
			_draw_workspace(w, h)
		"incubator":
			_draw_incubator(w, h)
		"hackathon":
			_draw_hackathon(w, h)
		"team_meeting":
			_draw_team_meeting(w, h)
		"auditorium":
			_draw_auditorium(w, h)
		"judges_panel":
			_draw_judges_panel(w, h)
		"results":
			_draw_results_hall(w, h)
		_:
			_draw_subtle_grid(w, h)

	_draw_dust_motes(w, h)


func _draw_city_skyline(w: float, h: float, base_ratio: float) -> void:
	var px := -_parallax.x * 0.6
	var py := -_parallax.y * 0.4
	var base_y := h * base_ratio + py
	draw_circle(Vector2(w * 0.76 + px * 0.5, h * 0.26 + py * 0.5), minf(w, h) * 0.23, Color(0.49, 0.42, 0.94, 0.08))
	draw_circle(Vector2(w * 0.76 + px * 0.5, h * 0.26 + py * 0.5), minf(w, h) * 0.11, Color(0.92, 0.70, 0.40, 0.10))

	var heights := [0.22, 0.31, 0.25, 0.38, 0.20, 0.33, 0.44, 0.28, 0.36, 0.24, 0.41, 0.29, 0.35, 0.21]
	var bw := (w + 48.0) / float(heights.size())
	for i in range(heights.size()):
		var bh := h * float(heights[i])
		var x := -24.0 + float(i) * bw + px
		var y := base_y - bh + h * 0.12
		var shade := Color("#101326") if i % 2 == 0 else Color("#151933")
		draw_rect(Rect2(x, y, bw + 2.0, h - y + 20.0), shade)
		for c in range(3):
			for r in range(4):
				if ((i * 7 + c * 3 + r * 5) % 4) == 0:
					var wx := x + 10.0 + c * (bw * 0.28)
					var wy := y + 18.0 + r * 26.0
					if wy < h - 30.0:
						var flicker := 0.18 + 0.08 * sin(_anim_time * 1.1 + float(i + c + r))
						draw_rect(Rect2(wx, wy, 7.0, 10.0), Color(0.94, 0.74, 0.42, flicker))


func _draw_workspace(w: float, h: float) -> void:
	var px := -_parallax.x * 0.5
	var win := Rect2(w * 0.07 + px, h * 0.10, w * 0.48, h * 0.50)
	draw_rect(win, Color("#0c1023"))
	draw_rect(win, Color("#343a63"), false, 3.0)
	for i in range(8):
		var bw := win.size.x / 8.0
		var bh := win.size.y * (0.28 + float((i * 19) % 35) / 100.0)
		draw_rect(Rect2(win.position.x + i * bw, win.end.y - bh, bw - 2.0, bh), Color("#171c36"))
	# Gentle rain streaks inside window
	for r in _rain:
		var rx := win.position.x + float(r["x"]) * win.size.x
		var ry := win.position.y + float(r["y"]) * win.size.y
		var rlen := minf(float(r["len"]), win.end.y - ry)
		if rlen > 2.0:
			draw_line(Vector2(rx, ry), Vector2(rx - 3.0, ry + rlen), Color(0.62, 0.68, 0.94, 0.16), 1.2)
	draw_line(Vector2(win.position.x + win.size.x * 0.5, win.position.y), Vector2(win.position.x + win.size.x * 0.5, win.end.y), Color("#262b4f"), 3.0)

	# Glowing whiteboard & laptop screen pulse
	var board := Rect2(w * 0.62 + px * 0.6, h * 0.14, w * 0.30, h * 0.36)
	draw_rect(board, Color("#1f2544"))
	draw_rect(board, Color("#49507f"), false, 2.0)
	draw_line(board.position + Vector2(24, 34), board.position + Vector2(140, 34), Color("#7c6cf0", 0.55), 3.0)
	draw_line(board.position + Vector2(24, 62), board.position + Vector2(210, 62), Color("#eab365", 0.45), 2.0)
	var pulse := 0.22 + 0.06 * sin(_anim_time * 1.4)
	draw_rect(Rect2(board.position + Vector2(24, 92), Vector2(76, 52)), Color("#4fc4b4", pulse))
	draw_rect(Rect2(board.position + Vector2(120, 92), Vector2(76, 52)), Color("#7c6cf0", pulse))

	draw_circle(Vector2(w * 0.32, h * 0.16), minf(w, h) * 0.30, Color(0.92, 0.70, 0.40, 0.08))
	draw_rect(Rect2(0.0, h * 0.74, w, h * 0.26), Color("#14172b"))
	draw_line(Vector2(0.0, h * 0.74), Vector2(w, h * 0.74), Color("#3c426e"), 2.0)


func _draw_incubator(w: float, h: float) -> void:
	_draw_subtle_grid(w, h)
	var px := -_parallax.x * 0.5
	draw_circle(Vector2(w * 0.18 + px, h * 0.24), minf(w, h) * 0.28, Color(0.49, 0.42, 0.94, 0.08))
	draw_circle(Vector2(w * 0.84 - px, h * 0.62), minf(w, h) * 0.26, Color(0.92, 0.70, 0.40, 0.06))
	# Modern atrium arches
	for i in range(4):
		var ax := w * (0.10 + float(i) * 0.22) + px * 0.3
		draw_rect(Rect2(ax, h * 0.12, w * 0.16, h * 0.70), Color(0.20, 0.23, 0.42, 0.16))
		draw_line(Vector2(ax, h * 0.12), Vector2(ax + w * 0.16, h * 0.12), Color(0.49, 0.42, 0.94, 0.22), 2.0)


func _draw_hackathon(w: float, h: float) -> void:
	_draw_subtle_grid(w, h)
	var pulse := 0.08 + 0.03 * sin(_anim_time * 1.6)
	_draw_spotlight(w * 0.15, -10.0, 0.0, w * 0.40, h, Color(0.31, 0.77, 0.71, pulse))
	_draw_spotlight(w * 0.85, -10.0, w * 0.60, w, h, Color(0.49, 0.42, 0.94, pulse))
	# Ambient monitor glow rectangles
	for i in range(5):
		var mx := w * (0.08 + float(i) * 0.19)
		var my := h * 0.68
		draw_rect(Rect2(mx, my, 82.0, 44.0), Color(0.31, 0.77, 0.71, 0.09 + 0.04 * sin(_anim_time * 2.0 + float(i))))


func _draw_team_meeting(w: float, h: float) -> void:
	_draw_subtle_grid(w, h)
	draw_circle(Vector2(w * 0.50, h * 0.30), minf(w, h) * 0.42, Color(0.92, 0.70, 0.40, 0.085))
	draw_circle(Vector2(w * 0.50, h * 0.30), minf(w, h) * 0.22, Color(0.49, 0.42, 0.94, 0.07))
	for i in range(4):
		var px := w * (0.08 + float(i) * 0.22) - _parallax.x * 0.3
		draw_rect(Rect2(px, h * 0.10, w * 0.18, h * 0.55), Color(0.18, 0.20, 0.36, 0.26))
	var tbl := PackedVector2Array([
		Vector2(w * 0.08, h * 0.78),
		Vector2(w * 0.92, h * 0.78),
		Vector2(w, h),
		Vector2(0.0, h)
	])
	draw_colored_polygon(tbl, Color("#17192d"))
	draw_line(Vector2(w * 0.08, h * 0.78), Vector2(w * 0.92, h * 0.78), Color("#6f5be8", 0.38), 2.0)


func _draw_auditorium(w: float, h: float) -> void:
	for i in range(12):
		var cx := float(i) * (w / 12.0)
		var alpha := 0.04 if i % 2 == 0 else 0.09
		draw_rect(Rect2(cx, 0.0, w / 12.0, h * 0.76), Color(0.44, 0.36, 0.78, alpha))

	var sway := sin(_anim_time * 0.55) * 34.0
	_draw_spotlight(w * 0.50 + sway * 0.25, -10.0, w * 0.18 + sway, w * 0.82 + sway, h * 0.85, Color(0.95, 0.78, 0.48, 0.09))
	_draw_spotlight(w * 0.50, -10.0, w * 0.32, w * 0.68, h * 0.85, Color(0.55, 0.48, 0.96, 0.10))

	draw_rect(Rect2(0.0, h * 0.73, w, h * 0.27), Color("#0d0e1c"))
	draw_line(Vector2(0.0, h * 0.73), Vector2(w, h * 0.73), Color("#eab365", 0.42), 2.0)
	for i in range(16):
		var ax := (float(i) + 0.5) * (w / 16.0)
		draw_circle(Vector2(ax, h * 0.94), 17.0, Color("#080912"))


func _draw_judges_panel(w: float, h: float) -> void:
	for idx in range(3):
		var px := w * (0.24 + float(idx) * 0.26)
		var pulse := 0.075 + 0.02 * sin(_anim_time * 0.9 + float(idx) * 1.4)
		draw_circle(Vector2(px, h * 0.34), minf(w, h) * 0.21, Color(0.49, 0.42, 0.94, pulse))
		draw_rect(Rect2(px - 70.0, h * 0.68, 140.0, 4.0), Color("#eab365", 0.48))
	draw_rect(Rect2(0.0, h * 0.68, w, h * 0.32), Color("#111326"))
	draw_line(Vector2(0.0, h * 0.68), Vector2(w, h * 0.68), Color("#3c426e"), 2.0)


func _draw_results_hall(w: float, h: float) -> void:
	_draw_subtle_grid(w, h)
	var pulse := 0.075 + sin(_anim_time * 0.7) * 0.022
	_draw_spotlight(w * 0.20, -20.0, w * 0.05, w * 0.45, h, Color(0.49, 0.42, 0.94, pulse))
	_draw_spotlight(w * 0.80, -20.0, w * 0.55, w * 0.95, h, Color(0.92, 0.70, 0.40, pulse * 0.95))
	draw_circle(Vector2(w * 0.50, h * 0.36), minf(w, h) * 0.34, Color(0.33, 0.79, 0.56, 0.065))


func _draw_subtle_grid(w: float, h: float) -> void:
	var step := 64.0
	var grid_col := Color(0.45, 0.43, 0.72, 0.06)
	var x := 0.0
	while x < w:
		draw_line(Vector2(x, 0.0), Vector2(x, h), grid_col, 1.0)
		x += step
	var y := 0.0
	while y < h:
		draw_line(Vector2(0.0, y), Vector2(w, y), grid_col, 1.0)
		y += step


func _draw_dust_motes(w: float, h: float) -> void:
	for m in _motes:
		var mx := float(m["x"]) * w + sin(_anim_time * float(m["drift"]) + float(m["phase"])) * 14.0
		var my := float(m["y"]) * h
		var alpha := 0.14 + 0.10 * sin(_anim_time * 1.2 + float(m["phase"]))
		var col := Color(0.94, 0.74, 0.42, alpha) if bool(m["warm"]) else Color(0.68, 0.63, 0.98, alpha)
		draw_circle(Vector2(mx, my), float(m["r"]), col)


func _draw_spotlight(apex_x: float, apex_y: float, left_x: float, right_x: float, bottom_y: float, color: Color) -> void:
	var poly := PackedVector2Array([
		Vector2(apex_x, apex_y),
		Vector2(right_x, bottom_y),
		Vector2(left_x, bottom_y)
	])
	draw_colored_polygon(poly, color)
