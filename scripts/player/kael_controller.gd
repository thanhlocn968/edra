extends CharacterBody2D
class_name KaelController

signal defeated
signal quest_event_recorded(event_type: StringName, target_id: StringName, amount: int)
signal quest_rewarded(quest_id: StringName)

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

@export_group("Character Build")
@export var base_stats: CharacterStatBlock
@export var starting_equipment: EquipmentLoadout

var inventory: InventoryState = InventoryState.new()
var player_level: int = 1
var experience: int = 0
var claimed_quest_ids: Array[String] = []
var quest_progress: Dictionary = {}
var interacted_world_ids: Array[String] = []
var npc_relationship_scores: Dictionary = {}
var faction_influence_scores: Dictionary = {}
var world_state_flags: Dictionary = {}
var npc_dialogue_progress: Dictionary = {}
var story_fact_ids: Array[String] = []
var world_event_ids: Array[String] = []

@export_group("Dodge & Guard")
@export var dodge_speed: float = 430.0
@export var dodge_duration: float = 0.20
@export var dodge_invulnerability_duration: float = 0.16
@export var dodge_cooldown_seconds: float = 1.0
@export_range(0.0, 0.9, 0.05) var guard_damage_reduction: float = 0.60

var health: int
var _attack_cooldown: float = 0.0
var _scan_cooldown: float = 0.0
var _target: EnemyController
var _is_defeated: bool = false
var _hit_flash_remaining: float = 0.0
var _skill_cooldown_remaining: float = 0.0
var _dodge_remaining: float = 0.0
var _dodge_invulnerability_remaining: float = 0.0
var _dodge_cooldown_remaining: float = 0.0
var _dodge_direction: float = 1.0
var _facing_direction: float = 1.0
var _guard_active: bool = false
@onready var _pixel_visual: PixelCharacterVisual = get_node_or_null("PixelCharacterVisual") as PixelCharacterVisual

func _ready() -> void:
	if starting_equipment != null:
		starting_equipment = starting_equipment.duplicate(true) as EquipmentLoadout
	_seed_starting_inventory()
	recalculate_derived_stats(false)
	add_to_group("player")
	_ensure_skill_input()
	_ensure_defense_inputs()
	queue_redraw()

func _physics_process(delta: float) -> void:
	if _is_defeated:
		velocity.x = 0.0
		if not is_on_floor():
			velocity.y += gravity * delta
		move_and_slide()
		_update_pixel_visual()
		return

	if _hit_flash_remaining > 0.0:
		_hit_flash_remaining = maxf(0.0, _hit_flash_remaining - delta)
		if _hit_flash_remaining == 0.0:
			modulate = Color.WHITE

	_attack_cooldown = maxf(0.0, _attack_cooldown - delta)
	_skill_cooldown_remaining = maxf(0.0, _skill_cooldown_remaining - delta)
	_dodge_remaining = maxf(0.0, _dodge_remaining - delta)
	_dodge_invulnerability_remaining = maxf(0.0, _dodge_invulnerability_remaining - delta)
	_dodge_cooldown_remaining = maxf(0.0, _dodge_cooldown_remaining - delta)
	_scan_cooldown -= delta
	if _scan_cooldown <= 0.0:
		_scan_cooldown = maxf(0.05, target_scan_interval)
		_update_target()

	if not is_on_floor():
		velocity.y += gravity * delta

	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = jump_velocity

	var manual_direction: float = Input.get_axis("ui_left", "ui_right")
	if not is_zero_approx(manual_direction):
		_facing_direction = signf(manual_direction)

	if Input.is_action_just_pressed("elyndra_dodge"):
		_try_start_dodge(manual_direction)

	_guard_active = false
	if _dodge_remaining > 0.0:
		velocity.x = _dodge_direction * dodge_speed
	elif Input.is_action_pressed("elyndra_guard"):
		_guard_active = true
		velocity.x = move_toward(velocity.x, 0.0, move_speed * delta * 5.0)
	else:
		var skill_used: bool = false
		if Input.is_action_just_pressed("elyndra_primary_skill"):
			skill_used = _try_use_primary_skill()

		if not is_zero_approx(manual_direction):
			velocity.x = manual_direction * move_speed
		elif is_instance_valid(_target):
			var distance_x: float = _target.global_position.x - global_position.x
			if absf(distance_x) > attack_range * 0.8:
				_facing_direction = signf(distance_x)
				velocity.x = _facing_direction * move_speed
			else:
				velocity.x = 0.0
				if not skill_used:
					_try_attack()
		else:
			velocity.x = move_toward(velocity.x, 0.0, move_speed * delta * 3.0)

	move_and_slide()
	_update_pixel_visual()

func _update_pixel_visual() -> void:
	if _pixel_visual == null:
		return
	_pixel_visual.set_facing_direction(_facing_direction)
	_pixel_visual.set_locomotion_state(absf(velocity.x) > 1.0, _guard_active)

func _request_pixel_action(animation_name: StringName) -> void:
	if _pixel_visual != null:
		_pixel_visual.request_action(animation_name)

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
	_request_pixel_action(&"cane_attack")
	_attack_cooldown = maxf(0.1, attack_interval)

func _ensure_skill_input() -> void:
	const ACTION_NAME: StringName = &"elyndra_primary_skill"
	if not InputMap.has_action(ACTION_NAME):
		InputMap.add_action(ACTION_NAME)
	if InputMap.action_get_events(ACTION_NAME).is_empty():
		var key_event := InputEventKey.new()
		key_event.physical_keycode = KEY_Q
		InputMap.action_add_event(ACTION_NAME, key_event)

func _ensure_defense_inputs() -> void:
	_ensure_key_action(&"elyndra_dodge", KEY_SHIFT)
	_ensure_key_action(&"elyndra_guard", KEY_C)


## Starting equipment is owned from the beginning; ownership is tracked separately
## from equipped slots so equipping an item never creates or destroys a copy.
func _seed_starting_inventory() -> void:
	if inventory == null:
		inventory = InventoryState.new()
	if starting_equipment == null:
		return
	for item in starting_equipment.get_equipped_items():
		if item != null and not item.item_id.is_empty() and not inventory.has_item(item.item_id):
			inventory.add_item(item.item_id, 1, 1)

func add_inventory_item(item_id: StringName, quantity: int = 1, max_stack: int = 99) -> int:
	if inventory == null:
		inventory = InventoryState.new()
	return inventory.add_item(item_id, quantity, max_stack)

func remove_inventory_item(item_id: StringName, quantity: int = 1) -> bool:
	if inventory == null or _is_equipped_item(item_id):
		return false
	return inventory.remove_item(item_id, quantity)

func _is_equipped_item(item_id: StringName) -> bool:
	if starting_equipment == null:
		return false
	for item in starting_equipment.get_equipped_items():
		if item != null and item.item_id == item_id:
			return true
	return false

func get_inventory_save_data() -> Dictionary:
	return inventory.to_dictionary() if inventory != null else InventoryState.new().to_dictionary()

func restore_inventory_save_data(data: Dictionary) -> void:
	inventory = InventoryState.from_dictionary(data)
	_seed_starting_inventory()

func get_equipped_item_ids() -> Dictionary:
	var result: Dictionary = {}
	if starting_equipment == null:
		return result
	for item in starting_equipment.get_equipped_items():
		if item != null and not item.item_id.is_empty():
			result[EquipmentCatalog.slot_key_for_item(item)] = String(item.item_id)
	return result

func create_game_state() -> GameState:
	var state := GameState.new()
	state.player_health = health
	state.player_level = player_level
	state.experience = experience
	state.claimed_quest_ids = claimed_quest_ids.duplicate()
	state.quest_progress = quest_progress.duplicate(true)
	state.interacted_world_ids = interacted_world_ids.duplicate()
	state.npc_relationship_scores = npc_relationship_scores.duplicate(true)
	state.faction_influence_scores = faction_influence_scores.duplicate(true)
	state.world_state_flags = world_state_flags.duplicate(true)
	state.npc_dialogue_progress = npc_dialogue_progress.duplicate(true)
	state.story_fact_ids = story_fact_ids.duplicate()
	state.world_event_ids = world_event_ids.duplicate()
	state.inventory = InventoryState.from_dictionary(get_inventory_save_data())
	state.equipped_item_ids = get_equipped_item_ids()
	return state

## Restores owned items first, then resolves only known equipment IDs from Resources.
## Unknown, malformed, wrong-slot or unowned equipment IDs are ignored safely.
func restore_game_state(state: GameState) -> bool:
	if state == null:
		return false

	inventory = InventoryState.from_dictionary(state.inventory.to_dictionary())
	player_level = maxi(1, state.player_level)
	experience = maxi(0, state.experience)
	claimed_quest_ids.clear()
	quest_progress = state.quest_progress.duplicate(true)
	npc_relationship_scores = state.npc_relationship_scores.duplicate(true)
	faction_influence_scores = state.faction_influence_scores.duplicate(true)
	world_state_flags = state.world_state_flags.duplicate(true)
	npc_dialogue_progress = state.npc_dialogue_progress.duplicate(true)
	story_fact_ids.clear()
	for fact_id in state.story_fact_ids:
		if not fact_id.is_empty() and not story_fact_ids.has(fact_id):
			story_fact_ids.append(fact_id)
	world_event_ids.clear()
	for event_id in state.world_event_ids:
		if not event_id.is_empty() and not world_event_ids.has(event_id):
			world_event_ids.append(event_id)
	interacted_world_ids.clear()
	for target_id in state.interacted_world_ids:
		if not target_id.is_empty() and not interacted_world_ids.has(target_id):
			interacted_world_ids.append(target_id)
	for quest_id in state.claimed_quest_ids:
		if not quest_id.is_empty() and not claimed_quest_ids.has(quest_id):
			claimed_quest_ids.append(quest_id)
	if state.has_equipment_snapshot:
		var restored_loadout := EquipmentLoadout.new()
		for raw_slot in state.equipped_item_ids.keys():
			var slot_key: String = String(raw_slot)
			var expected_slot: int = EquipmentCatalog.expected_slot_for_key(slot_key)
			if expected_slot < 0:
				continue
			var item_id := StringName(String(state.equipped_item_ids[raw_slot]))
			var item: EquipmentDefinition = EquipmentCatalog.load_item(item_id)
			if item == null or item.slot != expected_slot or not inventory.has_item(item_id):
				continue
			restored_loadout.set_item(item)
		starting_equipment = restored_loadout
	else:
		# Legacy saves did not store equipment. Restore the approved starting kit.
		var default_loadout := load("res://resources/equipment/kael_starting_loadout.tres") as EquipmentLoadout
		starting_equipment = default_loadout.duplicate(true) as EquipmentLoadout if default_loadout != null else EquipmentLoadout.new()
		_seed_starting_inventory()

	recalculate_derived_stats(false)
	health = clampi(state.player_health, 0, max_health)
	_is_defeated = health <= 0
	if _is_defeated:
		velocity = Vector2.ZERO
		defeated.emit()
	queue_redraw()
	return true

## Rebuild current combat values from the base stat resource and equipped items.
## Health percentage is preserved when equipment is changed during play.
func recalculate_derived_stats(preserve_health_ratio: bool = true) -> void:
	var previous_max_health: int = maxi(1, max_health)
	var previous_health: int = health
	var calculated: Dictionary = CharacterBuildRules.calculate(base_stats, starting_equipment)

	max_health = int(calculated["max_health"])
	attack_power = int(calculated["attack_power"])
	defense = int(calculated["defense"])
	attack_range = float(calculated["attack_range"])
	move_speed = float(calculated["move_speed"])

	if preserve_health_ratio:
		health = CharacterBuildRules.preserve_health_ratio(previous_health, previous_max_health, max_health)
	else:
		health = max_health
	queue_redraw()

## Equips an item into its declared slot and refreshes derived statistics.
func equip_item(item: EquipmentDefinition) -> bool:
	if item == null or not inventory.has_item(item.item_id):
		return false
	if starting_equipment == null:
		starting_equipment = EquipmentLoadout.new()
	if not starting_equipment.set_item(item):
		return false
	recalculate_derived_stats()
	return true

## Removes an item from one slot. Pass an EquipmentDefinition.Slot value.
func unequip_slot(slot: int) -> bool:
	if starting_equipment == null or not starting_equipment.clear_slot(slot):
		return false
	recalculate_derived_stats()
	return true


## Experience is current progress toward the next level. Threshold scales by current level.
func experience_required_for_next_level() -> int:
	return maxi(1, player_level) * 100

func add_experience(amount: int) -> int:
	if amount <= 0:
		return 0
	experience += amount
	var levels_gained: int = 0
	while experience >= experience_required_for_next_level():
		experience -= experience_required_for_next_level()
		player_level += 1
		levels_gained += 1
	return levels_gained

func record_quest_event(event_type: StringName, target_id: StringName, amount: int = 1) -> int:
	var gained := QuestProgressService.record_event(self, event_type, target_id, amount)
	quest_event_recorded.emit(event_type, target_id, amount)
	return gained

func notify_quest_rewarded(quest_id: StringName) -> void:
	if not quest_id.is_empty():
		quest_rewarded.emit(quest_id)

func has_claimed_quest(quest_id: StringName) -> bool:
	return claimed_quest_ids.has(String(quest_id))

func mark_quest_claimed(quest_id: StringName) -> bool:
	var key: String = String(quest_id).strip_edges()
	if key.is_empty() or claimed_quest_ids.has(key):
		return false
	claimed_quest_ids.append(key)
	return true

func has_interacted_world_object(target_id: StringName) -> bool:
	return interacted_world_ids.has(String(target_id))

func mark_world_object_interacted(target_id: StringName) -> bool:
	var key: String = String(target_id).strip_edges()
	if key.is_empty() or interacted_world_ids.has(key):
		return false
	interacted_world_ids.append(key)
	return true

func get_combat_stats() -> Dictionary:
	return {
		"max_health": max_health,
		"health": health,
		"attack_power": attack_power,
		"defense": defense,
		"attack_range": attack_range,
		"move_speed": move_speed
	}

func get_equipped_item_names() -> PackedStringArray:
	var names := PackedStringArray()
	if starting_equipment == null:
		return names
	for item in starting_equipment.get_equipped_items():
		if item != null:
			names.append(item.display_name)
	return names

func _ensure_key_action(action_name: StringName, physical_keycode: Key) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	if InputMap.action_get_events(action_name).is_empty():
		var key_event := InputEventKey.new()
		key_event.physical_keycode = physical_keycode
		InputMap.action_add_event(action_name, key_event)

func _try_start_dodge(manual_direction: float) -> bool:
	if _dodge_cooldown_remaining > 0.0:
		return false

	var direction: float = manual_direction
	if is_zero_approx(direction) and is_instance_valid(_target):
		direction = _target.global_position.x - global_position.x
	if is_zero_approx(direction):
		direction = _facing_direction

	_dodge_direction = signf(direction)
	if is_zero_approx(_dodge_direction):
		_dodge_direction = 1.0
	_dodge_remaining = maxf(0.05, dodge_duration)
	_dodge_invulnerability_remaining = maxf(0.0, dodge_invulnerability_duration)
	_dodge_cooldown_remaining = maxf(0.1, dodge_cooldown_seconds)
	_request_pixel_action(&"dodge")
	return true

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
	_request_pixel_action(&"heavy_strike")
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

func get_defense_status() -> Dictionary:
	return {
		"dodging": _dodge_remaining > 0.0,
		"invulnerable": _dodge_invulnerability_remaining > 0.0,
		"dodge_cooldown": _dodge_cooldown_remaining,
		"guarding": _guard_active
	}

func receive_damage(raw_damage: int) -> int:
	if _is_defeated or _dodge_invulnerability_remaining > 0.0:
		return 0

	var guarding_now: bool = Input.is_action_pressed("elyndra_guard") and _dodge_remaining <= 0.0
	var damage: int
	if guarding_now:
		damage = CombatRules.calculate_guarded_damage(raw_damage, defense, guard_damage_reduction)
	else:
		damage = CombatRules.calculate_damage(raw_damage, defense)

	var applied: int = mini(health, damage)
	health -= applied
	if applied > 0:
		_hit_flash_remaining = 0.12
		modulate = Color(1.0, 0.48, 0.48)
		_request_pixel_action(&"hit")
	queue_redraw()
	if health <= 0:
		_is_defeated = true
		velocity = Vector2.ZERO
		_request_pixel_action(&"defeat")
		defeated.emit()
	return applied

func is_defeated() -> bool:
	return _is_defeated

func get_health_ratio() -> float:
	return float(health) / float(maxi(1, max_health))

func _draw() -> void:
	if _pixel_visual == null or not _pixel_visual.has_usable_visual():
		draw_rect(Rect2(Vector2(-9.0, -28.0), Vector2(18.0, 28.0)), Color(0.20, 0.22, 0.28))
		draw_rect(Rect2(Vector2(-7.0, -25.0), Vector2(14.0, 9.0)), Color(0.65, 0.62, 0.58))
	draw_rect(Rect2(Vector2(-13.0, -39.0), Vector2(26.0, 4.0)), Color(0.12, 0.08, 0.10))
	draw_rect(Rect2(Vector2(-13.0, -39.0), Vector2(26.0 * get_health_ratio(), 4.0)), Color(0.22, 0.72, 0.38))
