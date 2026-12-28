extends CharacterBody2D
class_name MapMonster

signal died(monster)

@export var monster_name: String = "Скелет-воин"
@export var max_hp: int = 120
@export var hp: int = 120
@export var speed: float = 85.0
@export var aggro_distance: float = 240.0
@export var attack_distance: float = 60.0 # Увеличено, чтобы доставать через коллизии
@export var attack_power: int = 12
@export var attack_cooldown: float = 2.0

var attack_timer: float = 0.0
var spawn_point: Vector2 = Vector2.ZERO
var target: Node2D = null

@onready var sprite: Sprite2D = $Sprite2D
@onready var hp_bar: ProgressBar = $HpBar

func _ready() -> void:
	spawn_point = global_position
	add_to_group("monsters")
	if hp_bar:
		hp_bar.max_value = max_hp
		hp_bar.value = hp

func _physics_process(delta: float) -> void:
	if hp <= 0:
		return
		
	attack_timer = max(0.0, attack_timer - delta)
	
	if not target:
		var players = get_tree().get_nodes_in_group("player")
		if players.size() > 0:
			target = players[0]
		return
	
	var dist: float = global_position.distance_to(target.global_position)
	
	if dist <= aggro_distance:
		if dist > attack_distance:
			var dir: Vector2 = (target.global_position - global_position).normalized()
			velocity = dir * speed
			if sprite and dir.x != 0:
				sprite.flip_h = dir.x < 0
			move_and_slide()
		else:
			# Подошли на дистанцию удара — останавливаемся и бьем
			velocity = Vector2.ZERO
			if attack_timer <= 0.0:
				perform_attack()
	else:
		# Возврат к спавну
		if global_position.distance_to(spawn_point) > 15.0:
			var dir: Vector2 = (spawn_point - global_position).normalized()
			velocity = dir * (speed * 0.6)
			if sprite and dir.x != 0:
				sprite.flip_h = dir.x < 0
			move_and_slide()
		else:
			velocity = Vector2.ZERO

func perform_attack() -> void:
	attack_timer = attack_cooldown
	if target and target.has_method("take_damage"):
		target.take_damage(attack_power, self)

func take_damage(amount: int, attacker: Node2D) -> void:
	if hp <= 0:
		return
		
	hp = max(0, hp - amount)
	if hp_bar:
		hp_bar.value = hp
	
	spawn_floating_text(str(amount), Color.RED)
	target = attacker
	
	if hp <= 0:
		die()

func spawn_floating_text(text: String, color: Color) -> void:
	var label = Label.new()
	label.text = text
	label.modulate = color
	label.top_level = true
	label.z_index = 100
	label.global_position = global_position + Vector2(-12, -45)
	
	# Добавляем в корневую сцену, чтобы метка жила независимо от монстра
	get_tree().current_scene.add_child(label)
	
	var tween = label.create_tween()
	tween.tween_property(label, "global_position:y", label.global_position.y - 35.0, 0.6)
	tween.parallel().tween_property(label, "modulate:a", 0.0, 0.6)
	tween.tween_callback(label.queue_free)

func die() -> void:
	emit_signal("died", self)
	var map = get_parent()
	if map and map.has_method("on_monster_killed"):
		map.on_monster_killed(monster_name, 45)
	queue_free()
