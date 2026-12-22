extends Resource
class_name QuestDialogueNodeDefinition

@export var node_id: StringName
@export_multiline var speaker_text: String = ""
@export var required_fact_ids: Array[StringName] = []
@export var revealed_fact_ids: Array[StringName] = []
@export var choices: Array[QuestDialogueChoiceDefinition] = []

## Empty choices are allowed for terminal dialogue nodes.
func is_valid() -> bool:
	if node_id.is_empty() or speaker_text.strip_edges().is_empty():
		return false
	var seen: Dictionary = {}
	for choice in choices:
		if choice == null or not choice.is_valid() or seen.has(String(choice.choice_id)):
			return false
		seen[String(choice.choice_id)] = true
	return true
