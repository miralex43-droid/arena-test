extends CharacterBody2D
class_name MapPlayer

@export var speed: float = 170.0
@export var max_hp: int = 200
@export var hp: int = 200
@export var attack_damage: int = 25
@export var attack_distance: float = 55.0
@export var attack_cooldown: float = 0.9

var attack_timer: float = 0.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var camera: Camera2D = $Camera2D

func _ready() -> void:
	add_to_group("player")

func _physics_process(delta: float) -> void:
	attack_timer = max(0.0, attack_timer - delta)
	
	var input_dir = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = input_dir * speed
	
	if input_dir.x != 0 and sprite:
		sprite.flip_h = input_dir.x < 0
		
	move_and_slide()
	
	if Input.is_action_just_pressed("ui_select") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		try_attack_nearest()

func try_attack_nearest() -> void:
	if attack_timer > 0.0:
		return
		
	var monsters = get_tree().get_nodes_in_group("monsters")
	var nearest: Node2D = null
	var min_dist: float = attack_distance
	
	for m in monsters:
		var d = global_position.distance_to(m.global_position)
		if d <= min_dist:
			min_dist = d
			nearest = m
			
	if nearest and nearest.has_method("take_damage"):
		attack_timer = attack_cooldown
		nearest.take_damage(attack_damage, self)

func take_damage(amount: int, _attacker: Node2D) -> void:
	hp = max(0, hp - amount)
	spawn_floating_text(str(amount), Color.ORANGE)
	var map = get_parent()
	if map and map.has_method("update_player_hp"):
		map.update_player_hp(hp)
	if map and map.has_method("log_message"):
		map.log_message("[color=red]Монстр нанес вам %d урона![/color]" % amount)
	if hp <= 0:
		if map and map.has_method("log_message"):
			map.log_message("[b][color=red]Вы погибли![/color][/b]")

func gain_experience(amount: int) -> void:
	print("Получено опыта: ", amount)

func spawn_floating_text(text: String, color: Color) -> void:
	var label = Label.new()
	label.text = text
	label.modulate = color
	label.top_level = true
	label.global_position = global_position + Vector2(-15, -45)
	get_parent().add_child(label)
	
	var tween = create_tween()
	tween.tween_property(label, "global_position:y", label.global_position.y - 30.0, 0.7)
	tween.parallel().tween_property(label, "modulate:a", 0.0, 0.7)
	tween.tween_callback(label.queue_free)
