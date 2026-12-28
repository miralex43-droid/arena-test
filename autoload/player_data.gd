extends Node

signal hp_changed(current_hp, max_hp)
signal mp_changed(current_mp, max_mp)
signal player_died
signal stats_recalculated

var max_hp: int = 250
var hp: int = 250:
	set(val):
		hp = clamp(val, 0, max_hp)
		emit_signal("hp_changed", hp, max_hp)
		if hp <= 0:
			emit_signal("player_died")

var max_mp: int = 120
var mp: int = 120:
	set(val):
		mp = clamp(val, 0, max_mp)
		emit_signal("mp_changed", mp, max_mp)

# Боевые производные параметры
var total_attack_power: int = 15
var physical_defense: int = 5
var magic_defense: int = 2
var accuracy: float = 0.85
var evasion: float = 0.08

func _ready() -> void:
	recalculate_stats()

func recalculate_stats() -> void:
	var strength = 1
	var agility = 1
	var vitality = 1
	var defense_skill = 1

	if has_node("/root/SkillManager"):
		var sm = get_node("/root/SkillManager")
		strength = sm.skills.get("strength", {}).get("level", 1)
		agility = sm.skills.get("agility", {}).get("level", 1)
		vitality = sm.skills.get("vitality", {}).get("level", 1)
		defense_skill = sm.skills.get("defense", {}).get("level", 1)

	max_hp = 200 + (vitality * 15)
	max_mp = 100 + (vitality * 5)

	# Базовые параметры от статов
	total_attack_power = 10 + int(strength * 2.5)
	physical_defense = 2 + int(defense_skill * 1.5)
	magic_defense = 2 + int(vitality * 0.5)
	accuracy = clamp(0.75 + (agility * 0.015), 0.5, 0.98)
	evasion = clamp(0.05 + (agility * 0.01), 0.02, 0.40)

	# Модификаторы снаряжения
	if has_node("/root/InventoryManager"):
		var im = get_node("/root/InventoryManager")
		var stats = im.get_equipment_bonuses()
		total_attack_power += stats["attack"]
		physical_defense += stats["armor"]
		magic_defense += stats["magic_resist"]
		accuracy += stats["accuracy"]

	emit_signal("stats_recalculated")
	emit_signal("hp_changed", hp, max_hp)
	emit_signal("mp_changed", mp, max_mp)

func take_damage(raw_amount: int, is_magic: bool = false) -> Dictionary:
	# Проверка на уклонение
	if not is_magic and randf() < evasion:
		return {"damage": 0, "dodged": true, "blocked": false}

	var def = magic_defense if is_magic else physical_defense
	var final_dmg = max(1, raw_amount - def)
	self.hp -= final_dmg
	return {"damage": final_dmg, "dodged": false, "blocked": false}

func heal(amount: int) -> void:
	self.hp += amount

func use_mp(amount: int) -> bool:
	if mp >= amount:
		self.mp -= amount
		return true
	return false
