@onready var grid: GridContainer = $Margin/VBox/GridContainer

func _ready() -> void:
	InventoryManager.backpack_capacity_changed.connect(_rebuild_slots)
	InventoryManager.backpack_updated.connect(_refresh_items)
	_rebuild_slots(InventoryManager.get_backpack_capacity())

func _rebuild_slots(capacity: int) -> void:
	for child in grid.get_children():
		child.queue_free()
		
	for i in range(capacity):
		var slot_btn = Button.new()
		slot_btn.custom_minimum_size = Vector2(48, 48)
		slot_btn.name = "Slot_%d" % i
		slot_btn.pressed.connect(func(): _on_slot_clicked(i))
		
		# Стилизация ячейки инвентаря
		var slot_style = StyleBoxFlat.new()
		slot_style.bg_color = Color(0.12, 0.11, 0.14, 0.95)
		slot_style.border_width_left = 1
		slot_style.border_width_top = 1
		slot_style.border_width_right = 1
		slot_style.border_width_bottom = 1
		slot_style.border_color = Color(0.35, 0.3, 0.22, 0.9)
		slot_style.corner_radius_top_left = 3
		slot_style.corner_radius_top_right = 3
		slot_style.corner_radius_bottom_right = 3
		slot_style.corner_radius_bottom_left = 3
		slot_btn.add_theme_stylebox_override("normal", slot_style)
		
		grid.add_child(slot_btn)
		
	_refresh_items()
