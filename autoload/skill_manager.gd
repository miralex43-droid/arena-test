extends Node

signal skill_data_changed(skill_id: String)

# Навыки с прогрессом, замками и уровнями
var skills: Dictionary = {
	"strength": {"name": "Сила", "level": 1, "exp": 0, "max_exp": 100, "locked": false},
	"agility": {"name": "Ловкость", "level": 1, "exp": 0, "max_exp": 100, "locked": false},
	"vitality": {"name": "Живучесть", "level": 1, "exp": 0, "max_exp": 100, "locked": false},
	"defense": {"name": "Защита", "level": 1, "exp": 0, "max_exp": 100, "locked": false},
	"attack": {"name": "Атака", "level": 1, "exp": 0, "max_exp": 100, "locked": false},
	"magic_elements": {"name": "Стихии", "level": 1, "exp": 0, "max_exp": 100, "locked": false},
	"magic_light": {"name": "Свет", "level": 1, "exp": 0, "max_exp": 100, "locked": false},
	"magic_chaos": {"name": "Хаос", "level": 1, "exp": 0, "max_exp": 100, "locked": false},
	"lumberjack": {"name": "Лесоруб", "level": 1, "exp": 0, "max_exp": 100, "locked": true},
	"miner": {"name": "Рудокоп", "level": 1, "exp": 0, "max_exp": 100, "locked": true},
	"blacksmith": {"name": "Кузнец", "level": 1, "exp": 0, "max_exp": 100, "locked": true}
}

func get_max_allowed_unlocked_skills(player_lvl: int) -> int:
	if player_lvl <= 5:
		return 999
	elif player_lvl <= 10:
		return 6
	elif player_lvl <= 15:
		return 4
	elif player_lvl <= 20:
		return 2
	else:
		return 1

func get_unlocked_count() -> int:
	var c = 0
	for k in skills:
		if not skills[k].get("locked", false):
			c += 1
	return c

func can_unlock_skill(skill_id: String, player_lvl: int) -> bool:
	if not skills.has(skill_id):
		return false
	if not skills[skill_id].get("locked", false):
		return true
	var max_allowed = get_max_allowed_unlocked_skills(player_lvl)
	return get_unlocked_count() < max_allowed

func toggle_lock(skill_id: String, player_lvl: int) -> bool:
	if not skills.has(skill_id):
		return false
	var is_locked = skills[skill_id].get("locked", false)
	if is_locked:
		if can_unlock_skill(skill_id, player_lvl):
			skills[skill_id]["locked"] = false
			skill_data_changed.emit(skill_id)
			return true
		return false
	else:
		skills[skill_id]["locked"] = true
		skill_data_changed.emit(skill_id)
		return true

func add_skill_exp(skill_id: String, amount: int) -> void:
	if not skills.has(skill_id):
		return
	var s = skills[skill_id]
	if s.get("locked", false):
		return
	s["exp"] += amount
	while s["exp"] >= s["max_exp"]:
		s["exp"] -= s["max_exp"]
		s["level"] += 1
		s["max_exp"] = int(s["max_exp"] * 1.35)
	skill_data_changed.emit(skill_id)

func distribute_combat_exp(exp_pool: int, relevant_skills: Array) -> void:
	var active = []
	for s_id in relevant_skills:
		if skills.has(s_id) and not skills[s_id].get("locked", false):
			active.append(s_id)
	if active.is_empty():
		return
	var split = maxi(1, exp_pool / active.size())
	for s_id in active:
		add_skill_exp(s_id, split)

func get_player_title() -> String:
	var top_lvl = 1
	for k in skills:
		if skills[k]["level"] > top_lvl:
			top_lvl = skills[k]["level"]
	if top_lvl < 5:
		return "Новичок"
	elif top_lvl < 10:
		return "Ученик"
	elif top_lvl < 15:
		return "Любитель"
	elif top_lvl < 20:
		return "Профессионал"
	elif top_lvl < 25:
		return "Мастер"
	elif top_lvl < 30:
		return "Грандмастер"
	else:
		return "Великий"
