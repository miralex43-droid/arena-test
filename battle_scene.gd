extends Control

# HUD игрока
@onready var player_hp_bar: ProgressBar = $TopLeftHUD/PlayerVBox/HPBar
@onready var player_hp_label: Label = $TopLeftHUD/PlayerVBox/HPBar/HPLabel
@onready var player_mp_bar: ProgressBar = $TopLeftHUD/PlayerVBox/MPBar
@onready var player_mp_label: Label = $TopLeftHUD/PlayerVBox/MPBar/MPLabel
@onready var player_lvl_label: Label = $TopLeftHUD/PlayerVBox/LevelLabel
@onready var player_xp_bar: ProgressBar = $TopLeftHUD/PlayerVBox/XPBar

# Центр арены
@onready var player_avatar: TextureRect = $CenterArena/PlayerContainer/PlayerAvatar
@onready var enemy_avatar: TextureRect = $CenterArena/EnemyContainer/EnemyAvatar
@onready var enemy_hp_bar: ProgressBar = $CenterArena/EnemyContainer/EnemyHPBar
@onready var enemy_hp_label: Label = $CenterArena/EnemyContainer/EnemyHPBar/EnemyHPLabel
@onready var enemy_name_label: Label = $CenterArena/EnemyContainer/EnemyName

# Лог боя
@onready var log_label: RichTextLabel = $BottomLeftLog/BattleLog

# Пути соответствуют окнам в battle_scene.tscn.
@onready var character_window: PanelContainer = $CharacterWindow
@onready var inventory_window: PanelContainer = $InventoryWindow
@onready var skills_content: VBoxContainer = $CharacterWindow/Content/Scroll/Skills
@onready var limit_label: Label = $CharacterWindow/Content/LimitLabel
@onready var slot_weapon: Button = $InventoryWindow/Content/Scroll/Items/EquipSlots/WeaponSlot
@onready var slot_armor: Button = $InventoryWindow/Content/Scroll/Items/EquipSlots/ArmorSlot
@onready var slot_belt: Button = $InventoryWindow/Content/Scroll/Items/EquipSlots/BeltSlot
@onready var slot_amulet: Button = $InventoryWindow/Content/Scroll/Items/EquipSlots/AmuletSlot
@onready var summary_label: Label = $InventoryWindow/Content/Scroll/Items/CombatSummary
@onready var inventory_grid: GridContainer = $InventoryWindow/Content/Scroll/Items/InventoryGrid
@onready var turn_timer: Timer = $TurnTimer
@onready var respawn_timer: Timer = $RespawnTimer

# Порядок задаёт разрешение ничьих и порядок автоматического закрытия.
const SKILL_ORDER = [
	"strength", "agility", "vitality", "defense", "attack",
	"magic_elemental", "magic_light", "magic_chaos",
	"prof_woodcutter", "prof_miner", "prof_carpenter", "prof_blacksmith", "prof_tailor"
]
const SKILL_NAMES = {
	"strength": "Сила", "agility": "Ловкость", "vitality": "Живучесть",
	"defense": "Защита", "attack": "Атака", "magic_elemental": "Магия стихий",
	"magic_light": "Магия света", "magic_chaos": "Магия хаоса",
	"prof_woodcutter": "Лесоруб", "prof_miner": "Рудокоп", "prof_carpenter": "Плотник",
	"prof_blacksmith": "Кузнец", "prof_tailor": "Портной"
}
const SPECIALIZATIONS = {
	"strength": "Силач", "agility": "Ловкач", "vitality": "Витязь",
	"defense": "Страж", "attack": "Мечник", "magic_elemental": "Стихийник",
	"magic_light": "Светоносец", "magic_chaos": "Заклинатель хаоса",
	"prof_woodcutter": "Лесоруб", "prof_miner": "Рудокоп", "prof_carpenter": "Плотник",
	"prof_blacksmith": "Кузнец", "prof_tailor": "Портной"
}
const LIMIT_MESSAGE = "Превышен лимит специализации для вашего уровня!"
const SLOT_NAMES = {"weapon": "Оружие", "armor": "Броня", "belt": "Пояс", "amulet": "Амулет"}

func play_hit_anim(target_node: Control):
	var tween = create_tween()
	var orig_scale = target_node.scale
	target_node.modulate = Color(1.8, 0.4, 0.4) # кратковременная красная вспышка
	tween.tween_property(target_node, "position:x", target_node.position.x + 8, 0.04)
	tween.tween_property(target_node, "position:x", target_node.position.x - 8, 0.04)
	tween.tween_property(target_node, "position:x", target_node.position.x, 0.04)
	tween.parallel().tween_property(target_node, "modulate", Color.WHITE, 0.12)

var attributes: Dictionary = {}
var attribute_xp: Dictionary = {}
var skill_open: Dictionary = {}
var skill_labels: Dictionary = {}
var skill_buttons: Dictionary = {}
var character_level: int:
	get:
		return int(attributes[get_dominant_skill()])

func _init() -> void:
	for skill in SKILL_ORDER:
		attributes[skill] = 1
		attribute_xp[skill] = 0.0
		skill_open[skill] = true

var current_hp: int = 100
var current_mp: int = 30

var equipment = {
	"weapon": null,
	"armor": null,
	"belt": null,
	"amulet": null
}

const MAX_INV_SLOTS: int = 12
var inventory: Array = []

# Монстр
var enemy_wave: int = 1
var enemy_stats = {
	"name": "Скелет-страж",
	"max_hp": 70,
	"current_hp": 70,
	"weapon_atk": 8,
	"strength": 2,
	"armor": 2,
	"accuracy": 55,
	"dodge": 6
}

var is_battle_active: bool = true

func _ready() -> void:
	build_skill_rows()
	build_inventory_cells()
	$QuickBar/Buttons/CharacterButton.pressed.connect(toggle_character_window)
	$QuickBar/Buttons/InventoryButton.pressed.connect(toggle_inventory_window)
	$CharacterWindow/Content/Header/Close.pressed.connect(character_window.hide)
	$InventoryWindow/Content/Header/Close.pressed.connect(inventory_window.hide)
	respawn_timer.timeout.connect(spawn_next_enemy)
	inventory = [
		{"id": "sword_iron", "name": "Железный меч", "slot": "weapon", "atk": 10, "acc": 5},
		{"id": "sword_blade", "name": "Тесак наемника", "slot": "weapon", "atk": 16, "acc": 8},
		{"id": "armor_leather", "name": "Кожаный доспех", "slot": "armor", "def": 4, "dodge": 3},
		{"id": "armor_plate", "name": "Тяжелый панцирь", "slot": "armor", "def": 10, "dodge": -2},
		{"id": "belt_hunter", "name": "Пояс стойкости", "slot": "belt", "def": 2, "max_hp": 15},
		{"id": "amulet_mana", "name": "Оберег истока", "slot": "amulet", "mag_def": 6, "max_mp": 20}
	]

	slot_weapon.pressed.connect(func(): unequip_item("weapon"))
	slot_armor.pressed.connect(func(): unequip_item("armor"))
	slot_belt.pressed.connect(func(): unequip_item("belt"))
	slot_amulet.pressed.connect(func(): unequip_item("amulet"))

	var totals = get_combat_stats()
	current_hp = totals["max_hp"]
	current_mp = totals["max_mp"]

	update_all_ui()
	add_log("[color=yellow]Бой начался! Характеристики качаются от действий в бою.[/color]")

	turn_timer.timeout.connect(_on_turn_timer_timeout)
	turn_timer.start(2.0)

func get_dominant_skill() -> String:
	var best: String = SKILL_ORDER[0]
	for skill in SKILL_ORDER:
		if attributes[skill] > attributes[best]:
			best = skill
	return best

func get_rank(level: int) -> String:
	if level < 5: return "Новичок"
	if level < 10: return "Ученик"
	if level < 15: return "Любитель"
	if level < 20: return "Профессионал"
	if level < 25: return "Мастер"
	if level < 30: return "Грандмастер"
	return "Великий"

func get_specialization_limit(level: int) -> int:
	if level <= 5: return 13
	if level <= 10: return 6
	if level <= 15: return 4
	if level <= 20: return 2
	return 1

func get_open_skills() -> Array[String]:
	var result: Array[String] = []
	for skill in SKILL_ORDER:
		if skill_open[skill]:
			result.append(skill)
	return result

func toggle_skill(skill: String) -> void:
	if not skill_open.has(skill):
		return
	if not skill_open[skill] and get_open_skills().size() >= get_specialization_limit(character_level):
		add_log("[color=#f1c878]%s[/color]" % LIMIT_MESSAGE)
		skill_buttons[skill].set_pressed_no_signal(false)
		return
	skill_open[skill] = not skill_open[skill]
	update_all_ui()

func enforce_specialization_limit(training_skill: String) -> void:
	var opened := get_open_skills()
	var limit := get_specialization_limit(character_level)
	if opened.size() <= limit:
		return
	# Сначала тренируемый навык, затем остальные в фиксированном порядке.
	if opened.has(training_skill):
		opened.erase(training_skill)
		opened.push_front(training_skill)
	var closed: Array[String] = []
	for i in range(limit, opened.size()):
		skill_open[opened[i]] = false
		closed.append(get_stat_rus_name(opened[i]))
	add_log("[color=#f1c878]Уровень %d: лимит — %d. Автоматически закрыты: %s. Тренировка сохранена: %s.[/color]" % [character_level, limit, ", ".join(closed), get_stat_rus_name(training_skill)])

# Сохранён исходный порог опыта отдельного навыка.
func get_attr_threshold(stat_name: String) -> float:
	return 20.0 * pow(1.35, attributes[stat_name] - 1)

# Единая точка начисления: один открытый получает весь опыт любого источника.
func gain_attribute_xp(stat_name: String, amount: float) -> void:
	if not attributes.has(stat_name) or amount <= 0.0 or not is_finite(amount):
		return
	var opened := get_open_skills()
	if opened.is_empty():
		return
	var target: String = opened[0] if opened.size() == 1 else stat_name
	if not skill_open[target]:
		return
	attribute_xp[target] += amount
	var threshold := get_attr_threshold(target)
	while attribute_xp[target] >= threshold:
		var previous_level := character_level
		attribute_xp[target] -= threshold
		attributes[target] += 1
		threshold = get_attr_threshold(target)
		var stat_rus := get_stat_rus_name(target)
		add_log("[b][color=#8de0dd]Навык повышен! %s: %d.[/color][/b]" % [stat_rus, attributes[target]])
		spawn_combat_text(player_avatar.global_position + Vector2(10, -40), "+1 %s" % stat_rus, Color.AQUA)
		if character_level > previous_level:
			enforce_specialization_limit(target)
			add_log("[b][color=#f1c878]Уровень %d — %s %s.[/color][/b]" % [character_level, get_rank(character_level), SPECIALIZATIONS[get_dominant_skill()]])
	update_all_ui()

func get_stat_rus_name(stat_name: String) -> String:
	return SKILL_NAMES.get(stat_name, stat_name)

func toggle_character_window() -> void:
	character_window.visible = not character_window.visible
	inventory_window.hide()

func toggle_inventory_window() -> void:
	inventory_window.visible = not inventory_window.visible
	character_window.hide()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.ctrl_pressed or event.alt_pressed or event.meta_pressed:
			return
		var code: int = event.physical_keycode if event.physical_keycode != 0 else event.keycode
		match code:
			KEY_C:
				toggle_character_window()
				get_viewport().set_input_as_handled()
			KEY_I:
				toggle_inventory_window()
				get_viewport().set_input_as_handled()

func build_skill_rows() -> void:
	for skill in SKILL_ORDER:
		if skill in ["strength", "magic_elemental", "prof_woodcutter"]:
			var heading := Label.new()
			heading.text = {"strength": "ХАРАКТЕРИСТИКИ", "magic_elemental": "МАГИЯ · заклинания пока недоступны", "prof_woodcutter": "ПРОФЕССИИ · крафт пока недоступен"}[skill]
			heading.add_theme_color_override("font_color", Color("f1c878"))
			skills_content.add_child(heading)
		var row := HBoxContainer.new()
		var caption := Label.new()
		caption.text = get_stat_rus_name(skill)
		caption.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var value := Label.new()
		value.custom_minimum_size.x = 110
		var button := Button.new()
		button.custom_minimum_size = Vector2(140, 36)
		button.toggle_mode = true
		button.pressed.connect(toggle_skill.bind(skill))
		row.add_child(caption)
		row.add_child(value)
		row.add_child(button)
		skills_content.add_child(row)
		skill_labels[skill] = value
		skill_buttons[skill] = button

func get_combat_stats() -> Dictionary:
	var equip_atk = 0
	var equip_def = 0
	var equip_mag_def = 0
	var equip_acc = 0
	var equip_dodge = 0
	var bonus_hp = 0
	var bonus_mp = 0

	for slot in equipment:
		var it = equipment[slot]
		if it != null:
			equip_atk += it.get("atk", 0)
			equip_def += it.get("def", 0)
			equip_mag_def += it.get("mag_def", 0)
			equip_acc += it.get("acc", 0)
			equip_dodge += it.get("dodge", 0)
			bonus_hp += it.get("max_hp", 0)
			bonus_mp += it.get("max_mp", 0)

	var calculated_max_hp = 80 + (attributes["vitality"] * 15) + bonus_hp
	var calculated_max_mp = 20 + (attributes["vitality"] * 5) + bonus_mp
	var total_atk = (attributes["attack"] * 2) + (attributes["strength"] * 3) + equip_atk
	var total_def = (attributes["defense"] * 2) + equip_def
	var total_acc = 50 + (attributes["agility"] * 4) + equip_acc
	var total_dodge = 5 + (attributes["agility"] * 2) + equip_dodge
	var crit_chance = clampi(5 + attributes["agility"] * 2, 5, 50)

	return {
		"max_hp": calculated_max_hp,
		"max_mp": calculated_max_mp,
		"atk": total_atk,
		"def": total_def,
		"mag_def": equip_mag_def,
		"acc": total_acc,
		"dodge": total_dodge,
		"crit_chance": crit_chance
	}

func update_all_ui() -> void:
	var stats = get_combat_stats()
	current_hp = mini(current_hp, stats["max_hp"])
	current_mp = mini(current_mp, stats["max_mp"])

	# Верхний левый HUD
	player_lvl_label.text = "%s %s · Ур. %d" % [get_rank(character_level), SPECIALIZATIONS[get_dominant_skill()], character_level]
	player_hp_bar.max_value = stats["max_hp"]
	player_hp_bar.value = current_hp
	player_hp_label.text = "HP: %d / %d" % [current_hp, stats["max_hp"]]

	player_mp_bar.max_value = stats["max_mp"]
	player_mp_bar.value = current_mp
	player_mp_label.text = "MP: %d / %d" % [current_mp, stats["max_mp"]]

	var dominant := get_dominant_skill()
	player_xp_bar.max_value = get_attr_threshold(dominant)
	player_xp_bar.value = attribute_xp[dominant]
	player_xp_bar.tooltip_text = "Прогресс ведущего навыка: %s. Уровень героя = максимум всех навыков." % get_stat_rus_name(dominant)

	# Враг
	enemy_hp_bar.max_value = enemy_stats["max_hp"]
	enemy_hp_bar.value = enemy_stats["current_hp"]
	enemy_hp_label.text = "HP: %d / %d" % [enemy_stats["current_hp"], enemy_stats["max_hp"]]
	enemy_name_label.text = "%s (Волна %d)" % [enemy_stats["name"], enemy_wave]

	limit_label.text = "Открыто: %d / %d · Уровень = высший навык" % [get_open_skills().size(), get_specialization_limit(character_level)]
	for skill in SKILL_ORDER:
		skill_labels[skill].text = "%d (%d%%)" % [attributes[skill], int(attribute_xp[skill] / get_attr_threshold(skill) * 100)]
		skill_buttons[skill].text = "🔓 Открыт" if skill_open[skill] else "🔒 Закрыт"
		skill_buttons[skill].set_pressed_no_signal(skill_open[skill])
		skill_buttons[skill].tooltip_text = "Разрешить или запретить получение опыта. Единственный открытый навык получает весь боевой опыт."
	var slots := {"weapon": slot_weapon, "armor": slot_armor, "belt": slot_belt, "amulet": slot_amulet}
	for slot in slots:
		var item = equipment[slot]
		slots[slot].text = SLOT_NAMES[slot] + ": " + (item_description(item) if item != null else "[Пусто]")
		slots[slot].tooltip_text = "Нажмите, чтобы снять" if item != null else "Нет экипировки"

	summary_label.text = "Атака: %d | Защита: %d | Меткость: %d%% | Крит: %d%%" % [stats["atk"], stats["def"], stats["acc"], stats["crit_chance"]]

	update_inventory_cells()

func item_description(item: Dictionary) -> String:
	var bonuses: Array[String] = []
	var names := {"atk": "атака", "def": "защита", "mag_def": "маг. защита", "acc": "меткость", "dodge": "уклонение", "max_hp": "HP", "max_mp": "MP"}
	for key in names:
		if item.has(key):
			bonuses.append("%+d %s" % [item[key], names[key]])
	return "%s\n%s" % [item["name"], ", ".join(bonuses)]

func build_inventory_cells() -> void:
	for i in range(MAX_INV_SLOTS):
		var button := Button.new()
		button.custom_minimum_size = Vector2(170, 80)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.pressed.connect(equip_item_at.bind(i))
		inventory_grid.add_child(button)

func update_inventory_cells() -> void:
	for i in range(MAX_INV_SLOTS):
		var button: Button = inventory_grid.get_child(i)
		button.disabled = i >= inventory.size()
		if i < inventory.size():
			button.text = item_description(inventory[i])
			button.tooltip_text = "Надеть: " + SLOT_NAMES[inventory[i]["slot"]]
		else:
			button.text = "Пустой слот"
			button.tooltip_text = ""

func equip_item_at(index: int) -> void:
	if index < 0 or index >= inventory.size():
		return
	var item = inventory[index]
	var slot = item["slot"]

	if equipment[slot] != null:
		var prev = equipment[slot]
		equipment[slot] = item
		inventory[index] = prev
	else:
		equipment[slot] = item
		inventory.remove_at(index)

	add_log("Вы надели: [color=green]%s[/color]" % item["name"])
	update_all_ui()

func unequip_item(slot: String) -> void:
	if equipment[slot] == null:
		return
	if inventory.size() >= MAX_INV_SLOTS:
		add_log("[color=red]Инвентарь полон![/color]")
		return

	var item = equipment[slot]
	equipment[slot] = null
	inventory.append(item)
	add_log("Вы сняли: [color=gray]%s[/color]" % item["name"])
	update_all_ui()

func _on_turn_timer_timeout() -> void:
	if not is_battle_active or not respawn_timer.is_stopped():
		return

	var stats = get_combat_stats()

	# 1. Атака игрока
	var hit_chance: int = clampi(50 + (stats["acc"] - enemy_stats["dodge"]), 10, 95)
	if randi_range(1, 100) <= hit_chance:
		# Навык АТАКА качается за каждое попадание
		gain_attribute_xp("attack", 4.0)

		var raw_dmg: int = maxi(1, stats["atk"] - enemy_stats["armor"])

		# Проверка на критический удар (Ловкость качается сильнее)
		var is_crit: bool = (randi_range(1, 100) <= stats["crit_chance"])
		if is_crit:
			raw_dmg = int(raw_dmg * 1.5)
			gain_attribute_xp("agility", 8.0)
			spawn_combat_text(enemy_avatar.global_position + Vector2(20, -30), "КРИТ! -%d" % raw_dmg, Color.GOLD)
			add_log("[b][color=gold]КРИТИЧЕСКИЙ УДАР![/color][/b] Нанесено %d урона!" % raw_dmg)
		else:
			spawn_combat_text(enemy_avatar.global_position + Vector2(25, -20), "-%d" % raw_dmg, Color.RED)
			add_log("Герой наносит [color=red]%d[/color] урона по врагу." % raw_dmg)

		# Навык СИЛА качается в зависимости от того, как больно ударили
		gain_attribute_xp("strength", float(raw_dmg) * 0.75)

		enemy_stats["current_hp"] = maxi(0, enemy_stats["current_hp"] - raw_dmg)
	else:
		spawn_combat_text(enemy_avatar.global_position + Vector2(20, -20), "Промах", Color.GRAY)
		add_log("Герой [color=gray]промахнулся[/color]!")

	update_all_ui()

	if enemy_stats["current_hp"] <= 0:
		on_enemy_defeated()
		return

	# 2. Ответная атака врага
	var enemy_hit_chance: int = clampi(50 + (enemy_stats["accuracy"] - stats["dodge"]), 10, 95)
	if randi_range(1, 100) <= enemy_hit_chance:
		# Навык ЗАЩИТА качается, когда нас бьют
		gain_attribute_xp("defense", 4.0)

		var raw_enemy_dmg = enemy_stats["weapon_atk"] + enemy_stats["strength"]
		var dmg_to_player: int = maxi(1, raw_enemy_dmg - stats["def"])

		# Навык ЖИВУЧЕСТЬ качается от того, насколько сильно прилетело
		gain_attribute_xp("vitality", float(dmg_to_player) * 1.2)

		current_hp = maxi(0, current_hp - dmg_to_player)
		spawn_combat_text(player_avatar.global_position + Vector2(25, -20), "-%d" % dmg_to_player, Color.CORAL)
		add_log("%s ударил вас на [color=red]%d[/color] урона!" % [enemy_stats["name"], dmg_to_player])
	else:
		spawn_combat_text(player_avatar.global_position + Vector2(20, -20), "Уклонение", Color.CORNFLOWER_BLUE)
		add_log("%s [color=gray]промахнулся[/color] по вам!" % enemy_stats["name"])

	update_all_ui()

	if current_hp <= 0:
		finish_battle("Вы пали в бою...")
		return

func on_enemy_defeated() -> void:
	if not is_battle_active or not respawn_timer.is_stopped():
		return
	turn_timer.stop()
	add_log("[b][color=green]Враг повержен![/color][/b]")
	update_all_ui()

	# Автореспавн нового врага через 2 секунды
	add_log("[color=gray]Поиск нового противника...[/color]")
	respawn_timer.start(2.0)

func spawn_next_enemy() -> void:
	if not is_battle_active:
		return
	enemy_wave += 1
	var monster_names = ["Скелет", "Зомби-берсерк", "Орк-мародер", "Темный рыцарь"]
	var selected_name = monster_names[(enemy_wave - 1) % monster_names.size()]

	enemy_stats["name"] = selected_name
	enemy_stats["max_hp"] = 60 + (enemy_wave * 15)
	enemy_stats["current_hp"] = enemy_stats["max_hp"]
	enemy_stats["weapon_atk"] = 6 + (enemy_wave * 2)
	enemy_stats["strength"] = 2 + enemy_wave
	enemy_stats["armor"] = 1 + enemy_wave
	enemy_stats["accuracy"] = 55 + mini(enemy_wave * 2, 30)
	enemy_stats["dodge"] = 5 + enemy_wave

	# Небольшое лечение героя между волнами
	var stats = get_combat_stats()
	current_hp = mini(stats["max_hp"], current_hp + int(stats["max_hp"] * 0.3))

	add_log("[color=yellow]Появился %s (Волна %d)![/color]" % [enemy_stats["name"], enemy_wave])
	update_all_ui()
	turn_timer.start(2.0)

func spawn_combat_text(start_pos: Vector2, text: String, color: Color) -> void:
	var label = Label.new()
	label.text = text
	label.position = get_global_transform().affine_inverse() * start_pos
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_to_group("combat_text")
	label.z_index = 100
	label.add_theme_color_override("font_color", color)
	label.add_theme_font_size_override("font_size", 20)
	label.add_theme_color_override("font_shadow_color", Color.BLACK)
	label.add_theme_constant_override("shadow_offset_y", 2)
	add_child(label)

	var tween = create_tween().set_parallel(true)
	tween.tween_property(label, "position:y", label.position.y - 45.0, 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(label, "modulate:a", 0.0, 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.finished.connect(func(): label.queue_free())

func add_log(msg: String) -> void:
	log_label.append_text(msg + "\n")

func finish_battle(msg: String) -> void:
	is_battle_active = false
	turn_timer.stop()
	respawn_timer.stop()
	add_log("[b][color=yellow]" + msg + "[/color][/b]")
