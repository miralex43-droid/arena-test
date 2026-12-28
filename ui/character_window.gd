class_name CharacterWindow
extends PanelContainer

var stat_rows: Dictionary = {}
var free_stat_points_label: Label
var title_label: Label

func _ready() -> void:
	_setup_ui()
	if has_node("/root/SkillManager"):
		get_node("/root/SkillManager").skill_data_changed.connect(func(_s): _refresh_ui())
	if has_node("/root/PlayerData"):
		get_node("/root/PlayerData").level_changed.connect(func(_l): _refresh_ui())
		get_node("/root/PlayerData").stats_changed.connect(_refresh_ui)
	_refresh_ui()

func _setup_ui() -> void:
	custom_minimum_size = Vector2(340, 420)

	# Use NinePatchStyle or styled NinePatch from sliced frame if exists
	if ResourceLoader.exists("res://assets/ui/window_frame.png"):
		var sbt = StyleBoxTexture.new()
		sbt.texture = load("res://assets/ui/window_frame.png")
		sbt.texture_margin_left = 18
		sbt.texture_margin_top = 22
		sbt.texture_margin_right = 18
		sbt.texture_margin_bottom = 22
		sbt.content_margin_left = 16
		sbt.content_margin_top = 18
		sbt.content_margin_right = 16
		sbt.content_margin_bottom = 16
		add_theme_stylebox_override("panel", sbt)
	else:
		var sb = StyleBoxFlat.new()
		sb.bg_color = Color(0.08, 0.08, 0.11, 0.95)
		sb.border_width_left = 2
		sb.border_width_top = 2
		sb.border_width_right = 2
		sb.border_width_bottom = 2
		sb.border_color = Color(0.6, 0.5, 0.3)
		sb.corner_radius_top_left = 8
		sb.corner_radius_top_right = 8
		sb.corner_radius_bottom_right = 8
		sb.corner_radius_bottom_left = 8
		sb.content_margin_left = 14
		sb.content_margin_top = 12
		sb.content_margin_right = 14
		sb.content_margin_bottom = 12
		add_theme_stylebox_override("panel", sb)

	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	add_child(vbox)

	var top_bar = HBoxContainer.new()
	vbox.add_child(top_bar)

	var win_title = Label.new()
	win_title.text = "ХАРАКТЕРИСТИКИ"
	win_title.add_theme_font_size_override("font_size", 13)
	win_title.add_theme_color_override("font_color", Color(0.95, 0.82, 0.45))
	top_bar.add_child(win_title)

	var spacer = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_bar.add_child(spacer)

	title_label = Label.new()
	title_label.add_theme_font_size_override("font_size", 11)
	title_label.add_theme_color_override("font_color", Color(0.7, 0.8, 0.9))
	top_bar.add_child(title_label)

	var close_btn = Button.new()
	close_btn.text = "X"
	close_btn.custom_minimum_size = Vector2(24, 24)
	close_btn.pressed.connect(func(): visible = false)
	top_bar.add_child(close_btn)

	var sep = HSeparator.new()
	vbox.add_child(sep)

	var scroll = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(scroll)

	var list_box = VBoxContainer.new()
	list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_box.add_theme_constant_override("separation", 4)
	scroll.add_child(list_box)

	var sm = get_node_or_null("/root/SkillManager")
	var skills_dict = sm.skills if sm else {}

	for id in skills_dict.keys():
		var row = HBoxContainer.new()
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		list_box.add_child(row)

		var name_lbl = Label.new()
		name_lbl.text = skills_dict[id]["name"]
		name_lbl.custom_minimum_size = Vector2(100, 20)
		name_lbl.add_theme_font_size_override("font_size", 11)
		row.add_child(name_lbl)

		var pbar = ProgressBar.new()
		pbar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pbar.custom_minimum_size = Vector2(100, 14)
		pbar.show_percentage = false
		row.add_child(pbar)

		var lvl_lbl = Label.new()
		lvl_lbl.custom_minimum_size = Vector2(32, 20)
		lvl_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lvl_lbl.add_theme_font_size_override("font_size", 10)
		row.add_child(lvl_lbl)

		var lock_btn = Button.new()
		lock_btn.custom_minimum_size = Vector2(26, 22)
		lock_btn.text = "🔒"
		lock_btn.add_theme_font_size_override("font_size", 9)
		lock_btn.pressed.connect(func(): _toggle_lock(id))
		row.add_child(lock_btn)

		stat_rows[id] = {
			"bar": pbar,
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
	if title_label and sm.has_method("get_player_title"):
		title_label.text = "[%s]" % sm.get_player_title()

	for id in sm.skills.keys():
		if not stat_rows.has(id):
			continue
		var sk = sm.skills[id]
		var data = stat_rows[id]
		var current_exp = float(sk.get("exp", 0))
		var max_exp_val = float(sk.get("max_exp", sk.get("exp_to_next", 100)))
		max_exp_val = maxf(1.0, max_exp_val)
		
		data["bar"].max_value = 100
		data["bar"].value = int((current_exp / max_exp_val) * 100)
		data["label"].text = "Ур.%d" % int(sk.get("level", 1))
		var is_locked = sk.get("locked", false)
		data["lock"].text = "🔒" if is_locked else "🔓"
		if is_locked:
			data["lock"].add_theme_color_override("font_color", Color(0.6, 0.6, 0.6))
		else:
			data["lock"].add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
