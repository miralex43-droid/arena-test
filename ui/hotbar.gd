class_name Hotbar
extends PanelContainer

signal cast_spell_requested(spell_id: String)

var spells = [
	{"id": "fireball", "name": "Огонь", "key": "1", "cost": 15, "cd": 2.5, "timer": 0.0, "icon": "res://assets/spells/spell_fireball.png"},
	{"id": "heal", "name": "Свет", "key": "2", "cost": 20, "cd": 4.0, "timer": 0.0, "icon": "res://assets/spells/spell_heal.png"},
	{"id": "chaos", "name": "Хаос", "key": "3", "cost": 25, "cd": 3.5, "timer": 0.0, "icon": "res://assets/spells/spell_chaos.png"}
]

var slot_buttons: Array = []

func _ready() -> void:
	_setup_ui()

func _setup_ui() -> void:
	if ResourceLoader.exists("res://assets/ui/unit_frame_banner.png"):
		var sbt = StyleBoxTexture.new()
		sbt.texture = load("res://assets/ui/unit_frame_banner.png")
		sbt.texture_margin_left = 14
		sbt.texture_margin_right = 14
		sbt.texture_margin_top = 10
		sbt.texture_margin_bottom = 10
		sbt.content_margin_left = 12
		sbt.content_margin_right = 12
		sbt.content_margin_top = 8
		sbt.content_margin_bottom = 8
		add_theme_stylebox_override("panel", sbt)

	var hbox = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 10)
	add_child(hbox)

	var slot_tex = load("res://assets/ui/slot_frame_01.png") if ResourceLoader.exists("res://assets/ui/slot_frame_01.png") else null

	for i in range(spells.size()):
		var sp = spells[i]
		var btn = Button.new()
		btn.custom_minimum_size = Vector2(64, 64)
		btn.text = "[%s]" % sp["key"]
		btn.tooltip_text = "%s (%d MP)" % [sp["name"], sp["cost"]]
		btn.expand_icon = true
		if ResourceLoader.exists(sp["icon"]):
			btn.icon = load(sp["icon"])
		btn.add_theme_font_size_override("font_size", 10)

		if slot_tex:
			var slot_style = StyleBoxTexture.new()
			slot_style.texture = slot_tex
			slot_style.content_margin_left = 6
			slot_style.content_margin_right = 6
			slot_style.content_margin_top = 6
			slot_style.content_margin_bottom = 6
			btn.add_theme_stylebox_override("normal", slot_style)
			btn.add_theme_stylebox_override("hover", slot_style)
			btn.add_theme_stylebox_override("pressed", slot_style)

		btn.pressed.connect(func(): trigger_slot(i))
		hbox.add_child(btn)
		slot_buttons.append(btn)

func _process(delta: float) -> void:
	for i in range(spells.size()):
		var sp = spells[i]
		if sp["timer"] > 0.0:
			sp["timer"] = maxf(0.0, sp["timer"] - delta)
			if i < slot_buttons.size():
				slot_buttons[i].text = "%.1fs" % sp["timer"]
				slot_buttons[i].disabled = true
		else:
			if i < slot_buttons.size():
				slot_buttons[i].text = "[%s]" % sp["key"]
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
