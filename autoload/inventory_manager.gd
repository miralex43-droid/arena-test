extends Node

signal backpack_updated
signal gear_changed(slot_type: String, item_data: Variant)
signal backpack_capacity_changed(new_capacity: int)

const BASE_BACKPACK_SLOTS: int = 12

var equipped_gear: Dictionary = {
	"weapon": {"id": "iron_sword", "name": "Железный меч", "slot": "weapon", "attack": 8, "accuracy": 5, "icon": "res://assets/items/item_sword.png"},
	"shield": {"id": "wood_shield", "name": "Щит стража", "slot": "shield", "defense": 3, "evasion": 2, "icon": "res://assets/items/item_shield.png"},
	"helmet": {"id": "iron_helmet", "name": "Шлем рыцаря", "slot": "helmet", "defense": 2, "hp_bonus": 10, "icon": "res://assets/items/item_helmet.png"},
	"chest": {"id": "leather_chest", "name": "Кираса воина", "slot": "chest", "defense": 5, "hp_bonus": 25, "icon": "res://assets/items/item_chest.png"},
	"legs": null,
	"boots": {"id": "iron_boots", "name": "Сапоги похода", "slot": "boots", "defense": 2, "evasion": 3, "icon": "res://assets/items/item_boots.png"},
	"amulet": null,
	"belt": null,
	"gloves": null,
	"bag": null
}

var backpack: Array = [
	{"id": "hp_pot", "name": "Зелье здоровья", "slot": "consumable", "heal": 45, "icon": "res://assets/items/item_hp_pot.png"},
	{"id": "mp_pot", "name": "Зелье маны", "slot": "consumable", "mana": 35, "icon": "res://assets/items/item_mp_pot.png"},
	{"id": "spare_sword", "name": "Клинок арены", "slot": "weapon", "attack": 11, "accuracy": 7, "icon": "res://assets/items/item_sword.png"}
]

func get_backpack_capacity() -> int:
	var bag_item = equipped_gear.get("bag", null)
	if bag_item != null and typeof(bag_item) == TYPE_DICTIONARY:
		return BASE_BACKPACK_SLOTS + int(bag_item.get("capacity", 0))
	return BASE_BACKPACK_SLOTS

func equip_gear(item_data: Dictionary) -> bool:
	var slot = item_data.get("slot", "")
	if slot == "consumable":
		var pd = get_node_or_null("/root/PlayerData")
		if pd:
			if item_data.has("heal"):
				pd.heal(int(item_data["heal"]))
			if item_data.has("mana"):
				pd.restore_mp(int(item_data["mana"]))
		backpack.erase(item_data)
		backpack_updated.emit()
		return true
	if slot == "pants":
		slot = "legs"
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
	var key = "legs" if (slot_type == "pants" and not equipped_gear.has("pants")) else slot_type
	if not equipped_gear.has(key) or equipped_gear[key] == null:
		return false
	var item = equipped_gear[key]
	equipped_gear[key] = null
	backpack.append(item)
	gear_changed.emit(key, null)
	backpack_updated.emit()
	if key == "bag":
		backpack_capacity_changed.emit(get_backpack_capacity())
	if has_node("/root/PlayerData"):
		get_node("/root/PlayerData").recalculate_combat_stats()
	return true

func add_to_backpack(item: Variant) -> bool:
	if backpack.size() >= get_backpack_capacity():
		return false
	if typeof(item) == TYPE_STRING:
		var icon_path = "res://assets/resources/tree_wood.png" if "Древ" in item else "res://assets/resources/rock_ore.png"
		backpack.append({"id": item.to_lower(), "name": item, "slot": "material", "icon": icon_path})
	elif typeof(item) == TYPE_DICTIONARY:
		backpack.append(item)
	backpack_updated.emit()
	return true
