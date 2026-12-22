extends Area2D
class_name QuestGiver

signal conversation_started(player: Node, npc_id: StringName)

@export var npc_id: StringName = &"wasteland_scout_prototype"
@export var npc_name: String = "Wasteland Scout (Prototype)"
@export_multiline var greeting: String = "The Ashen Wastes are not kind to the unprepared."
@export_multiline var active_quest_line: String = "You have unfinished work. Return when the task is complete."
@export_multiline var completed_quest_line: String = "You have done what was asked. Take your reward."
@export var quest: QuestDefinition
@export var quest_catalog: QuestCatalog
## Optional branching conversation shown before an available quest can be accepted.
@export var pre_acceptance_dialogue: Array[QuestDialogueNodeDefinition] = []
@export_range(24.0, 160.0, 4.0) var interaction_radius: float = 72.0

@onready var _pixel_visual: PixelCharacterVisual = get_node_or_null("PixelCharacterVisual") as PixelCharacterVisual

func get_quests() -> Array[QuestDefinition]:
	if quest_catalog != null:
		var catalog_quests := quest_catalog.get_quests()
		if not catalog_quests.is_empty():
			return catalog_quests
	return [quest] if quest != null else []

func _ready() -> void:
	add_to_group("quest_givers")
	collision_layer = 0
	collision_mask = 1
	monitoring = true
	queue_redraw()
	conversation_started.connect(_on_conversation_started)

func _on_conversation_started(player: Node, _conversation_npc_id: StringName) -> void:
	if _pixel_visual == null:
		return
	if player is Node2D:
		_pixel_visual.set_facing_direction(signf((player as Node2D).global_position.x - global_position.x))
	_pixel_visual.request_action(&"greet")

func _draw() -> void:
	# Temporary readable silhouette; final NPC pixel art is supplied by the art pipeline.
	draw_rect(Rect2(Vector2(-10.0, -28.0), Vector2(20.0, 28.0)), Color(0.20, 0.18, 0.20))
	draw_rect(Rect2(Vector2(-8.0, -25.0), Vector2(16.0, 8.0)), Color(0.52, 0.43, 0.34))
	draw_circle(Vector2(0.0, -36.0), 8.0, Color(0.66, 0.56, 0.45))
	draw_rect(Rect2(Vector2(-12.0, -30.0), Vector2(24.0, 5.0)), Color(0.12, 0.10, 0.12))
	draw_rect(Rect2(Vector2(-2.0, -19.0), Vector2(4.0, 18.0)), Color(0.56, 0.43, 0.28))
