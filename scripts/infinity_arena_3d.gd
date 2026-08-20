class_name InfinityArena3D
extends Node3D

@onready var camera_pivot: Node3D = $CameraPivot
@onready var duel_camera: Camera3D = $CameraPivot/DuelCamera
@onready var arena_env: ArenaEnv3D = $ArenaEnv
@onready var knight: Knight3D = $Knight3D
@onready var enemy: Enemy3D = $Enemy3D

@onready var hud_canvas: CanvasLayer = $HUDCanvas
@onready var infinity_hud: InfinityHUD = $HUDCanvas/InfinityHUD
@onready var math_parry: MathParryPrompt = $HUDCanvas/MathParryPrompt
@onready var result_modal: BattleResultModal = $HUDCanvas/BattleResultModal
@onready var trail_canvas: Control = $HUDCanvas/TrailCanvas

@onready var hit_sparks: CPUParticles3D = $HitSparks3D
@onready var dir_light: DirectionalLight3D = $DirectionalLight3D

var shake_amount: float = 0.0
var camera_base_pos: Vector3

var state: ArenaBase

func _ready() -> void:
	camera_base_pos = duel_camera.position

	state = ArenaBase.new()
	state.setup_result_modal(result_modal)
	state.parry_resolved_callback = _on_parry_resolved
	state.reinit_callback = init_duel

	math_parry.parry_resolved.connect(state.on_parry_resolved)
	init_duel(GameState.stages.current_stage_id, GameState.stages.current_encounter_index)

func _process(delta: float) -> void:
	if shake_amount > 0.0:
		duel_camera.position = camera_base_pos + Vector3(
			randf_range(-shake_amount, shake_amount),
			randf_range(-shake_amount * 0.5, shake_amount * 0.5),
			0.0
		)
		shake_amount = maxf(0.0, shake_amount - delta * 28.0)
	else:
		duel_camera.position = camera_base_pos

	match state.current_state:
		ArenaBase.DuelState.IDLE_WAIT:
			state.idle_wait_timer -= delta
			if state.idle_wait_timer <= 0.0:
				_start_windup()

func init_duel(stage_id: int, encounter_idx: int = 0) -> void:
	state.init_duel_base(stage_id, encounter_idx)

	arena_env.configure(stage_id)
	enemy.rebuild(state.stage_data.get("enemy_type", "goblin"))

	match state.stage_data.get("enemy_type", "goblin"):
		"goblin":   enemy.scale = Vector3(1.0, 1.0, 1.0)
		"skeleton": enemy.scale = Vector3(1.0, 1.1, 1.0)
		"orc":      enemy.scale = Vector3(1.2, 1.3, 1.2)
		"dragon":   enemy.scale = Vector3(1.5, 1.5, 1.5)

	infinity_hud.setup_boss(state.stage_data.get("enemy_name", "Monster"), state.boss_max_hearts,
		GameState.stages.current_encounter_index + 1, GameState.stages.ENCOUNTERS_PER_STAGE)
	infinity_hud.update_player_hud()

func _start_windup() -> void:
	if state.current_state == ArenaBase.DuelState.VICTORY or state.current_state == ArenaBase.DuelState.DEFEAT:
		return
	state.current_state = ArenaBase.DuelState.MONSTER_WINDUP

	var tier: int = state.stage_data.get("tier", 0)
	var problem := MathGenerator.generate_problem(tier)

	enemy.play_windup()

	var tw := create_tween()
	tw.tween_property(duel_camera, "position:z", camera_base_pos.z - 0.8, 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	var atk_names: Array[String] = ["Overhead Cleave", "Side Slash", "Arcane Thrust", "Heavy Smite", "Crushing Blow"]
	math_parry.show_parry_prompt(atk_names[randi() % atk_names.size()], problem, 5.0)

func _on_parry_resolved(is_correct: bool, time_spent: float, time_limit: float, _problem: Dictionary) -> void:
	if state.current_state != ArenaBase.DuelState.MONSTER_WINDUP:
		return
	var tw := create_tween()
	tw.tween_property(duel_camera, "position:z", camera_base_pos.z, 0.25)

	state.eval_parry(is_correct, time_spent, time_limit)

	if is_correct:
		_on_parry_success()
	else:
		_on_parry_fail()

func _on_parry_success() -> void:
	state.current_state = ArenaBase.DuelState.PARRY_CLASH
	GameState.play_sfx("crit")
	_shake_camera(0.22)
	infinity_hud.register_hit(state.current_multiplier, state.current_element)

	Engine.time_scale = 0.15
	get_tree().create_timer(0.07, true, false, true).timeout.connect(
		func(): Engine.time_scale = 1.0
	)

	knight.play_attack(enemy.global_position, state.current_element)
	enemy.play_stagger()

	var hearts_dmg: int = 2 if state.current_multiplier >= 2.0 else 1
	_damage_boss(hearts_dmg, true, "⚡ PERFECT PARRY! " + state.last_eval.get("crit_title", ""))

	if state.boss_current_hearts > 0:
		state._trigger_state(ArenaBase.DuelState.IDLE_WAIT)

func _on_parry_fail() -> void:
	state.current_state = ArenaBase.DuelState.MONSTER_STRIKE
	infinity_hud.reset_combo()
	enemy.play_strike_lunge()

	var timer := get_tree().create_timer(0.22)
	timer.timeout.connect(func():
		GameState.play_sfx("hit")
		_spawn_float_text("💔 HEART LOST!", Color(1.0, 0.3, 0.3), true, knight.global_position + Vector3(0, 2.4, 0))
		var dead: bool = GameState.profile.lose_heart()
		if dead:
			_handle_defeat()
		else:
			state._trigger_state(ArenaBase.DuelState.IDLE_WAIT)
	)

func _damage_boss(hearts: int, is_crit: bool = false, label: String = "") -> void:
	state.boss_current_hearts = maxi(0, state.boss_current_hearts - hearts)
	infinity_hud.update_boss_hearts(state.boss_current_hearts, state.boss_max_hearts)

	var col: Color = Color(1.0, 0.85, 0.2) if is_crit else Color(1.0, 0.4, 0.3)
	var wpos: Vector3 = enemy.global_position + Vector3(randf_range(-0.6, 0.6), 1.8 + randf_range(-0.3, 0.3), 0.5)
	_spawn_float_text(label, col, is_crit, wpos)

	if state.boss_current_hearts <= 0:
		_handle_victory()

func _handle_victory() -> void:
	state.current_state = ArenaBase.DuelState.VICTORY
	GameState.play_sfx("victory")

	knight.play_victory()
	enemy.play_death()

	var gold_r: int = state.stage_data.get("gold_reward", 50)
	GameState.profile.add_gold(gold_r)
	if GameState.stages.is_final_encounter():
		GameState.complete_stage(GameState.stages.current_stage_id)

	get_tree().create_timer(1.4).timeout.connect(func():
		result_modal.show_victory(state.stage_data, gold_r)
	)

func _handle_defeat() -> void:
	state.current_state = ArenaBase.DuelState.DEFEAT
	get_tree().create_timer(0.9).timeout.connect(func():
		result_modal.show_defeat(state.stage_data)
	)

func _shake_camera(amount: float) -> void:
	shake_amount = amount

func _spawn_float_text(msg: String, color: Color, is_crit: bool, world_pos: Vector3, scale_mul: float = 1.0) -> void:
	var ft := FloatingText3D.new()
	trail_canvas.add_child(ft)
	ft.setup_at_world(msg, color, is_crit, world_pos, duel_camera, scale_mul)
