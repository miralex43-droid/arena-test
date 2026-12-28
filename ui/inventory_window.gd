class_name InventoryWindow
extends PanelContainer

var equip_slots: Dictionary = {}
var bag_buttons: Array[Button] = []
var bag_grid: GridContainer

func _ready() -> void:
	_setup_ui()
	if has_node("/root/InventoryManager"):
		var im = get_node("/root/InventoryManager")
		if im.has_signal("gear_changed"):
			im.gear_changed.connect(func(_s, _d): _refresh_ui())
		if im.has_signal("backpack_updated"):
			im.backpack_updated.connect(_refresh_ui)
		if im.has_signal("inventory_changed"):
			im.inventory_changed.connect(_refresh_ui)
	_refresh_ui()

func _setup_ui() -> void:
	custom_minimum_size = Vector2(380, 440)

	if ResourceLoader.exists("res://assets/ui/window_frame.png"):
		var sbt = StyleBoxTexture.new()
		sbt.texture = load("res://assets/ui/window_frame.png")
		sbt.texture_margin_left = 18
		sbt.texture_margin_top = 22
		sbt.texture_margin_right = 18
		sbt.texture_margin_bottom = 22
		sbt.content_margin_left = 16
		sbt.content_margin_top = 18
		sbt.content_margin_right = 16
		sbt.content_margin_bottom = 16
		add_theme_stylebox_override("panel", sbt)
	else:
		var sb = StyleBoxFlat.new()
		sb.bg_color = Color(0.08, 0.08, 0.11, 0.95)
		sb.border_width_left = 2
		sb.border_width_top = 2
		sb.border_width_right = 2
		sb.border_width_bottom = 2
		sb.border_color = Color(0.6, 0.5, 0.3)
		sb.corner_radius_top_left = 8
		sb.corner_radius_top_right = 8
		sb.corner_radius_bottom_right = 8
		sb.corner_radius_bottom_left = 8
		sb.content_margin_left = 14
		sb.content_margin_top = 12
		sb.content_margin_right = 14
		sb.content_margin_bottom = 12
		add_theme_stylebox_override("panel", sb)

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

	vbox.add_child(HSeparator.new())

	# Секция экипировки
	var eq_title = Label.new()
	eq_title.text = "Экипировка:"
	eq_title.add_theme_font_size_override("font_size", 11)
	vbox.add_child(eq_title)

	var eq_grid = GridContainer.new()
	eq_grid.columns = 5
	eq_grid.add_theme_constant_override("h_separation", 6)
	eq_grid.add_theme_constant_override("v_separation", 6)
	vbox.add_child(eq_grid)

	var slot_tex = null
	if ResourceLoader.exists("res://assets/ui/slot_frame_01.png"):
		slot_tex = load("res://assets/ui/slot_frame_01.png")

	var slots = ["weapon", "shield", "helmet", "chest", "pants", "boots", "amulet", "belt", "gloves", "bag"]
	var slot_names = {
		"weapon": "Оружие", "shield": "Щит", "helmet": "Шлем", "chest": "Броня",
		"pants": "Штаны", "boots": "Сапоги", "amulet": "Амулет", "belt": "Пояс",
		"gloves": "Перчатки", "bag": "Сумка"
	}

	for s in slots:
		var btn = Button.new()
		btn.custom_minimum_size = Vector2(52, 52)
		btn.text = slot_names[s]
		btn.add_theme_font_size_override("font_size", 9)
		if slot_tex:
			var sbt = StyleBoxTexture.new()
			sbt.texture = slot_tex
			btn.add_theme_stylebox_override("normal", sbt)
		eq_grid.add_child(btn)
		equip_slots[s] = btn

	vbox.add_child(HSeparator.new())

	# Секция рюкзака
	var bag_title = Label.new()
	bag_title.text = "Рюкзак:"
	bag_title.add_theme_font_size_override("font_size", 11)
	vbox.add_child(bag_title)

	bag_grid = GridContainer.new()
	bag_grid.columns = 6
	bag_grid.add_theme_constant_override("h_separation", 4)
	bag_grid.add_theme_constant_override("v_separation", 4)
	vbox.add_child(bag_grid)

	bag_buttons.clear()
	for i in range(18):
		var slot = Button.new()
		slot.custom_minimum_size = Vector2(48, 48)
		slot.add_theme_font_size_override("font_size", 8)
		if slot_tex:
			var sbt = StyleBoxTexture.new()
			sbt.texture = slot_tex
			slot.add_theme_stylebox_override("normal", sbt)
		bag_grid.add_child(slot)
		bag_buttons.append(slot)

func _refresh_ui() -> void:
	if not has_node("/root/InventoryManager"):
		return
	var im = get_node("/root/InventoryManager")
	
	var gear_dict = {}
	if "equipped_gear" in im:
		gear_dict = im.equipped_gear
	elif "equipped" in im:
		gear_dict = im.equipped
		
	var default_labels = {
		"weapon": "Оружие", "shield": "Щит", "helmet": "Шлем", "chest": "Броня",
		"pants": "Штаны", "boots": "Сапоги", "amulet": "Амулет", "belt": "Пояс",
		"gloves": "Перчатки", "bag": "Сумка"
	}
	
	for slot in equip_slots.keys():
		var key = slot
		if not gear_dict.has(key) and slot == "pants" and gear_dict.has("legs"):
			key = "legs"
			
		var it = gear_dict.get(key, null)
		if it and typeof(it) == TYPE_DICTIONARY:
			equip_slots[slot].text = it.get("name", default_labels[slot])
			equip_slots[slot].tooltip_text = _format_item_tooltip(it)
		else:
			equip_slots[slot].text = default_labels.get(slot, slot)
			equip_slots[slot].tooltip_text = ""

	var items = []
	if "backpack" in im:
		items = im.backpack
	
	for i in range(bag_buttons.size()):
		if i < items.size() and items[i] != null and typeof(items[i]) == TYPE_DICTIONARY:
			var it = items[i]
			bag_buttons[i].text = it.get("name", "")
			bag_buttons[i].tooltip_text = _format_item_tooltip(it)
		else:
			bag_buttons[i].text = ""
			bag_buttons[i].tooltip_text = ""

func _format_item_tooltip(item: Dictionary) -> String:
	var lines: Array[String] = []
	lines.append(item.get("name", "Предмет"))
	if item.has("attack"): lines.append("Атака: +%s" % str(item["attack"]))
	if item.has("defense"): lines.append("Защита: +%s" % str(item["defense"]))
	if item.has("hp_bonus"): lines.append("HP: +%s" % str(item["hp_bonus"]))
	if item.has("heal"): lines.append("Лечит: %s HP" % str(item["heal"]))
	if item.has("mana"): lines.append("Мана: +%s MP" % str(item["mana"]))
	if item.has("capacity"): lines.append("Слотов рюкзака: +%s" % str(item["capacity"]))
	return "\n".join(lines)
