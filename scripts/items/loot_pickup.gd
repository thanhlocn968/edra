extends Area2D
class_name LootPickup

@export var item_id: StringName = &"ashen_shard"
@export_range(1, 99, 1) var quantity: int = 1
@export var pickup_radius: float = 24.0

var _collected: bool = false

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	monitoring = true
	body_entered.connect(_on_body_entered)
	var shape := CircleShape2D.new()
	shape.radius = pickup_radius
	var collision := CollisionShape2D.new()
	collision.shape = shape
	add_child(collision)
	queue_redraw()

func _on_body_entered(body: Node2D) -> void:
	if _collected or not body.is_in_group("player") or not body.has_method("add_inventory_item"):
		return
	var accepted: int = int(body.call("add_inventory_item", item_id, quantity, ItemCatalog.get_max_stack(item_id)))
	if accepted <= 0:
		return
	_collected = true
	if body.has_method("record_quest_event"):
		body.call("record_quest_event", &"collect_item", item_id, accepted)
	queue_free()

func _draw() -> void:
	draw_circle(Vector2.ZERO, 7.0, Color(0.82, 0.48, 0.22, 0.95))
	draw_circle(Vector2(-2.0, -2.0), 2.0, Color(1.0, 0.82, 0.52, 0.95))
	draw_arc(Vector2.ZERO, 10.0, 0.0, TAU, 20, Color(0.95, 0.68, 0.32, 0.8), 1.5)
