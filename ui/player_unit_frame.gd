class_name PlayerUnitFrame
extends PanelContainer

var portrait_rect: TextureRect
var level_label: Label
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
	sb.corner_radius_top_left = 3
	sb.corner_radius_top_right = 3
	sb.corner_radius_bottom_left = 3
	sb.corner_radius_bottom_right = 3
	return sb

func _create_hierarchy() -> void:
	custom_minimum_size = Vector2(325, 92)

	# Чистая темная готическая рамка без вшитых статических полосок HP/MP и цифры 60
	var panel_sb = StyleBoxFlat.new()
	panel_sb.bg_color = Color(0.08, 0.07, 0.09, 0.90)
	panel_sb.border_color = Color(0.46, 0.36, 0.22, 0.95)
	panel_sb.set_border_width_all(2)
	panel_sb.set_corner_radius_all(6)
	panel_sb.content_margin_left = 10
	panel_sb.content_margin_right = 12
	panel_sb.content_margin_top = 8
	panel_sb.content_margin_bottom = 8
	add_theme_stylebox_override("panel", panel_sb)

	var hbox = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 10)
	add_child(hbox)

	var pbox = PanelContainer.new()
	pbox.custom_minimum_size = Vector2(66, 66)
	if ResourceLoader.exists("res://assets/ui/slot_frame_01.png"):
		var p_sb = StyleBoxTexture.new()
		p_sb.texture = load("res://assets/ui/slot_frame_01.png")
		p_sb.content_margin_left = 5
		p_sb.content_margin_right = 5
		p_sb.content_margin_top = 5
		p_sb.content_margin_bottom = 5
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

	var head = HBoxContainer.new()
	head.add_theme_constant_override("separation", 6)
	vbox.add_child(head)

	title_label = Label.new()
	title_label.text = "Ученик Мечник"
	title_label.add_theme_font_size_override("font_size", 12)
	title_label.add_theme_color_override("font_color", Color(0.98, 0.85, 0.45))
	head.add_child(title_label)

	var sp = Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(sp)

	level_label = Label.new()
	level_label.text = "Ур. 1"
	level_label.add_theme_font_size_override("font_size", 11)
	level_label.add_theme_color_override("font_color", Color(0.75, 0.9, 1.0))
	head.add_child(level_label)

	hp_bar = ProgressBar.new()
	hp_bar.custom_minimum_size = Vector2(0, 17)
	hp_bar.show_percentage = false
	hp_bar.add_theme_stylebox_override("background", _make_bar_stylebox(Color(0.22, 0.08, 0.08, 0.95)))
	hp_bar.add_theme_stylebox_override("fill", _make_bar_stylebox(Color(0.92, 0.22, 0.22, 1.0)))
	vbox.add_child(hp_bar)

	hp_label = Label.new()
	hp_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	hp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hp_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hp_label.add_theme_font_size_override("font_size", 10)
	hp_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	hp_label.add_theme_constant_override("outline_size", 2)
	hp_bar.add_child(hp_label)

	mp_bar = ProgressBar.new()
	mp_bar.custom_minimum_size = Vector2(0, 16)
	mp_bar.show_percentage = false
	mp_bar.add_theme_stylebox_override("background", _make_bar_stylebox(Color(0.08, 0.14, 0.28, 0.95)))
	mp_bar.add_theme_stylebox_override("fill", _make_bar_stylebox(Color(0.22, 0.56, 0.98, 1.0)))
	vbox.add_child(mp_bar)

	mp_label = Label.new()
	mp_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	mp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mp_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	mp_label.add_theme_font_size_override("font_size", 9)
	mp_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	mp_label.add_theme_constant_override("outline_size", 2)
	mp_bar.add_child(mp_label)

	exp_bar = ProgressBar.new()
	exp_bar.custom_minimum_size = Vector2(0, 12)
	exp_bar.show_percentage = false
	exp_bar.add_theme_stylebox_override("background", _make_bar_stylebox(Color(0.18, 0.16, 0.08, 0.95)))
	exp_bar.add_theme_stylebox_override("fill", _make_bar_stylebox(Color(0.95, 0.76, 0.22, 1.0)))
	vbox.add_child(exp_bar)

	exp_label = Label.new()
	exp_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	exp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	exp_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	exp_label.add_theme_font_size_override("font_size", 8)
	exp_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	exp_label.add_theme_constant_override("outline_size", 2)
	exp_bar.add_child(exp_label)

func _update_all() -> void:
	if not has_node("/root/PlayerData"):
		return
	var pd = get_node("/root/PlayerData")
	var sm = get_node_or_null("/root/SkillManager")
	var top_lvl = sm.get_highest_skill_level() if (sm and sm.has_method("get_highest_skill_level")) else pd.player_level
	if level_label:
		level_label.text = "Ур. %d" % top_lvl
	if title_label and sm and sm.has_method("get_full_status_title"):
		title_label.text = sm.get_full_status_title()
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
