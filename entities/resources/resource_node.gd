class_name ResourceNode
extends Area2D

@export var resource_type: String = "wood" # "wood" или "ore"
@export var node_name: String = "Вековое дерево"
@export var harvest_time: float = 2.5

var is_harvesting: bool = false
var harvest_timer: float = 0.0
var player_in_range: bool = false

var sprite: Sprite2D
var progress_bar: ProgressBar
var name_label: Label

func _ready() -> void:
	add_to_group("resources")
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	_setup_visuals()

func _setup_visuals() -> void:
	sprite = Sprite2D.new()
	var tex_path = "res://assets/resources/tree_wood.png" if resource_type == "wood" else "res://assets/resources/rock_ore.png"
	if ResourceLoader.exists(tex_path):
		sprite.texture = load(tex_path)
		var h = float(sprite.texture.get_height())
		if h > 0:
			var target_h = 92.0 if resource_type == "wood" else 68.0
			var sc = target_h / h
			sprite.scale = Vector2(sc, sc)
	sprite.position = Vector2(0, -24)
	add_child(sprite)

	var col = CollisionShape2D.new()
	var shape = CircleShape2D.new()
	shape.radius = 58.0
	col.shape = shape
	add_child(col)

	name_label = Label.new()
	name_label.text = "%s [E]" % node_name
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.position = Vector2(-75, -72)
	name_label.custom_minimum_size = Vector2(150, 20)
	name_label.add_theme_font_size_override("font_size", 11)
	name_label.add_theme_color_override("font_color", Color(0.75, 0.95, 0.55) if resource_type == "wood" else Color(0.75, 0.88, 1.0))
	name_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	name_label.add_theme_constant_override("outline_size", 3)
	add_child(name_label)

	progress_bar = ProgressBar.new()
	progress_bar.custom_minimum_size = Vector2(64, 9)
	progress_bar.position = Vector2(-32, -50)
	progress_bar.max_value = harvest_time
	progress_bar.visible = false
	progress_bar.show_percentage = false
	var fill_sb = StyleBoxFlat.new()
	fill_sb.bg_color = Color(0.3, 0.85, 0.35)
	progress_bar.add_theme_stylebox_override("fill", fill_sb)
	add_child(progress_bar)

func _process(delta: float) -> void:
	var e_pressed = Input.is_physical_key_pressed(KEY_E) or Input.is_action_pressed("interact")
	if player_in_range and e_pressed and not is_harvesting:
		start_harvest()

	if is_harvesting:
		harvest_timer += delta
		progress_bar.value = harvest_timer
		if harvest_timer >= harvest_time:
			complete_harvest()

func start_harvest() -> void:
	is_harvesting = true
	harvest_timer = 0.0
	progress_bar.visible = true
	var ui = get_tree().current_scene.get_node_or_null("UIRoot")
	if ui and "battle_log" in ui and ui.battle_log:
		var action = "Рубка дерева..." if resource_type == "wood" else "Добыча руды..."
		ui.battle_log.add_entry("[color=#aaaaaa]%s[/color]" % action)

func complete_harvest() -> void:
	is_harvesting = false
	progress_bar.visible = false

	var im = get_node_or_null("/root/InventoryManager")
	var sm = get_node_or_null("/root/SkillManager")
	var ui = get_tree().current_scene.get_node_or_null("UIRoot")

	var item_name = "Древесина" if resource_type == "wood" else "Железная руда"
	var skill_key = "lumberjack" if resource_type == "wood" else "miner"

	if im:
		im.add_to_backpack(item_name)
	if sm:
		sm.add_skill_exp(skill_key, 35)
	if ui and "battle_log" in ui and ui.battle_log:
		ui.battle_log.add_entry("[color=#77ffaa]Добыто: %s! (+35 опыта в навык %s)[/color]" % [item_name, "Лесоруб" if resource_type == "wood" else "Рудокоп"])

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_range = true

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_range = false
		is_harvesting = false
		progress_bar.visible = false
