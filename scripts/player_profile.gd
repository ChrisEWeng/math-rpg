class_name PlayerProfile
extends RefCounted

signal stats_changed

var player_hearts: int = 3
var player_max_hearts: int = 3
var player_gold: int = 60

var math_streak_record: int = 0
var total_math_solved: int = 0
var total_enemies_defeated: int = 0

var previous_rank_index: int = 0

const RANK_TABLE: Array[Dictionary] = [
	{ "title": "Novice",        "required": 0,   "color": Color(0.7, 0.7, 0.7) },
	{ "title": "Apprentice",    "required": 10,  "color": Color(0.4, 0.9, 0.4) },
	{ "title": "Journeyman",    "required": 30,  "color": Color(0.3, 0.7, 1.0) },
	{ "title": "Scholar",       "required": 60,  "color": Color(0.9, 0.7, 0.2) },
	{ "title": "Warrior Monk",  "required": 100, "color": Color(0.9, 0.4, 0.9) },
	{ "title": "Arcane Knight", "required": 160, "color": Color(1.0, 0.5, 0.15) },
	{ "title": "Grandmaster",   "required": 250, "color": Color(1.0, 0.85, 0.2) },
	{ "title": "Math Paladin",  "required": 400, "color": Color(0.6, 0.3, 1.0) },
]

func get_rank() -> Dictionary:
	var rank: Dictionary = RANK_TABLE[0]
	for r in RANK_TABLE:
		if total_math_solved >= r["required"]:
			rank = r
		else:
			break
	return rank

func get_rank_index() -> int:
	for i in range(RANK_TABLE.size() - 1, -1, -1):
		if total_math_solved >= RANK_TABLE[i]["required"]:
			return i
	return 0

func get_rank_title() -> String:
	return get_rank()["title"]

func get_rank_color() -> Color:
	return get_rank()["color"]

func get_next_rank() -> Dictionary:
	var idx := get_rank_index()
	if idx < RANK_TABLE.size() - 1:
		return RANK_TABLE[idx + 1]
	return RANK_TABLE[idx]

func get_rank_progress() -> float:
	var idx := get_rank_index()
	if idx >= RANK_TABLE.size() - 1:
		return 1.0
	var current_req: int = RANK_TABLE[idx]["required"]
	var next_req: int = RANK_TABLE[idx + 1]["required"]
	if next_req == current_req:
		return 1.0
	return clampf(float(total_math_solved - current_req) / float(next_req - current_req), 0.0, 1.0)

func snapshot_rank() -> void:
	previous_rank_index = get_rank_index()

func did_rank_up() -> bool:
	return get_rank_index() > previous_rank_index

func add_gold(amount: int) -> void:
	player_gold += amount
	stats_changed.emit()

func record_math_result(is_correct: bool, current_streak: int) -> void:
	if is_correct:
		total_math_solved += 1
		if current_streak > math_streak_record:
			math_streak_record = current_streak

func complete_stage(stage_id: int, unlocked_stage: int) -> int:
	total_enemies_defeated += 1
	if stage_id >= unlocked_stage and unlocked_stage < 4:
		return stage_id + 1
	return unlocked_stage

func lose_heart() -> bool:
	player_hearts = maxi(0, player_hearts - 1)
	stats_changed.emit()
	return player_hearts <= 0

func get_hearts_display() -> String:
	return "❤️".repeat(player_hearts) + "🖤".repeat(player_max_hearts - player_hearts)

func get_enemy_hearts_display(current: int, maximum: int) -> String:
	return "❤️".repeat(current) + "🖤".repeat(maximum - current)
