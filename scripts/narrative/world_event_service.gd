extends RefCounted
class_name WorldEventService

const StoryFacts = preload("res://scripts/narrative/story_fact_service.gd")

## Executes one matching authored world event at a deliberate interaction boundary.
## Event IDs are persisted so a fact reveal cannot be replayed by repeated interaction.

static func process_event(player: Node, trigger_type: StringName, target_type: StringName, target_id: StringName, events: Array) -> int:
	if player == null or trigger_type.is_empty() or target_type.is_empty() or target_id.is_empty():
		return 0
	var raw_triggered: Variant = player.get("world_event_ids")
	if not raw_triggered is Array:
		return 0
	var triggered: Array = raw_triggered.duplicate()
	var applied := 0
	for event in events:
		if not event is Dictionary:
			continue
		if str(event.get("content_status", "")) != "PROPOSED" and str(event.get("content_status", "")) != "APPROVED":
			continue
		if str(event.get("trigger_type", "")) != String(trigger_type):
			continue
		if str(event.get("target_type", "")) != String(target_type):
			continue
		if str(event.get("target_id", "")) != String(target_id):
			continue
		var event_id := str(event.get("event_id", "")).strip_edges()
		if event_id.is_empty() or triggered.has(event_id):
			continue
		var required := _string_name_array(event.get("required_fact_ids", []))
		if not StoryFacts.requirements_met(player, required):
			continue
		StoryFacts.reveal_facts(player, _string_name_array(event.get("revealed_fact_ids", [])))
		triggered.append(event_id)
		applied += 1
	if applied > 0:
		player.set("world_event_ids", triggered)
	return applied

static func has_triggered(player: Node, event_id: StringName) -> bool:
	if player == null or event_id.is_empty():
		return false
	var triggered: Variant = player.get("world_event_ids")
	return triggered is Array and triggered.has(String(event_id))

static func _string_name_array(value: Variant) -> Array[StringName]:
	var result: Array[StringName] = []
	if not value is Array:
		return result
	for raw_id in value:
		var identifier := StringName(str(raw_id).strip_edges())
		if not identifier.is_empty() and not result.has(identifier):
			result.append(identifier)
	return result
