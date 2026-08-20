class_name StageDirectory
extends RefCounted

var current_stage_id: int = 1
var current_encounter_index: int = 0

const ENCOUNTERS_PER_STAGE: int = 4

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

var unlocked_stage: int = 1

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

func advance_encounter() -> bool:
	current_encounter_index += 1
	if current_encounter_index < ENCOUNTERS_PER_STAGE:
		return true
	current_encounter_index = 0
	if current_stage_id < 4:
		current_stage_id += 1
		return true
	return false

func is_final_encounter() -> bool:
	return current_encounter_index >= ENCOUNTERS_PER_STAGE - 1
