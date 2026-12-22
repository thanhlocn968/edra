extends SceneTree

const Validator = preload("res://scripts/narrative/chapter_content_validator.gd")
const ContentLoader = preload("res://scripts/narrative/chapter_content_loader.gd")

func _initialize() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	var failures := 0
	var manifest := {
		"schema_version": 1,
		"npcs": [
			{"npc_id": "scout", "quest_ids": ["quest_a"], "dialogue_nodes": [
				{"node_id": "intro", "choices": [{"choice_id": "ask", "next_node_id": "end", "relationship_changes": {"scout": 1}, "faction_influence_changes": {"faction_a": 1}, "world_state_changes": {"flag_a": true}}]},
				{"node_id": "end", "choices": []}
			]}
		],
		"quests": [
			{"quest_id": "quest_a", "prerequisite_quest_ids": [], "objectives": [
				{"objective_id": "meet_scout", "event_type": "interact", "target_id": "scout"}
			], "dialogue_nodes": []},
			{"quest_id": "quest_b", "prerequisite_quest_ids": ["quest_a"], "objectives": [
				{"objective_id": "inspect_marker", "event_type": "interact", "target_id": "marker"}
			], "dialogue_nodes": []}
		],
		"world_targets": [{"target_id": "marker", "required_world_flag_ids": ["flag_a"], "world_state_change_flag_ids": []}],
		"enemy_targets": ["ash_husk"],
		"item_targets": ["ash_shard"],
		"faction_ids": ["faction_a"],
		"world_flag_ids": ["flag_a"]
	}
	failures += _expect("Valid content graph has no errors", Validator.validate_manifest(manifest).is_empty(), true)

	var broken: Dictionary = manifest.duplicate(true)
	broken["quests"][1]["prerequisite_quest_ids"] = ["quest_a", "missing_quest"]
	broken["quests"][1]["objectives"][0]["target_id"] = "missing_marker"
	broken["npcs"][0]["dialogue_nodes"][0]["choices"][0]["next_node_id"] = "missing_node"
	broken["npcs"][0]["dialogue_nodes"][0]["choices"][0]["faction_influence_changes"] = {"unknown_faction": 1}
	broken["world_targets"][0]["required_world_flag_ids"] = ["unknown_flag"]
	var broken_errors := Validator.validate_manifest(broken)
	failures += _expect("Missing references are detected", _contains_error(broken_errors, "missing prerequisite"), true)
	failures += _expect("Missing objective targets are detected", _contains_error(broken_errors, "missing interact target"), true)
	failures += _expect("Broken dialogue destinations are detected", _contains_error(broken_errors, "missing node"), true)
	failures += _expect("Unknown faction references are detected", _contains_error(broken_errors, "missing faction"), true)
	failures += _expect("Unknown world flags are detected", _contains_error(broken_errors, "unknown world flag"), true)

	var cyclic: Dictionary = manifest.duplicate(true)
	cyclic["quests"][0]["prerequisite_quest_ids"] = ["quest_b"]
	failures += _expect("Prerequisite cycles are detected", _contains_error(Validator.validate_manifest(cyclic), "prerequisite cycle"), true)

	var duplicate: Dictionary = manifest.duplicate(true)
	duplicate["npcs"].append({"npc_id": "scout", "quest_ids": [], "dialogue_nodes": []})
	failures += _expect("Duplicate stable IDs are detected", _contains_error(Validator.validate_manifest(duplicate), "duplicate npc_id"), true)


	var catalog := ContentLoader.build_quest_catalog(manifest)
	failures += _expect("Validated manifest builds runtime quest catalog", catalog is QuestCatalog, true)
	if catalog is QuestCatalog:
		failures += _expect("Runtime catalog contains both quests", catalog.quests.size(), 2)
		failures += _expect("Runtime quest ID remains stable", String(catalog.quests[0].quest_id), "quest_a")
		failures += _expect("Runtime objective target remains stable", String(catalog.quests[0].objectives[0].target_id), "scout")
	var npc_dialogue := ContentLoader.build_npc_dialogue(manifest["npcs"][0])
	failures += _expect("NPC dialogue converts to typed runtime resources", npc_dialogue.size(), 2)
	if npc_dialogue.size() == 2:
		failures += _expect("NPC dialogue choice maps relationship delta", npc_dialogue[0].choices[0].relationship_changes.get("scout", 0), 1)
		failures += _expect("NPC dialogue choice maps faction delta", npc_dialogue[0].choices[0].faction_influence_changes.get("faction_a", 0), 1)
		failures += _expect("NPC dialogue choice maps world-state flag", npc_dialogue[0].choices[0].world_state_changes.get("flag_a", false), true)
	failures += _expect("Invalid manifest is rejected by runtime loader", ContentLoader.build_quest_catalog(broken) == null, true)

	var template: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/chapter_01/content_manifest.json"))
	failures += _expect("Chapter 01 authoring manifest parses", template is Dictionary, true)
	if template is Dictionary:
		failures += _expect("Empty Chapter 01 template is valid before content authoring", Validator.validate_manifest(template).is_empty(), true)

	if failures == 0:
		print("Chapter content validation tests passed.")
	else:
		push_error("Chapter content validation tests failed: %d" % failures)
	quit(1 if failures > 0 else 0)

func _contains_error(errors: Array[String], fragment: String) -> bool:
	for error in errors:
		if error.contains(fragment):
			return true
	return false

func _expect(label: String, actual: Variant, expected: Variant) -> int:
	if actual != expected:
		push_error("%s: expected %s, got %s" % [label, str(expected), str(actual)])
		return 1
	return 0
