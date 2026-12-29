class_name DialogueView
extends Control
## Animated visual-novel dialogue engine for THE PITCH.
## Features smooth panel entrances, staggered choice animations, speaker reactions,
## typewriter reveal with subtle audio blips, skip control, and conditional branching.

signal sequence_completed(sequence_id: String)

var sequence_id: String = ""
var sequence_title: String = ""
var _nodes: Array[Dictionary] = []
var _node_index: int = 0
var _full_text: String = ""
var _visible_chars: float = 0.0
var _last_drawn_chars: int = 0
var _typing: bool = false
var _choice_made_for_node: Dictionary = {}
var _feedback_text: String = ""

var _title_lbl: Label
var _progress_lbl: Label
var _dialogue_panel: PanelContainer
var _portrait: CharacterPortrait
var _speaker_lbl: Label
var _role_lbl: Label
var _text_lbl: Label
var _feedback_panel: PanelContainer
var _feedback_lbl: Label
var _choices_box: VBoxContainer
var _back_btn: Button
var _skip_btn: Button
var _next_btn: Button


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_ui()


func start_sequence(seq_id: String) -> void:
	var seq: Dictionary = StoryData.SEQUENCES.get(seq_id, {})
	if seq.is_empty():
		sequence_completed.emit(seq_id)
		return

	sequence_id = seq_id
	sequence_title = str(seq.get("title", "Story"))
	_choice_made_for_node.clear()
	_feedback_text = ""

	_nodes.clear()
	for node_var in seq.get("nodes", []):
		if node_var is Dictionary:
			_nodes.append(node_var)

	_node_index = _find_next_eligible(0, 1)
	if _node_index < 0:
		sequence_completed.emit(sequence_id)
		return

	GameState.current_dialogue_sequence = sequence_id
	GameState.current_dialogue_index = _node_index
	if not GameState.seen_sequences.has(sequence_id):
		GameState.seen_sequences.append(sequence_id)
	ThemeFactory.animate_entrance(_dialogue_panel, 0.0, 22.0)
	_render_current_node()


func _process(delta: float) -> void:
	if not _typing:
		return
	var speed := 44.0
	var setting := str(GameState.settings.get("text_speed", "Normal"))
	if setting == "Fast":
		speed = 92.0
	elif setting == "Instant" or bool(GameState.settings.get("reduced_motion", false)):
		_finish_typing()
		return

	_visible_chars += delta * speed
	var cur := int(_visible_chars)
	if cur >= _full_text.length():
		_finish_typing()
	else:
		_text_lbl.visible_characters = cur
		if cur > _last_drawn_chars:
			_last_drawn_chars = cur
			if AudioManager and cur % 3 == 0:
				AudioManager.play_dialogue_blip()


func _build_ui() -> void:
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 36)
	margin.add_theme_constant_override("margin_right", 36)
	margin.add_theme_constant_override("margin_top", 22)
	margin.add_theme_constant_override("margin_bottom", 24)
	add_child(margin)

	var root_col := VBoxContainer.new()
	root_col.add_theme_constant_override("separation", 12)
	margin.add_child(root_col)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	_title_lbl = ThemeFactory.make_heading("", 24, ThemeFactory.TEXT_PRIMARY, true)
	_progress_lbl = ThemeFactory.make_inline_label("", 13, ThemeFactory.ACCENT_AMBER)
	header.add_child(_title_lbl)
	header.add_child(_progress_lbl)
	root_col.add_child(header)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_col.add_child(spacer)

	_choices_box = VBoxContainer.new()
	_choices_box.add_theme_constant_override("separation", 8)
	root_col.add_child(_choices_box)

	_feedback_panel = ThemeFactory.make_card(Color("#1e2640"), ThemeFactory.ACCENT_TEAL, 12)
	_feedback_lbl = ThemeFactory.make_body("", 14, ThemeFactory.TEXT_PRIMARY, true)
	_feedback_panel.add_child(_feedback_lbl)
	_feedback_panel.visible = false
	root_col.add_child(_feedback_panel)

	_dialogue_panel = ThemeFactory.make_card(Color(0.09, 0.10, 0.20, 0.95), ThemeFactory.BORDER_ACCENT, 20)
	root_col.add_child(_dialogue_panel)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 20)
	_dialogue_panel.add_child(hbox)

	_portrait = CharacterPortrait.new()
	_portrait.custom_minimum_size = Vector2(118, 136)
	_portrait.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hbox.add_child(_portrait)

	var body_col := VBoxContainer.new()
	body_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body_col.add_theme_constant_override("separation", 8)
	hbox.add_child(body_col)

	var speaker_row := HBoxContainer.new()
	speaker_row.add_theme_constant_override("separation", 12)
	_speaker_lbl = ThemeFactory.make_inline_label("", 20, ThemeFactory.ACCENT_AMBER)
	_role_lbl = ThemeFactory.make_inline_label("", 13, ThemeFactory.TEXT_MUTED)
	_role_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_role_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	speaker_row.add_child(_speaker_lbl)
	speaker_row.add_child(_role_lbl)
	body_col.add_child(speaker_row)

	_text_lbl = ThemeFactory.make_body("", 17, ThemeFactory.TEXT_PRIMARY, true)
	_text_lbl.custom_minimum_size = Vector2(0, 74)
	_text_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_col.add_child(_text_lbl)

	var nav_row := HBoxContainer.new()
	nav_row.add_theme_constant_override("separation", 10)
	nav_row.alignment = BoxContainer.ALIGNMENT_END
	_back_btn = Button.new()
	_back_btn.text = "← Back"
	ThemeFactory.apply_ghost_button(_back_btn)
	_back_btn.pressed.connect(_on_back_pressed)

	_skip_btn = Button.new()
	_skip_btn.text = "Reveal"
	ThemeFactory.apply_ghost_button(_skip_btn)
	_skip_btn.pressed.connect(_finish_typing)

	_next_btn = Button.new()
	_next_btn.text = "Continue →"
	ThemeFactory.apply_primary_button(_next_btn)
	_next_btn.pressed.connect(_on_next_pressed)

	nav_row.add_child(_back_btn)
	nav_row.add_child(_skip_btn)
	nav_row.add_child(_next_btn)
	body_col.add_child(nav_row)


func _render_current_node() -> void:
	for child in _choices_box.get_children():
		child.queue_free()

	var node: Dictionary = _nodes[_node_index]
	var speaker_id := str(node.get("speaker", "narrator"))
	var info := CharactersData.get_character(speaker_id)

	_title_lbl.text = sequence_title
	_progress_lbl.text = "Beat %d / %d" % [_node_index + 1, _nodes.size()]

	var mood := str(node.get("mood", ""))
	if mood.is_empty():
		if speaker_id == "judge_investor":
			mood = "sceptical"
		elif speaker_id == "judge_mentor":
			mood = "warm"
		elif speaker_id == "judge_tech":
			mood = "serious"
		elif speaker_id == "designer":
			mood = "confident"
		else:
			mood = "neutral"
	_portrait.set_character(speaker_id, mood)

	var sname := str(info.get("name", ""))
	if sname.is_empty():
		_speaker_lbl.text = "THE SHORTLIST"
		_speaker_lbl.add_theme_color_override("font_color", ThemeFactory.ACCENT_VIOLET_BRIGHT)
		_role_lbl.text = "Narrative"
	else:
		_speaker_lbl.text = sname
		_speaker_lbl.add_theme_color_override("font_color", Color(str(info.get("accent", "#eab365"))))
		_role_lbl.text = str(info.get("role", ""))

	_full_text = str(node.get("text", ""))
	_text_lbl.text = _full_text
	_last_drawn_chars = 0
	if str(GameState.settings.get("text_speed", "Normal")) == "Instant" or bool(GameState.settings.get("reduced_motion", false)):
		_finish_typing()
	else:
		_text_lbl.visible_characters = 0
		_visible_chars = 0.0
		_typing = true
		_skip_btn.visible = true

	if _feedback_text.is_empty():
		_feedback_panel.visible = false
	else:
		_feedback_lbl.text = _feedback_text
		_feedback_panel.visible = true
		ThemeFactory.animate_entrance(_feedback_panel, 0.0, 10.0)

	var choices: Array = node.get("choices", [])
	var already_picked := _choice_made_for_node.has(_node_index)
	_back_btn.disabled = (_find_next_eligible(_node_index - 1, -1) < 0)

	if not choices.is_empty() and not already_picked:
		_next_btn.visible = false
		_render_choices(choices, node, speaker_id)
	else:
		_next_btn.visible = true
		var next_idx := _find_next_eligible(_node_index + 1, 1)
		_next_btn.text = "Continue →" if next_idx >= 0 else "Proceed →"


func _render_choices(choices: Array, node: Dictionary, speaker_id: String) -> void:
	for idx in range(choices.size()):
		var choice: Dictionary = choices[idx]
		var btn := Button.new()
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var label := str(choice.get("label", "Option"))
		var tag := str(choice.get("tag", ""))
		if bool(GameState.settings.get("show_stat_hints", true)) and not tag.is_empty():
			btn.text = "[%s]   %s" % [tag, label]
		else:
			btn.text = label
		btn.custom_minimum_size = Vector2(0, 48)
		btn.add_theme_stylebox_override("normal", ThemeFactory.make_button_style(Color(0.14, 0.16, 0.30, 0.96), ThemeFactory.BORDER_SUBTLE, 10, 1))
		btn.add_theme_stylebox_override("hover", ThemeFactory.make_button_style(ThemeFactory.ACCENT_VIOLET_DIM, ThemeFactory.ACCENT_AMBER, 10, 1))
		ThemeFactory.wire_button_feedback(btn)
		var captured_choice := choice.duplicate(true)
		var captured_node := node.duplicate(true)
		btn.pressed.connect(func(): _on_choice_selected(captured_choice, captured_node, speaker_id))
		_choices_box.add_child(btn)
		ThemeFactory.animate_entrance(btn, 0.05 * float(idx), 12.0)


func _on_choice_selected(choice: Dictionary, node: Dictionary, speaker_id: String) -> void:
	_finish_typing()
	var info := CharactersData.get_character(speaker_id)
	var speaker_name := str(info.get("name", "Story"))
	var entry := DecisionEngine.apply_choice(
		"%s_%d" % [sequence_id, _node_index],
		str(node.get("text", "")),
		choice,
		speaker_name
	)
	_choice_made_for_node[_node_index] = str(choice.get("label", ""))

	var delta_str := DecisionEngine.format_deltas(entry.get("stat_deltas", {}))
	var summary := str(choice.get("consequence_summary", ""))
	if not delta_str.is_empty():
		_feedback_text = "%s\n%s" % [summary, delta_str]
	else:
		_feedback_text = summary
	if AudioManager:
		AudioManager.play_positive()
	GameState.notify("Decision recorded: %s" % str(choice.get("label", "")), ThemeFactory.ACCENT_TEAL)
	_advance()


func _on_next_pressed() -> void:
	if _typing:
		_finish_typing()
		return
	_feedback_text = ""
	_advance()


func _on_back_pressed() -> void:
	_feedback_text = ""
	var prev_idx := _find_next_eligible(_node_index - 1, -1)
	if prev_idx >= 0:
		_node_index = prev_idx
		GameState.current_dialogue_index = _node_index
		_render_current_node()


func _advance() -> void:
	var next_idx := _find_next_eligible(_node_index + 1, 1)
	if next_idx >= 0:
		_node_index = next_idx
		GameState.current_dialogue_index = _node_index
		_render_current_node()
	else:
		sequence_completed.emit(sequence_id)


func _find_next_eligible(start_idx: int, step: int) -> int:
	var i := start_idx
	while i >= 0 and i < _nodes.size():
		var cond: Dictionary = _nodes[i].get("condition", {})
		if DecisionEngine.check_condition(cond):
			return i
		i += step
	return -1


func _finish_typing() -> void:
	_typing = false
	_text_lbl.visible_characters = -1
	if _skip_btn:
		_skip_btn.visible = false
