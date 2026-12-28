extends Control

# HUD игрока
@onready var player_hp_bar: ProgressBar = $TopLeftHUD/PlayerVBox/HPBar
@onready var player_hp_label: Label = $TopLeftHUD/PlayerVBox/HPBar/HPLabel
@onready var player_mp_bar: ProgressBar = $TopLeftHUD/PlayerVBox/MPBar
@onready var player_mp_label: Label = $TopLeftHUD/PlayerVBox/MPBar/MPLabel
@onready var player_lvl_label: Label = $TopLeftHUD/PlayerVBox/LevelLabel
@onready var player_xp_bar: ProgressBar = $TopLeftHUD/PlayerVBox/XPBar

# Центр арены
@onready var player_avatar: ColorRect = $CenterArena/PlayerContainer/PlayerAvatar
@onready var enemy_avatar: ColorRect = $CenterArena/EnemyContainer/EnemyAvatar
@onready var enemy_hp_bar: ProgressBar = $CenterArena/EnemyContainer/EnemyHPBar
@onready var enemy_hp_label: Label = $CenterArena/EnemyContainer/EnemyHPBar/EnemyHPLabel
@onready var enemy_name_label: Label = $CenterArena/EnemyContainer/EnemyName

# Лог боя
@onready var log_label: RichTextLabel = $BottomLeftLog/BattleLog

# Окно характеристик (прямые ссылки на метки)
@onready var label_str: Label = $RightPanel/Scroll/Content/AttributesPanel/StatsGrid/HBoxStr/StrVal
@onready var label_agi: Label = $RightPanel/Scroll/Content/AttributesPanel/StatsGrid/HBoxAgi/AgiVal
@onready var label_vit: Label = $RightPanel/Scroll/Content/AttributesPanel/StatsGrid/HBoxVit/VitVal
@onready var label_def: Label = $RightPanel/Scroll/Content/AttributesPanel/StatsGrid/HBoxDef/DefVal
@onready var label_atk: Label = $RightPanel/Scroll/Content/AttributesPanel/StatsGrid/HBoxAtk/AtkVal

# Слоты экипировки
@onready var slot_weapon: Button = $RightPanel/Scroll/Content/EquipPanel/EquipSlots/WeaponSlot
@onready var slot_armor: Button = $RightPanel/Scroll/Content/EquipPanel/EquipSlots/ArmorSlot
@onready var slot_belt: Button = $RightPanel/Scroll/Content/EquipPanel/EquipSlots/BeltSlot
@onready var slot_amulet: Button = $RightPanel/Scroll/Content/EquipPanel/EquipSlots/AmuletSlot
@onready var summary_label: Label = $RightPanel/Scroll/Content/CombatSummary

# Сетка инвентаря
@onready var inventory_grid: GridContainer = $RightPanel/Scroll/Content/InventoryPanel/InventoryGrid

@onready var turn_timer: Timer = $TurnTimer

# Общий уровень и опыт
var character_level: int = 1
var character_xp: int = 0
var xp_to_next_level: int = 50

# Значения атрибутов
var attributes = {
	"strength": 1,
	"agility": 1,
	"vitality": 1,
	"defense": 1,
	"attack": 1
}

# Внутренний прогресс прокачки каждого атрибута (от действий)
var attribute_xp = {
	"strength": 0.0,
	"agility": 0.0,
	"vitality": 0.0,
	"defense": 0.0,
	"attack": 0.0
}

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
	"dodge": 6,
	"xp_reward": 25
}

var is_battle_active: bool = true

func _ready() -> void:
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

# Порог опыта для повышения отдельного атрибута: База * 1.5 ^ ТекущийУровень
func get_attr_threshold(stat_name: String) -> float:
	var current_val: int = attributes[stat_name]
	return 20.0 * pow(1.35, current_val - 1)

# Добавление опыта характеристике
func gain_attribute_xp(stat_name: String, amount: float) -> void:
	attribute_xp[stat_name] += amount
	var threshold = get_attr_threshold(stat_name)
	
	while attribute_xp[stat_name] >= threshold:
		attribute_xp[stat_name] -= threshold
		attributes[stat_name] += 1
		threshold = get_attr_threshold(stat_name)
		
		# Оповещение об апе характеристики
		var stat_rus = get_stat_rus_name(stat_name)
		add_log("[b][color=cyan]Навык повышен! %s увеличился до %d![/color][/b]" % [stat_rus, attributes[stat_name]])
		spawn_combat_text(player_avatar.global_position + Vector2(10, -40), "+1 %s" % stat_rus, Color.AQUA)

func get_stat_rus_name(stat_name: String) -> String:
	match stat_name:
		"strength": return "Сила"
		"agility": return "Ловкость"
		"vitality": return "Живучесть"
		"defense": return "Защита"
		"attack": return "Атака"
	return stat_name

# Добавление общего опыта
func gain_character_xp(amount: int) -> void:
	character_xp += amount
	add_log("Получено [color=yellow]+%d[/color] общего опыта." % amount)
	
	while character_xp >= xp_to_next_level:
		character_xp -= xp_to_next_level
		character_level += 1
		xp_to_next_level = int(xp_to_next_level * 1.4)
		add_log("[b][color=gold]ПОЗДРАВЛЯЕМ! Вы достигли %d уровня![/color][/b]" % character_level)
		spawn_combat_text(player_avatar.global_position + Vector2(15, -60), "УРОВЕНЬ %d!" % character_level, Color.GOLD)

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
	player_lvl_label.text = "Герой (Ур. %d)" % character_level
	player_hp_bar.max_value = stats["max_hp"]
	player_hp_bar.value = current_hp
	player_hp_label.text = "HP: %d / %d" % [current_hp, stats["max_hp"]]
	
	player_mp_bar.max_value = stats["max_mp"]
	player_mp_bar.value = current_mp
	player_mp_label.text = "MP: %d / %d" % [current_mp, stats["max_mp"]]
	
	player_xp_bar.max_value = xp_to_next_level
	player_xp_bar.value = character_xp
	
	# Враг
	enemy_hp_bar.max_value = enemy_stats["max_hp"]
	enemy_hp_bar.value = enemy_stats["current_hp"]
	enemy_hp_label.text = "HP: %d / %d" % [enemy_stats["current_hp"], enemy_stats["max_hp"]]
	enemy_name_label.text = "%s (Волна %d)" % [enemy_stats["name"], enemy_wave]
	
	# Окно характеристик (отображаем уровень и прогресс в %)
	if label_str: label_str.text = "%d (%d%%)" % [attributes["strength"], int(attribute_xp["strength"] / get_attr_threshold("strength") * 100)]
	if label_agi: label_agi.text = "%d (%d%%)" % [attributes["agility"], int(attribute_xp["agility"] / get_attr_threshold("agility") * 100)]
	if label_vit: label_vit.text = "%d (%d%%)" % [attributes["vitality"], int(attribute_xp["vitality"] / get_attr_threshold("vitality") * 100)]
	if label_def: label_def.text = "%d (%d%%)" % [attributes["defense"], int(attribute_xp["defense"] / get_attr_threshold("defense") * 100)]
	if label_atk: label_atk.text = "%d (%d%%)" % [attributes["attack"], int(attribute_xp["attack"] / get_attr_threshold("attack") * 100)]
	
	# Экипировка
	slot_weapon.text = "Оружие: " + (equipment["weapon"]["name"] if equipment["weapon"] else "[Пусто]")
	slot_armor.text = "Броня: " + (equipment["armor"]["name"] if equipment["armor"] else "[Пусто]")
	slot_belt.text = "Пояс: " + (equipment["belt"]["name"] if equipment["belt"] else "[Пусто]")
	slot_amulet.text = "Амулет: " + (equipment["amulet"]["name"] if equipment["amulet"] else "[Пусто]")
	
	summary_label.text = "Атака: %d | Защита: %d | Меткость: %d%% | Крит: %d%%" % [stats["atk"], stats["def"], stats["acc"], stats["crit_chance"]]
	
	update_inventory_cells()

func update_inventory_cells() -> void:
	for child in inventory_grid.get_children():
		child.queue_free()
		
	for i in range(MAX_INV_SLOTS):
		var btn = Button.new()
		btn.custom_minimum_size = Vector2(95, 60)
		btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		
		if i < inventory.size():
			var it = inventory[i]
			var desc = it["name"]
			if it.has("atk"): desc += "\n(+%d Атк)" % it["atk"]
			elif it.has("def"): desc += "\n(+%d Защ)" % it["def"]
			elif it.has("mag_def"): desc += "\n(+%d М.Защ)" % it["mag_def"]
			btn.text = desc
			btn.tooltip_text = "Нажмите, чтобы надеть в слот: " + it["slot"]
			var idx = i
			btn.pressed.connect(func(): equip_item_at(idx))
		else:
			btn.text = "[-]"
			btn.disabled = true
			
		inventory_grid.add_child(btn)

func equip_item_at(index: int) -> void:
	if index >= inventory.size():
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
	if not is_battle_active:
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
			gain_attribute_xp("agility", 2.0)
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
		# Уклонение тоже дает немного ловкости
		gain_attribute_xp("agility", 3.0)
		spawn_combat_text(player_avatar.global_position + Vector2(20, -20), "Уклонение", Color.CORNFLOWER_BLUE)
		add_log("%s [color=gray]промахнулся[/color] по вам!" % enemy_stats["name"])
		
	update_all_ui()
	
	if current_hp <= 0:
		finish_battle("Вы пали в бою...")
		return

func on_enemy_defeated() -> void:
	turn_timer.stop()
	add_log("[b][color=green]Враг повержен![/color][/b]")
	gain_character_xp(enemy_stats["xp_reward"])
	update_all_ui()
	
	# Автореспавн нового врага через 2 секунды
	add_log("[color=gray]Поиск нового противника...[/color]")
	get_tree().create_timer(2.0).timeout.connect(spawn_next_enemy)

func spawn_next_enemy() -> void:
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
	enemy_stats["xp_reward"] = 25 + (enemy_wave * 10)
	
	# Небольшое лечение героя между волнами
	var stats = get_combat_stats()
	current_hp = mini(stats["max_hp"], current_hp + int(stats["max_hp"] * 0.3))
	
	add_log("[color=yellow]Появился %s (Волна %d)![/color]" % [enemy_stats["name"], enemy_wave])
	update_all_ui()
	turn_timer.start(2.0)

func spawn_combat_text(start_pos: Vector2, text: String, color: Color) -> void:
	var label = Label.new()
	label.text = text
	label.position = start_pos
	label.z_index = 100
	label.add_theme_color_override("font_color", color)
	label.add_theme_font_size_override("font_size", 18)
	add_child(label)
	
	var tween = create_tween().set_parallel(true)
	tween.tween_property(label, "position:y", start_pos.y - 45.0, 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(label, "modulate:a", 0.0, 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.finished.connect(func(): label.queue_free())

func add_log(msg: String) -> void:
	log_label.append_text(msg + "\n")

func finish_battle(msg: String) -> void:
	is_battle_active = false
	turn_timer.stop()
	add_log("[b][color=yellow]" + msg + "[/color][/b]")
