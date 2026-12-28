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
	_create_hierarchy()
	if has_node("/root/PlayerData"):
		var pd = get_node("/root/PlayerData")
		pd.stats_changed.connect(_update_all)
		pd.level_changed.connect(func(_l): _update_all())
	if has_node("/root/SkillManager"):
		get_node("/root/SkillManager").skill_data_changed.connect(func(_s): _update_all())
	_update_all()

func _create_hierarchy() -> void:
	custom_minimum_size = Vector2(280, 72)
	var panel_sb = StyleBoxFlat.new()
	panel_sb.bg_color = Color(0.1, 0.09, 0.12, 0.92)
	panel_sb.border_width_left = 2
	panel_sb.border_width_top = 2
	panel_sb.border_width_right = 2
	panel_sb.border_width_bottom = 2
	panel_sb.border_color = Color(0.55, 0.45, 0.28, 1.0)
	panel_sb.corner_radius_top_left = 6
	panel_sb.corner_radius_top_right = 6
	panel_sb.corner_radius_bottom_right = 6
	panel_sb.corner_radius_bottom_left = 6
	panel_sb.content_margin_left = 8
	panel_sb.content_margin_top = 6
	panel_sb.content_margin_right = 8
	panel_sb.content_margin_bottom = 6
	add_theme_stylebox_override("panel", panel_sb)

	var hbox = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 10)
	add_child(hbox)

	var pbox = Control.new()
	pbox.custom_minimum_size = Vector2(56, 56)
	hbox.add_child(pbox)

	portrait_rect = TextureRect.new()
	portrait_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	portrait_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED

	# Load character portrait if exists
	var char_img_path = "res://assets/characters/char_01/idle/char_01_idle_00.png"
	if ResourceLoader.exists(char_img_path):
		portrait_rect.texture = load(char_img_path)
	elif ResourceLoader.exists("res://assets/preview_characters.png"):
		var atlas = AtlasTexture.new()
		atlas.atlas = load("res://assets/preview_characters.png")
		atlas.region = Rect2(0, 0, 64, 64)
		portrait_rect.texture = atlas

	pbox.add_child(portrait_rect)

	var lvl_badge = Panel.new()
	lvl_badge.custom_minimum_size = Vector2(22, 18)
	lvl_badge.position = Vector2(34, 38)
	pbox.add_child(lvl_badge)

	level_label = Label.new()
	level_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	level_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	level_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	level_label.add_theme_font_size_override("font_size", 10)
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
	title_label.add_theme_color_override("font_color", Color(0.8, 0.7, 0.45))
	head.add_child(title_label)

	# HP Bar
	hp_bar = ProgressBar.new()
	hp_bar.custom_minimum_size = Vector2(0, 15)
	hp_bar.show_percentage = false
	var hp_bg = StyleBoxFlat.new()
	hp_bg.bg_color = Color(0.18, 0.08, 0.08, 0.8)
	hp_bg.border_width_bottom = 1
	hp_bg.border_color = Color(0.3, 0.1, 0.1)
	hp_bar.add_theme_stylebox_override("background", hp_bg)
	var hp_fill = StyleBoxFlat.new()
	hp_fill.bg_color = Color(0.82, 0.15, 0.15)
	hp_fill.corner_radius_top_left = 2
	hp_fill.corner_radius_bottom_right = 2
	hp_bar.add_theme_stylebox_override("fill", hp_fill)
	vbox.add_child(hp_bar)

	hp_label = Label.new()
	hp_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	hp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hp_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hp_label.add_theme_font_size_override("font_size", 10)
	hp_bar.add_child(hp_label)

	# MP Bar
	mp_bar = ProgressBar.new()
	mp_bar.custom_minimum_size = Vector2(0, 13)
	mp_bar.show_percentage = false
	var mp_bg = StyleBoxFlat.new()
	mp_bg.bg_color = Color(0.08, 0.12, 0.2, 0.8)
	mp_bar.add_theme_stylebox_override("background", mp_bg)
	var mp_fill = StyleBoxFlat.new()
	mp_fill.bg_color = Color(0.2, 0.48, 0.92)
	mp_fill.corner_radius_top_left = 2
	mp_fill.corner_radius_bottom_right = 2
	mp_bar.add_theme_stylebox_override("fill", mp_fill)
	vbox.add_child(mp_bar)

	mp_label = Label.new()
	mp_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	mp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mp_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	mp_label.add_theme_font_size_override("font_size", 9)
	mp_bar.add_child(mp_label)

	# Exp Bar
	exp_bar = ProgressBar.new()
	exp_bar.custom_minimum_size = Vector2(0, 5)
	exp_bar.show_percentage = false
	var exp_fill = StyleBoxFlat.new()
	exp_fill.bg_color = Color(0.88, 0.68, 0.18)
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
