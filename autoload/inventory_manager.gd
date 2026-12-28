extends Node

signal backpack_updated
signal gear_changed(slot_type: String, item_data: Variant)
signal backpack_capacity_changed(new_capacity: int)

const BASE_BACKPACK_SLOTS: int = 18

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

var backpack: Array = []

func _ready() -> void:
	backpack.resize(BASE_BACKPACK_SLOTS)
	for i in range(BASE_BACKPACK_SLOTS):
		backpack[i] = null
	backpack[0] = {"id": "hp_pot", "name": "Зелье здоровья", "slot": "consumable", "heal": 45, "icon": "res://assets/items/item_hp_pot.png"}
	backpack[1] = {"id": "mp_pot", "name": "Зелье маны", "slot": "consumable", "mana": 35, "icon": "res://assets/items/item_mp_pot.png"}
	backpack[2] = {"id": "spare_sword", "name": "Клинок арены", "slot": "weapon", "attack": 11, "accuracy": 7, "icon": "res://assets/items/item_sword.png"}

func _normalize_slot(slot_name: String) -> String:
	return "legs" if slot_name == "pants" else slot_name

func get_backpack_capacity() -> int:
	var bag_item = equipped_gear.get("bag", null)
	if bag_item != null and typeof(bag_item) == TYPE_DICTIONARY:
		return BASE_BACKPACK_SLOTS + int(bag_item.get("capacity", 0))
	return BASE_BACKPACK_SLOTS

func _find_first_empty_slot() -> int:
	for i in range(backpack.size()):
		if backpack[i] == null:
			return i
	return -1

func swap_backpack_slots(from_idx: int, to_idx: int) -> void:
	if from_idx < 0 or from_idx >= backpack.size() or to_idx < 0 or to_idx >= backpack.size():
		return
	if from_idx == to_idx:
		return
	var tmp = backpack[to_idx]
	backpack[to_idx] = backpack[from_idx]
	backpack[from_idx] = tmp
	backpack_updated.emit()

func equip_from_backpack(idx: int, target_slot: String = "") -> bool:
	if idx < 0 or idx >= backpack.size() or backpack[idx] == null:
		return false
	var item_data = backpack[idx]
	if typeof(item_data) != TYPE_DICTIONARY:
		return false
	var slot = _normalize_slot(item_data.get("slot", ""))
	if slot == "consumable":
		if target_slot != "":
			return false
		var pd = get_node_or_null("/root/PlayerData")
		if pd:
			if item_data.has("heal"):
				pd.heal(int(item_data["heal"]))
			if item_data.has("mana"):
				pd.restore_mp(int(item_data["mana"]))
		backpack[idx] = null
		backpack_updated.emit()
		return true
	if target_slot != "" and _normalize_slot(target_slot) != slot:
		return false
	if slot == "" or not equipped_gear.has(slot):
		return false
	var old = equipped_gear[slot]
	equipped_gear[slot] = item_data
	backpack[idx] = old
	gear_changed.emit(slot, item_data)
	backpack_updated.emit()
	if slot == "bag":
		backpack_capacity_changed.emit(get_backpack_capacity())
	if has_node("/root/PlayerData"):
		get_node("/root/PlayerData").recalculate_combat_stats()
	return true

func equip_gear(item_data: Dictionary) -> bool:
	var idx = backpack.find(item_data)
	if idx != -1:
		return equip_from_backpack(idx)
	return false

func unequip_to_backpack(slot_type: String, target_idx: int = -1) -> bool:
	var key = _normalize_slot(slot_type)
	if not equipped_gear.has(key) or equipped_gear[key] == null:
		return false
	var item = equipped_gear[key]
	if target_idx >= 0 and target_idx < backpack.size():
		var existing = backpack[target_idx]
		if existing == null:
			backpack[target_idx] = item
			equipped_gear[key] = null
		elif typeof(existing) == TYPE_DICTIONARY and _normalize_slot(existing.get("slot", "")) == key:
			backpack[target_idx] = item
			equipped_gear[key] = existing
		else:
			var free_idx = _find_first_empty_slot()
			if free_idx == -1:
				return false
			backpack[free_idx] = item
			equipped_gear[key] = null
	else:
		var free_idx = _find_first_empty_slot()
		if free_idx == -1:
			return false
		backpack[free_idx] = item
		equipped_gear[key] = null
	gear_changed.emit(key, equipped_gear[key])
	backpack_updated.emit()
	if key == "bag":
		backpack_capacity_changed.emit(get_backpack_capacity())
	if has_node("/root/PlayerData"):
		get_node("/root/PlayerData").recalculate_combat_stats()
	return true

func unequip_gear(slot_type: String) -> bool:
	return unequip_to_backpack(slot_type, -1)

func add_to_backpack(item: Variant) -> bool:
	var free_idx = _find_first_empty_slot()
	if free_idx == -1:
		return false
	if typeof(item) == TYPE_STRING:
		var icon_path = "res://assets/resources/tree_wood.png" if "Древ" in item else "res://assets/resources/rock_ore.png"
		backpack[free_idx] = {"id": item.to_lower(), "name": item, "slot": "material", "icon": icon_path}
	elif typeof(item) == TYPE_DICTIONARY:
		backpack[free_idx] = item
	backpack_updated.emit()
	return true
