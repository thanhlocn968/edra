extends CharacterBody2D
class_name KaelController

## Placeholder controller for the first playable greybox.
## Final movement/combat tuning and animation will be introduced in later milestones.

@export var move_speed: float = 220.0
@export var jump_velocity: float = -420.0
@export var gravity: float = 1100.0

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta

	var direction: float = Input.get_axis("ui_left", "ui_right")
	velocity.x = direction * move_speed

	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = jump_velocity

	move_and_slide()
	queue_redraw()

func _draw() -> void:
	# Temporary silhouette only. Replace with authored pixel-art sprites.
	draw_rect(Rect2(Vector2(-9.0, -28.0), Vector2(18.0, 28.0)), Color(0.20, 0.22, 0.28))
	draw_rect(Rect2(Vector2(-7.0, -25.0), Vector2(14.0, 9.0)), Color(0.65, 0.62, 0.58))
