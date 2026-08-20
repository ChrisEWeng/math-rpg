extends SceneTree

func _init() -> void:
	print("--- TESTING INDEPENDENT SCENE ARCHITECTURE ---")
	
	# 1. Test Title Screen Scene Loading
	var title_scene = load("res://scenes/title_screen.tscn")
	assert(title_scene != null, "Title screen scene must load")
	var title_node = title_scene.instantiate()
	assert(title_node is TitleScreen, "Title screen must instantiate TitleScreen class")
	print("  Title Screen scene: OK")
	
	# 2. Test Dungeon Map Scene Loading
	var map_scene = load("res://scenes/dungeon_map.tscn")
	assert(map_scene != null, "Dungeon map scene must load")
	var map_node = map_scene.instantiate()
	assert(map_node is DungeonMap, "Dungeon map must instantiate DungeonMap class")
	print("  Dungeon Map scene: OK")
	
	# 3. Test Battle Arena Scene Loading
	var battle_scene = load("res://scenes/battle_arena.tscn")
	assert(battle_scene != null, "Battle arena scene must load")
	var battle_node = battle_scene.instantiate()
	assert(battle_node is BattleArena, "Battle arena must instantiate BattleArena class")
	print("  Battle Arena scene: OK")
	
	# 4. Test Shop Menu Scene Loading
	var shop_scene = load("res://scenes/shop_menu.tscn")
	assert(shop_scene != null, "Shop menu scene must load")
	var shop_node = shop_scene.instantiate()
	assert(shop_node is ShopMenu, "Shop menu must instantiate ShopMenu class")
	print("  Shop Menu scene: OK")
	
	# 5. Test How To Play Modal Scene Loading
	var help_scene = load("res://scenes/ui/how_to_play_modal.tscn")
	assert(help_scene != null, "How to play modal scene must load")
	var help_node = help_scene.instantiate()
	assert(help_node is HowToPlayModal, "How to play modal must instantiate HowToPlayModal class")
	print("  How To Play Modal scene: OK")
	
	# 6. Verify math generation & mechanics across all 4 tiers
	for t in range(4):
		var p = MathEngine.generate_problem(t)
		assert(p["choices"].size() == 4, "Must have 4 choices")
		assert(p["choices"].has(p["answer"]), "Choices must contain answer")
	print("  Math Engine across 4 tiers: OK")
	
	print("\nALL SEPARATED SCENE CHECKS PASSED PERFECTLY!")
	quit(0)
