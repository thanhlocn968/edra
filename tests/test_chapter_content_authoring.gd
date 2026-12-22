extends SceneTree

const AuthoringValidator = preload("res://scripts/narrative/chapter_content_authoring_validator.gd")

func _initialize() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	var failures := 0
	var package := {
		"required_locales": ["vi", "en"],
		"localization": {
			"vi": {
				"chapter01.witness.role": "Nhân chứng",
				"chapter01.witness.motivation": "Giữ ký ức",
				"chapter01.witness.intro": "Ta đã thấy dấu tích.",
				"chapter01.witness.choice.listen": "Ta đang nghe.",
				"chapter01.quest.first_trace.summary": "Tìm dấu tích đầu tiên.",
				"chapter01.quest.first_trace.title": "Dấu tích đầu tiên",
				"chapter01.objective.trace.title": "Kiểm tra dấu tích",
				"chapter01.objective.trace.description": "Quan sát dấu tích trên đá."
			},
			"en": {
				"chapter01.witness.role": "Witness",
				"chapter01.witness.motivation": "Preserve memory",
				"chapter01.witness.intro": "I saw the trace.",
				"chapter01.witness.choice.listen": "I am listening.",
				"chapter01.quest.first_trace.summary": "Find the first trace.",
				"chapter01.quest.first_trace.title": "The First Trace",
				"chapter01.objective.trace.title": "Inspect the trace",
				"chapter01.objective.trace.description": "Examine the mark on the stone."
			}
		},
		"story_fact_ids": ["fact_erased_history"],
		"npcs": [{
			"npc_id": "npc_witness",
			"content_status": "PROPOSED",
			"role_key": "chapter01.witness.role",
			"motivation_key": "chapter01.witness.motivation",
			"appearance_ref": "ART_NPC_WITNESS",
			"known_fact_ids": ["fact_erased_history"],
			"relationship_hook_ids": ["hook_trust"],
			"quest_ids": [],
			"dialogue_nodes": [{
				"node_id": "witness_intro",
				"speaker_npc_id": "npc_witness",
				"text_key": "chapter01.witness.intro",
				"required_fact_ids": ["fact_erased_history"],
				"revealed_fact_ids": [],
				"choices": [{"choice_id": "listen", "text_key": "chapter01.witness.choice.listen"}]
			}]
		}],
		"quests": [{
			"quest_id": "quest_first_trace",
			"content_status": "PROPOSED",
			"quest_type": "main",
			"narrative_summary_key": "chapter01.quest.first_trace.summary",
			"display_name_key": "chapter01.quest.first_trace.title",
			"objectives": [{"objective_id": "inspect_trace", "title_key": "chapter01.objective.trace.title", "description_key": "chapter01.objective.trace.description"}],
			"giver_npc_id": "npc_witness",
			"turn_in_npc_id": "npc_witness"
		}],
		"world_events": [{
			"event_id": "event_witness_met",
			"content_status": "PROPOSED",
			"trigger_type": "interact",
			"target_type": "npc",
			"target_id": "npc_witness",
			"required_fact_ids": [],
			"revealed_fact_ids": ["fact_erased_history"]
		}]
	}
	var valid_errors := AuthoringValidator.validate_authoring_package(package)
	if not valid_errors.is_empty():
		print("Valid fixture errors: ", valid_errors)
	failures += _expect("Valid authoring package passes", valid_errors.is_empty(), true)

	var broken: Dictionary = package.duplicate(true)
	broken["npcs"][0]["appearance_ref"] = ""
	broken["npcs"][0]["dialogue_nodes"][0]["speaker_npc_id"] = "missing_speaker"
	broken["npcs"][0]["dialogue_nodes"][0]["text_key"] = ""
	broken["quests"][0]["giver_npc_id"] = "missing_giver"
	broken["quests"][0]["display_name_key"] = ""
	broken["quests"][0]["objectives"][0]["title_key"] = ""
	broken["world_events"][0]["revealed_fact_ids"] = ["unknown_fact"]
	var errors := AuthoringValidator.validate_authoring_package(broken)
	failures += _expect("Missing art reference is reported", _contains(errors, "appearance_ref"), true)
	failures += _expect("Unknown dialogue speaker is reported", _contains(errors, "speaker_npc_id"), true)
	failures += _expect("Missing localization key is reported", _contains(errors, "text_key"), true)
	failures += _expect("Missing quest NPC link is reported", _contains(errors, "giver_npc_id"), true)
	failures += _expect("Missing quest title localization is reported", _contains(errors, "display_name_key"), true)
	failures += _expect("Missing objective title localization is reported", _contains(errors, "title_key"), true)
	failures += _expect("Unknown revealed fact is reported", _contains(errors, "unknown ID"), true)

	var duplicate: Dictionary = package.duplicate(true)
	duplicate["world_events"].append(duplicate["world_events"][0].duplicate(true))
	failures += _expect("Duplicate world event IDs are reported", _contains(AuthoringValidator.validate_authoring_package(duplicate), "duplicate ID"), true)

	var knowledge_gap: Dictionary = package.duplicate(true)
	knowledge_gap["npcs"][0]["known_fact_ids"] = []
	failures += _expect("Dialogue cannot require facts unknown to its speaker", _contains(AuthoringValidator.validate_authoring_package(knowledge_gap), "unknown to speaker"), true)

	if failures == 0:
		print("Chapter 01 authoring package tests passed.")
	else:
		push_error("Chapter 01 authoring package tests failed: %d" % failures)
	quit(1 if failures > 0 else 0)

func _contains(errors: Array[String], fragment: String) -> bool:
	for error in errors:
		if error.contains(fragment):
			return true
	return false

func _expect(label: String, actual: Variant, expected: Variant) -> int:
	if actual != expected:
		push_error("%s: expected %s, got %s" % [label, str(expected), str(actual)])
		return 1
	return 0
