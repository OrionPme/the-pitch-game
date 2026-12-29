class_name PitchAndJudgeScreens
extends RefCounted
## Builders for the Live Pitch Presentation screen and Judge Q&A screen (with custom text answers).


static func build_pitch_screen(params: Dictionary) -> Control:
	var beat_idx := int(params.get("beat_idx", 0))
	if beat_idx >= StoryData.PITCH_BEATS.size():
		SceneRouter.navigate_to("judge_dialogue", {"q_idx": 0}, false)
		return Control.new()

	var beat: Dictionary = StoryData.PITCH_BEATS[beat_idx]
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 52)
	margin.add_theme_constant_override("margin_right", 52)
	margin.add_theme_constant_override("margin_top", 26)
	margin.add_theme_constant_override("margin_bottom", 34)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 18)
	margin.add_child(col)

	var top := HBoxContainer.new()
	var title_box := VBoxContainer.new()
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_box.add_child(ThemeFactory.make_badge("LIVE PITCH STAGE  •  FUTURE CITIES", ThemeFactory.ACCENT_AMBER))
	title_box.add_child(ThemeFactory.make_heading(str(beat["slide_title"]), 28, ThemeFactory.TEXT_PRIMARY))
	top.add_child(title_box)
	top.add_child(ThemeFactory.make_badge("Slide %d / %d" % [beat_idx + 1, StoryData.PITCH_BEATS.size()], ThemeFactory.ACCENT_VIOLET_BRIGHT))
	col.add_child(top)

	# Stylized pitch slide preview panel
	var slide := ThemeFactory.make_card(Color(0.12, 0.13, 0.27, 0.94), ThemeFactory.ACCENT_AMBER.darkened(0.2), 24)
	slide.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(slide)

	var sc := VBoxContainer.new()
	sc.add_theme_constant_override("separation", 12)
	slide.add_child(sc)
	sc.add_child(ThemeFactory.make_heading(GameState.idea_title, 24, ThemeFactory.ACCENT_AMBER))
	sc.add_child(ThemeFactory.make_body(str(beat["slide_subtitle"]), 16, ThemeFactory.TEXT_SECONDARY))
	sc.add_child(HSeparator.new())
	if beat_idx == 0:
		sc.add_child(ThemeFactory.make_body("Core Problem: %s" % GameState.idea_problem_statement, 15, ThemeFactory.TEXT_PRIMARY))
	elif beat_idx == 1:
		sc.add_child(ThemeFactory.make_body("Proposed Solution: %s" % GameState.idea_solution_summary, 15, ThemeFactory.TEXT_PRIMARY))
	else:
		sc.add_child(ThemeFactory.make_body("Target Stakeholders: %s" % GameState.idea_target_user, 15, ThemeFactory.TEXT_PRIMARY))
		sc.add_child(ThemeFactory.make_body(
			"Current Momentum — Clarity: %d  •  Evidence: %d  •  Prep: %d  •  Confidence: %d" % [
				int(GameState.stats["idea_clarity"]),
				int(GameState.stats["evidence_quality"]),
				int(GameState.stats["preparation_quality"]),
				int(GameState.stats["judge_confidence"])
			],
			13,
			ThemeFactory.ACCENT_TEAL
		))

	var prompt_lbl := ThemeFactory.make_heading(str(beat["prompt"]), 19, ThemeFactory.TEXT_PRIMARY)
	col.add_child(prompt_lbl)

	var choices_box := VBoxContainer.new()
	choices_box.add_theme_constant_override("separation", 10)
	col.add_child(choices_box)

	for ch in beat.get("choices", []):
		var btn := Button.new()
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		btn.custom_minimum_size = Vector2(0, 50)
		var tag := str(ch.get("tag", ""))
		btn.text = "[%s]   %s" % [tag, str(ch["label"])] if (bool(GameState.settings.get("show_stat_hints", true)) and not tag.is_empty()) else str(ch["label"])
		ThemeFactory.apply_ghost_button(btn)
		var captured: Dictionary = ch
		btn.pressed.connect(func():
			var entry := DecisionEngine.apply_choice(str(beat["id"]), str(beat["prompt"]), captured, "Stage Pitch")
			var delta_str := DecisionEngine.format_deltas(entry.get("stat_deltas", {}))
			GameState.notify("%s  %s" % [str(captured.get("consequence_summary", "")), delta_str], ThemeFactory.ACCENT_TEAL)
			SaveManager.save_game()
			if beat_idx + 1 < StoryData.PITCH_BEATS.size():
				SceneRouter.navigate_to("pitch_screen", {"beat_idx": beat_idx + 1}, false)
			else:
				SceneRouter.navigate_to("judge_dialogue", {"q_idx": 0}, false)
		)
		choices_box.add_child(btn)

	return margin


static func build_judge_dialogue(params: Dictionary) -> Control:
	var q_idx := int(params.get("q_idx", 0))
	if q_idx >= StoryData.JUDGE_QUESTIONS.size():
		var comp := CompetitionsData.get_competition(GameState.active_competition_id)
		JudgingEngine.evaluate_final(comp)
		SaveManager.save_game()
		SceneRouter.navigate_to("results_screen", {}, false)
		return Control.new()

	var q: Dictionary = StoryData.JUDGE_QUESTIONS[q_idx]
	var judge_id := str(q.get("judge_id", "judge_investor"))
	var judge := CharactersData.get_character(judge_id)
	var accent := Color(str(judge.get("accent", "#eab365")))
	var mood := "sceptical" if judge_id == "judge_investor" else ("warm" if judge_id == "judge_mentor" else "serious")

	var scroll := ScrollContainer.new()
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED

	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 48)
	margin.add_theme_constant_override("margin_right", 48)
	margin.add_theme_constant_override("margin_top", 22)
	margin.add_theme_constant_override("margin_bottom", 34)
	scroll.add_child(margin)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 14)
	margin.add_child(col)

	var header := HBoxContainer.new()
	var hleft := VBoxContainer.new()
	hleft.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hleft.add_child(ThemeFactory.make_badge("JUDGES' PANEL Q&A  •  %s" % str(q.get("topic", "")), accent))
	header.add_child(hleft)
	header.add_child(ThemeFactory.make_badge("Question %d / %d" % [q_idx + 1, StoryData.JUDGE_QUESTIONS.size()], ThemeFactory.ACCENT_AMBER))
	col.add_child(header)

	# Judge panel card
	var judge_card := ThemeFactory.make_card(Color(0.10, 0.11, 0.23, 0.96), accent, 20)
	col.add_child(judge_card)
	var jrow := HBoxContainer.new()
	jrow.add_theme_constant_override("separation", 18)
	judge_card.add_child(jrow)

	var portrait := CharacterPortrait.new()
	portrait.custom_minimum_size = Vector2(108, 126)
	portrait.set_character(judge_id, mood)
	jrow.add_child(portrait)

	var jcol := VBoxContainer.new()
	jcol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	jcol.add_theme_constant_override("separation", 6)
	jcol.add_child(ThemeFactory.make_heading(str(judge["name"]), 22, accent))
	jcol.add_child(ThemeFactory.make_body(str(judge["role"]), 13, ThemeFactory.TEXT_MUTED))
	jcol.add_child(ThemeFactory.make_heading("“%s”" % str(q["question"]), 20, ThemeFactory.TEXT_PRIMARY))
	jrow.add_child(jcol)

	# Response options container
	var options_wrap := VBoxContainer.new()
	options_wrap.add_theme_constant_override("separation", 9)
	col.add_child(options_wrap)

	# Reaction panel (revealed after answering)
	var reaction_card := ThemeFactory.make_card(Color(0.12, 0.17, 0.30, 0.96), ThemeFactory.ACCENT_TEAL, 18)
	reaction_card.visible = false
	var rcol := VBoxContainer.new()
	rcol.add_theme_constant_override("separation", 10)
	reaction_card.add_child(rcol)
	var r_title := ThemeFactory.make_heading("%s responds:" % str(judge["short_name"]), 18, accent)
	var r_text := ThemeFactory.make_body("", 16, ThemeFactory.TEXT_PRIMARY)
	var r_meta := ThemeFactory.make_body("", 13, ThemeFactory.ACCENT_TEAL)
	var r_next := Button.new()
	r_next.text = "Next Question →" if q_idx + 1 < StoryData.JUDGE_QUESTIONS.size() else "See Final Results →"
	r_next.custom_minimum_size = Vector2(220, 46)
	ThemeFactory.apply_warm_button(r_next)
	r_next.pressed.connect(func():
		SceneRouter.navigate_to("judge_dialogue", {"q_idx": q_idx + 1}, false)
	)
	rcol.add_child(r_title)
	rcol.add_child(r_text)
	rcol.add_child(r_meta)
	var r_btn_row := HBoxContainer.new()
	r_btn_row.alignment = BoxContainer.ALIGNMENT_END
	r_btn_row.add_child(r_next)
	rcol.add_child(r_btn_row)
	col.add_child(reaction_card)

	var show_reaction := func(reaction_line: String, summary_line: String, deltas: Dictionary):
		options_wrap.visible = false
		r_text.text = "“%s”" % reaction_line
		var dstr := DecisionEngine.format_deltas(deltas)
		r_meta.text = "%s\n%s" % [summary_line, dstr] if not dstr.is_empty() else summary_line
		reaction_card.visible = true
		ThemeFactory.animate_entrance(reaction_card, 0.0, 14.0)
		var conf_delta := int(deltas.get("judge_confidence", 0))
		if conf_delta >= 5:
			portrait.play_reaction("confident")
			if AudioManager:
				AudioManager.play_positive()
		elif conf_delta <= -4:
			portrait.play_reaction("disagree")
		else:
			portrait.play_reaction("neutral")
		SaveManager.save_game()

	# Suggested choices A-D
	var letters := ["A", "B", "C", "D"]
	var choices: Array = q.get("choices", [])
	for i in range(choices.size()):
		var ch: Dictionary = choices[i]
		var btn := Button.new()
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		btn.custom_minimum_size = Vector2(0, 48)
		var tag := str(ch.get("tag", ""))
		var prefix := "%s." % letters[i] if i < letters.size() else "•"
		btn.text = "%s  [%s]  %s" % [prefix, tag, str(ch["label"])] if (bool(GameState.settings.get("show_stat_hints", true)) and not tag.is_empty()) else "%s  %s" % [prefix, str(ch["label"])]
		ThemeFactory.apply_ghost_button(btn)
		var captured: Dictionary = ch
		btn.pressed.connect(func():
			var entry := DecisionEngine.apply_choice(str(q["id"]), str(q["question"]), captured, str(judge["name"]))
			show_reaction.call(str(captured.get("reaction", "Noted.")), str(captured.get("consequence_summary", "")), entry.get("stat_deltas", {}))
		)
		options_wrap.add_child(btn)

	# Option E — Custom Answer with transparent deterministic evaluator
	var custom_card := ThemeFactory.make_card(Color(0.13, 0.14, 0.27, 0.90), ThemeFactory.BORDER_SUBTLE, 14)
	var ccol := VBoxContainer.new()
	ccol.add_theme_constant_override("separation", 8)
	custom_card.add_child(ccol)
	ccol.add_child(ThemeFactory.make_body(
		"E. Write your own answer (transparent rule-based check — no AI model is used in this prototype)",
		13,
		ThemeFactory.ACCENT_AMBER
	))
	var custom_input := TextEdit.new()
	custom_input.placeholder_text = "Type how you'd answer this judge. Strong answers mention evidence/metrics, operational feasibility, urban users, and honest risks or limits..."
	custom_input.custom_minimum_size = Vector2(0, 74)
	custom_input.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	ccol.add_child(custom_input)

	var custom_err := ThemeFactory.make_body("", 13, ThemeFactory.ACCENT_CORAL)
	ccol.add_child(custom_err)

	var custom_btn := Button.new()
	custom_btn.text = "Submit Custom Answer"
	ThemeFactory.apply_primary_button(custom_btn)
	custom_btn.pressed.connect(func():
		var txt := custom_input.text.strip_edges()
		if txt.length() < 4:
			custom_err.text = "Write a brief response before submitting."
			return
		var eval_res := DecisionEngine.evaluate_custom_answer(str(q["id"]), str(q["question"]), txt, q.get("rubrics", {}))
		var eval_choice: Dictionary = eval_res["choice"]
		var entry := DecisionEngine.apply_choice(str(q["id"]), str(q["question"]), eval_choice, str(judge["name"]), txt)
		show_reaction.call(str(eval_res["reaction"]), str(eval_choice["consequence_summary"]), entry.get("stat_deltas", {}))
	)
	var cbtn_row := HBoxContainer.new()
	cbtn_row.alignment = BoxContainer.ALIGNMENT_END
	cbtn_row.add_child(custom_btn)
	ccol.add_child(cbtn_row)
	options_wrap.add_child(custom_card)

	return scroll
