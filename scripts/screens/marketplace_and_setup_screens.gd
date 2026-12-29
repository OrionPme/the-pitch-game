class_name MarketplaceAndSetupScreens
extends RefCounted
## Builders for Competition Marketplace, Competition Details, Idea Workshop, Team Management, and Submission.


static func build_marketplace() -> Control:
	var scroll := ScrollContainer.new()
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED

	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 48)
	margin.add_theme_constant_override("margin_right", 48)
	margin.add_theme_constant_override("margin_top", 26)
	margin.add_theme_constant_override("margin_bottom", 40)
	scroll.add_child(margin)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 18)
	margin.add_child(col)

	var header := VBoxContainer.new()
	header.add_theme_constant_override("separation", 6)
	header.add_child(ThemeFactory.make_badge("COMPETITION MARKETPLACE", ThemeFactory.ACCENT_VIOLET_BRIGHT))
	header.add_child(ThemeFactory.make_heading("Choose your arena", 30, ThemeFactory.TEXT_PRIMARY))
	header.add_child(ThemeFactory.make_body(
		"All events below are fictional. Future Cities Innovation Challenge is fully playable in this prototype; other listings open detailed previews.",
		15,
		ThemeFactory.TEXT_SECONDARY
	))
	col.add_child(header)

	for comp in CompetitionsData.LISTINGS:
		var is_playable := str(comp["status"]) == "PLAYABLE"
		var border := ThemeFactory.ACCENT_SUCCESS if is_playable else ThemeFactory.BORDER_SUBTLE
		var bg := Color(0.12, 0.16, 0.28, 0.96) if is_playable else Color(0.11, 0.12, 0.23, 0.88)
		var card := ThemeFactory.make_card(bg, border, 20)
		col.add_child(card)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 20)
		card.add_child(row)

		var info_col := VBoxContainer.new()
		info_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_col.add_theme_constant_override("separation", 6)
		row.add_child(info_col)

		var badges := HBoxContainer.new()
		badges.add_theme_constant_override("separation", 8)
		badges.add_child(ThemeFactory.make_badge(str(comp["status"]), Color(str(comp["status_color"]))))
		badges.add_child(ThemeFactory.make_badge(str(comp["category"]), ThemeFactory.ACCENT_VIOLET_BRIGHT))
		info_col.add_child(badges)

		info_col.add_child(ThemeFactory.make_heading(str(comp["name"]), 22, ThemeFactory.TEXT_PRIMARY))
		info_col.add_child(ThemeFactory.make_body(
			"%s  •  %s  •  %s" % [str(comp["organiser"]), str(comp["theme"]), str(comp["deadline"])],
			13,
			ThemeFactory.ACCENT_AMBER
		))
		info_col.add_child(ThemeFactory.make_body(str(comp["summary"]), 14, ThemeFactory.TEXT_SECONDARY))

		var action_col := VBoxContainer.new()
		action_col.alignment = BoxContainer.ALIGNMENT_CENTER
		action_col.custom_minimum_size = Vector2(190, 0)
		row.add_child(action_col)

		var btn := Button.new()
		btn.text = "Inspect & Enter →" if is_playable else "View Preview"
		btn.custom_minimum_size = Vector2(0, 44)
		if is_playable:
			ThemeFactory.apply_warm_button(btn)
		else:
			ThemeFactory.apply_ghost_button(btn)
		var cid := str(comp["id"])
		btn.pressed.connect(func():
			SceneRouter.navigate_to("competition_details", {"competition_id": cid})
		)
		action_col.add_child(btn)

	return scroll


static func build_competition_details(params: Dictionary) -> Control:
	var comp_id := str(params.get("competition_id", GameState.active_competition_id))
	var comp := CompetitionsData.get_competition(comp_id)
	var is_playable := str(comp["status"]) == "PLAYABLE"

	var scroll := ScrollContainer.new()
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED

	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 56)
	margin.add_theme_constant_override("margin_right", 56)
	margin.add_theme_constant_override("margin_top", 26)
	margin.add_theme_constant_override("margin_bottom", 42)
	scroll.add_child(margin)

	var card := ThemeFactory.make_card(Color(0.11, 0.13, 0.26, 0.96), ThemeFactory.ACCENT_SUCCESS if is_playable else ThemeFactory.BORDER_SUBTLE, 26)
	margin.add_child(card)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 16)
	card.add_child(col)

	var badge_row := HBoxContainer.new()
	badge_row.add_theme_constant_override("separation", 10)
	badge_row.add_child(ThemeFactory.make_badge(str(comp["status"]), Color(str(comp["status_color"]))))
	badge_row.add_child(ThemeFactory.make_badge(str(comp["category"]), ThemeFactory.ACCENT_VIOLET_BRIGHT))
	badge_row.add_child(ThemeFactory.make_badge(str(comp["deadline"]), ThemeFactory.ACCENT_AMBER))
	col.add_child(badge_row)

	col.add_child(ThemeFactory.make_heading(str(comp["name"]), 30, ThemeFactory.TEXT_PRIMARY))
	col.add_child(ThemeFactory.make_body(str(comp["summary"]), 15, ThemeFactory.TEXT_SECONDARY))

	var info_grid := GridContainer.new()
	info_grid.columns = 2
	info_grid.add_theme_constant_override("h_separation", 24)
	info_grid.add_theme_constant_override("v_separation", 12)
	col.add_child(info_grid)

	_add_detail_pair(info_grid, "Organiser", str(comp["organiser"]))
	_add_detail_pair(info_grid, "Theme", str(comp["theme"]))
	_add_detail_pair(info_grid, "Eligibility", str(comp["eligibility"]))
	_add_detail_pair(info_grid, "Format", str(comp["format"]))

	col.add_child(HSeparator.new())
	var split := HBoxContainer.new()
	split.add_theme_constant_override("separation", 28)
	col.add_child(split)

	var req_col := VBoxContainer.new()
	req_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	req_col.add_theme_constant_override("separation", 6)
	req_col.add_child(ThemeFactory.make_heading("Submission Requirements", 18, ThemeFactory.ACCENT_AMBER))
	for req in comp.get("requirements", []):
		req_col.add_child(ThemeFactory.make_body("• " + str(req), 14, ThemeFactory.TEXT_SECONDARY))
	split.add_child(req_col)

	var wt_col := VBoxContainer.new()
	wt_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wt_col.add_theme_constant_override("separation", 8)
	wt_col.add_child(ThemeFactory.make_heading("Evaluation Weights", 18, ThemeFactory.ACCENT_TEAL))
	var weights: Dictionary = comp.get("weights", {})
	for k in weights.keys():
		var pct := int(round(float(weights[k]) * 100.0))
		wt_col.add_child(ThemeFactory.make_stat_bar(str(JudgingEngine.CRITERION_LABELS.get(k, k)), pct, ThemeFactory.ACCENT_VIOLET_BRIGHT))
	split.add_child(wt_col)

	if is_playable:
		var threshold_note := ThemeFactory.make_body(
			"Shortlist cutoff: %d / 100 weighted application score. Not every application qualifies automatically — your preparation, clarity, and evidence determine whether you reach the stage." % int(comp.get("shortlist_threshold", 50)),
			14,
			ThemeFactory.ACCENT_SUCCESS
		)
		col.add_child(threshold_note)
	else:
		col.add_child(ThemeFactory.make_body(
			"Preview Event: This competition is displayed to illustrate the broader marketplace roadmap. Only Future Cities Innovation Challenge is playable in this prototype.",
			14,
			ThemeFactory.ACCENT_AMBER
		))

	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 12)
	footer.alignment = BoxContainer.ALIGNMENT_END
	var back_btn := Button.new()
	back_btn.text = "← Marketplace"
	ThemeFactory.apply_ghost_button(back_btn)
	back_btn.pressed.connect(func(): SceneRouter.navigate_to("marketplace"))
	footer.add_child(back_btn)

	if is_playable:
		var enter_btn := Button.new()
		enter_btn.text = "Begin THE SHORTLIST →"
		enter_btn.custom_minimum_size = Vector2(230, 48)
		ThemeFactory.apply_warm_button(enter_btn)
		enter_btn.pressed.connect(func():
			GameState.active_competition_id = comp_id
			SaveManager.save_game()
			SceneRouter.navigate_to("intro_dialogue")
		)
		footer.add_child(enter_btn)
	col.add_child(footer)

	return scroll


static func build_idea_workshop() -> Control:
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

	col.add_child(ThemeFactory.make_badge("IDEA DEVELOPMENT  •  URBAN WASTE", ThemeFactory.ACCENT_TEAL))
	col.add_child(ThemeFactory.make_heading("Shape your digital waste-management idea", 28, ThemeFactory.TEXT_PRIMARY))
	col.add_child(ThemeFactory.make_body(
		"Pick a starting concept below and tailor it in your own words. Clearer problem statements and realistic solutions score stronger during shortlisting.",
		14,
		ThemeFactory.TEXT_SECONDARY
	))

	var title_input := LineEdit.new()
	title_input.placeholder_text = "Concept title..."
	title_input.text = GameState.idea_title
	var target_input := LineEdit.new()
	target_input.placeholder_text = "Primary user / stakeholder..."
	target_input.text = GameState.idea_target_user
	var problem_input := TextEdit.new()
	problem_input.placeholder_text = "Describe the specific urban waste problem you're solving..."
	problem_input.text = GameState.idea_problem_statement
	problem_input.custom_minimum_size = Vector2(0, 78)
	problem_input.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	var solution_input := TextEdit.new()
	solution_input.placeholder_text = "Describe how your digital solution works in practice..."
	solution_input.text = GameState.idea_solution_summary
	solution_input.custom_minimum_size = Vector2(0, 78)
	solution_input.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY

	var chosen_id := {"id": GameState.selected_idea_id, "pillar": GameState.idea_focus_pillar}

	var preset_row := HBoxContainer.new()
	preset_row.add_theme_constant_override("separation", 12)
	col.add_child(preset_row)

	var preset_buttons: Array[Button] = []
	for preset in CompetitionsData.IDEA_PRESETS:
		var card := ThemeFactory.make_card(ThemeFactory.BG_PANEL, ThemeFactory.BORDER_SUBTLE, 14)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var cc := VBoxContainer.new()
		cc.add_theme_constant_override("separation", 6)
		card.add_child(cc)
		cc.add_child(ThemeFactory.make_badge(str(preset["pillar"]), ThemeFactory.ACCENT_AMBER))
		cc.add_child(ThemeFactory.make_heading(str(preset["title"]), 16, ThemeFactory.TEXT_PRIMARY))
		cc.add_child(ThemeFactory.make_body(str(preset["problem"]), 12, ThemeFactory.TEXT_MUTED))

		var pick_btn := Button.new()
		pick_btn.text = "Use Concept"
		if str(preset["id"]) == GameState.selected_idea_id:
			ThemeFactory.apply_primary_button(pick_btn)
		else:
			ThemeFactory.apply_ghost_button(pick_btn)
		var p_copy: Dictionary = preset
		pick_btn.pressed.connect(func():
			chosen_id["id"] = str(p_copy["id"])
			chosen_id["pillar"] = str(p_copy["pillar"])
			title_input.text = str(p_copy["title"])
			target_input.text = str(p_copy["target_user"])
			problem_input.text = str(p_copy["problem"])
			solution_input.text = str(p_copy["solution"])
			for b in preset_buttons:
				if b == pick_btn:
					ThemeFactory.apply_primary_button(b)
					b.text = "Selected"
				else:
					ThemeFactory.apply_ghost_button(b)
					b.text = "Use Concept"
		)
		preset_buttons.append(pick_btn)
		cc.add_child(pick_btn)
		preset_row.add_child(card)

	var form_card := ThemeFactory.make_card(Color(0.11, 0.13, 0.25, 0.94), ThemeFactory.BORDER_ACCENT, 20)
	col.add_child(form_card)
	var fc := VBoxContainer.new()
	fc.add_theme_constant_override("separation", 10)
	form_card.add_child(fc)

	fc.add_child(ThemeFactory.make_body("Idea Title", 13, ThemeFactory.ACCENT_AMBER))
	fc.add_child(title_input)
	fc.add_child(ThemeFactory.make_body("Target User / Municipal Stakeholder", 13, ThemeFactory.ACCENT_AMBER))
	fc.add_child(target_input)
	fc.add_child(ThemeFactory.make_body("Problem Statement", 13, ThemeFactory.ACCENT_AMBER))
	fc.add_child(problem_input)
	fc.add_child(ThemeFactory.make_body("Digital Solution Summary", 13, ThemeFactory.ACCENT_AMBER))
	fc.add_child(solution_input)

	var err_lbl := ThemeFactory.make_body("", 13, ThemeFactory.ACCENT_CORAL)
	fc.add_child(err_lbl)

	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 12)
	footer.alignment = BoxContainer.ALIGNMENT_END
	var back_btn := Button.new()
	back_btn.text = "← Back"
	ThemeFactory.apply_ghost_button(back_btn)
	back_btn.pressed.connect(func(): SceneRouter.go_back())

	var next_btn := Button.new()
	next_btn.text = "Save Idea & Assemble Team →"
	next_btn.custom_minimum_size = Vector2(250, 48)
	ThemeFactory.apply_warm_button(next_btn)
	next_btn.pressed.connect(func():
		if title_input.text.strip_edges().is_empty() or problem_input.text.strip_edges().length() < 15 or solution_input.text.strip_edges().length() < 15:
			err_lbl.text = "Add a clear title, problem statement, and solution summary (at least a sentence each)."
			return
		GameState.selected_idea_id = str(chosen_id["id"]) if not str(chosen_id["id"]).is_empty() else "custom_idea"
		GameState.idea_focus_pillar = str(chosen_id["pillar"]) if not str(chosen_id["pillar"]).is_empty() else "Custom Urban Approach"
		GameState.idea_title = title_input.text.strip_edges()
		GameState.idea_target_user = target_input.text.strip_edges()
		GameState.idea_problem_statement = problem_input.text.strip_edges()
		GameState.idea_solution_summary = solution_input.text.strip_edges()

		# Small transparent clarity bonus for substantive writing
		if GameState.idea_problem_statement.length() >= 80 and GameState.idea_solution_summary.length() >= 80:
			if not bool(GameState.get_flag("idea_clarity_rewarded", false)):
				GameState.apply_stat_delta("idea_clarity", 6)
				GameState.apply_stat_delta("preparation_quality", 5)
				GameState.set_flag("idea_clarity_rewarded", true)
		SaveManager.save_game()
		SceneRouter.navigate_to("team_screen")
	)
	footer.add_child(back_btn)
	footer.add_child(next_btn)
	col.add_child(footer)

	return scroll


static func build_team_screen() -> Control:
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

	col.add_child(ThemeFactory.make_badge("TEAM & PARTICIPATION MODE", ThemeFactory.ACCENT_VIOLET_BRIGHT))
	col.add_child(ThemeFactory.make_heading("Build your team — or go solo", 28, ThemeFactory.TEXT_PRIMARY))
	col.add_child(ThemeFactory.make_body(
		"Teams bring complementary strengths — and real disagreements during crunch week. Going solo keeps decisions clean, but concentrates every task on you.",
		14,
		ThemeFactory.TEXT_SECONDARY
	))

	var mode_row := HBoxContainer.new()
	mode_row.add_theme_constant_override("separation", 12)
	var team_mode_btn := Button.new()
	team_mode_btn.text = "Team Participation"
	var solo_mode_btn := Button.new()
	solo_mode_btn.text = "Solo Participation"
	mode_row.add_child(team_mode_btn)
	mode_row.add_child(solo_mode_btn)
	col.add_child(mode_row)

	var cards_row := HBoxContainer.new()
	cards_row.add_theme_constant_override("separation", 14)
	col.add_child(cards_row)

	var status_lbl := ThemeFactory.make_body("", 14, ThemeFactory.ACCENT_AMBER)
	col.add_child(status_lbl)

	var recruit_buttons := {}
	var refresh_ui := func():
		if GameState.participation_mode == "team":
			ThemeFactory.apply_primary_button(team_mode_btn)
			ThemeFactory.apply_ghost_button(solo_mode_btn)
			status_lbl.text = "Selected team members: %d / 3. Each collaborator adds distinct skills and perspectives." % GameState.recruited_team.size()
		else:
			ThemeFactory.apply_ghost_button(team_mode_btn)
			ThemeFactory.apply_primary_button(solo_mode_btn)
			status_lbl.text = "Solo mode active: faster decisions, full ownership, no teammate blind-spot checks."

		for cid in recruit_buttons.keys():
			var b: Button = recruit_buttons[cid]
			b.disabled = (GameState.participation_mode == "solo")
			var joined := GameState.recruited_team.has(cid)
			b.text = "✓ On Your Team (Remove)" if joined else "+ Recruit"
			if joined and GameState.participation_mode == "team":
				ThemeFactory.apply_warm_button(b)
			else:
				ThemeFactory.apply_ghost_button(b)

	team_mode_btn.pressed.connect(func():
		GameState.participation_mode = "team"
		refresh_ui.call()
	)
	solo_mode_btn.pressed.connect(func():
		GameState.participation_mode = "solo"
		refresh_ui.call()
	)

	for cid in CharactersData.TEAMMATE_IDS:
		var ch := CharactersData.get_character(cid)
		var card := ThemeFactory.make_card(Color(0.12, 0.14, 0.27, 0.94), Color(str(ch["accent"])).darkened(0.25), 16)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var cc := VBoxContainer.new()
		cc.add_theme_constant_override("separation", 8)
		card.add_child(cc)

		var top := HBoxContainer.new()
		top.add_theme_constant_override("separation", 12)
		var p := CharacterPortrait.new()
		p.custom_minimum_size = Vector2(76, 88)
		p.set_character(cid, "warm" if cid == "designer" else "neutral")
		top.add_child(p)
		var meta := VBoxContainer.new()
		meta.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		meta.add_child(ThemeFactory.make_heading(str(ch["name"]), 18, ThemeFactory.TEXT_PRIMARY))
		meta.add_child(ThemeFactory.make_body(str(ch["role"]), 12, Color(str(ch["accent"]))))
		meta.add_child(ThemeFactory.make_body("“%s”" % str(ch["tagline"]), 12, ThemeFactory.TEXT_MUTED))
		top.add_child(meta)
		cc.add_child(top)

		cc.add_child(ThemeFactory.make_body("Strength: %s" % str(ch["strengths"]), 12, ThemeFactory.TEXT_SECONDARY))
		cc.add_child(ThemeFactory.make_body("Watch-out: %s" % str(ch["weaknesses"]), 12, ThemeFactory.TEXT_MUTED))
		cc.add_child(ThemeFactory.make_body("View: “%s”" % str(ch["opinion"]), 12, ThemeFactory.ACCENT_AMBER))
		cc.add_child(ThemeFactory.make_stat_bar("Trust", int(GameState.team_trust.get(cid, 55)), Color(str(ch["accent"]))))

		var r_btn := Button.new()
		var cap_id: String = str(cid)
		r_btn.pressed.connect(func():
			if GameState.recruited_team.has(cap_id):
				GameState.recruited_team.erase(cap_id)
			else:
				GameState.recruited_team.append(cap_id)
			refresh_ui.call()
		)
		recruit_buttons[cid] = r_btn
		cc.add_child(r_btn)
		cards_row.add_child(card)

	refresh_ui.call()

	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 12)
	footer.alignment = BoxContainer.ALIGNMENT_END
	var back_btn := Button.new()
	back_btn.text = "← Idea Workshop"
	ThemeFactory.apply_ghost_button(back_btn)
	back_btn.pressed.connect(func(): SceneRouter.navigate_to("idea_workshop"))

	var next_btn := Button.new()
	next_btn.text = "Proceed to Submission →"
	next_btn.custom_minimum_size = Vector2(230, 48)
	ThemeFactory.apply_warm_button(next_btn)
	next_btn.pressed.connect(func():
		if GameState.participation_mode == "team" and GameState.recruited_team.is_empty():
			status_lbl.text = "Recruit at least one teammate, or switch to Solo Participation."
			return
		# Apply transparent team trade-off bonuses once per setup
		if not bool(GameState.get_flag("team_bonus_applied", false)):
			if GameState.participation_mode == "solo":
				GameState.apply_stat_delta("idea_clarity", 4)
				GameState.apply_stat_delta("preparation_quality", -3)
			else:
				if GameState.recruited_team.has("dev"):
					GameState.apply_stat_delta("preparation_quality", 6)
				if GameState.recruited_team.has("designer"):
					GameState.apply_stat_delta("creativity", 6)
				if GameState.recruited_team.has("strategist"):
					GameState.apply_stat_delta("evidence_quality", 5)
					GameState.apply_stat_delta("judge_confidence", 4)
			GameState.set_flag("team_bonus_applied", true)
		GameState.recalculate_team_trust_stat()
		SaveManager.save_game()
		SceneRouter.navigate_to("submission_screen")
	)
	footer.add_child(back_btn)
	footer.add_child(next_btn)
	col.add_child(footer)

	return scroll


static func build_submission_screen() -> Control:
	var comp := CompetitionsData.get_competition(GameState.active_competition_id)
	var scroll := ScrollContainer.new()
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED

	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 56)
	margin.add_theme_constant_override("margin_right", 56)
	margin.add_theme_constant_override("margin_top", 26)
	margin.add_theme_constant_override("margin_bottom", 42)
	scroll.add_child(margin)

	var card := ThemeFactory.make_card(Color(0.11, 0.13, 0.25, 0.96), ThemeFactory.BORDER_ACCENT, 26)
	margin.add_child(card)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 16)
	card.add_child(col)

	col.add_child(ThemeFactory.make_badge("ROUND 1 SUBMISSION", ThemeFactory.ACCENT_AMBER))
	col.add_child(ThemeFactory.make_heading("Finalise your application", 28, ThemeFactory.TEXT_PRIMARY))
	col.add_child(ThemeFactory.make_body(
		"Once submitted, the panel scores your application against the %s rubric (cutoff: %d/100)." % [
			str(comp["name"]), int(comp.get("shortlist_threshold", 50))
		],
		14,
		ThemeFactory.TEXT_SECONDARY
	))

	var summary := ThemeFactory.make_card(ThemeFactory.BG_DEEP, ThemeFactory.BORDER_SUBTLE, 18)
	col.add_child(summary)
	var sc := VBoxContainer.new()
	sc.add_theme_constant_override("separation", 8)
	summary.add_child(sc)
	sc.add_child(ThemeFactory.make_heading(GameState.idea_title, 20, ThemeFactory.ACCENT_AMBER))
	sc.add_child(ThemeFactory.make_body("Target Users: %s" % GameState.idea_target_user, 13, ThemeFactory.TEXT_MUTED))
	sc.add_child(ThemeFactory.make_body("Problem: %s" % GameState.idea_problem_statement, 14, ThemeFactory.TEXT_SECONDARY))
	sc.add_child(ThemeFactory.make_body("Solution: %s" % GameState.idea_solution_summary, 14, ThemeFactory.TEXT_SECONDARY))
	var team_text := "Solo entry"
	if GameState.participation_mode == "team":
		var names: Array[String] = []
		for cid in GameState.recruited_team:
			names.append(str(CharactersData.get_character(cid)["name"]))
		team_text = ", ".join(names)
	sc.add_child(ThemeFactory.make_body("Team: %s" % team_text, 13, ThemeFactory.ACCENT_TEAL))

	col.add_child(ThemeFactory.make_body("One last submission choice — how do you frame your final application note?", 15, ThemeFactory.TEXT_PRIMARY))

	var submit_styles := [
		{
			"label": "Attach a realistic 90-day pilot plan with clear scope limits",
			"tag": "Feasibility + Evidence",
			"consequence_summary": "Boosted feasibility and evidence credibility before shortlisting.",
			"effects": {"preparation_quality": 7, "evidence_quality": 6, "creativity": -2},
			"set_flags": {"chose_pilot_scope": true}
		},
		{
			"label": "Highlight bold city-wide transformation potential to stand out",
			"tag": "High Ambition",
			"consequence_summary": "Raised creative impact, but invited higher scrutiny on proof.",
			"effects": {"creativity": 9, "preparation_quality": -4, "evidence_quality": -3},
			"set_flags": {"overpromised_scope": true}
		},
		{
			"label": "Include field notes and baseline waste observations",
			"tag": "Proof Heavy",
			"consequence_summary": "Strong evidence lift; feels slightly more restrained creatively.",
			"effects": {"evidence_quality": 9, "idea_clarity": 5, "creativity": -2},
			"set_flags": {"cited_baseline_data": true, "field_visited": true}
		}
	]

	for style_opt in submit_styles:
		var btn := Button.new()
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.text = "[%s]   %s" % [str(style_opt["tag"]), str(style_opt["label"])]
		btn.custom_minimum_size = Vector2(0, 48)
		btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ThemeFactory.apply_ghost_button(btn)
		var captured: Dictionary = style_opt
		btn.pressed.connect(func():
			DecisionEngine.apply_choice("submission_framing", "Final application framing", captured, "Submission")
			GameState.submitted_application = true
			JudgingEngine.evaluate_shortlist(comp)
			SaveManager.save_game()
			SceneRouter.navigate_to("shortlist_result")
		)
		col.add_child(btn)

	var footer := HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_BEGIN
	var back_btn := Button.new()
	back_btn.text = "← Edit Team / Idea"
	ThemeFactory.apply_ghost_button(back_btn)
	back_btn.pressed.connect(func(): SceneRouter.navigate_to("team_screen"))
	footer.add_child(back_btn)
	col.add_child(footer)

	return scroll


static func _add_detail_pair(grid: GridContainer, label_text: String, value_text: String) -> void:
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 3)
	box.add_child(ThemeFactory.make_body(label_text.to_upper(), 11, ThemeFactory.ACCENT_VIOLET_BRIGHT))
	box.add_child(ThemeFactory.make_body(value_text, 14, ThemeFactory.TEXT_PRIMARY))
	grid.add_child(box)
