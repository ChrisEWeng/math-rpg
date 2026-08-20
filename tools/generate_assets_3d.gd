## Tool run by editor, generates 3D mesh assets for Math RPG 3D conversion.
## Run via: Project > Tools > Generate 3D Assets (or attach to scene and run once)
extends EditorScript

const OUT_DIR := "res://assets/meshes/"
const MAT_DIR := "res://assets/materials/"

func _run() -> void:
	DirAccess.make_dir_recursive_absolute("res://assets/meshes")
	DirAccess.make_dir_recursive_absolute("res://assets/materials")
	DirAccess.make_dir_recursive_absolute("res://assets/textures_3d")
	print("=== 3D Asset Generator ===")
	_generate_materials()
	print("Done. Reimport project to register assets.")

func _generate_materials() -> void:
	# Knight armor material - silver/gold
	var knight_mat := StandardMaterial3D.new()
	knight_mat.albedo_color = Color(0.78, 0.82, 0.92)
	knight_mat.metallic = 0.85
	knight_mat.roughness = 0.2
	ResourceSaver.save(knight_mat, MAT_DIR + "mat_knight_armor.tres")
	
	# Knight accent gold
	var knight_gold := StandardMaterial3D.new()
	knight_gold.albedo_color = Color(1.0, 0.82, 0.2)
	knight_gold.metallic = 1.0
	knight_gold.roughness = 0.1
	ResourceSaver.save(knight_gold, MAT_DIR + "mat_knight_gold.tres")

	# Knight sword - glowing blue rune
	var sword_mat := StandardMaterial3D.new()
	sword_mat.albedo_color = Color(0.65, 0.75, 1.0)
	sword_mat.metallic = 0.9
	sword_mat.roughness = 0.1
	sword_mat.emission_enabled = true
	sword_mat.emission = Color(0.3, 0.6, 1.0) * 1.8
	ResourceSaver.save(sword_mat, MAT_DIR + "mat_sword_arcane.tres")
	
	# Knight shield
	var shield_mat := StandardMaterial3D.new()
	shield_mat.albedo_color = Color(0.6, 0.7, 0.9)
	shield_mat.metallic = 0.7
	shield_mat.roughness = 0.3
	ResourceSaver.save(shield_mat, MAT_DIR + "mat_shield.tres")

	# Goblin - mossy green skin
	var goblin_mat := StandardMaterial3D.new()
	goblin_mat.albedo_color = Color(0.3, 0.6, 0.25)
	goblin_mat.roughness = 0.85
	ResourceSaver.save(goblin_mat, MAT_DIR + "mat_goblin.tres")
	
	# Skeleton - pale bone
	var skeleton_mat := StandardMaterial3D.new()
	skeleton_mat.albedo_color = Color(0.9, 0.88, 0.75)
	skeleton_mat.roughness = 0.9
	skeleton_mat.emission_enabled = true
	skeleton_mat.emission = Color(0.2, 0.9, 0.4) * 0.4
	ResourceSaver.save(skeleton_mat, MAT_DIR + "mat_skeleton.tres")
	
	# Orc - dark grey-green armor skin
	var orc_mat := StandardMaterial3D.new()
	orc_mat.albedo_color = Color(0.22, 0.38, 0.2)
	orc_mat.roughness = 0.75
	ResourceSaver.save(orc_mat, MAT_DIR + "mat_orc.tres")
	
	# Dragon - crimson red scales
	var dragon_mat := StandardMaterial3D.new()
	dragon_mat.albedo_color = Color(0.8, 0.1, 0.05)
	dragon_mat.metallic = 0.3
	dragon_mat.roughness = 0.5
	dragon_mat.emission_enabled = true
	dragon_mat.emission = Color(1.0, 0.3, 0.0) * 0.5
	ResourceSaver.save(dragon_mat, MAT_DIR + "mat_dragon.tres")

	# Floor - dark stone
	var floor_mat := StandardMaterial3D.new()
	floor_mat.albedo_color = Color(0.18, 0.16, 0.14)
	floor_mat.roughness = 0.9
	floor_mat.metallic = 0.05
	ResourceSaver.save(floor_mat, MAT_DIR + "mat_stone_floor.tres")
	
	# Pillar stone
	var pillar_mat := StandardMaterial3D.new()
	pillar_mat.albedo_color = Color(0.22, 0.2, 0.18)
	pillar_mat.roughness = 0.85
	ResourceSaver.save(pillar_mat, MAT_DIR + "mat_pillar.tres")
	
	# Torch flame - emissive orange
	var flame_mat := StandardMaterial3D.new()
	flame_mat.albedo_color = Color(1.0, 0.55, 0.1)
	flame_mat.emission_enabled = true
	flame_mat.emission = Color(1.0, 0.4, 0.05) * 3.0
	flame_mat.flags_unshaded = true
	ResourceSaver.save(flame_mat, MAT_DIR + "mat_flame.tres")
	
	# Lava pool
	var lava_mat := StandardMaterial3D.new()
	lava_mat.albedo_color = Color(1.0, 0.35, 0.0)
	lava_mat.emission_enabled = true
	lava_mat.emission = Color(1.0, 0.3, 0.0) * 2.5
	ResourceSaver.save(lava_mat, MAT_DIR + "mat_lava.tres")

	print("Materials generated.")
