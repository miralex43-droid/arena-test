class_name PlayerUnitFrame
extends PanelContainer

@onready var portrait_rect: TextureRect = $HBox/PortraitBox/Portrait
@onready var level_label: Label = $HBox/PortraitBox/LevelBadge/LevelLabel
@onready var name_label: Label = $HBox/BarsBox/HeaderBox/NameLabel
@onready var title_label: Label = $HBox/BarsBox/HeaderBox/TitleLabel
@onready var hp_bar: ProgressBar = $HBox/BarsBox/HpBar
@onready var hp_label: Label = $HBox/BarsBox/HpBar/HpLabel
@onready var mp_bar: ProgressBar = $HBox/BarsBox/MpBar
@onready var mp_label: Label = $HBox/BarsBox/MpBar/MpLabel
@onready var exp_bar: ProgressBar = $HBox/BarsBox/ExpBar

func _ready() -> void:
	PlayerData.stats_changed.connect(_on_stats_changed)
	PlayerData.level_changed.connect(_on_level_changed)
	if SkillManager:
		SkillManager.skill_data_changed.connect(_on_skill_changed)
	
	_setup_visual_style()
	_update_all_displays()

func _setup_visual_style() -> void:
	# Тёмный готический стиль подложки фрейма
	var frame_style = StyleBoxFlat.new()
	frame_style.bg_color = Color(0.1, 0.09, 0.12, 0.88)
	frame_style.border_width_left = 2
	frame_style.border_width_top = 2
	frame_style.border_width_right = 2
	frame_style.border_width_bottom = 2
	frame_style.border_color = Color(0.42, 0.35, 0.22, 1.0) # бронзовая кованая рамка
	frame_style.corner_radius_top_left = 6
	frame_style.corner_radius_top_right = 6
	frame_style.corner_radius_bottom_right = 6
	frame_style.corner_radius_bottom_left = 6
	frame_style.content_margin_left = 8
	frame_style.content_margin_top = 6
	frame_style.content_margin_right = 10
	frame_style.content_margin_bottom = 6
	add_theme_stylebox_override("panel", frame_style)

func _on_stats_changed() -> void:
	_update_bars()

func _on_level_changed(_new_lvl: int) -> void:
	_update_all_displays()

func _on_skill_changed(_skill_id: String) -> void:
	if title_label and SkillManager:
		title_label.text = "[%s]" % SkillManager.get_player_title()

func _update_all_displays() -> void:
	if name_label:
		name_label.text = PlayerData.player_name
	if title_label and SkillManager:
		title_label.text = "[%s]" % SkillManager.get_player_title()
	if level_label:
		level_label.text = str(PlayerData.player_level)
	_update_bars()

func _update_bars() -> void:
	var cur_hp = PlayerData.current_hp
	var max_hp = PlayerData.get_max_hp()
	var cur_mp = PlayerData.current_mp
	var max_mp = PlayerData.get_max_mp()
	
	if hp_bar:
		hp_bar.max_value = max_hp
		hp_bar.value = cur_hp
		hp_label.text = "%d / %d" % [cur_hp, max_hp]
		
	if mp_bar:
		mp_bar.max_value = max_mp
		mp_bar.value = cur_mp
		mp_label.text = "%d / %d" % [cur_mp, max_mp]
		
	if exp_bar and PlayerData.get("next_level_exp"):
		exp_bar.max_value = PlayerData.next_level_exp
		exp_bar.value = PlayerData.current_exp
