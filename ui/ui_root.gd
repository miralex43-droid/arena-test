extends CanvasLayer
class_name UIRoot

var hp_bar: ProgressBar
var mp_bar: ProgressBar
var hp_label: Label
var mp_label: Label
var battle_log: RichTextLabel

var stats_window: Panel
var inventory_window: Panel
var rank_label: Label
var skill_ui_elements = {}

func _ready() -> void:
	setup_hud()
	setup_bottom_buttons()
	setup_stats_window()
	setup_inventory_window()

	# Подключение сигналов менеджеров
	if has_node("/root/PlayerData"):
		var pd = get_node("/root/PlayerData")
		pd.hp_changed.connect(_on_hp_changed)
		pd.mp_changed.connect(_on_mp_changed)
		_on_hp_changed(pd.hp, pd.max_hp)
		_on_mp_changed(pd.mp, pd.max_mp)

	if has_node("/root/SkillManager"):
		var sm = get_node("/root/SkillManager")
		sm.skill_updated.connect(_on_skill_updated)
		sm.rank_updated.connect(_on_rank_updated)
		sm.update_player_rank()
		for k in sm.skills.keys():
			_on_skill_updated(k)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_C:
			stats_window.visible = !stats_window.visible
		elif event.keycode == KEY_I:
			inventory_window.visible = !inventory_window.visible

func setup_hud() -> void:
	var hud_panel = Panel.new()
	hud_panel.position = Vector2(16, 16)
	hud_panel.custom_minimum_size = Vector2(220, 64)
	add_child(hud_panel)

	var vbox = VBoxContainer.new()
	vbox.position = Vector2(8, 6)
	hud_panel.add_child(vbox)

	hp_bar = ProgressBar.new()
	hp_bar.custom_minimum_size = Vector2(204, 22)
	hp_bar.show_percentage = false
	hp_label = Label.new()
	hp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hp_bar.add_child(hp_label)
	vbox.add_child(hp_bar)

	mp_bar = ProgressBar.new()
	mp_bar.custom_minimum_size = Vector2(204, 22)
	mp_bar.show_percentage = false
	mp_label = Label.new()
	mp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mp_bar.add_child(mp_label)
	vbox.add_child(mp_bar)

	var log_panel = Panel.new()
	log_panel.position = Vector2(16, 500)
	log_panel.custom_minimum_size = Vector2(340, 140)
	add_child(log_panel)

	battle_log = RichTextLabel.new()
	battle_log.bbcode_enabled = true
	battle_log.scroll_following = true
	battle_log.position = Vector2(6, 6)
	battle_log.custom_minimum_size = Vector2(328, 128)
	log_panel.add_child(battle_log)

func setup_bottom_buttons() -> void:
	var btn_box = HBoxContainer.new()
	btn_box.position = Vector2(980, 590)
	btn_box.add_theme_constant_override("separation", 10)
	add_child(btn_box)

	var btn_c = Button.new()
	btn_c.text = " [C] Навыки "
	btn_c.custom_minimum_size = Vector2(100, 36)
	btn_c.pressed.connect(func(): stats_window.visible = !stats_window.visible)
	btn_box.add_child(btn_c)

	var btn_i = Button.new()
	btn_i.text = " [I] Инвентарь "
	btn_i.custom_minimum_size = Vector2(110, 36)
	btn_i.pressed.connect(func(): inventory_window.visible = !inventory_window.visible)
	btn_box.add_child(btn_i)

func make_draggable(panel: Panel, header: Control) -> void:
	var is_dragging = false
	var drag_offset = Vector2.ZERO
	header.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				is_dragging = true
				drag_offset = panel.global_position - event.global_position
			else:
				is_dragging = false
		elif event is InputEventMouseMotion and is_dragging:
			panel.global_position = event.global_position + drag_offset
	)

func setup_stats_window() -> void:
	stats_window = Panel.new()
	stats_window.position = Vector2(280, 50)
	stats_window.custom_minimum_size = Vector2(380, 480)
	stats_window.visible = false
	add_child(stats_window)

	var header = Panel.new()
	header.custom_minimum_size = Vector2(380, 30)
	header.size = Vector2(380, 30)
	stats_window.add_child(header)

	var title = Label.new()
	title.text = "Характеристики [C]"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.size = Vector2(340, 30)
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	header.add_child(title)

	var close_btn = Button.new()
	close_btn.text = "X"
	close_btn.position = Vector2(352, 2)
	close_btn.size = Vector2(24, 24)
	close_btn.pressed.connect(func(): stats_window.visible = false)
	header.add_child(close_btn)

	make_draggable(stats_window, header)

	var content = VBoxContainer.new()
	content.position = Vector2(10, 36)
	content.custom_minimum_size = Vector2(360, 430)
	stats_window.add_child(content)

	rank_label = Label.new()
	rank_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(rank_label)

	var scroll = ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(360, 390)
	content.add_child(scroll)

	var list_box = VBoxContainer.new()
	list_box.custom_minimum_size = Vector2(350, 380)
	list_box.add_theme_constant_override("separation", 5)
	scroll.add_child(list_box)

	if has_node("/root/SkillManager"):
		var sm = get_node("/root/SkillManager")
		for key in sm.skills.keys():
			var s = sm.skills[key]
			var row = HBoxContainer.new()
			row.custom_minimum_size = Vector2(345, 24)

			var name_lbl = Label.new()
			name_lbl.text = "%s %d" % [s["name"], s["level"]]
			name_lbl.custom_minimum_size = Vector2(95, 22)
			row.add_child(name_lbl)

			var p_bar = ProgressBar.new()
			p_bar.custom_minimum_size = Vector2(185, 20)
			p_bar.max_value = s["max_exp"]
			p_bar.value = s["exp"]
			p_bar.show_percentage = false

			var pct_lbl = Label.new()
			pct_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			pct_lbl.size = Vector2(185, 20)
			p_bar.add_child(pct_lbl)
			row.add_child(p_bar)

			var lock_btn = Button.new()
			lock_btn.text = "🔓" if not s["locked"] else "🔒"
			lock_btn.custom_minimum_size = Vector2(34, 22)
			lock_btn.pressed.connect(func():
				if not sm.toggle_lock(key):
					log_message("[color=red]Башня навыков: превышен лимит открытых навыков![/color]")
			)
			row.add_child(lock_btn)

			list_box.add_child(row)
			skill_ui_elements[key] = {
				"name_lbl": name_lbl,
				"bar": p_bar,
				"pct_lbl": pct_lbl,
				"lock_btn": lock_btn
			}

func setup_inventory_window() -> void:
	inventory_window = Panel.new()
	inventory_window.position = Vector2(680, 50)
	inventory_window.custom_minimum_size = Vector2(360, 480)
	inventory_window.visible = false
	add_child(inventory_window)

	var header = Panel.new()
	header.custom_minimum_size = Vector2(360, 30)
	header.size = Vector2(360, 30)
	inventory_window.add_child(header)

	var title = Label.new()
	title.text = "Экипировка и Инвентарь [I]"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.size = Vector2(320, 30)
	header.add_child(title)

	var close_btn = Button.new()
	close_btn.text = "X"
	close_btn.position = Vector2(332, 2)
	close_btn.size = Vector2(24, 24)
	close_btn.pressed.connect(func(): inventory_window.visible = false)
	header.add_child(close_btn)

	make_draggable(inventory_window, header)

	var content = VBoxContainer.new()
	content.position = Vector2(10, 36)
	content.custom_minimum_size = Vector2(340, 430)
	inventory_window.add_child(content)

	var equip_title = Label.new()
	equip_title.text = "НАДЕТОЕ СНАРЯЖЕНИЕ:"
	content.add_child(equip_title)

	var equip_grid = GridContainer.new()
	equip_grid.columns = 5
	equip_grid.add_theme_constant_override("h_separation", 6)
	equip_grid.add_theme_constant_override("v_separation", 6)
	content.add_child(equip_grid)

	var equip_slots = ["Шлем", "Амулет", "Нагрудник", "Перчатки", "Оружие", "Щит", "Пояс", "Штаны", "Сапоги", "Сумка"]
	for slot_name in equip_slots:
		var slot = Panel.new()
		slot.custom_minimum_size = Vector2(62, 54)
		var lbl = Label.new()
		lbl.text = slot_name
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.size = Vector2(62, 54)
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
		slot.add_child(lbl)
		equip_grid.add_child(slot)

	var bag_title = Label.new()
	bag_title.text = "\nРЮКЗАК (ПРЕДМЕТЫ):"
	content.add_child(bag_title)

	var bag_grid = GridContainer.new()
	bag_grid.columns = 5
	bag_grid.add_theme_constant_override("h_separation", 6)
	bag_grid.add_theme_constant_override("v_separation", 6)
	content.add_child(bag_grid)

	for i in range(10):
		var slot = Panel.new()
		slot.custom_minimum_size = Vector2(62, 48)
		var lbl = Label.new()
		lbl.text = "Зелье" if i == 0 else "Пусто"
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.size = Vector2(62, 48)
		slot.add_child(lbl)
		bag_grid.add_child(slot)

func log_message(msg: String) -> void:
	if battle_log:
		battle_log.append_text(msg + "\n")

func _on_hp_changed(cur_hp: int, max_hp: int) -> void:
	if hp_bar:
		hp_bar.max_value = max_hp
		hp_bar.value = cur_hp
	if hp_label:
		hp_label.text = "HP: %d / %d" % [cur_hp, max_hp]

func _on_mp_changed(cur_mp: int, max_mp: int) -> void:
	if mp_bar:
		mp_bar.max_value = max_mp
		mp_bar.value = cur_mp
	if mp_label:
		mp_label.text = "MP: %d / %d" % [cur_mp, max_mp]

func _on_skill_updated(key: String) -> void:
	if not skill_ui_elements.has(key): return
	var sm = get_node("/root/SkillManager")
	var s = sm.skills[key]
	var ui = skill_ui_elements[key]
	ui["name_lbl"].text = "%s %d" % [s["name"], s["level"]]
	ui["bar"].max_value = s["max_exp"]
	ui["bar"].value = s["exp"]
	var pct = int((float(s["exp"]) / float(s["max_exp"])) * 100.0)
	ui["pct_lbl"].text = "%d%% [%d/%d]" % [pct, s["exp"], s["max_exp"]]
	ui["lock_btn"].text = "🔒" if s["locked"] else "🔓"

func _on_rank_updated(lvl: int, title: String, dom: String, limit: int) -> void:
	if rank_label:
		var spec = (" (%s)" % dom) if dom != "" else ""
		rank_label.text = "Ур: %d | Титул: %s%s | Лимит открытых: %d" % [lvl, title, spec, limit]
