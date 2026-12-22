extends RefCounted
class_name NPCRelationshipService

const MIN_SCORE: int = -100
const MAX_SCORE: int = 100
const DISPOSITION_HOSTILE: StringName = &"hostile"
const DISPOSITION_WARY: StringName = &"wary"
const DISPOSITION_NEUTRAL: StringName = &"neutral"
const DISPOSITION_CORDIAL: StringName = &"cordial"
const DISPOSITION_TRUSTED: StringName = &"trusted"

## Relationship scores are keyed by stable NPC IDs and clamped to [-100, 100].
static func get_score(player: Node, npc_id: StringName) -> int:
	if not _supports_relationships(player, npc_id):
		return 0
	var scores: Dictionary = player.get("npc_relationship_scores")
	return clampi(int(scores.get(String(npc_id), 0)), MIN_SCORE, MAX_SCORE)

static func adjust_score(player: Node, npc_id: StringName, delta: int) -> int:
	if not _supports_relationships(player, npc_id) or delta == 0:
		return get_score(player, npc_id)
	var scores: Dictionary = player.get("npc_relationship_scores").duplicate(true)
	var next_score := clampi(int(scores.get(String(npc_id), 0)) + delta, MIN_SCORE, MAX_SCORE)
	scores[String(npc_id)] = next_score
	player.set("npc_relationship_scores", scores)
	return next_score

static func set_score(player: Node, npc_id: StringName, value: int) -> int:
	if not _supports_relationships(player, npc_id):
		return 0
	var scores: Dictionary = player.get("npc_relationship_scores").duplicate(true)
	var next_score := clampi(value, MIN_SCORE, MAX_SCORE)
	scores[String(npc_id)] = next_score
	player.set("npc_relationship_scores", scores)
	return next_score

static func get_disposition(player: Node, npc_id: StringName) -> StringName:
	var score := get_score(player, npc_id)
	if score <= -50:
		return DISPOSITION_HOSTILE
	if score <= -15:
		return DISPOSITION_WARY
	if score < 15:
		return DISPOSITION_NEUTRAL
	if score < 50:
		return DISPOSITION_CORDIAL
	return DISPOSITION_TRUSTED

static func _supports_relationships(player: Node, npc_id: StringName) -> bool:
	return player != null and not npc_id.is_empty() and player.get("npc_relationship_scores") is Dictionary
