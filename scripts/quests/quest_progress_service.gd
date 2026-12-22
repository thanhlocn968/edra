extends RefCounted
class_name QuestProgressService

const STATUS_ACTIVE: String = "active"
const STATUS_COMPLETED: String = "completed"
const STATUS_REWARDED: String = "rewarded"

## Starts a quest once and snapshots its objective definitions into save-safe dictionaries.
static func start_quest(player: Node, quest: QuestDefinition) -> bool:
	if player == null or quest == null or quest.quest_id.is_empty():
		return false
	if not _supports_progress(player):
		return false
	var progress: Dictionary = player.get("quest_progress")
	var key: String = String(quest.quest_id)
	if progress.has(key):
		return false
	if quest.objectives.is_empty():
		return false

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
	progress[key] = {"status": STATUS_ACTIVE, "objectives": objectives}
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
