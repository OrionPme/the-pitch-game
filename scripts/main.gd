extends Control
## Main application shell for THE PITCH.
## Fixed-height horizontal header (never wraps vertically), clipped content host,
## layered animated SceneBackdrop, cinematic fade transitions, and toast banner.

var _backdrop: SceneBackdrop
var _top_bar: PanelContainer
var _brand_lbl: Label
var _nav_player_lbl: Label
var _nav_buttons: Dictionary = {}
var _screen_host: Control
var _fade_rect: ColorRect
var _toast_panel: PanelContainer
var _toast_lbl: Label
var _toast_timer: float = 0.0
var _active_tween: Tween

const SCREEN_BACKDROPS := {
	"main_menu": "menu",
	"new_game": "workspace",
	"profile": "incubator",
	"settings": "incubator",
	"marketplace": "incubator",
	"competition_details": "hackathon",
	"intro_dialogue": "workspace",
	"idea_workshop": "workspace",
	"team_screen": "team_meeting",
	"submission_screen": "workspace",
	"shortlist_result": "results",
	"prep_dialogue": "team_meeting",
	"competition_day": "auditorium",
	"pitch_screen": "auditorium",
	"judge_dialogue": "judges_panel",
	"results_screen": "results",
	"decision_history": "incubator"
}

const SCREEN_NAV_ACTIVE := {
	"marketplace": "marketplace",
	"competition_details": "marketplace",
	"profile": "profile",
	"decision_history": "decision_history",
	"settings": "settings"
}


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_shell()
	resized.connect(_apply_responsive_header)

	SceneRouter.screen_changed.connect(_on_screen_changed)
	GameState.notification_requested.connect(_show_toast)
	GameState.state_changed.connect(_refresh_top_bar)

	_apply_responsive_header()
	_swap_screen("main_menu", {})


func _process(delta: float) -> void:
	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.0:
			_toast_panel.visible = false


func _build_shell() -> void:
	_backdrop = SceneBackdrop.new()
	add_child(_backdrop)
	_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var main_col := VBoxContainer.new()
	main_col.add_theme_constant_override("separation", 0)
	add_child(main_col)
	main_col.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# Compact, fixed-height horizontal header (never expands vertically)
	_top_bar = PanelContainer.new()
	_top_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_top_bar.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_top_bar.custom_minimum_size = Vector2(0, 56)
	_top_bar.clip_contents = true
	var bar_style := ThemeFactory.make_panel_style(Color(0.07, 0.08, 0.17, 0.96), ThemeFactory.BORDER_SUBTLE, 0, 0, 0)
	bar_style.border_width_bottom = 1
	bar_style.content_margin_left = 20
	bar_style.content_margin_right = 20
	bar_style.content_margin_top = 8
	bar_style.content_margin_bottom = 8
	_top_bar.add_theme_stylebox_override("panel", bar_style)
	main_col.add_child(_top_bar)

	var bar_row := HBoxContainer.new()
	bar_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar_row.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar_row.add_theme_constant_override("separation", 8)
	_top_bar.add_child(bar_row)

	var home_btn := Button.new()
	home_btn.text = "THE PITCH"
	home_btn.autowrap_mode = TextServer.AUTOWRAP_OFF
	home_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	home_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	home_btn.custom_minimum_size = Vector2(108, 36)
	home_btn.add_theme_font_size_override("font_size", 15)
	ThemeFactory.apply_nav_button(home_btn, false)
	home_btn.add_theme_color_override("font_color", ThemeFactory.ACCENT_AMBER)
	home_btn.pressed.connect(func():
		SceneRouter.navigate_to("main_menu", {}, false)
	)
	bar_row.add_child(home_btn)

	_brand_lbl = ThemeFactory.make_inline_label("•  The Shortlist", 13, ThemeFactory.TEXT_MUTED)
	bar_row.add_child(_brand_lbl)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar_row.add_child(spacer)

	_nav_player_lbl = ThemeFactory.make_inline_label("", 13, ThemeFactory.TEXT_SECONDARY)
	_nav_player_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	bar_row.add_child(_nav_player_lbl)

	var nav_items := [
		{"label": "Events", "screen": "marketplace"},
		{"label": "Profile", "screen": "profile"},
		{"label": "History", "screen": "decision_history"},
		{"label": "Settings", "screen": "settings"}
	]
	for item in nav_items:
		var b := Button.new()
		b.text = str(item["label"])
		var target := str(item["screen"])
		ThemeFactory.apply_nav_button(b, false)
		b.pressed.connect(func(): SceneRouter.navigate_to(target))
		_nav_buttons[target] = b
		bar_row.add_child(b)

	var save_btn := Button.new()
	save_btn.text = "Save"
	save_btn.autowrap_mode = TextServer.AUTOWRAP_OFF
	save_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	save_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	save_btn.custom_minimum_size = Vector2(74, 36)
	ThemeFactory.apply_primary_button(save_btn)
	save_btn.pressed.connect(func():
		var res := SaveManager.save_game()
		if AudioManager:
			AudioManager.play_positive()
		_show_toast(str(res["message"]), ThemeFactory.ACCENT_SUCCESS if bool(res["ok"]) else ThemeFactory.ACCENT_CORAL)
	)
	bar_row.add_child(save_btn)

	# Content host strictly occupies remaining viewport below header.
	# Using MarginContainer with 0 margins guarantees every screen fills the exact host rect
	# with zero stale anchor offset expansion on first frame (critical for Godot 4 Web).
	_screen_host = MarginContainer.new()
	_screen_host.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_screen_host.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_screen_host.clip_contents = true
	_screen_host.add_theme_constant_override("margin_left", 0)
	_screen_host.add_theme_constant_override("margin_right", 0)
	_screen_host.add_theme_constant_override("margin_top", 0)
	_screen_host.add_theme_constant_override("margin_bottom", 0)
	main_col.add_child(_screen_host)

	# Toast banner
	_toast_panel = ThemeFactory.make_card(Color(0.10, 0.13, 0.27, 0.97), ThemeFactory.ACCENT_TEAL, 12)
	_toast_panel.visible = false
	_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_toast_panel.offset_left = -390
	_toast_panel.offset_right = -20
	_toast_panel.offset_top = 66
	_toast_panel.offset_bottom = 120
	_toast_lbl = ThemeFactory.make_body("", 13, ThemeFactory.TEXT_PRIMARY, true)
	_toast_panel.add_child(_toast_lbl)
	add_child(_toast_panel)

	# Fade transition overlay
	_fade_rect = ColorRect.new()
	_fade_rect.color = Color(0.05, 0.06, 0.12, 0.0)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fade_rect)
	_fade_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _apply_responsive_header() -> void:
	if _brand_lbl == null or _nav_player_lbl == null:
		return
	var w := size.x
	_brand_lbl.visible = (w >= 920.0)
	_nav_player_lbl.visible = (w >= 1120.0 and not GameState.player_name.is_empty())


func _on_screen_changed(screen_id: String, params: Dictionary) -> void:
	var animate := bool(GameState.settings.get("transitions_enabled", true)) and not bool(GameState.settings.get("reduced_motion", false))
	if animate:
		if _active_tween:
			_active_tween.kill()
		_active_tween = create_tween()
		_active_tween.tween_property(_fade_rect, "color:a", 0.78, 0.13)
		_active_tween.tween_callback(func(): _swap_screen(screen_id, params))
		_active_tween.tween_property(_fade_rect, "color:a", 0.0, 0.22)
	else:
		_swap_screen(screen_id, params)


func _swap_screen(screen_id: String, params: Dictionary) -> void:
	for child in _screen_host.get_children():
		child.queue_free()

	_backdrop.set_scene_type(str(SCREEN_BACKDROPS.get(screen_id, "incubator")))
	_top_bar.visible = (screen_id != "main_menu")
	_refresh_active_nav(screen_id)
	_refresh_top_bar()
	_apply_responsive_header()

	var view: Control = null
	match screen_id:
		"main_menu":
			view = MenuAndProfileScreens.build_main_menu()
		"new_game":
			view = MenuAndProfileScreens.build_new_game()
		"profile":
			view = MenuAndProfileScreens.build_profile()
		"settings":
			view = MenuAndProfileScreens.build_settings()
		"marketplace":
			view = MarketplaceAndSetupScreens.build_marketplace()
		"competition_details":
			view = MarketplaceAndSetupScreens.build_competition_details(params)
		"idea_workshop":
			view = MarketplaceAndSetupScreens.build_idea_workshop()
		"team_screen":
			view = MarketplaceAndSetupScreens.build_team_screen()
		"submission_screen":
			view = MarketplaceAndSetupScreens.build_submission_screen()
		"shortlist_result":
			view = ResultsAndHistoryScreens.build_shortlist_result()
		"pitch_screen":
			view = PitchAndJudgeScreens.build_pitch_screen(params)
		"judge_dialogue":
			view = PitchAndJudgeScreens.build_judge_dialogue(params)
		"results_screen":
			view = ResultsAndHistoryScreens.build_results_screen()
		"decision_history":
			view = ResultsAndHistoryScreens.build_decision_history()
		"intro_dialogue":
			view = _build_dialogue_screen("intro_story", "idea_workshop")
		"prep_dialogue":
			view = _build_dialogue_screen("prep_disagreement", "competition_day")
		"competition_day":
			view = _build_dialogue_screen("competition_day_intro", "pitch_screen")
		_:
			view = MenuAndProfileScreens.build_main_menu()

	if view != null:
		view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		view.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_screen_host.add_child(view)
		ThemeFactory.animate_entrance(view, 0.0, 12.0)


func _build_dialogue_screen(sequence_id: String, next_screen: String) -> Control:
	var dv := DialogueView.new()
	dv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dv.size_flags_vertical = Control.SIZE_EXPAND_FILL
	dv.sequence_completed.connect(func(_seq_id: String):
		SaveManager.save_game()
		SceneRouter.navigate_to(next_screen, {"beat_idx": 0} if next_screen == "pitch_screen" else {})
	)
	_screen_host.add_child(dv)
	dv.call_deferred("start_sequence", sequence_id)
	return null


func _refresh_active_nav(screen_id: String) -> void:
	var active_key := str(SCREEN_NAV_ACTIVE.get(screen_id, ""))
	for key in _nav_buttons.keys():
		var b: Button = _nav_buttons[key]
		ThemeFactory.apply_nav_button(b, str(key) == active_key)


func _refresh_top_bar() -> void:
	if GameState.player_name.is_empty():
		_nav_player_lbl.text = ""
	else:
		_nav_player_lbl.text = "%s  •  Trust %d  •  Confidence %d" % [
			GameState.player_name,
			int(GameState.stats.get("team_trust", 55)),
			int(GameState.stats.get("judge_confidence", 50))
		]


func _show_toast(message: String, accent: Color) -> void:
	_toast_lbl.text = message
	var s := ThemeFactory.make_panel_style(Color(0.09, 0.12, 0.24, 0.97), accent, 10, 1, 12)
	_toast_panel.add_theme_stylebox_override("panel", s)
	_toast_panel.visible = true
	_toast_timer = 3.2
	ThemeFactory.animate_entrance(_toast_panel, 0.0, -10.0)
