extends Resource
class_name QuestCatalog

@export var quests: Array[QuestDefinition] = []

func get_quests() -> Array[QuestDefinition]:
	var result: Array[QuestDefinition] = []
	var seen: Dictionary = {}
	for quest in quests:
		if quest == null or quest.quest_id.is_empty() or seen.has(String(quest.quest_id)):
			continue
		seen[String(quest.quest_id)] = true
		result.append(quest)
	return result

func get_quest(quest_id: StringName) -> QuestDefinition:
	for quest in get_quests():
		if quest.quest_id == quest_id:
			return quest
	return null
