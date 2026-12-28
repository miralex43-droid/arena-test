extends CharacterBody2D
class_name MapMonster

signal died(monster)

@export var monster_name: String = "Скелет-воин"
@export var max_hp: int = 120
@export var hp: int = 120
@export var speed: float = 85.0
@export var aggro_distance: float = 240.0
@export var attack_distance: float = 60.0
@export var attack_power: int = 14
@export var physical_defense: int = 4
@export var attack_cooldown: float = 2.0

var attack_timer: float = 0.0
var spawn_point: Vector2 = Vector2.ZERO
var target: Node2D = null

@onready var sprite: Sprite2D = $Sprite2D
@onready var hp_bar: ProgressBar = $HpBar

# Таблица лута: [предмет, шанс]
var loot_table = [
	{"item": "Золото (15)", "chance": 0.80},
	{"item": "Зелье здоровья", "chance": 0.40},
	{"item": "Железная руда", "chance": 0.30},
	{"item": "Костяной кинжал", "chance": 0.15}
]

func _ready() -> void:
	spawn_point = global_position
	add_to_group("monsters")
	if hp_bar:
		hp_bar.max_value = max_hp
		hp_bar.value = hp

func _physics_process(delta: float) -> void:
	if hp <= 0: return
	attack_timer = max(0.0, attack_timer - delta)

	if not target:
		var players = get_tree().get_nodes_in_group("player")
		if players.size() > 0: target = players[0]
		return

	var dist: float = global_position.distance_to(target.global_position)
	if dist <= aggro_distance:
		if dist > attack_distance:
			var dir: Vector2 = (target.global_position - global_position).normalized()
			velocity = dir * speed
			if sprite and dir.x != 0: sprite.flip_h = dir.x < 0
			move_and_slide()
		else:
			velocity = Vector2.ZERO
			if attack_timer <= 0.0:
				perform_attack()
	else:
		if global_position.distance_to(spawn_point) > 15.0:
			var dir: Vector2 = (spawn_point - global_position).normalized()
			velocity = dir * (speed * 0.6)
			if sprite and dir.x != 0: sprite.flip_h = dir.x < 0
			move_and_slide()
		else:
			velocity = Vector2.ZERO

func perform_attack() -> void:
	attack_timer = attack_cooldown
	if target and target.has_method("take_damage"):
		target.take_damage(attack_power, self, false)

func take_damage(amount: int, attacker: Node2D, is_magic: bool = false) -> void:
	if hp <= 0: return

	var final_dmg = amount
	if not is_magic:
		final_dmg = max(1, amount - physical_defense)

	hp = max(0, hp - final_dmg)
	if hp_bar: hp_bar.value = hp

	var color = Color(0.4, 0.8, 1.0) if is_magic else Color(1.0, 0.2, 0.2)
	spawn_floating_text(str(final_dmg), color)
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
	get_tree().current_scene.add_child(label)

	var tween = label.create_tween()
	tween.tween_property(label, "global_position:y", label.global_position.y - 35.0, 0.6)
	tween.parallel().tween_property(label, "modulate:a", 0.0, 0.6)
	tween.tween_callback(label.queue_free)

func drop_loot() -> void:
	var im = get_node_or_null("/root/InventoryManager")
	var ui = get_tree().current_scene.get_node_or_null("UIRoot")
	if not im: return

	for entry in loot_table:
		if randf() <= entry["chance"]:
			if im.add_to_backpack(entry["item"]):
				if ui and ui.has_method("log_message"):
					ui.log_message("[color=gold]Добыча с монстра: получен предмет «%s»![/color]" % entry["item"])

func die() -> void:
	emit_signal("died", self)
	drop_loot()
	var ui = get_tree().current_scene.get_node_or_null("UIRoot")
	if ui and ui.has_method("log_message"):
		ui.log_message("[color=green]Побежден %s![/color]" % monster_name)
	queue_free()
