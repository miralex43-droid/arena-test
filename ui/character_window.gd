class_name CharacterWindow
extends PanelContainer

var vbox_skills: VBoxContainer
var dragging: bool = false
var drag_offset: Vector2 = Vector2.ZERO

func _ready() -> void:
	_setup_ui()
	if has_node("/root/SkillManager"):
		get_node("/root/SkillManager").skill_data_changed.connect(func(_s): _refresh_skills())
	_refresh_skills()

func _setup_ui() -> void:
	custom_minimum_size = Vector2(290, 360)
	visible = false
	var sb = StyleBoxFlat.new()
	sb.bg_color = Color(0.09, 0.08, 0.11, 0.95)
	sb.border_width_left = 2
	sb.border_width_top = 2
	sb.border_width_right = 2
	sb.border_width_bottom = 2
	sb.border_color = Color(0.5, 0.42, 0.28)
	sb.corner_radius_top_left = 6
	sb.corner_radius_top_right = 6
	sb.corner_radius_bottom_right = 6
	sb.corner_radius_bottom_left = 6
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	add_theme_stylebox_override("panel", sb)

	var main_vbox = VBoxContainer.new()
	add_child(main_vbox)

	var head = HBoxContainer.new()
	main_vbox.add_child(head)

	var title = Label.new()
	title.text = "Характеристики персонажа"
	title.add_theme_font_size_override("font_size", 13)
	title.add_theme_color_override("font_color", Color(0.9, 0.85, 0.7))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)

	var close_btn = Button.new()
	close_btn.text = "X"
	close_btn.pressed.connect(func(): visible = false)
	head.add_child(close_btn)

	var scroll = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_vbox.add_child(scroll)

	vbox_skills = VBoxContainer.new()
	vbox_skills.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(vbox_skills)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				dragging = true
				drag_offset = get_global_mouse_position() - global_position
			else:
				dragging = false
	elif event is InputEventMouseMotion and dragging:
		global_position = get_global_mouse_position() - drag_offset

func _refresh_skills() -> void:
	if not vbox_skills or not has_node("/root/SkillManager") or not has_node("/root/PlayerData"):
		return
	for c in vbox_skills.get_children():
		c.queue_free()

	var sm = get_node("/root/SkillManager")
	var pd = get_node("/root/PlayerData")

	for s_id in sm.skills:
		var s = sm.skills[s_id]
		var row = HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		vbox_skills.add_child(row)

		var lbl = Label.new()
		lbl.custom_minimum_size = Vector2(80, 0)
		lbl.text = "%s (%d)" % [s["name"], s["level"]]
		lbl.add_theme_font_size_override("font_size", 11)
		row.add_child(lbl)

		var bar = ProgressBar.new()
		bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bar.custom_minimum_size = Vector2(100, 12)
		bar.max_value = s["max_exp"]
		bar.value = s["exp"]
		bar.show_percentage = true
		row.add_child(bar)

		var lock_btn = Button.new()
		lock_btn.custom_minimum_size = Vector2(28, 22)
		lock_btn.text = "🔒" if s["locked"] else "🔓"
		lock_btn.pressed.connect(func(): sm.toggle_lock(s_id, pd.player_level))
		row.add_child(lock_btn)
