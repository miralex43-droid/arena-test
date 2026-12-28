class_name WorldMap
extends Node2D

var player: MapPlayer
var ui: UIRoot

func _ready() -> void:
	_build_world()

func _build_world() -> void:
	# Добавляем фон пола
	var floor_grid = Node2D.new()
	floor_grid.name = "FloorGrid"
	add_child(floor_grid)

	# Игрок
	player = MapPlayer.new()
	player.name = "Player"
	player.position = Vector2(600, 400)
	add_child(player)

	# Спавним нескольких тестовых монстров
	var spawn_points = [
		Vector2(750, 400),
		Vector2(450, 300),
		Vector2(800, 600),
		Vector2(300, 550)
	]
	for i in range(spawn_points.size()):
		var monster = MapMonster.new()
		monster.name = "Monster_%d" % i
		monster.position = spawn_points[i]
		add_child(monster)

	# Подключаем UI
	ui = UIRoot.new()
	ui.name = "UIRoot"
	add_child(ui)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			var m_pos = get_global_mouse_position()
			var nearest: Node2D = null
			var min_dist = 60.0
			for m in get_tree().get_nodes_in_group("monsters"):
				var d = m.global_position.distance_to(m_pos)
				if d < min_dist:
					min_dist = d
					nearest = m
			if nearest and player:
				player.target_monster = nearest
				if ui and ui.battle_log:
					ui.battle_log.add_entry("Цель выбрана: %s" % nearest.monster_name)

func handle_player_spell(spell_id: String) -> void:
	var pd = get_node_or_null("/root/PlayerData")
	var sm = get_node_or_null("/root/SkillManager")

	if spell_id == "heal":
		if pd:
			var h = pd.heal(35)
			if ui and ui.battle_log:
				ui.battle_log.add_entry("[color=#88ff88]Исцелено +%d HP[/color]" % h)
		if sm:
			sm.add_skill_exp("magic_light", 25)
	elif spell_id == "fireball" or spell_id == "chaos":
		var target = player.target_monster if player else null
		if not target or not is_instance_valid(target):
			# ищем ближайшего
			var min_dist = 280.0
			for m in get_tree().get_nodes_in_group("monsters"):
				var d = player.global_position.distance_to(m.global_position)
				if d < min_dist:
					min_dist = d
					target = m
		if target and is_instance_valid(target):
			var dmg = 25 if spell_id == "fireball" else 35
			target.take_damage(dmg)
			if ui and ui.battle_log:
				ui.battle_log.add_entry("[color=#ffaa44]%s поразил цель на %d урона![/color]" % [spell_id.capitalize(), dmg])
			if sm:
				var sk = "magic_elements" if spell_id == "fireball" else "magic_chaos"
				sm.add_skill_exp(sk, 25)
