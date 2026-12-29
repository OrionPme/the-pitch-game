class_name ResultsAndHistoryScreens
extends RefCounted
## Builders for Shortlist Result, Final Results & Multiple Endings, and Decision History screens.


static func build_shortlist_result() -> Control:
	var res := GameState.shortlist_result
	if res.is_empty():
		var comp := CompetitionsData.get_competition(GameState.active_competition_id)
		res = JudgingEngine.evaluate_shortlist(comp)

	var passed := bool(res.get("passed", false))
	var accent := ThemeFactory.ACCENT_SUCCESS if passed else ThemeFactory.ACCENT_CORAL

	var scroll := ScrollContainer.new()
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED

	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 48)
	margin.add_theme_constant_override("margin_right", 48)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 40)
	scroll.add_child(margin)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 16)
	margin.add_child(col)

	var hero := ThemeFactory.make_card(Color(0.11, 0.13, 0.25, 0.96), accent, 24)
	col.add_child(hero)
	ThemeFactory.animate_entrance(hero, 0.04, 18.0)
	if AudioManager:
		AudioManager.play_reveal()
	var hc := VBoxContainer.new()
	hc.add_theme_constant_override("separation", 8)
	hero.add_child(hc)
	hc.add_child(ThemeFactory.make_badge("SHORTLIST VERDICT: %s" % ("SELECTED" if passed else "NOT SHORTLISTED"), accent))
	hc.add_child(ThemeFactory.make_heading(
		"You're on the shortlist!" if passed else "Missed the shortlist this round.",
		32,
		ThemeFactory.TEXT_PRIMARY
	))
	hc.add_child(ThemeFactory.make_heading(
		"Application Score: %d / 100   (Cutoff: %d)" % [int(res.get("score", 0)), int(res.get("threshold", 50))],
		20,
		accent
	))
	hc.add_child(ThemeFactory.make_body(str(res.get("reason", "")), 15, ThemeFactory.TEXT_SECONDARY))

	var split := HBoxContainer.new()
	split.add_theme_constant_override("separation", 16)
	col.add_child(split)

	# Criteria breakdown
	var crit_card := ThemeFactory.make_card(ThemeFactory.BG_PANEL, ThemeFactory.BORDER_SUBTLE, 20)
	crit_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	split.add_child(crit_card)
	var cc := VBoxContainer.new()
	cc.add_theme_constant_override("separation", 10)
	crit_card.add_child(cc)
	cc.add_child(ThemeFactory.make_heading("Round 1 Scoring Breakdown", 19, ThemeFactory.TEXT_PRIMARY))
	var cscores: Dictionary = res.get("criteria_scores", {})
	var weights: Dictionary = res.get("weights", {})
	for k in weights.keys():
		var w_pct := int(round(float(weights[k]) * 100.0))
		cc.add_child(ThemeFactory.make_stat_bar(
			"%s (%d%%)" % [str(JudgingEngine.CRITERION_LABELS.get(k, k)), w_pct],
			int(cscores.get(k, 50)),
			accent if int(cscores.get(k, 50)) >= int(res.get("threshold", 50)) else ThemeFactory.ACCENT_AMBER
		))

	# Judge review notes
	var notes_card := ThemeFactory.make_card(ThemeFactory.BG_PANEL, ThemeFactory.BORDER_SUBTLE, 20)
	notes_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	split.add_child(notes_card)
	var nc := VBoxContainer.new()
	nc.add_theme_constant_override("separation", 12)
	notes_card.add_child(nc)
	nc.add_child(ThemeFactory.make_heading("Panel Review Notes", 19, ThemeFactory.TEXT_PRIMARY))
	for note in res.get("judge_notes", []):
		var nbox := VBoxContainer.new()
		nbox.add_theme_constant_override("separation", 2)
		nbox.add_child(ThemeFactory.make_body(
			"%s  •  %s  [%s]" % [str(note["judge"]), str(note["role"]), str(note["verdict"])],
			13,
			ThemeFactory.ACCENT_AMBER
		))
		nbox.add_child(ThemeFactory.make_body("“%s”" % str(note["comment"]), 13, ThemeFactory.TEXT_SECONDARY))
		nc.add_child(nbox)

	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 12)
	footer.alignment = BoxContainer.ALIGNMENT_END
	var hist_btn := Button.new()
	hist_btn.text = "Decision History"
	ThemeFactory.apply_ghost_button(hist_btn)
	hist_btn.pressed.connect(func(): SceneRouter.navigate_to("decision_history"))
	footer.add_child(hist_btn)

	if passed:
		var go_btn := Button.new()
		go_btn.text = "Enter Team Prep & Disagreement →"
		go_btn.custom_minimum_size = Vector2(270, 48)
		ThemeFactory.apply_warm_button(go_btn)
		go_btn.pressed.connect(func():
			SceneRouter.navigate_to("prep_dialogue")
		)
		footer.add_child(go_btn)
	else:
		var revise_btn := Button.new()
		revise_btn.text = "Revise Idea & Reapply"
		ThemeFactory.apply_primary_button(revise_btn)
		revise_btn.pressed.connect(func():
			SceneRouter.navigate_to("idea_workshop")
		)
		var report_btn := Button.new()
		report_btn.text = "Accept Result & View Report →"
		ThemeFactory.apply_ghost_button(report_btn)
		report_btn.pressed.connect(func():
			var comp := CompetitionsData.get_competition(GameState.active_competition_id)
			JudgingEngine.evaluate_final(comp)
			SaveManager.save_game()
			SceneRouter.navigate_to("results_screen")
		)
		footer.add_child(revise_btn)
		footer.add_child(report_btn)

	col.add_child(footer)
	return scroll


static func build_results_screen() -> Control:
	var res := GameState.final_result
	if res.is_empty():
		var comp := CompetitionsData.get_competition(GameState.active_competition_id)
		res = JudgingEngine.evaluate_final(comp)

	var accent := Color(str(res.get("ending_accent", "#7c6cf0")))
	var scroll := ScrollContainer.new()
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED

	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 48)
	margin.add_theme_constant_override("margin_right", 48)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 40)
	scroll.add_child(margin)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 16)
	margin.add_child(col)

	var hero := ThemeFactory.make_card(Color(0.11, 0.13, 0.25, 0.96), accent, 26)
	col.add_child(hero)
	ThemeFactory.animate_entrance(hero, 0.05, 22.0)
	if AudioManager:
		AudioManager.play_reveal()
	var hc := VBoxContainer.new()
	hc.add_theme_constant_override("separation", 8)
	hero.add_child(hc)
	hc.add_child(ThemeFactory.make_badge("COMPETITION OUTCOME  •  %s" % str(res.get("competition_name", "")), accent))
	hc.add_child(ThemeFactory.make_heading(str(res.get("ending_title", "Results")), 34, ThemeFactory.TEXT_PRIMARY))
	hc.add_child(ThemeFactory.make_body(str(res.get("ending_subtitle", "")), 16, ThemeFactory.TEXT_SECONDARY))
	hc.add_child(ThemeFactory.make_heading(
		"Final Score: %d / 100   •   Strongest: %s   •   Weakest: %s" % [
			int(res.get("score", 0)),
			str(res.get("strongest_criterion", "")),
			str(res.get("weakest_criterion", ""))
		],
		16,
		accent
	))

	var split := HBoxContainer.new()
	split.add_theme_constant_override("separation", 16)
	col.add_child(split)

	var crit_card := ThemeFactory.make_card(ThemeFactory.BG_PANEL, ThemeFactory.BORDER_SUBTLE, 20)
	crit_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	split.add_child(crit_card)
	var cc := VBoxContainer.new()
	cc.add_theme_constant_override("separation", 10)
	crit_card.add_child(cc)
	cc.add_child(ThemeFactory.make_heading("Final Judging Criteria", 19, ThemeFactory.TEXT_PRIMARY))
	var cscores: Dictionary = res.get("criteria_scores", {})
	var weights: Dictionary = res.get("weights", {})
	for k in weights.keys():
		var w_pct := int(round(float(weights[k]) * 100.0))
		cc.add_child(ThemeFactory.make_stat_bar(
			"%s (%d%%)" % [str(JudgingEngine.CRITERION_LABELS.get(k, k)), w_pct],
			int(cscores.get(k, 50)),
			ThemeFactory.ACCENT_VIOLET_BRIGHT
		))

	var refl_card := ThemeFactory.make_card(ThemeFactory.BG_PANEL, ThemeFactory.BORDER_SUBTLE, 20)
	refl_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	split.add_child(refl_card)
	var rc := VBoxContainer.new()
	rc.add_theme_constant_override("separation", 10)
	refl_card.add_child(rc)
	rc.add_child(ThemeFactory.make_heading("What Shaped Your Result", 19, ThemeFactory.ACCENT_AMBER))
	for pt in res.get("reflection_points", []):
		rc.add_child(ThemeFactory.make_body("• " + str(pt), 14, ThemeFactory.TEXT_SECONDARY))
	rc.add_child(HSeparator.new())
	rc.add_child(ThemeFactory.make_body(
		"Decisions logged: %d   •   Custom judge answers: %d   •   Team trust: %d" % [
			GameState.decision_history.size(),
			GameState.custom_answers.size(),
			int(GameState.stats.get("team_trust", 55))
		],
		13,
		ThemeFactory.TEXT_MUTED
	))

	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 12)
	footer.alignment = BoxContainer.ALIGNMENT_END
	var hist_btn := Button.new()
	hist_btn.text = "Full Decision Report"
	ThemeFactory.apply_ghost_button(hist_btn)
	hist_btn.pressed.connect(func(): SceneRouter.navigate_to("decision_history"))

	var menu_btn := Button.new()
	menu_btn.text = "Main Menu"
	ThemeFactory.apply_ghost_button(menu_btn)
	menu_btn.pressed.connect(func(): SceneRouter.navigate_to("main_menu", {}, false))

	var another_btn := Button.new()
	another_btn.text = "Enter Another Competition →"
	another_btn.custom_minimum_size = Vector2(240, 48)
	ThemeFactory.apply_warm_button(another_btn)
	another_btn.pressed.connect(func():
		GameState.reset_for_another_competition()
		SaveManager.save_game()
		SceneRouter.clear_history()
		SceneRouter.navigate_to("marketplace", {}, false)
	)
	footer.add_child(hist_btn)
	footer.add_child(menu_btn)
	footer.add_child(another_btn)
	col.add_child(footer)

	return scroll


static func build_decision_history() -> Control:
	var scroll := ScrollContainer.new()
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED

	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 48)
	margin.add_theme_constant_override("margin_right", 48)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 40)
	scroll.add_child(margin)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 14)
	margin.add_child(col)

	var header := HBoxContainer.new()
	var hbox := VBoxContainer.new()
	hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_child(ThemeFactory.make_badge("DECISION HISTORY & REFLECTION", ThemeFactory.ACCENT_VIOLET_BRIGHT))
	hbox.add_child(ThemeFactory.make_heading("Every choice on record (%d)" % GameState.decision_history.size(), 28, ThemeFactory.TEXT_PRIMARY))
	header.add_child(hbox)
	var back_btn := Button.new()
	back_btn.text = "← Back"
	ThemeFactory.apply_ghost_button(back_btn)
	back_btn.pressed.connect(func(): SceneRouter.go_back())
	header.add_child(back_btn)
	col.add_child(header)

	if GameState.decision_history.is_empty():
		var empty_card := ThemeFactory.make_card(ThemeFactory.BG_PANEL, ThemeFactory.BORDER_SUBTLE, 24)
		empty_card.add_child(ThemeFactory.make_body("No decisions recorded yet. Start the Future Cities challenge to build your story log.", 15, ThemeFactory.TEXT_MUTED))
		col.add_child(empty_card)
		return scroll

	for i in range(GameState.decision_history.size()):
		var entry: Dictionary = GameState.decision_history[i]
		var is_custom := bool(entry.get("is_custom", false))
		var card := ThemeFactory.make_card(ThemeFactory.BG_PANEL, ThemeFactory.ACCENT_AMBER if is_custom else ThemeFactory.BORDER_SUBTLE, 16)
		col.add_child(card)
		var ec := VBoxContainer.new()
		ec.add_theme_constant_override("separation", 5)
		card.add_child(ec)

		var meta_row := HBoxContainer.new()
		meta_row.add_theme_constant_override("separation", 8)
		meta_row.add_child(ThemeFactory.make_badge("#%d  •  %s" % [i + 1, str(entry.get("speaker", "Story"))], ThemeFactory.ACCENT_VIOLET_BRIGHT))
		if is_custom:
			meta_row.add_child(ThemeFactory.make_badge("CUSTOM ANSWER", ThemeFactory.ACCENT_AMBER))
		ec.add_child(meta_row)

		ec.add_child(ThemeFactory.make_heading(str(entry.get("choice_label", "")), 17, ThemeFactory.TEXT_PRIMARY))
		if not str(entry.get("prompt", "")).is_empty():
			ec.add_child(ThemeFactory.make_body("Prompt: %s" % str(entry.get("prompt", "")), 13, ThemeFactory.TEXT_MUTED))
		if is_custom and not str(entry.get("custom_text", "")).is_empty():
			ec.add_child(ThemeFactory.make_body("Your answer: “%s”" % str(entry.get("custom_text", "")), 13, ThemeFactory.ACCENT_AMBER))
		if not str(entry.get("summary", "")).is_empty():
			ec.add_child(ThemeFactory.make_body(str(entry.get("summary", "")), 13, ThemeFactory.TEXT_SECONDARY))
		var dstr := DecisionEngine.format_deltas(entry.get("stat_deltas", {}))
		if not dstr.is_empty():
			ec.add_child(ThemeFactory.make_body(dstr, 12, ThemeFactory.ACCENT_TEAL))

	return scroll
