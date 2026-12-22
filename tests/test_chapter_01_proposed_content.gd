extends SceneTree

const RuntimeValidator = preload("res://scripts/narrative/chapter_content_validator.gd")
const AuthoringValidator = preload("res://scripts/narrative/chapter_content_authoring_validator.gd")
const ContentLoader = preload("res://scripts/narrative/chapter_content_loader.gd")

func _initialize() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	var failures := 0
	var path := "res://data/chapter_01/proposals/ashes_that_remember_proposal.json"
	var file := FileAccess.open(path, FileAccess.READ)
	failures += _expect("Proposal JSON file opens", file != null, true)
	if file == null:
		quit(1)
		return

	var parsed: Variant = JSON.parse_string(file.get_as_text())
	failures += _expect("Proposal JSON parses to an object", parsed is Dictionary, true)
	if not parsed is Dictionary:
		quit(1)
		return

	var proposal: Dictionary = parsed
	failures += _expect("Proposal remains explicitly non-runtime", proposal.get("content_status", "") == "PROPOSED_NOT_RUNTIME", true)
	failures += _expect("Every authored NPC remains proposed", _all_status(proposal.get("npcs", [])), true)
	failures += _expect("Every authored quest remains proposed", _all_status(proposal.get("quests", [])), true)
	failures += _expect("Every authored world event remains proposed", _all_status(proposal.get("world_events", [])), true)
	failures += _expect("Chapter proposal contains five authored world events", proposal.get("world_events", []).size(), 5)
	failures += _expect("Runtime manifest references and quest graph validate", RuntimeValidator.validate_manifest(proposal).is_empty(), true)
	failures += _expect("Authoring metadata and knowledge continuity validate", AuthoringValidator.validate_authoring_package(proposal).is_empty(), true)

	var catalog_vi := ContentLoader.build_quest_catalog(proposal, "vi")
	var catalog_en := ContentLoader.build_quest_catalog(proposal, "en")
	failures += _expect("Vietnamese quest catalog builds", catalog_vi != null and catalog_vi.get_quests().size(), 5)
	failures += _expect("English quest catalog builds", catalog_en != null and catalog_en.get_quests().size(), 5)
	if catalog_vi != null and catalog_en != null:
		var vi_first := catalog_vi.get_quest(&"ch01_ashes_that_remember")
		var en_first := catalog_en.get_quest(&"ch01_ashes_that_remember")
		failures += _expect("Vietnamese quest title resolves", vi_first.display_name, "Tro Tàn Còn Ghi Nhớ")
		failures += _expect("English quest title resolves", en_first.display_name, "Ashes That Remember")
		failures += _expect("Vietnamese quest summary resolves", vi_first.description, "Khảo sát cột mốc hư hại và ghi nhận những gì Kael có thể xác minh.")
		failures += _expect("Vietnamese objective title resolves", vi_first.objectives[0].title, "Khảo sát cột mốc hư hại")
		failures += _expect("English objective description resolves", en_first.objectives[0].description, "Look closely at the broken inscription.")

	var quest_ids: Array[String] = []
	for quest in proposal.get("quests", []):
		quest_ids.append(str(quest.get("quest_id", "")))
	failures += _expect("Chapter proposal contains five main quests", quest_ids.size() == 5, true)
	failures += _expect("Final decision has three distinct outcomes", _decision_count(proposal) == 3, true)

	var scout := _find_npc(proposal, "ch01.scout")
	var scout_dialogue_vi := ContentLoader.build_npc_dialogue(scout, proposal.get("localization", {}), "vi")
	failures += _expect("Vietnamese Scout dialogue builds as typed resources", scout_dialogue_vi.size(), 5)
	if not scout_dialogue_vi.is_empty():
		failures += _expect("Scout first contact reveals Ashen Husk fact", scout_dialogue_vi[0].revealed_fact_ids.has(&"fact_ashen_husk_hunts_near_marker"), true)
	if not scout_dialogue_vi.is_empty():
		failures += _expect("Vietnamese speaker line resolves from localization key", scout_dialogue_vi[0].speaker_text, "Dừng lại. Tro bụi mang âm thanh đi xa hơn ngươi tưởng.")
		failures += _expect("Vietnamese choice label resolves from localization key", scout_dialogue_vi[0].choices[0].display_text, "Ta tự lo được.")

	var scout_dialogue_en := ContentLoader.build_npc_dialogue(scout, proposal.get("localization", {}), "en")
	if not scout_dialogue_en.is_empty():
		failures += _expect("English speaker line resolves from localization key", scout_dialogue_en[0].speaker_text, "Stop there. Ash carries sound farther than you think.")

	var preview_catalog := ContentLoader.build_quest_catalog(proposal, "en")
	var voice_quest := preview_catalog.get_quest(&"ch01_voice_beneath_cinders") if preview_catalog != null else null
	failures += _expect("Post-hunt quest dialogue loads", voice_quest != null and voice_quest.dialogue_nodes.size(), 1)
	if voice_quest != null and not voice_quest.dialogue_nodes.is_empty():
		failures += _expect("Post-hunt dialogue requires enemy-defeated story fact", voice_quest.dialogue_nodes[0].required_fact_ids.has(&"fact_husk_threat_ended"), true)
		failures += _expect("Post-hunt Scout line resolves in English", voice_quest.dialogue_nodes[0].speaker_text, "You came back. Out here, that already counts for something.")

	var pilgrim := _find_npc(proposal, "ch01.pilgrim")
	var pilgrim_dialogue := ContentLoader.build_npc_dialogue(pilgrim, proposal.get("localization", {}), "vi")
	var decision := _find_dialogue_node(pilgrim_dialogue, "witness_burden_decision")
	failures += _expect("Pilgrim decision node loads", decision != null, true)
	if decision != null:
		failures += _expect("Pilgrim decision requires memory fragment fact", decision.required_fact_ids.has(&"fact_fragment_is_memory_bearing"), true)
	var pilgrim_first := pilgrim_dialogue[0] if not pilgrim_dialogue.is_empty() else null
	failures += _expect("Pilgrim first contact requires missing inscription fact", pilgrim_first != null and pilgrim_first.required_fact_ids.has(&"fact_inscription_name_is_missing"), true)
	if decision != null and decision.choices.size() == 3:
		failures += _expect("Localized choice preserves relationship consequence", decision.choices[0].relationship_changes.get("ch01.pilgrim", 0), 8)
		failures += _expect("Localized choice preserves world disposition", decision.choices[0].world_state_changes.get("ch01.fragment.disposition", ""), "disclosed")

	var missing_objective_translation: Dictionary = proposal.duplicate(true)
	missing_objective_translation["localization"]["vi"].erase("ch01.objective.waymarker.title")
	failures += _expect("Missing objective translation is reported", _contains(AuthoringValidator.validate_authoring_package(missing_objective_translation), "ch01.objective.waymarker.title"), true)

	var missing_translation: Dictionary = proposal.duplicate(true)
	missing_translation["localization"]["vi"].erase("ch01.dialogue.scout.first_contact")
	failures += _expect("Missing Vietnamese dialogue translation is reported", _contains(AuthoringValidator.validate_authoring_package(missing_translation), "localization key ch01.dialogue.scout.first_contact"), true)

	var duplicate_choice: Dictionary = proposal.duplicate(true)
	duplicate_choice["npcs"][0]["dialogue_nodes"][0]["choices"].append(duplicate_choice["npcs"][0]["dialogue_nodes"][0]["choices"][0].duplicate(true))
	failures += _expect("Duplicate dialogue choice IDs are reported", _contains(AuthoringValidator.validate_authoring_package(duplicate_choice), "duplicate ID"), true)

	var malformed_locale: Dictionary = proposal.duplicate(true)
	malformed_locale["localization"]["en"] = "not-a-locale-object"
	failures += _expect("Malformed locale catalog is reported without crashing", _contains(AuthoringValidator.validate_authoring_package(malformed_locale), "locale catalog en"), true)

	if failures == 0:
		print("Chapter 01 proposed story content tests passed.")
	else:
		push_error("Chapter 01 proposed story content tests failed: %d" % failures)
	quit(1 if failures > 0 else 0)

func _find_npc(proposal: Dictionary, npc_id: String) -> Dictionary:
	for npc in proposal.get("npcs", []):
		if str(npc.get("npc_id", "")) == npc_id:
			return npc
	return {}

func _find_dialogue_node(nodes: Array[QuestDialogueNodeDefinition], node_id: String) -> QuestDialogueNodeDefinition:
	for node in nodes:
		if String(node.node_id) == node_id:
			return node
	return null

func _all_status(entries: Array) -> bool:
	for entry in entries:
		if not entry is Dictionary or str(entry.get("content_status", "")) != "PROPOSED":
			return false
	return true

func _decision_count(proposal: Dictionary) -> int:
	for npc in proposal.get("npcs", []):
		if str(npc.get("npc_id", "")) != "ch01.pilgrim":
			continue
		for node in npc.get("dialogue_nodes", []):
			if str(node.get("node_id", "")) == "witness_burden_decision":
				return node.get("choices", []).size()
	return 0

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
