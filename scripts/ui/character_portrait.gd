class_name CharacterPortrait
extends Control
## Stylized 2D vector-illustrated portrait component for THE PITCH.
## Designed to give every character a distinct visual silhouette while remaining replaceable.

var character_id: String = "narrator"
var mood: String = "neutral" # "neutral", "warm", "serious", "sceptical"
var show_frame: bool = true


func _ready() -> void:
	custom_minimum_size = Vector2(110, 128)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


func set_character(char_id: String, new_mood: String = "neutral") -> void:
	character_id = char_id
	mood = new_mood
	queue_redraw()


func _draw() -> void:
	var w := size.x
	var h := size.y
	if w < 20.0 or h < 20.0:
		return

	var info := CharactersData.get_character(character_id)
	var accent := Color(str(info.get("accent", "#7c6cf0")))
	var skin := Color(str(info.get("skin", "#c8956e")))
	var hair := Color(str(info.get("hair", "#1c1f2e")))
	var outfit := Color(str(info.get("outfit", "#264653")))
	var has_glasses := bool(info.get("glasses", false))
	var hair_style := str(info.get("hair_style", "short"))

	var cx := w * 0.5
	if show_frame:
		var bg := Color("#16192f")
		draw_rect(Rect2(0.0, 0.0, w, h), bg)
		draw_circle(Vector2(cx, h * 0.44), minf(w, h) * 0.38, Color(accent.r, accent.g, accent.b, 0.16))
		draw_rect(Rect2(1.0, 1.0, w - 2.0, h - 2.0), Color(accent.r, accent.g, accent.b, 0.55), false, 2.0)

	if character_id == "narrator":
		# Minimal emblem for narration
		draw_circle(Vector2(cx, h * 0.50), minf(w, h) * 0.24, Color(accent.r, accent.g, accent.b, 0.18))
		draw_circle(Vector2(cx, h * 0.50), minf(w, h) * 0.10, accent)
		return

	var s := minf(w / 120.0, h / 140.0)

	# Shoulders / blazer silhouette
	var shoulders := PackedVector2Array([
		Vector2(cx - 46.0 * s, h),
		Vector2(cx - 42.0 * s, h - 36.0 * s),
		Vector2(cx - 20.0 * s, h - 46.0 * s),
		Vector2(cx + 20.0 * s, h - 46.0 * s),
		Vector2(cx + 42.0 * s, h - 36.0 * s),
		Vector2(cx + 46.0 * s, h)
	])
	draw_colored_polygon(shoulders, outfit)
	# Subtle lapel highlight
	var lapel := PackedVector2Array([
		Vector2(cx - 10.0 * s, h - 45.0 * s),
		Vector2(cx, h - 20.0 * s),
		Vector2(cx + 10.0 * s, h - 45.0 * s)
	])
	draw_colored_polygon(lapel, Color("#f4efe7", 0.85))
	# Accent pocket/collar line
	draw_line(Vector2(cx - 24.0 * s, h - 18.0 * s), Vector2(cx - 12.0 * s, h - 18.0 * s), accent, 3.0 * s)

	# Neck
	draw_rect(Rect2(cx - 9.0 * s, h - 58.0 * s, 18.0 * s, 18.0 * s), skin.darkened(0.08))

	# Back hair for bob / bun styles
	var head_y := h - 82.0 * s
	if hair_style == "bob":
		draw_circle(Vector2(cx, head_y + 6.0 * s), 29.0 * s, hair)
		draw_rect(Rect2(cx - 28.0 * s, head_y, 56.0 * s, 32.0 * s), hair)
	elif hair_style == "bun":
		draw_circle(Vector2(cx, head_y - 26.0 * s), 13.0 * s, hair)

	# Head
	draw_circle(Vector2(cx, head_y), 25.0 * s, skin)

	# Hair cap
	if hair_style == "short":
		draw_circle(Vector2(cx, head_y - 9.0 * s), 24.0 * s, hair)
		draw_rect(Rect2(cx - 25.0 * s, head_y - 22.0 * s, 50.0 * s, 14.0 * s), hair)
	elif hair_style == "parted":
		draw_circle(Vector2(cx - 2.0 * s, head_y - 10.0 * s), 24.0 * s, hair)
		var fringe := PackedVector2Array([
			Vector2(cx - 25.0 * s, head_y - 8.0 * s),
			Vector2(cx + 8.0 * s, head_y - 26.0 * s),
			Vector2(cx + 25.0 * s, head_y - 8.0 * s),
			Vector2(cx + 12.0 * s, head_y - 12.0 * s)
		])
		draw_colored_polygon(fringe, hair)
	elif hair_style == "bob":
		draw_circle(Vector2(cx, head_y - 10.0 * s), 25.0 * s, hair)
	elif hair_style == "bun":
		draw_circle(Vector2(cx, head_y - 11.0 * s), 24.0 * s, hair)

	# Subtle cheeks
	draw_circle(Vector2(cx - 12.0 * s, head_y + 7.0 * s), 4.0 * s, Color(0.88, 0.45, 0.42, 0.18))
	draw_circle(Vector2(cx + 12.0 * s, head_y + 7.0 * s), 4.0 * s, Color(0.88, 0.45, 0.42, 0.18))

	# Eyes
	var eye_y := head_y + 1.0 * s
	var eye_col := Color("#161827")
	draw_circle(Vector2(cx - 9.0 * s, eye_y), 2.7 * s, eye_col)
	draw_circle(Vector2(cx + 9.0 * s, eye_y), 2.7 * s, eye_col)

	# Brows reflecting mood
	var brow_y := eye_y - 7.0 * s
	var tilt := 0.0
	if mood == "sceptical":
		draw_line(Vector2(cx - 14.0 * s, brow_y + 1.5 * s), Vector2(cx - 4.0 * s, brow_y - 1.0 * s), hair, 2.2 * s)
		draw_line(Vector2(cx + 4.0 * s, brow_y - 3.0 * s), Vector2(cx + 14.0 * s, brow_y + 0.5 * s), hair, 2.2 * s)
	else:
		if mood == "serious":
			tilt = 2.0 * s
		elif mood == "warm":
			tilt = -1.5 * s
		draw_line(Vector2(cx - 14.0 * s, brow_y - tilt * 0.4), Vector2(cx - 4.0 * s, brow_y + tilt * 0.4), hair, 2.2 * s)
		draw_line(Vector2(cx + 4.0 * s, brow_y + tilt * 0.4), Vector2(cx + 14.0 * s, brow_y - tilt * 0.4), hair, 2.2 * s)

	# Glasses
	if has_glasses:
		var frame_col := accent.lightened(0.25)
		draw_rect(Rect2(cx - 16.0 * s, eye_y - 5.0 * s, 13.0 * s, 9.0 * s), frame_col, false, 1.8 * s)
		draw_rect(Rect2(cx + 3.0 * s, eye_y - 5.0 * s, 13.0 * s, 9.0 * s), frame_col, false, 1.8 * s)
		draw_line(Vector2(cx - 3.0 * s, eye_y - 1.0 * s), Vector2(cx + 3.0 * s, eye_y - 1.0 * s), frame_col, 1.6 * s)

	# Mouth reflecting mood
	var my := head_y + 13.0 * s
	var mouth_col := Color("#4e2d2b")
	if mood == "warm":
		draw_arc(Vector2(cx, my - 3.0 * s), 6.5 * s, 0.25, PI - 0.25, 10, mouth_col, 2.2 * s)
	elif mood == "sceptical":
		draw_line(Vector2(cx - 5.0 * s, my + 1.0 * s), Vector2(cx + 6.0 * s, my - 1.5 * s), mouth_col, 2.2 * s)
	elif mood == "serious":
		draw_line(Vector2(cx - 5.0 * s, my), Vector2(cx + 5.0 * s, my), mouth_col, 2.2 * s)
	else:
		draw_arc(Vector2(cx, my - 2.0 * s), 5.0 * s, 0.4, PI - 0.4, 8, mouth_col, 1.9 * s)
