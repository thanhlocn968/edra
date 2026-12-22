extends Node
class_name SaveManager

signal save_completed(success: bool)
signal load_completed(success: bool)

## Local-only save service. No server, cloud sync or offline world simulation.
const SAVE_PATH: String = "user://elyndra_save.json"
const BACKUP_PATH: String = "user://elyndra_save.backup.json"
const TEMP_PATH: String = "user://elyndra_save.tmp"

## Public path overrides make save/backup behavior testable without touching player saves.
var save_path: String = SAVE_PATH
var backup_path: String = BACKUP_PATH
var temp_path: String = TEMP_PATH

func _ready() -> void:
	add_to_group("save_manager")

func save_state(state: GameState) -> bool:
	if state == null:
		save_completed.emit(false)
		return false

	var file := FileAccess.open(temp_path, FileAccess.WRITE)
	if file == null:
		push_error("Unable to open temporary save file.")
		save_completed.emit(false)
		return false
	file.store_string(JSON.stringify(state.to_dictionary()))
	file.flush()
	file.close()

	# Preserve the previous primary file before replacing it, even if it is corrupt.
	if FileAccess.file_exists(save_path):
		var old_text: String = FileAccess.get_file_as_string(save_path)
		if not _write_text(backup_path, old_text):
			push_error("Could not preserve the previous save as backup; primary save was not replaced.")
			save_completed.emit(false)
			return false

	var absolute_save: String = ProjectSettings.globalize_path(save_path)
	var absolute_temp: String = ProjectSettings.globalize_path(temp_path)
	if FileAccess.file_exists(save_path):
		var remove_error: Error = DirAccess.remove_absolute(absolute_save)
		if remove_error != OK:
			push_error("Could not replace existing save file.")
			save_completed.emit(false)
			return false

	var rename_error: Error = DirAccess.rename_absolute(absolute_temp, absolute_save)
	if rename_error != OK:
		push_error("Could not move the temporary save into place.")
		_restore_primary_from_backup()
		save_completed.emit(false)
		return false

	save_completed.emit(true)
	return true

func load_state() -> GameState:
	var state: GameState = _load_from_path(save_path)
	if state != null:
		return state

	if FileAccess.file_exists(backup_path):
		push_warning("Primary save unavailable or invalid; trying backup.")
		return _load_from_path(backup_path)
	return null

func save_player(player: Node) -> bool:
	if player == null or not player.has_method("create_game_state"):
		save_completed.emit(false)
		return false
	var state: GameState = player.call("create_game_state") as GameState
	return save_state(state)

func load_player(player: Node) -> bool:
	if player == null or not player.has_method("restore_game_state"):
		load_completed.emit(false)
		return false
	var state: GameState = load_state()
	if state == null:
		load_completed.emit(false)
		return false
	var restored: bool = bool(player.call("restore_game_state", state))
	load_completed.emit(restored)
	return restored

func has_save_file() -> bool:
	return FileAccess.file_exists(save_path) or FileAccess.file_exists(backup_path)

func _load_from_path(path: String) -> GameState:
	if not FileAccess.file_exists(path):
		return null
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not parsed is Dictionary:
		return null
	return GameState.from_dictionary(parsed)

func _write_text(path: String, content: String) -> bool:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(content)
	file.flush()
	file.close()
	return true

func _restore_primary_from_backup() -> void:
	if not FileAccess.file_exists(backup_path):
		return
	var backup_text: String = FileAccess.get_file_as_string(backup_path)
	_write_text(save_path, backup_text)
