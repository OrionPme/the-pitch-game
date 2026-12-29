extends Node
## ThemeFactory — Central visual design system for THE PITCH.
## Palette: deep navy, muted violet, warm parchment neutrals, restrained amber & teal accents.
## Layout safety: Labels do NOT autowrap by default so HBoxContainers never collapse to 1-char columns.

# Core Surfaces
const BG_DEEP := Color("#0f1120")
const BG_MID := Color("#171a30")
const BG_PANEL := Color("#1d213d")
const BG_PANEL_ELEVATED := Color("#252a4c")
const BG_PANEL_SOFT := Color("#212642")

# Borders
const BORDER_SUBTLE := Color("#343a63")
const BORDER_ACCENT := Color("#7463df")
const BORDER_WARM := Color("#e2ad63")

# Accents
const ACCENT_VIOLET := Color("#7c6cf0")
const ACCENT_VIOLET_BRIGHT := Color("#9c8ff8")
const ACCENT_VIOLET_DIM := Color("#463d86")
const ACCENT_AMBER := Color("#eab365")
const ACCENT_AMBER_DIM := Color("#6a502c")
const ACCENT_TEAL := Color("#4fc4b4")
const ACCENT_CORAL := Color("#e0746b")
const ACCENT_SUCCESS := Color("#55c98f")

# Typography Colors
const TEXT_PRIMARY := Color("#f4efe7")
const TEXT_SECONDARY := Color("#c4c7de")
const TEXT_MUTED := Color("#8e93b3")
const TEXT_DARK := Color("#111322")

var app_theme: Theme


func _ready() -> void:
	app_theme = build_theme()
	var tree := get_tree()
	if tree and tree.root:
		tree.root.theme = app_theme


func build_theme() -> Theme:
	var t := Theme.new()
	t.default_font_size = 16

	t.set_color("font_color", "Label", TEXT_PRIMARY)

	t.set_stylebox("normal", "Button", make_button_style(BG_PANEL_ELEVATED, BORDER_SUBTLE, 10, 1))
	t.set_stylebox("hover", "Button", make_button_style(ACCENT_VIOLET_DIM, ACCENT_VIOLET_BRIGHT, 10, 1))
	t.set_stylebox("pressed", "Button", make_button_style(ACCENT_VIOLET, ACCENT_VIOLET_BRIGHT, 10, 1))
	t.set_stylebox("disabled", "Button", make_button_style(Color("#191c31"), Color("#292e4d"), 10, 1))
	t.set_stylebox("focus", "Button", make_button_style(BG_PANEL_ELEVATED, ACCENT_AMBER, 10, 2))
	t.set_color("font_color", "Button", TEXT_PRIMARY)
	t.set_color("font_hover_color", "Button", TEXT_PRIMARY)
	t.set_color("font_pressed_color", "Button", TEXT_PRIMARY)
	t.set_color("font_disabled_color", "Button", TEXT_MUTED)
	t.set_font_size("font_size", "Button", 15)

	t.set_stylebox("panel", "PanelContainer", make_panel_style(BG_PANEL, BORDER_SUBTLE, 14, 1, 18))

	var input_normal := make_panel_style(BG_DEEP, BORDER_SUBTLE, 10, 1, 12)
	var input_focus := make_panel_style(BG_DEEP, ACCENT_VIOLET_BRIGHT, 10, 2, 12)
	t.set_stylebox("normal", "LineEdit", input_normal)
	t.set_stylebox("focus", "LineEdit", input_focus)
	t.set_color("font_color", "LineEdit", TEXT_PRIMARY)
	t.set_color("font_placeholder_color", "LineEdit", TEXT_MUTED)
	t.set_color("caret_color", "LineEdit", ACCENT_AMBER)

	t.set_stylebox("normal", "TextEdit", input_normal)
	t.set_stylebox("focus", "TextEdit", input_focus)
	t.set_color("font_color", "TextEdit", TEXT_PRIMARY)
	t.set_color("font_placeholder_color", "TextEdit", TEXT_MUTED)
	t.set_color("caret_color", "TextEdit", ACCENT_AMBER)

	var pb_bg := make_panel_style(BG_DEEP, BORDER_SUBTLE, 6, 1, 0)
	var pb_fg := make_panel_style(ACCENT_VIOLET, Color(0, 0, 0, 0), 6, 0, 0)
	t.set_stylebox("background", "ProgressBar", pb_bg)
	t.set_stylebox("fill", "ProgressBar", pb_fg)
	t.set_color("font_color", "ProgressBar", TEXT_PRIMARY)

	t.set_stylebox("scroll", "VScrollBar", make_panel_style(BG_DEEP, Color(0, 0, 0, 0), 4, 0, 0))
	t.set_stylebox("grabber", "VScrollBar", make_panel_style(BORDER_SUBTLE, Color(0, 0, 0, 0), 4, 0, 0))
	t.set_stylebox("grabber_highlight", "VScrollBar", make_panel_style(ACCENT_VIOLET, Color(0, 0, 0, 0), 4, 0, 0))

	var sep := StyleBoxLine.new()
	sep.color = BORDER_SUBTLE
	sep.thickness = 1
	t.set_stylebox("separator", "HSeparator", sep)

	return t


func make_panel_style(
	bg: Color,
	border: Color,
	radius: int = 12,
	border_width: int = 1,
	padding: int = 16
) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(border_width)
	s.set_corner_radius_all(radius)
	s.content_margin_left = padding
	s.content_margin_right = padding
	s.content_margin_top = padding
	s.content_margin_bottom = padding
	return s


func make_button_style(
	bg: Color,
	border: Color,
	radius: int = 10,
	border_width: int = 1,
	h_pad: int = 16,
	v_pad: int = 9
) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(border_width)
	s.set_corner_radius_all(radius)
	s.content_margin_left = h_pad
	s.content_margin_right = h_pad
	s.content_margin_top = v_pad
	s.content_margin_bottom = v_pad
	return s


func apply_primary_button(btn: Button) -> void:
	btn.add_theme_stylebox_override("normal", make_button_style(ACCENT_VIOLET, ACCENT_VIOLET_BRIGHT, 10, 1))
	btn.add_theme_stylebox_override("hover", make_button_style(Color("#8c7df6"), Color("#c3b9ff"), 10, 1))
	btn.add_theme_stylebox_override("pressed", make_button_style(Color("#6252c9"), ACCENT_VIOLET_BRIGHT, 10, 1))
	btn.add_theme_color_override("font_color", TEXT_PRIMARY)
	wire_button_feedback(btn)


func apply_warm_button(btn: Button) -> void:
	btn.add_theme_stylebox_override("normal", make_button_style(ACCENT_AMBER, Color("#f7d090"), 10, 1))
	btn.add_theme_stylebox_override("hover", make_button_style(Color("#f3c57f"), Color("#ffe0ac"), 10, 1))
	btn.add_theme_stylebox_override("pressed", make_button_style(Color("#c99449"), Color("#f7d090"), 10, 1))
	btn.add_theme_color_override("font_color", TEXT_DARK)
	btn.add_theme_color_override("font_hover_color", TEXT_DARK)
	btn.add_theme_color_override("font_pressed_color", TEXT_DARK)
	wire_button_feedback(btn)


func apply_ghost_button(btn: Button) -> void:
	btn.add_theme_stylebox_override("normal", make_button_style(Color(0, 0, 0, 0), BORDER_SUBTLE, 10, 1))
	btn.add_theme_stylebox_override("hover", make_button_style(Color("#252a4c"), BORDER_ACCENT, 10, 1))
	btn.add_theme_stylebox_override("pressed", make_button_style(ACCENT_VIOLET_DIM, ACCENT_VIOLET_BRIGHT, 10, 1))
	btn.add_theme_color_override("font_color", TEXT_SECONDARY)
	wire_button_feedback(btn)


func apply_nav_button(btn: Button, is_active: bool) -> void:
	btn.autowrap_mode = TextServer.AUTOWRAP_OFF
	btn.clip_text = false
	btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn.custom_minimum_size = Vector2(0, 36)
	btn.add_theme_font_size_override("font_size", 14)
	if is_active:
		btn.add_theme_stylebox_override("normal", make_button_style(ACCENT_VIOLET_DIM, ACCENT_AMBER, 8, 1, 14, 6))
		btn.add_theme_stylebox_override("hover", make_button_style(ACCENT_VIOLET, ACCENT_AMBER, 8, 1, 14, 6))
		btn.add_theme_color_override("font_color", ACCENT_AMBER)
		btn.add_theme_color_override("font_hover_color", TEXT_PRIMARY)
	else:
		btn.add_theme_stylebox_override("normal", make_button_style(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 8, 0, 14, 6))
		btn.add_theme_stylebox_override("hover", make_button_style(Color("#252a4c"), BORDER_SUBTLE, 8, 1, 14, 6))
		btn.add_theme_stylebox_override("pressed", make_button_style(ACCENT_VIOLET_DIM, ACCENT_VIOLET_BRIGHT, 8, 1, 14, 6))
		btn.add_theme_color_override("font_color", TEXT_SECONDARY)
		btn.add_theme_color_override("font_hover_color", TEXT_PRIMARY)
	wire_button_feedback(btn)


func wire_button_feedback(btn: Button) -> void:
	if btn.has_meta("fx_wired"):
		return
	btn.set_meta("fx_wired", true)
	btn.mouse_entered.connect(func():
		if AudioManager:
			AudioManager.play_hover()
		if not bool(GameState.settings.get("reduced_motion", false)):
			var t := btn.create_tween()
			t.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			t.tween_property(btn, "modulate", Color(1.06, 1.06, 1.06, 1.0), 0.10)
	)
	btn.mouse_exited.connect(func():
		var t := btn.create_tween()
		t.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		t.tween_property(btn, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.12)
	)
	btn.pressed.connect(func():
		if AudioManager:
			AudioManager.play_click()
	)


func make_badge(text: String, accent: Color) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var bg := Color(accent.r, accent.g, accent.b, 0.16)
	var border := Color(accent.r, accent.g, accent.b, 0.55)
	var s := make_panel_style(bg, border, 999, 1, 0)
	s.content_margin_left = 10
	s.content_margin_right = 10
	s.content_margin_top = 3
	s.content_margin_bottom = 3
	panel.add_theme_stylebox_override("panel", s)

	var lbl := Label.new()
	lbl.text = text
	lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
	lbl.add_theme_color_override("font_color", accent.lightened(0.18))
	lbl.add_theme_font_size_override("font_size", 12)
	panel.add_child(lbl)
	return panel


func make_card(bg: Color = BG_PANEL, border: Color = BORDER_SUBTLE, padding: int = 18) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", make_panel_style(bg, border, 14, 1, padding))
	return panel


func make_heading(text: String, size: int = 28, color: Color = TEXT_PRIMARY, wrap: bool = true) -> Label:
	var lbl := Label.new()
	lbl.text = text
	lbl.add_theme_font_size_override("font_size", size)
	lbl.add_theme_color_override("font_color", color)
	if wrap:
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	else:
		lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
	return lbl


func make_body(text: String, size: int = 15, color: Color = TEXT_SECONDARY, wrap: bool = true) -> Label:
	var lbl := Label.new()
	lbl.text = text
	lbl.add_theme_font_size_override("font_size", size)
	lbl.add_theme_color_override("font_color", color)
	if wrap:
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	else:
		lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
	return lbl


func make_inline_label(text: String, size: int = 13, color: Color = TEXT_SECONDARY) -> Label:
	var lbl := Label.new()
	lbl.text = text
	lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
	lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	lbl.add_theme_font_size_override("font_size", size)
	lbl.add_theme_color_override("font_color", color)
	return lbl


func make_stat_bar(label_text: String, value: int, color: Color) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 4)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var name_lbl := make_inline_label(label_text, 13, TEXT_SECONDARY)
	name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS

	var val_lbl := make_inline_label("%d / 100" % clampi(value, 0, 100), 13, color)
	row.add_child(name_lbl)
	row.add_child(val_lbl)
	box.add_child(row)

	var bar := ProgressBar.new()
	bar.min_value = 0
	bar.max_value = 100
	bar.value = clampi(value, 0, 100)
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, 10)
	var fg := make_panel_style(color, Color(0, 0, 0, 0), 5, 0, 0)
	var bg := make_panel_style(BG_DEEP, BORDER_SUBTLE, 5, 1, 0)
	bar.add_theme_stylebox_override("fill", fg)
	bar.add_theme_stylebox_override("background", bg)
	box.add_child(bar)
	return box


func animate_entrance(node: Control, delay: float = 0.0, offset_y: float = 16.0) -> void:
	if bool(GameState.settings.get("reduced_motion", false)):
		node.modulate.a = 1.0
		return
	node.modulate.a = 0.0
	var allow_slide := not (node.get_parent() is BoxContainer)
	var start_y: float = node.position.y
	if allow_slide:
		node.position.y = start_y + offset_y
	var t := node.create_tween()
	t.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if delay > 0.0:
		t.tween_interval(delay)
	t.set_parallel(true)
	t.tween_property(node, "modulate:a", 1.0, 0.28)
	if allow_slide:
		t.tween_property(node, "position:y", start_y, 0.30)
