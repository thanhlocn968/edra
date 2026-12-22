extends Node2D
class_name QuestWorldInteractable

signal interacted(player: Node, target_id: StringName)

@export var target_id: StringName = &"damaged_waymarker"
@export var display_name: String = "Damaged Waymarker (Prototype)"
@export_range(24.0, 160.0, 4.0) var interaction_radius: float = 64.0
@export var one_time_per_player: bool = true
@export_group("World Consequences")
@export var required_world_flags: Dictionary = {}
@export var world_state_changes_on_interact: Dictionary = {}
@export var reveal_story_fact_ids: Array[StringName] = []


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
	StoryFactService.reveal_facts(player, reveal_story_fact_ids)
	WorldStateService.apply_changes(player, world_state_changes_on_interact)
	interacted.emit(player, target_id)
	queue_redraw()
	return true

func _draw() -> void:
	# Distinct greybox silhouettes keep proposed interactables readable before final pixel art.
	match String(target_id):
		"ch01.echo_site":
			draw_circle(Vector2(0.0, -8.0), 23.0, Color(0.30, 0.25, 0.22, 0.45))
			draw_arc(Vector2(0.0, -8.0), 23.0, 0.0, TAU, 24, Color(0.88, 0.48, 0.18), 2.0)
			draw_circle(Vector2(0.0, -8.0), 5.0, Color(0.96, 0.62, 0.24))
		"ch01.inscription_trace_a", "ch01.inscription_trace_b", "ch01.inscription_trace_c":
			draw_rect(Rect2(Vector2(-15.0, -18.0), Vector2(30.0, 18.0)), Color(0.29, 0.27, 0.25))
			draw_line(Vector2(-10.0, -14.0), Vector2(9.0, -5.0), Color(0.70, 0.61, 0.48), 2.0)
			draw_line(Vector2(-5.0, -17.0), Vector2(3.0, -2.0), Color(0.70, 0.61, 0.48), 1.0)
			draw_circle(Vector2(0.0, -22.0), 2.0, Color(0.94, 0.62, 0.25))
		"ch01.memory_fragment":
			var shard := PackedVector2Array([Vector2(0.0, -40.0), Vector2(12.0, -22.0), Vector2(4.0, -3.0), Vector2(-8.0, -12.0), Vector2(-11.0, -29.0)])
			draw_colored_polygon(shard, Color(0.53, 0.64, 0.65))
			draw_line(Vector2(0.0, -36.0), Vector2(-2.0, -12.0), Color(0.96, 0.62, 0.24), 2.0)
			draw_circle(Vector2(0.0, -22.0), 3.0, Color(0.96, 0.62, 0.24))
		_:
			draw_rect(Rect2(Vector2(-18.0, -36.0), Vector2(36.0, 36.0)), Color(0.20, 0.19, 0.20))
			draw_rect(Rect2(Vector2(-14.0, -32.0), Vector2(28.0, 28.0)), Color(0.34, 0.32, 0.31))
			draw_line(Vector2(-10.0, -25.0), Vector2(9.0, -11.0), Color(0.58, 0.49, 0.39), 2.0)
			draw_line(Vector2(8.0, -28.0), Vector2(-8.0, -8.0), Color(0.58, 0.49, 0.39), 2.0)
			draw_rect(Rect2(Vector2(-4.0, 0.0), Vector2(8.0, 20.0)), Color(0.25, 0.23, 0.22))
