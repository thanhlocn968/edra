extends "res://scripts/world/quest_giver.gd"
class_name PilgrimNPC

## Chapter 01 Pilgrim presentation adapter.
## Dialogue, quest state and persistence remain owned by the shared QuestGiver systems.

@onready var _pilgrim_visual: PixelCharacterVisual = get_node_or_null("PixelCharacterVisual") as PixelCharacterVisual

func _ready() -> void:
	super._ready()
	conversation_started.connect(_on_pilgrim_conversation_started)

func _on_pilgrim_conversation_started(player: Node, _npc_id: StringName) -> void:
	if _pilgrim_visual == null:
		return
	if player is Node2D:
		_pilgrim_visual.set_facing_direction(signf((player as Node2D).global_position.x - global_position.x))
	_pilgrim_visual.set_loop_state(&"dialogue")
	_pilgrim_visual.request_action(&"examine")

## Called by a future authored story beat when the Pilgrim physically presents the recovered record.
## It changes presentation only; it does not grant an item, reveal a fact or alter quest state.
func present_record_to(player: Node) -> bool:
	if _pilgrim_visual == null:
		return false
	if player is Node2D:
		_pilgrim_visual.set_facing_direction(signf((player as Node2D).global_position.x - global_position.x))
	_pilgrim_visual.set_loop_state(&"dialogue")
	return _pilgrim_visual.request_action(&"present_record")
