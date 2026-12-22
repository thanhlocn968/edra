extends CharacterBody2D
class_name EnemyController

signal defeated(enemy: EnemyController)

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
var _hit_flash_remaining: float = 0.0
@onready var _pixel_visual: PixelCharacterVisual = get_node_or_null("PixelCharacterVisual") as PixelCharacterVisual

func _ready() -> void:
	health = maxi(1, max_health)
	add_to_group("enemies")
	_find_player()
	queue_redraw()

func _physics_process(delta: float) -> void:
	if _defeated:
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

	var visual_state: StringName = &"idle"
	if is_instance_valid(_player) and not _player_is_defeated():
		var offset: Vector2 = _player.global_position - global_position
		if _pixel_visual != null:
			_pixel_visual.set_facing_direction(offset.x)
		if offset.length() <= detection_range:
			if absf(offset.x) > attack_range * 0.85:
				velocity.x = signf(offset.x) * move_speed
				visual_state = &"approach"
			else:
				velocity.x = 0.0
				visual_state = &"stalk"
				_try_attack()
		else:
			velocity.x = move_toward(velocity.x, 0.0, move_speed * delta * 4.0)
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed * delta * 4.0)
	if _pixel_visual != null:
		_pixel_visual.set_locomotion_animation(visual_state)
	move_and_slide()

func _try_attack() -> void:
	if _attack_cooldown > 0.0 or not is_instance_valid(_player):
		return
	if not _player.has_method("receive_damage"):
		return
	_player.call("receive_damage", attack_power)
	if _pixel_visual != null:
		_pixel_visual.request_action(&"attack")
	_attack_cooldown = maxf(0.1, attack_interval)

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
		_defeated = true
		velocity = Vector2.ZERO
		defeated.emit(self)
		_notify_quest_defeat()
		_spawn_loot()
		queue_free()
	return applied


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
