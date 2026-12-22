extends Resource
class_name ItemDefinition

## Stable, data-driven item identity shared by loot, inventory and rewards.
enum Category { MATERIAL, CONSUMABLE, QUEST, EQUIPMENT }

@export var item_id: StringName
@export var display_name: String = ""
@export_multiline var description: String = ""
@export var category: Category = Category.MATERIAL
@export_range(1, 999, 1) var max_stack: int = 99
@export var sell_value: int = 0
