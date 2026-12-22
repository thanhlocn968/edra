extends Node2D
class_name Chapter01ProposalPreview

## Opt-in playable preview for proposed Chapter 01 content.
## This scene is intentionally separate from project.godot's production main scene.

const PROPOSAL_PATH := "res://data/chapter_01/proposals/ashes_that_remember_proposal.json"
const QuestGiverScene := preload("res://scenes/world/quest_giver.tscn")
const EnemyScene := preload("res://scenes/enemies/ashen_husk.tscn")
const EnvironmentScene := preload("res://scenes/world/ashen_wastes_environment_blockout.tscn")
const ContentLoader := preload("res://scripts/narrative/chapter_content_loader.gd")

const SCOUT_QUEST_IDS := [
	"ch01_ashes_that_remember",
	"ashen_wastes_first_hunt",
	"ch01_voice_beneath_cinders"
]
const PILGRIM_QUEST_IDS := [
	"ch01_missing_inscription",
	"ch01_witness_burden"
]

var _world: Node2D
var _all_catalog: QuestCatalog
var _hunt_enemy_spawned: bool = false
var _preview_error: String = ""
var _world_events: Array = []

func _ready() -> void:
	_world = get_node_or_null("PrototypeWorld") as Node2D
	if _world == null:
		_fail_preview("PrototypeWorld scene instance is missing.")
		return
	if not _load_and_bind_proposal():
		return
	_configure_environment()
	_configure_world_targets()
	_configure_pilgrim()
	_configure_journal()
	_configure_preview_save_manager()
	_configure_title()

func _process(_delta: float) -> void:
	_ensure_hunt_encounter_available()

func _load_and_bind_proposal() -> bool:
	if not FileAccess.file_exists(PROPOSAL_PATH):
		_fail_preview("Chapter 01 proposal JSON is missing.")
		return false
	var file := FileAccess.open(PROPOSAL_PATH, FileAccess.READ)
	if file == null:
		_fail_preview("Chapter 01 proposal JSON could not be opened.")
		return false
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary:
		_fail_preview("Chapter 01 proposal JSON is malformed.")
		return false
	var proposal: Dictionary = parsed
	_world_events = proposal.get("world_events", []).duplicate(true)
	if str(proposal.get("content_status", "")) != "PROPOSED_NOT_RUNTIME":
		_fail_preview("Preview refused content without PROPOSED_NOT_RUNTIME status.")
		return false
	var validation_errors := ChapterContentValidator.validate_manifest(proposal)
	if not validation_errors.is_empty():
		_fail_preview("Proposal validation failed: " + "; ".join(validation_errors))
		return false

	var locale := _preferred_locale()
	_connect_player_event_signals()
	_all_catalog = ContentLoader.build_quest_catalog(proposal, locale)
	if _all_catalog == null or _all_catalog.get_quests().size() != 5:
		_fail_preview("Chapter 01 quest catalog could not be built.")
		return false

	var scout := _world.get_node_or_null("QuestGiver") as QuestGiver
	if scout == null:
		_fail_preview("Scout placeholder is missing from the prototype world.")
		return false
	var scout_data := _find_npc(proposal, "ch01.scout")
	if scout_data.is_empty():
		_fail_preview("Scout authoring record is missing.")
		return false
	scout.npc_id = &"ch01.scout"
	scout.npc_name = "Scout"
	scout.greeting = _npc_greeting(scout_data, proposal, locale)
	scout.active_quest_line = "The Ashen Wastes still have questions for you. Return when the work is done."
	scout.completed_quest_line = "You have done what you could. The rest is no longer yours to decide."
	scout.quest_catalog = _catalog_for_ids(_all_catalog, SCOUT_QUEST_IDS)
	scout.quest = null
	scout.pre_acceptance_dialogue = ContentLoader.build_npc_dialogue(scout_data, proposal.get("localization", {}), locale)
	scout.conversation_started.connect(_on_npc_conversation_started)

	var marker := _world.get_node_or_null("DamagedWaymarker") as QuestWorldInteractable
	if marker == null:
		_fail_preview("Damaged waymarker placeholder is missing.")
		return false
	marker.target_id = &"ch01.damaged_waymarker"
	marker.display_name = "Damaged Waymarker"
	marker.interacted.connect(_on_world_target_interacted)
	return true

func _configure_pilgrim() -> void:
	var file := FileAccess.open(PROPOSAL_PATH, FileAccess.READ)
	if file == null:
		return
	var proposal: Variant = JSON.parse_string(file.get_as_text())
	if not proposal is Dictionary:
		return
	var pilgrim_data := _find_npc(proposal, "ch01.pilgrim")
	if pilgrim_data.is_empty():
		_fail_preview("Pilgrim authoring record is missing.")
		return
	var pilgrim := QuestGiverScene.instantiate() as QuestGiver
	if pilgrim == null:
		_fail_preview("Pilgrim placeholder could not be instantiated.")
		return
	pilgrim.name = "Pilgrim"
	pilgrim.position = Vector2(500.0, 0.0)
	pilgrim.npc_id = &"ch01.pilgrim"
	pilgrim.npc_name = "The Pilgrim"
	pilgrim.greeting = _npc_greeting(pilgrim_data, proposal, _preferred_locale())
	pilgrim.active_quest_line = "The missing record is still incomplete."
	pilgrim.completed_quest_line = "A choice has been made. Its meaning will outlast this conversation."
	pilgrim.quest_catalog = _catalog_for_ids(_all_catalog, PILGRIM_QUEST_IDS)
	pilgrim.quest = null
	pilgrim.conversation_started.connect(_on_npc_conversation_started)
	var all_dialogue := ContentLoader.build_npc_dialogue(pilgrim_data, proposal.get("localization", {}), _preferred_locale())
	if all_dialogue.size() >= 2:
		pilgrim.pre_acceptance_dialogue = [all_dialogue[0], all_dialogue[1]]
	var witness_quest := _all_catalog.get_quest(&"ch01_witness_burden")
	var decision_node := _find_dialogue_node(all_dialogue, "witness_burden_decision")
	if witness_quest != null and decision_node != null:
		witness_quest.dialogue_nodes = [decision_node]
	_world.add_child(pilgrim)

func _configure_environment() -> void:
	var background := _world.get_node_or_null("Background") as CanvasItem
	if background != null:
		background.visible = false
	var ground_visual := _world.get_node_or_null("GroundVisual") as CanvasItem
	if ground_visual != null:
		ground_visual.visible = false
	var environment := EnvironmentScene.instantiate() as Node2D
	if environment == null:
		_fail_preview("Ashen Wastes environment blockout could not be instantiated.")
		return
	environment.name = "AshenWastesEnvironment"
	environment.z_index = -10
	_world.add_child(environment)

func _configure_world_targets() -> void:
	var targets := [
		{"id": &"ch01.echo_site", "name": "Echo Beneath the Cinders", "position": Vector2(245.0, 0.0), "facts": [&"fact_echo_contains_a_broken_voice", &"fact_fragment_is_memory_bearing"]},
		{"id": &"ch01.inscription_trace_a", "name": "Inscription Trace I", "position": Vector2(330.0, 0.0), "facts": [&"fact_inscription_name_is_missing"]},
		{"id": &"ch01.inscription_trace_b", "name": "Inscription Trace II", "position": Vector2(395.0, 0.0)},
		{"id": &"ch01.inscription_trace_c", "name": "Inscription Trace III", "position": Vector2(455.0, 0.0)},
		{"id": &"ch01.memory_fragment", "name": "Memory-bearing Fragment", "position": Vector2(570.0, 0.0)}
	]
	for entry in targets:
		var target := QuestWorldInteractable.new()
		target.name = String(entry["id"]).replace(".", "_")
		target.target_id = entry["id"]
		target.display_name = str(entry["name"])
		target.interaction_radius = 58.0
		target.one_time_per_player = true
		var reveal_ids: Array[StringName] = []
		for raw_fact_id in entry.get("facts", []):
			reveal_ids.append(StringName(str(raw_fact_id)))
		target.reveal_story_fact_ids = reveal_ids
		target.position = entry["position"]
		target.interacted.connect(_on_world_target_interacted)
		_world.add_child(target)

func _connect_player_event_signals() -> void:
	var players := get_tree().get_nodes_in_group("player")
	if players.is_empty() or not is_instance_valid(players[0]):
		return
	var player := players[0] as KaelController
	if player == null:
		return
	var event_callback := Callable(self, "_on_player_quest_event_recorded")
	if not player.quest_event_recorded.is_connected(event_callback):
		player.quest_event_recorded.connect(event_callback)
	var reward_callback := Callable(self, "_on_player_quest_rewarded")
	if not player.quest_rewarded.is_connected(reward_callback):
		player.quest_rewarded.connect(reward_callback)

func _on_player_quest_event_recorded(event_type: StringName, target_id: StringName, _amount: int) -> void:
	match event_type:
		&"defeat_enemy":
			WorldEventService.process_event(_find_player_node(), event_type, &"enemy", target_id, _world_events)
		&"collect_item":
			WorldEventService.process_event(_find_player_node(), event_type, &"item", target_id, _world_events)

func _on_player_quest_rewarded(quest_id: StringName) -> void:
	WorldEventService.process_event(_find_player_node(), &"quest_completed", &"quest", quest_id, _world_events)

func _find_player_node() -> Node:
	var players := get_tree().get_nodes_in_group("player")
	return players[0] if not players.is_empty() and is_instance_valid(players[0]) else null

func _on_npc_conversation_started(player: Node, npc_id: StringName) -> void:
	WorldEventService.process_event(player, &"interact", &"npc", npc_id, _world_events)

func _on_world_target_interacted(player: Node, target_id: StringName) -> void:
	WorldEventService.process_event(player, &"interact", &"world_target", target_id, _world_events)

func _configure_journal() -> void:
	var journal := _world.get_node_or_null("QuestJournal") as QuestJournal
	if journal != null:
		journal._catalog = _all_catalog

func _configure_preview_save_manager() -> void:
	var save_manager := _world.get_node_or_null("SaveManager") as SaveManager
	if save_manager == null:
		_fail_preview("Preview SaveManager is missing; save isolation cannot be guaranteed.")
		return
	save_manager.save_path = "user://elyndra_ch01_proposal_preview_save.json"
	save_manager.backup_path = "user://elyndra_ch01_proposal_preview_save.backup.json"
	save_manager.temp_path = "user://elyndra_ch01_proposal_preview_save.tmp"

func _configure_title() -> void:
	var label := _world.get_node_or_null("WorldLabel") as Label
	if label != null:
		label.text = "ELYNDRA — CHAPTER 01: ASHEN WASTES  |  PROPOSAL PREVIEW"

func _ensure_hunt_encounter_available() -> void:
	if _hunt_enemy_spawned:
		return
	var players := get_tree().get_nodes_in_group("player")
	if players.is_empty() or not is_instance_valid(players[0]):
		return
	var player := players[0]
	var progress: Variant = player.get("quest_progress")
	if not progress is Dictionary:
		return
	var state: Variant = progress.get("ashen_wastes_first_hunt", {})
	if not state is Dictionary or str(state.get("status", "")) != "active":
		return
	if not get_tree().get_nodes_in_group("enemies").is_empty():
		return
	var enemy := EnemyScene.instantiate() as EnemyController
	if enemy == null:
		return
	enemy.name = "AshenHusk_HuntEncounter"
	_world.add_child(enemy)
	enemy.global_position = Vector2(110.0, 0.0)
	_hunt_enemy_spawned = true

func _catalog_for_ids(source: QuestCatalog, wanted_ids: Array) -> QuestCatalog:
	var result := QuestCatalog.new()
	if source == null:
		return result
	for quest in source.get_quests():
		if wanted_ids.has(String(quest.quest_id)):
			result.quests.append(quest)
	return result

func _find_npc(proposal: Dictionary, npc_id: String) -> Dictionary:
	for npc in proposal.get("npcs", []):
		if npc is Dictionary and str(npc.get("npc_id", "")) == npc_id:
			return npc
	return {}

func _find_dialogue_node(nodes: Array[QuestDialogueNodeDefinition], node_id: String) -> QuestDialogueNodeDefinition:
	for node in nodes:
		if node != null and String(node.node_id) == node_id:
			return node
	return null

func _npc_greeting(npc: Dictionary, proposal: Dictionary, locale: String) -> String:
	var localization: Dictionary = proposal.get("localization", {})
	var catalog: Dictionary = localization.get(locale, {})
	var role := str(catalog.get(str(npc.get("role_key", "")), ""))
	var motivation := str(catalog.get(str(npc.get("motivation_key", "")), ""))
	return role + "\n" + motivation

func _preferred_locale() -> String:
	return "vi" if OS.get_locale_language().to_lower().begins_with("vi") else "en"

func _fail_preview(message: String) -> void:
	_preview_error = message
	push_error("Chapter 01 Proposal Preview: " + message)
