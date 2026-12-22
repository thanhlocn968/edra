extends Resource
class_name QuestDefinition

## Data-only reward record. Quest narrative and objective tracking are authored separately.
@export var quest_id: StringName
@export var display_name: String = ""
@export_multiline var description: String = ""
@export var reward_item_id: StringName
@export_range(0, 999, 1) var reward_item_quantity: int = 0
@export_range(0, 1000000, 1) var experience_reward: int = 0
