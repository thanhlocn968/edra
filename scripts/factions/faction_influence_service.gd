extends RefCounted
class_name FactionInfluenceService

const MIN_INFLUENCE: int = 0
const MAX_INFLUENCE: int = 100
const STATUS_UNNOTICED: StringName = &"unnoticed"
const STATUS_NOTICED: StringName = &"noticed"
const STATUS_RECOGNIZED: StringName = &"recognized"
const STATUS_INFLUENTIAL: StringName = &"influential"
const STATUS_KEY_CONTACT: StringName = &"key_contact"

## Independent diplomatic influence is tracked separately for each faction ID.
## It does not imply membership, allegiance, or command authority.
static func get_influence(player: Node, faction_id: StringName) -> int:
	if not _supports_influence(player, faction_id):
		return 0
	var scores: Dictionary = player.get("faction_influence_scores")
	return clampi(int(scores.get(String(faction_id), 0)), MIN_INFLUENCE, MAX_INFLUENCE)

static func adjust_influence(player: Node, faction_id: StringName, delta: int) -> int:
	if not _supports_influence(player, faction_id) or delta == 0:
		return get_influence(player, faction_id)
	var scores: Dictionary = player.get("faction_influence_scores").duplicate(true)
	var next_value := clampi(int(scores.get(String(faction_id), 0)) + delta, MIN_INFLUENCE, MAX_INFLUENCE)
	scores[String(faction_id)] = next_value
	player.set("faction_influence_scores", scores)
	return next_value

static func set_influence(player: Node, faction_id: StringName, value: int) -> int:
	if not _supports_influence(player, faction_id):
		return 0
	var scores: Dictionary = player.get("faction_influence_scores").duplicate(true)
	var next_value := clampi(value, MIN_INFLUENCE, MAX_INFLUENCE)
	scores[String(faction_id)] = next_value
	player.set("faction_influence_scores", scores)
	return next_value

static func get_status(player: Node, faction_id: StringName) -> StringName:
	var value := get_influence(player, faction_id)
	if value >= 80:
		return STATUS_KEY_CONTACT
	if value >= 50:
		return STATUS_INFLUENTIAL
	if value >= 20:
		return STATUS_RECOGNIZED
	if value > 0:
		return STATUS_NOTICED
	return STATUS_UNNOTICED

static func get_all_influence(player: Node) -> Dictionary:
	if player == null or not (player.get("faction_influence_scores") is Dictionary):
		return {}
	return player.get("faction_influence_scores").duplicate(true)

static func _supports_influence(player: Node, faction_id: StringName) -> bool:
	return player != null and not faction_id.is_empty() and player.get("faction_influence_scores") is Dictionary
