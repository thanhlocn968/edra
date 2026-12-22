extends RefCounted
class_name StoryFactService

## Persistent, player-specific story facts. Facts are stable IDs, never free-form prose.

static func has_fact(player: Node, fact_id: StringName) -> bool:
	if player == null or fact_id.is_empty():
		return false
	var facts: Variant = player.get("story_fact_ids")
	return facts is Array and facts.has(String(fact_id))

static func requirements_met(player: Node, required_fact_ids: Array[StringName]) -> bool:
	for fact_id in required_fact_ids:
		if not has_fact(player, fact_id):
			return false
	return true

static func reveal_facts(player: Node, fact_ids: Array[StringName]) -> int:
	if player == null or not (player.get("story_fact_ids") is Array):
		return 0
	var facts: Array = player.get("story_fact_ids").duplicate()
	var added := 0
	for fact_id in fact_ids:
		var key := String(fact_id).strip_edges()
		if key.is_empty() or facts.has(key):
			continue
		facts.append(key)
		added += 1
	if added > 0:
		player.set("story_fact_ids", facts)
	return added

static func get_all_facts(player: Node) -> Array[String]:
	var result: Array[String] = []
	if player == null:
		return result
	var facts: Variant = player.get("story_fact_ids")
	if not facts is Array:
		return result
	for raw_fact in facts:
		var fact_id := str(raw_fact).strip_edges()
		if not fact_id.is_empty() and not result.has(fact_id):
			result.append(fact_id)
	return result
