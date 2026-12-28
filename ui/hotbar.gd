class_name Hotbar
extends PanelContainer

signal cast_spell_requested(spell_id: String)

var spells = [
	{"id": "fireball", "name": "Огонь", "key": "1", "cost": 15, "cd": 2.5, "timer": 0.0},
	{"id": "heal", "name": "Свет", "key": "2", "cost": 20, "cd": 4.0, "timer": 0.0},
	{"id": "chaos", "name": "Хаос", "key": "3", "cost": 25, "cd": 3.5, "timer": 0.0}
]

var slot_buttons: Array = []

func _ready() -> void:
	_setup_ui()

func _setup_ui() -> void:
	var sb = StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.08, 0.1, 0.9)
	sb.border_width_left = 2
	sb.border_width_top = 2
	sb.border_width_right = 2
	sb.border_width_bottom = 2
	sb.border_color = Color(0.5, 0.42, 0.28)
	sb.corner_radius_top_left = 6
	sb.corner_radius_top_right = 6
	sb.corner_radius_bottom_right = 6
	sb.corner_radius_bottom_left = 6
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	add_theme_stylebox_override("panel", sb)

	var hbox = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 8)
	add_child(hbox)

	var hud_tex = null
	if ResourceLoader.exists("res://assets/ui/hud.png"):
		hud_tex = load("res://assets/ui/hud.png")

	for i in range(spells.size()):
		var sp = spells[i]
		var btn = Button.new()
		btn.custom_minimum_size = Vector2(58, 58)
		btn.text = "[%s]\n%s" % [sp["key"], sp["name"]]
		btn.add_theme_font_size_override("font_size", 11)

		# If hud.png has slot graphics, apply atlas
		if hud_tex:
			var slot_style = StyleBoxTexture.new()
			var atlas = AtlasTexture.new()
			atlas.atlas = hud_tex
			atlas.region = Rect2(64 * (i % 4), 128, 64, 64)
			slot_style.texture = atlas
			btn.add_theme_stylebox_override("normal", slot_style)

		btn.pressed.connect(func(): trigger_slot(i))
		hbox.add_child(btn)
		slot_buttons.append(btn)

func _process(delta: float) -> void:
	for i in range(spells.size()):
		var sp = spells[i]
		if sp["timer"] > 0.0:
			sp["timer"] = maxf(0.0, sp["timer"] - delta)
			if i < slot_buttons.size():
				slot_buttons[i].text = "[%s]\n%.1fs" % [sp["key"], sp["timer"]]
				slot_buttons[i].disabled = true
		else:
			if i < slot_buttons.size():
				slot_buttons[i].text = "[%s]\n%s" % [sp["key"], sp["name"]]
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
