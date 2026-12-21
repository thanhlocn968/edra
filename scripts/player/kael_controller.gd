extends CharacterBody2D
class_name KaelController

signal defeated

## Greybox controller: manual movement plus autonomous target-and-attack behavior.
@export var move_speed: float = 220.0
@export var gravity: float = 1100.0
@export var jump_velocity: float = -420.0
@export var max_health: int = 100
@export var defense: int = 0
@export var attack_power: int = 12
@export var attack_range: float = 38.0
@export var attack_interval: float = 0.8
@export var target_scan_interval: float = 0.25
@export var primary_skill: CombatSkillDefinition

var health: int
var _attack_cooldown: float = 0.0
var _scan_cooldown: float = 0.0
var _target: EnemyController
var _is_defeated: bool = false
var _hit_flash_remaining: float = 0.0
var _skill_cooldown_remaining: float = 0.0

func _ready() -> void:
	health = maxi(1, max_health)
	add_to_group("player")
	_ensure_skill_input()
	queue_redraw()

func _physics_process(delta: float) -> void:
	if _is_defeated:
		velocity.x = 0.0
		if not is_on_floor():
			velocity.y += gravity * delta
		move_and_slide()
		return

	if _hit_flash_remaining > 0.0:
		_hit_flash_remaining = maxf(0.0, _hit_flash_remaining - delta)
		if _hit_flash_remaining == 0.0:
			modulate = Color.WHITE
	_attack_cooldown = maxf(0.0, _attack_cooldown - delta)
	_skill_cooldown_remaining = maxf(0.0, _skill_cooldown_remaining - delta)
	_scan_cooldown -= delta
	if _scan_cooldown <= 0.0:
		_scan_cooldown = maxf(0.05, target_scan_interval)
		_update_target()

	if not is_on_floor():
		velocity.y += gravity * delta

	var manual_direction: float = Input.get_axis("ui_left", "ui_right")
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = jump_velocity

	var skill_used: bool = false
	if Input.is_action_just_pressed("elyndra_primary_skill"):
		skill_used = _try_use_primary_skill()

	if not is_zero_approx(manual_direction):
		velocity.x = manual_direction * move_speed
	elif is_instance_valid(_target):
		var distance_x: float = _target.global_position.x - global_position.x
		if absf(distance_x) > attack_range * 0.8:
			velocity.x = signf(distance_x) * move_speed
		else:
			velocity.x = 0.0
			if not skill_used:
				_try_attack()
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed * delta * 3.0)

	move_and_slide()

func _update_target() -> void:
	var nearest: EnemyController
	var nearest_distance: float = INF
	for node in get_tree().get_nodes_in_group("enemies"):
		if not node is EnemyController:
			continue
		var enemy := node as EnemyController
		if enemy.is_defeated():
			continue
		var distance: float = global_position.distance_to(enemy.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = enemy
	_target = nearest

func _try_attack() -> void:
	if _attack_cooldown > 0.0 or not is_instance_valid(_target):
		return
	if global_position.distance_to(_target.global_position) > attack_range:
		return
	_target.receive_damage(attack_power)
	_attack_cooldown = maxf(0.1, attack_interval)

func _ensure_skill_input() -> void:
	const ACTION_NAME: StringName = &"elyndra_primary_skill"
	if not InputMap.has_action(ACTION_NAME):
		InputMap.add_action(ACTION_NAME)
	if InputMap.action_get_events(ACTION_NAME).is_empty():
		var key_event := InputEventKey.new()
		key_event.physical_keycode = KEY_Q
		InputMap.action_add_event(ACTION_NAME, key_event)

func _try_use_primary_skill() -> bool:
	if primary_skill == null or _skill_cooldown_remaining > 0.0:
		return false
	if not is_instance_valid(_target) or _target.is_defeated():
		return false
	var skill_range: float = attack_range + primary_skill.range_bonus
	if global_position.distance_to(_target.global_position) > skill_range:
		return false
	var skill_damage: int = roundi(float(attack_power) * primary_skill.damage_multiplier)
	_target.receive_damage(skill_damage)
	_skill_cooldown_remaining = maxf(0.1, primary_skill.cooldown_seconds)
	return true

func get_primary_skill_status() -> Dictionary:
	if primary_skill == null:
		return {"name": "NO SKILL", "cooldown": 0.0, "ready": false}
	return {
		"name": primary_skill.display_name,
		"cooldown": _skill_cooldown_remaining,
		"ready": _skill_cooldown_remaining <= 0.0
	}

func receive_damage(raw_damage: int) -> int:
	if _is_defeated:
		return 0
	var damage: int = CombatRules.calculate_damage(raw_damage, defense)
	var applied: int = mini(health, damage)
	health -= applied
	if applied > 0:
		_hit_flash_remaining = 0.12
		modulate = Color(1.0, 0.48, 0.48)
	queue_redraw()
	if health <= 0:
		_is_defeated = true
		velocity = Vector2.ZERO
		defeated.emit()
	return applied

func is_defeated() -> bool:
	return _is_defeated

func get_health_ratio() -> float:
	return float(health) / float(maxi(1, max_health))

func _draw() -> void:
	draw_rect(Rect2(Vector2(-9.0, -28.0), Vector2(18.0, 28.0)), Color(0.20, 0.22, 0.28))
	draw_rect(Rect2(Vector2(-7.0, -25.0), Vector2(14.0, 9.0)), Color(0.65, 0.62, 0.58))
	draw_rect(Rect2(Vector2(-13.0, -39.0), Vector2(26.0, 4.0)), Color(0.12, 0.08, 0.10))
	draw_rect(Rect2(Vector2(-13.0, -39.0), Vector2(26.0 * get_health_ratio(), 4.0)), Color(0.22, 0.72, 0.38))
