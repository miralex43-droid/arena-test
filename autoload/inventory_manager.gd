extends Node

signal backpack_updated
signal gear_changed(slot_type: String, item_data: Variant)
signal backpack_capacity_changed(new_capacity: int)

const BASE_BACKPACK_SLOTS: int = 12

var equipped_gear: Dictionary = {
	"weapon": {"id": "iron_sword", "name": "Железный меч", "slot": "weapon", "attack": 8, "accuracy": 5},
	"shield": null,
	"helmet": null,
	"chest": {"id": "leather_chest", "name": "Кожаный доспех", "slot": "chest", "defense": 3, "hp_bonus": 15},
	"legs": null,
	"boots": null,
	"amulet": null,
	"belt": null,
	"gloves": null,
	"bag": null
}

var backpack: Array = [
	{"id": "wood_shield", "name": "Деревянный щит", "slot": "shield", "defense": 2, "evasion": 2},
	{"id": "cloth_bag", "name": "Тканевая сумка", "slot": "bag", "capacity": 6},
	{"id": "hp_pot", "name": "Зелье здоровья", "slot": "consumable", "heal": 40},
	{"id": "mp_pot", "name": "Зелье маны", "slot": "consumable", "mana": 30}
]

func get_backpack_capacity() -> int:
	var bag_item = equipped_gear.get("bag", null)
	if bag_item != null and typeof(bag_item) == TYPE_DICTIONARY:
		return BASE_BACKPACK_SLOTS + int(bag_item.get("capacity", 0))
	return BASE_BACKPACK_SLOTS

func equip_gear(item_data: Dictionary) -> bool:
	var slot = item_data.get("slot", "")
	if slot == "" or not equipped_gear.has(slot):
		return false
	var old = equipped_gear[slot]
	equipped_gear[slot] = item_data
	backpack.erase(item_data)
	if old != null:
		backpack.append(old)
	gear_changed.emit(slot, item_data)
	backpack_updated.emit()
	if slot == "bag":
		backpack_capacity_changed.emit(get_backpack_capacity())
	if has_node("/root/PlayerData"):
		get_node("/root/PlayerData").recalculate_combat_stats()
	return true

func unequip_gear(slot_type: String) -> bool:
	if not equipped_gear.has(slot_type) or equipped_gear[slot_type] == null:
		return false
	var item = equipped_gear[slot_type]
	equipped_gear[slot_type] = null
	backpack.append(item)
	gear_changed.emit(slot_type, null)
	backpack_updated.emit()
	if slot_type == "bag":
		backpack_capacity_changed.emit(get_backpack_capacity())
	if has_node("/root/PlayerData"):
		get_node("/root/PlayerData").recalculate_combat_stats()
	return true

func add_to_backpack(item: Dictionary) -> bool:
	if backpack.size() >= get_backpack_capacity():
		return false
	backpack.append(item)
	backpack_updated.emit()
	return true
