extends CharacterBody2D
class_name MapPlayer

@export var speed: float = 180.0
@export var attack_range: float = 65.0
@export var attack_cooldown: float = 2.0
@export var attack_power: int = 18

var attack_timer: float = 0.0
var current_target: Node2D = null

@onready var sprite: Sprite2D = $Sprite2D

func _ready() -> void:
	add_to_group("player")
	
	# Подпись с именем игрока над головой
	var name_lbl = Label.new()
	name_lbl.text = "Герой"
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_lbl.position = Vector2(-50, -42)
	name_lbl.size = Vector2(100, 20)
	name_lbl.modulate = Color(0.3, 0.9, 0.4)
	add_child(name_lbl)

func _physics_process(delta: float) -> void:
	attack_timer = max(0.0, attack_timer - delta)
	
	# Поддержка WASD и Стрелок одновременно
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
	
	# Авто-атака ближайшего монстра в радиусе действия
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
		target.take_damage(attack_power, self)
		
	var map = get_parent()
	if map:
		if map.has_method("add_skill_exp"):
			map.add_skill_exp("attack", 6)
			map.add_skill_exp("strength", 5)
			map.add_skill_exp("agility", 3)
		if map.has_method("log_message"):
			map.log_message("[color=yellow]Вы ударили %s на %d урона![/color]" % [target.get("monster_name"), attack_power])

func take_damage(amount: int, attacker: Node2D) -> void:
	var map = get_parent()
	if map and map.has_method("update_player_hp"):
		map.player_hp -= amount
		map.update_player_hp(map.player_hp)
		map.add_skill_exp("defense", 6)
		map.add_skill_exp("vitality", int(amount * 0.8))
		map.log_message("[color=red]%s наносит вам %d урона![/color]" % [attacker.get("monster_name"), amount])
