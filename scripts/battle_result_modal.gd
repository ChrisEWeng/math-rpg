class_name BattleResultModal
extends Control

signal next_stage_requested
signal return_to_map_requested
signal retry_requested
signal open_shop_requested

@onready var modal_panel: PanelContainer = $CenterContainer/ModalPanel
@onready var title_label: Label = $CenterContainer/ModalPanel/VBox/TitleLabel
@onready var message_label: Label = $CenterContainer/ModalPanel/VBox/MessageLabel

@onready var stats_panel: PanelContainer = $CenterContainer/ModalPanel/VBox/StatsPanel
@onready var stat1_label: Label = $CenterContainer/ModalPanel/VBox/StatsPanel/StatsGrid/Stat1Label
@onready var stat1_value: Label = $CenterContainer/ModalPanel/VBox/StatsPanel/StatsGrid/Stat1Value
@onready var stat2_label: Label = $CenterContainer/ModalPanel/VBox/StatsPanel/StatsGrid/Stat2Label
@onready var stat2_value: Label = $CenterContainer/ModalPanel/VBox/StatsPanel/StatsGrid/Stat2Value
@onready var stat3_label: Label = $CenterContainer/ModalPanel/VBox/StatsPanel/StatsGrid/Stat3Label
@onready var stat3_value: Label = $CenterContainer/ModalPanel/VBox/StatsPanel/StatsGrid/Stat3Value

@onready var gold_label: Label = $CenterContainer/ModalPanel/VBox/GoldLabel

@onready var rank_panel: PanelContainer = $CenterContainer/ModalPanel/VBox/RankPanel
@onready var rank_title_label: Label = $CenterContainer/ModalPanel/VBox/RankPanel/RankVBox/RankTitleLabel
@onready var progress_bg: PanelContainer = $CenterContainer/ModalPanel/VBox/RankPanel/RankVBox/ProgressBarBg
@onready var progress_fill: Panel = $CenterContainer/ModalPanel/VBox/RankPanel/RankVBox/ProgressBarBg/ProgressBarFill
@onready var rank_next_label: Label = $CenterContainer/ModalPanel/VBox/RankPanel/RankVBox/RankNextLabel

@onready var rank_up_container: CenterContainer = $CenterContainer/ModalPanel/VBox/RankUpContainer
@onready var rank_up_label: Label = $CenterContainer/ModalPanel/VBox/RankUpContainer/RankUpLabel

@onready var btn_next: Button = $CenterContainer/ModalPanel/VBox/ButtonsHBox/BtnNext
@onready var btn_retry: Button = $CenterContainer/ModalPanel/VBox/ButtonsHBox/BtnRetry
@onready var btn_shop: Button = $CenterContainer/ModalPanel/VBox/ButtonsHBox/BtnShop
@onready var btn_map: Button = $CenterContainer/ModalPanel/VBox/ButtonsHBox/BtnMap

var _victory_tween: Tween

func _ready() -> void:
	visible = false
	btn_next.pressed.connect(func(): next_stage_requested.emit())
	btn_retry.pressed.connect(func(): retry_requested.emit())
	btn_shop.pressed.connect(func(): open_shop_requested.emit())
	btn_map.pressed.connect(func(): return_to_map_requested.emit())

func show_victory(stage_data: Dictionary, gold_gained: int) -> void:
	visible = true
	_kill_tween()

	var rank_upped: bool = GameState.profile.did_rank_up()
	var new_rank_title: String = GameState.profile.get_rank_title()
	var new_rank_color: Color = GameState.profile.get_rank_color()
	var next_rank: Dictionary = GameState.profile.get_next_rank()
	var progress: float = GameState.profile.get_rank_progress()

	title_label.text = "🏆 VICTORY!"
	title_label.modulate = Color(1.0, 0.85, 0.2)
	title_label.visible = true

	message_label.text = "You defeated the %s!" % stage_data.get("enemy_name", "Monster")
	message_label.modulate.a = 0.0
	message_label.visible = true

	stats_panel.visible = true
	stats_panel.modulate.a = 0.0

	stat1_label.text = "Problems Solved"
	stat1_value.text = str(GameState.profile.total_math_solved)
	stat2_label.text = "Best Streak"
	stat2_value.text = str(GameState.profile.math_streak_record)
	stat3_label.text = "Enemies Slain"
	stat3_value.text = str(GameState.profile.total_enemies_defeated)

	gold_label.text = "💰 +0 Gold"
	gold_label.visible = true
	gold_label.modulate.a = 0.0

	rank_panel.visible = true
	rank_panel.modulate.a = 0.0
	rank_title_label.text = "🎖️ %s" % new_rank_title
	rank_title_label.modulate = new_rank_color

	progress_fill.size = Vector2.ZERO
	if GameState.profile.get_rank_index() >= GameState.profile.RANK_TABLE.size() - 1:
		rank_next_label.text = "MAX RANK ACHIEVED!"
		rank_next_label.modulate = new_rank_color
	else:
		rank_next_label.text = "Next: %s (%d/%d)" % [
			next_rank["title"],
			GameState.profile.total_math_solved,
			next_rank["required"],
		]

	rank_up_container.visible = rank_upped
	rank_up_label.visible = rank_upped
	if rank_upped:
		rank_up_label.text = "⬆️ RANK UP! %s" % new_rank_title
		rank_up_label.modulate = Color(1.0, 0.85, 0.2)

	btn_next.visible = (GameState.stages.current_encounter_index + 1 < GameState.stages.ENCOUNTERS_PER_STAGE) or (GameState.stages.current_stage_id < 4)
	btn_next.text = "⚔️ Next Encounter" if (GameState.stages.current_encounter_index + 1 < GameState.stages.ENCOUNTERS_PER_STAGE) else "⚔️ Next Stage"
	btn_retry.visible = false
	btn_shop.visible = true
	btn_map.visible = true
	modal_panel.modulate.a = 0.0
	modal_panel.scale = Vector2(0.7, 0.7)

	_play_victory_animation(gold_gained, progress, rank_upped)

func show_defeat(stage_data: Dictionary) -> void:
	visible = true
	_kill_tween()

	title_label.text = "💀 DEFEATED"
	title_label.modulate = Color(1.0, 0.3, 0.3)
	title_label.visible = true
	title_label.scale = Vector2(1.0, 1.0)

	message_label.text = "The %s bested you. Recalculate and rise again!" % stage_data.get("enemy_name", "Monster")
	message_label.modulate.a = 1.0
	message_label.visible = true

	stats_panel.visible = false
	gold_label.visible = false
	rank_panel.visible = false
	rank_up_container.visible = false

	btn_next.visible = false
	btn_retry.visible = true
	btn_shop.visible = true
	btn_map.visible = true

	modal_panel.scale = Vector2(0.8, 0.8)
	modal_panel.modulate.a = 0.0

	var tween := create_tween().set_parallel(true)
	tween.tween_property(modal_panel, "scale", Vector2(1.0, 1.0), 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(modal_panel, "modulate:a", 1.0, 0.2)
	tween.chain().tween_callback(func():
		btn_retry.grab_focus()
	)

func _play_victory_animation(gold_gained: int, progress: float, rank_upped: bool) -> void:
	_victory_tween = create_tween()

	_victory_tween.tween_property(modal_panel, "modulate:a", 1.0, 0.12)

	_victory_tween.tween_property(modal_panel, "scale", Vector2(1.05, 1.05), 0.08).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_victory_tween.tween_property(modal_panel, "scale", Vector2(1.0, 1.0), 0.12).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)

	_victory_tween.tween_interval(0.15)

	_victory_tween.tween_property(title_label, "modulate", Color(1.0, 0.85, 0.2), 0.0)
	_victory_tween.tween_property(title_label, "scale", Vector2(1.3, 1.3), 0.1).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_victory_tween.tween_property(title_label, "scale", Vector2(1.0, 1.0), 0.15).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)

	_victory_tween.tween_property(title_label, "modulate", Color(1.0, 0.9, 0.4), 0.15)
	_victory_tween.tween_property(title_label, "modulate", Color(1.0, 0.85, 0.2), 0.15)

	_victory_tween.tween_interval(0.1)

	_victory_tween.tween_property(message_label, "modulate:a", 1.0, 0.2)

	_victory_tween.tween_interval(0.08)

	_victory_tween.tween_property(stats_panel, "modulate:a", 1.0, 0.2)

	_victory_tween.tween_interval(0.15)

	_victory_tween.tween_property(gold_label, "modulate:a", 1.0, 0.1)
	_victory_tween.tween_method(func(v: int): gold_label.text = "💰 +%d Gold" % v, 0, gold_gained, 0.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)

	_victory_tween.tween_interval(0.15)

	_victory_tween.tween_property(rank_panel, "modulate:a", 1.0, 0.2)

	_victory_tween.tween_interval(0.1)
	_victory_tween.tween_method(_set_progress_width, 0.0, progress, 0.7).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)

	if rank_upped:
		_victory_tween.tween_interval(0.25)
		_victory_tween.tween_property(rank_up_container, "visible", true, 0.0)
		_victory_tween.tween_property(rank_up_label, "scale", Vector2(0.3, 0.3), 0.0)
		_victory_tween.tween_property(rank_up_label, "modulate:a", 0.0, 0.0)

		_victory_tween.tween_property(rank_up_label, "scale", Vector2(1.25, 1.25), 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_victory_tween.parallel().tween_property(rank_up_label, "modulate:a", 1.0, 0.1)

		_victory_tween.tween_property(rank_up_label, "scale", Vector2(1.0, 1.0), 0.2).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)

		_victory_tween.tween_property(rank_up_label, "modulate", Color(1.0, 0.95, 0.5), 0.12)
		_victory_tween.tween_property(rank_up_label, "modulate", Color(0.5, 0.85, 1.0), 0.12)
		_victory_tween.tween_property(rank_up_label, "modulate", Color(1.0, 0.85, 0.2), 0.12)
		_victory_tween.tween_property(rank_up_label, "modulate", Color(0.8, 0.5, 1.0), 0.12)
		_victory_tween.tween_property(rank_up_label, "modulate", Color(1.0, 0.85, 0.2), 0.15)

		_victory_tween.tween_interval(0.3)

	_victory_tween.tween_callback(func():
		if btn_next.visible:
			btn_next.grab_focus()
		else:
			btn_map.grab_focus()
	)

func _set_progress_width(ratio: float) -> void:
	var max_w: float = progress_bg.size.x if progress_bg.size.x > 0 else 460.0
	progress_fill.size = Vector2(max_w * ratio, progress_fill.size.y)

func _kill_tween() -> void:
	if _victory_tween and _victory_tween.is_valid():
		_victory_tween.kill()
		_victory_tween = null
