extends CharacterBody2D
class_name MapPlayer

@export var speed: float = 180.0
@export var attack_range: float = 65.0
@export var attack_cooldown: float = 2.0

var attack_timer: float = 0.0
var current_target: Node2D = null

# Кулдауны скиллов [1, 2, 3]
var spell_cooldowns = [0.0, 0.0, 0.0]
const SPELL_MAX_CD = [1.5, 4.0, 3.0]

@onready var sprite: Sprite2D = $Sprite2D

func _ready() -> void:
	add_to_group("player")

	var name_lbl = Label.new()
	name_lbl.text = "Герой"
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_lbl.position = Vector2(-50, -42)
	name_lbl.size = Vector2(100, 20)
	name_lbl.modulate = Color(0.3, 0.9, 0.4)
	add_child(name_lbl)

func _physics_process(delta: float) -> void:
	attack_timer = max(0.0, attack_timer - delta)
	for i in range(spell_cooldowns.size()):
		spell_cooldowns[i] = max(0.0, spell_cooldowns[i] - delta)

	handle_movement()
	handle_spells()
	check_auto_combat()

func handle_movement() -> void:
	var input_vector = Vector2.ZERO
	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
		input_vector.y -= 1.0
	if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
		input_vector.y += 1.0
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
		input_vector.x -= 1.0
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
		input_vector.x += 1.0

	if input_vector != Vector2.ZERO:
		velocity = input_vector.normalized() * speed
		if sprite:
			if input_vector.x < 0: sprite.flip_h = true
			elif input_vector.x > 0: sprite.flip_h = false
	else:
		velocity = Vector2.ZERO

	move_and_slide()

func handle_spells() -> void:
	if Input.is_physical_key_pressed(KEY_1):
		cast_fireball()
	elif Input.is_physical_key_pressed(KEY_2):
		cast_heal()
	elif Input.is_physical_key_pressed(KEY_3):
		cast_chaos_bolt()

func get_nearest_monster(max_dist: float) -> Node2D:
	var monsters = get_tree().get_nodes_in_group("monsters")
	var nearest: Node2D = null
	var min_d = max_dist
	for m in monsters:
		if is_instance_valid(m) and m.get("hp") > 0:
			var d = global_position.distance_to(m.global_position)
			if d <= min_d:
				min_d = d
				nearest = m
	return nearest

# Заклинание 1: Огненная стрела (Магия Стихий)
func cast_fireball() -> void:
	if spell_cooldowns[0] > 0.0: return
	var pd = get_node_or_null("/root/PlayerData")
	var sm = get_node_or_null("/root/SkillManager")
	if not pd or not sm: return

	var target = get_nearest_monster(220.0)
	if not target: return

	if pd.use_mp(15):
		spell_cooldowns[0] = SPELL_MAX_CD[0]
		var elem_lvl = sm.skills.get("magic_elemental", {}).get("level", 1)
		var dmg = 24 + (elem_lvl * 4)
		target.take_damage(dmg, self, true) # Магический урон
		sm.award_combat_experience(["magic_elemental"], 12)

		log_ui("[color=orange]«Огненная стрела» наносит %s %d огненного урона![/color]" % [target.get("monster_name"), dmg])

# Заклинание 2: Малое исцеление (Магия Света)
func cast_heal() -> void:
	if spell_cooldowns[1] > 0.0: return
	var pd = get_node_or_null("/root/PlayerData")
	var sm = get_node_or_null("/root/SkillManager")
	if not pd or not sm: return

	if pd.use_mp(20):
		spell_cooldowns[1] = SPELL_MAX_CD[1]
		var light_lvl = sm.skills.get("magic_light", {}).get("level", 1)
		var heal_amount = 35 + (light_lvl * 5)
		pd.heal(heal_amount)
		sm.award_combat_experience(["magic_light"], 15)

		log_ui("[color=cyan]«Малое исцеление» восстанавливает %d HP![/color]" % heal_amount)

# Заклинание 3: Сгусток хаоса (Магия Хаоса)
func cast_chaos_bolt() -> void:
	if spell_cooldowns[2] > 0.0: return
	var pd = get_node_or_null("/root/PlayerData")
	var sm = get_node_or_null("/root/SkillManager")
	if not pd or not sm: return

	var target = get_nearest_monster(200.0)
	if not target: return

	if pd.use_mp(25):
		spell_cooldowns[2] = SPELL_MAX_CD[2]
		var chaos_lvl = sm.skills.get("magic_chaos", {}).get("level", 1)
		# Непредсказуемый урон Хаоса
		var dmg = randi_range(15, 30) + (chaos_lvl * 6)
		target.take_damage(dmg, self, true)
		sm.award_combat_experience(["magic_chaos"], 16)

		log_ui("[color=purple]«Сгусток хаоса» взрывает %s на %d урона![/color]" % [target.get("monster_name"), dmg])

func check_auto_combat() -> void:
	current_target = get_nearest_monster(attack_range)
	if current_target and attack_timer <= 0.0:
		perform_auto_attack(current_target)

func perform_auto_attack(target: Node2D) -> void:
	attack_timer = attack_cooldown
	var pd = get_node_or_null("/root/PlayerData")
	var sm = get_node_or_null("/root/SkillManager")
	if not pd or not sm: return

	# Проверка шанса попадания (Меткость)
	if randf() > pd.accuracy:
		log_ui("[color=gray]Вы промахнулись по %s![/color]" % target.get("monster_name"))
		return

	var dmg = pd.total_attack_power
	target.take_damage(dmg, self, false)

	# Распределение опыта между боевыми ветками
	sm.award_combat_experience(["attack", "strength", "agility"], 14)
	log_ui("[color=yellow]Вы ударили %s на %d урона![/color]" % [target.get("monster_name"), dmg])

func take_damage(raw_amount: int, attacker: Node2D, is_magic: bool = false) -> void:
	var pd = get_node_or_null("/root/PlayerData")
	var sm = get_node_or_null("/root/SkillManager")
	if not pd or not sm: return

	var res = pd.take_damage(raw_amount, is_magic)
	if res.get("dodged", false):
		log_ui("[color=green]Вы ловко уклонились от удара %s![/color]" % attacker.get("monster_name"))
		sm.award_combat_experience(["agility"], 8)
		return

	var final_dmg = res.get("damage", 1)
	sm.award_combat_experience(["defense", "vitality"], final_dmg)
	log_ui("[color=red]%s наносит вам %d урона![/color]" % [attacker.get("monster_name"), final_dmg])

func log_ui(msg: String) -> void:
	var ui = get_tree().current_scene.get_node_or_null("UIRoot")
	if ui and ui.has_method("log_message"):
		ui.log_message(msg)
