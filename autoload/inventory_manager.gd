# Добавьте в InventoryManager.gd:

signal backpack_capacity_changed(new_capacity: int)

const BASE_BACKPACK_SLOTS: int = 8 # Вместимость без надетой сумки

func get_backpack_capacity() -> int:
	var bag_item = equipped_gear.get("bag", null)
	if bag_item != null and bag_item.has("capacity"):
		return BASE_BACKPACK_SLOTS + int(bag_item["capacity"])
	return BASE_BACKPACK_SLOTS

func equip_gear(item_data: Dictionary) -> bool:
	var target_slot = item_data.get("slot", "")
	if target_slot == "" or not equipped_gear.has(target_slot):
		return false
	
	# Снятие старого предмета
	var prev_item = equipped_gear[target_slot]
	equipped_gear[target_slot] = item_data
	
	if prev_item != null:
		add_to_backpack(prev_item)
		
	gear_changed.emit(target_slot, item_data)
	PlayerData.recalculate_combat_stats()
	
	if target_slot == "bag":
		backpack_capacity_changed.emit(get_backpack_capacity())
		
	return true

func unequip_gear(slot_type: String) -> bool:
	if not equipped_gear.has(slot_type) or equipped_gear[slot_type] == null:
		return false
	var item = equipped_gear[slot_type]
	equipped_gear[slot_type] = null
	add_to_backpack(item)
	
	gear_changed.emit(slot_type, null)
	PlayerData.recalculate_combat_stats()
	
	if slot_type == "bag":
		backpack_capacity_changed.emit(get_backpack_capacity())
		
	return true
