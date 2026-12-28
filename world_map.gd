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

# Навыки: уровень, текущий опыт, требуемый опыт до следующего уровня
var skills = {
	"attack": {"name": "Атака", "level": 1, "exp": 0, "max_exp": 30, "locked": false},
	"strength": {"name": "Сила", "level": 1, "exp": 0, "max_exp": 40, "locked": false},
	"defense": {"name": "Защита", "level": 1, "exp": 0, "max_exp": 30, "locked": false},
	"vitality": {"name": "Живучесть", "level": 1, "exp": 0, "max_exp": 50, "locked": false},
	"agility": {"name": "Ловкость", "level": 1, "exp": 0, "max_exp": 35, "locked": false},
	"magic_elemental": {"name": "Магия стихий", "level": 1, "exp": 0, "max_exp": 40, "locked": false},
	"magic_light": {"name": "Магия света", "level": 1, "exp": 0, "max_exp": 40, "locked": false},
	"magic_chaos": {"name": "Магия хаоса", "level": 1, "exp": 0, "max_exp": 40, "locked": false},
	# Профессии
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
	
	log_message("[color=green]Мир Арены загружен! Раунд боя: ровно 2.0 секунды.[/color]")
	log_message("[color=yellow]Клавиша C — Характеристики и проценты прокачки. I — Инвентарь.[/color]")

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_C:
			stats_window.visible = !stats_window.visible
		elif event.keycode == KEY_I:
			inventory_window.visible = !inventory_window.visible

# --- ГАРАНТИРОВАННО ВИДИМАЯ КАРТА ---
func setup_visible_arena_map() -> void:
	# 1. Фоновая плитка арены
	var bg = ColorRect.new()
	bg.color = Color(0.18, 0.16, 0.14) # Землисто-каменный цвет арены
	bg.custom_minimum_size = Vector2(4000, 4000)
	bg.position = Vector2(-2000, -2000)
	add_child(bg)
	
	# 2. Каменная текстура арены (если есть файл)
	var spr = Sprite2D.new()
	var bg_path = "res://assets/background/arena_01.png"
	if ResourceLoader.exists(bg_path):
		spr.texture = load(bg_path)
		spr.scale = Vector2(2.0, 2.0)
		add_child(spr)
		
	# 3. Декоративная сетка плитки, чтобы шаги и зум ощущались идеально
	var grid_drawer = Node2D.new()
	grid_drawer.draw.connect(func():
		for x in range(-2000, 2000, 100):
			grid_drawer.draw_line(Vector2(x, -2000), Vector2(x, 2000), Color(0.25, 0.22, 0.19, 0.4), 2.0)
		for y in range(-2000, 2000, 100):
			grid_drawer.draw_line(Vector2(-2000, y), Vector2(2000, y), Color(0.25, 0.22, 0.19, 0.4), 2.0)
	)
	add_child(grid_drawer)

func setup_player() -> void:
	player = CharacterBody2D.new()
	player.name = "Player"
	player.position = Vector2(0, 0)
	player.add_to_group("player")
	
	var spr = Sprite2D.new()
	var frame_path = "res://assets/characters/char_01/frames/idle_00.png"
	if ResourceLoader.exists(frame_path):
		spr.texture = load(frame_path)
	spr.name = "Sprite2D"
	player.add_child(spr)
	
	var cam = Camera2D.new()
	cam.enabled = true
	cam.zoom = Vector2(1.1, 1.1)
	cam.name = "Camera2D"
	player.add_child(cam)
	
	var col = CollisionShape2D.new()
	var shape = CircleShape2D.new()
	shape.radius = 22.0
	col.shape = shape
	player.add_child(col)
	
	player.set_script(load("res://map_player.gd"))
	add_child(player)

func spawn_monsters() -> void:
	var spawns = [
		{"name": "Скелет-воин", "pos": Vector2(250, 150)},
		{"name": "Скелет-страж", "pos": Vector2(-300, 250)},
		{"name": "Скелет-воин", "pos": Vector2(400, -350)},
		{"name": "Скелет-громила", "pos": Vector2(-250, -300)}
	]
	
	var scr = load("res://map_monster.gd")
	for m_data in spawns:
		var mob = CharacterBody2D.new()
		mob.position = m_data["pos"]
		mob.add_to_group("monsters")
		
		var spr = Sprite2D.new()
		var frame = "res://assets/enemies/skeleton_warrior/frames/idle_00.png"
		if not ResourceLoader.exists(frame):
			frame = "res://assets/characters/char_02/frames/idle_00.png"
		if ResourceLoader.exists(frame):
			spr.texture = load(frame)
		spr.name = "Sprite2D"
		mob.add_child(spr)
		
		var m_hp_bar = ProgressBar.new()
		m_hp_bar.name = "HpBar"
		m_hp_bar.custom_minimum_size = Vector2(60, 8)
		m_hp_bar.position = Vector2(-30, -45)
		m_hp_bar.show_percentage = false
		mob.add_child(m_hp_bar)
		
		var col = CollisionShape2D.new()
		var shape = CircleShape2D.new()
		shape.radius = 22.0
		col.shape = shape
		mob.add_child(col)
		
		if scr:
			mob.set_script(scr)
			mob.set("monster_name", m_data["name"])
		add_child(mob)

# --- ИНТЕРФЕЙС СО ШКАЛАМИ И ЗАМКАМИ ---
func setup_ui() -> void:
	canvas_layer = CanvasLayer.new()
	add_child(canvas_layer)
	
	# HUD HP / MP
	var hud_panel = Panel.new()
	hud_panel.position = Vector2(20, 20)
	hud_panel.custom_minimum_size = Vector2(240, 80)
	canvas_layer.add_child(hud_panel)
	
	var vbox = VBoxContainer.new()
	vbox.position = Vector2(10, 8)
	hud_panel.add_child(vbox)
	
	hp_bar = ProgressBar.new()
	hp_bar.max_value = player_max_hp
	hp_bar.value = player_hp
	hp_bar.custom_minimum_size = Vector2(220, 24)
	hp_bar.show_percentage = false
	hp_label = Label.new()
	hp_label.text = "HP: %d / %d" % [player_hp, player_max_hp]
	hp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hp_bar.add_child(hp_label)
	vbox.add_child(hp_bar)
	
	mp_bar = ProgressBar.new()
	mp_bar.max_value = player_max_mp
	mp_bar.value = player_mp
	mp_bar.custom_minimum_size = Vector2(220, 24)
	mp_bar.show_percentage = false
	mp_label = Label.new()
	mp_label.text = "MP: %d / %d" % [player_mp, player_max_mp]
	mp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mp_bar.add_child(mp_label)
	vbox.add_child(mp_bar)
	
	# Лог боя
	var log_panel = Panel.new()
	log_panel.position = Vector2(20, 480)
	log_panel.custom_minimum_size = Vector2(380, 180)
	canvas_layer.add_child(log_panel)
	
	battle_log = RichTextLabel.new()
	battle_log.bbcode_enabled = true
	battle_log.scroll_following = true
	battle_log.position = Vector2(8, 8)
	battle_log.custom_minimum_size = Vector2(364, 164)
	log_panel.add_child(battle_log)
	
	setup_stats_window()
	setup_inventory_window()

func setup_stats_window() -> void:
	stats_window = Panel.new()
	stats_window.position = Vector2(380, 40)
	stats_window.custom_minimum_size = Vector2(480, 580)
	stats_window.visible = false
	canvas_layer.add_child(stats_window)
	
	var vbox = VBoxContainer.new()
	vbox.position = Vector2(16, 12)
	vbox.custom_minimum_size = Vector2(448, 556)
	stats_window.add_child(vbox)
	
	var title = Label.new()
	title.text = "ХАРАКТЕРИСТИКИ И НАВЫКИ [C]"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)
	
	rank_label = Label.new()
	rank_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(rank_label)
	
	var scroll = ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(448, 480)
	vbox.add_child(scroll)
	
	var list_box = VBoxContainer.new()
	list_box.custom_minimum_size = Vector2(430, 460)
	scroll.add_child(list_box)
	
	for key in skills.keys():
		var s = skills[key]
		var card = VBoxContainer.new()
		
		# Верхняя строчка: Название [Lvl] и Чекбокс замка
		var header_box = HBoxContainer.new()
		var name_lbl = Label.new()
		name_lbl.text = "%s  (ур. %d)" % [s["name"], s["level"]]
		name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		header_box.add_child(name_lbl)
		
		var check = CheckBox.new()
		check.text = "Качать"
		check.button_pressed = !s["locked"]
		check.toggled.connect(func(pressed): on_toggle_skill_lock(key, !pressed))
		header_box.add_child(check)
		card.add_child(header_box)
		
		# Шкала прогресса с процентами
		var p_bar = ProgressBar.new()
		p_bar.custom_minimum_size = Vector2(420, 20)
		p_bar.max_value = s["max_exp"]
		p_bar.value = s["exp"]
		p_bar.show_percentage = false
		
		var pct_lbl = Label.new()
		var pct = int((float(s["exp"]) / float(s["max_exp"])) * 100.0)
		pct_lbl.text = "%d%% [%d / %d XP]" % [pct, s["exp"], s["max_exp"]]
		pct_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		pct_lbl.size = Vector2(420, 20)
		p_bar.add_child(pct_lbl)
		
		card.add_child(p_bar)
		list_box.add_child(card)
		
		skill_ui_elements[key] = {
			"name_lbl": name_lbl,
			"bar": p_bar,
			"pct_lbl": pct_lbl,
			"check": check
		}

func setup_inventory_window() -> void:
	inventory_window = Panel.new()
	inventory_window.position = Vector2(880, 80)
	inventory_window.custom_minimum_size = Vector2(280, 320)
	inventory_window.visible = false
	canvas_layer.add_child(inventory_window)
	
	var vbox = VBoxContainer.new()
	vbox.position = Vector2(16, 12)
	inventory_window.add_child(vbox)
	
	var title = Label.new()
	title.text = "ИНВЕНТАРЬ [I]"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)
	
	var grid = GridContainer.new()
	grid.columns = 4
	vbox.add_child(grid)
	
	for i in range(12):
		var slot = Panel.new()
		slot.custom_minimum_size = Vector2(58, 58)
		var lbl = Label.new()
		lbl.text = "Зелье" if i == 0 else ("Меч" if i == 1 else "Пусто")
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.size = Vector2(58, 58)
		slot.add_child(lbl)
		grid.add_child(slot)

# --- БАШЕННАЯ СИСТЕМА И ЗАМКИ ---
func get_allowed_active_skills_count() -> int:
	if player_level <= 5: return 99 # Все
	elif player_level <= 10: return 6
	elif player_level <= 15: return 4
	elif player_level <= 20: return 2
	else: return 1 # 21+ уровень — только 1 характеристика!

func on_toggle_skill_lock(skill_key: String, is_locked: bool) -> void:
	if not is_locked:
		var active_count = 0
		for k in skills.keys():
			if not skills[k]["locked"]:
				active_count += 1
		var limit = get_allowed_active_skills_count()
		if active_count >= limit:
			log_message("[color=red]Башня навыков: на вашем уровне доступно максимум %d открытых навыков![/color]" % limit)
			skill_ui_elements[skill_key]["check"].button_pressed = false
			return
			
	skills[skill_key]["locked"] = is_locked

# --- ПРОКАЧКА ДЕЙСТВИЯМИ (USE-BASED) ---
func add_skill_exp(skill_key: String, amount: int) -> void:
	if not skills.has(skill_key): return
	var s = skills[skill_key]
	if s["locked"]: return # Замок закрыт
	
	s["exp"] += amount
	if s["exp"] >= s["max_exp"]:
		s["exp"] -= s["max_exp"]
		s["level"] += 1
		s["max_exp"] = int(s["max_exp"] * 1.4)
		log_message("[color=cyan]Навык [%s] повышен до %d уровня![/color]" % [s["name"], s["level"]])
		update_player_rank()
		
	update_skill_ui(skill_key)

func update_skill_ui(key: String) -> void:
	var s = skills[key]
	var ui = skill_ui_elements[key]
	ui["name_lbl"].text = "%s  (ур. %d)" % [s["name"], s["level"]]
	ui["bar"].max_value = s["max_exp"]
	ui["bar"].value = s["exp"]
	var pct = int((float(s["exp"]) / float(s["max_exp"])) * 100.0)
	ui["pct_lbl"].text = "%d%% [%d / %d XP]" % [pct, s["exp"], s["max_exp"]]

func update_all_skill_ui() -> void:
	for k in skills.keys():
		update_skill_ui(k)

func update_player_rank() -> void:
	var max_lvl = 1
	var dominant_skill = ""
	for k in skills.keys():
		if skills[k]["level"] > max_lvl:
			max_lvl = skills[k]["level"]
			dominant_skill = skills[k]["name"]
			
	player_level = max_lvl
	var title = "Новичок"
	if player_level >= 30: title = "Великий"
	elif player_level >= 25: title = "Грандмастер"
	elif player_level >= 20: title = "Мастер"
	elif player_level >= 15: title = "Профессионал"
	elif player_level >= 10: title = "Любитель"
	elif player_level >= 5: title = "Ученик"
	
	var spec_text = (" (%s)" % dominant_skill) if dominant_skill != "" else ""
	if rank_label:
		rank_label.text = "Уровень: %d  |  Титул: %s%s\nЛимит открытых навыков Башни: %d" % [
			player_level, title, spec_text, get_allowed_active_skills_count()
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
