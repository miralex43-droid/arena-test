extends SceneTree

# Запуск: godot --headless --path . --script res://tests/battle_regression.gd
# Проверяет настоящую сцену, а не копию формул. Не требует плагинов.
const Battle = preload("res://battle_scene.gd")
var battle: Battle
var checks: int = 0
var failures: int = 0

func _initialize() -> void:
	call_deferred("run")

func check(condition: bool, description: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("ОШИБКА: " + description)

func reset_skills(opened: Array = []) -> void:
	for skill in Battle.SKILL_ORDER:
		battle.attributes[skill] = 1
		battle.attribute_xp[skill] = 0.0
		battle.skill_open[skill] = opened.has(skill)
	battle.current_hp = 95
	battle.is_battle_active = true
	battle.respawn_timer.stop()
	battle.turn_timer.stop()
	battle.enemy_stats = {"name": "Скелет-страж", "max_hp": 70, "current_hp": 70, "weapon_atk": 8, "strength": 2, "armor": 2, "accuracy": 55, "dodge": 6}
	battle.update_all_ui()

func earned(skill: String) -> float:
	var total: float = battle.attribute_xp[skill]
	for level in range(1, battle.attributes[skill]):
		total += 20.0 * pow(1.35, level - 1)
	return total

func key(code: int, echo: bool = false, pressed: bool = true) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = pressed
	event.echo = echo
	root.push_input(event)

func run() -> void:
	battle = load("res://battle_scene.tscn").instantiate()
	root.add_child(battle)
	await process_frame
	check(battle.attributes.size() == 13 and battle.skill_buttons.size() == 13, "13 навыков и переключателей")
	check(battle.get_open_skills().size() == 13, "Все навыки открыты на старте")
	for skill in Battle.SKILL_ORDER:
		check(battle.attributes[skill] == 1 and battle.attribute_xp[skill] == 0, "Старт: " + skill)
	check(not battle.turn_timer.is_stopped() and battle.turn_timer.wait_time == 2.0, "Автобой запущен с интервалом 2 секунды")
	battle.turn_timer.stop()
	for pair in [[1,13],[5,13],[6,6],[10,6],[11,4],[15,4],[16,2],[20,2],[21,1],[30,1],[100,1]]:
		check(battle.get_specialization_limit(pair[0]) == pair[1], "Граница лимита %d" % pair[0])
	for pair in [[1,"Новичок"],[4,"Новичок"],[5,"Ученик"],[9,"Ученик"],[10,"Любитель"],[14,"Любитель"],[15,"Профессионал"],[19,"Профессионал"],[20,"Мастер"],[24,"Мастер"],[25,"Грандмастер"],[29,"Грандмастер"],[30,"Великий"],[100,"Великий"]]:
		check(battle.get_rank(pair[0]) == pair[1], "Граница ранга %d" % pair[0])
	for skill in Battle.SKILL_ORDER:
		reset_skills([skill])
		battle.attributes[skill] = 20
		battle.update_all_ui()
		check(battle.character_level == 20 and battle.get_dominant_skill() == skill, "MAX учитывает " + skill)
		check(battle.player_lvl_label.text == "Мастер %s · Ур. 20" % Battle.SPECIALIZATIONS[skill], "Титул " + skill)
	reset_skills()
	for skill in Battle.SKILL_ORDER:
		battle.attributes[skill] = 5
	check(battle.character_level == 5 and battle.get_dominant_skill() == "strength", "Уровень не сумма; стабильная ничья")
	for target in Battle.SKILL_ORDER:
		reset_skills([target])
		for source in Battle.SKILL_ORDER:
			battle.gain_attribute_xp(source, 0.5)
		for skill in Battle.SKILL_ORDER:
			check(is_equal_approx(earned(skill), 6.5 if skill == target else 0.0), "Единственный открытый %s, получатель %s" % [target, skill])
	reset_skills()
	for skill in Battle.SKILL_ORDER:
		battle.gain_attribute_xp(skill, 100.0)
		check(earned(skill) == 0, "Все закрыты: " + skill)
	reset_skills(["attack", "strength"])
	for skill in Battle.SKILL_ORDER:
		battle.gain_attribute_xp(skill, 2.0)
		check(earned(skill) == (2.0 if skill in ["attack", "strength"] else 0.0), "Несколько открытых: " + skill)
	battle.gain_attribute_xp("attack", -1.0)
	battle.gain_attribute_xp("attack", NAN)
	battle.gain_attribute_xp("attack", INF)
	battle.gain_attribute_xp("missing", 100.0)
	check(earned("attack") == 2.0, "Некорректный опыт не меняет прогресс")
	for level in [5,10,15,20]:
		reset_skills(Battle.SKILL_ORDER)
		battle.attributes["prof_tailor"] = level
		battle.enforce_specialization_limit("prof_tailor")
		battle.gain_attribute_xp("prof_tailor", battle.get_attr_threshold("prof_tailor"))
		var expected: Array[String] = ["prof_tailor"]
		for i in range(battle.get_specialization_limit(level + 1) - 1):
			expected.append(Battle.SKILL_ORDER[i])
		expected.sort()
		var actual := battle.get_open_skills()
		actual.sort()
		check(actual == expected and battle.character_level == level + 1, "Автозакрытие с сохранением Портного: %d" % level)
		check(battle.log_label.get_parsed_text().contains("Автоматически закрыты:"), "Сообщение об автозакрытии")
		var blocked := "magic_chaos"
		battle.skill_buttons[blocked].button_pressed = true
		battle.skill_buttons[blocked].pressed.emit()
		check(not battle.skill_open[blocked] and not battle.skill_buttons[blocked].button_pressed, "Отклонённый замок не меняет модель и кнопку")
		check(battle.log_label.get_parsed_text().split("\n", false)[-1] == Battle.LIMIT_MESSAGE, "Точный текст превышения лимита")
		battle.toggle_skill("prof_tailor")
		battle.toggle_skill(blocked)
		check(battle.skill_open[blocked], "Открытие после освобождения места")
	reset_skills(["magic_light"])
	battle.gain_attribute_xp("attack", 20.0 + 27.0 + 36.45 + 1.0)
	check(battle.character_level == 4 and is_equal_approx(battle.attribute_xp.magic_light, 1.0), "Несколько повышений, остаток опыта")

	# Детерминированные настоящие ходы: крит/обычный удар/промах/уклонение.
	var cases: Dictionary = {}
	for value in range(10000):
		seed(value)
		var hit := randi_range(1,100) <= 95
		var crit := randi_range(1,100) <= 7 if hit else false
		var incoming := randi_range(1,100) <= 95
		var case_name := "%s/%s/%s" % [hit, crit, incoming]
		if not cases.has(case_name):
			cases[case_name] = [value,hit,crit,incoming]
		if cases.size() == 6: break
	check(cases.size() == 6, "Найдены все комбинации случайных боевых событий")
	for scenario in cases.values():
		for opened in [[], ["magic_chaos"], ["prof_tailor"], Battle.SKILL_ORDER, ["attack", "defense"]]:
			reset_skills(opened)
			seed(scenario[0])
			battle._on_turn_timer_timeout()
			var damage: int = (4 if scenario[2] else 3) if scenario[1] else 0
			var awards := {"attack": 4.0 if scenario[1] else 0.0, "strength": damage * 0.75, "agility": 8.0 if scenario[2] else 0.0, "defense": 4.0 if scenario[3] else 0.0, "vitality": 9.6 if scenario[3] else 0.0}
			var total: float = 0.0
			for amount in awards.values(): total += amount
			for skill in Battle.SKILL_ORDER:
				var expected: float = 0.0
				if opened.size() == 1 and skill == opened[0]: expected = total
				elif opened.size() > 1 and opened.has(skill): expected = awards.get(skill, 0.0)
				check(is_equal_approx(earned(skill), expected), "Боевой XP: %s / %s / %s" % [scenario, opened, skill])
			check(battle.enemy_stats.current_hp == 70 - damage, "Урон противнику")
			check(battle.current_hp == (87 if scenario[3] else 95), "Урон игроку")
	reset_skills(Battle.SKILL_ORDER)
	check(not battle.character_window.visible and not battle.inventory_window.visible, "Окна скрыты при запуске")
	key(KEY_C)
	check(battle.character_window.visible, "C открывает окно через ввод viewport")
	key(KEY_C, true)
	key(KEY_C, false, false)
	check(battle.character_window.visible, "Повтор и отпускание C игнорируются")
	key(KEY_C)
	check(not battle.character_window.visible, "C закрывает окно")
	key(KEY_I)
	check(battle.inventory_window.visible, "I открывает окно")
	key(KEY_I)
	check(not battle.inventory_window.visible, "I закрывает окно")
	battle.get_node("QuickBar/Buttons/CharacterButton").pressed.emit()
	battle.get_node("QuickBar/Buttons/InventoryButton").pressed.emit()
	check(battle.inventory_window.visible and not battle.character_window.visible, "Кнопки и взаимоисключение окон")
	battle.get_node("InventoryWindow/Content/Header/Close").pressed.emit()
	check(not battle.inventory_window.visible, "X инвентаря")
	battle.toggle_character_window()
	battle.get_node("CharacterWindow/Content/Header/Close").pressed.emit()
	check(not battle.character_window.visible, "X персонажа")
	var initial_count := battle.inventory.size()
	battle.equip_item_at(0)
	check(battle.equipment.weapon.id == "sword_iron" and battle.inventory.size() == initial_count - 1, "Надевание оружия")
	battle.equip_item_at(0)
	check(battle.equipment.weapon.id == "sword_blade" and battle.inventory[0].id == "sword_iron", "Замена оружия")
	battle.slot_weapon.pressed.emit()
	check(battle.equipment.weapon == null and battle.inventory.size() == initial_count, "Снятие оружия кнопкой")
	battle.equip_item_at(-1)
	battle.equip_item_at(99)
	check(battle.inventory.size() == initial_count, "Защита индексов сумки")
	for item in battle.inventory.duplicate():
		battle.equip_item_at(battle.inventory.find(item))
	check(battle.equipment.armor != null and battle.equipment.belt != null and battle.equipment.amulet != null, "Все четыре слота экипировки")
	check(battle.get_combat_stats().max_hp == 110 and battle.get_combat_stats().max_mp == 45, "Бонусы HP/MP экипировки")
	while battle.inventory.size() < Battle.MAX_INV_SLOTS:
		battle.inventory.append(battle.equipment.weapon.duplicate())
	battle.unequip_item("weapon")
	check(battle.inventory.size() == 12 and battle.equipment.weapon != null, "Полная сумка не теряет предмет")
	battle.current_hp = 110
	battle.current_mp = 45
	battle.inventory.clear()
	battle.unequip_item("belt")
	battle.unequip_item("amulet")
	check(battle.current_hp == 95 and battle.current_mp == 25, "Снятие предмета ограничивает HP/MP")
	for slot in battle.equipment: battle.equipment[slot] = null
	reset_skills()
	await create_timer(0.9).timeout
	battle.spawn_combat_text(Vector2(100,100), "Проверка", Color.GOLD)
	var popup: Label = get_nodes_in_group("combat_text")[-1]
	await create_timer(0.2).timeout
	check(is_instance_valid(popup) and popup.position.y < 100 and popup.modulate.a < 1.0, "Всплывающий текст движется и затухает")
	await create_timer(0.7).timeout
	check(not is_instance_valid(popup), "Всплывающий текст удаляется")
	battle.enemy_stats.current_hp = 1
	seed(cases.values()[0][0])
	battle.turn_timer.start(0.05)
	await create_timer(0.2).timeout
	check(battle.enemy_stats.current_hp == 0 and battle.turn_timer.is_stopped() and not battle.respawn_timer.is_stopped(), "Реальный таймер: победа запускает респавн")
	battle.on_enemy_defeated()
	await create_timer(2.1).timeout
	check(battle.enemy_wave == 2 and battle.enemy_stats.current_hp > 0 and not battle.turn_timer.is_stopped(), "Автореспавн ровно одной волны и возобновление боя")
	battle.turn_timer.stop()
	battle.on_enemy_defeated()
	battle.finish_battle("Проверка остановки")
	await create_timer(2.1).timeout
	check(battle.enemy_wave == 2 and battle.respawn_timer.is_stopped() and battle.turn_timer.is_stopped(), "Нет респавна после завершения боя")
	reset_skills()
	battle.current_hp = 1
	for scenario in cases.values():
		if scenario[3]:
			seed(scenario[0])
			break
	battle._on_turn_timer_timeout()
	check(battle.current_hp == 0 and not battle.is_battle_active and battle.turn_timer.is_stopped(), "Поражение останавливает автобой")
	battle.queue_free()
	await process_frame
	print("ПРОВЕРКИ: %d; УСПЕШНО: %d; ОШИБОК: %d" % [checks, checks - failures, failures])
	quit(1 if failures else 0)
