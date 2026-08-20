class_name Knight3D
extends Node3D

signal attack_landed
signal parry_finished

# Node groups for modular equipment
var _armor_root: Node3D
var _helmet_root: Node3D
var _sword_root: Node3D
var _shield_root: Node3D

# Animated parts
var sword_mesh: MeshInstance3D
var shield_mesh: MeshInstance3D
var sword_glow: OmniLight3D

# Materials
var _mat_armor: StandardMaterial3D
var _mat_armor_accent: StandardMaterial3D
var _mat_chain: StandardMaterial3D
var _mat_gold: StandardMaterial3D
var _mat_sword: StandardMaterial3D
var _mat_sword_guard: StandardMaterial3D
var _mat_shield: StandardMaterial3D
var _mat_plume: StandardMaterial3D
var _mat_helmet: StandardMaterial3D
var _mat_helmet_accent: StandardMaterial3D
var _mat_leather: StandardMaterial3D

# Animation state
var _pose: String = "idle"
var _idle_t: float = 0.0
var _tween: Tween

func _ready() -> void:
	_build_base_materials()
	_build_body()
	equip_armor(GameState.catalog.equipped_armor)
	equip_helmet(GameState.catalog.equipped_helmet)
	equip_sword(GameState.catalog.equipped_sword)
	set_pose("idle")

func _process(delta: float) -> void:
	if _pose == "idle":
		_idle_t += delta
		position.y = sin(_idle_t * 1.8) * 0.025
		if sword_glow:
			sword_glow.light_energy = 1.2 + sin(_idle_t * 3.5) * 0.3

# ── Materials ────────────────────────────────────────────────────────────────

func _build_base_materials() -> void:
	_mat_armor = StandardMaterial3D.new()
	_mat_armor.albedo_color = Color(0.78, 0.82, 0.92)
	_mat_armor.metallic = 0.85
	_mat_armor.roughness = 0.2

	_mat_armor_accent = StandardMaterial3D.new()
	_mat_armor_accent.albedo_color = Color(1.0, 0.82, 0.2)
	_mat_armor_accent.metallic = 1.0
	_mat_armor_accent.roughness = 0.1

	_mat_chain = StandardMaterial3D.new()
	_mat_chain.albedo_color = Color(0.55, 0.55, 0.60)
	_mat_chain.metallic = 0.9
	_mat_chain.roughness = 0.35

	_mat_gold = StandardMaterial3D.new()
	_mat_gold.albedo_color = Color(1.0, 0.82, 0.2)
	_mat_gold.metallic = 1.0
	_mat_gold.roughness = 0.1

	_mat_sword = StandardMaterial3D.new()
	_mat_sword.albedo_color = Color(0.65, 0.75, 1.0)
	_mat_sword.metallic = 0.9
	_mat_sword.roughness = 0.1
	_mat_sword.emission_enabled = true
	_mat_sword.emission = Color(0.3, 0.6, 1.0) * 2.0

	_mat_sword_guard = StandardMaterial3D.new()
	_mat_sword_guard.albedo_color = Color(1.0, 0.82, 0.2)
	_mat_sword_guard.metallic = 1.0
	_mat_sword_guard.roughness = 0.1

	_mat_shield = StandardMaterial3D.new()
	_mat_shield.albedo_color = Color(0.6, 0.7, 0.9)
	_mat_shield.metallic = 0.7
	_mat_shield.roughness = 0.3

	_mat_plume = StandardMaterial3D.new()
	_mat_plume.albedo_color = Color(0.9, 0.15, 0.15)
	_mat_plume.roughness = 0.9

	_mat_helmet = StandardMaterial3D.new()
	_mat_helmet.albedo_color = Color(0.78, 0.82, 0.92)
	_mat_helmet.metallic = 0.85
	_mat_helmet.roughness = 0.2

	_mat_helmet_accent = StandardMaterial3D.new()
	_mat_helmet_accent.albedo_color = Color(1.0, 0.82, 0.2)
	_mat_helmet_accent.metallic = 1.0
	_mat_helmet_accent.roughness = 0.1

	_mat_leather = StandardMaterial3D.new()
	_mat_leather.albedo_color = Color(0.35, 0.22, 0.10)
	_mat_leather.metallic = 0.0
	_mat_leather.roughness = 0.85

# ── Helpers ──────────────────────────────────────────────────────────────────

func _mi(mesh: Mesh, mat: StandardMaterial3D, pos: Vector3,
		 rot: Vector3 = Vector3.ZERO, parent: Node3D = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.set_surface_override_material(0, mat)
	mi.position = pos
	mi.rotation_degrees = rot
	(parent if parent else self).add_child(mi)
	return mi

func _box(size: Vector3) -> BoxMesh:
	var m := BoxMesh.new()
	m.size = size
	return m

func _cyl(r_top: float, r_bot: float, h: float) -> CylinderMesh:
	var m := CylinderMesh.new()
	m.top_radius = r_top
	m.bottom_radius = r_bot
	m.height = h
	return m

func _sphere(r: float, h: float = 0.0) -> SphereMesh:
	var m := SphereMesh.new()
	m.radius = r
	if h > 0:
		m.height = h
	return m

# ── Body (permanent, not swappable) ─────────────────────────────────────────

func _build_body() -> void:
	# Chainmail undersuit torso
	_mi(_box(Vector3(0.48, 0.68, 0.26)), _mat_chain, Vector3(0, 0.5, 0))

	# Chainmail neck
	_mi(_cyl(0.16, 0.18, 0.12), _mat_chain, Vector3(0, 0.92, 0))

	# Chainmail waist/skirt
	for side_z in [-1, 0, 1]:
		_mi(_box(Vector3(0.50, 0.22, 0.12)), _mat_chain,
			Vector3(0, 0.1, 0.08 * side_z))

	# Belt
	_mi(_box(Vector3(0.52, 0.07, 0.30)), _mat_leather, Vector3(0, 0.22, 0))
	# Belt buckle
	_mi(_box(Vector3(0.08, 0.06, 0.04)), _mat_gold, Vector3(0, 0.22, 0.16))

	# Arms (chainmail undersuit)
	for side in [-1, 1]:
		# Upper arm
		_mi(_cyl(0.085, 0.08, 0.32), _mat_chain,
			Vector3(0.32 * side, 0.72, 0), Vector3(0, 0, 18 * side))
		# Forearm
		_mi(_cyl(0.075, 0.07, 0.30), _mat_chain,
			Vector3(0.36 * side, 0.38, 0.04), Vector3(10, 0, 14 * side))
		# Gauntlet (hand)
		_mi(_box(Vector3(0.10, 0.12, 0.08)), _mat_chain,
			Vector3(0.38 * side, 0.20, 0.06))

	# Legs (chainmail undersuit)
	for side in [-1, 1]:
		# Upper leg
		_mi(_cyl(0.10, 0.095, 0.34), _mat_chain,
			Vector3(0.13 * side, -0.08, 0))
		# Lower leg
		_mi(_cyl(0.09, 0.085, 0.32), _mat_chain,
			Vector3(0.13 * side, -0.42, 0))
		# Foot
		_mi(_box(Vector3(0.12, 0.08, 0.20)), _mat_chain,
			Vector3(0.13 * side, -0.60, 0.04))

	# Shield (permanent, cosmetic changes only color)
	_shield_root = Node3D.new()
	_shield_root.position = Vector3(-0.52, 0.50, 0.0)
	add_child(_shield_root)

	shield_mesh = _mi(_box(Vector3(0.06, 0.52, 0.42)), _mat_shield, Vector3.ZERO, Vector3.ZERO, _shield_root)
	# Shield top edge (kite shape)
	_mi(_box(Vector3(0.06, 0.10, 0.30)), _mat_shield, Vector3(0, 0.31, 0), Vector3.ZERO, _shield_root)
	# Shield boss (center emblem)
	_mi(_sphere(0.06), _mat_gold, Vector3(0.04, 0.0, 0), Vector3.ZERO, _shield_root)
	# Shield cross
	_mi(_box(Vector3(0.07, 0.40, 0.04)), _mat_gold, Vector3(0.02, 0, 0), Vector3.ZERO, _shield_root)
	_mi(_box(Vector3(0.07, 0.04, 0.34)), _mat_gold, Vector3(0.02, 0, 0), Vector3.ZERO, _shield_root)

	# Sword glow (permanent)
	sword_glow = OmniLight3D.new()
	sword_glow.light_color = Color(0.4, 0.7, 1.0)
	sword_glow.light_energy = 1.2
	sword_glow.omni_range = 1.5
	sword_glow.position = Vector3(0.55, 0.52, 0)
	add_child(sword_glow)

# ── Armor ────────────────────────────────────────────────────────────────────

func equip_armor(armor_id: String) -> void:
	if _armor_root:
		_armor_root.queue_free()
	_armor_root = Node3D.new()
	add_child(_armor_root)

	# Move armor_root before shield in tree order
	move_child(_armor_root, 0)

	var data: Dictionary = GameState.catalog.COSMETIC_DATA.get(armor_id, {})
	if data.is_empty():
		_build_armor_plate()
		return

	_mat_armor.albedo_color = data.get("armor_color", Color(0.78, 0.82, 0.92))
	_mat_armor_accent.albedo_color = data.get("accent_color", Color(1.0, 0.82, 0.2))
	_mat_shield.albedo_color = _mat_armor.albedo_color.lerp(Color(0.5, 0.55, 0.65), 0.3)
	_build_armor_plate()

func _build_armor_plate() -> void:
	# Breastplate (front)
	_mi(_box(Vector3(0.54, 0.58, 0.10)), _mat_armor, Vector3(0, 0.54, 0.10), Vector3.ZERO, _armor_root)
	# Breastplate (back)
	_mi(_box(Vector3(0.54, 0.58, 0.10)), _mat_armor, Vector3(0, 0.54, -0.10), Vector3.ZERO, _armor_root)
	# Breastplate center ridge
	_mi(_box(Vector3(0.06, 0.52, 0.12)), _mat_armor_accent, Vector3(0, 0.56, 0.12), Vector3.ZERO, _armor_root)
	# Gorget (neck plate)
	_mi(_box(Vector3(0.26, 0.12, 0.20)), _mat_armor, Vector3(0, 0.88, 0), Vector3.ZERO, _armor_root)

	# Pauldrons (shoulder plates) — layered
	for side in [-1, 1]:
		# Main pauldron
		_mi(_box(Vector3(0.24, 0.16, 0.32)), _mat_armor,
			Vector3(0.38 * side, 0.82, 0), Vector3.ZERO, _armor_root)
		# Upper pauldron rim
		_mi(_box(Vector3(0.26, 0.06, 0.34)), _mat_armor_accent,
			Vector3(0.38 * side, 0.92, 0), Vector3.ZERO, _armor_root)
		# Lower pauldron plate
		_mi(_box(Vector3(0.20, 0.10, 0.28)), _mat_armor,
			Vector3(0.38 * side, 0.72, 0), Vector3.ZERO, _armor_root)
		# Spaulder spike
		_mi(_cyl(0.02, 0.04, 0.10), _mat_armor_accent,
			Vector3(0.44 * side, 0.96, 0), Vector3(0, 0, 30 * side), _armor_root)

	# Vambraces (forearm plates)
	for side in [-1, 1]:
		_mi(_cyl(0.09, 0.085, 0.28), _mat_armor,
			Vector3(0.36 * side, 0.38, 0.04), Vector3(10, 0, 14 * side), _armor_root)
		# Vambrace ridge
		_mi(_box(Vector3(0.02, 0.24, 0.02)), _mat_armor_accent,
			Vector3(0.38 * side, 0.38, 0.10), Vector3(10, 0, 14 * side), _armor_root)

	# Gauntlet plates
	for side in [-1, 1]:
		_mi(_box(Vector3(0.12, 0.14, 0.10)), _mat_armor,
			Vector3(0.38 * side, 0.20, 0.06), Vector3.ZERO, _armor_root)
		# Knuckle ridge
		_mi(_box(Vector3(0.12, 0.03, 0.04)), _mat_armor_accent,
			Vector3(0.38 * side, 0.26, 0.11), Vector3.ZERO, _armor_root)

	# Tassets (hip armor plates)
	for side_z in [-1, 0, 1]:
		_mi(_box(Vector3(0.52, 0.18, 0.12)), _mat_armor,
			Vector3(0, 0.06, 0.08 * side_z), Vector3.ZERO, _armor_root)

	# Cuisses (thigh plates)
	for side in [-1, 1]:
		_mi(_cyl(0.11, 0.105, 0.32), _mat_armor,
			Vector3(0.13 * side, -0.08, 0), Vector3.ZERO, _armor_root)
		# Cuisses ridge
		_mi(_box(Vector3(0.02, 0.28, 0.02)), _mat_armor_accent,
			Vector3(0.13 * side, -0.08, 0.10), Vector3.ZERO, _armor_root)

	# Knee cops (knee plates)
	for side in [-1, 1]:
		_mi(_sphere(0.10, 0.12), _mat_armor_accent,
			Vector3(0.13 * side, -0.24, 0.06), Vector3.ZERO, _armor_root)

	# Greaves (shin plates)
	for side in [-1, 1]:
		_mi(_cyl(0.095, 0.09, 0.30), _mat_armor,
			Vector3(0.13 * side, -0.42, 0), Vector3.ZERO, _armor_root)
		# Greave ridge
		_mi(_box(Vector3(0.02, 0.26, 0.02)), _mat_armor_accent,
			Vector3(0.13 * side, -0.42, 0.09), Vector3.ZERO, _armor_root)

	# Sabatons (foot armor)
	for side in [-1, 1]:
		_mi(_box(Vector3(0.13, 0.10, 0.22)), _mat_armor,
			Vector3(0.13 * side, -0.60, 0.04), Vector3.ZERO, _armor_root)
		# Sabaton toe cap
		_mi(_box(Vector3(0.11, 0.08, 0.06)), _mat_armor_accent,
			Vector3(0.13 * side, -0.59, 0.15), Vector3.ZERO, _armor_root)

# ── Helmet ───────────────────────────────────────────────────────────────────

func equip_helmet(helmet_id: String) -> void:
	if _helmet_root:
		_helmet_root.queue_free()
	_helmet_root = Node3D.new()
	add_child(_helmet_root)

	var data: Dictionary = GameState.catalog.COSMETIC_DATA.get(helmet_id, {})
	_mat_helmet.albedo_color = data.get("helmet_color", Color(0.78, 0.82, 0.92))
	_mat_helmet_accent.albedo_color = data.get("visor_color", Color(1.0, 0.82, 0.2))
	_mat_plume.albedo_color = data.get("plume_color", Color(0.9, 0.15, 0.15))

	match helmet_id:
		"winged_helm":
			_build_helmet_winged()
		"crown_helm":
			_build_helmet_crown()
		"open_helm":
			_build_helmet_open()
		_:
			_build_helmet_great()

func _build_helmet_great() -> void:
	# Base helm (rounded box shape)
	_mi(_box(Vector3(0.38, 0.36, 0.38)), _mat_helmet,
		Vector3(0, 1.12, 0), Vector3.ZERO, _helmet_root)
	# Top dome
	_mi(_sphere(0.21, 0.24), _mat_helmet,
		Vector3(0, 1.30, 0), Vector3.ZERO, _helmet_root)
	# Face plate
	_mi(_box(Vector3(0.34, 0.28, 0.08)), _mat_helmet,
		Vector3(0, 1.08, 0.20), Vector3.ZERO, _helmet_root)
	# Eye slits
	for side in [-1, 1]:
		_mi(_box(Vector3(0.10, 0.035, 0.10)), _mat_helmet_accent,
			Vector3(0.08 * side, 1.14, 0.22), Vector3.ZERO, _helmet_root)
	# Ventilation holes (breath guard)
	for i in range(3):
		_mi(_box(Vector3(0.04, 0.025, 0.10)), _mat_helmet,
			Vector3(0, 1.02 - i * 0.04, 0.22), Vector3.ZERO, _helmet_root)
	# Chin guard
	_mi(_box(Vector3(0.30, 0.10, 0.18)), _mat_helmet,
		Vector3(0, 0.92, 0.12), Vector3.ZERO, _helmet_root)
	# Rim
	_mi(_box(Vector3(0.40, 0.04, 0.40)), _mat_helmet_accent,
		Vector3(0, 0.94, 0), Vector3.ZERO, _helmet_root)
	# Plume
	_mi(_box(Vector3(0.06, 0.30, 0.06)), _mat_plume,
		Vector3(0, 1.48, -0.04), Vector3.ZERO, _helmet_root)
	_mi(_box(Vector3(0.05, 0.20, 0.05)), _mat_plume,
		Vector3(0, 1.60, -0.04), Vector3.ZERO, _helmet_root)
	# Cheek guards
	for side in [-1, 1]:
		_mi(_box(Vector3(0.06, 0.24, 0.22)), _mat_helmet,
			Vector3(0.20 * side, 1.06, 0.04), Vector3.ZERO, _helmet_root)

func _build_helmet_winged() -> void:
	# Open-face base
	_mi(_sphere(0.22, 0.36), _mat_helmet,
		Vector3(0, 1.12, 0), Vector3.ZERO, _helmet_root)
	# Nasal guard
	_mi(_box(Vector3(0.04, 0.18, 0.08)), _mat_helmet_accent,
		Vector3(0, 1.08, 0.24), Vector3.ZERO, _helmet_root)
	# Brow ridge
	_mi(_box(Vector3(0.36, 0.06, 0.10)), _mat_helmet_accent,
		Vector3(0, 1.18, 0.18), Vector3.ZERO, _helmet_root)
	# Rim
	_mi(_box(Vector3(0.40, 0.04, 0.40)), _mat_helmet_accent,
		Vector3(0, 0.94, 0), Vector3.ZERO, _helmet_root)
	# Wings (left and right)
	for side in [-1, 1]:
		# Wing base
		_mi(_box(Vector3(0.06, 0.08, 0.14)), _mat_helmet_accent,
			Vector3(0.22 * side, 1.20, -0.06), Vector3(0, 0, 15 * side), _helmet_root)
		# Wing middle
		_mi(_box(Vector3(0.05, 0.06, 0.18)), _mat_helmet_accent,
			Vector3(0.28 * side, 1.28, -0.10), Vector3(0, 0, 25 * side), _helmet_root)
		# Wing tip
		_mi(_box(Vector3(0.04, 0.05, 0.22)), _mat_helmet_accent,
			Vector3(0.34 * side, 1.36, -0.14), Vector3(0, 0, 35 * side), _helmet_root)
		# Wing feather details
		for i in range(3):
			_mi(_box(Vector3(0.03, 0.04, 0.14)), _mat_helmet_accent,
				Vector3(0.30 * side + 0.04 * side * i, 1.24 + i * 0.06, -0.12 - i * 0.02),
				Vector3(0, 0, 20 * side + 10 * i * side), _helmet_root)
	# Crest
	_mi(_box(Vector3(0.06, 0.20, 0.06)), _mat_plume,
		Vector3(0, 1.38, -0.06), Vector3.ZERO, _helmet_root)

func _build_helmet_crown() -> void:
	# Base helm
	_mi(_sphere(0.22, 0.36), _mat_helmet,
		Vector3(0, 1.12, 0), Vector3.ZERO, _helmet_root)
	# Face plate
	_mi(_box(Vector3(0.34, 0.26, 0.08)), _mat_helmet,
		Vector3(0, 1.08, 0.20), Vector3.ZERO, _helmet_root)
	# Eye slits
	for side in [-1, 1]:
		_mi(_box(Vector3(0.10, 0.035, 0.10)), _mat_helmet_accent,
			Vector3(0.08 * side, 1.14, 0.22), Vector3.ZERO, _helmet_root)
	# Rim
	_mi(_box(Vector3(0.40, 0.04, 0.40)), _mat_helmet_accent,
		Vector3(0, 0.94, 0), Vector3.ZERO, _helmet_root)
	# Crown points (5 golden spikes)
	for i in range(5):
		var angle: float = (i - 2) * 22.0
		var crown_x: float = sin(deg_to_rad(angle)) * 0.18
		var crown_z: float = -cos(deg_to_rad(angle)) * 0.18
		_mi(_cyl(0.015, 0.03, 0.20), _mat_helmet_accent,
			Vector3(crown_x, 1.38, crown_z), Vector3.ZERO, _helmet_root)
		# Crown point tip
		_mi(_sphere(0.025), _mat_helmet_accent,
			Vector3(crown_x, 1.50, crown_z), Vector3.ZERO, _helmet_root)
	# Crown band
	_mi(_cyl(0.21, 0.22, 0.05), _mat_helmet_accent,
		Vector3(0, 1.30, 0), Vector3.ZERO, _helmet_root)
	# Cheek guards
	for side in [-1, 1]:
		_mi(_box(Vector3(0.06, 0.24, 0.22)), _mat_helmet,
			Vector3(0.20 * side, 1.06, 0.04), Vector3.ZERO, _helmet_root)

func _build_helmet_open() -> void:
	# Skull cap
	_mi(_sphere(0.22, 0.28), _mat_helmet,
		Vector3(0, 1.16, 0), Vector3.ZERO, _helmet_root)
	# Brow band
	_mi(_box(Vector3(0.38, 0.06, 0.10)), _mat_helmet_accent,
		Vector3(0, 1.18, 0.18), Vector3.ZERO, _helmet_root)
	# Nasal guard (long)
	_mi(_box(Vector3(0.035, 0.22, 0.08)), _mat_helmet_accent,
		Vector3(0, 1.08, 0.24), Vector3.ZERO, _helmet_root)
	# Cheek guards (small)
	for side in [-1, 1]:
		_mi(_box(Vector3(0.05, 0.16, 0.16)), _mat_helmet,
			Vector3(0.18 * side, 1.06, 0.08), Vector3.ZERO, _helmet_root)
	# Rim
	_mi(_box(Vector3(0.38, 0.035, 0.38)), _mat_helmet_accent,
		Vector3(0, 0.98, 0), Vector3.ZERO, _helmet_root)
	# Small plume
	_mi(_box(Vector3(0.05, 0.18, 0.05)), _mat_plume,
		Vector3(0, 1.34, -0.04), Vector3.ZERO, _helmet_root)

# ── Sword ────────────────────────────────────────────────────────────────────

func equip_sword(sword_id: String) -> void:
	if _sword_root:
		_sword_root.queue_free()
	_sword_root = Node3D.new()
	add_child(_sword_root)

	var data: Dictionary = GameState.catalog.COSMETIC_DATA.get(sword_id, {})
	_mat_sword.albedo_color = data.get("blade_color", Color(0.65, 0.75, 1.0))
	_mat_sword_guard.albedo_color = data.get("guard_color", Color(1.0, 0.82, 0.2))
	_mat_leather.albedo_color = data.get("hilt_color", Color(0.35, 0.22, 0.10))

	var blade_size: Vector3 = data.get("blade_size", Vector3(0.045, 0.9, 0.065))
	var guard_size: Vector3 = data.get("guard_size", Vector3(0.22, 0.045, 0.06))

	match sword_id:
		"flamberge":
			_build_sword_flamberge(blade_size, guard_size)
		"rapier":
			_build_sword_rapier(blade_size, guard_size)
		"claymore":
			_build_sword_claymore(blade_size, guard_size)
		_:
			_build_sword_longsword(blade_size, guard_size)

func _build_sword_longsword(blade_size: Vector3, guard_size: Vector3) -> void:
	# Pommel
	_mi(_sphere(0.04), _mat_sword_guard,
		Vector3(0.55, 0.08, 0), Vector3.ZERO, _sword_root)
	# Grip (leather wrap)
	_mi(_cyl(0.028, 0.032, 0.20), _mat_leather,
		Vector3(0.55, 0.20, 0), Vector3.ZERO, _sword_root)
	# Grip ridges
	for i in range(4):
		_mi(_cyl(0.034, 0.034, 0.015), _mat_sword_guard,
			Vector3(0.55, 0.14 + i * 0.04, 0), Vector3.ZERO, _sword_root)
	# Crossguard
	sword_mesh = _mi(_box(blade_size), _mat_sword,
		Vector3(0.55, 0.52, 0), Vector3(0, 0, -15), _sword_root)
	_mi(_box(guard_size), _mat_sword_guard,
		Vector3(0.55, 0.32, 0), Vector3.ZERO, _sword_root)
	# Guard finials
	for side in [-1, 1]:
		_mi(_sphere(0.025), _mat_sword_guard,
			Vector3(0.55 + guard_size.x * 0.5 * side, 0.32, 0), Vector3.ZERO, _sword_root)
	# Blade fuller (groove)
	_mi(_box(Vector3(0.01, blade_size.y * 0.7, 0.005)), _mat_sword_guard,
		Vector3(0.55, 0.52 + blade_size.y * 0.1, 0.035), Vector3.ZERO, _sword_root)

func _build_sword_flamberge(blade_size: Vector3, guard_size: Vector3) -> void:
	# Same hilt as longsword
	_mi(_sphere(0.045), _mat_sword_guard,
		Vector3(0.55, 0.08, 0), Vector3.ZERO, _sword_root)
	_mi(_cyl(0.03, 0.034, 0.22), _mat_leather,
		Vector3(0.55, 0.21, 0), Vector3.ZERO, _sword_root)
	for i in range(5):
		_mi(_cyl(0.036, 0.036, 0.012), _mat_sword_guard,
			Vector3(0.55, 0.14 + i * 0.04, 0), Vector3.ZERO, _sword_root)
	# Wider crossguard
	_mi(_box(guard_size), _mat_sword_guard,
		Vector3(0.55, 0.34, 0), Vector3.ZERO, _sword_root)
	# Guard quillons (curved outward)
	for side in [-1, 1]:
		_mi(_box(Vector3(guard_size.x * 0.3, 0.03, 0.04)), _mat_sword_guard,
			Vector3(0.55 + guard_size.x * 0.4 * side, 0.34, 0),
			Vector3(0, 0, -20 * side), _sword_root)
	# Wavy blade (approximated with offset boxes)
	sword_mesh = _mi(_box(blade_size), _mat_sword,
		Vector3(0.55, 0.52, 0), Vector3(0, 0, -15), _sword_root)
	# Wave ridges along blade
	for i in range(5):
		var wave_offset: float = sin(i * 1.2) * 0.02
		_mi(_box(Vector3(blade_size.x * 1.4, 0.04, blade_size.z * 0.6)),
			_mat_sword,
			Vector3(0.55 + wave_offset, 0.38 + i * 0.14, 0),
			Vector3(0, 0, -15), _sword_root)

func _build_sword_rapier(blade_size: Vector3, guard_size: Vector3) -> void:
	# Small rounded pommel
	_mi(_sphere(0.035), _mat_sword_guard,
		Vector3(0.55, 0.10, 0), Vector3.ZERO, _sword_root)
	# Thin grip
	_mi(_cyl(0.02, 0.024, 0.22), _mat_leather,
		Vector3(0.55, 0.22, 0), Vector3.ZERO, _sword_root)
	# Swept cup guard
	_mi(_sphere(0.12, 0.08), _mat_sword_guard,
		Vector3(0.55, 0.34, 0), Vector3.ZERO, _sword_root)
	# Guard ring
	_mi(_cyl(0.13, 0.13, 0.03), _mat_sword_guard,
		Vector3(0.55, 0.34, 0), Vector3(90, 0, 0), _sword_root)
	# Thin blade
	sword_mesh = _mi(_box(blade_size), _mat_sword,
		Vector3(0.55, 0.55, 0), Vector3(0, 0, -12), _sword_root)
	# Blade tip (pointed)
	_mi(_cyl(0.001, blade_size.x * 0.5, 0.10), _mat_sword,
		Vector3(0.55, 0.55 + blade_size.y * 0.5 + 0.05, 0), Vector3(0, 0, -12), _sword_root)

func _build_sword_claymore(blade_size: Vector3, guard_size: Vector3) -> void:
	# Heavy pommel
	_mi(_sphere(0.05), _mat_sword_guard,
		Vector3(0.55, 0.06, 0), Vector3.ZERO, _sword_root)
	# Long grip (two-handed)
	_mi(_cyl(0.032, 0.036, 0.30), _mat_leather,
		Vector3(0.55, 0.22, 0), Vector3.ZERO, _sword_root)
	for i in range(6):
		_mi(_cyl(0.038, 0.038, 0.012), _mat_sword_guard,
			Vector3(0.55, 0.10 + i * 0.045, 0), Vector3.ZERO, _sword_root)
	# Large crossguard
	_mi(_box(guard_size), _mat_sword_guard,
		Vector3(0.55, 0.38, 0), Vector3.ZERO, _sword_root)
	# Guard terminals (diamond shaped)
	for side in [-1, 1]:
		_mi(_box(Vector3(0.04, 0.08, 0.04)), _mat_sword_guard,
			Vector3(0.55 + guard_size.x * 0.55 * side, 0.38, 0),
			Vector3(0, 0, 45), _sword_root)
	# Wide blade
	sword_mesh = _mi(_box(blade_size), _mat_sword,
		Vector3(0.55, 0.58, 0), Vector3(0, 0, -12), _sword_root)
	# Fuller
	_mi(_box(Vector3(0.015, blade_size.y * 0.6, 0.005)), _mat_sword_guard,
		Vector3(0.55, 0.58 + blade_size.y * 0.1, 0.042), Vector3.ZERO, _sword_root)
	# Blade tip
	_mi(_cyl(0.001, blade_size.x * 0.6, 0.12), _mat_sword,
		Vector3(0.55, 0.58 + blade_size.y * 0.5 + 0.06, 0), Vector3(0, 0, -12), _sword_root)

# ── Pose / Animation API ─────────────────────────────────────────────────────

func set_pose(pose_name: String) -> void:
	_pose = pose_name

func play_attack(target_dir: Vector3, element: String = "arcane") -> void:
	_pose = "attack"
	if _tween:
		_tween.kill()
	_tween = create_tween().set_parallel(false)
	_tween.tween_property(self, "position:z", position.z - 0.6, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_tween.tween_callback(func(): attack_landed.emit())
	_tween.tween_property(self, "position:z", 0.0, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_tween.tween_callback(func(): set_pose("idle"))

	match element:
		"fire":
			_mat_sword.emission = Color(1.0, 0.4, 0.0) * 2.5
			sword_glow.light_color = Color(1.0, 0.5, 0.1)
		"lightning":
			_mat_sword.emission = Color(0.8, 1.0, 0.2) * 3.0
			sword_glow.light_color = Color(0.9, 1.0, 0.3)
		_:
			_mat_sword.emission = Color(0.3, 0.6, 1.0) * 2.0
			sword_glow.light_color = Color(0.4, 0.7, 1.0)

func play_parry() -> void:
	_pose = "parry"
	if _tween:
		_tween.kill()
	_tween = create_tween().set_parallel(true)
	_tween.tween_property(shield_mesh, "position:z", 0.3, 0.08).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.tween_property(self, "rotation_degrees:y", -18.0, 0.08)
	_tween.chain().tween_interval(0.12)
	_tween.chain().tween_property(shield_mesh, "position:z", 0.0, 0.15)
	_tween.chain().tween_property(self, "rotation_degrees:y", 0.0, 0.15)
	_tween.chain().tween_callback(func():
		set_pose("idle")
		parry_finished.emit()
	)

func play_hurt() -> void:
	_pose = "hurt"
	if _tween:
		_tween.kill()
	_tween = create_tween().set_parallel(true)
	_tween.tween_property(self, "position:z", 0.4, 0.1)
	_tween.chain().tween_property(self, "position:z", 0.0, 0.2)
	_tween.chain().tween_callback(func(): set_pose("idle"))

func play_victory() -> void:
	_pose = "victory"
	if _tween:
		_tween.kill()
	_tween = create_tween().set_parallel(false)
	_tween.tween_property(self, "position:y", 0.7, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_tween.tween_property(self, "position:y", 0.0, 0.3).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	if sword_mesh:
		_tween.tween_property(sword_mesh, "rotation_degrees:z", -90.0, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_tween.tween_interval(0.6)
		_tween.tween_property(sword_mesh, "rotation_degrees:z", -15.0 if sword_mesh.mesh is BoxMesh else -12.0, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	_tween.tween_callback(func(): set_pose("idle"))
