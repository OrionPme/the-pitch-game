extends Node
## SceneRouter — Central navigation manager with back history and smooth fade transitions.

signal screen_changed(screen_id: String, params: Dictionary)

var current_screen_id: String = "main_menu"
var current_params: Dictionary = {}
var history: Array[Dictionary] = []

const NON_HISTORY_SCREENS := ["main_menu"]


func navigate_to(screen_id: String, params: Dictionary = {}, push_history: bool = true) -> void:
	if push_history and current_screen_id != screen_id and not NON_HISTORY_SCREENS.has(current_screen_id):
		history.append({
			"screen_id": current_screen_id,
			"params": current_params.duplicate(true)
		})
	current_screen_id = screen_id
	current_params = params.duplicate(true)
	GameState.current_screen = screen_id
	if not ["main_menu", "settings", "decision_history", "profile"].has(screen_id):
		GameState.last_story_screen = screen_id
	screen_changed.emit(screen_id, current_params)


func go_back() -> void:
	if history.is_empty():
		navigate_to("main_menu", {}, false)
		return
	var prev: Dictionary = history.pop_back()
	current_screen_id = str(prev.get("screen_id", "main_menu"))
	current_params = prev.get("params", {}).duplicate(true)
	GameState.current_screen = current_screen_id
	screen_changed.emit(current_screen_id, current_params)


func clear_history() -> void:
	history.clear()


func can_go_back() -> bool:
	return not history.is_empty()
