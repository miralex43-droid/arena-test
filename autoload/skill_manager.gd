extends Node

signal skill_updated(skill_key)
signal rank_updated(level, title, dominant_skill, active_limit)

var player_level: int = 1
var player_title: String = "Новичок"

var skills = {
	"attack": {"name": "Атака", "level": 1, "exp": 0, "max_exp": 30, "locked": false},
	"strength": {"name": "Сила", "level": 1, "exp": 0, "max_exp": 40, "locked": false},
	"defense": {"name": "Защита", "level": 1, "exp": 0, "max_exp": 30, "locked": false},
	"vitality": {"name": "Живучесть", "level": 1, "exp": 0, "max_exp": 50, "locked": false},
	"agility": {"name": "Ловкость", "level": 1, "exp": 0, "max_exp": 35, "locked": false},
	"magic_elemental": {"name": "Стихии", "level": 1, "exp": 0, "max_exp": 40, "locked": false},
	"magic_light": {"name": "Свет", "level": 1, "exp": 0, "max_exp": 40, "locked": false},
	"magic_chaos": {"name": "Хаос", "level": 1, "exp": 0, "max_exp": 40, "locked": false},
	"lumberjack": {"name": "Лесоруб", "level": 1, "exp": 0, "max_exp": 50, "locked": false},
	"miner": {"name": "Рудокоп", "level": 1, "exp": 0, "max_exp": 50, "locked": false},
	"blacksmith": {"name": "Кузнец", "level": 1, "exp": 0, "max_exp": 50, "locked": false}
}

func _ready() -> void:
	update_player_rank()

func get_allowed_active_skills_count() -> int:
	if player_level <= 5: return 99
	elif player_level <= 10: return 6
	elif player_level <= 15: return 4
	elif player_level <= 20: return 2
	else: return 1

func toggle_lock(skill_key: String) -> bool:
	if not skills.has(skill_key): return false
	var is_locked = skills[skill_key]["locked"]

	if is_locked: # Разблокировка
		var active_count = 0
		for k in skills.keys():
			if not skills[k]["locked"]:
				active_count += 1
		if active_count >= get_allowed_active_skills_count():
			return false

	skills[skill_key]["locked"] = !is_locked
	emit_signal("skill_updated", skill_key)
	return true

# Равномерное деление пула опыта между активными навыками
func award_combat_experience(candidate_skills: Array, total_exp: int) -> void:
	var unlocked = []
	for key in candidate_skills:
		if skills.has(key) and not skills[key]["locked"]:
			unlocked.append(key)

	if unlocked.size() == 0:
		return

	var exp_per_skill = max(1, int(total_exp / unlocked.size()))
	for key in unlocked:
		add_exp(key, exp_per_skill)

func add_exp(skill_key: String, amount: int) -> void:
	if not skills.has(skill_key): return
	var s = skills[skill_key]
	if s["locked"]: return

	s["exp"] += amount
	if s["exp"] >= s["max_exp"]:
		s["exp"] -= s["max_exp"]
		s["level"] += 1
		s["max_exp"] = int(s["max_exp"] * 1.4)
		update_player_rank()
		if has_node("/root/PlayerData"):
			get_node("/root/PlayerData").recalculate_stats()

	emit_signal("skill_updated", skill_key)

func update_player_rank() -> void:
	var max_lvl = 1
	var dominant = ""
	for k in skills.keys():
		if skills[k]["level"] > max_lvl:
			max_lvl = skills[k]["level"]
			dominant = skills[k]["name"]

	player_level = max_lvl
	if player_level >= 30: player_title = "Великий"
	elif player_level >= 25: player_title = "Грандмастер"
	elif player_level >= 20: player_title = "Мастер"
	elif player_level >= 15: player_title = "Профессионал"
	elif player_level >= 10: player_title = "Любитель"
	elif player_level >= 5: player_title = "Ученик"
	else: player_title = "Новичок"

	emit_signal("rank_updated", player_level, player_title, dominant, get_allowed_active_skills_count())
