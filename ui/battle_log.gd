class_name BattleLog
extends PanelContainer

var log_text: RichTextLabel

func _ready() -> void:
	_setup_ui()

func _setup_ui() -> void:
	custom_minimum_size = Vector2(280, 110)
	var sb = StyleBoxFlat.new()
	sb.bg_color = Color(0.05, 0.05, 0.07, 0.8)
	sb.border_width_left = 1
	sb.border_width_top = 1
	sb.border_width_right = 1
	sb.border_width_bottom = 1
	sb.border_color = Color(0.35, 0.3, 0.22)
	sb.corner_radius_top_left = 4
	sb.corner_radius_top_right = 4
	sb.corner_radius_bottom_right = 4
	sb.corner_radius_bottom_left = 4
	sb.content_margin_left = 6
	sb.content_margin_right = 6
	sb.content_margin_top = 4
	sb.content_margin_bottom = 4
	add_theme_stylebox_override("panel", sb)

	log_text = RichTextLabel.new()
	log_text.bbcode_enabled = true
	log_text.scroll_following = true
	log_text.add_theme_font_size_override("normal_font_size", 11)
	add_child(log_text)

	add_entry("[color=#cfba85]Добро пожаловать в Арену Онлайн![/color]")

func add_entry(text: String) -> void:
	if log_text:
		log_text.append_text(text + "\n")
