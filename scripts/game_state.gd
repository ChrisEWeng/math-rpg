class_name GameStateSingleton
extends Node

signal stats_changed

var player_hearts: int = 3
var player_max_hearts: int = 3
var player_gold: int = 60

var unlocked_stage: int = 1
var current_stage_id: int = 1
var current_encounter_index: int = 0
const ENCOUNTERS_PER_STAGE: int = 4

var math_streak_record: int = 0
var total_math_solved: int = 0
var total_enemies_defeated: int = 0

var equipped_armor: String = "plate"
var equipped_helmet: String = "great_helm"
var equipped_sword: String = "longsword"
var owned_armors: Array[String] = ["plate"]
var owned_helmets: Array[String] = ["great_helm"]
var owned_swords: Array[String] = ["longsword"]

var previous_rank_index: int = 0

const COSMETIC_DATA: Dictionary = {
	"plate": {
		"armor_color": Color(0.78, 0.82, 0.92),
		"accent_color": Color(1.0, 0.82, 0.2),
		"price": 0,
		"description": "Standard full plate armor.",
		"category": "armor",
	},
	"crimson_plate": {
		"armor_color": Color(0.85, 0.15, 0.12),
		"accent_color": Color(1.0, 0.82, 0.2),
		"price": 30,
		"description": "Blood-red plate with gold trim.",
		"category": "armor",
	},
	"shadow_plate": {
		"armor_color": Color(0.18, 0.18, 0.22),
		"accent_color": Color(0.3, 0.3, 0.35),
		"price": 45,
		"description": "Dark void armor. Strikes from the shadows.",
		"category": "armor",
	},
	"emerald_plate": {
		"armor_color": Color(0.15, 0.65, 0.3),
		"accent_color": Color(1.0, 0.82, 0.2),
		"price": 35,
		"description": "Nature's champion. Verdant steel.",
		"category": "armor",
	},
	"royal_plate": {
		"armor_color": Color(0.45, 0.15, 0.65),
		"accent_color": Color(0.8, 0.82, 0.88),
		"price": 50,
		"description": "Regal purple and silver. Commander's bearing.",
		"category": "armor",
	},
	"great_helm": {
		"helmet_color": Color(0.78, 0.82, 0.92),
		"visor_color": Color(1.0, 0.82, 0.2),
		"plume_color": Color(0.9, 0.15, 0.15),
		"price": 0,
		"description": "Full enclosed great helm with eye slits.",
		"category": "helmet",
	},
	"winged_helm": {
		"helmet_color": Color(0.78, 0.82, 0.92),
		"visor_color": Color(1.0, 0.82, 0.2),
		"plume_color": Color(0.9, 0.15, 0.15),
		"price": 25,
		"description": "Helm with sweeping side wings.",
		"category": "helmet",
	},
	"crown_helm": {
		"helmet_color": Color(0.78, 0.82, 0.92),
		"visor_color": Color(1.0, 0.82, 0.2),
		"plume_color": Color(0.9, 0.15, 0.15),
		"price": 40,
		"description": "Helm crowned with golden points.",
		"category": "helmet",
	},
	"open_helm": {
		"helmet_color": Color(0.78, 0.82, 0.92),
		"visor_color": Color(1.0, 0.82, 0.2),
		"plume_color": Color(0.9, 0.15, 0.15),
		"price": 15,
		"description": "Open-faced helm with nose guard.",
		"category": "helmet",
	},
	"longsword": {
		"blade_color": Color(0.65, 0.75, 1.0),
		"guard_color": Color(1.0, 0.82, 0.2),
		"hilt_color": Color(0.35, 0.22, 0.10),
		"blade_size": Vector3(0.045, 0.9, 0.065),
		"guard_size": Vector3(0.22, 0.045, 0.06),
		"price": 0,
		"description": "Standard straight-bladed longsword.",
		"category": "sword",
	},
	"flamberge": {
		"blade_color": Color(0.65, 0.75, 1.0),
		"guard_color": Color(1.0, 0.82, 0.2),
		"hilt_color": Color(0.35, 0.22, 0.10),
		"blade_size": Vector3(0.05, 1.0, 0.07),
		"guard_size": Vector3(0.24, 0.045, 0.06),
		"price": 35,
		"description": "Wavy-bladed sword of fire.",
		"category": "sword",
	},
	"rapier": {
		"blade_color": Color(0.75, 0.75, 0.85),
		"guard_color": Color(0.6, 0.65, 0.75),
		"hilt_color": Color(0.25, 0.15, 0.08),
		"blade_size": Vector3(0.025, 0.85, 0.04),
		"guard_size": Vector3(0.32, 0.035, 0.08),
		"price": 30,
		"description": "Thin thrusting blade with swept guard.",
		"category": "sword",
	},
	"claymore": {
		"blade_color": Color(0.6, 0.7, 0.95),
		"guard_color": Color(0.5, 0.55, 0.65),
		"hilt_color": Color(0.3, 0.2, 0.1),
		"blade_size": Vector3(0.06, 1.15, 0.08),
		"guard_size": Vector3(0.28, 0.05, 0.07),
		"price": 50,
		"description": "Massive two-handed greatsword.",
		"category": "sword",
	},
}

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

var sfx_players: Dictionary = {}

const STAGE_INFO = {
	1: {
		"name": "Whispering Forest",
		"enemy_name": "Goblin Scout",
		"enemy_type": "goblin",
		"bg_path": "res://assets/backgrounds/bg_forest.png",
		"sprite_path": "res://assets/sprites/enemy_goblin.png",
		"tier": 0,
		"hearts": 3,
		"gold_reward": 35,
		"description": "A nimble goblin testing your basic arithmetic!"
	},
	2: {
		"name": "Haunted Crypt",
		"enemy_name": "Skeleton Marksman",
		"enemy_type": "skeleton",
		"bg_path": "res://assets/backgrounds/bg_crypt.png",
		"sprite_path": "res://assets/sprites/enemy_skeleton.png",
		"tier": 0,
		"hearts": 4,
		"gold_reward": 60,
		"description": "An undead testing your arithmetic under pressure!"
	},
	3: {
		"name": "Orc Stronghold",
		"enemy_name": "Orc Warlord",
		"enemy_type": "orc",
		"bg_path": "res://assets/backgrounds/bg_fortress.png",
		"sprite_path": "res://assets/sprites/enemy_orc.png",
		"tier": 1,
		"hearts": 5,
		"gold_reward": 110,
		"description": "A hulking brute demanding product & quotient mastery!"
	},
	4: {
		"name": "Dragon's Peak",
		"enemy_name": "Ignis the Crimson Dragon",
		"enemy_type": "dragon",
		"bg_path": "res://assets/backgrounds/bg_dragon.png",
		"sprite_path": "res://assets/sprites/enemy_dragon.png",
		"tier": 1,
		"hearts": 8,
		"gold_reward": 300,
		"description": "The mythical dragon guarded by multiplication & division!"
	}
}

const STAGE_ENCOUNTERS: Dictionary = {
	1: [
		{ "enemy_name": "Goblin Scout",    "enemy_type": "goblin", "hearts": 2, "gold_reward": 8,  "description": "A skittish goblin testing your reflexes!" },
		{ "enemy_name": "Goblin Shaman",   "enemy_type": "goblin", "hearts": 3, "gold_reward": 12, "description": "An arcane goblin channeling dark math!" },
		{ "enemy_name": "Forest Wolf",     "enemy_type": "goblin", "hearts": 3, "gold_reward": 15, "description": "A vicious wolf guarding the deep forest!" },
		{ "enemy_name": "Forest Troll",    "enemy_type": "orc",    "hearts": 5, "gold_reward": 35, "description": "The mighty troll ruler of the Whispering Forest!" },
	],
	2: [
		{ "enemy_name": "Skeleton Scout",  "enemy_type": "skeleton", "hearts": 3, "gold_reward": 15, "description": "A rattling bones patrol in the crypt!" },
		{ "enemy_name": "Skeleton Archer", "enemy_type": "skeleton", "hearts": 4, "gold_reward": 20, "description": "An undead marksman with deadly accuracy!" },
		{ "enemy_name": "Crypt Wraith",    "enemy_type": "skeleton", "hearts": 4, "gold_reward": 25, "description": "A ghostly wraith haunting the catacombs!" },
		{ "enemy_name": "Lich King",       "enemy_type": "skeleton", "hearts": 6, "gold_reward": 60, "description": "The undead sorcerer king of the Haunted Crypt!" },
	],
	3: [
		{ "enemy_name": "Orc Grunt",       "enemy_type": "orc", "hearts": 4, "gold_reward": 25, "description": "A brute force orc wielding a crude axe!" },
		{ "enemy_name": "Orc Berserker",   "enemy_type": "orc", "hearts": 5, "gold_reward": 30, "description": "A raging berserker in blood-soaked armor!" },
		{ "enemy_name": "Orc Shaman",      "enemy_type": "orc", "hearts": 5, "gold_reward": 35, "description": "An orc mystic wielding bone arithmetic!" },
		{ "enemy_name": "Orc Warlord",     "enemy_type": "orc", "hearts": 7, "gold_reward": 110, "description": "The supreme warlord of the Orc Stronghold!" },
	],
	4: [
		{ "enemy_name": "Wyvern",          "enemy_type": "dragon", "hearts": 5, "gold_reward": 40, "description": "A swift wyvern patrolling the volcanic skies!" },
		{ "enemy_name": "Drake",           "enemy_type": "dragon", "hearts": 5, "gold_reward": 50, "description": "An armored drake guarding the mountain pass!" },
		{ "enemy_name": "Fire Elemental",  "enemy_type": "dragon", "hearts": 6, "gold_reward": 60, "description": "A living inferno of molten math!" },
		{ "enemy_name": "Ignis the Crimson Dragon", "enemy_type": "dragon", "hearts": 8, "gold_reward": 300, "description": "The legendary dragon of Dragon's Peak!" },
	],
}

func get_encounter_data(stage_id: int, encounter_idx: int) -> Dictionary:
	var encounters: Array = STAGE_ENCOUNTERS.get(stage_id, [])
	if encounter_idx >= 0 and encounter_idx < encounters.size():
		var enc: Dictionary = encounters[encounter_idx]
		var stage_info: Dictionary = STAGE_INFO.get(stage_id, STAGE_INFO[1])
		return {
			"enemy_name": enc.get("enemy_name", "Unknown"),
			"enemy_type": enc.get("enemy_type", "goblin"),
			"hearts": enc.get("hearts", 3),
			"gold_reward": enc.get("gold_reward", 10),
			"description": enc.get("description", ""),
			"bg_path": stage_info.get("bg_path", ""),
			"sprite_path": stage_info.get("sprite_path", ""),
			"tier": stage_info.get("tier", 0),
			"name": stage_info.get("name", ""),
			"is_boss": (encounter_idx == ENCOUNTERS_PER_STAGE - 1),
		}
	return STAGE_INFO.get(stage_id, STAGE_INFO[1])

func _ready() -> void:
	_init_sfx()

func _init_sfx() -> void:
	var sfx_list = ["hit", "crit", "correct", "wrong", "victory", "slash", "heal"]
	for sfx in sfx_list:
		var stream = load("res://assets/audio/%s.wav" % sfx)
		if stream:
			var p = AudioStreamPlayer.new()
			p.stream = stream
			p.volume_db = -4.0
			add_child(p)
			sfx_players[sfx] = p

func play_sfx(sfx_name: String) -> void:
	if sfx_players.has(sfx_name):
		sfx_players[sfx_name].play()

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

func complete_stage(stage_id: int) -> void:
	total_enemies_defeated += 1
	if stage_id >= unlocked_stage and unlocked_stage < 4:
		unlocked_stage = stage_id + 1

func is_final_encounter() -> bool:
	return current_encounter_index >= ENCOUNTERS_PER_STAGE - 1

func lose_heart() -> bool:
	player_hearts = maxi(0, player_hearts - 1)
	stats_changed.emit()
	return player_hearts <= 0

func get_hearts_display() -> String:
	return "❤️".repeat(player_hearts) + "🖤".repeat(player_max_hearts - player_hearts)

func get_enemy_hearts_display(current: int, maximum: int) -> String:
	return "❤️".repeat(current) + "🖤".repeat(maximum - current)
