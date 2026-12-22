extends Node2D
class_name QuestWorldInteractable

@export var target_id: StringName = &"damaged_waymarker"
@export var display_name: String = "Damaged Waymarker (Prototype)"
@export_range(24.0, 160.0, 4.0) var interaction_radius: float = 64.0
@export var one_time_per_player: bool = true
@export_group("World Consequences")
@export var required_world_flags: Dictionary = {}
@export var world_state_changes_on_interact: Dictionary = {}


func _ready() -> void:
	add_to_group("quest_world_interactables")
	queue_redraw()

func can_interact(player: Node) -> bool:
	if target_id.is_empty():
		return false
	if not WorldStateService.requirements_met(player, required_world_flags):
		return false
	if one_time_per_player and player != null and player.has_method("has_interacted_world_object"):
		return not bool(player.call("has_interacted_world_object", target_id))
	return true

func interact(player: Node) -> bool:
	if player == null or not can_interact(player) or not player.has_method("record_quest_event"):
		return false
	if one_time_per_player:
		if not player.has_method("mark_world_object_interacted") or not bool(player.call("mark_world_object_interacted", target_id)):
			return false
	player.call("record_quest_event", &"interact", target_id)
	WorldStateService.apply_changes(player, world_state_changes_on_interact)
	queue_redraw()
	return true

func _draw() -> void:
	# Temporary inspectable prop silhouette; final environment pixel art is authored separately.
	draw_rect(Rect2(Vector2(-18.0, -36.0), Vector2(36.0, 36.0)), Color(0.20, 0.19, 0.20))
	draw_rect(Rect2(Vector2(-14.0, -32.0), Vector2(28.0, 28.0)), Color(0.34, 0.32, 0.31))
	draw_line(Vector2(-10.0, -25.0), Vector2(9.0, -11.0), Color(0.58, 0.49, 0.39), 2.0)
	draw_line(Vector2(8.0, -28.0), Vector2(-8.0, -8.0), Color(0.58, 0.49, 0.39), 2.0)
	draw_rect(Rect2(Vector2(-4.0, 0.0), Vector2(8.0, 20.0)), Color(0.25, 0.23, 0.22))

