class_name ArenaBase
extends RefCounted

enum DuelState {
	IDLE_WAIT,
	MONSTER_WINDUP,
	PARRY_CLASH,
	MONSTER_STRIKE,
	VICTORY,
	DEFEAT
}

var stage_data: Dictionary = {}
var boss_max_hearts: int = 3
var boss_current_hearts: int = 3
var current_state: DuelState = DuelState.IDLE_WAIT
var current_streak: int = 0
var current_multiplier: float = 1.0
var current_element: String = "arcane"
var idle_wait_timer: float = 1.5
var last_eval: Dictionary = {}

var battle_result_modal: BattleResultModal
var parry_resolved_callback: Callable
var reinit_callback: Callable

func setup_result_modal(modal: BattleResultModal) -> void:
	battle_result_modal = modal
	modal.visible = false
	modal.next_stage_requested.connect(_on_next_stage)
	modal.return_to_map_requested.connect(_on_return_to_map)
	modal.retry_requested.connect(_on_retry)
	modal.open_shop_requested.connect(_on_open_shop)

func init_duel_base(stage_id: int, encounter_idx: int = 0) -> void:
	GameState.stages.current_stage_id = stage_id
	GameState.stages.current_encounter_index = encounter_idx
	GameState.profile.snapshot_rank()
	stage_data = GameState.stages.get_encounter_data(stage_id, encounter_idx)
	boss_max_hearts = stage_data.get("hearts", 3)
	boss_current_hearts = boss_max_hearts
	current_streak = 0
	current_multiplier = 1.0
	current_element = "arcane"
	current_state = DuelState.IDLE_WAIT
	idle_wait_timer = 1.5

func _trigger_state(new_state: DuelState) -> void:
	current_state = new_state
	match new_state:
		DuelState.IDLE_WAIT:
			idle_wait_timer = randf_range(1.2, 2.0)

func eval_parry(is_correct: bool, time_spent: float, time_limit: float) -> Dictionary:
	last_eval = CombatEvaluator.evaluate_combat_outcome(10, is_correct, time_spent, time_limit, current_streak)
	current_streak = last_eval["new_streak"]
	current_multiplier = last_eval["multiplier"]
	current_element = last_eval["element"]
	GameState.profile.record_math_result(is_correct, current_streak)
	return last_eval

func on_parry_resolved(is_correct: bool, time_spent: float, time_limit: float, _problem: Dictionary) -> void:
	if current_state != DuelState.MONSTER_WINDUP:
		return
	if parry_resolved_callback.is_valid():
		parry_resolved_callback.call(is_correct, time_spent, time_limit, _problem)

func _on_next_stage() -> void:
	battle_result_modal.visible = false
	GameState.stages.current_encounter_index += 1
	if GameState.stages.current_encounter_index < GameState.stages.ENCOUNTERS_PER_STAGE:
		reinit_callback.call(GameState.stages.current_stage_id, GameState.stages.current_encounter_index)
	elif GameState.stages.current_stage_id < 4:
		GameState.stages.current_stage_id += 1
		GameState.stages.current_encounter_index = 0
		reinit_callback.call(GameState.stages.current_stage_id, 0)
	else:
		SceneManager.change_scene("res://scenes/dungeon_map.tscn")

func _on_retry() -> void:
	battle_result_modal.visible = false
	GameState.profile.player_hearts = GameState.profile.player_max_hearts
	GameState.stats_changed.emit()
	reinit_callback.call(GameState.stages.current_stage_id, GameState.stages.current_encounter_index)

func _on_return_to_map() -> void:
	SceneManager.change_scene("res://scenes/dungeon_map.tscn")

func _on_open_shop() -> void:
	SceneManager.change_scene("res://scenes/shop_menu.tscn")
