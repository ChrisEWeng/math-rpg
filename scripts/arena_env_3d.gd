## ArenaEnv3D – Procedurally builds the 3D dungeon arena environment.
## Spawns floor, pillars, torchlights, environmental fog, and stage-specific accents.
class_name ArenaEnv3D
extends Node3D

var stage_id: int = 1

var _torches: Array[OmniLight3D] = []
var _torch_t: float = 0.0

func _ready() -> void:
	_build_arena()

func _process(delta: float) -> void:
	# Flicker torches
	_torch_t += delta
	for i in range(_torches.size()):
		var base_e: float = 3.0
		var flicker = sin(_torch_t * 8.0 + i * 2.3) * 0.5 + cos(_torch_t * 13.1 + i) * 0.3
		_torches[i].light_energy = base_e + flicker

func configure(sid: int) -> void:
	stage_id = sid
	# Clear existing children except DirectionalLight and WorldEnvironment
	for child in get_children():
		if not (child is DirectionalLight3D or child is WorldEnvironment):
			child.queue_free()
	_torches.clear()
	_build_arena()

func _build_arena() -> void:
	_build_floor()
	_build_back_wall()
	_build_pillars()
	_build_ceiling_beams()
	_build_torches()
	_build_stage_accents()

func _make_mat(color: Color, rough: float = 0.88, metallic: float = 0.0,
			   emit: Color = Color.BLACK, emit_s: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rough
	m.metallic = metallic
	if emit_s > 0.0:
		m.emission_enabled = true
		m.emission = emit * emit_s
	return m

func _add_mesh_node(mesh: Mesh, mat: StandardMaterial3D, pos: Vector3,
					rot_deg: Vector3 = Vector3.ZERO, scl: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.set_surface_override_material(0, mat)
	mi.position = pos
	mi.rotation_degrees = rot_deg
	mi.scale = scl
	add_child(mi)
	return mi

func _build_floor() -> void:
	var floor_colors := {
		1: Color(0.18, 0.17, 0.14),  # Forest stone
		2: Color(0.12, 0.12, 0.14),  # Crypt dark
		3: Color(0.16, 0.14, 0.12),  # Fortress iron
		4: Color(0.24, 0.10, 0.05)   # Volcanic rock
	}
	var fc = floor_colors.get(stage_id, Color(0.18, 0.17, 0.14))
	var mat := _make_mat(fc, 0.92, 0.05)
	
	var bm := BoxMesh.new()
	bm.size = Vector3(18.0, 0.3, 14.0)
	_add_mesh_node(bm, mat, Vector3(0, -0.15, 0))
	
	# Flagstone pattern - slightly raised slabs
	for gx in range(-3, 4):
		for gz in range(-2, 3):
			var slab := BoxMesh.new()
			slab.size = Vector3(2.28, 0.05, 2.28)
			var slab_mat := _make_mat(fc.lightened(randf_range(-0.04, 0.04)), 0.95)
			_add_mesh_node(slab, slab_mat, Vector3(gx * 2.4, 0.0, gz * 2.4))

func _build_back_wall() -> void:
	var wall_colors := {
		1: Color(0.22, 0.30, 0.18),  # Forest: mossy stone
		2: Color(0.10, 0.10, 0.13),  # Crypt: dark stone
		3: Color(0.25, 0.22, 0.20),  # Fortress: iron block
		4: Color(0.30, 0.10, 0.06)   # Dragon: volcanic
	}
	var wc = wall_colors.get(stage_id, Color(0.22, 0.22, 0.20))
	var mat := _make_mat(wc, 0.9, 0.04)
	
	var bm := BoxMesh.new()
	bm.size = Vector3(18.0, 9.0, 0.5)
	_add_mesh_node(bm, mat, Vector3(0, 4.5, -7.0))
	
	# Side walls
	var sm := BoxMesh.new()
	sm.size = Vector3(0.5, 9.0, 14.0)
	_add_mesh_node(sm, mat, Vector3(-9.0, 4.5, 0.0))
	var sm2 := BoxMesh.new()
	sm2.size = Vector3(0.5, 9.0, 14.0)
	_add_mesh_node(sm2, mat, Vector3(9.0, 4.5, 0.0))

func _build_pillars() -> void:
	var pil_mat := _make_mat(Color(0.20, 0.19, 0.17), 0.88, 0.06)
	var cap_mat := _make_mat(Color(0.28, 0.26, 0.22), 0.75, 0.12)
	
	var pillar_positions := [
		Vector3(-5.5, 0, -5.0), Vector3( 5.5, 0, -5.0),
		Vector3(-5.5, 0,  1.5), Vector3( 5.5, 0,  1.5)
	]
	for pp in pillar_positions:
		# Shaft
		var cm := CylinderMesh.new()
		cm.top_radius = 0.28
		cm.bottom_radius = 0.30
		cm.height = 7.5
		_add_mesh_node(cm, pil_mat, pp + Vector3(0, 3.75, 0))
		# Capital (top cap)
		var cap := BoxMesh.new()
		cap.size = Vector3(0.78, 0.30, 0.78)
		_add_mesh_node(cap, cap_mat, pp + Vector3(0, 7.65, 0))
		# Base
		var base := BoxMesh.new()
		base.size = Vector3(0.72, 0.22, 0.72)
		_add_mesh_node(base, cap_mat, pp + Vector3(0, 0.11, 0))

func _build_ceiling_beams() -> void:
	var beam_mat := _make_mat(Color(0.16, 0.13, 0.10), 0.88)
	for bx in [-3.0, 0.0, 3.0]:
		var bm := BoxMesh.new()
		bm.size = Vector3(0.35, 0.35, 14.0)
		_add_mesh_node(bm, beam_mat, Vector3(bx, 8.2, 0.0))

func _build_torches() -> void:
	var torch_positions := [
		Vector3(-5.1, 4.2, -6.6), Vector3( 5.1, 4.2, -6.6),
		Vector3(-8.6, 4.2,  0.0), Vector3( 8.6, 4.2,  0.0)
	]
	var bracket_mat := _make_mat(Color(0.25, 0.20, 0.15), 0.5, 0.7)
	var flame_mat   := _make_mat(Color(1.0, 0.55, 0.1), 0.05, 0.0, Color(1.0, 0.4, 0.05), 4.0)
	
	for tp in torch_positions:
		# Wall bracket
		var bm := BoxMesh.new()
		bm.size = Vector3(0.10, 0.08, 0.28)
		_add_mesh_node(bm, bracket_mat, tp + Vector3(0, 0, 0.14))
		# Torch stick
		var cm := CylinderMesh.new()
		cm.top_radius = 0.03
		cm.bottom_radius = 0.035
		cm.height = 0.30
		_add_mesh_node(cm, bracket_mat, tp + Vector3(0, 0.15, 0))
		# Flame glow mesh
		var fs := SphereMesh.new()
		fs.radius = 0.10
		fs.height = 0.18
		_add_mesh_node(fs, flame_mat, tp + Vector3(0, 0.35, 0))
		# Point light
		var light := OmniLight3D.new()
		light.light_color = Color(1.0, 0.65, 0.25)
		light.light_energy = 3.0
		light.omni_range = 6.0
		light.omni_attenuation = 1.2
		light.position = tp + Vector3(0, 0.4, 0)
		add_child(light)
		_torches.append(light)

func _build_stage_accents() -> void:
	match stage_id:
		1: _accent_forest()
		2: _accent_crypt()
		3: _accent_fortress()
		4: _accent_dragon()

func _accent_forest() -> void:
	# Vine clusters on back wall
	var vine_mat := _make_mat(Color(0.15, 0.45, 0.12), 0.95)
	for i in range(6):
		var bm := BoxMesh.new()
		bm.size = Vector3(0.12, randf_range(0.8, 2.2), 0.10)
		_add_mesh_node(bm, vine_mat, Vector3(randf_range(-7.0, 7.0), randf_range(1.0, 4.0), -6.72))
	# Mossy stone slabs on floor sides
	var moss_mat := _make_mat(Color(0.22, 0.50, 0.18), 0.9)
	for i in range(4):
		var bm2 := BoxMesh.new()
		bm2.size = Vector3(randf_range(0.4, 1.0), 0.06, randf_range(0.4, 0.9))
		_add_mesh_node(bm2, moss_mat, Vector3(randf_range(-8.0, -5.0), 0.02, randf_range(-5.0, 4.0)))

func _accent_crypt() -> void:
	# Coffins along the walls
	var coffin_mat := _make_mat(Color(0.14, 0.12, 0.10), 0.88)
	for i in range(3):
		var bm := BoxMesh.new()
		bm.size = Vector3(0.70, 0.40, 1.80)
		_add_mesh_node(bm, coffin_mat, Vector3(-7.8 + i*0.2, 0.20, -3.0 + i*2.2), Vector3(0, 15.0 * (1 if i % 2 == 0 else -1), 0))
	# Glowing runes on wall
	var rune_mat := _make_mat(Color(0.2, 1.0, 0.5), 0.1, 0.0, Color(0.15, 1.0, 0.5), 3.0)
	for i in range(4):
		var rm := BoxMesh.new()
		rm.size = Vector3(0.20, 0.28, 0.04)
		_add_mesh_node(rm, rune_mat, Vector3(-4.5 + i*3.0, 2.8, -6.72))
	# Green glow
	var glow := OmniLight3D.new()
	glow.light_color = Color(0.2, 1.0, 0.5)
	glow.light_energy = 0.8
	glow.omni_range = 8.0
	glow.position = Vector3(0, 2.0, -3.0)
	add_child(glow)

func _accent_fortress() -> void:
	# Iron cage / jail bars
	var bar_mat := _make_mat(Color(0.25, 0.25, 0.27), 0.3, 0.9)
	for bi in range(5):
		var bm := CylinderMesh.new()
		bm.top_radius = 0.04
		bm.bottom_radius = 0.04
		bm.height = 5.0
		_add_mesh_node(bm, bar_mat, Vector3(-7.5 + bi * 0.5, 2.5, -6.5))
	# Sword rack on wall
	var sword_mat := _make_mat(Color(0.65, 0.65, 0.70), 0.2, 0.9)
	for si in range(3):
		var sm := BoxMesh.new()
		sm.size = Vector3(0.04, 0.9, 0.07)
		_add_mesh_node(sm, sword_mat, Vector3(5.0 + si * 0.4, 2.0, -6.65), Vector3(20.0, 0, 0))
	# Chain link (decorative)
	var chain_mat := _make_mat(Color(0.30, 0.28, 0.25), 0.4, 0.8)
	for ci in range(8):
		var cm := CylinderMesh.new()
		cm.top_radius = 0.05
		cm.bottom_radius = 0.05
		cm.height = 0.22
		_add_mesh_node(cm, chain_mat, Vector3(-3.0, 5.8 - ci * 0.28, -5.5), Vector3(0, ci * 45.0, 0))

func _accent_dragon() -> void:
	# Lava pool glow
	var lava_mat := _make_mat(Color(1.0, 0.35, 0.0), 0.2, 0.0, Color(1.0, 0.3, 0.0), 3.0)
	var disk := CylinderMesh.new()
	disk.top_radius = 2.2
	disk.bottom_radius = 2.4
	disk.height = 0.18
	_add_mesh_node(disk, lava_mat, Vector3(-7.0, 0.04, -4.0))
	
	var lava_light := OmniLight3D.new()
	lava_light.light_color = Color(1.0, 0.4, 0.0)
	lava_light.light_energy = 2.5
	lava_light.omni_range = 7.0
	lava_light.position = Vector3(-7.0, 0.5, -4.0)
	add_child(lava_light)
	
	# Volcanic rocks / boulders
	var rock_mat := _make_mat(Color(0.20, 0.08, 0.04), 0.85)
	for i in range(6):
		var sm := SphereMesh.new()
		sm.radius = randf_range(0.18, 0.55)
		sm.height = sm.radius * 1.6
		_add_mesh_node(sm, rock_mat, Vector3(randf_range(-8.5, 8.5), sm.radius * 0.5, randf_range(-6.5, -3.5)))
	
	# Skull trophies on pillars
	var skull_mat := _make_mat(Color(0.88, 0.80, 0.65), 0.88)
	for sx in [-5.5, 5.5]:
		var spm := SphereMesh.new()
		spm.radius = 0.20
		spm.height = 0.28
		_add_mesh_node(spm, skull_mat, Vector3(sx, 7.8, -5.0))
