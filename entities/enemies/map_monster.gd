class_name MapMonster
extends CharacterBody2D

@export var monster_name: String = "Скелет-воин"
@export var max_hp: int = 50
var current_hp: int = 50
@export var attack_power: int = 8
@export var move_speed: float = 90.0

var player_ref: Node2D = null
var attack_timer: float = 0.0
const ATTACK_COOLDOWN: float = 2.0
var sprite: Sprite2D

func _ready() -> void:
	add_to_group("monsters")
	current_hp = max_hp
	_setup_visuals()

func _setup_visuals() -> void:
	sprite = Sprite2D.new()
	sprite.name = "Sprite2D"

	var monster_paths = [
		"res://assets/enemies/skeleton_warrior/idle/skeleton_warrior_idle_00.png",
		"res://assets/enemies/skeleton_warrior/skeleton_warrior.png"
	]
	var found = false
	for p in monster_paths:
		if ResourceLoader.exists(p):
			sprite.texture = load(p)
			found = true
			break

	if not found and ResourceLoader.exists("res://assets/preview_enemies.png"):
		var atlas = AtlasTexture.new()
		atlas.atlas = load("res://assets/preview_enemies.png")
		atlas.region = Rect2(0, 0, 48, 64)
		sprite.texture = atlas
		found = true

	if not found:
		var rect = ColorRect.new()
		rect.color = Color(0.85, 0.25, 0.25)
		rect.size = Vector2(30, 40)
		rect.position = Vector2(-15, -20)
		add_child(rect)
	else:
		sprite.position = Vector2(0, -16)
		add_child(sprite)

	var lbl = Label.new()
	lbl.name = "NameLabel"
	lbl.text = monster_name
	lbl.position = Vector2(-40, -48)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.custom_minimum_size = Vector2(80, 16)
	lbl.add_theme_font_size_override("font_size", 10)
	add_child(lbl)

	var col = CollisionShape2D.new()
	col.name = "Collision"
	var shape = CircleShape2D.new()
	shape.radius = 16.0
	col.shape = shape
	add_child(col)

func _physics_process(delta: float) -> void:
	if not player_ref or not is_instance_valid(player_ref):
		var p = get_tree().get_first_node_in_group("player")
		if p:
			player_ref = p
		return

	var dist = global_position.distance_to(player_ref.global_position)
	if dist < 340.0 and dist > 48.0:
		var dir = (player_ref.global_position - global_position).normalized()
		velocity = dir * move_speed
		move_and_slide()
		if sprite and dir.x != 0.0:
			sprite.flip_h = dir.x < 0.0
	else:
		velocity = Vector2.ZERO

	if dist <= 64.0:
		if attack_timer > 0.0:
			attack_timer -= delta
		else:
			_strike_player()
			attack_timer = ATTACK_COOLDOWN

func _strike_player() -> void:
	var pd = get_node_or_null("/root/PlayerData")
	var sm = get_node_or_null("/root/SkillManager")
	if pd:
		var taken = pd.take_damage(attack_power)
		if sm:
			sm.distribute_combat_exp(15, ["defense", "vitality"])

func take_damage(amount: int) -> void:
	current_hp -= amount
	_spawn_floating_text("-%d" % amount, Color(1, 0.9, 0.2))
	if current_hp <= 0:
		die()

func _spawn_floating_text(txt: String, col: Color) -> void:
	var lbl = Label.new()
	lbl.text = txt
	lbl.add_theme_color_override("font_color", col)
	lbl.add_theme_font_size_override("font_size", 13)
	lbl.global_position = global_position + Vector2(-12, -32)
	get_parent().add_child(lbl)
	var tw = lbl.create_tween()
	tw.tween_property(lbl, "position:y", lbl.position.y - 25, 0.8)
	tw.parallel().tween_property(lbl, "modulate:a", 0.0, 0.8)
	tw.tween_callback(lbl.queue_free)

func die() -> void:
	var pd = get_node_or_null("/root/PlayerData")
	if pd:
		pd.add_exp(35)
	queue_free()
