extends Node2D
class_name PixelCharacterVisual

## Optional presentation-only adapter. CharacterBody2D remains the gameplay authority.
## A missing SpriteFrames resource or idle animation leaves the controller greybox visible.

const STATE_PRIORITY := {
	&"idle": 10,
	&"walk": 20,
	&"guard": 60,
	&"cane_attack": 70,
	&"heavy_strike": 70,
	&"dodge": 80,
	&"hit": 90,
	&"defeat": 100,
	&"attack_windup": 65,
	&"attack": 70,
	&"greet": 50,
	&"point": 50,
	&"examine": 50,
	&"present_record": 50,
	&"dialogue": 45
}

@export var sprite_frames: SpriteFrames
@export var frame_offset: Vector2 = Vector2(-32.0, -60.0)

var _sprite: AnimatedSprite2D
var _current_state: StringName = &"idle"
var _locomotion_state: StringName = &"idle"
var _action_locked: bool = false

func _ready() -> void:
	if sprite_frames == null:
		return
	_sprite = AnimatedSprite2D.new()
	_sprite.name = "AnimatedSprite2D"
	_sprite.sprite_frames = sprite_frames
	_sprite.centered = false
	_sprite.offset = frame_offset
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sprite.visible = false
	_sprite.animation_finished.connect(_on_animation_finished)
	add_child(_sprite)
	_refresh_visual()

func has_usable_visual() -> bool:
	return _sprite != null and sprite_frames != null and sprite_frames.has_animation("idle")

func get_current_state() -> StringName:
	return _current_state

func set_facing_direction(direction: float) -> void:
	if _sprite != null and not is_zero_approx(direction):
		_sprite.flip_h = direction < 0.0

func set_locomotion_state(is_moving: bool, guarding: bool = false) -> void:
	var state: StringName = &"guard" if guarding else (&"walk" if is_moving else &"idle")
	set_locomotion_animation(state)

func set_locomotion_animation(state: StringName) -> void:
	if not _is_loop_state(state) or not _has_animation(state):
		return
	_locomotion_state = state
	if _action_locked:
		return
	_play_state(_locomotion_state)

func request_action(state: StringName) -> bool:
	if not STATE_PRIORITY.has(state) or _is_loop_state(state):
		return false
	if not _has_animation(state):
		return false
	if _action_locked and _priority(state) < _priority(_current_state):
		return false
	_action_locked = true
	_play_state(state)
	return true

func _play_state(state: StringName) -> void:
	if not _has_animation(state):
		_refresh_visual()
		return
	_current_state = state
	_sprite.visible = true
	if _sprite.animation != String(state) or not _sprite.is_playing():
		_sprite.play(String(state))

func _on_animation_finished() -> void:
	if not _action_locked:
		return
	_action_locked = false
	_play_state(_locomotion_state)

func _has_animation(state: StringName) -> bool:
	return _sprite != null and sprite_frames != null and sprite_frames.has_animation(String(state))

func _refresh_visual() -> void:
	if _sprite == null:
		return
	_sprite.visible = has_usable_visual()
	if _sprite.visible:
		_play_state(&"idle")

func _is_loop_state(state: StringName) -> bool:
	return state == &"idle" or state == &"walk" or state == &"guard" or state == &"stalk" or state == &"approach" or state == &"dialogue"

func _priority(state: StringName) -> int:
	return int(STATE_PRIORITY.get(state, 0))

static func priority_for_state(state: StringName) -> int:
	return int(STATE_PRIORITY.get(state, 0))
