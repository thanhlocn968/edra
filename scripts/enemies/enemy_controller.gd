extends CharacterBody2D
class_name EnemyController

signal defeated(enemy: EnemyController)

const STALK_SPEED_FACTOR: float = 0.55
const STALK_DISTANCE_FACTOR: float = 2.5
const ATTACK_WINDUP_DURATION: float = 3.0 / 8.0
const ATTACK_ACTIVE_DELAY: float = 1.0 / 12.0
const DEFEAT_PRESENTATION_DURATION: float = (5.0 / 8.0) + 0.2

@export var quest_target_id: StringName = &"ashen_husk"
@export var max_health: int = 35
@export var attack_power: int = 4
@export var defense: int = 1
@export var move_speed: float = 70.0
@export var gravity: float = 1100.0
@export var detection_range: float = 520.0
@export var attack_range: float = 38.0
@export var attack_interval: float = 1.25
@export_group("Loot")
@export_range(0.0, 1.0, 0.05) var loot_drop_chance: float = 0.75
@export_range(1, 99, 1) var loot_min_quantity: int = 1
@export_range(1, 99, 1) var loot_max_quantity: int = 3

var health: int
var _player: Node2D
var _defeated: bool = false
var _attack_cooldown: float = 0.0
var _attack_windup_remaining: float = 0.0
var _attack_resolution_remaining: float = 0.0
var _attack_pending: bool = false
var _defeat_presentation_remaining: float = 0.0
var _hit_flash_remaining: float = 0.0
@onready var _pixel_visual: PixelCharacterVisual = get_node_or_null("PixelCharacterVisual") as PixelCharacterVisual

func _ready() -> void:
	health = maxi(1, max_health)
	add_to_group("enemies")
	_find_player()
	queue_redraw()

func _physics_process(delta: float) -> void:
	if _defeated:
		_process_defeat_presentation(delta)
		return
	if _hit_flash_remaining > 0.0:
		_hit_flash_remaining = maxf(0.0, _hit_flash_remaining - delta)
		if _hit_flash_remaining == 0.0:
			modulate = Color.WHITE
	_attack_cooldown = maxf(0.0, _attack_cooldown - delta)
	if not is_instance_valid(_player):
		_find_player()
	if not is_on_floor():
		velocity.y += gravity * delta

	if _process_attack_sequence(delta):
		velocity.x = 0.0
		move_and_slide()
		_update_pixel_visual(&"idle")
		return

	var locomotion_state: StringName = &"idle"
	if is_instance_valid(_player) and not _player_is_defeated():
		var offset: Vector2 = _player.global_position - global_position
		var distance: float = offset.length()
		if distance <= detection_range:
			if absf(offset.x) > attack_range * 0.85:
				locomotion_state = locomotion_state_for_distance(distance, detection_range, attack_range)
				velocity.x = signf(offset.x) * movement_speed_for_state(locomotion_state, move_speed)
			else:
				velocity.x = 0.0
				_try_attack()
		else:
			velocity.x = move_toward(velocity.x, 0.0, move_speed * delta * 4.0)
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed * delta * 4.0)
	move_and_slide()
	_update_pixel_visual(locomotion_state)

func _update_pixel_visual(locomotion_state: StringName) -> void:
	if _pixel_visual == null:
		return
	if not is_zero_approx(velocity.x):
		_pixel_visual.set_facing_direction(signf(velocity.x))
	_pixel_visual.set_loop_state(locomotion_state)

func _process_attack_sequence(delta: float) -> bool:
	if _attack_windup_remaining > 0.0:
		_attack_windup_remaining = maxf(0.0, _attack_windup_remaining - delta)
		if _attack_windup_remaining == 0.0 and _pixel_visual != null:
			_pixel_visual.request_action(&"attack")
		if _attack_windup_remaining == 0.0:
			_attack_resolution_remaining = ATTACK_ACTIVE_DELAY
		return true
	if _attack_resolution_remaining > 0.0:
		_attack_resolution_remaining = maxf(0.0, _attack_resolution_remaining - delta)
		if _attack_resolution_remaining == 0.0:
			_resolve_attack()
			_attack_pending = false
		return true
	return _attack_pending

func _try_attack() -> void:
	if _attack_cooldown > 0.0 or _attack_pending or not is_instance_valid(_player):
		return
	if not _player.has_method("receive_damage"):
		return
	_attack_pending = true
	_attack_windup_remaining = ATTACK_WINDUP_DURATION
	_attack_cooldown = maxf(0.1, attack_interval)
	if _pixel_visual != null:
		_pixel_visual.request_action(&"attack_windup")

func _resolve_attack() -> void:
	if not is_instance_valid(_player) or _player_is_defeated():
		return
	if absf((_player.global_position - global_position).x) > attack_range:
		return
	if _player.has_method("receive_damage"):
		_player.call("receive_damage", attack_power)

func _player_is_defeated() -> bool:
	return _player.has_method("is_defeated") and bool(_player.call("is_defeated"))

func receive_damage(amount: int) -> int:
	if _defeated:
		return 0
	var damage: int = CombatRules.calculate_damage(amount, defense)
	var applied: int = mini(health, damage)
	health -= applied
	if applied > 0:
		_hit_flash_remaining = 0.12
		modulate = Color(1.0, 0.48, 0.48)
		if _pixel_visual != null:
			_pixel_visual.request_action(&"hit")
	queue_redraw()
	if health <= 0:
		_begin_defeat()
	return applied

func _begin_defeat() -> void:
	if _defeated:
		return
	_defeated = true
	_attack_pending = false
	_attack_windup_remaining = 0.0
	_attack_resolution_remaining = 0.0
	velocity = Vector2.ZERO
	set_collision_layer(0)
	set_collision_mask(0)
	var collision_shape := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if collision_shape != null:
		collision_shape.set_deferred("disabled", true)

	defeated.emit(self)
	_notify_quest_defeat()
	_spawn_loot()

	# Keep the legacy immediate removal when optional defeat art is unavailable.
	if _pixel_visual != null and _pixel_visual.request_action(&"defeat"):
		_defeat_presentation_remaining = DEFEAT_PRESENTATION_DURATION
	else:
		queue_free()

func _process_defeat_presentation(delta: float) -> void:
	if _defeat_presentation_remaining <= 0.0:
		return
	_defeat_presentation_remaining = maxf(0.0, _defeat_presentation_remaining - delta)
	if _defeat_presentation_remaining == 0.0:
		queue_free()

func _notify_quest_defeat() -> void:
	var player: Node = _player
	if not is_instance_valid(player):
		var players: Array[Node] = get_tree().get_nodes_in_group("player")
		if not players.is_empty():
			player = players[0]
	if is_instance_valid(player) and player.has_method("record_quest_event"):
		player.call("record_quest_event", &"defeat_enemy", quest_target_id, 1)

func _spawn_loot() -> void:
	if loot_drop_chance <= 0.0 or randf() > loot_drop_chance:
		return
	var pickup_scene := load("res://scenes/items/loot_pickup.tscn") as PackedScene
	if pickup_scene == null:
		push_warning("Loot pickup scene is unavailable; no item was dropped.")
		return
	var pickup := pickup_scene.instantiate() as LootPickup
	if pickup == null:
		return
	pickup.item_id = &"ashen_shard"
	pickup.quantity = randi_range(mini(loot_min_quantity, loot_max_quantity), maxi(loot_min_quantity, loot_max_quantity))
	var world: Node = get_tree().current_scene
	if world == null:
		world = get_parent()
	world.add_child(pickup)
	pickup.global_position = global_position + Vector2(0.0, -8.0)

func is_defeated() -> bool:
	return _defeated

func get_health_ratio() -> float:
	return float(health) / float(maxi(1, max_health))

func _find_player() -> void:
	var players: Array[Node] = get_tree().get_nodes_in_group("player")
	if not players.is_empty() and players[0] is Node2D:
		_player = players[0] as Node2D

func _draw() -> void:
	if _pixel_visual == null or not _pixel_visual.has_usable_visual():
		draw_rect(Rect2(Vector2(-10.0, -24.0), Vector2(20.0, 24.0)), Color(0.32, 0.12, 0.16))
		draw_rect(Rect2(Vector2(-8.0, -21.0), Vector2(16.0, 8.0)), Color(0.78, 0.28, 0.22))
	var bar_width: float = 24.0
	draw_rect(Rect2(Vector2(-12.0, -31.0), Vector2(bar_width, 3.0)), Color(0.12, 0.08, 0.10))
	draw_rect(Rect2(Vector2(-12.0, -31.0), Vector2(bar_width * get_health_ratio(), 3.0)), Color(0.82, 0.18, 0.20))

static func locomotion_state_for_distance(distance: float, detection: float, strike_range: float) -> StringName:
	if distance > detection or distance <= strike_range * 0.85:
		return &"idle"
	if distance > strike_range * STALK_DISTANCE_FACTOR:
		return &"stalk"
	return &"approach"

static func movement_speed_for_state(state: StringName, base_speed: float) -> float:
	if state == &"stalk":
		return maxf(0.0, base_speed) * STALK_SPEED_FACTOR
	if state == &"approach":
		return maxf(0.0, base_speed)
	return 0.0
