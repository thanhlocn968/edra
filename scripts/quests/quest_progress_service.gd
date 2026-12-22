extends RefCounted
class_name QuestProgressService

const StoryFacts = preload("res://scripts/narrative/story_fact_service.gd")

const STATUS_ACTIVE: String = "active"
const STATUS_COMPLETED: String = "completed"
const STATUS_REWARDED: String = "rewarded"

## Starts a quest once and snapshots objective metadata and counters into save-safe dictionaries.
static func can_start_quest(player: Node, quest: QuestDefinition) -> bool:
	if player == null or quest == null or quest.quest_id.is_empty() or not _supports_progress(player):
		return false
	var progress: Dictionary = player.get("quest_progress")
	if progress.has(String(quest.quest_id)) or quest.objectives.is_empty():
		return false
	if player.has_method("has_claimed_quest") and bool(player.call("has_claimed_quest", quest.quest_id)):
		return false
	if not _dialogue_nodes_valid(quest) or not _prerequisites_valid(quest):
		return false
	return _prerequisites_met(player, quest)

static func start_quest(player: Node, quest: QuestDefinition) -> bool:
	if not can_start_quest(player, quest):
		return false
	var progress: Dictionary = player.get("quest_progress")
	var key: String = String(quest.quest_id)

	var objectives: Dictionary = {}
	for objective in quest.objectives:
		if objective == null or not objective.is_valid() or objectives.has(String(objective.objective_id)):
			return false
		objectives[String(objective.objective_id)] = {
			"event_type": String(objective.event_type),
			"target_id": String(objective.target_id),
			"title": objective.title,
			"description": objective.description,
			"required_count": objective.required_count,
			"current_count": 0
		}

	var first_node_id: String = ""
	if not quest.dialogue_nodes.is_empty():
		var first_node: QuestDialogueNodeDefinition = quest.dialogue_nodes[0]
		if first_node != null and first_node.is_valid():
			first_node_id = String(first_node.node_id)
	progress[key] = {
		"status": STATUS_ACTIVE,
		"objectives": objectives,
		"current_dialogue_node_id": first_node_id,
		"choice_history": [],
		"consequence_flags": {}
	}
	player.set("quest_progress", progress)
	return true

## Applies one world event to every matching active objective. Returns total progress gained.
static func record_event(player: Node, event_type: StringName, target_id: StringName, amount: int = 1) -> int:
	if player == null or event_type.is_empty() or target_id.is_empty() or amount <= 0 or not _supports_progress(player):
		return 0
	var progress: Dictionary = player.get("quest_progress")
	var updated: bool = false
	var gained: int = 0
	for quest_key in progress.keys():
		var quest_state: Variant = progress[quest_key]
		if not quest_state is Dictionary or String(quest_state.get("status", "")) != STATUS_ACTIVE:
			continue
		var objectives: Variant = quest_state.get("objectives", {})
		if not objectives is Dictionary:
			continue
		for objective_key in objectives.keys():
			var objective: Variant = objectives[objective_key]
			if not objective is Dictionary:
				continue
			if StringName(String(objective.get("event_type", ""))) != event_type:
				continue
			if StringName(String(objective.get("target_id", ""))) != target_id:
				continue
			var required: int = maxi(1, int(objective.get("required_count", 1)))
			var current: int = clampi(int(objective.get("current_count", 0)), 0, required)
			var delta: int = mini(amount, required - current)
			if delta <= 0:
				continue
			objective["current_count"] = current + delta
			objectives[objective_key] = objective
			gained += delta
			updated = true
		quest_state["objectives"] = objectives
		if _objectives_complete(objectives):
			quest_state["status"] = STATUS_COMPLETED
		progress[quest_key] = quest_state
	if updated:
		player.set("quest_progress", progress)
	return gained

## Records one valid choice for the current dialogue node and stores its consequence flags.
static func record_dialogue_choice(player: Node, quest: QuestDefinition, node_id: StringName, choice_id: StringName, speaker_npc_id: StringName = &"") -> bool:
	if player == null or quest == null or node_id.is_empty() or choice_id.is_empty() or not _supports_progress(player):
		return false
	var progress: Dictionary = player.get("quest_progress")
	var quest_key: String = String(quest.quest_id)
	var raw_state: Variant = progress.get(quest_key, {})
	if not raw_state is Dictionary or String(raw_state.get("status", "")) != STATUS_ACTIVE:
		return false
	if StringName(String(raw_state.get("current_dialogue_node_id", ""))) != node_id:
		return false

	var node: QuestDialogueNodeDefinition = _find_dialogue_node(quest, node_id)
	if node == null or not node.is_valid() or not StoryFacts.requirements_met(player, node.required_fact_ids):
		return false
	StoryFacts.reveal_facts(player, node.revealed_fact_ids)
	var selected: QuestDialogueChoiceDefinition
	for choice in node.choices:
		if choice != null and choice.choice_id == choice_id:
			selected = choice
			break
	if selected == null:
		return false

	var history: Variant = raw_state.get("choice_history", [])
	if not history is Array:
		history = []
	for record in history:
		if record is Dictionary and StringName(String(record.get("node_id", ""))) == node_id:
			return false

	var flags: Variant = raw_state.get("consequence_flags", {})
	if not flags is Dictionary:
		flags = {}
	for raw_flag in selected.consequence_flags.keys():
		var flag_key: String = String(raw_flag).strip_edges()
		if flag_key.is_empty():
			continue
		var flag_value: Variant = selected.consequence_flags[raw_flag]
		if flag_value is StringName:
			flag_value = String(flag_value)
		if flag_value == null or flag_value is bool or flag_value is int or flag_value is float or flag_value is String:
			flags[flag_key] = flag_value

	# Apply authored relationship changes once, after the choice is fully validated.
	for raw_npc_id in selected.relationship_changes.keys():
		var affected_npc_id := speaker_npc_id if String(raw_npc_id) == "speaker" else StringName(String(raw_npc_id).strip_edges())
		if affected_npc_id.is_empty():
			continue
		var delta_value: Variant = selected.relationship_changes[raw_npc_id]
		if delta_value is int or delta_value is float:
			NPCRelationshipService.adjust_score(player, affected_npc_id, int(delta_value))
	for raw_faction_id in selected.faction_influence_changes.keys():
		var faction_id := StringName(String(raw_faction_id).strip_edges())
		if faction_id.is_empty():
			continue
		var influence_delta: Variant = selected.faction_influence_changes[raw_faction_id]
		if influence_delta is int:
			FactionInfluenceService.adjust_influence(player, faction_id, int(influence_delta))
	WorldStateService.apply_changes(player, selected.world_state_changes)
	history.append({"node_id": String(node_id), "choice_id": String(choice_id)})
	raw_state["choice_history"] = history
	raw_state["consequence_flags"] = flags
	raw_state["current_dialogue_node_id"] = String(selected.next_node_id)
	progress[quest_key] = raw_state
	player.set("quest_progress", progress)
	return true

static func get_current_dialogue_node(player: Node, quest: QuestDefinition) -> QuestDialogueNodeDefinition:
	if player == null or quest == null or not _supports_progress(player):
		return null
	var progress: Dictionary = player.get("quest_progress")
	var state: Variant = progress.get(String(quest.quest_id), {})
	if not state is Dictionary:
		return null
	var node_id := StringName(String(state.get("current_dialogue_node_id", "")))
	var node := _find_dialogue_node(quest, node_id)
	if node == null or not StoryFacts.requirements_met(player, node.required_fact_ids):
		return null
	StoryFacts.reveal_facts(player, node.revealed_fact_ids)
	return node

static func get_consequence_flag(player: Node, quest_id: StringName, flag_id: StringName, default_value: Variant = null) -> Variant:
	if player == null or quest_id.is_empty() or flag_id.is_empty() or not _supports_progress(player):
		return default_value
	var progress: Dictionary = player.get("quest_progress")
	var state: Variant = progress.get(String(quest_id), {})
	if not state is Dictionary:
		return default_value
	var flags: Variant = state.get("consequence_flags", {})
	if not flags is Dictionary:
		return default_value
	return flags.get(String(flag_id), default_value)

static func _prerequisites_valid(quest: QuestDefinition) -> bool:
	var seen: Dictionary = {}
	for prerequisite_id in quest.prerequisite_quest_ids:
		var key: String = String(prerequisite_id)
		if key.is_empty() or prerequisite_id == quest.quest_id or seen.has(key):
			return false
		seen[key] = true
	return true

static func _prerequisites_met(player: Node, quest: QuestDefinition) -> bool:
	if quest.prerequisite_quest_ids.is_empty():
		return true
	if not player.has_method("has_claimed_quest"):
		return false
	for prerequisite_id in quest.prerequisite_quest_ids:
		if not bool(player.call("has_claimed_quest", prerequisite_id)):
			return false
	return true

static func _dialogue_nodes_valid(quest: QuestDefinition) -> bool:
	var node_ids: Dictionary = {}
	for node in quest.dialogue_nodes:
		if node == null or not node.is_valid() or node_ids.has(String(node.node_id)):
			return false
		node_ids[String(node.node_id)] = true
	for node in quest.dialogue_nodes:
		for choice in node.choices:
			if not choice.next_node_id.is_empty() and not node_ids.has(String(choice.next_node_id)):
				return false
	return true

static func _find_dialogue_node(quest: QuestDefinition, node_id: StringName) -> QuestDialogueNodeDefinition:
	if quest == null or node_id.is_empty():
		return null
	for node in quest.dialogue_nodes:
		if node != null and node.node_id == node_id:
			return node
	return null

static func is_quest_complete(player: Node, quest: QuestDefinition) -> bool:
	if player == null or quest == null or not _supports_progress(player):
		return false
	var progress: Dictionary = player.get("quest_progress")
	var state: Variant = progress.get(String(quest.quest_id), {})
	if not state is Dictionary:
		return false
	return String(state.get("status", "")) in [STATUS_COMPLETED, STATUS_REWARDED]

static func mark_rewarded(player: Node, quest: QuestDefinition) -> bool:
	if not is_quest_complete(player, quest):
		return false
	var progress: Dictionary = player.get("quest_progress")
	var key: String = String(quest.quest_id)
	var state: Dictionary = progress.get(key, {}).duplicate(true)
	if String(state.get("status", "")) == STATUS_REWARDED:
		return false
	state["status"] = STATUS_REWARDED
	progress[key] = state
	player.set("quest_progress", progress)
	return true

static func get_quest_progress(player: Node, quest_id: StringName) -> Dictionary:
	if player == null or not _supports_progress(player):
		return {}
	var progress: Dictionary = player.get("quest_progress")
	var state: Variant = progress.get(String(quest_id), {})
	return state.duplicate(true) if state is Dictionary else {}

static func _objectives_complete(objectives: Dictionary) -> bool:
	if objectives.is_empty():
		return false
	for objective in objectives.values():
		if not objective is Dictionary:
			return false
		if int(objective.get("current_count", 0)) < maxi(1, int(objective.get("required_count", 1))):
			return false
	return true

static func _supports_progress(player: Node) -> bool:
	return player.get("quest_progress") is Dictionary
