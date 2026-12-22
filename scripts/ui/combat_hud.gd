extends CanvasLayer

var _player_label: Label
var _player_bar: ProgressBar
var _stats_label: Label
var _enemy_label: Label
var _enemy_bar: ProgressBar
var _state_label: Label
var _skill_label: Label
var _defense_label: Label

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_hud()

func _process(_delta: float) -> void:
	_update_hud()

func _build_hud() -> void:
	var panel := PanelContainer.new()
	panel.position = Vector2(22.0, 22.0)
	panel.custom_minimum_size = Vector2(300.0, 0.0)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.035, 0.025, 0.04, 0.92)
	panel_style.border_color = Color(0.42, 0.30, 0.25, 0.95)
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(5)
	panel_style.content_margin_left = 14.0
	panel_style.content_margin_right = 14.0
	panel_style.content_margin_top = 10.0
	panel_style.content_margin_bottom = 10.0
	panel.add_theme_stylebox_override("panel", panel_style)
	add_child(panel)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 5)
	panel.add_child(column)

	_player_label = _make_label("KAEL VARYN  |  100 / 100")
	column.add_child(_player_label)
	_player_bar = _make_bar(Color(0.20, 0.68, 0.40))
	column.add_child(_player_bar)
	_stats_label = _make_label("ATK 12  |  DEF 0  |  RANGE 38")
	_stats_label.add_theme_font_size_override("font_size", 11)
	_stats_label.add_theme_color_override("font_color", Color(0.78, 0.73, 0.66))
	column.add_child(_stats_label)

	var divider := HSeparator.new()
	column.add_child(divider)

	_enemy_label = _make_label("ASHEN HUSK  |  NO TARGET")
	column.add_child(_enemy_label)
	_enemy_bar = _make_bar(Color(0.78, 0.20, 0.22))
	column.add_child(_enemy_bar)

	_state_label = _make_label("ASHEN WASTES  •  COMBAT ACTIVE")
	_state_label.add_theme_font_size_override("font_size", 11)
	_state_label.add_theme_color_override("font_color", Color(0.72, 0.64, 0.56))
	column.add_child(_state_label)

	_skill_label = _make_label("Q  HEAVY STRIKE  |  READY")
	_skill_label.add_theme_color_override("font_color", Color(0.82, 0.68, 0.46))
	column.add_child(_skill_label)

	_defense_label = _make_label("SHIFT  DODGE  |  HOLD C  GUARD")
	_defense_label.add_theme_color_override("font_color", Color(0.66, 0.72, 0.78))
	column.add_child(_defense_label)

	var controls := _make_label("A / D MOVE     SPACE JUMP")
	controls.add_theme_font_size_override("font_size", 10)
	controls.add_theme_color_override("font_color", Color(0.60, 0.57, 0.56))
	column.add_child(controls)

func _make_label(initial_text: String) -> Label:
	var label := Label.new()
	label.text = initial_text
	label.add_theme_color_override("font_color", Color(0.91, 0.86, 0.78))
	label.add_theme_font_size_override("font_size", 13)
	return label

func _make_bar(fill_color: Color) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(270.0, 13.0)
	bar.min_value = 0.0
	bar.max_value = 100.0
	bar.value = 100.0
	bar.show_percentage = false
	var background := StyleBoxFlat.new()
	background.bg_color = Color(0.12, 0.10, 0.12)
	background.set_corner_radius_all(2)
	bar.add_theme_stylebox_override("background", background)
	var fill := StyleBoxFlat.new()
	fill.bg_color = fill_color
	fill.set_corner_radius_all(2)
	bar.add_theme_stylebox_override("fill", fill)
	return bar

func _update_hud() -> void:
	var players: Array[Node] = get_tree().get_nodes_in_group("player")
	if not players.is_empty() and is_instance_valid(players[0]):
		var player: Node = players[0]
		var player_health: int = int(player.get("health"))
		var player_max: int = maxi(1, int(player.get("max_health")))
		_player_label.text = "KAEL VARYN  |  %d / %d" % [player_health, player_max]
		_player_bar.max_value = player_max
		_player_bar.value = player_health
		var combat_stats: Dictionary = player.call("get_combat_stats")
		_stats_label.text = "ATK %d  |  DEF %d  |  RANGE %.0f" % [int(combat_stats.get("attack_power", 0)), int(combat_stats.get("defense", 0)), float(combat_stats.get("attack_range", 0.0))]
		if player.has_method("is_defeated") and bool(player.call("is_defeated")):
			_state_label.text = "FALLEN  •  THE ASHEN WASTES REMAIN"
		else:
			_state_label.text = "ASHEN WASTES  •  COMBAT ACTIVE"
		var skill_status: Dictionary = player.call("get_primary_skill_status")
		var skill_name: String = str(skill_status.get("name", "SKILL"))
		var skill_ready: bool = bool(skill_status.get("ready", false))
		var skill_cooldown: float = float(skill_status.get("cooldown", 0.0))
		if skill_ready:
			_skill_label.text = "Q  %s  |  READY" % skill_name
		else:
			_skill_label.text = "Q  %s  |  %.1fs" % [skill_name, skill_cooldown]

		var defense_status: Dictionary = player.call("get_defense_status")
		if bool(defense_status.get("dodging", false)):
			if bool(defense_status.get("invulnerable", false)):
				_defense_label.text = "DODGING  |  INVULNERABLE"
			else:
				_defense_label.text = "DODGING"
		elif bool(defense_status.get("guarding", false)):
			_defense_label.text = "GUARDING  |  60% DAMAGE REDUCTION"
		else:
			var dodge_cooldown: float = float(defense_status.get("dodge_cooldown", 0.0))
			if dodge_cooldown > 0.0:
				_defense_label.text = "DODGE  %.1fs  |  HOLD C  GUARD" % dodge_cooldown
			else:
				_defense_label.text = "SHIFT  DODGE  |  HOLD C  GUARD"
	else:
		_player_label.text = "KAEL VARYN  |  UNAVAILABLE"
		_player_bar.value = 0.0
		_stats_label.text = "STATS  |  UNAVAILABLE"
		_skill_label.text = "Q  SKILL  |  UNAVAILABLE"
		_defense_label.text = "DEFENSE  |  UNAVAILABLE"

	var enemies: Array[Node] = get_tree().get_nodes_in_group("enemies")
	var target: Node
	for enemy in enemies:
		if is_instance_valid(enemy) and not bool(enemy.call("is_defeated")):
			target = enemy
			break
	if is_instance_valid(target):
		var enemy_health: int = int(target.get("health"))
		var enemy_max: int = maxi(1, int(target.get("max_health")))
		_enemy_label.text = "ASHEN HUSK  |  %d / %d" % [enemy_health, enemy_max]
		_enemy_bar.max_value = enemy_max
		_enemy_bar.value = enemy_health
	else:
		_enemy_label.text = "ASHEN HUSK  |  DEFEATED"
		_enemy_bar.value = 0.0
