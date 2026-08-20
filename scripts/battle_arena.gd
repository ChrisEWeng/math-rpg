class_name BattleArena
extends Node2D

@onready var background: TextureRect = $Background
@onready var knight: Knight = $Knight
@onready var enemy: Enemy = $Enemy
@onready var combat_hud: CombatHUD = $CanvasLayer/CombatHUD
@onready var math_prompt: MathPrompt = $CanvasLayer/MathPrompt
@onready var battle_result_modal: BattleResultModal = $CanvasLayer/BattleResultModal
@onready var camera: Camera2D = $Camera2D

var floating_text_scene: PackedScene = preload("res://scenes/ui/floating_text.tscn")

var stage_data: Dictionary = {}
var current_streak: int = 0
var is_battle_over: bool = false

var shake_amount: float = 0.0

func _ready() -> void:
	math_prompt.problem_resolved.connect(_on_math_problem_resolved)
	combat_hud.action_selected.connect(_on_hud_action_selected)
	
	battle_result_modal.next_stage_requested.connect(_on_next_stage_requested)
	battle_result_modal.return_to_map_requested.connect(_on_return_to_map_requested)
	battle_result_modal.retry_requested.connect(_on_retry_requested)
	battle_result_modal.open_shop_requested.connect(_on_open_shop_requested)
	
	init_battle(GameState.stages.current_stage_id, GameState.stages.current_encounter_index)

func _process(delta: float) -> void:
	if shake_amount > 0.0:
		camera.offset = Vector2(randf_range(-shake_amount, shake_amount), randf_range(-shake_amount, shake_amount))
		shake_amount = maxf(0.0, shake_amount - delta * 30.0)
	else:
		camera.offset = Vector2.ZERO

func shake_camera(amount: float = 12.0) -> void:
	shake_amount = amount

func init_battle(stage_id: int, encounter_idx: int = 0) -> void:
	GameState.stages.current_stage_id = stage_id
	GameState.stages.current_encounter_index = encounter_idx
	GameState.profile.snapshot_rank()
	stage_data = GameState.stages.get_encounter_data(stage_id, encounter_idx)
	
	current_streak = 0
	is_battle_over = false
	
	var bg_tex = load(stage_data.get("bg_path", "res://assets/backgrounds/bg_forest.png"))
	if bg_tex:
		background.texture = bg_tex
		
	knight.position = Vector2(320, 500)
	knight.set_pose("idle")
	
	enemy.position = Vector2(960, 500)
	enemy.setup(stage_data)
	
	combat_hud.setup_stage(stage_data)
	combat_hud.update_player_hud()
	math_prompt.visible = false
	battle_result_modal.visible = false

	_start_player_turn()

func _start_player_turn() -> void:
	if is_battle_over:
		return
	combat_hud.set_actions_enabled(true)
	combat_hud.add_log_message("[color=#77ddff]Your turn![/color] Choose a combat action.")

func _on_hud_action_selected(action_name: String) -> void:
	match action_name:
		"slash":
			var tier = stage_data.get("tier", 0)
			var problem = MathGenerator.generate_problem(tier)
			math_prompt.show_prompt(problem, current_streak, "⚔️ MATH CRITICAL SLASH")
		"spell":
			var tier = mini(3, stage_data.get("tier", 0) + 1)
			var problem = MathGenerator.generate_problem(tier)
			math_prompt.show_prompt(problem, current_streak, "🔮 ARCANE MATH SMITE")

func _on_math_problem_resolved(is_correct: bool, time_spent: float, time_limit: float, problem: Dictionary) -> void:
	var eval = CombatEvaluator.evaluate_combat_outcome(10, is_correct, time_spent, time_limit, current_streak)
	current_streak = eval["new_streak"]
	GameState.profile.record_math_result(is_correct, current_streak)
	combat_hud.update_streak(current_streak)
	
	_execute_attack_action(eval, problem)

func _execute_attack_action(eval: Dictionary, problem: Dictionary) -> void:
	var is_correct = eval["is_correct"]
	var element = eval["element"]
	
	if is_correct:
		combat_hud.add_log_message("[color=#ffff55]%s[/color] [color=#66ff88]Solved![/color] %s" % [
			eval["crit_title"],
			eval.get("speed_label", "")
		])
		
		knight.play_attack(enemy.position, element, func():
			var hearts_dmg: int = 2 if eval["multiplier"] >= 2.0 else 1
			var is_crit: bool = hearts_dmg >= 2
			enemy.take_damage(hearts_dmg)
			shake_camera(14.0 if is_crit else 8.0)
			GameState.play_sfx("crit" if is_crit else "slash")
			
			var text_color = Color(1.0, 0.85, 0.2) if is_crit else Color(1.0, 0.4, 0.2)
			var prefix = "CRIT! " if is_crit else ""
			_spawn_floating_text("%s-%d ❤️" % [prefix, hearts_dmg], enemy.position + Vector2(0, -90), text_color, true, 1.3)
			combat_hud.add_log_message("[color=#ffdd44]Hit![/color] Dealt [color=#ff5555]%d[/color] heart(s)!" % hearts_dmg)
		)
	else:
		combat_hud.add_log_message("[color=#ff5555]Wrong Answer![/color] (Correct was: %s). Glancing attack & counter!" % str(problem.get("answer", "")))
		
		knight.play_attack(enemy.position, "normal", func():
			enemy.take_damage(1)
			_spawn_floating_text("GLANCE -1 ❤️", enemy.position + Vector2(0, -90), Color(0.8, 0.8, 0.8), false)
			
			_spawn_floating_text("💔 HEART LOST!", knight.position + Vector2(0, -90), Color(1.0, 0.3, 0.3), true)
			var dead: bool = GameState.profile.lose_heart()
			knight.play_hurt()
			if dead:
				_handle_defeat()
		)
	
	knight.animation_finished.connect(_on_knight_attack_finished, CONNECT_ONE_SHOT)

func _on_knight_attack_finished() -> void:
	if enemy.current_hearts <= 0:
		_handle_victory()
	else:
		var timer = get_tree().create_timer(0.4)
		timer.timeout.connect(_start_enemy_turn)

func _start_enemy_turn() -> void:
	if is_battle_over or enemy.current_hearts <= 0:
		return
		
	combat_hud.add_log_message("[color=#ff9977]%s attacks![/color]" % enemy.enemy_name)
	
	enemy.play_attack(knight.position, func():
		_spawn_floating_text("💔 HEART LOST!", knight.position + Vector2(0, -90), Color(1.0, 0.3, 0.3), true)
		var dead: bool = GameState.profile.lose_heart()
		shake_camera(10.0)
		knight.play_hurt()
		combat_hud.add_log_message("[color=#ff5555]Sir Knight lost a heart![/color]")
		if dead:
			_handle_defeat()
			return
	)
	
	enemy.animation_finished.connect(_on_enemy_attack_finished, CONNECT_ONE_SHOT)

func _on_enemy_attack_finished() -> void:
	if GameState.profile.player_hearts <= 0:
		_handle_defeat()
	else:
		_start_player_turn()

func _handle_victory() -> void:
	is_battle_over = true
	knight.play_victory()
	
	var gold_reward = stage_data.get("gold_reward", 40)
	
	GameState.profile.add_gold(gold_reward)
	if GameState.stages.is_final_encounter():
		GameState.complete_stage(GameState.stages.current_stage_id)
	
	combat_hud.add_log_message("[color=#ffd700]Enemy defeated! Gained %d Gold![/color]" % gold_reward)
	
	var timer = get_tree().create_timer(1.2)
	timer.timeout.connect(func():
		battle_result_modal.show_victory(stage_data, gold_reward)
	)

func _handle_defeat() -> void:
	is_battle_over = true
	combat_hud.add_log_message("[color=#ff3333]Sir Knight was defeated in battle...[/color]")
	
	var timer = get_tree().create_timer(0.8)
	timer.timeout.connect(func():
		battle_result_modal.show_defeat(stage_data)
	)

func _spawn_floating_text(text_msg: String, world_pos: Vector2, color: Color, is_crit: bool = false, scale_mul: float = 1.0) -> void:
	var ft = floating_text_scene.instantiate() as FloatingText
	ft.position = world_pos
	add_child(ft)
	ft.setup(text_msg, color, is_crit, scale_mul)

func _on_next_stage_requested() -> void:
	battle_result_modal.visible = false
	GameState.stages.current_encounter_index += 1
	if GameState.stages.current_encounter_index < GameState.stages.ENCOUNTERS_PER_STAGE:
		init_battle(GameState.stages.current_stage_id, GameState.stages.current_encounter_index)
	elif GameState.stages.current_stage_id < 4:
		GameState.stages.current_stage_id += 1
		GameState.stages.current_encounter_index = 0
		init_battle(GameState.stages.current_stage_id, 0)
	else:
		SceneManager.change_scene("res://scenes/dungeon_map.tscn")

func _on_retry_requested() -> void:
	battle_result_modal.visible = false
	GameState.profile.player_hearts = GameState.profile.player_max_hearts
	GameState.stats_changed.emit()
	init_battle(GameState.stages.current_stage_id, GameState.stages.current_encounter_index)

func _on_return_to_map_requested() -> void:
	SceneManager.change_scene("res://scenes/dungeon_map.tscn")

func _on_open_shop_requested() -> void:
	SceneManager.change_scene("res://scenes/shop_menu.tscn")
