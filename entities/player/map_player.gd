class_name MapPlayer
extends CharacterBody2D

@export var move_speed: float = 200.0

var target_monster: Node2D = null
var attack_timer: float = 0.0
const ATTACK_COOLDOWN: float = 2.0
var sprite: Sprite2D
var overhead_label: Label
var cam: Camera2D
var walk_anim_time: float = 0.0
var base_sprite_y: float = -24.0

func _ready() -> void:
	add_to_group("player")
	_setup_visuals()
	if has_node("/root/SkillManager"):
		get_node("/root/SkillManager").skill_data_changed.connect(func(_s): _update_overhead_title())
	if has_node("/root/PlayerData"):
		get_node("/root/PlayerData").stats_changed.connect(_update_overhead_title)
		get_node("/root/PlayerData").level_changed.connect(func(_l): _update_overhead_title())
	_update_overhead_title()

func _setup_visuals() -> void:
	sprite = Sprite2D.new()
	sprite.name = "Sprite2D"
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	var char_paths = [
		"res://assets/characters/hero_knight.png",
		"res://assets/characters/char_01/frames/idle_00.png",
		"res://assets/characters/char_01/idle/char_01_idle_00.png"
	]
	for p in char_paths:
		if ResourceLoader.exists(p):
			sprite.texture = load(p)
			break

	if sprite.texture:
		var h = float(sprite.texture.get_height())
		if h > 0:
			var target_scale = 82.0 / h
			sprite.scale = Vector2(target_scale, target_scale)
	sprite.position = Vector2(0, base_sprite_y)
	add_child(sprite)

	overhead_label = Label.new()
	overhead_label.name = "OverheadLabel"
	overhead_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	overhead_label.position = Vector2(-130, -76)
	overhead_label.custom_minimum_size = Vector2(260, 22)
	overhead_label.add_theme_font_size_override("font_size", 12)
	overhead_label.add_theme_color_override("font_color", Color(1.0, 0.9, 0.5))
	overhead_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	overhead_label.add_theme_constant_override("outline_size", 4)
	add_child(overhead_label)

	var col = CollisionShape2D.new()
	var shape = CircleShape2D.new()
	shape.radius = 18.0
	col.shape = shape
	add_child(col)

	cam = Camera2D.new()
	cam.name = "Camera2D"
	cam.zoom = Vector2(1.15, 1.15)
	cam.position_smoothing_enabled = true
	add_child(cam)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and cam:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			cam.zoom = (cam.zoom + Vector2(0.1, 0.1)).clamp(Vector2(0.6, 0.6), Vector2(2.2, 2.2))
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			cam.zoom = (cam.zoom - Vector2(0.1, 0.1)).clamp(Vector2(0.6, 0.6), Vector2(2.2, 2.2))

func _update_overhead_title() -> void:
	if not overhead_label:
		return
	var pd = get_node_or_null("/root/PlayerData")
	var sm = get_node_or_null("/root/SkillManager")
	var lvl = sm.get_highest_skill_level() if (sm and sm.has_method("get_highest_skill_level")) else (pd.player_level if pd else 1)
	var status = sm.get_full_status_title() if (sm and sm.has_method("get_full_status_title")) else "Ученик Мечник"
	# Одна чистая строка со статусом без дублирования "Герой"
	overhead_label.text = "%s [Ур. %d]" % [status, lvl]

func _physics_process(delta: float) -> void:
	var dir = Vector2.ZERO
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT) or Input.is_action_pressed("move_left"):
		dir.x -= 1.0
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT) or Input.is_action_pressed("move_right"):
		dir.x += 1.0
	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP) or Input.is_action_pressed("move_up"):
		dir.y -= 1.0
	if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN) or Input.is_action_pressed("move_down"):
		dir.y += 1.0

	velocity = dir.normalized() * move_speed
	move_and_slide()

	if sprite:
		if dir.x != 0.0:
			# Поворачиваем спрайт героя в сторону движения (влево/вправо)
			sprite.flip_h = dir.x < 0.0
		if dir.length() > 0.1:
			walk_anim_time += delta * 12.0
			sprite.position.y = base_sprite_y - abs(sin(walk_anim_time)) * 4.5
		else:
			walk_anim_time = 0.0
			sprite.position.y = base_sprite_y

	if attack_timer > 0.0:
		attack_timer -= delta
	else:
		_check_auto_attack()

func _check_auto_attack() -> void:
	if not target_monster or not is_instance_valid(target_monster):
		var min_d = 95.0
		for m in get_tree().get_nodes_in_group("monsters"):
			if is_instance_valid(m):
				var d = global_position.distance_to(m.global_position)
				if d <= min_d:
					min_d = d
					target_monster = m

	if target_monster and is_instance_valid(target_monster):
		var dist = global_position.distance_to(target_monster.global_position)
		if dist <= 95.0:
			if sprite:
				sprite.flip_h = (target_monster.global_position.x < global_position.x)
			perform_attack_on(target_monster)
			attack_timer = ATTACK_COOLDOWN

func perform_attack_on(monster: Node2D) -> void:
	var pd = get_node_or_null("/root/PlayerData")
	var sm = get_node_or_null("/root/SkillManager")
	var dmg = pd.total_attack if pd else 14
	if monster.has_method("take_damage"):
		monster.take_damage(dmg)
	if sm:
		sm.distribute_combat_exp(22, ["attack", "strength", "agility"])
	if pd:
		pd.add_exp(12)
