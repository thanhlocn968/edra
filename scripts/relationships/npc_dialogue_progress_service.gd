extends RefCounted
class_name NPCDialogueProgressService

const StoryFacts = preload("res://scripts/narrative/story_fact_service.gd")

## Persistent, data-driven NPC dialogue that can happen before quest acceptance.
## State is keyed by stable NPC ID and contains JSON-safe values only.

static func begin(player: Node, npc_id: StringName, nodes: Array[QuestDialogueNodeDefinition]) -> bool:
	if player == null or npc_id.is_empty() or nodes.is_empty() or not _supports(player):
		return false
	if not validate_nodes(nodes):
		return false
	var progress: Dictionary = player.get("npc_dialogue_progress")
	var key := String(npc_id)
	if progress.has(key):
		return true
	var first: QuestDialogueNodeDefinition = nodes[0]
	if not StoryFacts.requirements_met(player, first.required_fact_ids):
		return false
	StoryFacts.reveal_facts(player, first.revealed_fact_ids)
	progress[key] = {
		"current_node_id": String(first.node_id),
		"choice_history": [],
		"consequence_flags": {},
		"completed": false
	}
	player.set("npc_dialogue_progress", progress)
	return true

static func validate_nodes(nodes: Array[QuestDialogueNodeDefinition]) -> bool:
	if nodes.is_empty():
		return false
	var ids: Dictionary = {}
	for node in nodes:
		if node == null or not node.is_valid() or ids.has(String(node.node_id)):
			return false
		ids[String(node.node_id)] = true
	for node in nodes:
		for choice in node.choices:
			if not choice.next_node_id.is_empty() and not ids.has(String(choice.next_node_id)):
				return false
	return true

static func get_current_node(player: Node, npc_id: StringName, nodes: Array[QuestDialogueNodeDefinition]) -> QuestDialogueNodeDefinition:
	if player == null or npc_id.is_empty() or not _supports(player):
		return null
	var state: Variant = player.get("npc_dialogue_progress").get(String(npc_id), {})
	if not state is Dictionary:
		return null
	var wanted := StringName(String(state.get("current_node_id", "")))
	for node in nodes:
		if node != null and node.node_id == wanted:
			if not StoryFacts.requirements_met(player, node.required_fact_ids):
				return null
			StoryFacts.reveal_facts(player, node.revealed_fact_ids)
			return node
	return null

static func is_complete(player: Node, npc_id: StringName, nodes: Array[QuestDialogueNodeDefinition] = []) -> bool:
	if player == null or npc_id.is_empty() or not _supports(player):
		return false
	var state: Variant = player.get("npc_dialogue_progress").get(String(npc_id), {})
	if not state is Dictionary:
		return false
	if bool(state.get("completed", false)):
		return true
	var current := StringName(String(state.get("current_node_id", "")))
	for node in nodes:
		if node != null and node.node_id == current:
			if not StoryFacts.requirements_met(player, node.required_fact_ids):
				return false
			StoryFacts.reveal_facts(player, node.revealed_fact_ids)
			return node.choices.is_empty()
	return false

static func record_choice(player: Node, npc_id: StringName, nodes: Array[QuestDialogueNodeDefinition], node_id: StringName, choice_id: StringName) -> bool:
	if player == null or npc_id.is_empty() or node_id.is_empty() or choice_id.is_empty() or not _supports(player):
		return false
	if not validate_nodes(nodes):
		return false
	var all_progress: Dictionary = player.get("npc_dialogue_progress")
	var key := String(npc_id)
	var raw_state: Variant = all_progress.get(key, {})
	if not raw_state is Dictionary or bool(raw_state.get("completed", false)):
		return false
	if StringName(String(raw_state.get("current_node_id", ""))) != node_id:
		return false
	var node: QuestDialogueNodeDefinition
	for candidate in nodes:
		if candidate != null and candidate.node_id == node_id:
			node = candidate
			break
	if node == null or not StoryFacts.requirements_met(player, node.required_fact_ids):
		return false
	StoryFacts.reveal_facts(player, node.revealed_fact_ids)
	var selected: QuestDialogueChoiceDefinition
	for choice in node.choices:
		if choice != null and choice.choice_id == choice_id:
			selected = choice
			break
	if selected == null:
		return false
	var history: Array = raw_state.get("choice_history", []) if raw_state.get("choice_history", []) is Array else []
	for entry in history:
		if entry is Dictionary and StringName(String(entry.get("node_id", ""))) == node_id:
			return false

	var flags: Dictionary = raw_state.get("consequence_flags", {}) if raw_state.get("consequence_flags", {}) is Dictionary else {}
	for raw_flag in selected.consequence_flags.keys():
		var flag_id := String(raw_flag).strip_edges()
		var value: Variant = selected.consequence_flags[raw_flag]
		if not flag_id.is_empty() and (value is bool or value is int or value is float or value is String or value is StringName):
			flags[flag_id] = String(value) if value is StringName else value

	for raw_npc_id in selected.relationship_changes.keys():
		var target := npc_id if String(raw_npc_id) == "speaker" else StringName(String(raw_npc_id).strip_edges())
		var delta: Variant = selected.relationship_changes[raw_npc_id]
		if not target.is_empty() and (delta is int or delta is float):
			NPCRelationshipService.adjust_score(player, target, int(delta))
	for raw_faction_id in selected.faction_influence_changes.keys():
		var faction_id := StringName(String(raw_faction_id).strip_edges())
		var delta: Variant = selected.faction_influence_changes[raw_faction_id]
		if not faction_id.is_empty() and (delta is int or delta is float):
			FactionInfluenceService.adjust_influence(player, faction_id, int(delta))
	WorldStateService.apply_changes(player, selected.world_state_changes)

	history.append({"node_id": String(node_id), "choice_id": String(choice_id)})
	raw_state["choice_history"] = history
	raw_state["consequence_flags"] = flags
	raw_state["current_node_id"] = String(selected.next_node_id)
	raw_state["completed"] = selected.next_node_id.is_empty()
	all_progress[key] = raw_state
	player.set("npc_dialogue_progress", all_progress)
	return true

static func get_consequence_flag(player: Node, npc_id: StringName, flag_id: StringName, default_value: Variant = null) -> Variant:
	if player == null or npc_id.is_empty() or flag_id.is_empty() or not _supports(player):
		return default_value
	var state: Variant = player.get("npc_dialogue_progress").get(String(npc_id), {})
	if not state is Dictionary:
		return default_value
	var flags: Variant = state.get("consequence_flags", {})
	return flags.get(String(flag_id), default_value) if flags is Dictionary else default_value

static func _supports(player: Node) -> bool:
	return player.get("npc_dialogue_progress") is Dictionary
