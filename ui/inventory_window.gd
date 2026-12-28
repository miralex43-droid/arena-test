class_name InventoryWindow
extends PanelContainer

var equip_slots: Dictionary = {}
var bag_buttons: Array[Button] = []
var bag_grid: GridContainer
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
	custom_minimum_size = Vector2(390, 460)

	var frame_path = "res://assets/ui/window_frame_clean.png"
	if not ResourceLoader.exists(frame_path):
		frame_path = "res://assets/ui/window_frame.png"

	if ResourceLoader.exists(frame_path):
		var sbt = StyleBoxTexture.new()
		sbt.texture = load(frame_path)
		sbt.texture_margin_left = 28
		sbt.texture_margin_top = 32
		sbt.texture_margin_right = 28
		sbt.texture_margin_bottom = 28
		sbt.content_margin_left = 22
		sbt.content_margin_top = 24
		sbt.content_margin_right = 22
		sbt.content_margin_bottom = 20
		add_theme_stylebox_override("panel", sbt)

	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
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

	var eq_title = Label.new()
	eq_title.text = "Надетая экипировка (клик — снять):"
	eq_title.add_theme_font_size_override("font_size", 11)
	vbox.add_child(eq_title)

	var eq_grid = GridContainer.new()
	eq_grid.columns = 5
	eq_grid.add_theme_constant_override("h_separation", 6)
	eq_grid.add_theme_constant_override("v_separation", 6)
	vbox.add_child(eq_grid)

	var slot_tex = load("res://assets/ui/slot_frame_01.png") if ResourceLoader.exists("res://assets/ui/slot_frame_01.png") else null

	var slots = ["weapon", "shield", "helmet", "chest", "pants", "boots", "amulet", "belt", "gloves", "bag"]
	var slot_names = {
		"weapon": "Оружие", "shield": "Щит", "helmet": "Шлем", "chest": "Броня",
		"pants": "Штаны", "boots": "Сапоги", "amulet": "Амулет", "belt": "Пояс",
		"gloves": "Перчатки", "bag": "Сумка"
	}

	for s in slots:
		var btn = Button.new()
		btn.custom_minimum_size = Vector2(60, 60)
		btn.text = slot_names[s]
		btn.expand_icon = true
		btn.add_theme_font_size_override("font_size", 9)
		if slot_tex:
			var sbt = StyleBoxTexture.new()
			sbt.texture = slot_tex
			sbt.content_margin_left = 6
			sbt.content_margin_right = 6
			sbt.content_margin_top = 6
			sbt.content_margin_bottom = 6
			btn.add_theme_stylebox_override("normal", sbt)
			btn.add_theme_stylebox_override("hover", sbt)
			btn.add_theme_stylebox_override("pressed", sbt)
		btn.pressed.connect(func(): _on_equip_slot_clicked(s))
		eq_grid.add_child(btn)
		equip_slots[s] = btn

	vbox.add_child(HSeparator.new())

	var bag_title = Label.new()
	bag_title.text = "Рюкзак (клик — надеть / выпить):"
	bag_title.add_theme_font_size_override("font_size", 11)
	vbox.add_child(bag_title)

	bag_grid = GridContainer.new()
	bag_grid.columns = 6
	bag_grid.add_theme_constant_override("h_separation", 5)
	bag_grid.add_theme_constant_override("v_separation", 5)
	vbox.add_child(bag_grid)

	bag_buttons.clear()
	for i in range(18):
		var slot = Button.new()
		slot.custom_minimum_size = Vector2(52, 52)
		slot.expand_icon = true
		slot.add_theme_font_size_override("font_size", 8)
		if slot_tex:
			var sbt = StyleBoxTexture.new()
			sbt.texture = slot_tex
			sbt.content_margin_left = 5
			sbt.content_margin_right = 5
			sbt.content_margin_top = 5
			sbt.content_margin_bottom = 5
			slot.add_theme_stylebox_override("normal", sbt)
			slot.add_theme_stylebox_override("hover", sbt)
			slot.add_theme_stylebox_override("pressed", sbt)
		var idx = i
		slot.pressed.connect(func(): _on_bag_slot_clicked(idx))
		bag_grid.add_child(slot)
		bag_buttons.append(slot)

func _on_equip_slot_clicked(slot: String) -> void:
	if has_node("/root/InventoryManager"):
		get_node("/root/InventoryManager").unequip_gear(slot)

func _on_bag_slot_clicked(idx: int) -> void:
	if not has_node("/root/InventoryManager"):
		return
	var im = get_node("/root/InventoryManager")
	if idx < im.backpack.size() and im.backpack[idx] != null and typeof(im.backpack[idx]) == TYPE_DICTIONARY:
		im.equip_gear(im.backpack[idx])

func _refresh_ui() -> void:
	if not has_node("/root/InventoryManager"):
		return
	var im = get_node("/root/InventoryManager")
	var pd = get_node_or_null("/root/PlayerData")
	if stats_summary_label and pd:
		stats_summary_label.text = "Атака: %d  |  Защита: %d  |  Точность: %d%%" % [pd.total_attack, pd.total_defense, pd.total_accuracy]

	var gear_dict = im.equipped_gear if "equipped_gear" in im else {}
	var default_labels = {
		"weapon": "Оружие", "shield": "Щит", "helmet": "Шлем", "chest": "Броня",
		"pants": "Штаны", "boots": "Сапоги", "amulet": "Амулет", "belt": "Пояс",
		"gloves": "Перчатки", "bag": "Сумка"
	}

	for slot in equip_slots.keys():
		var key = "legs" if (slot == "pants" and not gear_dict.has("pants")) else slot
		var it = gear_dict.get(key, null)
		var btn: Button = equip_slots[slot]
		if it and typeof(it) == TYPE_DICTIONARY:
			var icon_path = it.get("icon", "")
			if icon_path != "" and ResourceLoader.exists(icon_path):
				btn.icon = load(icon_path)
				btn.text = ""
			else:
				btn.icon = null
				btn.text = it.get("name", default_labels[slot])
			btn.tooltip_text = _format_item_tooltip(it)
		else:
			btn.icon = null
			btn.text = default_labels.get(slot, slot)
			btn.tooltip_text = "Пустой слот: " + default_labels.get(slot, slot)

	var items = im.backpack if "backpack" in im else []
	for i in range(bag_buttons.size()):
		var btn = bag_buttons[i]
		if i < items.size() and items[i] != null and typeof(items[i]) == TYPE_DICTIONARY:
			var it = items[i]
			var icon_path = it.get("icon", "")
			if icon_path != "" and ResourceLoader.exists(icon_path):
				btn.icon = load(icon_path)
				btn.text = ""
			else:
				btn.icon = null
				btn.text = it.get("name", "")
			btn.tooltip_text = _format_item_tooltip(it)
		else:
			btn.icon = null
			btn.text = ""
			btn.tooltip_text = ""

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
