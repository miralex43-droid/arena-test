class_name InventorySlot
extends PanelContainer

signal slot_clicked

var is_equip_slot: bool = false
var equip_slot_key: String = ""
var bag_index: int = -1
var default_label: String = ""
var item_data: Variant = null

var icon_rect: TextureRect
var text_label: Label

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	if ResourceLoader.exists("res://assets/ui/slot_frame_01.png"):
		var sbt = StyleBoxTexture.new()
		sbt.texture = load("res://assets/ui/slot_frame_01.png")
		sbt.content_margin_left = 6
		sbt.content_margin_right = 6
		sbt.content_margin_top = 6
		sbt.content_margin_bottom = 6
		add_theme_stylebox_override("panel", sbt)
	else:
		var sb = StyleBoxFlat.new()
		sb.bg_color = Color(0.14, 0.12, 0.16, 0.9)
		sb.border_color = Color(0.45, 0.36, 0.24)
		sb.set_border_width_all(1)
		add_theme_stylebox_override("panel", sb)

	var center = CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	icon_rect = TextureRect.new()
	icon_rect.custom_minimum_size = Vector2(40, 40)
	icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(icon_rect)

	text_label = Label.new()
	text_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	text_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	text_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text_label.add_theme_font_size_override("font_size", 9)
	text_label.add_theme_color_override("font_color", Color(0.72, 0.68, 0.6, 0.85))
	add_child(text_label)

func set_item(data: Variant, tooltip: String = "") -> void:
	item_data = data
	if data != null and typeof(data) == TYPE_DICTIONARY:
		var icon_path = data.get("icon", "")
		if icon_path != "" and ResourceLoader.exists(icon_path):
			icon_rect.texture = load(icon_path)
			icon_rect.visible = true
			text_label.text = ""
		else:
			icon_rect.texture = null
			icon_rect.visible = false
			text_label.text = data.get("name", default_label)
		tooltip_text = tooltip
	else:
		icon_rect.texture = null
		icon_rect.visible = false
		text_label.text = default_label
		tooltip_text = ("Пустой слот: " + default_label) if default_label != "" else ""

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if event.double_click:
			slot_clicked.emit()
		elif event.shift_pressed:
			slot_clicked.emit()

func _get_drag_data(_at_position: Vector2) -> Variant:
	if item_data == null:
		return null
	var preview = TextureRect.new()
	preview.texture = icon_rect.texture
	preview.custom_minimum_size = Vector2(44, 44)
	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	set_drag_preview(preview)
	return {
		"source": "equip" if is_equip_slot else "bag",
		"slot_key": equip_slot_key,
		"bag_index": bag_index,
		"item": item_data
	}

func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	if typeof(data) != TYPE_DICTIONARY or not data.has("source"):
		return false
	if is_equip_slot:
		var it = data.get("item", null)
		if typeof(it) != TYPE_DICTIONARY:
			return false
		var it_slot = it.get("slot", "")
		if it_slot == "pants": it_slot = "legs"
		var my_slot = "legs" if equip_slot_key == "pants" else equip_slot_key
		return it_slot == my_slot
	return true

func _drop_data(_at_position: Vector2, data: Variant) -> void:
	if not has_node("/root/InventoryManager"):
		return
	var im = get_node("/root/InventoryManager")
	var src = data.get("source", "")
	if src == "bag" and not is_equip_slot:
		im.swap_backpack_slots(int(data["bag_index"]), bag_index)
	elif src == "bag" and is_equip_slot:
		im.equip_from_backpack(int(data["bag_index"]), equip_slot_key)
	elif src == "equip" and not is_equip_slot:
		im.unequip_to_backpack(str(data["slot_key"]), bag_index)
