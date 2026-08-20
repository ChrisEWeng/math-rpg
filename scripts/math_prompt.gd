class_name MathPrompt
extends MathPromptBase

@onready var modal_panel: PanelContainer = $CenterContainer/ModalPanel
@onready var title_label: Label = $CenterContainer/ModalPanel/VBoxContainer/HeaderBox/TitleLabel
@onready var streak_badge: Label = $CenterContainer/ModalPanel/VBoxContainer/HeaderBox/StreakBadge

func _setup_nodes() -> void:
	question_label = $CenterContainer/ModalPanel/VBoxContainer/QuestionPanel/QuestionLabel
	timer_bar = $CenterContainer/ModalPanel/VBoxContainer/TimerBar
	buttons_grid = $CenterContainer/ModalPanel/VBoxContainer/ButtonsGrid

func _get_target_panel() -> CanvasItem:
	return modal_panel

func show_prompt(problem: Dictionary, streak: int, action_title: String = "⚔️ MATH CRITICAL STRIKE") -> void:
	current_problem = problem
	time_limit = problem.get("time_limit", 10.0)
	time_left = time_limit
	is_active = true
	visible = true
	title_label.text = action_title
	if streak >= 2:
		streak_badge.text = "🔥 COMBO x%d (STREAK %d)" % [streak + 1, streak]
		streak_badge.visible = true
	elif streak == 1:
		streak_badge.text = "✨ COMBO x2"
		streak_badge.visible = true
	else:
		streak_badge.visible = false
	show_choices(problem)
	modal_panel.scale = Vector2(0.8, 0.8)
	modal_panel.modulate.a = 0.0
	var tween = create_tween().set_parallel(true)
	tween.tween_property(modal_panel, "scale", Vector2(1.0, 1.0), 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(modal_panel, "modulate:a", 1.0, 0.15)
	if buttons.size() > 0:
		buttons[0].grab_focus()
