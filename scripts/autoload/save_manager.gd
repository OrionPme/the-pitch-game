extends Node
## SaveManager — Safe local JSON save/load with backup and corruption handling.

const SAVE_PATH := "user://the_pitch_save.json"
const BACKUP_PATH := "user://the_pitch_save.bak"

var last_error: String = ""


func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH) or FileAccess.file_exists(BACKUP_PATH)


func save_game() -> Dictionary:
	last_error = ""
	var payload := GameState.to_dict()
	var json_text := JSON.stringify(payload, "\t")
	if json_text.is_empty():
		last_error = "Failed to serialize game state."
		return {"ok": false, "message": last_error}

	# Keep previous valid save as backup before overwriting.
	if FileAccess.file_exists(SAVE_PATH):
		var old_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
		if old_file:
			var old_content := old_file.get_as_text()
			old_file.close()
			if not old_content.is_empty():
				var bak := FileAccess.open(BACKUP_PATH, FileAccess.WRITE)
				if bak:
					bak.store_string(old_content)
					bak.close()

	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		last_error = "Unable to open save file for writing."
		return {"ok": false, "message": last_error}
	f.store_string(json_text)
	f.close()
	return {"ok": true, "message": "Progress saved locally."}


func load_game() -> Dictionary:
	last_error = ""
	var primary := _try_load_path(SAVE_PATH)
	if bool(primary["ok"]):
		return primary

	# Fallback to backup if primary file is missing or corrupted.
	var backup := _try_load_path(BACKUP_PATH)
	if bool(backup["ok"]):
		return {
			"ok": true,
			"message": "Primary save could not be read; recovered from backup save."
		}

	last_error = str(primary.get("message", "No valid save file found."))
	return {"ok": false, "message": last_error}


func delete_save() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)
	if FileAccess.file_exists(BACKUP_PATH):
		DirAccess.remove_absolute(BACKUP_PATH)


func get_save_summary() -> Dictionary:
	var path := SAVE_PATH if FileAccess.file_exists(SAVE_PATH) else BACKUP_PATH
	if not FileAccess.file_exists(path):
		return {}
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {}
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if not (parsed is Dictionary):
		return {"corrupted": true}
	var p: Dictionary = parsed.get("player", {})
	var idea: Dictionary = parsed.get("idea", {})
	var prog: Dictionary = parsed.get("progress", {})
	return {
		"corrupted": false,
		"player_name": str(p.get("name", "Founder")),
		"idea_title": str(idea.get("title", "Untitled Concept")),
		"screen": str(prog.get("current_screen", "marketplace")),
		"saved_at": str(parsed.get("saved_at", ""))
	}


func _try_load_path(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {"ok": false, "message": "No save file found."}
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {"ok": false, "message": "Could not open save file."}
	var raw := f.get_as_text()
	f.close()

	var json := JSON.new()
	var err := json.parse(raw)
	if err != OK:
		return {"ok": false, "message": "Save data appears corrupted (invalid JSON)."}

	var data: Variant = json.data
	if not (data is Dictionary):
		return {"ok": false, "message": "Save data format is invalid."}

	if not GameState.from_dict(data):
		return {"ok": false, "message": "Save file version is incompatible or incomplete."}

	return {"ok": true, "message": "Game loaded successfully."}
