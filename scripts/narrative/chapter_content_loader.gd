extends RefCounted
class_name ChapterContentLoader

## Converts the validated JSON authoring manifest into the existing runtime Resources.
## It does not create scenes, spawn NPCs, or approve narrative canon.

const Validator = preload("res://scripts/narrative/chapter_content_validator.gd")

static func build_quest_catalog(manifest: Dictionary) -> QuestCatalog:
	if not Validator.validate_manifest(manifest).is_empty():
		return null
	var catalog := QuestCatalog.new()
	for raw_quest in manifest.get("quests", []):
		var quest := QuestDefinition.new()
		quest.quest_id = StringName(str(raw_quest.get("quest_id", "")))
		quest.display_name = str(raw_quest.get("display_name", ""))
		quest.description = str(raw_quest.get("description", ""))
		quest.prerequisite_quest_ids.clear()
		for prerequisite in raw_quest.get("prerequisite_quest_ids", []):
			quest.prerequisite_quest_ids.append(StringName(str(prerequisite)))
		quest.reward_item_id = StringName(str(raw_quest.get("reward_item_id", "")))
		quest.reward_item_quantity = int(raw_quest.get("reward_item_quantity", 0))
		quest.experience_reward = int(raw_quest.get("experience_reward", 0))
		for raw_objective in raw_quest.get("objectives", []):
			var objective := QuestObjectiveDefinition.new()
			objective.objective_id = StringName(str(raw_objective.get("objective_id", "")))
			objective.event_type = StringName(str(raw_objective.get("event_type", "")))
			objective.target_id = StringName(str(raw_objective.get("target_id", "")))
			objective.title = str(raw_objective.get("title", ""))
			objective.description = str(raw_objective.get("description", ""))
			objective.required_count = int(raw_objective.get("required_count", 1))
			quest.objectives.append(objective)
		quest.dialogue_nodes = _build_dialogue_nodes(raw_quest.get("dialogue_nodes", []))
		catalog.quests.append(quest)
	return catalog

static func build_npc_dialogue(npc_entry: Dictionary) -> Array[QuestDialogueNodeDefinition]:
	return _build_dialogue_nodes(npc_entry.get("dialogue_nodes", []))

static func _build_dialogue_nodes(raw_nodes: Array) -> Array[QuestDialogueNodeDefinition]:
	var nodes: Array[QuestDialogueNodeDefinition] = []
	for raw_node in raw_nodes:
		if not raw_node is Dictionary:
			continue
		var node := QuestDialogueNodeDefinition.new()
		node.node_id = StringName(str(raw_node.get("node_id", "")))
		node.speaker_text = str(raw_node.get("speaker_text", ""))
		for raw_choice in raw_node.get("choices", []):
			if not raw_choice is Dictionary:
				continue
			var choice := QuestDialogueChoiceDefinition.new()
			choice.choice_id = StringName(str(raw_choice.get("choice_id", "")))
			choice.display_text = str(raw_choice.get("display_text", ""))
			choice.next_node_id = StringName(str(raw_choice.get("next_node_id", "")))
			choice.consequence_flags = _dictionary_copy(raw_choice.get("consequence_flags", {}))
			choice.relationship_changes = _dictionary_copy(raw_choice.get("relationship_changes", {}))
			choice.faction_influence_changes = _dictionary_copy(raw_choice.get("faction_influence_changes", {}))
			choice.world_state_changes = _dictionary_copy(raw_choice.get("world_state_changes", {}))
			node.choices.append(choice)
		nodes.append(node)
	return nodes

static func _dictionary_copy(value: Variant) -> Dictionary:
	return value.duplicate(true) if value is Dictionary else {}
