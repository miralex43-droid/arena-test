class_name InventoryWindow
extends PanelContainer

var equip_slots: Dictionary = {}
var bag_slots: Array[InventorySlot] = []
var stats_summary_label: Label
var dragging: bool = false
var drag_offset: Vector2 = Vector2.ZERO

func _ready() -> void:
	_setup_ui()
	if has_node("/root/InventoryManager"):
		var im = get_node("/root/InventoryManager")
		if im.has_signal("gear_changed"):
			im.gear_changed.connect(func(_s, _d): _refresh_ui())
		if im.has_signal("backpack_updated"):
			im.backpack_updated.connect(_refresh_ui)
	if has_node("/root/PlayerData"):
		get_node("/root/PlayerData").stats_changed.connect(_refresh_ui)
	_refresh_ui()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			dragging = true
			drag_offset = get_global_mouse_position() - global_position
		else:
			dragging = false
	elif event is InputEventMouseMotion and dragging:
		global_position = get_global_mouse_position() - drag_offset

func _setup_ui() -> void:
	custom_minimum_size = Vector2(435, 610)

	var frame_path = "res://assets/ui/window_frame_clean.png"
	if not ResourceLoader.exists(frame_path):
		frame_path = "res://assets/ui/window_frame.png"

	if ResourceLoader.exists(frame_path):
		var sbt = StyleBoxTexture.new()
		sbt.texture = load(frame_path)
		sbt.texture_margin_left = 44
		sbt.texture_margin_top = 72
		sbt.texture_margin_right = 44
		sbt.texture_margin_bottom = 54
		sbt.content_margin_left = 38
		sbt.content_margin_top = 68
		sbt.content_margin_right = 38
		sbt.content_margin_bottom = 48
		add_theme_stylebox_override("panel", sbt)

	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	add_child(vbox)

	var top_bar = HBoxContainer.new()
	vbox.add_child(top_bar)

	var title = Label.new()
	title.text = "СНАРЯЖЕНИЕ И РЮКЗАК"
	title.add_theme_font_size_override("font_size", 13)
	title.add_theme_color_override("font_color", Color(0.95, 0.82, 0.45))
	top_bar.add_child(title)

	var spacer = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_bar.add_child(spacer)

	var close_btn = Button.new()
	close_btn.text = "X"
	close_btn.custom_minimum_size = Vector2(24, 24)
	close_btn.pressed.connect(func(): visible = false)
	top_bar.add_child(close_btn)

	stats_summary_label = Label.new()
	stats_summary_label.add_theme_font_size_override("font_size", 11)
	stats_summary_label.add_theme_color_override("font_color", Color(0.82, 0.9, 0.78))
	vbox.add_child(stats_summary_label)

	vbox.add_child(HSeparator.new())

	# Схема куклы персонажа (3 колонки x 4 ряда):
	# Ряд 0: [пусто]  | Голова | Амулет
	# Ряд 1: Оружие   | Торс   | Щит
	# Ряд 2: Наручи   | Штаны  | Пояс
	# Ряд 3: [пусто]  | Сапоги | Котомка
	var doll_center = CenterContainer.new()
	vbox.add_child(doll_center)

	var eq_grid = GridContainer.new()
	eq_grid.columns = 3
	eq_grid.add_theme_constant_override("h_separation", 14)
	eq_grid.add_theme_constant_override("v_separation", 6)
	doll_center.add_child(eq_grid)

	var doll_layout = [
		["", ""], ["helmet", "Голова"], ["amulet", "Амулет"],
		["weapon", "Оружие"], ["chest", "Торс"], ["shield", "Щит"],
		["gloves", "Наручи"], ["legs", "Штаны"], ["belt", "Пояс"],
		["", ""], ["boots", "Сапоги"], ["bag", "Котомка"]
	]

	for entry in doll_layout:
		var slot_key: String = entry[0]
		var slot_title: String = entry[1]
		if slot_key == "":
			var empty_ctrl = Control.new()
			empty_ctrl.custom_minimum_size = Vector2(56, 56)
			eq_grid.add_child(empty_ctrl)
		else:
			var slot = InventorySlot.new()
			slot.custom_minimum_size = Vector2(56, 56)
			slot.is_equip_slot = true
			slot.equip_slot_key = slot_key
			slot.default_label = slot_title
			slot.slot_clicked.connect(func(): _on_equip_slot_clicked(slot_key))
			eq_grid.add_child(slot)
			equip_slots[slot_key] = slot

	vbox.add_child(HSeparator.new())

	var bag_title = Label.new()
	bag_title.text = "Рюкзак (перетащите или 2x клик — надеть/выпить):"
	bag_title.add_theme_font_size_override("font_size", 10)
	bag_title.add_theme_color_override("font_color", Color(0.85, 0.8, 0.65))
	vbox.add_child(bag_title)

	var bag_center = CenterContainer.new()
	vbox.add_child(bag_center)

	var bag_grid = GridContainer.new()
	bag_grid.columns = 6
	bag_grid.add_theme_constant_override("h_separation", 5)
	bag_grid.add_theme_constant_override("v_separation", 5)
	bag_center.add_child(bag_grid)

	bag_slots.clear()
	for i in range(18):
		var slot = InventorySlot.new()
		slot.custom_minimum_size = Vector2(52, 52)
		slot.is_equip_slot = false
		slot.bag_index = i
		var idx = i
		slot.slot_clicked.connect(func(): _on_bag_slot_clicked(idx))
		bag_grid.add_child(slot)
		bag_slots.append(slot)

func _on_equip_slot_clicked(slot_key: String) -> void:
	if has_node("/root/InventoryManager"):
		get_node("/root/InventoryManager").unequip_gear(slot_key)

func _on_bag_slot_clicked(idx: int) -> void:
	if has_node("/root/InventoryManager"):
		get_node("/root/InventoryManager").equip_from_backpack(idx)

func _refresh_ui() -> void:
	if not has_node("/root/InventoryManager"):
		return
	var im = get_node("/root/InventoryManager")
	var pd = get_node_or_null("/root/PlayerData")
	if stats_summary_label and pd:
		stats_summary_label.text = "Атака: %d  |  Защита: %d  |  Точность: %d%%" % [pd.total_attack, pd.total_defense, pd.total_accuracy]

	var gear_dict = im.equipped_gear if "equipped_gear" in im else {}
	for slot_key in equip_slots.keys():
		var it = gear_dict.get(slot_key, null)
		var tip = _format_item_tooltip(it) if (it != null and typeof(it) == TYPE_DICTIONARY) else ""
		equip_slots[slot_key].set_item(it, tip)

	var items = im.backpack if "backpack" in im else []
	for i in range(bag_slots.size()):
		var it = items[i] if i < items.size() else null
		var tip = _format_item_tooltip(it) if (it != null and typeof(it) == TYPE_DICTIONARY) else ""
		bag_slots[i].set_item(it, tip)

func _format_item_tooltip(item: Dictionary) -> String:
	var lines: Array[String] = []
	lines.append(item.get("name", "Предмет"))
	if item.has("attack"): lines.append("Атака: +%s" % str(item["attack"]))
	if item.has("defense"): lines.append("Защита: +%s" % str(item["defense"]))
	if item.has("hp_bonus"): lines.append("Здоровье: +%s HP" % str(item["hp_bonus"]))
	if item.has("heal"): lines.append("Восстанавливает: +%s HP" % str(item["heal"]))
	if item.has("mana"): lines.append("Восстанавливает: +%s MP" % str(item["mana"]))
	if item.has("capacity"): lines.append("Слотов рюкзака: +%s" % str(item["capacity"]))
	return "\n".join(lines)
