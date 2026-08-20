extends Node

func _ready() -> void:
	print("--- TESTING 3D INFINITY BLADE SCENE ARCHITECTURE ---")

	# 1. Title Screen
	var ts := load("res://scenes/title_screen.tscn")
	assert(ts != null, "title_screen.tscn must load")
	var tsn: Node = ts.instantiate()
	add_child(tsn)
	print("  Title Screen scene: OK")
	tsn.queue_free()

	# 2. Dungeon Map
	var dm := load("res://scenes/dungeon_map.tscn")
	assert(dm != null, "dungeon_map.tscn must load")
	var dmn: Node = dm.instantiate()
	add_child(dmn)
	print("  Dungeon Map scene: OK")
	dmn.queue_free()

	# 3. 3D Arena scene
	var arena_res := load("res://scenes/infinity_arena_3d.tscn")
	assert(arena_res != null, "infinity_arena_3d.tscn must load")
	var arena := arena_res.instantiate() as InfinityArena3D
	add_child(arena)
	print("  InfinityArena3D scene: OK")

	# 4. Verify 3D sub-nodes exist
	assert(arena.duel_camera != null, "DuelCamera must exist")
	assert(arena.knight != null, "Knight3D must exist")
	assert(arena.enemy != null, "Enemy3D must exist")
	assert(arena.arena_env != null, "ArenaEnv must exist")
	assert(arena.infinity_hud != null, "InfinityHUD must exist")
	assert(arena.math_parry != null, "MathParryPrompt must exist")
	print("  3D sub-node references: OK")

	# 5. Enemy mesh types
	for etype in ["goblin", "skeleton", "orc", "dragon"]:
		var e := Enemy3D.new()
		e.enemy_type = etype
		add_child(e)
		assert(e._all_meshes.size() > 0, "Enemy3D must build meshes for type: " + etype)
		print("  Enemy3D '%s' mesh build: OK (%d meshes)" % [etype, e._all_meshes.size()])
		e.queue_free()

	# 7. Knight3D animations
	var knight := Knight3D.new()
	add_child(knight)
	knight.play_attack(Vector3.ZERO, "fire")
	knight.play_parry()
	knight.play_hurt()
	knight.play_victory()
	print("  Knight3D animations: OK")
	knight.queue_free()

	arena.queue_free()

	# 8. Shop
	var shop := load("res://scenes/shop_menu.tscn")
	assert(shop != null, "shop_menu.tscn must load")
	var sn: Node = shop.instantiate()
	add_child(sn)
	print("  Shop Menu scene: OK")
	sn.queue_free()

	# 9. Math Parry Prompt
	var pp := load("res://scenes/ui/math_parry_prompt.tscn")
	assert(pp != null, "math_parry_prompt.tscn must load")
	var ppn := pp.instantiate() as MathParryPrompt
	add_child(ppn)
	var prob := MathEngine.generate_problem(2)
	ppn.show_parry_prompt("Arcane Thrust", prob, 5.0)
	print("  Math Parry Prompt (Tier 2 problem): OK")
	ppn.queue_free()

	print("\nALL 3D INFINITY BLADE SCENES LOADED AND VERIFIED!")
	get_tree().quit(0)
