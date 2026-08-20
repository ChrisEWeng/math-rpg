class_name InfinityArena
extends Node2D

@onready var background: TextureRect = $Background
@onready var boss_sprite: Sprite2D = $BossContainer/BossSprite
@onready var boss_container: Node2D = $BossContainer
@onready var knight: Knight = $Knight
@onready var infinity_hud: InfinityHUD = $CanvasLayer/InfinityHUD
@onready var math_parry_prompt: MathParryPrompt = $CanvasLayer/MathParryPrompt
@onready var battle_result_modal: BattleResultModal = $CanvasLayer/BattleResultModal
@onready var camera: Camera2D = $Camera2D
@onready var hit_sparks: CPUParticles2D = $BossContainer/HitSparks

var floating_text_scene: PackedScene = preload("res://scenes/ui/floating_text.tscn")

var shake_amount: float = 0.0
var boss_base_pos: Vector2 = Vector2(640, 360)
var knight_base_pos: Vector2 = Vector2(380, 560)

var state: ArenaBase

func _ready() -> void:
	state = ArenaBase.new()
	state.setup_result_modal(battle_result_modal)
	state.parry_resolved_callback = _on_parry_resolved
	state.reinit_callback = init_duel

	math_parry_prompt.parry_resolved.connect(state.on_parry_resolved)
	init_duel(GameState.stages.current_stage_id, GameState.stages.current_encounter_index)

func _process(delta: float) -> void:
	if shake_amount > 0.0:
		camera.offset = Vector2(randf_range(-shake_amount, shake_amount), randf_range(-shake_amount, shake_amount))
		shake_amount = maxf(0.0, shake_amount - delta * 35.0)
	else:
		camera.offset = Vector2.ZERO

	match state.current_state:
		ArenaBase.DuelState.IDLE_WAIT:
			state.idle_wait_timer -= delta
			boss_sprite.position.y = sin(Time.get_ticks_msec() * 0.003) * 6.0
			if state.idle_wait_timer <= 0.0:
				_start_monster_windup()

func shake_camera(amount: float = 12.0) -> void:
	shake_amount = amount

func init_duel(stage_id: int, encounter_idx: int = 0) -> void:
	state.init_duel_base(stage_id, encounter_idx)

	var bg_tex: Texture2D = load(state.stage_data.get("bg_path", "res://assets/backgrounds/bg_forest.png"))
	if bg_tex:
		background.texture = bg_tex

	var sp_tex: Texture2D = load(state.stage_data.get("sprite_path", "res://assets/sprites/enemy_goblin.png"))
	if sp_tex:
		boss_sprite.texture = sp_tex
		if state.stage_data.get("enemy_type") == "dragon":
			boss_sprite.scale = Vector2(1.5, 1.5)
			boss_container.position = Vector2(640, 320)
		else:
			boss_sprite.scale = Vector2(2.4, 2.4)
			boss_container.position = Vector2(640, 360)

	boss_sprite.rotation = 0.0
	boss_sprite.modulate = Color.WHITE

	knight.position = knight_base_pos
	knight.scale = Vector2(1.3, 1.3)
	knight.set_pose("idle")

	infinity_hud.setup_boss(state.stage_data.get("enemy_name", "Monster"), state.boss_max_hearts,
		GameState.stages.current_encounter_index + 1, GameState.stages.ENCOUNTERS_PER_STAGE)
	infinity_hud.update_player_hud()

func _start_monster_windup() -> void:
	if state.current_state == ArenaBase.DuelState.VICTORY or state.current_state == ArenaBase.DuelState.DEFEAT:
		return

	state.current_state = ArenaBase.DuelState.MONSTER_WINDUP
	var tier: int = state.stage_data.get("tier", 0)
	var problem := MathGenerator.generate_problem(tier)

	var tween := create_tween()
	tween.tween_property(boss_sprite, "scale", boss_sprite.scale * 1.15, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(boss_sprite, "modulate", Color(1.0, 0.3, 0.3), 0.3)

	var attack_names: Array[String] = ["Overhead Cleave", "Side Slash", "Arcane Thrust", "Heavy Smite"]
	math_parry_prompt.show_parry_prompt(attack_names[randi() % attack_names.size()], problem, 5.0)

func _on_parry_resolved(is_correct: bool, time_spent: float, time_limit: float, _problem: Dictionary) -> void:
	if state.current_state != ArenaBase.DuelState.MONSTER_WINDUP:
		return
	state.eval_parry(is_correct, time_spent, time_limit)
	if is_correct:
		_on_parry_success()
	else:
		_on_parry_fail()

func _on_parry_success() -> void:
	state.current_state = ArenaBase.DuelState.PARRY_CLASH
	GameState.play_sfx("crit")
	shake_camera(18.0)
	infinity_hud.register_hit(state.current_multiplier, state.current_element)

	Engine.time_scale = 0.2
	var timer := get_tree().create_timer(0.08, true, false, true)
	timer.timeout.connect(func(): Engine.time_scale = 1.0)

	knight.play_attack(boss_container.position, state.current_element)

	var tween := create_tween()
	tween.tween_property(boss_container, "position:y", boss_base_pos.y - 30.0, 0.1)
	tween.parallel().tween_property(boss_sprite, "modulate", Color(1.0, 1.0, 0.5), 0.1)
	tween.tween_property(boss_container, "position:y", boss_base_pos.y, 0.2)
	tween.parallel().tween_property(boss_sprite, "modulate", Color.WHITE, 0.2)

	var hearts_dmg: int = 2 if state.current_multiplier >= 2.0 else 1
	_damage_boss(hearts_dmg, true, "⚡ PERFECT PARRY! " + state.last_eval.get("crit_title", ""))

	if state.boss_current_hearts > 0:
		state._trigger_state(ArenaBase.DuelState.IDLE_WAIT)

func _on_parry_fail() -> void:
	state.current_state = ArenaBase.DuelState.MONSTER_STRIKE
	infinity_hud.reset_combo()

	var tween := create_tween()
	tween.tween_property(boss_container, "position:y", boss_base_pos.y + 70.0, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_callback(func():
		GameState.play_sfx("hit")
		_spawn_floating_text("💔 HEART LOST!", knight.position + Vector2(0, -90), Color(1.0, 0.3, 0.3), true)
		var dead: bool = GameState.profile.lose_heart()
		if dead:
			_handle_defeat()
	)
	tween.tween_interval(0.2)
	tween.tween_property(boss_container, "position", boss_base_pos, 0.25)
	tween.tween_callback(func():
		if GameState.profile.player_hearts > 0:
			state._trigger_state(ArenaBase.DuelState.IDLE_WAIT)
	)

func _damage_boss(hearts: int, is_crit: bool = false, custom_title: String = "") -> void:
	state.boss_current_hearts = maxi(0, state.boss_current_hearts - hearts)
	infinity_hud.update_boss_hearts(state.boss_current_hearts, state.boss_max_hearts)

	var col: Color = Color(1.0, 0.85, 0.2) if is_crit else Color(1.0, 0.4, 0.3)
	var rand_pos: Vector2 = boss_container.position + Vector2(randf_range(-60, 60), randf_range(-80, 20))
	_spawn_floating_text(custom_title, rand_pos, col, is_crit)

	var hurt_tween := create_tween()
	hurt_tween.tween_property(boss_sprite, "modulate", Color(1.0, 0.2, 0.2), 0.05)
	hurt_tween.tween_property(boss_sprite, "modulate", Color.WHITE, 0.08)

	if state.boss_current_hearts <= 0:
		_handle_victory()

func _handle_victory() -> void:
	state.current_state = ArenaBase.DuelState.VICTORY
	knight.play_victory()

	var gold_reward: int = state.stage_data.get("gold_reward", 50)
	GameState.profile.add_gold(gold_reward)
	if GameState.stages.is_final_encounter():
		GameState.complete_stage(GameState.stages.current_stage_id)

	var tween := create_tween().set_parallel(true)
	tween.tween_property(boss_sprite, "modulate:a", 0.0, 0.8)
	tween.tween_property(boss_sprite, "scale", boss_sprite.scale * 0.7, 0.8)

	get_tree().create_timer(1.2).timeout.connect(func():
		battle_result_modal.show_victory(state.stage_data, gold_reward)
	)

func _handle_defeat() -> void:
	state.current_state = ArenaBase.DuelState.DEFEAT
	get_tree().create_timer(0.8).timeout.connect(func():
		battle_result_modal.show_defeat(state.stage_data)
	)

func _spawn_floating_text(text_msg: String, world_pos: Vector2, color: Color, is_crit: bool = false, scale_mul: float = 1.0) -> void:
	var ft: FloatingText = floating_text_scene.instantiate() as FloatingText
	ft.position = world_pos
	add_child(ft)
	ft.setup(text_msg, color, is_crit, scale_mul)
