class_name CharacterPortrait
extends Control
## Animated stylized 2D vector-illustrated portrait for THE PITCH.
## Includes natural blinking, breathing/idle motion, subtle head tilt,
## 10 emotional expressions, and Tween-driven entrance & reaction animations.

var character_id: String = "narrator"
var mood: String = "neutral"
var show_frame: bool = true

var _anim_time: float = 0.0
var _blink_timer: float = 2.8
var _is_blinking: bool = false
var _blink_duration: float = 0.13
var _phase_offset: float = 0.0
var _react_tween: Tween


func _ready() -> void:
	custom_minimum_size = Vector2(110, 128)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_phase_offset = randf_range(0.0, TAU)
	_blink_timer = randf_range(1.8, 4.2)
	resized.connect(queue_redraw)


func set_character(char_id: String, new_mood: String = "neutral") -> void:
	var changed := (character_id != char_id)
	character_id = char_id
	mood = new_mood
	if changed:
		_play_entrance()
	queue_redraw()


func set_mood(new_mood: String, animate_reaction: bool = true) -> void:
	mood = new_mood
	if animate_reaction:
		play_reaction(new_mood)
	queue_redraw()


func play_reaction(reaction_mood: String = "") -> void:
	if bool(GameState.settings.get("reduced_motion", false)):
		return
	if not reaction_mood.is_empty():
		mood = reaction_mood
	if _react_tween:
		_react_tween.kill()
	_react_tween = create_tween()
	_react_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var base_pos := position
	if reaction_mood in ["disagree", "sceptical", "disappointed"]:
		_react_tween.tween_property(self, "position:x", base_pos.x - 5.0, 0.06)
		_react_tween.tween_property(self, "position:x", base_pos.x + 5.0, 0.08)
		_react_tween.tween_property(self, "position:x", base_pos.x, 0.08)
	else:
		_react_tween.tween_property(self, "position:y", base_pos.y - 6.0, 0.11)
		_react_tween.tween_property(self, "position:y", base_pos.y, 0.16)
	queue_redraw()


func _play_entrance() -> void:
	if bool(GameState.settings.get("reduced_motion", false)):
		return
	modulate.a = 0.0
	var t := create_tween()
	t.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_property(self, "modulate:a", 1.0, 0.25)


func _process(delta: float) -> void:
	if bool(GameState.settings.get("reduced_motion", false)):
		return
	_anim_time += delta
	_blink_timer -= delta
	if not _is_blinking and _blink_timer <= 0.0:
		_is_blinking = true
		_blink_timer = _blink_duration
	elif _is_blinking and _blink_timer <= 0.0:
		_is_blinking = false
		_blink_timer = randf_range(2.6, 5.2)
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
	var reduced := bool(GameState.settings.get("reduced_motion", false))
	var breath := 0.0 if reduced else sin(_anim_time * 1.9 + _phase_offset) * 1.8
	var head_bob := 0.0 if reduced else sin(_anim_time * 1.9 + _phase_offset - 0.5) * 2.2
	var head_sway := 0.0 if reduced else sin(_anim_time * 0.85 + _phase_offset) * 1.5

	if show_frame:
		var bg := Color("#16192f")
		draw_rect(Rect2(0.0, 0.0, w, h), bg)
		var halo_r := minf(w, h) * (0.37 + (0.015 * sin(_anim_time * 1.5 + _phase_offset) if not reduced else 0.0))
		draw_circle(Vector2(cx, h * 0.44), halo_r, Color(accent.r, accent.g, accent.b, 0.17))
		draw_rect(Rect2(1.0, 1.0, w - 2.0, h - 2.0), Color(accent.r, accent.g, accent.b, 0.55), false, 2.0)

	if character_id == "narrator":
		var pulse_r := minf(w, h) * (0.10 + (0.018 * sin(_anim_time * 2.0) if not reduced else 0.0))
		draw_circle(Vector2(cx, h * 0.50), minf(w, h) * 0.25, Color(accent.r, accent.g, accent.b, 0.18))
		draw_circle(Vector2(cx, h * 0.50), pulse_r, accent)
		return

	var s := minf(w / 120.0, h / 140.0)
	var by := breath * s
	var hx := cx + head_sway * s

	# Shoulders / blazer silhouette (breathing)
	var shoulders := PackedVector2Array([
		Vector2(cx - 46.0 * s, h),
		Vector2(cx - 42.0 * s, h - 36.0 * s + by),
		Vector2(cx - 20.0 * s, h - 46.0 * s + by),
		Vector2(cx + 20.0 * s, h - 46.0 * s + by),
		Vector2(cx + 42.0 * s, h - 36.0 * s + by),
		Vector2(cx + 46.0 * s, h)
	])
	draw_colored_polygon(shoulders, outfit)
	var lapel := PackedVector2Array([
		Vector2(cx - 10.0 * s, h - 45.0 * s + by),
		Vector2(cx, h - 20.0 * s + by),
		Vector2(cx + 10.0 * s, h - 45.0 * s + by)
	])
	draw_colored_polygon(lapel, Color("#f4efe7", 0.85))
	draw_line(Vector2(cx - 24.0 * s, h - 18.0 * s + by), Vector2(cx - 12.0 * s, h - 18.0 * s + by), accent, 3.0 * s)

	# Neck
	draw_rect(Rect2(hx - 9.0 * s, h - 58.0 * s + head_bob * s, 18.0 * s, 18.0 * s), skin.darkened(0.08))

	# Head base position
	var head_y := h - 82.0 * s + head_bob * s

	# Back hair for bob / bun
	if hair_style == "bob":
		draw_circle(Vector2(hx, head_y + 6.0 * s), 29.0 * s, hair)
		draw_rect(Rect2(hx - 28.0 * s, head_y, 56.0 * s, 32.0 * s), hair)
	elif hair_style == "bun":
		draw_circle(Vector2(hx, head_y - 26.0 * s), 13.0 * s, hair)

	# Head
	draw_circle(Vector2(hx, head_y), 25.0 * s, skin)

	# Hair cap
	if hair_style == "short":
		draw_circle(Vector2(hx, head_y - 9.0 * s), 24.0 * s, hair)
		draw_rect(Rect2(hx - 25.0 * s, head_y - 22.0 * s, 50.0 * s, 14.0 * s), hair)
	elif hair_style == "parted":
		draw_circle(Vector2(hx - 2.0 * s, head_y - 10.0 * s), 24.0 * s, hair)
		var fringe := PackedVector2Array([
			Vector2(hx - 25.0 * s, head_y - 8.0 * s),
			Vector2(hx + 8.0 * s, head_y - 26.0 * s),
			Vector2(hx + 25.0 * s, head_y - 8.0 * s),
			Vector2(hx + 12.0 * s, head_y - 12.0 * s)
		])
		draw_colored_polygon(fringe, hair)
	elif hair_style == "bob":
		draw_circle(Vector2(hx, head_y - 10.0 * s), 25.0 * s, hair)
	elif hair_style == "bun":
		draw_circle(Vector2(hx, head_y - 11.0 * s), 24.0 * s, hair)

	# Soft cheeks (brighter when happy/warm)
	var cheek_alpha := 0.28 if mood in ["happy", "warm"] else 0.16
	draw_circle(Vector2(hx - 12.0 * s, head_y + 7.0 * s), 4.2 * s, Color(0.90, 0.45, 0.42, cheek_alpha))
	draw_circle(Vector2(hx + 12.0 * s, head_y + 7.0 * s), 4.2 * s, Color(0.90, 0.45, 0.42, cheek_alpha))

	# Eyes (animated blink!)
	var eye_y := head_y + 1.0 * s
	var eye_col := Color("#161827")
	if _is_blinking and not reduced:
		draw_line(Vector2(hx - 13.0 * s, eye_y), Vector2(hx - 5.0 * s, eye_y), eye_col, 2.0 * s)
		draw_line(Vector2(hx + 5.0 * s, eye_y), Vector2(hx + 13.0 * s, eye_y), eye_col, 2.0 * s)
	elif mood == "surprised":
		draw_circle(Vector2(hx - 9.0 * s, eye_y), 3.6 * s, eye_col)
		draw_circle(Vector2(hx + 9.0 * s, eye_y), 3.6 * s, eye_col)
	else:
		draw_circle(Vector2(hx - 9.0 * s, eye_y), 2.7 * s, eye_col)
		draw_circle(Vector2(hx + 9.0 * s, eye_y), 2.7 * s, eye_col)
		# Tiny eye highlight sparkle
		draw_circle(Vector2(hx - 8.2 * s, eye_y - 1.0 * s), 0.9 * s, Color("#ffffff", 0.75))
		draw_circle(Vector2(hx + 9.8 * s, eye_y - 1.0 * s), 0.9 * s, Color("#ffffff", 0.75))

	# Expressive eyebrows
	var brow_y := eye_y - 7.0 * s
	if mood in ["sceptical", "confused"]:
		draw_line(Vector2(hx - 14.0 * s, brow_y + 1.5 * s), Vector2(hx - 4.0 * s, brow_y - 1.0 * s), hair, 2.2 * s)
		draw_line(Vector2(hx + 4.0 * s, brow_y - 3.6 * s), Vector2(hx + 14.0 * s, brow_y + 0.5 * s), hair, 2.2 * s)
	elif mood == "disagree":
		draw_line(Vector2(hx - 14.0 * s, brow_y - 1.5 * s), Vector2(hx - 4.0 * s, brow_y + 2.2 * s), hair, 2.4 * s)
		draw_line(Vector2(hx + 4.0 * s, brow_y + 2.2 * s), Vector2(hx + 14.0 * s, brow_y - 1.5 * s), hair, 2.4 * s)
	elif mood == "surprised":
		draw_line(Vector2(hx - 14.0 * s, brow_y - 4.0 * s), Vector2(hx - 4.0 * s, brow_y - 5.0 * s), hair, 2.2 * s)
		draw_line(Vector2(hx + 4.0 * s, brow_y - 5.0 * s), Vector2(hx + 14.0 * s, brow_y - 4.0 * s), hair, 2.2 * s)
	elif mood == "disappointed":
		draw_line(Vector2(hx - 14.0 * s, brow_y + 1.5 * s), Vector2(hx - 4.0 * s, brow_y - 1.8 * s), hair, 2.2 * s)
		draw_line(Vector2(hx + 4.0 * s, brow_y - 1.8 * s), Vector2(hx + 14.0 * s, brow_y + 1.5 * s), hair, 2.2 * s)
	elif mood in ["warm", "happy", "confident"]:
		draw_line(Vector2(hx - 14.0 * s, brow_y - 1.0 * s), Vector2(hx - 4.0 * s, brow_y - 2.0 * s), hair, 2.1 * s)
		draw_line(Vector2(hx + 4.0 * s, brow_y - 2.0 * s), Vector2(hx + 14.0 * s, brow_y - 1.0 * s), hair, 2.1 * s)
	else:
		var tilt := 1.6 * s if mood == "serious" else 0.0
		draw_line(Vector2(hx - 14.0 * s, brow_y - tilt * 0.4), Vector2(hx - 4.0 * s, brow_y + tilt * 0.4), hair, 2.2 * s)
		draw_line(Vector2(hx + 4.0 * s, brow_y + tilt * 0.4), Vector2(hx + 14.0 * s, brow_y - tilt * 0.4), hair, 2.2 * s)

	# Glasses
	if has_glasses:
		var frame_col := accent.lightened(0.25)
		draw_rect(Rect2(hx - 16.0 * s, eye_y - 5.0 * s, 13.0 * s, 9.0 * s), frame_col, false, 1.8 * s)
		draw_rect(Rect2(hx + 3.0 * s, eye_y - 5.0 * s, 13.0 * s, 9.0 * s), frame_col, false, 1.8 * s)
		draw_line(Vector2(hx - 3.0 * s, eye_y - 1.0 * s), Vector2(hx + 3.0 * s, eye_y - 1.0 * s), frame_col, 1.6 * s)

	# Expressive mouth
	var my := head_y + 13.0 * s
	var mouth_col := Color("#4e2d2b")
	if mood in ["warm", "happy", "confident"]:
		draw_arc(Vector2(hx, my - 3.5 * s), 7.2 * s if mood == "happy" else 6.2 * s, 0.2, PI - 0.2, 10, mouth_col, 2.3 * s)
	elif mood in ["sceptical", "confused"]:
		draw_line(Vector2(hx - 5.0 * s, my + 1.0 * s), Vector2(hx + 6.0 * s, my - 1.6 * s), mouth_col, 2.2 * s)
	elif mood in ["disagree", "disappointed"]:
		draw_arc(Vector2(hx, my + 5.5 * s), 6.2 * s, PI + 0.35, TAU - 0.35, 10, mouth_col, 2.2 * s)
	elif mood == "surprised":
		draw_circle(Vector2(hx, my), 3.6 * s, mouth_col)
	elif mood == "serious":
		draw_line(Vector2(hx - 5.0 * s, my), Vector2(hx + 5.0 * s, my), mouth_col, 2.2 * s)
	else:
		draw_arc(Vector2(hx, my - 2.0 * s), 5.0 * s, 0.4, PI - 0.4, 8, mouth_col, 1.9 * s)
