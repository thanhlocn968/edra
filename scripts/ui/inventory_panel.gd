extends CanvasLayer
class_name InventoryPanel

const INVENTORY_ACTION: StringName = &"elyndra_inventory"

var _overlay: Control
var _panel: PanelContainer
var _summary_label: Label
var _status_label: Label
var _item_list: VBoxContainer
var _equipment_catalog: Array[EquipmentDefinition] = []
var _is_open: bool = false
var _was_tree_paused: bool = false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_load_equipment_catalog()
	_ensure_inventory_input()
	_build_panel()

func _unhandled_input(event: InputEvent) -> void:
	var key_event := event as InputEventKey
	if event.is_action_pressed(INVENTORY_ACTION) and (key_event == null or not key_event.echo):
		if _is_open:
			_close_inventory()
		else:
			_open_inventory()
		get_viewport().set_input_as_handled()
		return

	if _is_open and event.is_action_pressed("ui_cancel"):
		_close_inventory()
		get_viewport().set_input_as_handled()

func _load_equipment_catalog() -> void:
	var sword_cane := load("res://resources/equipment/kael_sword_cane.tres") as EquipmentDefinition
	var trench_coat := load("res://resources/equipment/victorian_trench_coat.tres") as EquipmentDefinition
	if sword_cane != null:
		_equipment_catalog.append(sword_cane)
	if trench_coat != null:
		_equipment_catalog.append(trench_coat)

func _ensure_inventory_input() -> void:
	if not InputMap.has_action(INVENTORY_ACTION):
		InputMap.add_action(INVENTORY_ACTION)
	if InputMap.action_get_events(INVENTORY_ACTION).is_empty():
		var key_event := InputEventKey.new()
		key_event.physical_keycode = KEY_I
		InputMap.action_add_event(INVENTORY_ACTION, key_event)

func _build_panel() -> void:
	_overlay = Control.new()
	_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_overlay)

	var dimmer := ColorRect.new()
	dimmer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dimmer.color = Color(0.015, 0.012, 0.02, 0.78)
	dimmer.mouse_filter = Control.MOUSE_FILTER_STOP
	_overlay.add_child(dimmer)

	_panel = PanelContainer.new()
	_panel.set_anchors_preset(Control.PRESET_CENTER)
	_panel.offset_left = -230.0
	_panel.offset_top = -260.0
	_panel.offset_right = 230.0
	_panel.offset_bottom = 260.0
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.055, 0.045, 0.06, 0.98)
	panel_style.border_color = Color(0.48, 0.34, 0.27, 1.0)
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(5)
	panel_style.content_margin_left = 18.0
	panel_style.content_margin_right = 18.0
	panel_style.content_margin_top = 16.0
	panel_style.content_margin_bottom = 16.0
	_panel.add_theme_stylebox_override("panel", panel_style)
	_overlay.add_child(_panel)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	_panel.add_child(column)

	var heading := HBoxContainer.new()
	column.add_child(heading)

	var title := Label.new()
	title.text = "INVENTORY"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color(0.94, 0.87, 0.75))
	heading.add_child(title)

	var save_button := Button.new()
	save_button.text = "SAVE"
	save_button.focus_mode = Control.FOCUS_NONE
	save_button.pressed.connect(_on_save_pressed)
	heading.add_child(save_button)

	var load_button := Button.new()
	load_button.text = "LOAD"
	load_button.focus_mode = Control.FOCUS_NONE
	load_button.pressed.connect(_on_load_pressed)
	heading.add_child(load_button)

	var close_button := Button.new()
	close_button.text = "CLOSE  [I / ESC]"
	close_button.focus_mode = Control.FOCUS_NONE
	close_button.pressed.connect(_close_inventory)
	heading.add_child(close_button)

	_summary_label = Label.new()
	_summary_label.add_theme_font_size_override("font_size", 12)
	_summary_label.add_theme_color_override("font_color", Color(0.72, 0.66, 0.60))
	column.add_child(_summary_label)

	_status_label = Label.new()
	_status_label.text = "LOCAL SAVE  |  OFFLINE"
	_status_label.add_theme_font_size_override("font_size", 10)
	_status_label.add_theme_color_override("font_color", Color(0.62, 0.68, 0.61))
	column.add_child(_status_label)

	var separator := HSeparator.new()
	column.add_child(separator)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.custom_minimum_size = Vector2(0.0, 350.0)
	column.add_child(scroll)

	_item_list = VBoxContainer.new()
	_item_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_item_list.add_theme_constant_override("separation", 8)
	scroll.add_child(_item_list)

	_overlay.visible = false

func _open_inventory() -> void:
	var player := _find_player()
	if player == null:
		return
	if player.has_method("is_defeated") and bool(player.call("is_defeated")):
		return

	_was_tree_paused = get_tree().paused
	get_tree().paused = true
	_is_open = true
	_overlay.visible = true
	_refresh_inventory()

func _close_inventory() -> void:
	if not _is_open:
		return
	_is_open = false
	_overlay.visible = false
	get_tree().paused = _was_tree_paused

func _on_save_pressed() -> void:
	var player := _find_player()
	var manager := _find_save_manager()
	if player == null or manager == null:
		_status_label.text = "SAVE FAILED  |  SERVICE UNAVAILABLE"
		return
	var success: bool = bool(manager.call("save_player", player))
	_status_label.text = "SAVED LOCALLY" if success else "SAVE FAILED  |  CHECK STORAGE"

func _on_load_pressed() -> void:
	var player := _find_player()
	var manager := _find_save_manager()
	if player == null or manager == null:
		_status_label.text = "LOAD FAILED  |  SERVICE UNAVAILABLE"
		return
	var success: bool = bool(manager.call("load_player", player))
	_status_label.text = "LOADED LOCAL SAVE" if success else "NO VALID SAVE FOUND"
	if success:
		_refresh_inventory()

func _find_save_manager() -> Node:
	var managers: Array[Node] = get_tree().get_nodes_in_group("save_manager")
	if managers.is_empty() or not is_instance_valid(managers[0]):
		return null
	return managers[0]

func _refresh_inventory() -> void:
	for child in _item_list.get_children():
		_item_list.remove_child(child)
		child.queue_free()

	var player := _find_player()
	if player == null:
		_summary_label.text = "PLAYER DATA UNAVAILABLE"
		return

	var inventory: InventoryState = player.get("inventory") as InventoryState
	if inventory == null:
		_summary_label.text = "INVENTORY NOT INITIALIZED"
		return

	_summary_label.text = "%d UNIQUE ITEMS  |  %d TOTAL" % [
		inventory.get_unique_item_count(),
		inventory.get_total_item_count()
	]

	var item_ids: PackedStringArray = inventory.get_item_ids()
	if item_ids.is_empty():
		var empty_label := Label.new()
		empty_label.text = "Your inventory is empty."
		empty_label.add_theme_color_override("font_color", Color(0.72, 0.66, 0.60))
		_item_list.add_child(empty_label)
		return

	for item_id in item_ids:
		_add_inventory_row(player, inventory, StringName(item_id))

func _add_inventory_row(player: Node, inventory: InventoryState, item_id: StringName) -> void:
	var item_definition := _find_equipment(item_id)
	var row := PanelContainer.new()
	var row_style := StyleBoxFlat.new()
	row_style.bg_color = Color(0.10, 0.08, 0.10, 0.96)
	row_style.border_color = Color(0.25, 0.21, 0.22, 1.0)
	row_style.set_border_width_all(1)
	row_style.set_corner_radius_all(3)
	row_style.content_margin_left = 10.0
	row_style.content_margin_right = 10.0
	row_style.content_margin_top = 8.0
	row_style.content_margin_bottom = 8.0
	row.add_theme_stylebox_override("panel", row_style)
	_item_list.add_child(row)

	var contents := HBoxContainer.new()
	contents.add_theme_constant_override("separation", 10)
	row.add_child(contents)

	var details := VBoxContainer.new()
	details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	contents.add_child(details)

	var item_title := Label.new()
	item_title.text = item_definition.display_name if item_definition != null else _format_unknown_item_name(item_id)
	item_title.add_theme_font_size_override("font_size", 14)
	item_title.add_theme_color_override("font_color", Color(0.91, 0.84, 0.73))
	details.add_child(item_title)

	var quantity_label := Label.new()
	quantity_label.text = _build_item_subtitle(item_definition, inventory.get_quantity(item_id), player)
	quantity_label.add_theme_font_size_override("font_size", 11)
	quantity_label.add_theme_color_override("font_color", Color(0.68, 0.64, 0.62))
	details.add_child(quantity_label)

	if item_definition != null:
		var action_button := Button.new()
		action_button.focus_mode = Control.FOCUS_NONE
		var equipped: bool = _is_equipped(player, item_definition)
		action_button.text = "UNEQUIP" if equipped else "EQUIP"
		action_button.pressed.connect(_on_equipment_action.bind(item_definition))
		contents.add_child(action_button)

func _build_item_subtitle(item: EquipmentDefinition, quantity: int, player: Node) -> String:
	if item == null:
		return "OWNED  x%d" % quantity

	var parts := PackedStringArray()
	match item.slot:
		EquipmentDefinition.Slot.WEAPON:
			parts.append("WEAPON")
		EquipmentDefinition.Slot.ARMOR:
			parts.append("ARMOR")
		EquipmentDefinition.Slot.ACCESSORY:
			parts.append("ACCESSORY")
	if item.attack_power_bonus != 0:
		parts.append("%+d ATK" % item.attack_power_bonus)
	if item.defense_bonus != 0:
		parts.append("%+d DEF" % item.defense_bonus)
	if item.max_health_bonus != 0:
		parts.append("%+d MAX HP" % item.max_health_bonus)
	if item.attack_range_bonus != 0.0:
		parts.append("%+.0f RANGE" % item.attack_range_bonus)
	if item.move_speed_bonus != 0.0:
		parts.append("%+.0f SPEED" % item.move_speed_bonus)
	parts.append("OWNED x%d" % quantity)
	if _is_equipped(player, item):
		parts.append("EQUIPPED")
	return "  |  ".join(parts)

func _on_equipment_action(item: EquipmentDefinition) -> void:
	var player := _find_player()
	if player == null or item == null:
		return
	if _is_equipped(player, item):
		player.call("unequip_slot", item.slot)
	else:
		player.call("equip_item", item)
	_refresh_inventory()

func _is_equipped(player: Node, item: EquipmentDefinition) -> bool:
	var loadout: EquipmentLoadout = player.get("starting_equipment") as EquipmentLoadout
	if loadout == null:
		return false
	for equipped_item in loadout.get_equipped_items():
		if equipped_item != null and equipped_item.item_id == item.item_id:
			return true
	return false

func _find_equipment(item_id: StringName) -> EquipmentDefinition:
	for item in _equipment_catalog:
		if item != null and item.item_id == item_id:
			return item
	return null

func _format_unknown_item_name(item_id: StringName) -> String:
	return String(item_id).replace("_", " ").capitalize()

func _find_player() -> Node:
	var players: Array[Node] = get_tree().get_nodes_in_group("player")
	if players.is_empty() or not is_instance_valid(players[0]):
		return null
	return players[0]
