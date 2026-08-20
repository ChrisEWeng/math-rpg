class_name MathParryPrompt
extends MathPromptBase

signal parry_resolved(is_correct: bool, time_spent: float, total_time: float, problem_data: Dictionary)

@onready var top_bar: PanelContainer = $CenterContainer/TopBar
@onready var attack_name_label: Label = $CenterContainer/TopBar/HBox/InfoBox/AttackNameLabel

func _setup_nodes() -> void:
	question_label = $CenterContainer/TopBar/HBox/InfoBox/QuestionPanel/QuestionLabel
	timer_bar = $CenterContainer/TopBar/HBox/InfoBox/TimerBar
	buttons_grid = $CenterContainer/TopBar/HBox/ButtonsGrid

func _get_target_panel() -> CanvasItem:
	return top_bar

func _get_correct_sfx() -> String:
	return "crit"

func _emit_resolved(is_correct: bool, time_spent: float, problem_data: Dictionary) -> void:
	parry_resolved.emit(is_correct, time_spent, time_limit, problem_data)

func show_parry_prompt(attack_name: String, problem: Dictionary, parry_duration: float = 5.0) -> void:
	current_problem = problem
	time_limit = parry_duration
	time_left = time_limit
	is_active = true
	visible = true
	attack_name_label.text = "⚔️ %s" % attack_name.to_upper()
	show_choices(problem)
	top_bar.scale = Vector2(0.85, 0.85)
	top_bar.modulate.a = 0.0
	var tween = create_tween().set_parallel(true)
	tween.tween_property(top_bar, "scale", Vector2(1.0, 1.0), 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(top_bar, "modulate:a", 1.0, 0.12)
	if buttons.size() > 0:
		buttons[0].grab_focus()
