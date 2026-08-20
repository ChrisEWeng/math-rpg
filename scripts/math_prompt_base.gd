class_name MathPromptBase
extends Control

signal problem_resolved(is_correct: bool, time_spent: float, total_time: float, problem_data: Dictionary)

const COLOR_URGENT = Color(1.0, 0.25, 0.25)
const COLOR_WARNING = Color(1.0, 0.82, 0.15)
const COLOR_SAFE = Color(0.2, 0.85, 1.0)

var current_problem: Dictionary = {}
var time_limit: float = 10.0
var time_left: float = 10.0
var is_active: bool = false
var buttons: Array[Button] = []

var question_label: Label
var timer_bar: ProgressBar
var buttons_grid: GridContainer

func _ready() -> void:
	visible = false
	_setup_nodes()
	_setup_buttons()

func _setup_nodes() -> void:
	pass

func _setup_buttons() -> void:
	buttons.clear()
	for i in range(4):
		var btn = buttons_grid.get_node("ChoiceButton%d" % (i + 1)) as Button
		if btn:
			buttons.append(btn)
			var idx = i
			btn.pressed.connect(func(): _on_choice_selected(idx))

func _unhandled_input(event: InputEvent) -> void:
	if not is_active:
		return
	if event.is_action_pressed("choice_1"):
		_on_choice_selected(0)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("choice_2"):
		_on_choice_selected(1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("choice_3"):
		_on_choice_selected(2)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("choice_4"):
		_on_choice_selected(3)
		get_viewport().set_input_as_handled()

func _process(delta: float) -> void:
	if not is_active:
		return
	time_left -= delta
	timer_bar.value = time_left
	var ratio = time_left / time_limit
	if ratio < 0.3:
		timer_bar.modulate = COLOR_URGENT
	elif ratio < 0.6:
		timer_bar.modulate = COLOR_WARNING
	else:
		timer_bar.modulate = COLOR_SAFE
	if time_left <= 0:
		_on_time_expired()

func show_choices(problem: Dictionary) -> void:
	question_label.text = problem.get("question", "1 + 1 = ?")
	timer_bar.max_value = time_limit
	timer_bar.value = time_left
	timer_bar.modulate = COLOR_SAFE
	var choices = problem.get("choices", [1, 2, 3, 4])
	for i in range(buttons.size()):
		var btn = buttons[i]
		btn.disabled = false
		btn.modulate = Color.WHITE
		if i < choices.size():
			btn.text = "[%d]   %s" % [i + 1, str(choices[i])]
		else:
			btn.text = ""

func pop_out_animate(panel: CanvasItem, callback: Callable) -> void:
	var tween = create_tween()
	tween.tween_interval(0.55)
	tween.tween_property(panel, "scale", Vector2(0.9, 0.9), 0.15)
	tween.parallel().tween_property(panel, "modulate:a", 0.0, 0.15)
	tween.tween_callback(callback)

func _get_target_panel() -> CanvasItem:
	return self

func _get_correct_sfx() -> String:
	return "correct"

func _emit_resolved(is_correct: bool, time_spent: float, problem_data: Dictionary) -> void:
	problem_resolved.emit(is_correct, time_spent, time_limit, problem_data)

func _on_choice_selected(choice_idx: int) -> void:
	if not is_active:
		return
	is_active = false
	var correct_idx = current_problem.get("correct_index", 0)
	var is_correct = (choice_idx == correct_idx)
	var time_spent = time_limit - maxf(0.0, time_left)
	for i in range(buttons.size()):
		var btn = buttons[i]
		btn.disabled = true
		if i == correct_idx:
			btn.modulate = Color(0.2, 1.0, 0.3)
		elif i == choice_idx and not is_correct:
			btn.modulate = Color(1.0, 0.2, 0.2)
	if is_correct:
		GameState.play_sfx(_get_correct_sfx())
	else:
		GameState.play_sfx("wrong")
	var panel = _get_target_panel()
	pop_out_animate(panel, func():
		visible = false
		_emit_resolved(is_correct, time_spent, current_problem)
	)

func _on_time_expired() -> void:
	if not is_active:
		return
	is_active = false
	GameState.play_sfx("wrong")
	var correct_idx = current_problem.get("correct_index", 0)
	for i in range(buttons.size()):
		var btn = buttons[i]
		btn.disabled = true
		if i == correct_idx:
			btn.modulate = Color(0.2, 1.0, 0.3)
		else:
			btn.modulate = Color(0.5, 0.5, 0.5)
	var panel = _get_target_panel()
	pop_out_animate(panel, func():
		visible = false
		_emit_resolved(false, time_limit, current_problem)
	)
