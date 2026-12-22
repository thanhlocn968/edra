extends RefCounted
class_name ChapterContentAuthoringValidator

## Validates authoring metadata and narrative continuity without approving canon.
const CONTENT_STATUSES := ["PROPOSED", "APPROVED"]
const EVENT_TRIGGERS := ["interact", "quest_completed", "world_flag_set", "defeat_enemy", "collect_item"]

static func validate_authoring_package(manifest: Dictionary) -> Array[String]:
	var errors: Array[String] = []
	for collection in ["npcs", "quests", "world_events", "story_fact_ids"]:
		if not manifest.get(collection, []) is Array:
			errors.append("%s must be an array" % collection)
			return errors

	var npc_ids: Dictionary = {}
	var quest_ids: Dictionary = {}
	var fact_ids: Dictionary = {}
	var event_ids: Dictionary = {}
	var npc_knowledge: Dictionary = {}
	var localization_value: Variant = manifest.get("localization", {})
	var localization: Dictionary = localization_value if localization_value is Dictionary else {}
	if not localization_value is Dictionary:
		errors.append("localization must be an object")
	var required_locales_value: Variant = manifest.get("required_locales", ["vi", "en"])
	var required_locales: Array = required_locales_value if required_locales_value is Array else ["vi", "en"]
	if not required_locales_value is Array:
		errors.append("required_locales must be an array")
	for locale in required_locales:
		if not localization.get(str(locale), {}) is Dictionary:
			errors.append("localization is missing locale catalog %s" % str(locale))
	var world_target_ids := _object_registry(manifest.get("world_targets", []), "target_id")
	var enemy_target_ids := _string_registry(manifest.get("enemy_targets", []))
	var item_target_ids := _string_registry(manifest.get("item_targets", []))
	for fact_id in manifest.get("story_fact_ids", []):
		_register_id(fact_ids, str(fact_id), "story_fact_ids", errors)
	for npc in manifest.get("npcs", []):
		if not npc is Dictionary:
			errors.append("npcs contains a non-object entry")
			continue
		var npc_id := str(npc.get("npc_id", ""))
		_register_id(npc_ids, npc_id, "npcs", errors)
		npc_knowledge[npc_id] = _string_registry(npc.get("known_fact_ids", []))
	for quest in manifest.get("quests", []):
		if not quest is Dictionary:
			errors.append("quests contains a non-object entry")
			continue
		_register_id(quest_ids, str(quest.get("quest_id", "")), "quests", errors)

	for npc in manifest.get("npcs", []):
		if not npc is Dictionary:
			continue
		var npc_id := str(npc.get("npc_id", ""))
		_validate_status(npc, "NPC %s" % npc_id, errors)
		for field in ["role_key", "motivation_key", "appearance_ref"]:
			if str(npc.get(field, "")).is_empty():
				errors.append("NPC %s is missing %s" % [npc_id, field])
			elif field != "appearance_ref":
				_validate_localization_key(str(npc.get(field, "")), "NPC %s %s" % [npc_id, field], localization, required_locales, errors)
		_validate_string_id_list(npc.get("known_fact_ids", []), "NPC %s known_fact_ids" % npc_id, fact_ids, errors)
		_validate_string_id_list(npc.get("relationship_hook_ids", []), "NPC %s relationship_hook_ids" % npc_id, {}, errors, false)
		_validate_dialogue(npc.get("dialogue_nodes", []), "NPC %s" % npc_id, npc_id, npc_ids, fact_ids, npc_knowledge, localization, required_locales, errors)

	for quest in manifest.get("quests", []):
		if not quest is Dictionary:
			continue
		var quest_id := str(quest.get("quest_id", ""))
		_validate_status(quest, "Quest %s" % quest_id, errors)
		if not ["main", "side"].has(str(quest.get("quest_type", ""))):
			errors.append("Quest %s quest_type must be main or side" % quest_id)
		if str(quest.get("display_name_key", "")).is_empty():
			errors.append("Quest %s is missing display_name_key" % quest_id)
		else:
			_validate_localization_key(str(quest.get("display_name_key", "")), "Quest %s display_name_key" % quest_id, localization, required_locales, errors)
		if str(quest.get("narrative_summary_key", "")).is_empty():
			errors.append("Quest %s is missing narrative_summary_key" % quest_id)
		else:
			_validate_localization_key(str(quest.get("narrative_summary_key", "")), "Quest %s narrative_summary_key" % quest_id, localization, required_locales, errors)
		for field in ["giver_npc_id", "turn_in_npc_id"]:
			var npc_ref := str(quest.get(field, ""))
			if not npc_ref.is_empty() and not npc_ids.has(npc_ref):
				errors.append("Quest %s references missing %s %s" % [quest_id, field, npc_ref])
		_validate_dialogue(quest.get("dialogue_nodes", []), "Quest %s" % quest_id, "", npc_ids, fact_ids, npc_knowledge, localization, required_locales, errors)
		for objective in quest.get("objectives", []):
			if not objective is Dictionary:
				continue
			for field in ["title_key", "description_key"]:
				if str(objective.get(field, "")).is_empty():
					errors.append("Quest %s objective %s is missing %s" % [quest_id, str(objective.get("objective_id", "")), field])
				else:
					_validate_localization_key(str(objective.get(field, "")), "Quest %s objective %s %s" % [quest_id, str(objective.get("objective_id", "")), field], localization, required_locales, errors)

	for event in manifest.get("world_events", []):
		if not event is Dictionary:
			errors.append("world_events contains a non-object entry")
			continue
		var event_id := str(event.get("event_id", ""))
		_register_id(event_ids, event_id, "world_events", errors)
		_validate_status(event, "World event %s" % event_id, errors)
		if not EVENT_TRIGGERS.has(str(event.get("trigger_type", ""))):
			errors.append("World event %s has unsupported trigger_type" % event_id)
		var target_type := str(event.get("target_type", ""))
		var target_id := str(event.get("target_id", ""))
		match target_type:
			"npc":
				if not npc_ids.has(target_id):
					errors.append("World event %s references missing NPC target %s" % [event_id, target_id])
			"quest":
				if not quest_ids.has(target_id):
					errors.append("World event %s references missing quest target %s" % [event_id, target_id])
			"world_target":
				if not world_target_ids.has(target_id):
					errors.append("World event %s references missing world target %s" % [event_id, target_id])
			"enemy":
				if not enemy_target_ids.has(target_id):
					errors.append("World event %s references missing enemy target %s" % [event_id, target_id])
			"item":
				if not item_target_ids.has(target_id):
					errors.append("World event %s references missing item target %s" % [event_id, target_id])
			_:
				errors.append("World event %s has unsupported target_type" % event_id)
		_validate_string_id_list(event.get("required_fact_ids", []), "World event %s required_fact_ids" % event_id, fact_ids, errors)
		_validate_string_id_list(event.get("revealed_fact_ids", []), "World event %s revealed_fact_ids" % event_id, fact_ids, errors)

	return errors

static func _validate_dialogue(nodes: Array, owner: String, default_speaker: String, npc_ids: Dictionary, fact_ids: Dictionary, npc_knowledge: Dictionary, localization: Dictionary, required_locales: Array, errors: Array[String]) -> void:
	var node_ids: Dictionary = {}
	for node in nodes:
		if not node is Dictionary:
			continue
		var node_id := str(node.get("node_id", ""))
		_register_id(node_ids, node_id, "%s dialogue nodes" % owner, errors)
		var speaker_id := str(node.get("speaker_npc_id", default_speaker))
		if speaker_id.is_empty() or not npc_ids.has(speaker_id):
			errors.append("%s dialogue node %s has missing or unknown speaker_npc_id %s" % [owner, node_id, speaker_id])
		if str(node.get("text_key", "")).is_empty():
			errors.append("%s dialogue node %s is missing text_key" % [owner, node_id])
		else:
			_validate_localization_key(str(node.get("text_key", "")), "%s dialogue node %s" % [owner, node_id], localization, required_locales, errors)
		var required_facts: Array = node.get("required_fact_ids", [])
		_validate_string_id_list(required_facts, "%s node %s required_fact_ids" % [owner, node_id], fact_ids, errors)
		_validate_string_id_list(node.get("revealed_fact_ids", []), "%s node %s revealed_fact_ids" % [owner, node_id], fact_ids, errors)
		var speaker_facts: Dictionary = npc_knowledge.get(speaker_id, {})
		for fact_id in required_facts:
			if not speaker_facts.has(str(fact_id)):
				errors.append("%s dialogue node %s requires fact %s unknown to speaker %s" % [owner, node_id, fact_id, speaker_id])
		var choice_ids: Dictionary = {}
		for choice in node.get("choices", []):
			if not choice is Dictionary:
				continue
			var choice_id := str(choice.get("choice_id", ""))
			_register_id(choice_ids, choice_id, "%s dialogue node %s choices" % [owner, node_id], errors)
			if str(choice.get("text_key", "")).is_empty():
				errors.append("%s dialogue node %s has a choice missing text_key" % [owner, node_id])
			else:
				_validate_localization_key(str(choice.get("text_key", "")), "%s dialogue choice %s" % [owner, choice_id], localization, required_locales, errors)

static func _validate_localization_key(key: String, owner: String, localization: Dictionary, required_locales: Array, errors: Array[String]) -> void:
	for locale_value in required_locales:
		var locale := str(locale_value)
		var catalog_value: Variant = localization.get(locale, {})
		var catalog: Dictionary = catalog_value if catalog_value is Dictionary else {}
		if not catalog_value is Dictionary or not catalog.has(key) or str(catalog.get(key, "")).strip_edges().is_empty():
			errors.append("%s references missing localization key %s for locale %s" % [owner, key, locale])

static func _validate_status(entry: Dictionary, label: String, errors: Array[String]) -> void:
	if not CONTENT_STATUSES.has(str(entry.get("content_status", ""))):
		errors.append("%s content_status must be PROPOSED or APPROVED" % label)

static func _register_id(registry: Dictionary, identifier: String, label: String, errors: Array[String]) -> void:
	if identifier.is_empty() or registry.has(identifier):
		errors.append("%s has an empty or duplicate ID: %s" % [label, identifier])
	registry[identifier] = true

static func _string_registry(values: Array) -> Dictionary:
	var registry: Dictionary = {}
	for value in values:
		registry[str(value)] = true
	return registry

static func _object_registry(values: Array, id_key: String) -> Dictionary:
	var registry: Dictionary = {}
	for value in values:
		if value is Dictionary:
			registry[str(value.get(id_key, ""))] = true
	return registry

static func _validate_string_id_list(values: Variant, label: String, registry: Dictionary, errors: Array[String], check_registry: bool = true) -> void:
	if not values is Array:
		errors.append("%s must be an array" % label)
		return
	var seen: Dictionary = {}
	for value in values:
		var identifier := str(value)
		if identifier.is_empty() or seen.has(identifier):
			errors.append("%s has an empty or duplicate ID: %s" % [label, identifier])
		seen[identifier] = true
		if check_registry and not registry.has(identifier):
			errors.append("%s references unknown ID %s" % [label, identifier])
