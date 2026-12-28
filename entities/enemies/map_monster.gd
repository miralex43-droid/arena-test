class_name MapMonster
extends CharacterBody2D

@export var monster_name: String = "Скелет-воин"
@export var monster_level: int = 2
@export var monster_sprite_path: String = "res://assets/enemies/mob_skeleton.png"
@export var monster_folder: String = "skeleton_warrior"
@export var max_hp: int = 65
var current_hp: int = 65
@export var attack_power: int = 9
@export var move_speed: float = 82.0

var attack_timer: float = 0.0
const ATTACK_COOLDOWN: float = 2.0
var sprite: Sprite2D
var hp_bar: ProgressBar
var name_label: Label
var spawn_origin: Vector2

func _ready() -> void:
	add_to_group("monsters")
	current_hp = max_hp
	spawn_origin = global_position
	_setup_visuals()

func _setup_visuals() -> void:
	sprite = Sprite2D.new()
	sprite.name = "Sprite2D"
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	var monster_paths = [
		monster_sprite_path,
		"res://assets/enemies/%s/frames/idle_00.png" % monster_folder,
		"res://assets/enemies/mob_skeleton.png",
		"res://assets/enemies/skeleton_warrior/frames/idle_00.png"
	]
	for p in monster_paths:
		if p != "" and ResourceLoader.exists(p):
			sprite.texture = load(p)
			break

	if sprite.texture == null and ResourceLoader.exists("res://assets/enemies/%s/idle.png" % monster_folder):
		var full_tex: Texture2D = load("res://assets/enemies/%s/idle.png" % monster_folder)
		if full_tex:
			var h = full_tex.get_height()
			var atlas = AtlasTexture.new()
			atlas.atlas = full_tex
			atlas.region = Rect2(0, 0, h, h)
			sprite.texture = atlas

	if sprite.texture:
		var h = float(sprite.texture.get_height())
		if h > 0:
			var target_scale = 78.0 / h
			sprite.scale = Vector2(target_scale, target_scale)
	sprite.position = Vector2(0, -22)
	add_child(sprite)

	name_label = Label.new()
	name_label.name = "NameLabel"
	name_label.text = "%s [Ур. %d]" % [monster_name, monster_level]
	name_label.position = Vector2(-85, -74)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.custom_minimum_size = Vector2(170, 20)
	name_label.add_theme_font_size_override("font_size", 11)
	name_label.add_theme_color_override("font_color", Color(1.0, 0.42, 0.42))
	name_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	name_label.add_theme_constant_override("outline_size", 3)
	add_child(name_label)

	hp_bar = ProgressBar.new()
	hp_bar.custom_minimum_size = Vector2(58, 8)
	hp_bar.position = Vector2(-29, -52)
	hp_bar.max_value = max_hp
	hp_bar.value = current_hp
	hp_bar.show_percentage = false
	var bg_sb = StyleBoxFlat.new()
	bg_sb.bg_color = Color(0.15, 0.05, 0.05, 0.9)
	hp_bar.add_theme_stylebox_override("background", bg_sb)
	var fill_sb = StyleBoxFlat.new()
	fill_sb.bg_color = Color(0.88, 0.18, 0.18)
	hp_bar.add_theme_stylebox_override("fill", fill_sb)
	add_child(hp_bar)

	var col = CollisionShape2D.new()
	var shape = CircleShape2D.new()
	shape.radius = 18.0
	col.shape = shape
	add_child(col)

func _physics_process(delta: float) -> void:
	var players = get_tree().get_nodes_in_group("player")
	if players.is_empty():
		return
	var player: Node2D = players[0]
	var dist = global_position.distance_to(player.global_position)

	if dist < 280.0 and dist > 52.0:
		var dir = (player.global_position - global_position).normalized()
		velocity = dir * move_speed
		move_and_slide()
		if sprite and dir.x != 0.0:
			sprite.flip_h = dir.x < 0.0
	else:
		velocity = Vector2.ZERO

	if attack_timer > 0.0:
		attack_timer -= delta
	elif dist <= 68.0:
		_attack_player()
		attack_timer = ATTACK_COOLDOWN

func _attack_player() -> void:
	var pd = get_node_or_null("/root/PlayerData")
	if pd:
		var dealt = pd.take_damage(attack_power)
		var ui = get_tree().current_scene.get_node_or_null("UIRoot")
		if ui and "battle_log" in ui and ui.battle_log:
			ui.battle_log.add_entry("[color=#ff7777]%s атакует вас на %d ед. урона[/color]" % [monster_name, dealt])

func take_damage(amount: int) -> void:
	current_hp -= amount
	if hp_bar:
		hp_bar.value = maxi(0, current_hp)
	_spawn_floating_damage(amount)

	var ui = get_tree().current_scene.get_node_or_null("UIRoot")
	if ui and "battle_log" in ui and ui.battle_log:
		ui.battle_log.add_entry("Вы нанесли %d урона по %s" % [amount, monster_name])

	if current_hp <= 0:
		_die()

func _spawn_floating_damage(amount: int) -> void:
	var dmg_lbl = Label.new()
	dmg_lbl.text = "-%d" % amount
	dmg_lbl.top_level = true
	dmg_lbl.global_position = global_position + Vector2(-15, -65)
	dmg_lbl.add_theme_font_size_override("font_size", 14)
	dmg_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.25))
	dmg_lbl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
	dmg_lbl.add_theme_constant_override("outline_size", 3)
	get_tree().current_scene.add_child(dmg_lbl)

	var tw = dmg_lbl.create_tween()
	tw.tween_property(dmg_lbl, "global_position:y", dmg_lbl.global_position.y - 32.0, 0.65)
	tw.parallel().tween_property(dmg_lbl, "modulate:a", 0.0, 0.65)
	tw.tween_callback(dmg_lbl.queue_free)

func _die() -> void:
	var ui = get_tree().current_scene.get_node_or_null("UIRoot")
	if ui and "battle_log" in ui and ui.battle_log:
		ui.battle_log.add_entry("[color=#99ff99]%s [Ур. %d] повержен! (+30 EXP)[/color]" % [monster_name, monster_level])
	var pd = get_node_or_null("/root/PlayerData")
	if pd:
		pd.add_exp(30)
	queue_free()
