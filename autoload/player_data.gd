extends Node

signal hp_changed(current_hp, max_hp)
signal mp_changed(current_mp, max_mp)
signal player_died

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

func take_damage(amount: int) -> void:
	self.hp -= amount

func heal(amount: int) -> void:
	self.hp += amount

func use_mp(amount: int) -> bool:
	if mp >= amount:
		self.mp -= amount
		return true
	return false
