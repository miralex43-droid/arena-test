class_name CharacterWindow
extends PanelContainer

var stat_rows: Dictionary = {}
var title_label: Label
var tower_info_label: Label
var dragging: bool = false
var drag_offset: Vector2 = Vector2.ZERO

func _ready() -> void:
	_setup_ui()
	if has_node("/root/SkillManager"):
		get_node("/root/SkillManager").skill_data_changed.connect(func(_s): _refresh_ui())
	if has_node("/root/PlayerData"):
		get_node("/root/PlayerData").level_changed.connect(func(_l): _refresh_ui())
		get_node("/root/PlayerData").stats_changed.connect(_refresh_ui)
	_refresh_ui()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			dragging = true
			drag_offset = get_global_mouse_position() - global_position
		else:
			dragging = false
	elif event is InputEventMouseMotion and dragging:
		global_position = get_global_mouse_position() - drag_offset

func _make_skill_bar_style(tint: Color) -> StyleBox:
	if ResourceLoader.exists("res://assets/ui/bar_frame_wide.png"):
		var sbt = StyleBoxTexture.new()
		sbt.texture = load("res://assets/ui/bar_frame_wide.png")
		sbt.texture_margin_left = 8
		sbt.texture_margin_right = 8
		sbt.texture_margin_top = 3
		sbt.texture_margin_bottom = 3
		sbt.modulate_color = tint
		return sbt
	var sb = StyleBoxFlat.new()
	sb.bg_color = tint
	return sb

func _setup_ui() -> void:
	custom_minimum_size = Vector2(430, 540)

	var frame_path = "res://assets/ui/window_frame_clean.png"
	if not ResourceLoader.exists(frame_path):
		frame_path = "res://assets/ui/window_frame.png"

	if ResourceLoader.exists(frame_path):
		var sbt = StyleBoxTexture.new()
		sbt.texture = load(frame_path)
		sbt.texture_margin_left = 44
		sbt.texture_margin_top = 72
		sbt.texture_margin_right = 44
		sbt.texture_margin_bottom = 54
		sbt.content_margin_left = 38
		sbt.content_margin_top = 68
		sbt.content_margin_right = 38
		sbt.content_margin_bottom = 48
		add_theme_stylebox_override("panel", sbt)

	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	add_child(vbox)

	var top_bar = HBoxContainer.new()
	vbox.add_child(top_bar)

	var win_title = Label.new()
	win_title.text = "НАВЫКИ И БАШНЯ"
	win_title.add_theme_font_size_override("font_size", 13)
	win_title.add_theme_color_override("font_color", Color(0.95, 0.82, 0.45))
	top_bar.add_child(win_title)

	var spacer = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_bar.add_child(spacer)

	title_label = Label.new()
	title_label.add_theme_font_size_override("font_size", 11)
	title_label.add_theme_color_override("font_color", Color(0.75, 0.9, 1.0))
	top_bar.add_child(title_label)

	var close_btn = Button.new()
	close_btn.text = "X"
	close_btn.custom_minimum_size = Vector2(24, 24)
	close_btn.pressed.connect(func(): visible = false)
	top_bar.add_child(close_btn)

	tower_info_label = Label.new()
	tower_info_label.add_theme_font_size_override("font_size", 10)
	tower_info_label.add_theme_color_override("font_color", Color(0.85, 0.78, 0.58))
	vbox.add_child(tower_info_label)

	vbox.add_child(HSeparator.new())

	var scroll = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vbox.add_child(scroll)

	var list_box = VBoxContainer.new()
	list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_box.add_theme_constant_override("separation", 6)
	scroll.add_child(list_box)

	var sm = get_node_or_null("/root/SkillManager")
	var skills_dict = sm.skills if sm else {}

	for id in skills_dict.keys():
		var row = HBoxContainer.new()
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_theme_constant_override("separation", 6)
		list_box.add_child(row)

		var name_lbl = Label.new()
		name_lbl.text = skills_dict[id].get("name", id)
		name_lbl.custom_minimum_size = Vector2(78, 22)
		name_lbl.add_theme_font_size_override("font_size", 11)
		row.add_child(name_lbl)

		var pbar = ProgressBar.new()
		pbar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pbar.custom_minimum_size = Vector2(110, 16)
		pbar.show_percentage = false
		pbar.add_theme_stylebox_override("background", _make_skill_bar_style(Color(0.2, 0.2, 0.26, 0.95)))
		pbar.add_theme_stylebox_override("fill", _make_skill_bar_style(Color(0.32, 0.8, 0.42, 1.0)))
		row.add_child(pbar)

		var pct_lbl = Label.new()
		pct_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
		pct_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		pct_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		pct_lbl.add_theme_font_size_override("font_size", 9)
		pbar.add_child(pct_lbl)

		var lvl_lbl = Label.new()
		lvl_lbl.custom_minimum_size = Vector2(38, 22)
		lvl_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lvl_lbl.add_theme_font_size_override("font_size", 10)
		row.add_child(lvl_lbl)

		var lock_btn = Button.new()
		lock_btn.custom_minimum_size = Vector2(26, 24)
		lock_btn.expand_icon = true
		lock_btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lock_btn.tooltip_text = "Открыть / закрыть прокачку навыка"
		lock_btn.pressed.connect(func(): _toggle_lock(id))
		row.add_child(lock_btn)

		stat_rows[id] = {
			"bar": pbar,
			"pct": pct_lbl,
			"label": lvl_lbl,
			"lock": lock_btn
		}

func _toggle_lock(skill_id: String) -> void:
	if has_node("/root/SkillManager"):
		get_node("/root/SkillManager").toggle_skill_lock(skill_id)
		_refresh_ui()

func _refresh_ui() -> void:
	if not has_node("/root/SkillManager"):
		return
	var sm = get_node("/root/SkillManager")
	if title_label and sm.has_method("get_full_status_title"):
		title_label.text = "[%s]" % sm.get_full_status_title()
	if tower_info_label and sm.has_method("get_unlocked_count"):
		var max_u = sm.get_max_allowed_unlocked_skills()
		var max_str = "Все" if max_u > 50 else str(max_u)
		tower_info_label.text = "Активно замков: %d / Лимит башни: %s" % [sm.get_unlocked_count(), max_str]

	var tex_locked = load("res://assets/ui/padlock_closed.png") if ResourceLoader.exists("res://assets/ui/padlock_closed.png") else null
	var tex_open = load("res://assets/ui/padlock_open.png") if ResourceLoader.exists("res://assets/ui/padlock_open.png") else null

	for id in sm.skills.keys():
		if not stat_rows.has(id):
			continue
		var sk = sm.skills[id]
		var data = stat_rows[id]
		var current_exp = float(sk.get("exp", 0))
		var max_exp_val = maxf(1.0, float(sk.get("max_exp", sk.get("exp_to_next", 100))))
		var pct = int((current_exp / max_exp_val) * 100.0)

		data["bar"].max_value = 100
		data["bar"].value = pct
		data["pct"].text = "%d%%" % pct
		data["label"].text = "Ур.%d" % int(sk.get("level", 1))

		var is_locked = sk.get("locked", false)
		if tex_locked and tex_open:
			data["lock"].icon = tex_locked if is_locked else tex_open
			data["lock"].text = ""
		else:
			data["lock"].text = "🔒" if is_locked else "🔓"
