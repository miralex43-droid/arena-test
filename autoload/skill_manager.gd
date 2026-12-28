extends Node

signal skill_data_changed(skill_id: String)

var skills: Dictionary = {
	"strength": {"name": "Сила", "spec": "Силач", "level": 1, "exp": 0, "max_exp": 100, "locked": false},
	"agility": {"name": "Ловкость", "spec": "Ловкач", "level": 1, "exp": 0, "max_exp": 100, "locked": false},
	"vitality": {"name": "Живучесть", "spec": "Страж", "level": 1, "exp": 0, "max_exp": 100, "locked": false},
	"defense": {"name": "Защита", "spec": "Щитоносец", "level": 1, "exp": 0, "max_exp": 100, "locked": false},
	"attack": {"name": "Атака", "spec": "Мечник", "level": 5, "exp": 20, "max_exp": 140, "locked": false},
	"magic_elements": {"name": "Стихии", "spec": "Маг Стихий", "level": 1, "exp": 0, "max_exp": 100, "locked": false},
	"magic_light": {"name": "Свет", "spec": "Жрец Света", "level": 1, "exp": 0, "max_exp": 100, "locked": false},
	"magic_chaos": {"name": "Хаос", "spec": "Чернокнижник", "level": 1, "exp": 0, "max_exp": 100, "locked": false},
	"lumberjack": {"name": "Лесоруб", "spec": "Лесоруб", "level": 1, "exp": 0, "max_exp": 100, "locked": false},
	"miner": {"name": "Рудокоп", "spec": "Рудокоп", "level": 1, "exp": 0, "max_exp": 100, "locked": false},
	"blacksmith": {"name": "Кузнец", "spec": "Кузнец", "level": 1, "exp": 0, "max_exp": 100, "locked": false}
}

func get_highest_skill_level() -> int:
	var top_lvl = 1
	for k in skills:
		if skills[k]["level"] > top_lvl:
			top_lvl = skills[k]["level"]
	return top_lvl

func get_max_allowed_unlocked_skills(player_lvl: int = -1) -> int:
	var lvl = get_highest_skill_level() if player_lvl < 0 else player_lvl
	if lvl <= 5: return 999
	elif lvl <= 10: return 6
	elif lvl <= 15: return 4
	elif lvl <= 20: return 2
	else: return 1

func get_unlocked_count() -> int:
	var c = 0
	for k in skills:
		if not skills[k].get("locked", false):
			c += 1
	return c

func toggle_skill_lock(skill_id: String) -> bool:
	if not skills.has(skill_id):
		return false
	var is_locked = skills[skill_id].get("locked", false)
	if is_locked:
		if get_unlocked_count() >= get_max_allowed_unlocked_skills():
			return false
		skills[skill_id]["locked"] = false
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
		if has_node("/root/PlayerData"):
			var pd = get_node("/root/PlayerData")
			pd.player_level = get_highest_skill_level()
			pd.recalculate_combat_stats()
	skill_data_changed.emit(skill_id)

func distribute_combat_exp(exp_pool: int, relevant_skills: Array) -> void:
	var active = []
	for s_id in relevant_skills:
		if skills.has(s_id) and not skills[s_id].get("locked", false):
			active.append(s_id)
	if active.is_empty():
		return
	var split = maxi(1, int(exp_pool / active.size()))
	for s_id in active:
		add_skill_exp(s_id, split)

func get_player_title() -> String:
	var top_lvl = get_highest_skill_level()
	if top_lvl < 5: return "Новичок"
	elif top_lvl < 10: return "Ученик"
	elif top_lvl < 15: return "Любитель"
	elif top_lvl < 20: return "Профессионал"
	elif top_lvl < 25: return "Мастер"
	elif top_lvl < 30: return "Грандмастер"
	else: return "Великий"

func get_dominant_profession() -> String:
	var best_id = "attack"
	var best_val = -1
	for k in skills:
		var score = skills[k]["level"] * 10000 + skills[k]["exp"]
		if score > best_val:
			best_val = score
			best_id = k
	return skills[best_id].get("spec", "Мечник")

func get_full_status_title() -> String:
	return "%s %s" % [get_player_title(), get_dominant_profession()]
