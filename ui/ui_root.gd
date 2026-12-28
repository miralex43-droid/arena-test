class_name UIRoot
extends CanvasLayer

var unit_frame: PlayerUnitFrame
var hotbar: Hotbar
var battle_log: BattleLog
var character_window: CharacterWindow
var inventory_window: InventoryWindow

func _ready() -> void:
	_create_ui_elements()

func _create_ui_elements() -> void:
	# 1. Player Unit Frame (Top-Left)
	unit_frame = PlayerUnitFrame.new()
	unit_frame.position = Vector2(20, 20)
	add_child(unit_frame)

	# 2. Hotbar (Bottom Center)
	hotbar = Hotbar.new()
	hotbar.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	hotbar.grow_horizontal = Control.GROW_DIRECTION_BOTH
	hotbar.grow_vertical = Control.GROW_DIRECTION_BEGIN
	hotbar.offset_top = -80
	hotbar.cast_spell_requested.connect(_on_spell_cast)
	add_child(hotbar)

	# 3. Battle Log (Bottom Left)
	battle_log = BattleLog.new()
	battle_log.position = Vector2(20, 620)
	add_child(battle_log)

	# 4. Windows (Character & Inventory)
	character_window = CharacterWindow.new()
	character_window.position = Vector2(320, 100)
	add_child(character_window)

	inventory_window = InventoryWindow.new()
	inventory_window.position = Vector2(640, 100)
	add_child(inventory_window)

	# 5. Bottom Right Menu Icons (C and I)
	var menu = HBoxContainer.new()
	menu.position = Vector2(1180, 710)
	menu.add_theme_constant_override("separation", 8)
	add_child(menu)

	var btn_c = Button.new()
	btn_c.text = "Персонаж [C]"
	btn_c.pressed.connect(toggle_character_window)
	menu.add_child(btn_c)

	var btn_i = Button.new()
	btn_i.text = "Рюкзак [I]"
	btn_i.pressed.connect(toggle_inventory_window)
	menu.add_child(btn_i)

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

func _on_spell_cast(spell_id: String) -> void:
	if battle_log:
		battle_log.add_entry("[color=#88ccff]Игрок активировал заклинание: %s[/color]" % spell_id)
	var world = get_parent()
	if world and world.has_method("handle_player_spell"):
		world.handle_player_spell(spell_id)
