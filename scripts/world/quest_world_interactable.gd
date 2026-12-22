extends Node2D
class_name QuestWorldInteractable

@export var target_id: StringName = &"damaged_waymarker"
@export var display_name: String = "Damaged Waymarker (Prototype)"
@export_range(24.0, 160.0, 4.0) var interaction_radius: float = 64.0
@export var one_time_per_scene: bool = true

var _has_been_interacted: bool = false

func _ready() -> void:
	add_to_group("quest_world_interactables")
	queue_redraw()

func can_interact() -> bool:
	return not target_id.is_empty() and (not one_time_per_scene or not _has_been_interacted)

func interact(player: Node) -> bool:
	if player == null or not can_interact() or not player.has_method("record_quest_event"):
		return false
	player.call("record_quest_event", &"interact", target_id)
	_has_been_interacted = true
	queue_redraw()
	return true

func _draw() -> void:
	# Temporary inspectable prop silhouette; final environment pixel art is authored separately.
	draw_rect(Rect2(Vector2(-18.0, -36.0), Vector2(36.0, 36.0)), Color(0.20, 0.19, 0.20))
	draw_rect(Rect2(Vector2(-14.0, -32.0), Vector2(28.0, 28.0)), Color(0.34, 0.32, 0.31))
	draw_line(Vector2(-10.0, -25.0), Vector2(9.0, -11.0), Color(0.58, 0.49, 0.39), 2.0)
	draw_line(Vector2(8.0, -28.0), Vector2(-8.0, -8.0), Color(0.58, 0.49, 0.39), 2.0)
	draw_rect(Rect2(Vector2(-4.0, 0.0), Vector2(8.0, 20.0)), Color(0.25, 0.23, 0.22))
	if _has_been_interacted:
		draw_circle(Vector2(0.0, -18.0), 3.0, Color(0.95, 0.68, 0.30))
