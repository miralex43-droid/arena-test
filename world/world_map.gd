extends Node2D

var player: CharacterBody2D
var ui_root: CanvasLayer

func _ready() -> void:
	setup_arena_background()
	setup_ui()
	setup_player()
	spawn_monsters()
	spawn_resources()

	if ui_root and ui_root.has_method("log_message"):
		ui_root.log_message("[color=green]Мир Арены загружен: боевая система, магия [1-3] и ресурсы [E] активны![/color]")

func setup_arena_background() -> void:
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

func setup_ui() -> void:
	var ui_script = load("res://ui/ui_root.gd")
	if ui_script:
		ui_root = CanvasLayer.new()
		ui_root.name = "UIRoot"
		ui_root.set_script(ui_script)
		add_child(ui_root)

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

	player.set_script(load("res://entities/player/map_player.gd"))
	add_child(player)

func spawn_monsters() -> void:
	var spawns = [
		{"name": "Скелет-воин", "pos": Vector2(240, 140)},
		{"name": "Скелет-страж", "pos": Vector2(-280, 220)},
		{"name": "Скелет-громила", "pos": Vector2(360, -300)}
	]
	var scr = load("res://entities/monsters/map_monster.gd")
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

func spawn_resources() -> void:
	var nodes_data = [
		{"type": "wood", "name": "Сухое дерево", "pos": Vector2(-150, -120), "color": Color(0.4, 0.25, 0.1)},
		{"type": "ore", "name": "Железная жила", "pos": Vector2(180, -200), "color": Color(0.5, 0.55, 0.65)}
	]
	var res_script = load("res://entities/resources/resource_node.gd")
	for d in nodes_data:
		var node = Area2D.new()
		node.position = d["pos"]

		var rect = ColorRect.new()
		rect.color = d["color"]
		rect.size = Vector2(36, 36)
		rect.position = Vector2(-18, -18)
		node.add_child(rect)

		var col = CollisionShape2D.new()
		var shape = CircleShape2D.new()
		shape.radius = 45.0 # Радиус триггера [E]
		col.shape = shape
		node.add_child(col)

		if res_script:
			node.set_script(res_script)
			node.set("resource_type", d["type"])
			node.set("node_name", d["name"])
		add_child(node)
