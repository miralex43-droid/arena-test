class_name BattleLog
extends PanelContainer

var log_text: RichTextLabel

func _ready() -> void:
	_setup_ui()

func _setup_ui() -> void:
	custom_minimum_size = Vector2(360, 155)
	var log_frame_path = "res://assets/ui/battle_log_frame.png"
	if ResourceLoader.exists(log_frame_path):
		var sbt = StyleBoxTexture.new()
		sbt.texture = load(log_frame_path)
		sbt.texture_margin_left = 18
		sbt.texture_margin_right = 18
		sbt.texture_margin_top = 34
		sbt.texture_margin_bottom = 16
		sbt.content_margin_left = 16
		sbt.content_margin_right = 16
		sbt.content_margin_top = 34
		sbt.content_margin_bottom = 14
		add_theme_stylebox_override("panel", sbt)
	else:
		var sb = StyleBoxFlat.new()
		sb.bg_color = Color(0.05, 0.05, 0.07, 0.85)
		add_theme_stylebox_override("panel", sb)

	log_text = RichTextLabel.new()
	log_text.bbcode_enabled = true
	log_text.scroll_following = true
	log_text.add_theme_font_size_override("normal_font_size", 11)
	add_child(log_text)

	add_entry("[color=#cfba85]Добро пожаловать в Арену Онлайн![/color]")
	add_entry("[color=#88ccff]Управление: WASD — движение, ЛКМ — выбор цели, 1-3 — магия, E — добыча ресурсов.[/color]")

func add_entry(text: String) -> void:
	if log_text:
		log_text.append_text(text + "\n")
