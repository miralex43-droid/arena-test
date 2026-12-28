class_name WorldMap
extends Node2D

var player: MapPlayer
var ui: UIRoot
var monster_counter: int = 0

func _ready() -> void:
	_build_world()

func _build_world() -> void:
	_setup_background()
	_setup_world_boundaries()

	# Игрок
	player = MapPlayer.new()
	player.name = "Player"
	player.position = Vector2(640, 400)
	add_child(player)

	# Деревья и рудные жилы для добычи на [E]
	var resource_spawns = [
		{"type": "wood", "name": "Вековой дуб", "pos": Vector2(460, 290)},
		{"type": "wood", "name": "Старая сосна", "pos": Vector2(880, 260)},
		{"type": "wood", "name": "Сухое дерево", "pos": Vector2(360, 620)},
		{"type": "ore", "name": "Железная жила", "pos": Vector2(820, 470)},
		{"type": "ore", "name": "Мифриловая руда", "pos": Vector2(510, 640)},
		{"type": "ore", "name": "Каменная жила", "pos": Vector2(1020, 520)}
	]
	for r_data in resource_spawns:
		var r_node = ResourceNode.new()
		r_node.resource_type = r_data["type"]
		r_node.node_name = r_data["name"]
		r_node.position = r_data["pos"]
		add_child(r_node)

	# Монстры с автоматическим респауном через 8 секунд после гибели
	var monster_spawns = [
		{"name": "Скелет-воин", "lvl": 2, "hp": 65, "atk": 9, "spr": "res://assets/enemies/mob_skeleton.png", "pos": Vector2(860, 380)},
		{"name": "Гоблин-мародер", "lvl": 3, "hp": 80, "atk": 11, "spr": "res://assets/enemies/mob_goblin.png", "pos": Vector2(420, 460)},
		{"name": "Призрак склепа", "lvl": 5, "hp": 110, "atk": 15, "spr": "res://assets/enemies/mob_wraith.png", "pos": Vector2(740, 680)},
		{"name": "Скелет-страж", "lvl": 4, "hp": 95, "atk": 13, "spr": "res://assets/enemies/mob_skeleton.png", "pos": Vector2(310, 240)}
	]
	for md in monster_spawns:
		_spawn_monster(md)

	# UI
	ui = UIRoot.new()
	ui.name = "UIRoot"
	add_child(ui)

func _spawn_monster(md: Dictionary) -> void:
	monster_counter += 1
	var monster = MapMonster.new()
	monster.name = "Monster_%d" % monster_counter
	monster.monster_name = md["name"]
	monster.monster_level = md["lvl"]
	monster.max_hp = md["hp"]
	monster.attack_power = md["atk"]
	monster.monster_sprite_path = md["spr"]
	monster.position = md["pos"]
	monster.spawn_data = md.duplicate()
	monster.died.connect(_on_monster_died)
	add_child(monster)

func _on_monster_died(spawn_data: Dictionary) -> void:
	if spawn_data.is_empty():
		return
	var timer = get_tree().create_timer(8.0)
	timer.timeout.connect(func():
		if is_inside_tree():
			_spawn_monster(spawn_data)
			if ui and ui.battle_log:
				ui.battle_log.add_entry("[color=#cc99ff]На арене появился %s [Ур. %d].[/color]" % [spawn_data["name"], spawn_data["lvl"]])
	)

func _setup_background() -> void:
	var bg_paths = [
		"res://assets/background/map_25d.png",
		"res://assets/background/arena_01.png",
		"res://assets/background/background_01.png"
	]
	var bg_tex: Texture2D = null
	for p in bg_paths:
		if ResourceLoader.exists(p):
			bg_tex = load(p)
			break

	if bg_tex:
		var tw = bg_tex.get_width()
		var th = bg_tex.get_height()
		for gx in [-1, 0, 1]:
			for gy in [-1, 0, 1]:
				var bg_sprite = Sprite2D.new()
				bg_sprite.texture = bg_tex
				bg_sprite.position = Vector2(640 + gx * tw, 400 + gy * th)
				bg_sprite.z_index = -20
				add_child(bg_sprite)
	else:
		var ground = ColorRect.new()
		ground.color = Color(0.14, 0.18, 0.14)
		ground.size = Vector2(3000, 3000)
		ground.position = Vector2(-900, -1100)
		ground.z_index = -20
		add_child(ground)

func _setup_world_boundaries() -> void:
	var body = StaticBody2D.new()
	var min_x = -1200.0
	var max_x = 2400.0
	var min_y = -800.0
	var max_y = 1600.0
	var walls = [
		[Vector2(600, min_y), Vector2(3800, 40)],
		[Vector2(600, max_y), Vector2(3800, 40)],
		[Vector2(min_x, 400), Vector2(40, 2600)],
		[Vector2(max_x, 400), Vector2(40, 2600)]
	]
	for w in walls:
		var col = CollisionShape2D.new()
		var rect = RectangleShape2D.new()
		rect.size = w[1]
		col.shape = rect
		col.position = w[0]
		body.add_child(col)
	add_child(body)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			var m_pos = get_global_mouse_position()
			var nearest: Node2D = null
			var min_dist = 70.0
			for m in get_tree().get_nodes_in_group("monsters"):
				var d = m.global_position.distance_to(m_pos)
				if d < min_dist:
					min_dist = d
					nearest = m
			if nearest and player:
				player.target_monster = nearest
				if ui and ui.battle_log:
					ui.battle_log.add_entry("Цель выбрана: %s [Ур. %d]" % [nearest.monster_name, nearest.monster_level])

func handle_player_spell(spell_id: String) -> void:
	var pd = get_node_or_null("/root/PlayerData")
	var sm = get_node_or_null("/root/SkillManager")

	if spell_id == "heal":
		if pd:
			var h = pd.heal(35)
			if ui and ui.battle_log:
				ui.battle_log.add_entry("[color=#88ff88]Малое исцеление: +%d HP[/color]" % h)
		if sm:
			sm.add_skill_exp("magic_light", 30)
	elif spell_id == "fireball" or spell_id == "chaos":
		var target = player.target_monster if player else null
		if not target or not is_instance_valid(target):
			var min_dist = 280.0
			for m in get_tree().get_nodes_in_group("monsters"):
				var d = player.global_position.distance_to(m.global_position)
				if d < min_dist:
					min_dist = d
					target = m
		if target and is_instance_valid(target):
			var dmg = 26 if spell_id == "fireball" else 36
			target.take_damage(dmg)
			if ui and ui.battle_log:
				var spell_name = "Огненная стрела" if spell_id == "fireball" else "Сгусток хаоса"
				ui.battle_log.add_entry("[color=#ffaa44]%s поражает %s на %d урона![/color]" % [spell_name, target.monster_name, dmg])
			if sm:
				var sk = "magic_elements" if spell_id == "fireball" else "magic_chaos"
				sm.add_skill_exp(sk, 30)
		else:
			if ui and ui.battle_log:
				ui.battle_log.add_entry("[color=#aaaaaa]Нет подходящей цели в радиусе заклинания.[/color]")
