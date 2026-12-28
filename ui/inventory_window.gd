class_name InventoryWindow
extends PanelContainer

var grid_container: GridContainer
var gear_box: VBoxContainer
var dragging: bool = false
var drag_offset: Vector2 = Vector2.ZERO

func _ready() -> void:
	_setup_ui()
	if has_node("/root/InventoryManager"):
		var inv = get_node("/root/InventoryManager")
		inv.backpack_updated.connect(_refresh_items)
		inv.backpack_capacity_changed.connect(_rebuild_slots)
		inv.gear_changed.connect(func(_s, _i): _refresh_gear())
	_rebuild_slots(12)
	_refresh_gear()

func _setup_ui() -> void:
	custom_minimum_size = Vector2(340, 380)
	visible = false
	var sb = StyleBoxFlat.new()
	sb.bg_color = Color(0.09, 0.08, 0.11, 0.95)
	sb.border_width_left = 2
	sb.border_width_top = 2
	sb.border_width_right = 2
	sb.border_width_bottom = 2
	sb.border_color = Color(0.5, 0.42, 0.28)
	sb.corner_radius_top_left = 6
	sb.corner_radius_top_right = 6
	sb.corner_radius_bottom_right = 6
	sb.corner_radius_bottom_left = 6
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	add_theme_stylebox_override("panel", sb)

	var main_vbox = VBoxContainer.new()
	add_child(main_vbox)

	var head = HBoxContainer.new()
	main_vbox.add_child(head)

	var title = Label.new()
	title.text = "Инвентарь и снаряжение"
	title.add_theme_font_size_override("font_size", 13)
	title.add_theme_color_override("font_color", Color(0.9, 0.85, 0.7))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)

	var close_btn = Button.new()
	close_btn.text = "X"
	close_btn.pressed.connect(func(): visible = false)
	head.add_child(close_btn)

	var split = HBoxContainer.new()
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_vbox.add_child(split)

	gear_box = VBoxContainer.new()
	gear_box.custom_minimum_size = Vector2(110, 0)
	split.add_child(gear_box)

	var scroll = ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	split.add_child(scroll)

	grid_container = GridContainer.new()
	grid_container.columns = 4
	grid_container.add_theme_constant_override("h_separation", 4)
	grid_container.add_theme_constant_override("v_separation", 4)
	scroll.add_child(grid_container)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				dragging = true
				drag_offset = get_global_mouse_position() - global_position
			else:
				dragging = false
	elif event is InputEventMouseMotion and dragging:
		global_position = get_global_mouse_position() - drag_offset

func _rebuild_slots(cap: int) -> void:
	if not grid_container:
		return
	for c in grid_container.get_children():
		c.queue_free()
	for i in range(cap):
		var btn = Button.new()
		btn.custom_minimum_size = Vector2(44, 44)
		btn.pressed.connect(func(): _on_item_clicked(i))
		grid_container.add_child(btn)
	_refresh_items()

func _refresh_items() -> void:
	if not grid_container or not has_node("/root/InventoryManager"):
		return
	var inv = get_node("/root/InventoryManager")
	var children = grid_container.get_children()
	for i in range(children.size()):
		var btn = children[i] as Button
		if i < inv.backpack.size():
			var item = inv.backpack[i]
			btn.text = item.get("name", "").substr(0, 3)
			btn.tooltip_text = "%s\nСлот: %s" % [item.get("name", ""), item.get("slot", "")]
		else:
			btn.text = ""
			btn.tooltip_text = "Пусто"

func _refresh_gear() -> void:
	if not gear_box or not has_node("/root/InventoryManager"):
		return
	for c in gear_box.get_children():
		c.queue_free()
	var inv = get_node("/root/InventoryManager")
	for slot_type in inv.equipped_gear:
		var item = inv.equipped_gear[slot_type]
		var btn = Button.new()
		btn.custom_minimum_size = Vector2(100, 24)
		btn.add_theme_font_size_override("font_size", 10)
		if item != null:
			btn.text = "%s: %s" % [slot_type.substr(0, 3), item.get("name", "").substr(0, 5)]
			btn.pressed.connect(func(): inv.unequip_gear(slot_type))
		else:
			btn.text = "%s: [Пусто]" % slot_type.substr(0, 3)
		gear_box.add_child(btn)

func _on_item_clicked(idx: int) -> void:
	if not has_node("/root/InventoryManager"):
		return
	var inv = get_node("/root/InventoryManager")
	if idx < inv.backpack.size():
		var item = inv.backpack[idx]
		if item.get("slot", "") == "consumable":
			if has_node("/root/PlayerData"):
				var pd = get_node("/root/PlayerData")
				if item.has("heal"): pd.heal(item["heal"])
				if item.has("mana"): pd.restore_mp(item["mana"])
			inv.backpack.remove_at(idx)
			inv.backpack_updated.emit()
		else:
			inv.equip_gear(item)
