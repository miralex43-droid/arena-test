extends CharacterBody2D
class_name MapPlayer

@export var speed: float = 180.0
@export var max_hp: int = 250
@export var hp: int = 250
@export var attack_damage: int = 24
@export var attack_distance: float = 65.0
@export var attack_cooldown: float = 2.0 # СТРОГО РАЗ В 2 СЕКУНДЫ

var attack_timer: float = 0.0
var target_zoom: Vector2 = Vector2(1.1, 1.1)

@onready var sprite: Sprite2D = $Sprite2D
@onready var camera: Camera2D = $Camera2D

func _ready() -> void:
	add_to_group("player")

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.is_pressed():
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			target_zoom = (target_zoom * 1.15).clamp(Vector2(0.6, 0.6), Vector2(2.0, 2.0))
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			target_zoom = (target_zoom * 0.85).clamp(Vector2(0.6, 0.6), Vector2(2.0, 2.0))

func _physics_process(delta: float) -> void:
	attack_timer = max(0.0, attack_timer - delta)
	
	if camera:
		camera.zoom = camera.zoom.lerp(target_zoom, delta * 8.0)
		
	var input_dir = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = input_dir * speed
	if input_dir.x != 0 and sprite:
		sprite.flip_h = input_dir.x < 0
	move_and_slide()
	
	# Зажимаем Пробел или ЛКМ — герой атакует строго каждые 2.0 секунды
	if Input.is_action_pressed("ui_select") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		try_attack_nearest()

func try_attack_nearest() -> void:
	if attack_timer > 0.0:
		return
		
	var monsters = get_tree().get_nodes_in_group("monsters")
	var nearest: Node2D = null
	var min_dist: float = attack_distance
	
	for m in monsters:
		if is_instance_valid(m):
			var d = global_position.distance_to(m.global_position)
			if d <= min_dist:
				min_dist = d
				nearest = m
				
	if nearest and nearest.has_method("take_damage"):
		attack_timer = attack_cooldown # Взводим 2 секунды
		
		# Расчет крита
		var is_crit = randf() < 0.2
		var dmg = attack_damage * 2 if is_crit else attack_damage
		nearest.take_damage(dmg, self)
		
		# ПРОКАЧКА НАВЫКОВ ПРИ АТАКЕ:
		var map = get_parent()
		if map and map.has_method("add_skill_exp"):
			map.add_skill_exp("attack", 6) # За факт удара
			map.add_skill_exp("strength", int(dmg * 0.5)) # Сила качается от урона
			map.add_skill_exp("agility", 8 if is_crit else 2) # Ловкость за попадание и крит

func take_damage(amount: int, _attacker: Node2D) -> void:
	hp = max(0, hp - amount)
	spawn_floating_text(str(amount), Color.ORANGE)
	
	var map = get_parent()
	if map:
		if map.has_method("update_player_hp"):
			map.update_player_hp(hp)
		if map.has_method("log_message"):
			map.log_message("[color=red]Монстр нанес вам %d урона![/color]" % amount)
		# ПРОКАЧКА НАВЫКОВ ПРИ ПОЛУЧЕНИИ УРОНА:
		if map.has_method("add_skill_exp"):
			map.add_skill_exp("defense", 5) # За то, что держали удар
			map.add_skill_exp("vitality", int(amount * 0.6)) # Живучесть от величины урона
			
	if hp <= 0:
		if map and map.has_method("log_message"):
			map.log_message("[b][color=red]Вы погибли![/color][/b]")

func spawn_floating_text(text: String, color: Color) -> void:
	var label = Label.new()
	label.text = text
	label.modulate = color
	label.top_level = true
	label.z_index = 100
	label.global_position = global_position + Vector2(-12, -45)
	get_tree().current_scene.add_child(label)
	
	var tween = label.create_tween()
	tween.tween_property(label, "global_position:y", label.global_position.y - 35.0, 0.6)
	tween.parallel().tween_property(label, "modulate:a", 0.0, 0.6)
	tween.tween_callback(label.queue_free)
