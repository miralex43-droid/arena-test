class_name UIRoot
extends CanvasLayer

var unit_frame: PlayerUnitFrame
var hotbar: Hotbar
var battle_log: BattleLog
var character_window: CharacterWindow
var inventory_window: InventoryWindow
var minimap_panel: TextureRect
var coords_label: Label

func _ready() -> void:
	_create_ui_elements()

func _create_ui_elements() -> void:
	# 1. Player Unit Frame (Верхний левый угол)
	unit_frame = PlayerUnitFrame.new()
	unit_frame.position = Vector2(18, 16)
	add_child(unit_frame)

	# 2. Миникарта (Верхний правый угол — привязка к правому краю для любого разрешения)
	minimap_panel = TextureRect.new()
	minimap_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	minimap_panel.offset_left = -200
	minimap_panel.offset_right = -16
	minimap_panel.offset_top = 16
	minimap_panel.offset_bottom = 200
	minimap_panel.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	minimap_panel.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if ResourceLoader.exists("res://assets/ui/panel_dialog.png"):
		minimap_panel.texture = load("res://assets/ui/panel_dialog.png")
	add_child(minimap_panel)

	coords_label = Label.new()
	coords_label.text = "X: 0 | Y: 0"
	coords_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	coords_label.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	coords_label.offset_top = -24
	coords_label.offset_bottom = -4
	coords_label.add_theme_font_size_override("font_size", 10)
	coords_label.add_theme_color_override("font_color", Color(0.95, 0.85, 0.55))
	coords_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	coords_label.add_theme_constant_override("outline_size", 3)
	minimap_panel.add_child(coords_label)

	# 3. Hotbar (Внизу по центру)
	hotbar = Hotbar.new()
	hotbar.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	hotbar.grow_horizontal = Control.GROW_DIRECTION_BOTH
	hotbar.grow_vertical = Control.GROW_DIRECTION_BEGIN
	hotbar.offset_top = -78
	hotbar.offset_bottom = -14
	hotbar.cast_spell_requested.connect(_on_spell_cast)
	add_child(hotbar)

	# 4. Battle Log (Нижний левый угол — без фона)
	battle_log = BattleLog.new()
	battle_log.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	battle_log.offset_left = 18
	battle_log.offset_right = 400
	battle_log.offset_top = -165
	battle_log.offset_bottom = -14
	add_child(battle_log)

	# 5. Окна Персонажа [C] и Инвентаря [I]
	character_window = CharacterWindow.new()
	character_window.position = Vector2(210, 95)
	character_window.visible = false
	add_child(character_window)

	inventory_window = InventoryWindow.new()
	inventory_window.position = Vector2(680, 95)
	inventory_window.visible = false
	add_child(inventory_window)

	# 6. Кнопки правого нижнего угла с адаптивной привязкой
	var menu = HBoxContainer.new()
	menu.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	menu.offset_left = -256
	menu.offset_right = -16
	menu.offset_top = -70
	menu.offset_bottom = -16
	menu.add_theme_constant_override("separation", 8)
	add_child(menu)

	var menu_items = [
		{"tex": "res://assets/ui/orb_or_gem_red.png", "tip": "Персонаж [C]", "cb": toggle_character_window},
		{"tex": "res://assets/ui/orb_or_gem_blue.png", "tip": "Рюкзак [I]", "cb": toggle_inventory_window},
		{"tex": "res://assets/ui/icon_lock_closed.png", "tip": "Меню умений [C]", "cb": toggle_character_window},
		{"tex": "res://assets/ui/icon_lock_open.png", "tip": "Настройки", "cb": _on_settings_pressed}
	]

	for m in menu_items:
		var btn = TextureButton.new()
		btn.custom_minimum_size = Vector2(54, 54)
		btn.ignore_texture_size = true
		btn.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		btn.tooltip_text = m["tip"]
		if ResourceLoader.exists(m["tex"]):
			btn.texture_normal = load(m["tex"])
		btn.pressed.connect(m["cb"])
		menu.add_child(btn)

func _process(_delta: float) -> void:
	var players = get_tree().get_nodes_in_group("player")
	if not players.is_empty() and coords_label:
		var p = players[0]
		coords_label.text = "X: %d | Y: %d" % [int(p.global_position.x), int(p.global_position.y)]

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_character"):
		toggle_character_window()
	elif event.is_action_pressed("toggle_inventory"):
		toggle_inventory_window()

func toggle_character_window() -> void:
	if character_window:
		character_window.visible = not character_window.visible

func toggle_inventory_window() -> void:
	if inventory_window:
		inventory_window.visible = not inventory_window.visible

func _on_settings_pressed() -> void:
	if battle_log:
		battle_log.add_entry("[color=#cfba85]Управление: WASD — ход, 1/2/3 — заклинания, E — срубить дерево/руду, C — навыки, I — рюкзак.[/color]")

func _on_spell_cast(spell_id: String) -> void:
	var world = get_parent()
	if world and world.has_method("handle_player_spell"):
		world.handle_player_spell(spell_id)
