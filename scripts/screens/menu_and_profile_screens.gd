class_name MenuAndProfileScreens
extends RefCounted
## Builders for Main Menu, New Game, Player Profile, and Settings screens.


static func build_main_menu() -> Control:
	var root := MarginContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("margin_left", 68)
	root.add_theme_constant_override("margin_right", 68)
	root.add_theme_constant_override("margin_top", 56)
	root.add_theme_constant_override("margin_bottom", 44)

	var layout := HBoxContainer.new()
	layout.add_theme_constant_override("separation", 40)
	root.add_child(layout)

	# Left hero column
	var hero := VBoxContainer.new()
	hero.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hero.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hero.add_theme_constant_override("separation", 18)
	layout.add_child(hero)

	var badge_row := HBoxContainer.new()
	badge_row.add_child(ThemeFactory.make_badge("INDIE NARRATIVE PROTOTYPE  •  CHAPTER 1: THE SHORTLIST", ThemeFactory.ACCENT_AMBER))
	hero.add_child(badge_row)

	var title := ThemeFactory.make_heading("THE PITCH", 68, ThemeFactory.TEXT_PRIMARY)
	hero.add_child(title)

	var tagline := ThemeFactory.make_body(
		"Every idea has a story.\nEvery decision has consequences.",
		22,
		ThemeFactory.TEXT_SECONDARY
	)
	hero.add_child(tagline)

	var pitch_blurb := ThemeFactory.make_body(
		"Enter a fictional startup ecosystem. Build an urban waste-management concept, assemble a team or go solo, clear the shortlist, handle backstage disagreements, and face a sceptical judging panel.",
		15,
		ThemeFactory.TEXT_MUTED
	)
	pitch_blurb.custom_minimum_size = Vector2(520, 0)
	hero.add_child(pitch_blurb)

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 8)
	hero.add_child(spacer)

	var btn_col := VBoxContainer.new()
	btn_col.custom_minimum_size = Vector2(310, 0)
	btn_col.add_theme_constant_override("separation", 12)
	hero.add_child(btn_col)

	if SaveManager.has_save():
		var cont_btn := Button.new()
		var summary := SaveManager.get_save_summary()
		if bool(summary.get("corrupted", false)):
			cont_btn.text = "Recover / Continue Save"
		else:
			cont_btn.text = "Continue — %s" % str(summary.get("player_name", "Founder"))
		cont_btn.custom_minimum_size = Vector2(0, 50)
		ThemeFactory.apply_warm_button(cont_btn)
		cont_btn.pressed.connect(func():
			var res := SaveManager.load_game()
			if bool(res["ok"]):
				GameState.notify(str(res["message"]), ThemeFactory.ACCENT_SUCCESS)
				var target := GameState.last_story_screen
				if target.is_empty() or target == "main_menu":
					target = "marketplace"
				SceneRouter.clear_history()
				SceneRouter.navigate_to(target, {}, false)
			else:
				GameState.notify(str(res["message"]), ThemeFactory.ACCENT_CORAL)
		)
		btn_col.add_child(cont_btn)

	var new_btn := Button.new()
	new_btn.text = "Start New Game"
	new_btn.custom_minimum_size = Vector2(0, 50)
	ThemeFactory.apply_primary_button(new_btn)
	new_btn.pressed.connect(func():
		GameState.reset_new_game()
		SceneRouter.clear_history()
		SceneRouter.navigate_to("new_game", {}, false)
	)
	btn_col.add_child(new_btn)

	var row_btns := HBoxContainer.new()
	row_btns.add_theme_constant_override("separation", 10)
	var settings_btn := Button.new()
	settings_btn.text = "Settings"
	settings_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ThemeFactory.apply_ghost_button(settings_btn)
	settings_btn.pressed.connect(func(): SceneRouter.navigate_to("settings"))

	var quit_btn := Button.new()
	quit_btn.text = "Quit"
	quit_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ThemeFactory.apply_ghost_button(quit_btn)
	quit_btn.pressed.connect(func():
		var tree := root.get_tree()
		if tree:
			tree.quit()
	)
	row_btns.add_child(settings_btn)
	row_btns.add_child(quit_btn)
	btn_col.add_child(row_btns)

	# Right stylized showcase card
	var right_card := ThemeFactory.make_card(Color(0.11, 0.13, 0.25, 0.88), ThemeFactory.BORDER_SUBTLE, 24)
	right_card.custom_minimum_size = Vector2(360, 0)
	right_card.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	layout.add_child(right_card)

	var card_col := VBoxContainer.new()
	card_col.add_theme_constant_override("separation", 14)
	right_card.add_child(card_col)

	card_col.add_child(ThemeFactory.make_badge("FEATURED EVENT", ThemeFactory.ACCENT_TEAL))
	card_col.add_child(ThemeFactory.make_heading("Future Cities\nInnovation Challenge", 24, ThemeFactory.TEXT_PRIMARY))
	card_col.add_child(ThemeFactory.make_body(
		"Urban waste is mounting. Three judges are waiting. Your idea is only the beginning.",
		14,
		ThemeFactory.TEXT_SECONDARY
	))

	var sep := HSeparator.new()
	card_col.add_child(sep)

	var cast_label := ThemeFactory.make_body("Meet the Cast", 13, ThemeFactory.ACCENT_AMBER)
	card_col.add_child(cast_label)

	var portrait_row := HBoxContainer.new()
	portrait_row.add_theme_constant_override("separation", 10)
	for cid in ["dev", "designer", "strategist"]:
		var p := CharacterPortrait.new()
		p.custom_minimum_size = Vector2(92, 106)
		p.set_character(cid, "warm" if cid == "designer" else "neutral")
		portrait_row.add_child(p)
	card_col.add_child(portrait_row)

	card_col.add_child(ThemeFactory.make_body(
		"• Real shortlisting & judging criteria\n• Team disagreements with trade-offs\n• Custom judge Q&A answers\n• Multiple endings & local save/load",
		13,
		ThemeFactory.TEXT_MUTED
	))

	return root


static func build_new_game() -> Control:
	var scroll := ScrollContainer.new()
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED

	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 96)
	margin.add_theme_constant_override("margin_right", 96)
	margin.add_theme_constant_override("margin_top", 38)
	margin.add_theme_constant_override("margin_bottom", 48)
	scroll.add_child(margin)

	var card := ThemeFactory.make_card(Color(0.11, 0.13, 0.25, 0.94), ThemeFactory.BORDER_ACCENT, 28)
	margin.add_child(card)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 18)
	card.add_child(col)

	col.add_child(ThemeFactory.make_badge("NEW FOUNDER PROFILE", ThemeFactory.ACCENT_VIOLET_BRIGHT))
	col.add_child(ThemeFactory.make_heading("Who are you stepping into the room as?", 30, ThemeFactory.TEXT_PRIMARY))
	col.add_child(ThemeFactory.make_body(
		"Your identity sets the tone for your journey. There is no right answer — pick what feels like a story you want to play.",
		15,
		ThemeFactory.TEXT_SECONDARY
	))

	# Name
	col.add_child(ThemeFactory.make_body("Founder Name", 14, ThemeFactory.ACCENT_AMBER))
	var name_input := LineEdit.new()
	name_input.placeholder_text = "e.g. Aarav, Maya, Kiran..."
	name_input.text = GameState.player_name
	name_input.custom_minimum_size = Vector2(0, 44)
	col.add_child(name_input)

	# Background selector
	col.add_child(ThemeFactory.make_body("Starting Background", 14, ThemeFactory.ACCENT_AMBER))
	var bg_options := [
		{"label": "Product Thinker — loves clear flows & framing", "value": "Product Thinker", "stat": "idea_clarity"},
		{"label": "Technical Builder — trusts systems & feasibility", "value": "Technical Builder", "stat": "preparation_quality"},
		{"label": "Research Mind — wants real numbers before pitching", "value": "Research Mind", "stat": "evidence_quality"},
		{"label": "Storyteller — wins rooms with creative angles", "value": "Storyteller", "stat": "creativity"}
	]
	var selected_bg := {"value": GameState.player_background, "stat": "idea_clarity"}
	var bg_grid := GridContainer.new()
	bg_grid.columns = 2
	bg_grid.add_theme_constant_override("h_separation", 12)
	bg_grid.add_theme_constant_override("v_separation", 10)
	var bg_buttons: Array[Button] = []
	for opt in bg_options:
		var btn := Button.new()
		btn.text = str(opt["label"])
		btn.toggle_mode = true
		btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		btn.custom_minimum_size = Vector2(0, 52)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if str(opt["value"]) == selected_bg["value"]:
			btn.button_pressed = true
			ThemeFactory.apply_primary_button(btn)
		else:
			ThemeFactory.apply_ghost_button(btn)
		var captured_opt: Dictionary = opt
		btn.pressed.connect(func():
			selected_bg["value"] = str(captured_opt["value"])
			selected_bg["stat"] = str(captured_opt["stat"])
			for b in bg_buttons:
				b.button_pressed = (b == btn)
				if b == btn:
					ThemeFactory.apply_primary_button(b)
				else:
					ThemeFactory.apply_ghost_button(b)
		)
		bg_buttons.append(btn)
		bg_grid.add_child(btn)
	col.add_child(bg_grid)

	# Motivation
	col.add_child(ThemeFactory.make_body("Why are you entering competitions?", 14, ThemeFactory.ACCENT_AMBER))
	var mot_input := LineEdit.new()
	mot_input.placeholder_text = "e.g. Solve real urban waste problems without hype"
	mot_input.text = GameState.player_motivation
	mot_input.custom_minimum_size = Vector2(0, 44)
	col.add_child(mot_input)

	var error_lbl := ThemeFactory.make_body("", 14, ThemeFactory.ACCENT_CORAL)
	col.add_child(error_lbl)

	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 12)
	actions.alignment = BoxContainer.ALIGNMENT_END
	var back_btn := Button.new()
	back_btn.text = "← Main Menu"
	ThemeFactory.apply_ghost_button(back_btn)
	back_btn.pressed.connect(func(): SceneRouter.navigate_to("main_menu", {}, false))

	var begin_btn := Button.new()
	begin_btn.text = "Enter the Ecosystem →"
	begin_btn.custom_minimum_size = Vector2(220, 48)
	ThemeFactory.apply_warm_button(begin_btn)
	begin_btn.pressed.connect(func():
		var cleaned := name_input.text.strip_edges()
		if cleaned.is_empty():
			error_lbl.text = "Please enter a name to begin."
			return
		GameState.player_name = cleaned
		GameState.player_background = str(selected_bg["value"])
		var mot := mot_input.text.strip_edges()
		if not mot.is_empty():
			GameState.player_motivation = mot
		# Subtle grounded starting edge based on chosen background
		GameState.apply_stat_delta(str(selected_bg["stat"]), 6)
		SaveManager.save_game()
		GameState.notify("Welcome to THE PITCH, %s." % cleaned, ThemeFactory.ACCENT_TEAL)
		SceneRouter.navigate_to("marketplace")
	)
	actions.add_child(back_btn)
	actions.add_child(begin_btn)
	col.add_child(actions)

	return scroll


static func build_profile() -> Control:
	var scroll := ScrollContainer.new()
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED

	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 48)
	margin.add_theme_constant_override("margin_right", 48)
	margin.add_theme_constant_override("margin_top", 28)
	margin.add_theme_constant_override("margin_bottom", 40)
	scroll.add_child(margin)

	var root_col := VBoxContainer.new()
	root_col.add_theme_constant_override("separation", 18)
	margin.add_child(root_col)

	var top_card := ThemeFactory.make_card(Color(0.12, 0.14, 0.27, 0.94), ThemeFactory.BORDER_ACCENT, 22)
	root_col.add_child(top_card)
	var top_col := VBoxContainer.new()
	top_col.add_theme_constant_override("separation", 8)
	top_card.add_child(top_col)
	top_col.add_child(ThemeFactory.make_badge("FOUNDER PROFILE", ThemeFactory.ACCENT_AMBER))
	top_col.add_child(ThemeFactory.make_heading(
		GameState.player_name if not GameState.player_name.is_empty() else "Unnamed Founder",
		30,
		ThemeFactory.TEXT_PRIMARY
	))
	top_col.add_child(ThemeFactory.make_body(
		"%s  •  Mode: %s  •  Decisions logged: %d" % [
			GameState.player_background,
			"Team (%d)" % GameState.recruited_team.size() if GameState.participation_mode == "team" else "Solo",
			GameState.decision_history.size()
		],
		14,
		ThemeFactory.TEXT_SECONDARY
	))
	top_col.add_child(ThemeFactory.make_body("Motivation: %s" % GameState.player_motivation, 14, ThemeFactory.TEXT_MUTED))

	var grid := HBoxContainer.new()
	grid.add_theme_constant_override("separation", 18)
	root_col.add_child(grid)

	# Stats card
	var stats_card := ThemeFactory.make_card(ThemeFactory.BG_PANEL, ThemeFactory.BORDER_SUBTLE, 20)
	stats_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_child(stats_card)
	var sc := VBoxContainer.new()
	sc.add_theme_constant_override("separation", 12)
	stats_card.add_child(sc)
	sc.add_child(ThemeFactory.make_heading("Current Standing", 20, ThemeFactory.TEXT_PRIMARY))
	var colors := {
		"team_trust": ThemeFactory.ACCENT_TEAL,
		"judge_confidence": ThemeFactory.ACCENT_AMBER,
		"idea_clarity": ThemeFactory.ACCENT_VIOLET_BRIGHT,
		"evidence_quality": ThemeFactory.ACCENT_SUCCESS,
		"creativity": Color("#e88fc4"),
		"preparation_quality": Color("#64a9f5"),
		"team_coordination": ThemeFactory.ACCENT_TEAL,
		"competition_performance": ThemeFactory.ACCENT_AMBER
	}
	for key in GameState.STAT_LABELS.keys():
		sc.add_child(ThemeFactory.make_stat_bar(
			str(GameState.STAT_LABELS[key]),
			int(GameState.stats.get(key, 50)),
			colors.get(key, ThemeFactory.ACCENT_VIOLET)
		))

	# Outcomes & Team Trust card
	var right_col := VBoxContainer.new()
	right_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_col.add_theme_constant_override("separation", 16)
	grid.add_child(right_col)

	var idea_card := ThemeFactory.make_card(ThemeFactory.BG_PANEL, ThemeFactory.BORDER_SUBTLE, 20)
	right_col.add_child(idea_card)
	var ic := VBoxContainer.new()
	ic.add_theme_constant_override("separation", 6)
	idea_card.add_child(ic)
	ic.add_child(ThemeFactory.make_heading("Active Idea", 20, ThemeFactory.TEXT_PRIMARY))
	ic.add_child(ThemeFactory.make_body(
		GameState.idea_title if not GameState.idea_title.is_empty() else "Not drafted yet — visit Idea Workshop.",
		15,
		ThemeFactory.ACCENT_AMBER
	))
	if not GameState.idea_problem_statement.is_empty():
		ic.add_child(ThemeFactory.make_body(GameState.idea_problem_statement, 13, ThemeFactory.TEXT_MUTED))

	var trust_card := ThemeFactory.make_card(ThemeFactory.BG_PANEL, ThemeFactory.BORDER_SUBTLE, 20)
	right_col.add_child(trust_card)
	var tc := VBoxContainer.new()
	tc.add_theme_constant_override("separation", 10)
	trust_card.add_child(tc)
	tc.add_child(ThemeFactory.make_heading("Relationships", 20, ThemeFactory.TEXT_PRIMARY))
	for cid in CharactersData.TEAMMATE_IDS:
		var ch := CharactersData.get_character(cid)
		var label_suffix := " (On Team)" if GameState.recruited_team.has(cid) else " (Available)"
		tc.add_child(ThemeFactory.make_stat_bar(
			str(ch["name"]) + label_suffix,
			int(GameState.team_trust.get(cid, 55)),
			Color(str(ch["accent"]))
		))

	var out_card := ThemeFactory.make_card(ThemeFactory.BG_PANEL, ThemeFactory.BORDER_SUBTLE, 20)
	right_col.add_child(out_card)
	var oc := VBoxContainer.new()
	oc.add_theme_constant_override("separation", 6)
	out_card.add_child(oc)
	oc.add_child(ThemeFactory.make_heading("Completed Outcomes", 20, ThemeFactory.TEXT_PRIMARY))
	if GameState.completed_outcomes.is_empty():
		oc.add_child(ThemeFactory.make_body("No competitions completed yet.", 14, ThemeFactory.TEXT_MUTED))
	else:
		for item in GameState.completed_outcomes:
			oc.add_child(ThemeFactory.make_body(
				"• %s — %s (%d/100)" % [str(item.get("competition_name", "")), str(item.get("ending_title", "")), int(item.get("score", 0))],
				14,
				ThemeFactory.TEXT_SECONDARY
			))

	return scroll


static func build_settings() -> Control:
	var scroll := ScrollContainer.new()
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED

	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 96)
	margin.add_theme_constant_override("margin_right", 96)
	margin.add_theme_constant_override("margin_top", 38)
	margin.add_theme_constant_override("margin_bottom", 48)
	scroll.add_child(margin)

	var card := ThemeFactory.make_card(Color(0.11, 0.13, 0.25, 0.94), ThemeFactory.BORDER_SUBTLE, 28)
	margin.add_child(card)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 18)
	card.add_child(col)

	col.add_child(ThemeFactory.make_badge("SETTINGS & SAVE DATA", ThemeFactory.ACCENT_VIOLET_BRIGHT))
	col.add_child(ThemeFactory.make_heading("Preferences", 28, ThemeFactory.TEXT_PRIMARY))

	# Text speed selector
	var speed_row := HBoxContainer.new()
	speed_row.add_theme_constant_override("separation", 12)
	var speed_lbl := ThemeFactory.make_body("Dialogue Text Speed", 16, ThemeFactory.TEXT_PRIMARY)
	speed_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	speed_row.add_child(speed_lbl)
	var speed_btns: Array[Button] = []
	for opt in ["Normal", "Fast", "Instant"]:
		var b := Button.new()
		b.text = opt
		if str(GameState.settings.get("text_speed", "Normal")) == opt:
			ThemeFactory.apply_primary_button(b)
		else:
			ThemeFactory.apply_ghost_button(b)
		var captured: String = str(opt)
		b.pressed.connect(func():
			GameState.settings["text_speed"] = captured
			for other in speed_btns:
				if other == b:
					ThemeFactory.apply_primary_button(other)
				else:
					ThemeFactory.apply_ghost_button(other)
			SaveManager.save_game()
		)
		speed_btns.append(b)
		speed_row.add_child(b)
	col.add_child(speed_row)

	# Hint tags toggle
	var hint_check := CheckButton.new()
	hint_check.text = "Show strategy tags on dialogue choices"
	hint_check.button_pressed = bool(GameState.settings.get("show_stat_hints", true))
	hint_check.toggled.connect(func(v: bool):
		GameState.settings["show_stat_hints"] = v
		SaveManager.save_game()
	)
	col.add_child(hint_check)

	# Transitions toggle
	var trans_check := CheckButton.new()
	trans_check.text = "Enable screen fade transitions"
	trans_check.button_pressed = bool(GameState.settings.get("transitions_enabled", true))
	trans_check.toggled.connect(func(v: bool):
		GameState.settings["transitions_enabled"] = v
		SaveManager.save_game()
	)
	col.add_child(trans_check)

	# Reduced motion toggle
	var motion_check := CheckButton.new()
	motion_check.text = "Reduced motion (disable parallax, particles & bounce animations)"
	motion_check.button_pressed = bool(GameState.settings.get("reduced_motion", false))
	motion_check.toggled.connect(func(v: bool):
		GameState.settings["reduced_motion"] = v
		SaveManager.save_game()
	)
	col.add_child(motion_check)

	# Audio mute toggle
	var mute_check := CheckButton.new()
	mute_check.text = "Mute procedural UI & dialogue sound cues"
	mute_check.button_pressed = bool(GameState.settings.get("audio_muted", false))
	mute_check.toggled.connect(func(v: bool):
		GameState.settings["audio_muted"] = v
		SaveManager.save_game()
	)
	col.add_child(mute_check)

	# SFX volume slider
	var vol_row := HBoxContainer.new()
	vol_row.add_theme_constant_override("separation", 12)
	var vol_lbl := ThemeFactory.make_inline_label("Sound Cue Volume", 15, ThemeFactory.TEXT_PRIMARY)
	vol_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var vol_slider := HSlider.new()
	vol_slider.min_value = 0.0
	vol_slider.max_value = 1.0
	vol_slider.step = 0.05
	vol_slider.value = float(GameState.settings.get("sfx_volume", 0.55))
	vol_slider.custom_minimum_size = Vector2(200, 24)
	vol_slider.value_changed.connect(func(v: float):
		GameState.settings["sfx_volume"] = v
		SaveManager.save_game()
	)
	vol_row.add_child(vol_lbl)
	vol_row.add_child(vol_slider)
	col.add_child(vol_row)

	col.add_child(HSeparator.new())
	col.add_child(ThemeFactory.make_heading("Local Save Management", 20, ThemeFactory.TEXT_PRIMARY))

	var status_lbl := ThemeFactory.make_body(
		"Saves are stored locally on your machine using JSON with an automatic backup copy.",
		14,
		ThemeFactory.TEXT_MUTED
	)
	col.add_child(status_lbl)

	var save_row := HBoxContainer.new()
	save_row.add_theme_constant_override("separation", 12)
	var save_btn := Button.new()
	save_btn.text = "Save Now"
	ThemeFactory.apply_primary_button(save_btn)
	save_btn.pressed.connect(func():
		var res := SaveManager.save_game()
		status_lbl.text = str(res["message"])
		GameState.notify(str(res["message"]), ThemeFactory.ACCENT_SUCCESS if bool(res["ok"]) else ThemeFactory.ACCENT_CORAL)
	)

	var load_btn := Button.new()
	load_btn.text = "Load Saved Game"
	ThemeFactory.apply_ghost_button(load_btn)
	load_btn.pressed.connect(func():
		var res := SaveManager.load_game()
		status_lbl.text = str(res["message"])
		if bool(res["ok"]):
			GameState.notify(str(res["message"]), ThemeFactory.ACCENT_TEAL)
			SceneRouter.navigate_to(GameState.last_story_screen, {}, false)
	)

	var clear_btn := Button.new()
	clear_btn.text = "Delete Save Data"
	ThemeFactory.apply_ghost_button(clear_btn)
	clear_btn.pressed.connect(func():
		SaveManager.delete_save()
		status_lbl.text = "Local save and backup files removed."
		GameState.notify("Local save deleted.", ThemeFactory.ACCENT_AMBER)
	)

	save_row.add_child(save_btn)
	save_row.add_child(load_btn)
	save_row.add_child(clear_btn)
	col.add_child(save_row)

	var footer := HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_END
	var back_btn := Button.new()
	back_btn.text = "← Back"
	ThemeFactory.apply_ghost_button(back_btn)
	back_btn.pressed.connect(func(): SceneRouter.go_back())
	footer.add_child(back_btn)
	col.add_child(footer)

	return scroll
