extends CanvasLayer
class_name QuestJournal

const JOURNAL_ACTION: StringName = &"elyndra_quest_journal"
const QUEST_CATALOG_PATH: String = "res://resources/quests/ashen_wastes_prototype_catalog.tres"

var _catalog: QuestCatalog
var _overlay: Control
var _panel: PanelContainer
var _content: VBoxContainer
var _status_label: Label
var _active_filter: StringName = &"all"
var _is_open: bool = false
var _was_tree_paused: bool = false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_catalog = load(QUEST_CATALOG_PATH) as QuestCatalog
	_ensure_input()
	_build_panel()

func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed(JOURNAL_ACTION):
		if _is_open and event.is_action_pressed("ui_cancel"):
			_close_journal()
			get_viewport().set_input_as_handled()
		return
	var key_event := event as InputEventKey
	if key_event != null and key_event.echo:
		return
	if _is_open:
		_close_journal()
	else:
		_open_journal()
	get_viewport().set_input_as_handled()

func _ensure_input() -> void:
	if not InputMap.has_action(JOURNAL_ACTION):
		InputMap.add_action(JOURNAL_ACTION)
	if InputMap.action_get_events(JOURNAL_ACTION).is_empty():
		var key_event := InputEventKey.new()
		key_event.physical_keycode = KEY_J
		InputMap.action_add_event(JOURNAL_ACTION, key_event)

func _build_panel() -> void:
	_overlay = Control.new()
	_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_overlay)

	var dimmer := ColorRect.new()
	dimmer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dimmer.color = Color(0.012, 0.010, 0.018, 0.82)
	dimmer.mouse_filter = Control.MOUSE_FILTER_STOP
	_overlay.add_child(dimmer)

	_panel = PanelContainer.new()
	_panel.set_anchors_preset(Control.PRESET_CENTER)
	_panel.offset_left = -300.0
	_panel.offset_top = -270.0
	_panel.offset_right = 300.0
	_panel.offset_bottom = 270.0
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.045, 0.035, 0.05, 0.99)
	style.border_color = Color(0.48, 0.34, 0.27, 1.0)
	style.set_border_width_all(1)
	style.set_corner_radius_all(5)
	style.content_margin_left = 18.0
	style.content_margin_right = 18.0
	style.content_margin_top = 16.0
	style.content_margin_bottom = 16.0
	_panel.add_theme_stylebox_override("panel", style)
	_overlay.add_child(_panel)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_panel.add_child(scroll)
	_content = VBoxContainer.new()
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content.add_theme_constant_override("separation", 10)
	scroll.add_child(_content)
	_overlay.visible = false

func _open_journal() -> void:
	var player := _find_player()
	if player == null or (player.has_method("is_defeated") and bool(player.call("is_defeated"))):
		return
	_was_tree_paused = get_tree().paused
	get_tree().paused = true
	_is_open = true
	_overlay.visible = true
	_refresh()

func _close_journal() -> void:
	if not _is_open:
		return
	_is_open = false
	_overlay.visible = false
	get_tree().paused = _was_tree_paused

func _refresh() -> void:
	for child in _content.get_children():
		_content.remove_child(child)
		child.queue_free()

	var header := HBoxContainer.new()
	_content.add_child(header)
	var title := Label.new()
	title.text = "QUEST JOURNAL"
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color(0.94, 0.87, 0.75))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)

	var close_button := Button.new()
	close_button.text = "CLOSE  [J / ESC]"
	close_button.focus_mode = Control.FOCUS_NONE
	close_button.pressed.connect(_close_journal)
	header.add_child(close_button)
	_content.add_child(HSeparator.new())

	var player := _find_player()
	if player == null:
		_add_body_label("PLAYER DATA UNAVAILABLE", Color(0.85, 0.55, 0.48))
		return
	if _catalog == null or _catalog.get_quests().is_empty():
		_add_body_label("QUEST DATA UNAVAILABLE", Color(0.85, 0.55, 0.48))
		return

	var progress: Dictionary = player.get("quest_progress")
	var active_count := 0
	var completed_count := 0
	var claimed_count := 0
	for quest in _catalog.get_quests():
		var state: Variant = progress.get(String(quest.quest_id), {})
		var has_progress: bool = state is Dictionary and not state.is_empty()
		var status: String = String(state.get("status", "")) if has_progress else ("rewarded" if player.has_claimed_quest(quest.quest_id) else "available")
		if status == "active":
			active_count += 1
		elif status == "completed":
			completed_count += 1
		elif status == "rewarded" or player.has_claimed_quest(quest.quest_id):
			claimed_count += 1

	_add_body_label("ACTIVE %d    READY TO CLAIM %d    CLAIMED %d" % [active_count, completed_count, claimed_count], Color(0.72, 0.68, 0.64), 10)
	_add_faction_influence_section(player)
	var filters := HBoxContainer.new()
	filters.add_theme_constant_override("separation", 5)
	_content.add_child(filters)
	var filter_options: Array[Dictionary] = [
		{"id": &"all", "label": "ALL"},
		{"id": &"available", "label": "AVAILABLE"},
		{"id": &"active", "label": "ACTIVE"},
		{"id": &"ready", "label": "READY"},
		{"id": &"completed", "label": "CLAIMED"},
		{"id": &"locked", "label": "LOCKED"}
	]
	for option in filter_options:
		var filter_button := Button.new()
		filter_button.text = String(option["label"])
		filter_button.toggle_mode = true
		filter_button.button_pressed = _active_filter == StringName(option["id"])
		filter_button.focus_mode = Control.FOCUS_NONE
		filter_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		filter_button.pressed.connect(_on_filter_pressed.bind(StringName(option["id"])))
		filters.add_child(filter_button)
	_content.add_child(HSeparator.new())

	var visible_count := 0
	for quest in _catalog.get_quests():
		var quest_status := _get_quest_status(player, quest, progress)
		if not _matches_filter(quest_status):
			continue
		_add_quest_entry(player, quest, progress)
		_content.add_child(HSeparator.new())
		visible_count += 1
	if visible_count == 0:
		_add_body_label("NO QUESTS IN THIS CATEGORY", Color(0.68, 0.62, 0.56), 12)

	_status_label = Label.new()
	_status_label.text = "JOURNAL UPDATED"
	_status_label.add_theme_font_size_override("font_size", 10)
	_status_label.add_theme_color_override("font_color", Color(0.62, 0.68, 0.61))
	_content.add_child(_status_label)

func _add_faction_influence_section(player: Node) -> void:
	var influence: Dictionary = FactionInfluenceService.get_all_influence(player)
	if influence.is_empty():
		return
	_content.add_child(HSeparator.new())
	_add_body_label("INDEPENDENT DIPLOMATIC INFLUENCE", Color(0.86, 0.72, 0.52), 11)
	var faction_ids: Array = influence.keys()
	faction_ids.sort()
	for raw_id in faction_ids:
		var faction_id := StringName(String(raw_id))
		var value: int = FactionInfluenceService.get_influence(player, faction_id)
		var status: String = String(FactionInfluenceService.get_status(player, faction_id)).replace("_", " ").to_upper()
		_add_body_label("%s  ·  %d / 100  ·  %s" % [String(faction_id).to_upper(), value, status], Color(0.76, 0.72, 0.65), 10)

func _add_quest_entry(player: Node, quest: QuestDefinition, progress: Dictionary) -> void:
	var state: Variant = progress.get(String(quest.quest_id), {})
	var has_progress: bool = state is Dictionary and not state.is_empty()
	var status: String = _get_quest_status(player, quest, progress)
	var unlocked: bool = status != "locked"

	var title := Label.new()
	title.text = quest.display_name.to_upper() + "  [" + status.to_upper() + "]"
	title.add_theme_font_size_override("font_size", 15)
	title.add_theme_color_override("font_color", Color(0.91, 0.82, 0.68) if status != "locked" else Color(0.58, 0.53, 0.50))
	_content.add_child(title)
	_add_body_label(quest.description, Color(0.72, 0.68, 0.64), 12)

	if status == "locked":
		var requirements: Array[String] = []
		for prerequisite_id in quest.prerequisite_quest_ids:
			var prerequisite := _catalog.get_quest(prerequisite_id)
			requirements.append(prerequisite.display_name if prerequisite != null else String(prerequisite_id))
		_add_body_label("REQUIRES CLAIMED: " + ", ".join(requirements), Color(0.78, 0.61, 0.48), 10)

	if has_progress:
		var objectives: Variant = state.get("objectives", {})
		if objectives is Dictionary:
			for objective_key in objectives.keys():
				var objective: Variant = objectives[objective_key]
				if not objective is Dictionary:
					continue
				var current: int = int(objective.get("current_count", 0))
				var required: int = maxi(1, int(objective.get("required_count", 1)))
				var completed: bool = current >= required
				var objective_label := Label.new()
				objective_label.text = "%s  %d / %d" % [str(objective.get("title", objective_key)), current, required]
				objective_label.add_theme_color_override("font_color", Color(0.62, 0.78, 0.62) if completed else Color(0.83, 0.79, 0.72))
				_content.add_child(objective_label)
				var progress_bar := ProgressBar.new()
				progress_bar.min_value = 0
				progress_bar.max_value = required
				progress_bar.value = current
				progress_bar.show_percentage = false
				progress_bar.custom_minimum_size = Vector2(0, 8)
				_content.add_child(progress_bar)

	_add_body_label("REWARD  |  %d ASHEN SHARDS  +  %d XP" % [quest.reward_item_quantity, quest.experience_reward], Color(0.82, 0.68, 0.46), 10)
	var action := Button.new()
	action.focus_mode = Control.FOCUS_NONE
	match status:
		"available":
			action.text = "ACCEPT QUEST" if unlocked else "PREVIOUS QUEST REQUIRED"
			action.disabled = not unlocked
			action.pressed.connect(_on_accept_pressed.bind(quest))
		"active":
			action.text = "IN PROGRESS"
			action.disabled = true
		"completed":
			action.text = "CLAIM REWARD"
			action.pressed.connect(_on_claim_pressed.bind(quest))
		"rewarded":
			action.text = "REWARD CLAIMED"
			action.disabled = true
		"locked":
			action.text = "LOCKED"
			action.disabled = true
		_:
			action.text = "UNAVAILABLE"
			action.disabled = true
	_content.add_child(action)

func _get_quest_status(player: Node, quest: QuestDefinition, progress: Dictionary) -> String:
	var state: Variant = progress.get(String(quest.quest_id), {})
	if state is Dictionary and not state.is_empty():
		return String(state.get("status", "available"))
	if player.has_claimed_quest(quest.quest_id):
		return "rewarded"
	return "available" if QuestProgressService.can_start_quest(player, quest) else "locked"

func _matches_filter(status: String) -> bool:
	match _active_filter:
		&"available":
			return status == "available"
		&"active":
			return status == "active"
		&"ready":
			return status == "completed"
		&"completed":
			return status == "rewarded"
		&"locked":
			return status == "locked"
		_:
			return true

func _on_filter_pressed(filter_id: StringName) -> void:
	_active_filter = filter_id
	_refresh()

func _on_accept_pressed(quest: QuestDefinition) -> void:
	var player := _find_player()
	if player == null or quest == null:
		return
	var accepted: bool = QuestProgressService.start_quest(player, quest)
	_refresh()
	if _status_label != null:
		_status_label.text = "QUEST ACCEPTED" if accepted else "QUEST COULD NOT BE ACCEPTED"

func _on_claim_pressed(quest: QuestDefinition) -> void:
	var player := _find_player()
	if player == null or quest == null:
		return
	var claimed: bool = QuestRewardService.grant_reward(player, quest)
	_refresh()
	if _status_label != null:
		_status_label.text = "REWARD CLAIMED" if claimed else "REWARD NOT AVAILABLE"

func _add_body_label(value: String, tint: Color, font_size: int = 13) -> void:
	var label := Label.new()
	label.text = value
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", tint)
	label.add_theme_font_size_override("font_size", font_size)
	_content.add_child(label)

func _find_player() -> Node:
	var players: Array[Node] = get_tree().get_nodes_in_group("player")
	if players.is_empty() or not is_instance_valid(players[0]):
		return null
	return players[0]
