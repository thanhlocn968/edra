extends CanvasLayer

@onready var overlay: ColorRect = $Overlay
@onready var retry_button: Button = $Overlay/CenterContainer/VBoxContainer/RetryButton

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	overlay.hide()
	retry_button.pressed.connect(_on_retry_pressed)
	call_deferred("_connect_player_defeat_signal")

func _connect_player_defeat_signal() -> void:
	var players: Array[Node] = get_tree().get_nodes_in_group("player")
	if players.is_empty():
		push_warning("GameOverUI could not find a player in the player group.")
		return
	var player: Node = players[0]
	if player.has_signal("defeated"):
		player.connect("defeated", Callable(self, "show_game_over"))

func show_game_over() -> void:
	overlay.show()
	get_tree().paused = true

func _on_retry_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()
