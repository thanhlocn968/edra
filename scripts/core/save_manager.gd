extends Node
class_name SaveManager

## Initial local JSON save service. Backup/recovery is intentionally conservative.
const SAVE_PATH: String = "user://elyndra_save.json"
const BACKUP_PATH: String = "user://elyndra_save.backup.json"
const TEMP_PATH: String = "user://elyndra_save.tmp"

func save_state(state: GameState) -> bool:
	if state == null:
		return false
	var payload: Dictionary = state.to_dictionary()
	var file := FileAccess.open(TEMP_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Unable to open temporary save file.")
		return false
	file.store_string(JSON.stringify(payload))
	file.flush()
	file.close()

	if FileAccess.file_exists(SAVE_PATH):
		var old_text: String = FileAccess.get_file_as_string(SAVE_PATH)
		var parsed_old: Variant = JSON.parse_string(old_text)
		var old_schema: int = int(parsed_old.get("schema_version", -1)) if parsed_old is Dictionary else -1
		if parsed_old is Dictionary and old_schema >= GameState.OLDEST_SUPPORTED_SCHEMA_VERSION and old_schema <= GameState.CURRENT_SCHEMA_VERSION:
			var backup := FileAccess.open(BACKUP_PATH, FileAccess.WRITE)
			if backup != null:
				backup.store_string(old_text)
				backup.flush()
				backup.close()

	var absolute_temp: String = ProjectSettings.globalize_path(TEMP_PATH)
	var absolute_save: String = ProjectSettings.globalize_path(SAVE_PATH)
	var err: Error = DirAccess.rename_absolute(absolute_temp, absolute_save)
	if err != OK:
		push_error("Could not replace save file; temporary file retained.")
		return false
	return true

func load_state() -> GameState:
	var state: GameState = _load_from_path(SAVE_PATH)
	if state != null:
		return state
	push_warning("Primary save unavailable or invalid; trying backup.")
	return _load_from_path(BACKUP_PATH)

func _load_from_path(path: String) -> GameState:
	if not FileAccess.file_exists(path):
		return null
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not parsed is Dictionary:
		return null
	return GameState.from_dictionary(parsed)
