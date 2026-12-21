extends Resource
class_name CombatSkillDefinition

## Reusable balance data for an active combat skill.
@export var skill_id: StringName = &""
@export var display_name: String = "Unnamed Skill"
@export_range(0.1, 120.0, 0.1) var cooldown_seconds: float = 5.0
@export_range(1.0, 5.0, 0.1) var damage_multiplier: float = 2.0
@export_range(0.0, 200.0, 1.0) var range_bonus: float = 8.0
