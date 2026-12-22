extends CanvasLayer
class_name NPCInteractionController

const INTERACT_ACTION: StringName = &"elyndra_interact"

var _nearest_giver: QuestGiver
var _nearest_interactable: QuestWorldInteractable
var _feedback_remaining: float = 0.0
var _active_giver: QuestGiver
var _selected_quest: QuestDefinition
var _prompt: Label
var _overlay: Control
var _dialog_content: VBoxContainer
var _is_open: bool = false
var _was_tree_paused: bool = false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ensure_input()
	_build_ui()

func _process(delta: float) -> void:
	if _is_open:
		return
	if _feedback_remaining > 0.0:
		_feedback_remaining = maxf(0.0, _feedback_remaining - delta)
		return
	_nearest_giver = _find_nearest_giver()
	_nearest_interactable = _find_nearest_world_interactable()
	if is_instance_valid(_nearest_giver) and is_instance_valid(_nearest_interactable):
		var player := _find_player()
		if player != null and player.global_position.distance_to(_nearest_giver.global_position) <= player.global_position.distance_to(_nearest_interactable.global_position):
			_nearest_interactable = null
		else:
			_nearest_giver = null
	_prompt.visible = is_instance_valid(_nearest_giver) or is_instance_valid(_nearest_interactable)
	if is_instance_valid(_nearest_giver):
		_prompt.text = "E  TALK TO  " + _nearest_giver.npc_name.to_upper()
	elif is_instance_valid(_nearest_interactable):
		_prompt.text = "E  INSPECT  " + _nearest_interactable.display_name.to_upper()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and _is_open:
		_close_dialogue()
		get_viewport().set_input_as_handled()
		return
	if not event.is_action_pressed(INTERACT_ACTION):
		return
	var key_event := event as InputEventKey
	if key_event != null and key_event.echo:
		return
	if _is_open:
		_close_dialogue()
	elif is_instance_valid(_nearest_giver):
		_open_dialogue(_nearest_giver)
	elif is_instance_valid(_nearest_interactable):
		var player := _find_player()
		if _nearest_interactable.interact(player):
			_feedback_remaining = 1.2
			_prompt.text = "EXAMINED  |  " + _nearest_interactable.display_name.to_upper()
			_prompt.visible = true
			_nearest_interactable = null
	get_viewport().set_input_as_handled()

func _ensure_input() -> void:
	if not InputMap.has_action(INTERACT_ACTION):
		InputMap.add_action(INTERACT_ACTION)
	if InputMap.action_get_events(INTERACT_ACTION).is_empty():
		var key_event := InputEventKey.new()
		key_event.physical_keycode = KEY_E
		InputMap.action_add_event(INTERACT_ACTION, key_event)

func _build_ui() -> void:
	_prompt = Label.new()
	_prompt.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_prompt.offset_left = -220.0
	_prompt.offset_top = -72.0
	_prompt.offset_right = 220.0
	_prompt.offset_bottom = -42.0
	_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt.add_theme_font_size_override("font_size", 14)
	_prompt.add_theme_color_override("font_color", Color(0.94, 0.82, 0.62))
	add_child(_prompt)
	_prompt.visible = false

	_overlay = Control.new()
	_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_overlay)
	var dimmer := ColorRect.new()
	dimmer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dimmer.color = Color(0.012, 0.010, 0.018, 0.82)
	dimmer.mouse_filter = Control.MOUSE_FILTER_STOP
	_overlay.add_child(dimmer)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -230.0
	panel.offset_top = -215.0
	panel.offset_right = 250.0
	panel.offset_bottom = 215.0
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.045, 0.035, 0.05, 0.99)
	style.border_color = Color(0.48, 0.34, 0.27, 1.0)
	style.set_border_width_all(1)
	style.set_corner_radius_all(5)
	style.content_margin_left = 18.0
	style.content_margin_right = 18.0
	style.content_margin_top = 16.0
	style.content_margin_bottom = 16.0
	panel.add_theme_stylebox_override("panel", style)
	_overlay.add_child(panel)

	_dialog_content = VBoxContainer.new()
	_dialog_content.add_theme_constant_override("separation", 10)
	panel.add_child(_dialog_content)
	_overlay.visible = false

func _find_nearest_giver() -> QuestGiver:
	var player := _find_player()
	if player == null or (player.has_method("is_defeated") and bool(player.call("is_defeated"))):
		return null
	var nearest: QuestGiver
	var nearest_distance: float = INF
	for node in get_tree().get_nodes_in_group("quest_givers"):
		if not node is QuestGiver or not is_instance_valid(node):
			continue
		var giver := node as QuestGiver
		var distance: float = player.global_position.distance_to(giver.global_position)
		if distance <= giver.interaction_radius and distance < nearest_distance:
			nearest = giver
			nearest_distance = distance
	return nearest

func _find_nearest_world_interactable() -> QuestWorldInteractable:
	var player := _find_player()
	if player == null or (player.has_method("is_defeated") and bool(player.call("is_defeated"))):
		return null
	var nearest: QuestWorldInteractable
	var nearest_distance: float = INF
	for node in get_tree().get_nodes_in_group("quest_world_interactables"):
		if not node is QuestWorldInteractable or not is_instance_valid(node):
			continue
		var interactable := node as QuestWorldInteractable
		if not interactable.can_interact(player):
			continue
		var distance: float = player.global_position.distance_to(interactable.global_position)
		if distance <= interactable.interaction_radius and distance < nearest_distance:
			nearest = interactable
			nearest_distance = distance
	return nearest

func _open_dialogue(giver: QuestGiver) -> void:
	var player := _find_player()
	if player == null or giver == null or giver.get_quests().is_empty():
		return
	_active_giver = giver
	_selected_quest = giver.get_quests()[0]
	_nearest_giver = giver
	# A first conversation is a stable, one-time world interaction. This event
	# can satisfy authored quest objectives without coupling them to this UI.
	var meeting_target := StringName("npc:" + String(giver.npc_id).strip_edges())
	if not meeting_target.is_empty():
		if player.has_method("has_interacted_world_object") and player.has_method("mark_world_object_interacted"):
			if not bool(player.call("has_interacted_world_object", meeting_target)):
				player.call("mark_world_object_interacted", meeting_target)
		# Emit per deliberate conversation so an objective accepted later can
		# still react to a subsequent talk; objective counters remain capped.
		if player.has_method("record_quest_event"):
			player.call("record_quest_event", &"interact", meeting_target)
	giver.conversation_started.emit(player, giver.npc_id)
	_ensure_pre_acceptance_dialogue(player)
	_was_tree_paused = get_tree().paused
	get_tree().paused = true
	_is_open = true
	_prompt.visible = false
	_overlay.visible = true
	_refresh_dialogue()

func _close_dialogue() -> void:
	if not _is_open:
		return
	_is_open = false
	_active_giver = null
	_selected_quest = null
	_overlay.visible = false
	get_tree().paused = _was_tree_paused

func _refresh_dialogue() -> void:
	for child in _dialog_content.get_children():
		_dialog_content.remove_child(child)
		child.queue_free()
	if not is_instance_valid(_active_giver) or _selected_quest == null:
		return
	var player := _find_player()
	if player == null:
		return
	var quest: QuestDefinition = _selected_quest
	var all_progress: Dictionary = player.get("quest_progress")
	var state: Variant = all_progress.get(String(quest.quest_id), {})
	var status: String = String(state.get("status", "available")) if state is Dictionary else ("rewarded" if player.has_claimed_quest(quest.quest_id) else "available")
	var active_node: QuestDialogueNodeDefinition = QuestProgressService.get_current_dialogue_node(player, quest) if status == "active" else null
	var has_intro: bool = status == "available" and not _active_giver.pre_acceptance_dialogue.is_empty()
	var intro_node: QuestDialogueNodeDefinition = NPCDialogueProgressService.get_current_node(player, _active_giver.npc_id, _active_giver.pre_acceptance_dialogue) if has_intro else null
	var intro_complete: bool = not has_intro or NPCDialogueProgressService.is_complete(player, _active_giver.npc_id, _active_giver.pre_acceptance_dialogue)

	var heading := Label.new()
	heading.text = _active_giver.npc_name.to_upper()
	heading.add_theme_font_size_override("font_size", 18)
	heading.add_theme_color_override("font_color", Color(0.94, 0.87, 0.75))
	_dialog_content.add_child(heading)

	var relationship_label := Label.new()
	var disposition := NPCRelationshipService.get_disposition(player, _active_giver.npc_id)
	relationship_label.text = "RELATIONSHIP  ·  " + String(disposition).to_upper()
	relationship_label.add_theme_font_size_override("font_size", 10)
	relationship_label.add_theme_color_override("font_color", Color(0.68, 0.65, 0.60))
	_dialog_content.add_child(relationship_label)

	var giver_quests: Array[QuestDefinition] = _active_giver.get_quests()
	if giver_quests.size() > 1:
		var quest_list_heading := Label.new()
		quest_list_heading.text = "AVAILABLE REQUESTS"
		quest_list_heading.add_theme_font_size_override("font_size", 10)
		quest_list_heading.add_theme_color_override("font_color", Color(0.72, 0.64, 0.55))
		_dialog_content.add_child(quest_list_heading)
		for listed_quest in giver_quests:
			var listed_state: Variant = all_progress.get(String(listed_quest.quest_id), {})
			var listed_status: String = String(listed_state.get("status", "available")) if listed_state is Dictionary else ("rewarded" if player.has_claimed_quest(listed_quest.quest_id) else "available")
			if listed_status == "available" and not QuestProgressService.can_start_quest(player, listed_quest):
				listed_status = "locked"
			var quest_option := Button.new()
			quest_option.text = "%s  [%s]" % [listed_quest.display_name, listed_status.to_upper()]
			quest_option.disabled = listed_quest == _selected_quest
			quest_option.focus_mode = Control.FOCUS_NONE
			quest_option.pressed.connect(_on_quest_selected.bind(listed_quest))
			_dialog_content.add_child(quest_option)

	var quest_title := Label.new()
	quest_title.text = quest.display_name
	quest_title.add_theme_font_size_override("font_size", 14)
	quest_title.add_theme_color_override("font_color", Color(0.86, 0.69, 0.46))
	_dialog_content.add_child(quest_title)

	var dialogue := Label.new()
	dialogue.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue.custom_minimum_size = Vector2(400.0, 58.0)
	match status:
		"available":
			if not QuestProgressService.can_start_quest(player, quest):
				dialogue.text = "This request is not available yet. Complete the earlier work first."
			elif has_intro:
				dialogue.text = intro_node.speaker_text if intro_node != null else ("The conversation has reached its end. You may now decide whether to accept the request." if intro_complete else "Something is still missing. Examine the surrounding traces before continuing.")
			else:
				dialogue.text = _active_giver.greeting + "\n\n" + quest.description
		"active":
			dialogue.text = active_node.speaker_text if active_node != null else _active_giver.active_quest_line
		"completed":
			dialogue.text = _active_giver.completed_quest_line
		"rewarded":
			dialogue.text = "The task is complete. There is nothing more to claim."
	_dialog_content.add_child(dialogue)

	if status == "available" and has_intro and intro_node != null:
		for choice in intro_node.choices:
			if choice == null:
				continue
			var intro_choice_button := Button.new()
			intro_choice_button.text = choice.display_text
			intro_choice_button.focus_mode = Control.FOCUS_NONE
			intro_choice_button.disabled = intro_complete
			intro_choice_button.pressed.connect(_on_pre_acceptance_choice_pressed.bind(intro_node.node_id, choice.choice_id))
			_dialog_content.add_child(intro_choice_button)

	if status == "active" and active_node != null:
		for choice in active_node.choices:
			if choice == null:
				continue
			var choice_button := Button.new()
			choice_button.text = choice.display_text
			choice_button.focus_mode = Control.FOCUS_NONE
			choice_button.pressed.connect(_on_dialogue_choice_pressed.bind(active_node.node_id, choice.choice_id))
			_dialog_content.add_child(choice_button)

	if status == "active" and state is Dictionary:
		var objectives: Variant = state.get("objectives", {})
		if objectives is Dictionary:
			for objective in objectives.values():
				if not objective is Dictionary:
					continue
				var progress_label := Label.new()
				progress_label.text = "%s  %d / %d" % [
					str(objective.get("title", "Objective")),
					int(objective.get("current_count", 0)),
					int(objective.get("required_count", 1))
				]
				progress_label.add_theme_color_override("font_color", Color(0.78, 0.73, 0.66))
				_dialog_content.add_child(progress_label)

	var actions := HBoxContainer.new()
	_dialog_content.add_child(actions)
	var action_button := Button.new()
	action_button.focus_mode = Control.FOCUS_NONE
	match status:
		"available":
			var can_accept: bool = QuestProgressService.can_start_quest(player, quest) and intro_complete
			action_button.text = "ACCEPT QUEST" if can_accept else ("FINISH CONVERSATION" if QuestProgressService.can_start_quest(player, quest) and has_intro else "PREVIOUS QUEST REQUIRED")
			action_button.disabled = not can_accept
			action_button.pressed.connect(_on_accept_pressed)
		"active":
			action_button.text = ("END OF DIALOGUE" if active_node.choices.is_empty() else "CHOOSE AN OPTION") if active_node != null else "QUEST IN PROGRESS"
			action_button.disabled = true
		"completed":
			action_button.text = "TURN IN  /  CLAIM REWARD"
			action_button.pressed.connect(_on_turn_in_pressed)
		"rewarded":
			action_button.text = "COMPLETED"
			action_button.disabled = true
	actions.add_child(action_button)

	if status == "available" and has_intro:
		var later_button := Button.new()
		later_button.text = "LATER"
		later_button.focus_mode = Control.FOCUS_NONE
		later_button.pressed.connect(_on_later_pressed)
		actions.add_child(later_button)
		var leave_button := Button.new()
		leave_button.text = "LEAVE"
		leave_button.focus_mode = Control.FOCUS_NONE
		leave_button.pressed.connect(_close_dialogue)
		actions.add_child(leave_button)

	var close_button := Button.new()
	close_button.text = "CLOSE  [E / ESC]"
	close_button.focus_mode = Control.FOCUS_NONE
	close_button.pressed.connect(_close_dialogue)
	actions.add_child(close_button)

func _on_quest_selected(quest: QuestDefinition) -> void:
	if quest == null or not is_instance_valid(_active_giver):
		return
	if not _active_giver.get_quests().has(quest):
		return
	_selected_quest = quest
	var player := _find_player()
	if player != null:
		_ensure_pre_acceptance_dialogue(player)
	_refresh_dialogue()

func _ensure_pre_acceptance_dialogue(player: Node) -> void:
	if player == null or not is_instance_valid(_active_giver) or _selected_quest == null:
		return
	if _active_giver.pre_acceptance_dialogue.is_empty():
		return
	var progress: Dictionary = player.get("quest_progress")
	var raw_state: Variant = progress.get(String(_selected_quest.quest_id), {})
	var status := String(raw_state.get("status", "available")) if raw_state is Dictionary else "available"
	if status != "available" or not QuestProgressService.can_start_quest(player, _selected_quest):
		return
	if not NPCDialogueProgressService.validate_nodes(_active_giver.pre_acceptance_dialogue):
		push_error("Invalid pre-acceptance dialogue for NPC: " + String(_active_giver.npc_id))
		return
	NPCDialogueProgressService.begin(player, _active_giver.npc_id, _active_giver.pre_acceptance_dialogue)

func _on_accept_pressed() -> void:
	var player := _find_player()
	if player == null or not is_instance_valid(_active_giver):
		return
	QuestProgressService.start_quest(player, _selected_quest)
	_refresh_dialogue()

func _on_pre_acceptance_choice_pressed(node_id: StringName, choice_id: StringName) -> void:
	var player := _find_player()
	if player == null or not is_instance_valid(_active_giver):
		return
	NPCDialogueProgressService.record_choice(player, _active_giver.npc_id, _active_giver.pre_acceptance_dialogue, node_id, choice_id)
	_refresh_dialogue()

func _on_later_pressed() -> void:
	# Deferring a request never accepts it or changes its quest state.
	_close_dialogue()

func _on_dialogue_choice_pressed(node_id: StringName, choice_id: StringName) -> void:
	var player := _find_player()
	if player == null or not is_instance_valid(_active_giver):
		return
	QuestProgressService.record_dialogue_choice(player, _selected_quest, node_id, choice_id, _active_giver.npc_id)
	_refresh_dialogue()

func _on_turn_in_pressed() -> void:
	var player := _find_player()
	if player == null or not is_instance_valid(_active_giver):
		return
	QuestRewardService.grant_reward(player, _selected_quest)
	_refresh_dialogue()

func _find_player() -> Node2D:
	var players: Array[Node] = get_tree().get_nodes_in_group("player")
	if players.is_empty() or not is_instance_valid(players[0]) or not players[0] is Node2D:
		return null
	return players[0] as Node2D
