class_name Enemy3D
extends Node3D

signal death_finished

@export var enemy_type: String = "goblin"  # goblin | skeleton | orc | dragon

var body_root: Node3D
var _mat_body: StandardMaterial3D
var _all_meshes: Array[MeshInstance3D] = []
var body_light: OmniLight3D

var _idle_t: float = 0.0
var _tween: Tween
var _pose: String = "idle"

func _ready() -> void:
	body_root = Node3D.new()
	add_child(body_root)
	_build_enemy()

func _process(delta: float) -> void:
	if _pose == "idle":
		_idle_t += delta
		body_root.position.y = sin(_idle_t * 1.4) * 0.04
		if body_light:
			body_light.light_energy = _get_idle_glow_base() + sin(_idle_t * 2.8) * 0.2

func _get_idle_glow_base() -> float:
	match enemy_type:
		"skeleton": return 0.6
		"dragon": return 1.2
		_: return 0.3

func _build_enemy() -> void:
	match enemy_type:
		"goblin":   _build_goblin()
		"skeleton": _build_skeleton()
		"orc":      _build_orc()
		"dragon":   _build_dragon()
		_:          _build_goblin()

# ── Monster Builders ──────────────────────────────────────────────────────────

func _make_mat(color: Color, roughness: float = 0.8, metallic: float = 0.0,
			   emit: Color = Color.BLACK, emit_strength: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	m.metallic = metallic
	if emit_strength > 0.0:
		m.emission_enabled = true
		m.emission = emit * emit_strength
	return m

func _add_mesh(shape: Mesh, mat: StandardMaterial3D, pos: Vector3,
			   rot_deg: Vector3 = Vector3.ZERO, parent: Node3D = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = shape
	mi.set_surface_override_material(0, mat)
	mi.position = pos
	mi.rotation_degrees = rot_deg
	(parent if parent else body_root).add_child(mi)
	_all_meshes.append(mi)
	return mi

func _add_sphere(radius: float, mat: StandardMaterial3D, pos: Vector3, parent: Node3D = null) -> MeshInstance3D:
	var sm := SphereMesh.new()
	sm.radius = radius
	sm.height = radius * 2.0
	return _add_mesh(sm, mat, pos, Vector3.ZERO, parent)

func _add_box(size: Vector3, mat: StandardMaterial3D, pos: Vector3,
			  rot_deg: Vector3 = Vector3.ZERO, parent: Node3D = null) -> MeshInstance3D:
	var bm := BoxMesh.new()
	bm.size = size
	return _add_mesh(bm, mat, pos, rot_deg, parent)

func _add_cylinder(r: float, h: float, mat: StandardMaterial3D, pos: Vector3,
				   rot_deg: Vector3 = Vector3.ZERO, parent: Node3D = null) -> MeshInstance3D:
	var cm := CylinderMesh.new()
	cm.top_radius = r
	cm.bottom_radius = r
	cm.height = h
	return _add_mesh(cm, mat, pos, rot_deg, parent)

func _add_light(color: Color, energy: float, range: float, pos: Vector3) -> OmniLight3D:
	body_light = OmniLight3D.new()
	body_light.light_color = color
	body_light.light_energy = energy
	body_light.omni_range = range
	body_light.position = pos
	body_root.add_child(body_light)
	return body_light

# ── Goblin ─────────────────────────────────────────────────────────────────
func _build_goblin() -> void:
	var skin  := _make_mat(Color(0.30, 0.60, 0.25), 0.85)
	var cloth := _make_mat(Color(0.45, 0.30, 0.12), 0.9)
	var eye   := _make_mat(Color(1.0, 0.8, 0.0), 0.3, 0.0, Color(1.0, 0.85, 0.0), 1.2)
	var club  := _make_mat(Color(0.35, 0.22, 0.10), 0.95)

	# Body
	_add_box(Vector3(0.55, 0.65, 0.35), skin,  Vector3(0, 0.48, 0))
	# Head – bigger ears
	_add_sphere(0.28, skin,  Vector3(0, 1.06, 0))
	_add_box(Vector3(0.08, 0.32, 0.06), skin, Vector3( 0.30, 1.08, 0))  # left ear
	_add_box(Vector3(0.08, 0.32, 0.06), skin, Vector3(-0.30, 1.08, 0))  # right ear
	# Eyes
	_add_sphere(0.065, eye, Vector3( 0.10, 1.10, 0.24))
	_add_sphere(0.065, eye, Vector3(-0.10, 1.10, 0.24))
	# Nose
	_add_sphere(0.06, skin, Vector3(0, 1.00, 0.27))
	# Loin cloth
	_add_box(Vector3(0.58, 0.18, 0.38), cloth, Vector3(0, 0.14, 0))
	# Legs
	for sx in [-1, 1]:
		_add_cylinder(0.10, 0.40, skin, Vector3(0.14*sx, -0.04, 0))
	# Club (right hand)
	_add_cylinder(0.07, 0.70, club, Vector3( 0.52, 0.52, 0), Vector3(0, 0, -20))
	_add_sphere(0.14, club, Vector3(0.52, 0.88, 0))

func _build_skeleton() -> void:
	var bone  := _make_mat(Color(0.88, 0.86, 0.72), 0.9, 0.0, Color(0.2, 0.9, 0.4), 0.35)
	var glow  := _make_mat(Color(0.3, 1.0, 0.5), 0.1, 0.0, Color(0.2, 1.0, 0.5), 2.5)
	var blade := _make_mat(Color(0.7, 0.7, 0.8), 0.4, 0.8, Color(0.4, 0.9, 0.5), 0.9)

	# Ribcage / torso
	_add_box(Vector3(0.52, 0.60, 0.22), bone, Vector3(0, 0.50, 0))
	for ry in [0.62, 0.50, 0.38, 0.26]:
		_add_box(Vector3(0.58, 0.05, 0.28), bone, Vector3(0, ry, 0))
	# Skull
	_add_sphere(0.26, bone, Vector3(0, 1.06, 0))
	# Glowing eye sockets
	_add_sphere(0.07, glow, Vector3( 0.095, 1.10, 0.20))
	_add_sphere(0.07, glow, Vector3(-0.095, 1.10, 0.20))
	_add_light(Color(0.2, 1.0, 0.5), 0.6, 1.8, Vector3(0, 1.1, 0))
	# Jawbone
	_add_box(Vector3(0.22, 0.07, 0.16), bone, Vector3(0, 0.87, 0.14))
	# Spine
	for vy in [0.45, 0.35, 0.25, 0.15, 0.05]:
		_add_sphere(0.058, bone, Vector3(0, vy, 0))
	# Legs (femur + tibia)
	for sx in [-1, 1]:
		_add_cylinder(0.065, 0.36, bone, Vector3(0.13*sx, 0.02, 0))
		_add_cylinder(0.055, 0.30, bone, Vector3(0.13*sx, -0.32, 0))
	# Bone blade
	_add_box(Vector3(0.05, 0.80, 0.10), blade, Vector3(0.52, 0.60, 0), Vector3(0, 0, -12))
	_add_box(Vector3(0.25, 0.05, 0.10), blade, Vector3(0.52, 0.22, 0))  # guard

func _build_orc() -> void:
	var skin   := _make_mat(Color(0.22, 0.38, 0.20), 0.80)
	var iron   := _make_mat(Color(0.28, 0.28, 0.30), 0.5, 0.7)
	var spike  := _make_mat(Color(0.15, 0.15, 0.16), 0.3, 0.9)
	var axe    := _make_mat(Color(0.55, 0.55, 0.58), 0.35, 0.85)

	# Massive torso
	_add_box(Vector3(0.82, 0.80, 0.44), iron,  Vector3(0, 0.58, 0))   # iron breastplate
	_add_box(Vector3(0.70, 0.70, 0.35), skin,  Vector3(0, 0.56, 0))   # flesh inset
	# Shoulders
	for sx in [-1, 1]:
		_add_sphere(0.20, iron, Vector3(0.52*sx, 0.96, 0))
		# Spikes
		for i in range(3):
			_add_cylinder(0.04, 0.18, spike, Vector3(0.52*sx + 0.05*i, 1.12 + i*0.04, 0), Vector3(20*sx, 0, 0))
	# Head – brutish
	_add_sphere(0.32, skin, Vector3(0, 1.16, 0))
	# Tusks
	for sx in [-1, 1]:
		_add_box(Vector3(0.06, 0.14, 0.06), spike, Vector3(0.12*sx, 0.92, 0.22), Vector3(20*sx, 0, 0))
	# Eyes – red glowing
	var red_eye := _make_mat(Color(1.0, 0.2, 0.0), 0.1, 0.0, Color(1.0, 0.2, 0.0), 2.0)
	_add_sphere(0.07, red_eye, Vector3( 0.11, 1.20, 0.27))
	_add_sphere(0.07, red_eye, Vector3(-0.11, 1.20, 0.27))
	_add_light(Color(1.0, 0.25, 0.0), 0.5, 1.5, Vector3(0, 1.2, 0))
	# Legs
	for sx in [-1, 1]:
		_add_cylinder(0.14, 0.50, iron, Vector3(0.21*sx, 0.05, 0))
	# Double-headed battleaxe
	_add_cylinder(0.05, 1.10, iron, Vector3(0.72, 0.60, 0), Vector3(0, 0, 0))
	for oy in [0.2, -0.2]:
		var head := BoxMesh.new()
		head.size = Vector3(0.08, 0.38, 0.30)
		_add_mesh(head, axe, Vector3(0.72, 1.12 + oy, 0))

func _build_dragon() -> void:
	var scale_m := _make_mat(Color(0.78, 0.08, 0.04), 0.5, 0.3, Color(1.0, 0.3, 0.0), 0.55)
	var underbelly := _make_mat(Color(0.85, 0.45, 0.20), 0.8)
	var horn    := _make_mat(Color(0.18, 0.14, 0.10), 0.6, 0.3)
	var eye_m   := _make_mat(Color(1.0, 0.7, 0.0), 0.05, 0.0, Color(1.0, 0.6, 0.0), 3.0)

	# Main body (large serpentine)
	_add_box(Vector3(1.10, 1.10, 0.70), scale_m, Vector3(0, 0.65, 0))
	_add_box(Vector3(0.85, 0.90, 0.60), underbelly, Vector3(0, 0.62, 0.10))
	# Neck
	_add_cylinder(0.26, 0.60, scale_m, Vector3(0, 1.48, 0))
	# Head
	_add_box(Vector3(0.65, 0.50, 0.55), scale_m, Vector3(0, 1.92, 0))
	_add_box(Vector3(0.60, 0.20, 0.55), scale_m, Vector3(0, 1.68, 0.08))  # snout
	# Horns
	for sx in [-1, 1]:
		_add_cylinder(0.06, 0.40, horn, Vector3(0.25*sx, 2.18, 0), Vector3(20*sx, 0, 30*sx))
		_add_cylinder(0.04, 0.26, horn, Vector3(0.20*sx, 2.22, 0.05), Vector3(15*sx, 10, 20*sx))
	# Eyes
	_add_sphere(0.11, eye_m, Vector3( 0.20, 1.98, 0.26))
	_add_sphere(0.11, eye_m, Vector3(-0.20, 1.98, 0.26))
	_add_light(Color(1.0, 0.5, 0.0), 1.2, 3.5, Vector3(0, 1.9, 0))
	# Wings (flat box planes, angled out)
	for sx in [-1, 1]:
		var wing := BoxMesh.new()
		wing.size = Vector3(0.06, 0.85, 1.20)
		_add_mesh(wing, scale_m, Vector3(0.90*sx, 0.95, 0), Vector3(0, 10*sx, 30*sx))
		# wing fingers
		for i in range(3):
			var wb := BoxMesh.new()
			wb.size = Vector3(0.04, 0.04, 0.50)
			_add_mesh(wb, horn, Vector3(0.90*sx, 0.95 + (i-1)*0.22, 0.60), Vector3(0, 0, 30*sx))
	# Legs
	for sx in [-1, 1]:
		_add_cylinder(0.16, 0.52, scale_m, Vector3(0.44*sx, 0.08, 0.12))
		_add_box(Vector3(0.26, 0.14, 0.40), scale_m, Vector3(0.44*sx, -0.20, 0.18))  # foot
	# Tail
	for i in range(5):
		var t := SphereMesh.new()
		var r = 0.22 - i * 0.03
		t.radius = r
		t.height = r * 2.0
		_add_mesh(t, scale_m, Vector3(0, 0.30 - i*0.14, -0.38 - i*0.22))
	# Breath fire glow
	var fire_mat := _make_mat(Color(1.0, 0.55, 0.1), 0.1, 0.0, Color(1.0, 0.4, 0.05), 4.0)
	_add_sphere(0.12, fire_mat, Vector3(0, 1.66, 0.35))

# ── Animation API ─────────────────────────────────────────────────────────────

func play_windup() -> void:
	_pose = "windup"
	if _tween: _tween.kill()
	_tween = create_tween().set_parallel(true)
	_tween.tween_property(body_root, "scale", Vector3(1.18, 1.18, 1.18), 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.tween_property(body_root, "rotation_degrees:y", randf_range(-20.0, 20.0), 0.35)
	# Red warning flash
	for mi in _all_meshes:
		var tw2 = create_tween()
		tw2.tween_interval(0.2)
		tw2.tween_callback(func():
			var flash := StandardMaterial3D.new()
			flash.albedo_color = Color(1.0, 0.3, 0.3)
			mi.set_surface_override_material(0, flash)
		)

func play_stagger() -> void:
	_pose = "stagger"
	if _tween: _tween.kill()
	# Reel backward and wobble
	_tween = create_tween().set_parallel(false)
	_tween.tween_property(body_root, "position:z", 0.5, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_tween.parallel().tween_property(body_root, "scale", Vector3(0.92, 0.92, 0.92), 0.12)
	_tween.tween_property(body_root, "position:z", 0.0, 0.20)
	_tween.parallel().tween_property(body_root, "scale", Vector3(1.0, 1.0, 1.0), 0.20)
	_tween.tween_callback(func(): _pose = "idle")

func play_strike_lunge() -> void:
	_pose = "strike"
	if _tween: _tween.kill()
	_tween = create_tween().set_parallel(false)
	_tween.tween_property(body_root, "scale", Vector3(1.0, 1.0, 1.0), 0.05)
	_tween.tween_property(body_root, "position:z", -0.8, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_tween.tween_interval(0.05)
	_tween.tween_property(body_root, "position:z", 0.0, 0.20).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_tween.tween_callback(func(): _pose = "idle")

func play_death() -> void:
	_pose = "dead"
	if _tween: _tween.kill()
	_tween = create_tween().set_parallel(true)
	_tween.tween_property(body_root, "position:y", -1.8, 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_tween.tween_property(body_root, "rotation_degrees:z", 90.0, 0.8)
	for mi in _all_meshes:
		var mat := mi.get_surface_override_material(0)
		if mat:
			mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			_tween.tween_property(mat, "albedo_color:a", 0.05, 0.8)
	_tween.chain().tween_callback(func(): death_finished.emit())

func rebuild(type: String) -> void:
	enemy_type = type
	for ch in body_root.get_children():
		ch.queue_free()
	for ch in get_children():
		if ch != body_root:
			ch.queue_free()
	_all_meshes.clear()
	if _tween:
		_tween.kill()
		_tween = null
	_pose = "idle"
	_idle_t = 0.0
	_build_enemy()
