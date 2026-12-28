class_name PlayerUnitFrame
extends PanelContainer

var portrait_rect: TextureRect
var level_label: Label
var name_label: Label
var title_label: Label
var hp_bar: ProgressBar
var hp_label: Label
var mp_bar: ProgressBar
var mp_label: Label
var exp_bar: ProgressBar
var exp_label: Label

func _ready() -> void:
	_create_hierarchy()
	if has_node("/root/PlayerData"):
		var pd = get_node("/root/PlayerData")
		pd.stats_changed.connect(_update_all)
		pd.level_changed.connect(func(_l): _update_all())
	if has_node("/root/SkillManager"):
		get_node("/root/SkillManager").skill_data_changed.connect(func(_s): _update_all())
	_update_all()

func _make_bar_stylebox(tint: Color) -> StyleBox:
	if ResourceLoader.exists("res://assets/ui/bar_frame_wide.png"):
		var sbt = StyleBoxTexture.new()
		sbt.texture = load("res://assets/ui/bar_frame_wide.png")
		sbt.texture_margin_left = 10
		sbt.texture_margin_right = 10
		sbt.texture_margin_top = 3
		sbt.texture_margin_bottom = 3
		sbt.modulate_color = tint
		return sbt
	var sb = StyleBoxFlat.new()
	sb.bg_color = tint
	return sb

func _create_hierarchy() -> void:
	custom_minimum_size = Vector2(335, 92)

	if ResourceLoader.exists("res://assets/ui/unit_frame_banner.png"):
		var banner_sb = StyleBoxTexture.new()
		banner_sb.texture = load("res://assets/ui/unit_frame_banner.png")
		banner_sb.texture_margin_left = 20
		banner_sb.texture_margin_right = 20
		banner_sb.texture_margin_top = 14
		banner_sb.texture_margin_bottom = 14
		banner_sb.content_margin_left = 14
		banner_sb.content_margin_right = 16
		banner_sb.content_margin_top = 10
		banner_sb.content_margin_bottom = 10
		add_theme_stylebox_override("panel", banner_sb)
	else:
		var panel_sb = StyleBoxFlat.new()
		panel_sb.bg_color = Color(0.1, 0.09, 0.12, 0.92)
		add_theme_stylebox_override("panel", panel_sb)

	var hbox = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 12)
	add_child(hbox)

	var pbox = PanelContainer.new()
	pbox.custom_minimum_size = Vector2(64, 64)
	if ResourceLoader.exists("res://assets/ui/slot_frame_01.png"):
		var p_sb = StyleBoxTexture.new()
		p_sb.texture = load("res://assets/ui/slot_frame_01.png")
		pbox.add_theme_stylebox_override("panel", p_sb)
	hbox.add_child(pbox)

	portrait_rect = TextureRect.new()
	portrait_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED

	var char_paths = [
		"res://assets/characters/hero_knight.png",
		"res://assets/characters/char_01/frames/idle_00.png"
	]
	for p in char_paths:
		if ResourceLoader.exists(p):
			portrait_rect.texture = load(p)
			break
	pbox.add_child(portrait_rect)

	var vbox = VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 4)
	hbox.add_child(vbox)

	# Строка имени и статуса над HP/MP ("Герой — Ученик Мечник [Ур. 5]")
	var head = HBoxContainer.new()
	head.add_theme_constant_override("separation", 6)
	vbox.add_child(head)

	name_label = Label.new()
	name_label.text = "Герой"
	name_label.add_theme_font_size_override("font_size", 12)
	name_label.add_theme_color_override("font_color", Color(1.0, 0.95, 0.8))
	head.add_child(name_label)

	title_label = Label.new()
	title_label.text = "— Ученик Мечник"
	title_label.add_theme_font_size_override("font_size", 11)
	title_label.add_theme_color_override("font_color", Color(0.95, 0.82, 0.42))
	head.add_child(title_label)

	level_label = Label.new()
	level_label.text = "[Ур. 1]"
	level_label.add_theme_font_size_override("font_size", 11)
	level_label.add_theme_color_override("font_color", Color(0.75, 0.9, 1.0))
	head.add_child(level_label)

	# Полоса HP с текстурой bar_frame_wide
	hp_bar = ProgressBar.new()
	hp_bar.custom_minimum_size = Vector2(0, 16)
	hp_bar.show_percentage = false
	hp_bar.add_theme_stylebox_override("background", _make_bar_stylebox(Color(0.32, 0.16, 0.16, 0.95)))
	hp_bar.add_theme_stylebox_override("fill", _make_bar_stylebox(Color(0.95, 0.25, 0.25, 1.0)))
	vbox.add_child(hp_bar)

	hp_label = Label.new()
	hp_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	hp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hp_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hp_label.add_theme_font_size_override("font_size", 10)
	hp_bar.add_child(hp_label)

	# Полоса MP с текстурой bar_frame_wide
	mp_bar = ProgressBar.new()
	mp_bar.custom_minimum_size = Vector2(0, 15)
	mp_bar.show_percentage = false
	mp_bar.add_theme_stylebox_override("background", _make_bar_stylebox(Color(0.14, 0.2, 0.35, 0.95)))
	mp_bar.add_theme_stylebox_override("fill", _make_bar_stylebox(Color(0.28, 0.62, 1.0, 1.0)))
	vbox.add_child(mp_bar)

	mp_label = Label.new()
	mp_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	mp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mp_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	mp_label.add_theme_font_size_override("font_size", 9)
	mp_bar.add_child(mp_label)

	# Полоса EXP с текстурой bar_frame_wide
	exp_bar = ProgressBar.new()
	exp_bar.custom_minimum_size = Vector2(0, 11)
	exp_bar.show_percentage = false
	exp_bar.add_theme_stylebox_override("background", _make_bar_stylebox(Color(0.22, 0.2, 0.12, 0.95)))
	exp_bar.add_theme_stylebox_override("fill", _make_bar_stylebox(Color(0.98, 0.78, 0.25, 1.0)))
	vbox.add_child(exp_bar)

	exp_label = Label.new()
	exp_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	exp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	exp_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	exp_label.add_theme_font_size_override("font_size", 8)
	exp_bar.add_child(exp_label)

func _update_all() -> void:
	if not has_node("/root/PlayerData"):
		return
	var pd = get_node("/root/PlayerData")
	var sm = get_node_or_null("/root/SkillManager")
	if name_label:
		name_label.text = pd.player_name
	var top_lvl = sm.get_highest_skill_level() if (sm and sm.has_method("get_highest_skill_level")) else pd.player_level
	if level_label:
		level_label.text = "[Ур. %d]" % top_lvl
	if title_label and sm and sm.has_method("get_full_status_title"):
		title_label.text = "— %s" % sm.get_full_status_title()
	if hp_bar:
		hp_bar.max_value = pd.get_max_hp()
		hp_bar.value = pd.current_hp
		if hp_label: hp_label.text = "HP: %d / %d" % [pd.current_hp, pd.get_max_hp()]
	if mp_bar:
		mp_bar.max_value = pd.get_max_mp()
		mp_bar.value = pd.current_mp
		if mp_label: mp_label.text = "MP: %d / %d" % [pd.current_mp, pd.get_max_mp()]
	if exp_bar:
		exp_bar.max_value = pd.next_level_exp
		exp_bar.value = pd.current_exp
		if exp_label: exp_label.text = "EXP: %d / %d" % [pd.current_exp, pd.next_level_exp]
