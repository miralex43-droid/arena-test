extends Node

signal stats_changed
signal level_changed(new_level: int)
signal player_died

var player_name: String = "Герой"
var player_level: int = 1
var current_exp: int = 0
var next_level_exp: int = 100

var current_hp: int = 120
var current_mp: int = 60

var base_max_hp: int = 120
var base_max_mp: int = 60
var base_attack: int = 14
var base_defense: int = 4
var base_magic_defense: int = 2
var base_accuracy: int = 85
var base_evasion: int = 8

var max_hp: int = 120
var max_mp: int = 60
var total_attack: int = 14
var total_defense: int = 4
var total_magic_defense: int = 2
var total_accuracy: int = 85
var total_evasion: int = 8

func _ready() -> void:
	recalculate_combat_stats()

func get_max_hp() -> int:
	return max_hp

func get_max_mp() -> int:
	return max_mp

func recalculate_combat_stats() -> void:
	var sm = get_node_or_null("/root/SkillManager")
	var str_lvl = sm.skills["strength"]["level"] if (sm and sm.skills.has("strength")) else 1
	var vit_lvl = sm.skills["vitality"]["level"] if (sm and sm.skills.has("vitality")) else 1
	var def_lvl = sm.skills["defense"]["level"] if (sm and sm.skills.has("defense")) else 1
	var agi_lvl = sm.skills["agility"]["level"] if (sm and sm.skills.has("agility")) else 1

	max_hp = base_max_hp + (vit_lvl - 1) * 12
	max_mp = base_max_mp
	total_attack = base_attack + (str_lvl - 1) * 3
	total_defense = base_defense + (def_lvl - 1) * 2
	total_magic_defense = base_magic_defense
	total_accuracy = base_accuracy + (agi_lvl - 1) * 2
	total_evasion = base_evasion + (agi_lvl - 1)

	if has_node("/root/InventoryManager"):
		var inv = get_node("/root/InventoryManager")
		if inv and "equipped_gear" in inv:
			for slot_key in inv.equipped_gear:
				var item = inv.equipped_gear[slot_key]
				if item and typeof(item) == TYPE_DICTIONARY:
					max_hp += item.get("hp_bonus", 0)
					max_mp += item.get("mp_bonus", 0)
					total_attack += item.get("attack", 0)
					total_defense += item.get("defense", 0)
					total_magic_defense += item.get("magic_defense", 0)
					total_accuracy += item.get("accuracy", 0)
					total_evasion += item.get("evasion", 0)

	current_hp = clampi(current_hp, 0, max_hp)
	current_mp = clampi(current_mp, 0, max_mp)
	stats_changed.emit()

func take_damage(dmg: int) -> int:
	var final_dmg = maxi(1, dmg - total_defense)
	current_hp = clampi(current_hp - final_dmg, 0, max_hp)
	if has_node("/root/SkillManager"):
		get_node("/root/SkillManager").distribute_combat_exp(8 + final_dmg, ["defense", "vitality"])
	stats_changed.emit()
	if current_hp <= 0:
		player_died.emit()
	return final_dmg

func heal(amount: int) -> int:
	var healed = mini(amount, max_hp - current_hp)
	current_hp = clampi(current_hp + healed, 0, max_hp)
	stats_changed.emit()
	return healed

func consume_mp(amount: int) -> bool:
	if current_mp >= amount:
		current_mp -= amount
		stats_changed.emit()
		return true
	return false

func restore_mp(amount: int) -> int:
	var restored = mini(amount, max_mp - current_mp)
	current_mp = clampi(current_mp + restored, 0, max_mp)
	stats_changed.emit()
	return restored

func add_exp(amount: int) -> void:
	current_exp += amount
	while current_exp >= next_level_exp:
		current_exp -= next_level_exp
		player_level += 1
		next_level_exp = int(next_level_exp * 1.35)
		base_max_hp += 15
		base_max_mp += 10
		recalculate_combat_stats()
		current_hp = max_hp
		current_mp = max_mp
		level_changed.emit(player_level)
	stats_changed.emit()
