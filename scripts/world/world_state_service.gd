extends RefCounted
class_name WorldStateService

## World flags are persistent, JSON-safe facts that can gate props, dialogue and quest routes.
static func get_flag(player: Node, flag_id: StringName, default_value: Variant = null) -> Variant:
	if not _supports_world_state(player, flag_id):
		return default_value
	var flags: Dictionary = player.get("world_state_flags")
	return flags.get(String(flag_id), default_value)

static func has_flag(player: Node, flag_id: StringName) -> bool:
	if not _supports_world_state(player, flag_id):
		return false
	return player.get("world_state_flags").has(String(flag_id))

static func set_flag(player: Node, flag_id: StringName, value: Variant) -> bool:
	if not _supports_world_state(player, flag_id) or not _is_save_safe_value(value):
		return false
	var flags: Dictionary = player.get("world_state_flags").duplicate(true)
	flags[String(flag_id)] = String(value) if value is StringName else value
	player.set("world_state_flags", flags)
	return true

static func apply_changes(player: Node, changes: Dictionary) -> int:
	if player == null or not (player.get("world_state_flags") is Dictionary):
		return 0
	var applied := 0
	for raw_flag_id in changes.keys():
		var flag_id := StringName(String(raw_flag_id).strip_edges())
		if flag_id.is_empty():
			continue
		if set_flag(player, flag_id, changes[raw_flag_id]):
			applied += 1
	return applied

static func requirements_met(player: Node, requirements: Dictionary) -> bool:
	if requirements.is_empty():
		return true
	if player == null or not (player.get("world_state_flags") is Dictionary):
		return false
	for raw_flag_id in requirements.keys():
		var flag_id := StringName(String(raw_flag_id).strip_edges())
		if flag_id.is_empty():
			return false
		var expected: Variant = requirements[raw_flag_id]
		if not _is_save_safe_value(expected):
			return false
		if not has_flag(player, flag_id) or get_flag(player, flag_id) != expected:
			return false
	return true

static func get_all_flags(player: Node) -> Dictionary:
	if player == null or not (player.get("world_state_flags") is Dictionary):
		return {}
	return player.get("world_state_flags").duplicate(true)

static func _is_save_safe_value(value: Variant) -> bool:
	return value is bool or value is int or value is float or value is String or value is StringName

static func _supports_world_state(player: Node, flag_id: StringName) -> bool:
	return player != null and not flag_id.is_empty() and player.get("world_state_flags") is Dictionary
