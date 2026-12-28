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

func _ready() -> void:
	_create_hierarchy_if_missing()
	if has_node("/root/PlayerData"):
		var pd = get_node("/root/PlayerData")
		pd.stats_changed.connect(_update_all)
		pd.level_changed.connect(func(_l): _update_all())
	if has_node("/root/SkillManager"):
		get_node("/root/SkillManager").skill_data_changed.connect(func(_s): _update_all())
	_update_all()

func _create_hierarchy_if_missing() -> void:
	custom_minimum_size = Vector2(260, 68)
	var panel_sb = StyleBoxFlat.new()
	panel_sb.bg_color = Color(0.1, 0.09, 0.12, 0.92)
	panel_sb.border_width_left = 2
	panel_sb.border_width_top = 2
	panel_sb.border_width_right = 2
	panel_sb.border_width_bottom = 2
	panel_sb.border_color = Color(0.48, 0.4, 0.25, 1.0)
	panel_sb.corner_radius_top_left = 6
	panel_sb.corner_radius_top_right = 6
	panel_sb.corner_radius_bottom_right = 6
	panel_sb.corner_radius_bottom_left = 6
	panel_sb.content_margin_left = 8
	panel_sb.content_margin_top = 6
	panel_sb.content_margin_right = 8
	panel_sb.content_margin_bottom = 6
	add_theme_stylebox_override("panel", panel_sb)

	if get_child_count() > 0:
		# Найти ссылки
		portrait_rect = find_child("Portrait", true, false)
		level_label = find_child("LevelLabel", true, false)
		name_label = find_child("NameLabel", true, false)
		title_label = find_child("TitleLabel", true, false)
		hp_bar = find_child("HpBar", true, false)
		hp_label = find_child("HpLabel", true, false)
		mp_bar = find_child("MpBar", true, false)
		mp_label = find_child("MpLabel", true, false)
		exp_bar = find_child("ExpBar", true, false)
		return

	var hbox = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 10)
	add_child(hbox)

	var pbox = Control.new()
	pbox.custom_minimum_size = Vector2(52, 52)
	hbox.add_child(pbox)

	portrait_rect = TextureRect.new()
	portrait_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	portrait_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pbox.add_child(portrait_rect)

	var lvl_badge = Panel.new()
	lvl_badge.custom_minimum_size = Vector2(20, 18)
	lvl_badge.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	pbox.add_child(lvl_badge)

	level_label = Label.new()
	level_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	level_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	level_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	level_label.add_theme_font_size_override("font_size", 11)
	level_label.text = "1"
	lvl_badge.add_child(level_label)

	var vbox = VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 3)
	hbox.add_child(vbox)

	var head = HBoxContainer.new()
	vbox.add_child(head)

	name_label = Label.new()
	name_label.text = "Герой"
	name_label.add_theme_font_size_override("font_size", 12)
	head.add_child(name_label)

	title_label = Label.new()
	title_label.text = "[Новичок]"
	title_label.add_theme_font_size_override("font_size", 11)
	title_label.add_theme_color_override("font_color", Color(0.75, 0.65, 0.45))
	head.add_child(title_label)

	hp_bar = ProgressBar.new()
	hp_bar.custom_minimum_size = Vector2(0, 14)
	hp_bar.show_percentage = false
	var hp_fill = StyleBoxFlat.new()
	hp_fill.bg_color = Color(0.78, 0.14, 0.14)
	hp_fill.corner_radius_top_left = 2
	hp_fill.corner_radius_bottom_right = 3
	hp_bar.add_theme_stylebox_override("fill", hp_fill)
	vbox.add_child(hp_bar)

	hp_label = Label.new()
	hp_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	hp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hp_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hp_label.add_theme_font_size_override("font_size", 10)
	hp_bar.add_child(hp_label)

	mp_bar = ProgressBar.new()
	mp_bar.custom_minimum_size = Vector2(0, 12)
	mp_bar.show_percentage = false
	var mp_fill = StyleBoxFlat.new()
	mp_fill.bg_color = Color(0.18, 0.45, 0.88)
	mp_fill.corner_radius_top_left = 2
	mp_fill.corner_radius_bottom_right = 3
	mp_bar.add_theme_stylebox_override("fill", mp_fill)
	vbox.add_child(mp_bar)

	mp_label = Label.new()
	mp_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	mp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mp_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	mp_label.add_theme_font_size_override("font_size", 9)
	mp_bar.add_child(mp_label)

	exp_bar = ProgressBar.new()
	exp_bar.custom_minimum_size = Vector2(0, 4)
	exp_bar.show_percentage = false
	var exp_fill = StyleBoxFlat.new()
	exp_fill.bg_color = Color(0.85, 0.65, 0.18)
	exp_bar.add_theme_stylebox_override("fill", exp_fill)
	vbox.add_child(exp_bar)

func _update_all() -> void:
	if not has_node("/root/PlayerData"):
		return
	var pd = get_node("/root/PlayerData")
	if name_label: name_label.text = pd.player_name
	if level_label: level_label.text = str(pd.player_level)
	if title_label and has_node("/root/SkillManager"):
		title_label.text = "[%s]" % get_node("/root/SkillManager").get_player_title()
	if hp_bar:
		hp_bar.max_value = pd.get_max_hp()
		hp_bar.value = pd.current_hp
		if hp_label: hp_label.text = "%d / %d" % [pd.current_hp, pd.get_max_hp()]
	if mp_bar:
		mp_bar.max_value = pd.get_max_mp()
		mp_bar.value = pd.current_mp
		if mp_label: mp_label.text = "%d / %d" % [pd.current_mp, pd.get_max_mp()]
	if exp_bar:
		exp_bar.max_value = pd.next_level_exp
		exp_bar.value = pd.current_exp
