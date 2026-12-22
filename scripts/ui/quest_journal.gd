extends CanvasLayer
class_name QuestJournal

const JOURNAL_ACTION: StringName = &"elyndra_quest_journal"
const FIRST_HUNT_PATH: String = "res://resources/quests/ashen_wastes_first_hunt.tres"

var _quest: QuestDefinition
var _overlay: Control
var _panel: PanelContainer
var _content: VBoxContainer
var _status_label: Label
var _is_open: bool = false
var _was_tree_paused: bool = false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_quest = load(FIRST_HUNT_PATH) as QuestDefinition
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
	_panel.offset_left = -270.0
	_panel.offset_top = -250.0
	_panel.offset_right = 270.0
	_panel.offset_bottom = 250.0
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.045, 0.035, 0.05, 0.99)
	style.border_color = Color(0.48, 0.34, 0.27, 1.0)
	style.set_border_width_all(1)
	style.set_corner_radius_all(5)
	style.content_margin_left = 20.0
	style.content_margin_right = 20.0
	style.content_margin_top = 18.0
	style.content_margin_bottom = 18.0
	_panel.add_theme_stylebox_override("panel", style)
	_overlay.add_child(_panel)

	_content = VBoxContainer.new()
	_content.add_theme_constant_override("separation", 12)
	_panel.add_child(_content)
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

	var divider := HSeparator.new()
	_content.add_child(divider)

	if _quest == null:
		_add_body_label("QUEST DATA UNAVAILABLE", Color(0.85, 0.55, 0.48))
		return

	var player := _find_player()
	if player == null:
		_add_body_label("PLAYER DATA UNAVAILABLE", Color(0.85, 0.55, 0.48))
		return

	var quest_id: String = String(_quest.quest_id)
	var all_progress: Dictionary = player.get("quest_progress")
	var state: Variant = all_progress.get(quest_id, {})
	var has_progress: bool = state is Dictionary and not state.is_empty()
	var status: String = String(state.get("status", "")) if has_progress else "available"

	_add_body_label(_quest.display_name.to_upper(), Color(0.91, 0.82, 0.68), 18)
	_add_body_label(_quest.description, Color(0.72, 0.68, 0.64))
	_add_body_label("ASHEN WASTES  /  CHAPTER 01 PROTOTYPE", Color(0.62, 0.56, 0.52), 10)

	var objective_heading := Label.new()
	objective_heading.text = "OBJECTIVES"
	objective_heading.add_theme_color_override("font_color", Color(0.86, 0.69, 0.46))
	objective_heading.add_theme_font_size_override("font_size", 12)
	_content.add_child(objective_heading)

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
				progress_bar.custom_minimum_size = Vector2(0, 10)
				_content.add_child(progress_bar)
	else:
		for objective in _quest.objectives:
			if objective != null:
				_add_body_label("• " + objective.title, Color(0.83, 0.79, 0.72))

	_add_body_label("REWARD  |  %d ASHEN SHARDS  +  %d XP" % [_quest.reward_item_quantity, _quest.experience_reward], Color(0.82, 0.68, 0.46))

	var action_button := Button.new()
	action_button.focus_mode = Control.FOCUS_NONE
	match status:
		"available":
			var can_accept: bool = QuestProgressService.can_start_quest(player, _quest)
			action_button.text = "ACCEPT QUEST" if can_accept else "PREVIOUS QUEST REQUIRED"
			action_button.disabled = not can_accept
			action_button.pressed.connect(_on_accept_pressed)
		"active":
			action_button.text = "IN PROGRESS"
			action_button.disabled = true
		"completed":
			action_button.text = "CLAIM REWARD"
			action_button.pressed.connect(_on_claim_pressed)
		"rewarded":
			action_button.text = "REWARD CLAIMED"
			action_button.disabled = true
		_:
			action_button.text = "UNAVAILABLE"
			action_button.disabled = true
	_content.add_child(action_button)

	_status_label = Label.new()
	_status_label.text = "JOURNAL UPDATED"
	_status_label.add_theme_font_size_override("font_size", 10)
	_status_label.add_theme_color_override("font_color", Color(0.62, 0.68, 0.61))
	_content.add_child(_status_label)

func _on_accept_pressed() -> void:
	var player := _find_player()
	if player == null or _quest == null:
		return
	var accepted: bool = QuestProgressService.start_quest(player, _quest)
	_refresh()
	if _status_label != null:
		_status_label.text = "QUEST ACCEPTED" if accepted else "QUEST COULD NOT BE ACCEPTED"

func _on_claim_pressed() -> void:
	var player := _find_player()
	if player == null or _quest == null:
		return
	var claimed: bool = QuestRewardService.grant_reward(player, _quest)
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
