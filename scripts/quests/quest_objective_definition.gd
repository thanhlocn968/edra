extends Resource
class_name QuestObjectiveDefinition

## A single event-driven objective. IDs and target IDs are stable save-data keys.
@export var objective_id: StringName
@export var event_type: StringName = &"defeat_enemy"
@export var target_id: StringName
@export var title: String = ""
@export_multiline var description: String = ""
@export_range(1, 999, 1) var required_count: int = 1

func is_valid() -> bool:
	return not objective_id.is_empty() and not event_type.is_empty() and not target_id.is_empty() and required_count > 0
