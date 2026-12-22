extends RefCounted
class_name ChapterContentValidator

## Validates the cross-references in a Chapter content manifest.
## This validator is intentionally data-only: it does not instantiate scenes or lock canon.

const VALID_OBJECTIVE_EVENTS := [&"defeat_enemy", &"collect_item", &"interact"]

static func validate_manifest(manifest: Dictionary) -> Array[String]:
	var errors: Array[String] = []
	if int(manifest.get("schema_version", 0)) != 1:
		errors.append("schema_version must be 1")
	for collection in ["npcs", "quests", "world_targets", "enemy_targets", "item_targets", "faction_ids", "world_flag_ids"]:
		if not manifest.get(collection, []) is Array:
			errors.append("%s must be an array" % collection)
			return errors

	var npc_ids := _collect_ids(manifest.get("npcs", []), "npc_id", "npcs", errors)
	var quest_ids := _collect_ids(manifest.get("quests", []), "quest_id", "quests", errors)
	var world_target_ids := _collect_ids(manifest.get("world_targets", []), "target_id", "world_targets", errors)
	var enemy_target_ids := _collect_string_ids(manifest.get("enemy_targets", []), "enemy_targets", errors)
	var item_target_ids := _collect_string_ids(manifest.get("item_targets", []), "item_targets", errors)
	var faction_ids := _collect_string_ids(manifest.get("faction_ids", []), "faction_ids", errors)
	var world_flag_ids := _collect_string_ids(manifest.get("world_flag_ids", []), "world_flag_ids", errors)

	for npc in manifest.get("npcs", []):
		if not npc is Dictionary:
			continue
		for quest_id in npc.get("quest_ids", []):
			if not quest_ids.has(str(quest_id)):
				errors.append("NPC %s references missing quest %s" % [npc.get("npc_id", ""), quest_id])
		_validate_dialogue_graph(npc.get("dialogue_nodes", []), "NPC %s" % npc.get("npc_id", ""), npc_ids, faction_ids, world_flag_ids, errors)

	var prerequisite_graph: Dictionary = {}
	for quest in manifest.get("quests", []):
		if not quest is Dictionary:
			continue
		var quest_id := str(quest.get("quest_id", ""))
		var prerequisites: Array = quest.get("prerequisite_quest_ids", [])
		prerequisite_graph[quest_id] = prerequisites
		for prerequisite in prerequisites:
			if not quest_ids.has(str(prerequisite)):
				errors.append("Quest %s references missing prerequisite %s" % [quest_id, prerequisite])
			elif str(prerequisite) == quest_id:
				errors.append("Quest %s cannot require itself" % quest_id)

		var objective_ids: Dictionary = {}
		for objective in quest.get("objectives", []):
			if not objective is Dictionary:
				errors.append("Quest %s contains a non-objective entry" % quest_id)
				continue
			var objective_id := str(objective.get("objective_id", ""))
			if objective_id.is_empty() or objective_ids.has(objective_id):
				errors.append("Quest %s has an empty or duplicate objective ID: %s" % [quest_id, objective_id])
			objective_ids[objective_id] = true
			var event_type := str(objective.get("event_type", ""))
			var target_id := str(objective.get("target_id", ""))
			if not VALID_OBJECTIVE_EVENTS.has(StringName(event_type)):
				errors.append("Quest %s objective %s uses unsupported event %s" % [quest_id, objective_id, event_type])
			elif not _target_exists(event_type, target_id, npc_ids, world_target_ids, enemy_target_ids, item_target_ids):
				errors.append("Quest %s objective %s references missing %s target %s" % [quest_id, objective_id, event_type, target_id])
		_validate_dialogue_graph(quest.get("dialogue_nodes", []), "Quest %s" % quest_id, npc_ids, faction_ids, world_flag_ids, errors)

		for flag_id in quest.get("required_world_flag_ids", []):
			if not world_flag_ids.has(str(flag_id)):
				errors.append("Quest %s requires unknown world flag %s" % [quest_id, flag_id])

	for target in manifest.get("world_targets", []):
		if not target is Dictionary:
			continue
		for flag_id in target.get("required_world_flag_ids", []):
			if not world_flag_ids.has(str(flag_id)):
				errors.append("World target %s requires unknown world flag %s" % [target.get("target_id", ""), flag_id])
		for flag_id in target.get("world_state_change_flag_ids", []):
			if not world_flag_ids.has(str(flag_id)):
				errors.append("World target %s writes unknown world flag %s" % [target.get("target_id", ""), flag_id])

	_validate_prerequisite_cycles(prerequisite_graph, errors)
	return errors

static func _collect_ids(entries: Array, key: String, label: String, errors: Array[String]) -> Dictionary:
	var ids: Dictionary = {}
	for entry in entries:
		if not entry is Dictionary:
			errors.append("%s contains a non-object entry" % label)
			continue
		var value := str(entry.get(key, ""))
		if value.is_empty() or ids.has(value):
			errors.append("%s has an empty or duplicate %s: %s" % [label, key, value])
		ids[value] = true
	return ids

static func _collect_string_ids(entries: Array, label: String, errors: Array[String]) -> Dictionary:
	var ids: Dictionary = {}
	for value in entries:
		var identifier := str(value)
		if identifier.is_empty() or ids.has(identifier):
			errors.append("%s has an empty or duplicate ID: %s" % [label, identifier])
		ids[identifier] = true
	return ids

static func _target_exists(event_type: String, target_id: String, npc_ids: Dictionary, world_ids: Dictionary, enemy_ids: Dictionary, item_ids: Dictionary) -> bool:
	match event_type:
		"defeat_enemy":
			return enemy_ids.has(target_id)
		"collect_item":
			return item_ids.has(target_id)
		"interact":
			return world_ids.has(target_id) or npc_ids.has(target_id) or (target_id.begins_with("npc:") and npc_ids.has(target_id.trim_prefix("npc:")) )
	return false

static func _validate_dialogue_graph(nodes: Array, owner: String, npc_ids: Dictionary, faction_ids: Dictionary, world_flag_ids: Dictionary, errors: Array[String]) -> void:
	if nodes.is_empty():
		return
	var node_ids: Dictionary = {}
	for node in nodes:
		if not node is Dictionary:
			errors.append("%s dialogue contains a non-object node" % owner)
			continue
		var node_id := str(node.get("node_id", ""))
		if node_id.is_empty() or node_ids.has(node_id):
			errors.append("%s dialogue has an empty or duplicate node ID: %s" % [owner, node_id])
		node_ids[node_id] = true
	for node in nodes:
		if not node is Dictionary:
			continue
		for choice in node.get("choices", []):
			if not choice is Dictionary:
				errors.append("%s dialogue node %s has an invalid choice entry" % [owner, node.get("node_id", "")])
				continue
			var destination := str(choice.get("next_node_id", ""))
			if not destination.is_empty() and not node_ids.has(destination):
				errors.append("%s dialogue choice %s points to missing node %s" % [owner, choice.get("choice_id", ""), destination])
			for npc_id in choice.get("relationship_changes", {}).keys():
				if not npc_ids.has(str(npc_id)):
					errors.append("%s dialogue choice references missing NPC %s" % [owner, npc_id])
			for faction_id in choice.get("faction_influence_changes", {}).keys():
				if not faction_ids.has(str(faction_id)):
					errors.append("%s dialogue choice references missing faction %s" % [owner, faction_id])
			for flag_id in choice.get("world_state_changes", {}).keys():
				if not world_flag_ids.has(str(flag_id)):
					errors.append("%s dialogue choice references missing world flag %s" % [owner, flag_id])

static func _validate_prerequisite_cycles(graph: Dictionary, errors: Array[String]) -> void:
	var visiting: Dictionary = {}
	var visited: Dictionary = {}
	for quest_id in graph.keys():
		if not visited.has(quest_id):
			_visit_prerequisites(str(quest_id), graph, visiting, visited, errors)

static func _visit_prerequisites(quest_id: String, graph: Dictionary, visiting: Dictionary, visited: Dictionary, errors: Array[String]) -> void:
	if visiting.has(quest_id):
		errors.append("Quest prerequisite cycle includes %s" % quest_id)
		return
	if visited.has(quest_id):
		return
	visiting[quest_id] = true
	for prerequisite in graph.get(quest_id, []):
		var dependency := str(prerequisite)
		if graph.has(dependency):
			_visit_prerequisites(dependency, graph, visiting, visited, errors)
	visiting.erase(quest_id)
	visited[quest_id] = true
