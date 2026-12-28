class_name WorldMap
extends Node2D

var player: MapPlayer
var ui: UIRoot

func _ready() -> void:
	_build_world()

func _build_world() -> void:
	# Add background arena texture if available
	_setup_background()

	# Spawn player
	player = MapPlayer.new()
	player.name = "Player"
	player.position = Vector2(640, 400)
	add_child(player)

	# Spawn monsters with diverse positions
	var spawn_points = [
		Vector2(780, 400),
		Vector2(480, 320),
		Vector2(820, 580),
		Vector2(380, 560)
	]
	for i in range(spawn_points.size()):
		var monster = MapMonster.new()
		monster.name = "Monster_%d" % i
		monster.position = spawn_points[i]
		add_child(monster)

	# UI Layer
	ui = UIRoot.new()
	ui.name = "UIRoot"
	add_child(ui)

func _setup_background() -> void:
	var bg_paths = [
		"res://assets/background/arena_01.png",
		"res://assets/background/background_01.png",
		"res://assets/background/arena.png"
	]
	var bg_tex = null
	for p in bg_paths:
		if ResourceLoader.exists(p):
			bg_tex = load(p)
			break

	if bg_tex:
		var bg_sprite = Sprite2D.new()
		bg_sprite.name = "Background"
		bg_sprite.texture = bg_tex
		bg_sprite.position = Vector2(640, 400)
		bg_sprite.z_index = -10
		add_child(bg_sprite)
	else:
		# Draw patterned ground
		var ground = ColorRect.new()
		ground.name = "Ground"
		ground.color = Color(0.14, 0.16, 0.18)
		ground.size = Vector2(2500, 2000)
		ground.position = Vector2(-1250, -1000)
		ground.z_index = -10
		add_child(ground)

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
				var spell_name = "Огненная стрела" if spell_id == "fireball" else "Сгусток хаоса"
				ui.battle_log.add_entry("[color=#ffaa44]%s наносит %d урона![/color]" % [spell_name, dmg])
			if sm:
				var sk = "magic_elements" if spell_id == "fireball" else "magic_chaos"
				sm.add_skill_exp(sk, 25)
