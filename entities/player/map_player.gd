class_name MapPlayer
extends CharacterBody2D

@export var move_speed: float = 190.0

var target_monster: Node2D = null
var attack_timer: float = 0.0
const ATTACK_COOLDOWN: float = 2.0
var sprite: Sprite2D

func _ready() -> void:
	add_to_group("player")
	_setup_visuals()

func _setup_visuals() -> void:
	sprite = Sprite2D.new()
	sprite.name = "Sprite2D"

	# Check for real character sprite
	var char_paths = [
		"res://assets/characters/char_01/idle/char_01_idle_00.png",
		"res://assets/characters/char_01/char_01.png"
	]
	var found_tex = false
	for p in char_paths:
		if ResourceLoader.exists(p):
			sprite.texture = load(p)
			found_tex = true
			break

	if not found_tex and ResourceLoader.exists("res://assets/preview_characters.png"):
		var atlas = AtlasTexture.new()
		atlas.atlas = load("res://assets/preview_characters.png")
		atlas.region = Rect2(0, 0, 48, 64)
		sprite.texture = atlas
		found_tex = true

	if not found_tex:
		var rect = ColorRect.new()
		rect.color = Color(0.2, 0.6, 1.0)
		rect.size = Vector2(32, 48)
		rect.position = Vector2(-16, -24)
		add_child(rect)
	else:
		sprite.position = Vector2(0, -16)
		add_child(sprite)

	var col = CollisionShape2D.new()
	col.name = "Collision"
	var shape = CircleShape2D.new()
	shape.radius = 16.0
	col.shape = shape
	add_child(col)

	var cam = Camera2D.new()
	cam.name = "Camera2D"
	cam.zoom = Vector2(1.2, 1.2)
	cam.position_smoothing_enabled = true
	add_child(cam)

func _physics_process(delta: float) -> void:
	var dir = Vector2.ZERO
	if Input.is_action_pressed("move_left"): dir.x -= 1.0
	if Input.is_action_pressed("move_right"): dir.x += 1.0
	if Input.is_action_pressed("move_up"): dir.y -= 1.0
	if Input.is_action_pressed("move_down"): dir.y += 1.0

	velocity = dir.normalized() * move_speed
	move_and_slide()

	if sprite and dir.x != 0.0:
		sprite.flip_h = dir.x < 0.0

	if attack_timer > 0.0:
		attack_timer -= delta
	else:
		_check_auto_attack()

func _check_auto_attack() -> void:
	if target_monster and is_instance_valid(target_monster):
		var dist = global_position.distance_to(target_monster.global_position)
		if dist <= 85.0:
			perform_attack_on(target_monster)
			attack_timer = ATTACK_COOLDOWN

func perform_attack_on(monster: Node2D) -> void:
	var pd = get_node_or_null("/root/PlayerData")
	var sm = get_node_or_null("/root/SkillManager")
	var dmg = pd.total_attack if pd else 10
	if monster.has_method("take_damage"):
		monster.take_damage(dmg)
	if sm:
		sm.distribute_combat_exp(20, ["attack", "strength", "agility"])
	if pd:
		pd.add_exp(12)
