class_name SceneBackdrop
extends Control
## Procedural 2D vector-style illustrated backgrounds for THE PITCH.
## Cleanly replaceable with imported illustrations later.

var current_scene_type: String = "menu"
var _anim_time: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	resized.connect(queue_redraw)


func set_scene_type(scene_type: String) -> void:
	if current_scene_type != scene_type:
		current_scene_type = scene_type
		queue_redraw()


func _process(delta: float) -> void:
	_anim_time += delta
	if current_scene_type in ["menu", "auditorium", "results"]:
		queue_redraw()


func _draw() -> void:
	var w := size.x
	var h := size.y
	if w <= 1.0 or h <= 1.0:
		return

	# Base vertical gradient simulation using layered rectangles
	var top_col := Color("#0d1022")
	var mid_col := Color("#171936")
	var bot_col := Color("#121226")
	match current_scene_type:
		"workspace":
			top_col = Color("#11152c")
			mid_col = Color("#1b1f3b")
			bot_col = Color("#121320")
		"team_meeting":
			top_col = Color("#16152c")
			mid_col = Color("#241e3c")
			bot_col = Color("#141222")
		"auditorium":
			top_col = Color("#0c0d1c")
			mid_col = Color("#16142e")
			bot_col = Color("#0a0a16")
		"judges_panel":
			top_col = Color("#0f1024")
			mid_col = Color("#1d1838")
			bot_col = Color("#0c0c19")
		"results":
			top_col = Color("#12142b")
			mid_col = Color("#231c45")
			bot_col = Color("#0e0f20")
		"marketplace":
			top_col = Color("#0f1328")
			mid_col = Color("#171b36")
			bot_col = Color("#0f1120")

	var bands := 18
	for i in range(bands):
		var t0 := float(i) / float(bands)
		var c := top_col.lerp(mid_col, t0 * 1.4) if t0 < 0.55 else mid_col.lerp(bot_col, (t0 - 0.55) / 0.45)
		draw_rect(Rect2(0.0, h * t0, w, h / float(bands) + 2.0), c)

	match current_scene_type:
		"menu":
			_draw_city_skyline(w, h, 0.72)
			_draw_spotlight(w * 0.52, -20.0, w * 0.24, w * 0.80, h, Color(0.55, 0.48, 0.96, 0.08 + sin(_anim_time * 0.5) * 0.015))
			_draw_spotlight(w * 0.82, -20.0, w * 0.62, w * 1.05, h, Color(0.92, 0.70, 0.40, 0.05))
		"workspace":
			_draw_workspace(w, h)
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


func _draw_city_skyline(w: float, h: float, base_ratio: float) -> void:
	var base_y := h * base_ratio
	# Subtle moon/horizon glow
	draw_circle(Vector2(w * 0.76, h * 0.26), minf(w, h) * 0.22, Color(0.49, 0.42, 0.94, 0.07))
	draw_circle(Vector2(w * 0.76, h * 0.26), minf(w, h) * 0.11, Color(0.92, 0.70, 0.40, 0.09))

	# Distant buildings
	var heights := [0.22, 0.31, 0.25, 0.38, 0.20, 0.33, 0.44, 0.28, 0.36, 0.24, 0.41, 0.29, 0.35, 0.21]
	var bw := w / float(heights.size())
	for i in range(heights.size()):
		var bh := h * float(heights[i])
		var x := float(i) * bw
		var y := base_y - bh + h * 0.12
		var shade := Color("#101326") if i % 2 == 0 else Color("#151933")
		draw_rect(Rect2(x, y, bw + 2.0, h - y), shade)
		# Warm sparse windows
		var cols := 3
		for c in range(cols):
			for r in range(4):
				if ((i * 7 + c * 3 + r * 5) % 4) == 0:
					var wx := x + 10.0 + c * (bw * 0.28)
					var wy := y + 18.0 + r * 26.0
					if wy < h - 30.0:
						draw_rect(Rect2(wx, wy, 7.0, 10.0), Color(0.94, 0.74, 0.42, 0.22))


func _draw_workspace(w: float, h: float) -> void:
	# Large window looking out at evening skyline
	var win := Rect2(w * 0.08, h * 0.10, w * 0.48, h * 0.50)
	draw_rect(win, Color("#0d1124"))
	draw_rect(win, Color("#343a63"), false, 3.0)
	# Skyline inside window
	for i in range(8):
		var bw := win.size.x / 8.0
		var bh := win.size.y * (0.28 + float((i * 19) % 35) / 100.0)
		draw_rect(Rect2(win.position.x + i * bw, win.end.y - bh, bw - 3.0, bh), Color("#171c36"))
	# Window mullions
	draw_line(Vector2(win.position.x + win.size.x * 0.5, win.position.y), Vector2(win.position.x + win.size.x * 0.5, win.end.y), Color("#262b4f"), 3.0)

	# Whiteboard on right wall
	var board := Rect2(w * 0.62, h * 0.14, w * 0.30, h * 0.36)
	draw_rect(board, Color("#1f2544"))
	draw_rect(board, Color("#49507f"), false, 2.0)
	draw_line(board.position + Vector2(24, 34), board.position + Vector2(140, 34), Color("#7c6cf0", 0.55), 3.0)
	draw_line(board.position + Vector2(24, 62), board.position + Vector2(210, 62), Color("#eab365", 0.45), 2.0)
	draw_rect(Rect2(board.position + Vector2(24, 92), Vector2(76, 52)), Color("#4fc4b4", 0.25))
	draw_rect(Rect2(board.position + Vector2(120, 92), Vector2(76, 52)), Color("#7c6cf0", 0.25))

	# Warm overhead desk lamp glow
	draw_circle(Vector2(w * 0.32, h * 0.16), minf(w, h) * 0.30, Color(0.92, 0.70, 0.40, 0.08))
	# Desk surface
	draw_rect(Rect2(0.0, h * 0.74, w, h * 0.26), Color("#14172b"))
	draw_line(Vector2(0.0, h * 0.74), Vector2(w, h * 0.74), Color("#3c426e"), 2.0)


func _draw_team_meeting(w: float, h: float) -> void:
	_draw_subtle_grid(w, h)
	# Warm pendant light pool
	draw_circle(Vector2(w * 0.50, h * 0.30), minf(w, h) * 0.42, Color(0.92, 0.70, 0.40, 0.08))
	draw_circle(Vector2(w * 0.50, h * 0.30), minf(w, h) * 0.22, Color(0.49, 0.42, 0.94, 0.07))
	# Architectural wall panels
	for i in range(4):
		var px := w * (0.08 + float(i) * 0.22)
		draw_rect(Rect2(px, h * 0.10, w * 0.18, h * 0.55), Color(0.18, 0.20, 0.36, 0.26))
	# Conference table silhouette
	var tbl := PackedVector2Array([
		Vector2(w * 0.08, h * 0.78),
		Vector2(w * 0.92, h * 0.78),
		Vector2(w, h),
		Vector2(0.0, h)
	])
	draw_colored_polygon(tbl, Color("#17192d"))
	draw_line(Vector2(w * 0.08, h * 0.78), Vector2(w * 0.92, h * 0.78), Color("#6f5be8", 0.35), 2.0)


func _draw_auditorium(w: float, h: float) -> void:
	# Stage curtain vertical ribs
	for i in range(12):
		var cx := float(i) * (w / 12.0)
		var alpha := 0.04 if i % 2 == 0 else 0.09
		draw_rect(Rect2(cx, 0.0, w / 12.0, h * 0.76), Color(0.44, 0.36, 0.78, alpha))

	# Moving soft spotlight
	var sway := sin(_anim_time * 0.45) * 28.0
	_draw_spotlight(w * 0.50 + sway * 0.3, -10.0, w * 0.20 + sway, w * 0.80 + sway, h * 0.85, Color(0.95, 0.78, 0.48, 0.08))
	_draw_spotlight(w * 0.50, -10.0, w * 0.32, w * 0.68, h * 0.85, Color(0.55, 0.48, 0.96, 0.09))

	# Stage floor arc
	draw_rect(Rect2(0.0, h * 0.73, w, h * 0.27), Color("#0d0e1c"))
	draw_line(Vector2(0.0, h * 0.73), Vector2(w, h * 0.73), Color("#eab365", 0.38), 2.0)

	# Audience chair silhouettes along bottom edge
	for i in range(16):
		var ax := (float(i) + 0.5) * (w / 16.0)
		draw_circle(Vector2(ax, h * 0.93), 18.0, Color("#080912"))


func _draw_judges_panel(w: float, h: float) -> void:
	# Three warm pools for the three judge seats
	for idx in range(3):
		var px := w * (0.24 + float(idx) * 0.26)
		draw_circle(Vector2(px, h * 0.34), minf(w, h) * 0.20, Color(0.49, 0.42, 0.94, 0.08))
		draw_rect(Rect2(px - 70.0, h * 0.68, 140.0, 4.0), Color("#eab365", 0.45))
	draw_rect(Rect2(0.0, h * 0.68, w, h * 0.32), Color("#111326"))
	draw_line(Vector2(0.0, h * 0.68), Vector2(w, h * 0.68), Color("#3c426e"), 2.0)


func _draw_results_hall(w: float, h: float) -> void:
	_draw_subtle_grid(w, h)
	var pulse := 0.07 + sin(_anim_time * 0.7) * 0.02
	_draw_spotlight(w * 0.20, -20.0, w * 0.05, w * 0.45, h, Color(0.49, 0.42, 0.94, pulse))
	_draw_spotlight(w * 0.80, -20.0, w * 0.55, w * 0.95, h, Color(0.92, 0.70, 0.40, pulse * 0.9))
	draw_circle(Vector2(w * 0.50, h * 0.36), minf(w, h) * 0.32, Color(0.33, 0.79, 0.56, 0.06))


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


func _draw_spotlight(apex_x: float, apex_y: float, left_x: float, right_x: float, bottom_y: float, color: Color) -> void:
	var poly := PackedVector2Array([
		Vector2(apex_x, apex_y),
		Vector2(right_x, bottom_y),
		Vector2(left_x, bottom_y)
	])
	draw_colored_polygon(poly, color)
