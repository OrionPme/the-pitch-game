extends Node
## GameState — Persistent runtime state for THE PITCH.
## Holds player identity, selected idea, team composition, core variables,
## story flags, decision history, evaluation results, and user settings.

signal state_changed
signal stat_updated(stat_name: String, new_value: int, delta: int)
signal notification_requested(message: String, accent: Color)

const SAVE_SCHEMA_VERSION := 1

# Player Profile
var player_name: String = ""
var player_role: String = "Founder"
var player_background: String = "Product Thinker"
var player_motivation: String = "Build something useful for real communities"
var player_avatar_color: String = "#7c6cf0"

# Idea State
var selected_idea_id: String = ""
var idea_title: String = ""
var idea_problem_statement: String = ""
var idea_solution_summary: String = ""
var idea_target_user: String = ""
var idea_focus_pillar: String = ""

# Competition State
var active_competition_id: String = "future_cities_2026"
var participation_mode: String = "team" # "team" or "solo"
var recruited_team: Array[String] = []
var submitted_application: bool = false
var shortlist_evaluated: bool = false
var is_shortlisted: bool = false
var shortlist_result: Dictionary = {}
var final_result: Dictionary = {}
var pitch_completed: bool = false
var completed_outcomes: Array[Dictionary] = []

# Story & Navigation Progress
var current_screen: String = "main_menu"
var last_story_screen: String = "intro_dialogue"
var current_dialogue_sequence: String = ""
var current_dialogue_index: int = 0
var seen_sequences: Array[String] = []
var flags: Dictionary = {}
var decision_history: Array[Dictionary] = []
var custom_answers: Array[Dictionary] = []
var team_trust: Dictionary = {
	"dev": 55,
	"designer": 55,
	"strategist": 55
}

# Core Evaluation & Consequence Variables (0-100)
var stats: Dictionary = {
	"team_trust": 55,
	"judge_confidence": 50,
	"idea_clarity": 45,
	"evidence_quality": 40,
	"creativity": 50,
	"preparation_quality": 40,
	"team_coordination": 50,
	"competition_performance": 45
}

# Game Settings
var settings: Dictionary = {
	"text_speed": "Normal", # "Fast", "Normal", "Instant"
	"transitions_enabled": true,
	"show_stat_hints": true,
	"reduced_motion": false,
	"audio_muted": false,
	"sfx_volume": 0.55,
	"player_pronoun_style": "Founder"
}

const STAT_LABELS := {
	"team_trust": "Team Trust",
	"judge_confidence": "Judge Confidence",
	"idea_clarity": "Idea Clarity",
	"evidence_quality": "Evidence Quality",
	"creativity": "Creativity",
	"preparation_quality": "Preparation Quality",
	"team_coordination": "Team Coordination",
	"competition_performance": "Competition Performance"
}

const DEFAULT_STATS := {
	"team_trust": 55,
	"judge_confidence": 50,
	"idea_clarity": 45,
	"evidence_quality": 40,
	"creativity": 50,
	"preparation_quality": 40,
	"team_coordination": 50,
	"competition_performance": 45
}


func reset_new_game() -> void:
	player_name = ""
	player_role = "Founder"
	player_background = "Product Thinker"
	player_motivation = "Build something useful for real communities"
	player_avatar_color = "#7c6cf0"

	selected_idea_id = ""
	idea_title = ""
	idea_problem_statement = ""
	idea_solution_summary = ""
	idea_target_user = ""
	idea_focus_pillar = ""

	active_competition_id = "future_cities_2026"
	participation_mode = "team"
	recruited_team.clear()
	submitted_application = false
	shortlist_evaluated = false
	is_shortlisted = false
	shortlist_result = {}
	final_result = {}
	pitch_completed = false

	current_dialogue_sequence = ""
	current_dialogue_index = 0
	seen_sequences.clear()
	flags.clear()
	decision_history.clear()
	custom_answers.clear()

	team_trust = {
		"dev": 55,
		"designer": 55,
		"strategist": 55
	}
	stats = DEFAULT_STATS.duplicate(true)
	last_story_screen = "new_game"
	state_changed.emit()


func reset_for_another_competition() -> void:
	# Preserve player identity, completed outcomes, and slight experience reflection.
	submitted_application = false
	shortlist_evaluated = false
	is_shortlisted = false
	shortlist_result = {}
	final_result = {}
	pitch_completed = false
	current_dialogue_sequence = ""
	current_dialogue_index = 0
	seen_sequences.clear()
	flags.clear()
	flags["returning_founder"] = true
	stats = DEFAULT_STATS.duplicate(true)
	# Returning founders start with a small grounded clarity & preparation bonus.
	stats["idea_clarity"] = 50
	stats["preparation_quality"] = 45
	team_trust = {
		"dev": 58,
		"designer": 58,
		"strategist": 58
	}
	state_changed.emit()


func has_active_progress() -> bool:
	return not player_name.strip_edges().is_empty()


func apply_stat_delta(stat_name: String, delta: int) -> void:
	if not stats.has(stat_name):
		return
	var old_val: int = int(stats[stat_name])
	var new_val: int = clampi(old_val + delta, 0, 100)
	stats[stat_name] = new_val
	stat_updated.emit(stat_name, new_val, new_val - old_val)


func apply_trust_delta(char_id: String, delta: int) -> void:
	if not team_trust.has(char_id):
		return
	team_trust[char_id] = clampi(int(team_trust[char_id]) + delta, 0, 100)
	recalculate_team_trust_stat()


func recalculate_team_trust_stat() -> void:
	if participation_mode == "solo" or recruited_team.is_empty():
		return
	var total := 0
	for cid in recruited_team:
		total += int(team_trust.get(cid, 50))
	var avg := int(round(float(total) / float(recruited_team.size())))
	stats["team_trust"] = clampi(avg, 0, 100)


func set_flag(flag_name: String, value: Variant = true) -> void:
	flags[flag_name] = value


func get_flag(flag_name: String, default_val: Variant = false) -> Variant:
	return flags.get(flag_name, default_val)


func notify(message: String, accent: Color = Color("#7c6cf0")) -> void:
	notification_requested.emit(message, accent)


func to_dict() -> Dictionary:
	return {
		"schema_version": SAVE_SCHEMA_VERSION,
		"saved_at": Time.get_datetime_string_from_system(false, true),
		"player": {
			"name": player_name,
			"role": player_role,
			"background": player_background,
			"motivation": player_motivation,
			"avatar_color": player_avatar_color
		},
		"idea": {
			"id": selected_idea_id,
			"title": idea_title,
			"problem_statement": idea_problem_statement,
			"solution_summary": idea_solution_summary,
			"target_user": idea_target_user,
			"focus_pillar": idea_focus_pillar
		},
		"competition": {
			"active_competition_id": active_competition_id,
			"participation_mode": participation_mode,
			"recruited_team": recruited_team.duplicate(),
			"submitted_application": submitted_application,
			"shortlist_evaluated": shortlist_evaluated,
			"is_shortlisted": is_shortlisted,
			"shortlist_result": shortlist_result.duplicate(true),
			"final_result": final_result.duplicate(true),
			"pitch_completed": pitch_completed,
			"completed_outcomes": completed_outcomes.duplicate(true)
		},
		"progress": {
			"current_screen": current_screen,
			"last_story_screen": last_story_screen,
			"current_dialogue_sequence": current_dialogue_sequence,
			"current_dialogue_index": current_dialogue_index,
			"seen_sequences": seen_sequences.duplicate(),
			"flags": flags.duplicate(true)
		},
		"decisions": {
			"history": decision_history.duplicate(true),
			"custom_answers": custom_answers.duplicate(true)
		},
		"relationships": {
			"team_trust": team_trust.duplicate(true)
		},
		"stats": stats.duplicate(true),
		"settings": settings.duplicate(true)
	}


func from_dict(data: Dictionary) -> bool:
	if not (data is Dictionary) or int(data.get("schema_version", -1)) != SAVE_SCHEMA_VERSION:
		return false

	var p: Dictionary = data.get("player", {})
	player_name = str(p.get("name", ""))
	player_role = str(p.get("role", "Founder"))
	player_background = str(p.get("background", "Product Thinker"))
	player_motivation = str(p.get("motivation", ""))
	player_avatar_color = str(p.get("avatar_color", "#7c6cf0"))

	var idea: Dictionary = data.get("idea", {})
	selected_idea_id = str(idea.get("id", ""))
	idea_title = str(idea.get("title", ""))
	idea_problem_statement = str(idea.get("problem_statement", ""))
	idea_solution_summary = str(idea.get("solution_summary", ""))
	idea_target_user = str(idea.get("target_user", ""))
	idea_focus_pillar = str(idea.get("focus_pillar", ""))

	var comp: Dictionary = data.get("competition", {})
	active_competition_id = str(comp.get("active_competition_id", "future_cities_2026"))
	participation_mode = str(comp.get("participation_mode", "team"))
	recruited_team.clear()
	for cid in comp.get("recruited_team", []):
		recruited_team.append(str(cid))
	submitted_application = bool(comp.get("submitted_application", false))
	shortlist_evaluated = bool(comp.get("shortlist_evaluated", false))
	is_shortlisted = bool(comp.get("is_shortlisted", false))
	shortlist_result = comp.get("shortlist_result", {}).duplicate(true)
	final_result = comp.get("final_result", {}).duplicate(true)
	pitch_completed = bool(comp.get("pitch_completed", false))
	completed_outcomes.clear()
	for out_item in comp.get("completed_outcomes", []):
		if out_item is Dictionary:
			completed_outcomes.append(out_item.duplicate(true))

	var prog: Dictionary = data.get("progress", {})
	current_screen = str(prog.get("current_screen", "main_menu"))
	last_story_screen = str(prog.get("last_story_screen", "marketplace"))
	current_dialogue_sequence = str(prog.get("current_dialogue_sequence", ""))
	current_dialogue_index = int(prog.get("current_dialogue_index", 0))
	seen_sequences.clear()
	for seq in prog.get("seen_sequences", []):
		seen_sequences.append(str(seq))
	flags = prog.get("flags", {}).duplicate(true)

	var dec: Dictionary = data.get("decisions", {})
	decision_history.clear()
	for item in dec.get("history", []):
		if item is Dictionary:
			decision_history.append(item.duplicate(true))
	custom_answers.clear()
	for ca in dec.get("custom_answers", []):
		if ca is Dictionary:
			custom_answers.append(ca.duplicate(true))

	var rel: Dictionary = data.get("relationships", {})
	var loaded_trust: Dictionary = rel.get("team_trust", {})
	for key in ["dev", "designer", "strategist"]:
		team_trust[key] = clampi(int(loaded_trust.get(key, 55)), 0, 100)

	var loaded_stats: Dictionary = data.get("stats", {})
	for key in DEFAULT_STATS.keys():
		stats[key] = clampi(int(loaded_stats.get(key, DEFAULT_STATS[key])), 0, 100)

	var loaded_settings: Dictionary = data.get("settings", {})
	for key in settings.keys():
		if loaded_settings.has(key):
			settings[key] = loaded_settings[key]

	state_changed.emit()
	return true
