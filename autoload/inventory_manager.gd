extends Node

signal inventory_updated
signal equipment_updated(slot_name, item_name)

var equipment = {
	"Шлем": "",
	"Амулет": "",
	"Нагрудник": "",
	"Перчатки": "",
	"Оружие": "Старый меч",
	"Щит": "",
	"Пояс": "",
	"Штаны": "",
	"Сапоги": "",
	"Сумка": ""
}

var backpack = []

func _ready() -> void:
	backpack.resize(10)
	backpack[0] = "Зелье здоровья"
	for i in range(1, 10):
		backpack[i] = ""

func equip_item(slot: String, item: String) -> void:
	if equipment.has(slot):
		equipment[slot] = item
		emit_signal("equipment_updated", slot, item)

func unequip_item(slot: String) -> void:
	if equipment.has(slot):
		equipment[slot] = ""
		emit_signal("equipment_updated", slot, "")
