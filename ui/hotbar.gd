class_name Hotbar
extends PanelContainer

signal cast_spell_requested(spell_id: String)

var spells = [
	{"id": "fireball", "name": "Огненная стрела", "key": "1", "cost": 15, "cd": 2.5, "timer": 0.0, "icon": "res://assets/spells/spell_fireball.png"},
	{"id": "heal", "name": "Малое исцеление", "key": "2", "cost": 20, "cd": 4.0, "timer": 0.0, "icon": "res://assets/spells/spell_heal.png"},
	{"id": "chaos", "name": "Сгусток хаоса", "key": "3", "cost": 25, "cd": 3.5, "timer": 0.0, "icon": "res://assets/spells/spell_chaos.png"}
]

var slot_buttons: Array = []

func _ready() -> void:
	_setup_ui()

func _setup_ui() -> void:
	# Убрана лишняя панель HP/MP под хотбаром — чистая прозрачная подложка
	var sb = StyleBoxEmpty.new()
	add_theme_stylebox_override("panel", sb)

	var hbox = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 10)
	add_child(hbox)

	var slot_tex = load("res://assets/ui/slot_frame_01.png") if ResourceLoader.exists("res://assets/ui/slot_frame_01.png") else null

	for i in range(spells.size()):
		var sp = spells[i]
		var btn = Button.new()
		btn.custom_minimum_size = Vector2(64, 64)
		btn.tooltip_text = "%s (%d MP)" % [sp["name"], sp["cost"]]
		btn.expand_icon = true
		btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		if ResourceLoader.exists(sp["icon"]):
			btn.icon = load(sp["icon"])

		if slot_tex:
			var slot_style = StyleBoxTexture.new()
			slot_style.texture = slot_tex
			slot_style.content_margin_left = 7
			slot_style.content_margin_right = 7
			slot_style.content_margin_top = 7
			slot_style.content_margin_bottom = 7
			btn.add_theme_stylebox_override("normal", slot_style)
			btn.add_theme_stylebox_override("hover", slot_style)
			btn.add_theme_stylebox_override("pressed", slot_style)

		var key_lbl = Label.new()
		key_lbl.name = "KeyLabel"
		key_lbl.text = sp["key"]
		key_lbl.position = Vector2(6, 4)
		key_lbl.add_theme_font_size_override("font_size", 11)
		key_lbl.add_theme_color_override("font_color", Color(1, 0.92, 0.6))
		key_lbl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
		key_lbl.add_theme_constant_override("outline_size", 3)
		btn.add_child(key_lbl)

		var cd_lbl = Label.new()
		cd_lbl.name = "CdLabel"
		cd_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
		cd_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cd_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		cd_lbl.add_theme_font_size_override("font_size", 13)
		cd_lbl.add_theme_color_override("font_color", Color(1, 1, 1))
		cd_lbl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
		cd_lbl.add_theme_constant_override("outline_size", 3)
		btn.add_child(cd_lbl)

		btn.pressed.connect(func(): trigger_slot(i))
		hbox.add_child(btn)
		slot_buttons.append(btn)

func _process(delta: float) -> void:
	for i in range(spells.size()):
		var sp = spells[i]
		if sp["timer"] > 0.0:
			sp["timer"] = maxf(0.0, sp["timer"] - delta)
			if i < slot_buttons.size():
				var cd_lbl = slot_buttons[i].get_node_or_null("CdLabel")
				if cd_lbl: cd_lbl.text = "%.1f" % sp["timer"]
				slot_buttons[i].disabled = true
		else:
			if i < slot_buttons.size():
				var cd_lbl = slot_buttons[i].get_node_or_null("CdLabel")
				if cd_lbl: cd_lbl.text = ""
				slot_buttons[i].disabled = false

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("hotbar_1"): trigger_slot(0)
	elif event.is_action_pressed("hotbar_2"): trigger_slot(1)
	elif event.is_action_pressed("hotbar_3"): trigger_slot(2)

func trigger_slot(index: int) -> void:
	if index < 0 or index >= spells.size():
		return
	var sp = spells[index]
	if sp["timer"] > 0.0:
		return
	if has_node("/root/PlayerData"):
		var pd = get_node("/root/PlayerData")
		if pd.current_mp < sp["cost"]:
			return
		pd.consume_mp(sp["cost"])
	sp["timer"] = sp["cd"]
	cast_spell_requested.emit(sp["id"])
