extends CanvasLayer
class_name QuestTrackerHUD

var _panel: PanelContainer
var _objectives: VBoxContainer
var _refresh_remaining: float = 0.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_hud()
	_refresh()

func _process(delta: float) -> void:
	_refresh_remaining -= delta
	if _refresh_remaining <= 0.0:
		_refresh_remaining = 0.2
		_refresh()

func _build_hud() -> void:
	_panel = PanelContainer.new()
	_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_panel.offset_left = -330.0
	_panel.offset_top = 22.0
	_panel.offset_right = -22.0
	_panel.offset_bottom = 150.0
	_panel.custom_minimum_size = Vector2(308.0, 0.0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.035, 0.025, 0.04, 0.90)
	style.border_color = Color(0.42, 0.30, 0.25, 0.95)
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	style.content_margin_left = 12.0
	style.content_margin_right = 12.0
	style.content_margin_top = 9.0
	style.content_margin_bottom = 9.0
	_panel.add_theme_stylebox_override("panel", style)
	add_child(_panel)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 5)
	_panel.add_child(column)

	var heading := Label.new()
	heading.text = "ACTIVE OBJECTIVES  [J]"
	heading.add_theme_font_size_override("font_size", 11)
	heading.add_theme_color_override("font_color", Color(0.86, 0.69, 0.46))
	column.add_child(heading)

	_objectives = VBoxContainer.new()
	_objectives.add_theme_constant_override("separation", 4)
	column.add_child(_objectives)

func _refresh() -> void:
	if _objectives == null:
		return
	for child in _objectives.get_children():
		_objectives.remove_child(child)
		child.queue_free()

	var players: Array[Node] = get_tree().get_nodes_in_group("player")
	if players.is_empty() or not is_instance_valid(players[0]):
		_panel.visible = false
		return
	var progress: Variant = players[0].get("quest_progress")
	if not progress is Dictionary:
		_panel.visible = false
		return

	var visible_count: int = 0
	for quest_key in progress.keys():
		var quest_state: Variant = progress[quest_key]
		if not quest_state is Dictionary:
			continue
		var status: String = String(quest_state.get("status", ""))
		if status not in ["active", "completed"]:
			continue
		var objectives: Variant = quest_state.get("objectives", {})
		if not objectives is Dictionary:
			continue
		var quest_title := Label.new()
		quest_title.text = String(quest_key).replace("_", " ").to_upper()
		quest_title.add_theme_font_size_override("font_size", 10)
		quest_title.add_theme_color_override("font_color", Color(0.91, 0.82, 0.68))
		_objectives.add_child(quest_title)
		for objective_key in objectives.keys():
			var objective: Variant = objectives[objective_key]
			if not objective is Dictionary:
				continue
			var current: int = int(objective.get("current_count", 0))
			var required: int = maxi(1, int(objective.get("required_count", 1)))
			var marker: String = "✓" if current >= required else "•"
			var line := Label.new()
			line.text = "%s %s  %d/%d" % [marker, str(objective.get("title", objective_key)), current, required]
			line.add_theme_font_size_override("font_size", 11)
			line.add_theme_color_override("font_color", Color(0.62, 0.78, 0.62) if current >= required else Color(0.78, 0.73, 0.66))
			_objectives.add_child(line)
		if status == "completed":
			var complete_label := Label.new()
			complete_label.text = "OBJECTIVES COMPLETE  |  OPEN JOURNAL TO CLAIM"
			complete_label.add_theme_font_size_override("font_size", 9)
			complete_label.add_theme_color_override("font_color", Color(0.86, 0.69, 0.46))
			_objectives.add_child(complete_label)
		visible_count += 1
	_panel.visible = visible_count > 0
