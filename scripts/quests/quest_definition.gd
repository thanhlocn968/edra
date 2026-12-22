extends Resource
class_name QuestDefinition

## Data-driven quest definition. Objectives and dialogue branches are independently authored.
@export var quest_id: StringName
@export var display_name: String = ""
@export_multiline var description: String = ""
@export var objectives: Array[QuestObjectiveDefinition] = []
@export var dialogue_nodes: Array[QuestDialogueNodeDefinition] = []
## A quest is unlocked only after every prerequisite reward has been claimed.
@export var prerequisite_quest_ids: Array[StringName] = []
@export var reward_item_id: StringName
@export_range(0, 999, 1) var reward_item_quantity: int = 0
@export_range(0, 1000000, 1) var experience_reward: int = 0
