class_name InfinityHUD
extends Control

@onready var boss_name_label: Label = $TopContainer/BossPanel/VBox/BossName
@onready var boss_hearts_label: Label = $TopContainer/BossPanel/VBox/BossHeartsLabel

@onready var combo_container: VBoxContainer = $CenterFeedback/ComboContainer
@onready var combo_count_label: Label = $CenterFeedback/ComboContainer/ComboCountLabel
@onready var combo_multiplier_label: Label = $CenterFeedback/ComboContainer/ComboMultLabel

@onready var hearts_label: Label = $BottomLeftPanel/VBox/HeartsLabel
@onready var player_name_label: Label = $BottomLeftPanel/VBox/PlayerName

var combo_hits: int = 0

func _ready() -> void:
	combo_container.modulate.a = 0.0
	GameState.stats_changed.connect(update_player_hud)
	update_player_hud()

func setup_boss(boss_name: String, max_hearts: int, encounter_num: int = 1, total: int = 1) -> void:
	var encounter_text: String = " (Encounter %d/%d)" % [encounter_num, total] if total > 1 else ""
	boss_name_label.text = "👹 %s%s" % [boss_name.to_upper(), encounter_text]
	boss_hearts_label.text = GameState.profile.get_enemy_hearts_display(max_hearts, max_hearts)
	combo_hits = 0
	_update_combo_ui()

func update_boss_hearts(current: int, maximum: int) -> void:
	boss_hearts_label.text = GameState.profile.get_enemy_hearts_display(current, maximum)

func update_player_hud() -> void:
	player_name_label.text = "Sir Knight — %s" % GameState.profile.get_rank_title()
	player_name_label.modulate = GameState.profile.get_rank_color()
	hearts_label.text = GameState.profile.get_hearts_display()

func register_hit(_multiplier: float = 1.0, _element: String = "arcane") -> void:
	combo_hits += 1
	_update_combo_ui()
	combo_container.modulate.a = 1.0
	combo_container.scale = Vector2(1.2, 1.2)
	var tween = create_tween()
	tween.tween_property(combo_container, "scale", Vector2(1.0, 1.0), 0.1)

func reset_combo() -> void:
	combo_hits = 0
	var tween = create_tween()
	tween.tween_property(combo_container, "modulate:a", 0.0, 0.3)

func _update_combo_ui() -> void:
	combo_count_label.text = "%d HITS!" % combo_hits
	var dmg_per_hit: int = 1 + combo_hits
	combo_multiplier_label.text = "+%d HEART%s PER HIT" % [dmg_per_hit, "S" if dmg_per_hit > 1 else ""]
	combo_multiplier_label.modulate = Color(0.3, 0.9, 1.0)
