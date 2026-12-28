extends Area2D
class_name ResourceNode

@export var resource_type: String = "wood" # "wood" или "ore"
@export var node_name: String = "Сухое дерево"
@export var harvest_time: float = 3.0

var is_harvesting: bool = false
var harvest_timer: float = 0.0
var player_in_range: bool = false
var player_ref: Node2D = null

var progress_bar: ProgressBar
var name_label: Label

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	name_label = Label.new()
	name_label.text = "%s [E]" % node_name
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.position = Vector2(-60, -45)
	name_label.size = Vector2(120, 20)
	name_label.modulate = Color(0.8, 0.9, 0.5)
	add_child(name_label)

	progress_bar = ProgressBar.new()
	progress_bar.custom_minimum_size = Vector2(60, 8)
	progress_bar.position = Vector2(-30, -20)
	progress_bar.max_value = harvest_time
	progress_bar.visible = false
	progress_bar.show_percentage = false
	add_child(progress_bar)

func _process(delta: float) -> void:
	if player_in_range and Input.is_physical_key_pressed(KEY_E) and not is_harvesting:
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
	if ui and ui.has_method("log_message"):
		var action = "Рубка древесины..." if resource_type == "wood" else "Добыча железной руды..."
		ui.log_message("[color=gray]%s[/color]" % action)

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
		sm.add_exp(skill_key, 25)
	if ui and ui.has_method("log_message"):
		ui.log_message("[color=cyan]Успешно добыто: %s! Получен опыт профессии.[/color]" % item_name)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_range = true
		player_ref = body

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_range = false
		is_harvesting = false
		progress_bar.visible = false
