extends CanvasLayer

@onready var unit_frame: PlayerUnitFrame = $PlayerUnitFrame
@onready var hotbar: Control = $Hotbar
@onready var battle_log: Control = $BattleLog
@onready var character_window: Control = $CharacterWindow
@onready var inventory_window: Control = $InventoryWindow
@onready var bottom_menu: HBoxContainer = $BottomMenu

func _ready() -> void:
	_setup_bottom_menu()

func _setup_bottom_menu() -> void:
	if not bottom_menu:
		return
	var btn_char = bottom_menu.get_node_or_null("BtnCharacter")
	var btn_inv = bottom_menu.get_node_or_null("BtnInventory")
	
	if btn_char:
		btn_char.pressed.connect(toggle_character_window)
	if btn_inv:
		btn_inv.pressed.connect(toggle_inventory_window)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_character"): # Клавиша C
		toggle_character_window()
	elif event.is_action_pressed("toggle_inventory"): # Клавиша I
		toggle_inventory_window()

func toggle_character_window() -> void:
	if character_window:
		character_window.visible = not character_window.visible

func toggle_inventory_window() -> void:
	if inventory_window:
		inventory_window.visible = not inventory_window.visible
