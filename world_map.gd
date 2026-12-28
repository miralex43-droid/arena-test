extends Node2D

# Ссылки на ключевые сущности
var player: CharacterBody2D
var canvas_layer: CanvasLayer

# Элементы HUD и интерфейса
var hp_bar: ProgressBar
var mp_bar: ProgressBar
var hp_label: Label
var mp_label: Label
var battle_log: RichTextLabel
var stats_window: Panel
var inventory_window: Panel

# Игровые данные персонажа
var player_max_hp: int = 200
var player_hp: int = 200
var player_max_mp: int = 100
var player_mp: int = 100
var player_level: int = 1
var player_exp: int = 0
var exp_to_next_level: int = 100

# Характеристики и башенная система прокачки
var stats = {
	"strength": 1,
	"agility": 1,
	"vitality": 1,
	"defense": 1,
	"attack": 1,
	"magic_elemental": 1,
	"magic_light": 1,
	"magic_chaos": 1
}

# Замки на прокачку (true = разрешено качать)
var stat_locks = {}
var stat_labels = {}
var rank_label: Label

func _ready() -> void:
	for k in stats.keys():
		stat_locks[k] = true
		
	setup_background()
	setup_player()
	setup_ui()
	spawn_monsters()
	log_message("[color=green]Добро пожаловать в мир Арены![/color]")
	log_message("[color=yellow]Управление: WASD — бег, Пробел / ЛКМ — атака. Клавиши C и I — окна статов и инвентаря.[/color]")

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_C:
			toggle_stats_window()
		elif event.keycode == KEY_I:
			toggle_inventory_window()

# --- МИР И ОБЪЕКТЫ ---

func setup_background() -> void:
	var bg = TextureRect.new()
	var bg_path = "res://assets/background/arena_01.png"
	if ResourceLoader.exists(bg_path):
		bg.texture = load(bg_path)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.custom_minimum_size = Vector2(3000, 3000)
	bg.position = Vector2(-1500, -1500)
	add_child(bg)

func setup_player() -> void:
	player = CharacterBody2D.new()
	player.name = "Player"
	player.position = Vector2(500, 400)
	player.add_to_group("player")
	
	var spr = Sprite2D.new()
	var frame_path = "res://assets/characters/char_01/frames/idle_00.png"
	if ResourceLoader.exists(frame_path):
		spr.texture = load(frame_path)
	spr.name = "Sprite2D"
	player.add_child(spr)
	
	var cam = Camera2D.new()
	cam.enabled = true
	cam.zoom = Vector2(1.25, 1.25)
	cam.name = "Camera2D"
	player.add_child(cam)
	
	var col = CollisionShape2D.new()
	var shape = CircleShape2D.new()
	shape.radius = 22.0
	col.shape = shape
	player.add_child(col)
	
	var scr = load("res://map_player.gd")
	if scr:
		player.set_script(scr)
	add_child(player)

func spawn_monsters() -> void:
	var spawns = [
		{"name": "Скелет-воин", "pos": Vector2(750, 400)},
		{"name": "Скелет-воин", "pos": Vector2(350, 650)},
		{"name": "Скелет-воин", "pos": Vector2(900, 800)},
		{"name": "Скелет-воин", "pos": Vector2(150, 150)}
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

# --- ИНТЕРФЕЙС (CANVAS LAYER) ---

func setup_ui() -> void:
	canvas_layer = CanvasLayer.new()
	add_child(canvas_layer)
	
	setup_hud()
	setup_battle_log()
	setup_stats_window()
	setup_inventory_window()

func setup_hud() -> void:
	var hud_panel = Panel.new()
	hud_panel.position = Vector2(20, 20)
	hud_panel.custom_minimum_size = Vector2(220, 75)
	canvas_layer.add_child(hud_panel)
	
	var vbox = VBoxContainer.new()
	vbox.position = Vector2(10, 8)
	vbox.custom_minimum_size = Vector2(200, 60)
	hud_panel.add_child(vbox)
	
	# HP Bar
	hp_bar = ProgressBar.new()
	hp_bar.max_value = player_max_hp
	hp_bar.value = player_hp
	hp_bar.custom_minimum_size = Vector2(200, 22)
	hp_bar.show_percentage = false
	hp_label = Label.new()
	hp_label.text = "HP: %d / %d" % [player_hp, player_max_hp]
	hp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hp_bar.add_child(hp_label)
	vbox.add_child(hp_bar)
	
	# MP Bar
	mp_bar = ProgressBar.new()
	mp_bar.max_value = player_max_mp
	mp_bar.value = player_mp
	mp_bar.custom_minimum_size = Vector2(200, 22)
	mp_bar.show_percentage = false
	mp_label = Label.new()
	mp_label.text = "MP: %d / %d" % [player_mp, player_max_mp]
	mp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mp_bar.add_child(mp_label)
	vbox.add_child(mp_bar)

func setup_battle_log() -> void:
	var log_panel = Panel.new()
	log_panel.position = Vector2(20, 480)
	log_panel.custom_minimum_size = Vector2(360, 180)
	canvas_layer.add_child(log_panel)
	
	battle_log = RichTextLabel.new()
	battle_log.bbcode_enabled = true
	battle_log.scroll_following = true
	battle_log.position = Vector2(8, 8)
	battle_log.custom_minimum_size = Vector2(344, 164)
	log_panel.add_child(battle_log)

func setup_stats_window() -> void:
	stats_window = Panel.new()
	stats_window.position = Vector2(420, 80)
	stats_window.custom_minimum_size = Vector2(320, 420)
	stats_window.visible = false
	canvas_layer.add_child(stats_window)
	
	var vbox = VBoxContainer.new()
	vbox.position = Vector2(16, 12)
	vbox.custom_minimum_size = Vector2(288, 396)
	stats_window.add_child(vbox)
	
	var title = Label.new()
	title.text = "ХАРАКТЕРИСТИКИ [C]"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)
	
	rank_label = Label.new()
	rank_label.text = "Уровень: %d  |  Ранг: Новичок" % player_level
	vbox.add_child(rank_label)
	
	var stat_names = {
		"strength": "Сила",
		"agility": "Ловкость",
		"vitality": "Живучесть",
		"defense": "Защита",
		"attack": "Атака",
		"magic_elemental": "Магия стихий",
		"magic_light": "Магия света",
		"magic_chaos": "Магия хаоса"
	}
	
	for stat_key in stats.keys():
		var hbox = HBoxContainer.new()
		var lbl = Label.new()
		lbl.text = "%s: %d" % [stat_names[stat_key], stats[stat_key]]
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		stat_labels[stat_key] = lbl
		hbox.add_child(lbl)
		
		var lock_btn = CheckButton.new()
		lock_btn.text = "Прокачка"
		lock_btn.button_pressed = stat_locks[stat_key]
		lock_btn.toggled.connect(func(pressed): stat_locks[stat_key] = pressed)
		hbox.add_child(lock_btn)
		
		vbox.add_child(hbox)

func setup_inventory_window() -> void:
	inventory_window = Panel.new()
	inventory_window.position = Vector2(760, 80)
	inventory_window.custom_minimum_size = Vector2(280, 360)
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
	
	# Создаем 16 слотов инвентаря
	for i in range(16):
		var slot = Panel.new()
		slot.custom_minimum_size = Vector2(56, 56)
		var lbl = Label.new()
		lbl.text = "Пусто" if i > 1 else ("Зелье" if i == 0 else "Меч")
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.size = Vector2(56, 56)
		slot.add_child(lbl)
		grid.add_child(slot)

# --- ПЕРЕКЛЮЧЕНИЕ ОКОН И ЛОГИКА ---

func toggle_stats_window() -> void:
	stats_window.visible = !stats_window.visible

func toggle_inventory_window() -> void:
	inventory_window.visible = !inventory_window.visible

func log_message(msg: String) -> void:
	if battle_log:
		battle_log.append_text(msg + "\n")

func update_player_hp(new_hp: int) -> void:
	player_hp = clamp(new_hp, 0, player_max_hp)
	if hp_bar:
		hp_bar.value = player_hp
	if hp_label:
		hp_label.text = "HP: %d / %d" % [player_hp, player_max_hp]

func on_monster_killed(m_name: String, exp_reward: int) -> void:
	log_message("[color=green]Побежден %s! Получено %d опыта.[/color]" % [m_name, exp_reward])
	add_experience(exp_reward)

func add_experience(amount: int) -> void:
	player_exp += amount
	if player_exp >= exp_to_next_level:
		player_level += 1
		player_exp -= exp_to_next_level
		exp_to_next_level = int(exp_to_next_level * 1.5)
		log_message("[color=cyan]Поздравляем! Получен %d уровень![/color]" % player_level)
		update_rank()

func update_rank() -> void:
	var rank_name = "Новичок"
	if player_level >= 30: rank_name = "Великий"
	elif player_level >= 25: rank_name = "Грандмастер"
	elif player_level >= 20: rank_name = "Мастер"
	elif player_level >= 15: rank_name = "Профессионал"
	elif player_level >= 10: rank_name = "Любитель"
	elif player_level >= 5: rank_name = "Ученик"
	
	if rank_label:
		rank_label.text = "Уровень: %d  |  Ранг: %s" % [player_level, rank_name]
