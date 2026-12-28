class_name BattleLog
extends PanelContainer

var log_text: RichTextLabel

func _ready() -> void:
	_setup_ui()

func _setup_ui() -> void:
	custom_minimum_size = Vector2(380, 145)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	# Прозрачный фон без рамки по запросу
	var empty_sb = StyleBoxEmpty.new()
	add_theme_stylebox_override("panel", empty_sb)

	log_text = RichTextLabel.new()
	log_text.bbcode_enabled = true
	log_text.scroll_following = true
	log_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	log_text.add_theme_font_size_override("normal_font_size", 11)
	log_text.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	log_text.add_theme_constant_override("outline_size", 3)
	add_child(log_text)

	add_entry("[color=#e8d290]Добро пожаловать в Арену Онлайн![/color]")
	add_entry("[color=#99ddff]WASD — ход, ЛКМ — цель, 1-3 — магия, E — добыча, C/I — окна.[/color]")

func add_entry(text: String) -> void:
	if log_text:
		log_text.append_text(text + "\n")
