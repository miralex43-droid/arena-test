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

func _ready() -> void:
	add_to_group("monsters")
	current_hp = max_hp
	_ensure_visuals()

func _ensure_visuals() -> void:
	if not has_node("Visual"):
		var rect = ColorRect.new()
		rect.name = "Visual"
		rect.color = Color(0.85, 0.25, 0.25)
		rect.size = Vector2(30, 40)
		rect.position = Vector2(-15, -20)
		add_child(rect)
	if not has_node("NameLabel"):
		var lbl = Label.new()
		lbl.name = "NameLabel"
		lbl.text = monster_name
		lbl.position = Vector2(-40, -42)
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.custom_minimum_size = Vector2(80, 16)
		lbl.add_theme_font_size_override("font_size", 10)
		add_child(lbl)
	if not has_node("Collision"):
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
	if dist < 320.0 and dist > 45.0:
		var dir = (player_ref.global_position - global_position).normalized()
		velocity = dir * move_speed
		move_and_slide()
	else:
		velocity = Vector2.ZERO

	if dist <= 60.0:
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
	lbl.global_position = global_position + Vector2(-12, -30)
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
