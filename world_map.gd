extends Node2D

var player: CharacterBody2D
var canvas_layer: CanvasLayer

# HUD элементы
var hp_bar: ProgressBar
var mp_bar: ProgressBar
var hp_label: Label
var mp_label: Label
var battle_log: RichTextLabel
var stats_window: Panel
var inventory_window: Panel
var rank_label: Label

# Данные персонажа
var player_max_hp: int = 250
var player_hp: int = 250
var player_max_mp: int = 120
var player_mp: int = 120
var player_level: int = 1

# Навыки
var skills = {
	"attack": {"name": "Атака", "level": 1, "exp": 0, "max_exp": 30, "locked": false},
	"strength": {"name": "Сила", "level": 1, "exp": 0, "max_exp": 40, "locked": false},
	"defense": {"name": "Защита", "level": 1, "exp": 0, "max_exp": 30, "locked": false},
	"vitality": {"name": "Живучесть", "level": 1, "exp": 0, "max_exp": 50, "locked": false},
	"agility": {"name": "Ловкость", "level": 1, "exp": 0, "max_exp": 35, "locked": false},
	"magic_elemental": {"name": "Стихии", "level": 1, "exp": 0, "max_exp": 40, "locked": false},
	"magic_light": {"name": "Свет", "level": 1, "exp": 0, "max_exp": 40, "locked": false},
	"magic_chaos": {"name": "Хаос", "level": 1, "exp": 0, "max_exp": 40, "locked": false},
	"lumberjack": {"name": "Лесоруб", "level": 1, "exp": 0, "max_exp": 50, "locked": false},
	"miner": {"name": "Рудокоп", "level": 1, "exp": 0, "max_exp": 50, "locked": false},
	"blacksmith": {"name": "Кузнец", "level": 1, "exp": 0, "max_exp": 50, "locked": false}
}

var skill_ui_elements = {}

func _ready() -> void:
	setup_visible_arena_map()
	setup_player()
	setup_ui()
	spawn_monsters()
	update_all_skill_ui()
	update_player_rank()
	
	log_message("[color=green]Арена загружена! WASD/Стрелки — бег, C — Характеристики, I — Инвентарь.[/color]")

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_C:
			stats_window.visible = !stats_window.visible
		elif event.keycode == KEY_I:
			inventory_window.visible = !inventory_window.visible

# --- КАРТА С ФОНОМ И ГРАНИЦАМИ ---
func setup_visible_arena_map() -> void:
	var dir = DirAccess.open("res://assets/background")
	var chosen_bg = ""
	if dir:
		dir.list_dir_begin()
		var f = dir.get_next()
		while f != "":
			if not dir.current_is_dir() and f.ends_with(".png"):
				chosen_bg = "res://assets/background/" + f
				break
			f = dir.get_next()
			
	if chosen_bg != "" and ResourceLoader.exists(chosen_bg):
		var tex = load(chosen_bg)
		for ox in [-1, 0]:
			for oy in [-1, 0]:
				var spr = Sprite2D.new()
				spr.texture = tex
				spr.centered = false
				spr.position = Vector2(ox * 1024, oy * 1024)
				add_child(spr)
	else:
		var bg = ColorRect.new()
		bg.color = Color(0.18, 0.16, 0.14)
		bg.custom_minimum_size = Vector2(3000, 3000)
		bg.position = Vector2(-1500, -1500)
		add_child(bg)
		
	setup_world_boundaries(1024.0)

func setup_world_boundaries(size: float) -> void:
	var body = StaticBody2D.new()
	var borders = [
		[Vector2(0, -size), Vector2(size * 2, 40)],
		[Vector2(0, size), Vector2(size * 2, 40)],
		[Vector2(-size, 0), Vector2(40, size * 2)],
		[Vector2(size, 0), Vector2(40, size * 2)]
	]
	for b in borders:
		var col = CollisionShape2D.new()
		var shape = RectangleShape2D.new()
		shape.size = b[1]
		col.shape = shape
		col.position = b[0]
		body.add_child(col)
	add_child(body)

func setup_player() -> void:
	player = CharacterBody2D.new()
	player.name = "Player"
	player.position = Vector2.ZERO
	
	var spr = Sprite2D.new()
	var frame = "res://assets/characters/char_01/frames/idle_00.png"
	if ResourceLoader.exists(frame):
		spr.texture = load(frame)
	spr.name = "Sprite2D"
	player.add_child(spr)
	
	var cam = Camera2D.new()
	cam.enabled = true
	cam.zoom = Vector2(1.15, 1.15)
	player.add_child(cam)
	
	var col = CollisionShape2D.new()
	var shape = CircleShape2D.new()
	shape.radius = 20.0
	col.shape = shape
	player.add_child(col)
	
	player.set_script(load("res://map_player.gd"))
	add_child(player)

func spawn_monsters() -> void:
	var spawns = [
		{"name": "Скелет-воин", "pos": Vector2(240, 140)},
		{"name": "Скелет-страж", "pos": Vector2(-280, 220)},
		{"name": "Скелет-громила", "pos": Vector2(360, -300)}
	]
	var scr = load("res://map_monster.gd")
	for m_data in spawns:
		var mob = CharacterBody2D.new()
		mob.position = m_data["pos"]
		
		var spr = Sprite2D.new()
		var frame = "res://assets/enemies/skeleton_warrior/frames/idle_00.png"
		if not ResourceLoader.exists(frame):
			frame = "res://assets/characters/char_02/frames/idle_00.png"
		if ResourceLoader.exists(frame):
			spr.texture = load(frame)
		spr.name = "Sprite2D"
		mob.add_child(spr)
		
		# Имя монстра над головой
		var name_lbl = Label.new()
		name_lbl.text = m_data["name"]
		name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_lbl.position = Vector2(-60, -56)
		name_lbl.size = Vector2(120, 16)
		name_lbl.modulate = Color(1.0, 0.4, 0.4)
		mob.add_child(name_lbl)
		
		var m_hp_bar = ProgressBar.new()
		m_hp_bar.name = "HpBar"
		m_hp_bar.custom_minimum_size = Vector2(50, 6)
		m_hp_bar.position = Vector2(-25, -36)
		m_hp_bar.show_percentage = false
		mob.add_child(m_hp_bar)
		
		var col = CollisionShape2D.new()
		var shape = CircleShape2D.new()
		shape.radius = 20.0
		col.shape = shape
		mob.add_child(col)
		
		if scr:
			mob.set_script(scr)
			mob.set("monster_name", m_data["name"])
		add_child(mob)

# --- ИНТЕРФЕЙС, ПЕРЕТАСКИВАНИЕ И КНОПКИ ВНИЗУ ---
func setup_ui() -> void:
	canvas_layer = CanvasLayer.new()
	add_child(canvas_layer)
	
	# Верхний HUD (HP/MP)
	var hud_panel = Panel.new()
	hud_panel.position = Vector2(16, 16)
	hud_panel.custom_minimum_size = Vector2(220, 64)
	canvas_layer.add_child(hud_panel)
	
	var vbox = VBoxContainer.new()
	vbox.position = Vector2(8, 6)
	hud_panel.add_child(vbox)
	
	hp_bar = ProgressBar.new()
	hp_bar.max_value = player_max_hp
	hp_bar.value = player_hp
	hp_bar.custom_minimum_size = Vector2(204, 22)
	hp_bar.show_percentage = false
	hp_label = Label.new()
	hp_label.text = "HP: %d / %d" % [player_hp, player_max_hp]
	hp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hp_bar.add_child(hp_label)
	vbox.add_child(hp_bar)
	
	mp_bar = ProgressBar.new()
	mp_bar.max_value = player_max_mp
	mp_bar.value = player_mp
	mp_bar.custom_minimum_size = Vector2(204, 22)
	mp_bar.show_percentage = false
	mp_label = Label.new()
	mp_label.text = "MP: %d / %d" % [player_mp, player_max_mp]
	mp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mp_bar.add_child(mp_label)
	vbox.add_child(mp_bar)
	
	# Лог боя
	var log_panel = Panel.new()
	log_panel.position = Vector2(16, 500)
	log_panel.custom_minimum_size = Vector2(340, 140)
	canvas_layer.add_child(log_panel)
	
	battle_log = RichTextLabel.new()
	battle_log.bbcode_enabled = true
	battle_log.scroll_following = true
	battle_log.position = Vector2(6, 6)
	battle_log.custom_minimum_size = Vector2(328, 128)
	log_panel.add_child(battle_log)
	
	# Иконки в правом нижнем углу
	setup_bottom_right_buttons()
	
	# Окна
	setup_stats_window()
	setup_inventory_window()

func setup_bottom_right_buttons() -> void:
	var btn_box = HBoxContainer.new()
	btn_box.position = Vector2(980, 590)
	btn_box.add_theme_constant_override("separation", 10)
	canvas_layer.add_child(btn_box)
	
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

# Функция для превращения окна в перетаскиваемое за шапку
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

# --- КОМПАКТНОЕ ОКНО ХАРАКТЕРИСТИК (Имя -> Шкала -> Замок) ---
func setup_stats_window() -> void:
	stats_window = Panel.new()
	stats_window.position = Vector2(280, 50)
	stats_window.custom_minimum_size = Vector2(380, 480)
	stats_window.visible = false
	canvas_layer.add_child(stats_window)
	
	# Шапка окна (для перетаскивания)
	var header = Panel.new()
	header.custom_minimum_size = Vector2(380, 30)
	header.size = Vector2(380, 30)
	stats_window.add_child(header)
	
	var title = Label.new()
	title.text = "Характеристики [C] (Потяните для сдвига)"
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
	
	for key in skills.keys():
		var s = skills[key]
		
		# Строка: Название -> Шкала прогресса -> Иконка замка
		var row = HBoxContainer.new()
		row.custom_minimum_size = Vector2(345, 24)
		row.add_theme_constant_override("separation", 6)
		
		var name_lbl = Label.new()
		name_lbl.text = "%s %d" % [s["name"], s["level"]]
		name_lbl.custom_minimum_size = Vector2(95, 22)
		name_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		row.add_child(name_lbl)
		
		var p_bar = ProgressBar.new()
		p_bar.custom_minimum_size = Vector2(185, 20)
		p_bar.max_value = s["max_exp"]
		p_bar.value = s["exp"]
		p_bar.show_percentage = false
		
		var pct_lbl = Label.new()
		var pct = int((float(s["exp"]) / float(s["max_exp"])) * 100.0)
		pct_lbl.text = "%d%% [%d/%d]" % [pct, s["exp"], s["max_exp"]]
		pct_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		pct_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		pct_lbl.size = Vector2(185, 20)
		p_bar.add_child(pct_lbl)
		row.add_child(p_bar)
		
		var lock_btn = Button.new()
		lock_btn.text = "🔓" if not s["locked"] else "🔒"
		lock_btn.custom_minimum_size = Vector2(34, 22)
		lock_btn.pressed.connect(func(): on_toggle_lock_button(key, lock_btn))
		row.add_child(lock_btn)
		
		list_box.add_child(row)
		skill_ui_elements[key] = {
			"name_lbl": name_lbl,
			"bar": p_bar,
			"pct_lbl": pct_lbl,
			"lock_btn": lock_btn
		}

func on_toggle_lock_button(skill_key: String, btn: Button) -> void:
	var currently_locked = skills[skill_key]["locked"]
	var want_to_unlock = currently_locked # сейчас закрыт, хотим открыть
	
	if want_to_unlock:
		var active_count = 0
		for k in skills.keys():
			if not skills[k]["locked"]:
				active_count += 1
		var limit = get_allowed_active_skills_count()
		if active_count >= limit:
			log_message("[color=red]Башня навыков: доступно не более %d открытых характеристик![/color]" % limit)
			return
			
	skills[skill_key]["locked"] = !currently_locked
	btn.text = "🔒" if skills[skill_key]["locked"] else "🔓"

# --- ОКНО ИНВЕНТАРЯ И НАДЕТЫХ ВЕЩЕЙ ---
func setup_inventory_window() -> void:
	inventory_window = Panel.new()
	inventory_window.position = Vector2(680, 50)
	inventory_window.custom_minimum_size = Vector2(360, 480)
	inventory_window.visible = false
	canvas_layer.add_child(inventory_window)
	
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
	
	# Сетка надетых предметов (10 слотов)
	var equip_grid = GridContainer.new()
	equip_grid.columns = 5
	equip_grid.add_theme_constant_override("h_separation", 6)
	equip_grid.add_theme_constant_override("v_separation", 6)
	content.add_child(equip_grid)
	
	var equip_slots = [
		"Шлем", "Амулет", "Нагрудник", "Перчатки", "Оружие",
		"Щит", "Пояс", "Штаны", "Сапоги", "Сумка"
	]
	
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
	
	# Рюкзак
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

# --- БАШЕННАЯ СИСТЕМА И ПРОКАЧКА ---
func get_allowed_active_skills_count() -> int:
	if player_level <= 5: return 99
	elif player_level <= 10: return 6
	elif player_level <= 15: return 4
	elif player_level <= 20: return 2
	else: return 1

func add_skill_exp(skill_key: String, amount: int) -> void:
	if not skills.has(skill_key): return
	var s = skills[skill_key]
	if s["locked"]: return
	
	s["exp"] += amount
	if s["exp"] >= s["max_exp"]:
		s["exp"] -= s["max_exp"]
		s["level"] += 1
		s["max_exp"] = int(s["max_exp"] * 1.4)
		log_message("[color=cyan]Навык [%s] повышен до %d ур.![/color]" % [s["name"], s["level"]])
		update_player_rank()
		
	update_skill_ui(skill_key)

func update_skill_ui(key: String) -> void:
	var s = skills[key]
	var ui = skill_ui_elements[key]
	ui["name_lbl"].text = "%s %d" % [s["name"], s["level"]]
	ui["bar"].max_value = s["max_exp"]
	ui["bar"].value = s["exp"]
	var pct = int((float(s["exp"]) / float(s["max_exp"])) * 100.0)
	ui["pct_lbl"].text = "%d%% [%d/%d]" % [pct, s["exp"], s["max_exp"]]

func update_all_skill_ui() -> void:
	for k in skills.keys():
		update_skill_ui(k)

func update_player_rank() -> void:
	var max_lvl = 1
	var dominant = ""
	for k in skills.keys():
		if skills[k]["level"] > max_lvl:
			max_lvl = skills[k]["level"]
			dominant = skills[k]["name"]
			
	player_level = max_lvl
	var title = "Новичок"
	if player_level >= 30: title = "Великий"
	elif player_level >= 25: title = "Грандмастер"
	elif player_level >= 20: title = "Мастер"
	elif player_level >= 15: title = "Профессионал"
	elif player_level >= 10: title = "Любитель"
	elif player_level >= 5: title = "Ученик"
	
	var spec = (" (%s)" % dominant) if dominant != "" else ""
	if rank_label:
		rank_label.text = "Ур: %d | Титул: %s%s | Лимит открытых: %d" % [
			player_level, title, spec, get_allowed_active_skills_count()
		]

func log_message(msg: String) -> void:
	if battle_log:
		battle_log.append_text(msg + "\n")

func update_player_hp(new_hp: int) -> void:
	player_hp = clamp(new_hp, 0, player_max_hp)
	if hp_bar: hp_bar.value = player_hp
	if hp_label: hp_label.text = "HP: %d / %d" % [player_hp, player_max_hp]

func on_monster_killed(m_name: String) -> void:
	log_message("[color=green]Побежден %s![/color]" % m_name)
