extends CharacterBody2D
class_name MapPlayer

@export var speed: float = 180.0
@export var attack_range: float = 65.0
@export var attack_cooldown: float = 2.0
@export var base_damage: int = 18

var attack_timer: float = 0.0
var current_target: Node2D = null

@onready var sprite: Sprite2D = $Sprite2D

func _ready() -> void:
	add_to_group("player")

	var name_lbl = Label.new()
	name_lbl.text = "Герой"
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_lbl.position = Vector2(-50, -42)
	name_lbl.size = Vector2(100, 20)
	name_lbl.modulate = Color(0.3, 0.9, 0.4)
	add_child(name_lbl)

func _physics_process(delta: float) -> void:
	attack_timer = max(0.0, attack_timer - delta)

	var input_vector = Vector2.ZERO
	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
		input_vector.y -= 1.0
	if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
		input_vector.y += 1.0
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
		input_vector.x -= 1.0
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
		input_vector.x += 1.0

	if input_vector != Vector2.ZERO:
		velocity = input_vector.normalized() * speed
		if sprite:
			if input_vector.x < 0:
				sprite.flip_h = true
			elif input_vector.x > 0:
				sprite.flip_h = false
	else:
		velocity = Vector2.ZERO

	move_and_slide()
	check_auto_combat()

func check_auto_combat() -> void:
	var monsters = get_tree().get_nodes_in_group("monsters")
	var nearest: Node2D = null
	var min_dist: float = attack_range

	for m in monsters:
		if is_instance_valid(m) and m.get("hp") > 0:
			var d = global_position.distance_to(m.global_position)
			if d <= min_dist:
				min_dist = d
				nearest = m

	current_target = nearest
	if current_target and attack_timer <= 0.0:
		perform_attack(current_target)

func perform_attack(target: Node2D) -> void:
	attack_timer = attack_cooldown
	if target.has_method("take_damage"):
		target.take_damage(base_damage, self)

	if has_node("/root/SkillManager"):
		get_node("/root/SkillManager").add_exp("attack", 6)
		get_node("/root/SkillManager").add_exp("strength", 5)
		get_node("/root/SkillManager").add_exp("agility", 3)

	var ui = get_tree().current_scene.get_node_or_null("UIRoot")
	if ui and ui.has_method("log_message"):
		ui.log_message("[color=yellow]Вы ударили %s на %d урона![/color]" % [target.get("monster_name"), base_damage])

func take_damage(amount: int, attacker: Node2D) -> void:
	if has_node("/root/PlayerData"):
		get_node("/root/PlayerData").take_damage(amount)
	if has_node("/root/SkillManager"):
		get_node("/root/SkillManager").add_exp("defense", 6)
		get_node("/root/SkillManager").add_exp("vitality", int(amount * 0.8))

	var ui = get_tree().current_scene.get_node_or_null("UIRoot")
	if ui and ui.has_method("log_message"):
		ui.log_message("[color=red]%s наносит вам %d урона![/color]" % [attacker.get("monster_name"), amount])
