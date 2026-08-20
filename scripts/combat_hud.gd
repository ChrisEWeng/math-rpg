class_name CombatHUD
extends Control

signal action_selected(action_name: String)

@onready var stage_title: Label = $TopBar/StageTitle
@onready var streak_label: Label = $TopBar/StreakLabel
@onready var player_name_label: Label = $PlayerPanel/VBox/PlayerName
@onready var hearts_label: Label = $PlayerPanel/VBox/HeartsLabel

@onready var btn_slash: Button = $ActionBar/GridContainer/BtnSlash
@onready var btn_spell: Button = $ActionBar/GridContainer/BtnSpell

@onready var log_label: RichTextLabel = $LogPanel/LogLabel

func _ready() -> void:
	btn_slash.pressed.connect(func(): _on_action("slash"))
	btn_spell.pressed.connect(func(): _on_action("spell"))
	GameState.stats_changed.connect(update_player_hud)
	update_player_hud()

func setup_stage(stage_data: Dictionary) -> void:
	var encounter_text: String = " (Encounter %d/%d)" % [GameState.stages.current_encounter_index + 1, GameState.stages.ENCOUNTERS_PER_STAGE] if GameState.stages.ENCOUNTERS_PER_STAGE > 1 else ""
	stage_title.text = "STAGE %d%s: %s" % [GameState.stages.current_stage_id, encounter_text, stage_data.get("name", "Dungeon").to_upper()]
	log_label.clear()
	add_log_message("[color=#e6c640]Combat initiated![/color] An encounter begins with [color=#ff7777]%s[/color]." % stage_data.get("enemy_name", "Monster"))
	update_streak(0)

func update_player_hud() -> void:
	player_name_label.text = "Sir Knight — %s" % GameState.profile.get_rank_title()
	player_name_label.modulate = GameState.profile.get_rank_color()
	hearts_label.text = GameState.profile.get_hearts_display()

func update_streak(streak: int) -> void:
	if streak >= 2:
		streak_label.text = "🔥 CRIT STREAK: x%d" % (streak + 1)
		streak_label.modulate = Color(1.0, 0.4, 0.1)
	elif streak == 1:
		streak_label.text = "✨ CRIT STREAK: x2"
		streak_label.modulate = Color(1.0, 0.85, 0.2)
	else:
		streak_label.text = "STREAK: 0"
		streak_label.modulate = Color(0.7, 0.7, 0.7)

func set_actions_enabled(is_enabled: bool) -> void:
	btn_slash.disabled = not is_enabled
	btn_spell.disabled = not is_enabled
	if is_enabled:
		btn_slash.grab_focus()

func add_log_message(bbcode_msg: String) -> void:
	log_label.append_text(bbcode_msg + "\n")
	var v_scroll = log_label.get_v_scroll_bar()
	if v_scroll:
		v_scroll.value = v_scroll.max_value

func _on_action(action_name: String) -> void:
	set_actions_enabled(false)
	action_selected.emit(action_name)
