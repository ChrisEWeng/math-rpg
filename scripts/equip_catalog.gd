class_name EquipCatalog
extends RefCounted

var equipped_armor: String = "plate"
var equipped_helmet: String = "great_helm"
var equipped_sword: String = "longsword"
var owned_armors: Array[String] = ["plate"]
var owned_helmets: Array[String] = ["great_helm"]
var owned_swords: Array[String] = ["longsword"]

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
