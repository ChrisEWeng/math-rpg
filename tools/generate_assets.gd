extends SceneTree

func _init() -> void:
	print("--- GENERATING MATH RPG ASSETS ---")
	
	DirAccess.make_dir_recursive_absolute("res://assets/sprites")
	DirAccess.make_dir_recursive_absolute("res://assets/backgrounds")
	DirAccess.make_dir_recursive_absolute("res://assets/audio")
	
	_generate_knight_sprites()
	_generate_monster_sprites()
	_generate_backgrounds()
	_generate_fx_and_icons()
	_generate_sound_effects()
	
	print("--- ALL ASSETS GENERATED SUCCESSFULLY ---")
	quit(0)

func _generate_knight_sprites() -> void:
	# 1. Knight Idle (128x128)
	var img_idle = _create_knight_image("idle")
	img_idle.save_png("res://assets/sprites/knight_idle.png")
	
	# 2. Knight Attack (128x128)
	var img_atk = _create_knight_image("attack")
	img_atk.save_png("res://assets/sprites/knight_attack.png")
	
	# 3. Knight Cast (128x128)
	var img_cast = _create_knight_image("cast")
	img_cast.save_png("res://assets/sprites/knight_cast.png")
	
	# 4. Knight Hurt (128x128)
	var img_hurt = _create_knight_image("hurt")
	img_hurt.save_png("res://assets/sprites/knight_hurt.png")
	
	# 5. Knight Victory (128x128)
	var img_vic = _create_knight_image("victory")
	img_vic.save_png("res://assets/sprites/knight_victory.png")
	print("  Generated Knight sprites.")

func _create_knight_image(pose: String) -> Image:
	var w = 128
	var h = 128
	var img = Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	
	var c_armor = Color(0.72, 0.78, 0.88)
	var c_armor_shadow = Color(0.45, 0.52, 0.65)
	var c_armor_highlight = Color(0.92, 0.95, 1.0)
	var c_gold = Color(0.95, 0.78, 0.22)
	var c_cape = Color(0.85, 0.18, 0.22)
	var c_cape_dark = Color(0.55, 0.1, 0.15)
	var c_plume = Color(0.2, 0.5, 0.95)
	var c_skin = Color(0.96, 0.8, 0.68)
	var c_steel = Color(0.85, 0.9, 0.95)
	var c_dark = Color(0.12, 0.14, 0.2)
	
	# Cape in background
	_draw_cape(img, pose, c_cape, c_cape_dark)
	
	# Legs / Greaves
	_draw_rect(img, 48, 88, 12, 28, c_armor_shadow)
	_draw_rect(img, 68, 88, 12, 28, c_armor)
	_draw_rect(img, 46, 114, 16, 8, c_dark)
	_draw_rect(img, 66, 114, 16, 8, c_dark)
	
	# Torso / Breastplate
	_draw_rect(img, 44, 48, 40, 42, c_armor)
	_draw_rect(img, 44, 48, 8, 42, c_armor_shadow)
	_draw_rect(img, 76, 48, 8, 42, c_armor_highlight)
	_draw_rect(img, 44, 76, 40, 8, c_gold) # Gold belt
	_draw_rect(img, 60, 74, 8, 12, c_dark) # Belt buckle
	
	# Gold Cross Emblem on Chest
	_draw_rect(img, 62, 54, 4, 18, c_gold)
	_draw_rect(img, 55, 60, 18, 4, c_gold)
	
	# Pauldrons (Shoulder pads)
	_draw_circle(img, 40, 52, 10, c_gold)
	_draw_circle(img, 88, 52, 10, c_gold)
	_draw_circle(img, 40, 52, 8, c_armor)
	_draw_circle(img, 88, 52, 8, c_armor)
	
	# Head / Helmet
	_draw_rect(img, 48, 18, 32, 30, c_armor)
	_draw_rect(img, 48, 18, 6, 30, c_armor_shadow)
	_draw_rect(img, 74, 18, 6, 30, c_armor_highlight)
	
	# Helmet Visor Slit
	_draw_rect(img, 56, 30, 20, 5, c_dark)
	if pose != "hurt":
		_draw_rect(img, 62, 31, 3, 3, Color(0.3, 0.8, 1.0)) # Glowing blue eye
		_draw_rect(img, 70, 31, 3, 3, Color(0.3, 0.8, 1.0))
	else:
		_draw_rect(img, 62, 31, 4, 3, Color(1.0, 0.2, 0.2)) # Hurt red eye
		
	# Plume (Feather on helmet)
	_draw_circle(img, 64, 16, 8, c_plume)
	_draw_circle(img, 58, 12, 7, c_plume)
	_draw_circle(img, 52, 10, 6, c_plume)
	_draw_circle(img, 46, 12, 5, c_plume)
	
	# Arms & Weapons based on Pose
	match pose:
		"idle":
			# Shield on left arm
			_draw_shield(img, 30, 55, c_armor_shadow, c_gold)
			# Sword resting upright on right
			_draw_sword(img, 92, 28, 0, c_steel, c_gold)
			_draw_rect(img, 84, 56, 12, 12, c_armor) # Right hand
		"attack":
			# Shield held back
			_draw_shield(img, 24, 60, c_armor_shadow, c_gold)
			# Sword thrusting forward horizontally with energy slash
			_draw_sword_horizontal(img, 76, 52, c_steel, c_gold)
			_draw_energy_aura(img, 105, 52, Color(0.3, 0.8, 1.0, 0.8))
		"cast":
			# Shield down
			_draw_shield(img, 28, 65, c_armor_shadow, c_gold)
			# Sword raised high with glowing arcane orb
			_draw_sword(img, 88, 12, 0, c_steel, c_gold)
			_draw_magic_orb(img, 88, 12, Color(1.0, 0.8, 0.2, 0.9))
		"hurt":
			# Slanted shield, dropping sword
			_draw_shield(img, 32, 62, c_armor_shadow, c_gold)
			_draw_sword(img, 98, 48, 30, c_steel, c_gold)
		"victory":
			# Sword raised straight up into the air proudly!
			_draw_sword(img, 64, 4, 0, c_steel, c_gold)
			_draw_shield(img, 28, 54, c_armor_shadow, c_gold)
			_draw_magic_orb(img, 64, 6, Color(0.4, 0.9, 1.0, 0.9))
			
	return img

func _draw_cape(img: Image, pose: String, c1: Color, c2: Color) -> void:
	var shift = 0
	if pose == "attack":
		shift = -8
	elif pose == "victory":
		shift = 6
	for y in range(48, 105):
		var progress = float(y - 48) / 57.0
		var half_w = int(14.0 + progress * 22.0)
		var center_x = 64 + int(sin(progress * 3.14) * shift)
		for x in range(center_x - half_w, center_x + half_w):
			if x >= 0 and x < 128 and y >= 0 and y < 128:
				var col = c1 if x > center_x - 5 else c2
				img.set_pixel(x, y, col)

func _draw_shield(img: Image, cx: int, cy: int, c_base: Color, c_trim: Color) -> void:
	for dy in range(-18, 22):
		var width = 14 - int(abs(dy) * 0.4)
		if dy > 8:
			width = 14 - int((dy - 8) * 1.0)
		for dx in range(-width, width):
			var px = cx + dx
			var py = cy + dy
			if px >= 0 and px < 128 and py >= 0 and py < 128:
				var is_edge = (abs(dx) >= width - 2) or (dy <= -16) or (dy >= 20)
				img.set_pixel(px, py, c_trim if is_edge else c_base)
	# Center Shield Cross
	_draw_rect(img, cx - 1, cy - 10, 3, 20, c_trim)
	_draw_rect(img, cx - 8, cy - 3, 16, 3, c_trim)

func _draw_sword(img: Image, sx: int, sy: int, angle_deg: int, c_blade: Color, c_hilt: Color) -> void:
	# Blade
	_draw_rect(img, sx - 3, sy, 7, 44, c_blade)
	_draw_rect(img, sx - 1, sy, 2, 44, Color(0.98, 1.0, 1.0))
	_draw_rect(img, sx - 2, sy - 4, 5, 4, c_blade)
	_draw_rect(img, sx - 1, sy - 7, 3, 3, c_blade)
	# Crossguard
	_draw_rect(img, sx - 9, sy + 44, 19, 5, c_hilt)
	# Grip
	_draw_rect(img, sx - 2, sy + 49, 5, 12, Color(0.3, 0.15, 0.1))
	# Pommel
	_draw_circle(img, sx, sy + 63, 4, c_hilt)

func _draw_sword_horizontal(img: Image, sx: int, sy: int, c_blade: Color, c_hilt: Color) -> void:
	_draw_rect(img, sx, sy - 3, 46, 7, c_blade)
	_draw_rect(img, sx, sy - 1, 46, 2, Color(0.98, 1.0, 1.0))
	_draw_rect(img, sx + 46, sy - 2, 4, 5, c_blade)
	_draw_rect(img, sx + 50, sy - 1, 3, 3, c_blade)
	_draw_rect(img, sx - 5, sy - 9, 5, 19, c_hilt)
	_draw_rect(img, sx - 16, sy - 2, 11, 5, Color(0.3, 0.15, 0.1))
	_draw_circle(img, sx - 18, sy, 4, c_hilt)

func _draw_magic_orb(img: Image, cx: int, cy: int, col: Color) -> void:
	for r in range(14, 0, -1):
		var alpha = (1.0 - float(r) / 14.0) * col.a
		var c = Color(col.r, col.g, col.b, alpha)
		_draw_circle_alpha(img, cx, cy, r, c)

func _draw_energy_aura(img: Image, cx: int, cy: int, col: Color) -> void:
	for r in range(12, 0, -1):
		var alpha = (1.0 - float(r) / 12.0) * col.a
		var c = Color(col.r, col.g, col.b, alpha)
		_draw_circle_alpha(img, cx, cy, r, c)

func _generate_monster_sprites() -> void:
	# 1. Goblin Scout (128x128)
	var img_gob = _create_goblin_image()
	img_gob.save_png("res://assets/sprites/enemy_goblin.png")
	
	# 2. Skeleton Archer/Warrior (128x128)
	var img_skel = _create_skeleton_image()
	img_skel.save_png("res://assets/sprites/enemy_skeleton.png")
	
	# 3. Orc Berserker (128x128)
	var img_orc = _create_orc_image()
	img_orc.save_png("res://assets/sprites/enemy_orc.png")
	
	# 4. Fire Dragon Boss (256x256)
	var img_drag = _create_dragon_image()
	img_drag.save_png("res://assets/sprites/enemy_dragon.png")
	print("  Generated Monster sprites.")

func _create_goblin_image() -> Image:
	var img = Image.create(128, 128, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var c_skin = Color(0.35, 0.75, 0.25)
	var c_skin_dark = Color(0.2, 0.5, 0.15)
	var c_leather = Color(0.55, 0.35, 0.18)
	var c_rag = Color(0.75, 0.55, 0.2)
	var c_eye = Color(1.0, 0.85, 0.1)
	
	# Legs
	_draw_rect(img, 48, 92, 10, 24, c_skin_dark)
	_draw_rect(img, 70, 92, 10, 24, c_skin)
	# Body / Rags
	_draw_rect(img, 44, 60, 40, 36, c_leather)
	_draw_rect(img, 48, 64, 32, 28, c_rag)
	# Large Pointed Goblin Ears
	_draw_triangle(img, Vector2(40, 40), Vector2(16, 32), Vector2(42, 52), c_skin)
	_draw_triangle(img, Vector2(88, 40), Vector2(112, 32), Vector2(86, 52), c_skin)
	# Head
	_draw_circle(img, 64, 44, 22, c_skin)
	_draw_rect(img, 46, 44, 36, 14, c_skin)
	# Glowing Yellow Eyes
	_draw_circle(img, 55, 42, 5, c_eye)
	_draw_circle(img, 73, 42, 5, c_eye)
	_draw_rect(img, 56, 41, 2, 3, Color(0.1, 0.1, 0.1))
	_draw_rect(img, 74, 41, 2, 3, Color(0.1, 0.1, 0.1))
	# Jagged sharp teeth smile
	_draw_rect(img, 52, 52, 24, 4, Color(0.15, 0.05, 0.05))
	_draw_rect(img, 54, 50, 3, 3, Color(0.95, 0.95, 0.9))
	_draw_rect(img, 62, 50, 3, 3, Color(0.95, 0.95, 0.9))
	_draw_rect(img, 70, 50, 3, 3, Color(0.95, 0.95, 0.9))
	# Wooden Dagger / Club
	_draw_rect(img, 90, 48, 6, 40, Color(0.45, 0.3, 0.15))
	_draw_triangle(img, Vector2(93, 32), Vector2(86, 48), Vector2(100, 48), Color(0.7, 0.72, 0.75))
	return img

func _create_skeleton_image() -> Image:
	var img = Image.create(128, 128, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var c_bone = Color(0.9, 0.92, 0.88)
	var c_bone_dark = Color(0.65, 0.68, 0.62)
	var c_tattered = Color(0.25, 0.2, 0.35)
	var c_glow = Color(0.2, 0.95, 0.9)
	
	# Bone Legs
	_draw_rect(img, 50, 88, 6, 28, c_bone_dark)
	_draw_rect(img, 72, 88, 6, 28, c_bone)
	# Ribcage & Pelvis
	_draw_rect(img, 46, 80, 36, 8, c_bone_dark) # Pelvis
	_draw_rect(img, 62, 52, 4, 30, c_bone)     # Spine
	for y in [54, 60, 66, 72]:                  # Ribs
		_draw_rect(img, 48, y, 32, 3, c_bone)
	# Tattered Dark Robe Shroud
	_draw_rect(img, 40, 46, 12, 36, c_tattered)
	_draw_rect(img, 76, 46, 12, 36, c_tattered)
	# Skull
	_draw_circle(img, 64, 30, 18, c_bone)
	_draw_rect(img, 54, 34, 20, 12, c_bone)
	# Glowing Magic Eye Sockets
	_draw_circle(img, 56, 30, 5, Color(0.1, 0.1, 0.15))
	_draw_circle(img, 72, 30, 5, Color(0.1, 0.1, 0.15))
	_draw_circle(img, 56, 30, 2, c_glow)
	_draw_circle(img, 72, 30, 2, c_glow)
	# Bone Bow / Quiver
	_draw_circle_outline(img, 94, 64, 28, Color(0.7, 0.5, 0.3), 3)
	_draw_rect(img, 93, 36, 2, 56, Color(0.9, 0.9, 0.9)) # Bowstring
	return img

func _create_orc_image() -> Image:
	var img = Image.create(128, 128, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var c_orc = Color(0.3, 0.55, 0.35)
	var c_orc_shadow = Color(0.18, 0.36, 0.22)
	var c_iron = Color(0.35, 0.38, 0.42)
	var c_spike = Color(0.8, 0.82, 0.85)
	var c_red = Color(0.85, 0.2, 0.1)
	
	# Bulky Legs
	_draw_rect(img, 42, 86, 18, 30, c_orc_shadow)
	_draw_rect(img, 68, 86, 18, 30, c_orc)
	# Massive Torso with Spiked Iron Plate
	_draw_rect(img, 36, 46, 56, 44, c_orc)
	_draw_rect(img, 42, 50, 44, 34, c_iron)
	# Spikes on shoulders
	_draw_triangle(img, Vector2(34, 48), Vector2(24, 34), Vector2(42, 44), c_spike)
	_draw_triangle(img, Vector2(94, 48), Vector2(104, 34), Vector2(86, 44), c_spike)
	# Orc Head & Tusks
	_draw_circle(img, 64, 32, 20, c_orc)
	_draw_rect(img, 50, 36, 28, 14, c_orc)
	# Red glowing battle-crazed eyes
	_draw_rect(img, 54, 28, 6, 4, c_red)
	_draw_rect(img, 68, 28, 6, 4, c_red)
	# Huge Ivory Tusks pointing upwards
	_draw_triangle(img, Vector2(52, 46), Vector2(50, 36), Vector2(56, 46), Color(0.95, 0.95, 0.88))
	_draw_triangle(img, Vector2(76, 46), Vector2(78, 36), Vector2(72, 46), Color(0.95, 0.95, 0.88))
	# Giant Double-headed Battleaxe
	_draw_rect(img, 98, 20, 6, 88, Color(0.4, 0.25, 0.15))
	_draw_triangle(img, Vector2(101, 26), Vector2(122, 10), Vector2(122, 44), c_iron)
	_draw_triangle(img, Vector2(101, 26), Vector2(80, 10), Vector2(80, 44), c_iron)
	return img

func _create_dragon_image() -> Image:
	var img = Image.create(256, 256, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var c_scale = Color(0.85, 0.15, 0.12)
	var c_scale_dark = Color(0.55, 0.08, 0.08)
	var c_belly = Color(0.95, 0.65, 0.25)
	var c_horn = Color(0.2, 0.18, 0.22)
	var c_gold_eye = Color(1.0, 0.9, 0.1)
	var c_fire = Color(1.0, 0.45, 0.1, 0.8)
	
	# Massive Dragon Wings
	_draw_triangle(img, Vector2(128, 120), Vector2(20, 40), Vector2(50, 160), c_scale_dark)
	_draw_triangle(img, Vector2(128, 120), Vector2(236, 40), Vector2(206, 160), c_scale_dark)
	_draw_triangle(img, Vector2(128, 120), Vector2(30, 48), Vector2(60, 140), c_scale)
	_draw_triangle(img, Vector2(128, 120), Vector2(226, 48), Vector2(196, 140), c_scale)
	
	# Tail Curling
	for t in range(0, 40):
		var ang = float(t) * 0.1
		var tx = 180 + int(cos(ang) * 45.0)
		var ty = 190 + int(sin(ang) * 25.0) + t
		_draw_circle(img, tx, ty, int(14 - t * 0.25), c_scale_dark)
		
	# Dragon Body & Underbelly
	_draw_circle(img, 128, 150, 54, c_scale)
	_draw_circle(img, 128, 154, 40, c_belly)
	for by in [130, 145, 160, 175]:
		_draw_rect(img, 100, by, 56, 4, c_scale_dark)
		
	# Powerful Dragon Claws
	_draw_circle(img, 85, 205, 20, c_scale_dark)
	_draw_circle(img, 171, 205, 20, c_scale_dark)
	_draw_rect(img, 72, 218, 8, 16, c_horn)
	_draw_rect(img, 84, 220, 8, 18, c_horn)
	_draw_rect(img, 96, 218, 8, 16, c_horn)
	_draw_rect(img, 158, 218, 8, 16, c_horn)
	_draw_rect(img, 170, 220, 8, 18, c_horn)
	_draw_rect(img, 182, 218, 8, 16, c_horn)
	
	# Dragon Neck & Head
	_draw_rect(img, 114, 70, 28, 60, c_scale)
	_draw_circle(img, 128, 70, 36, c_scale)
	# Spikes down the spine
	for sy in [60, 85, 110, 135]:
		_draw_triangle(img, Vector2(128, sy), Vector2(122, sy + 14), Vector2(134, sy + 14), c_horn)
		
	# Great Dragon Horns
	_draw_triangle(img, Vector2(104, 58), Vector2(62, 14), Vector2(112, 48), c_horn)
	_draw_triangle(img, Vector2(152, 58), Vector2(194, 14), Vector2(144, 48), c_horn)
	
	# Snout & Fiery Jaws
	_draw_rect(img, 106, 76, 44, 24, c_scale_dark)
	_draw_rect(img, 112, 88, 32, 8, Color(0.2, 0.05, 0.05))
	# Sharp Fangs
	for fx in [114, 122, 130, 138]:
		_draw_triangle(img, Vector2(fx + 2, 88), Vector2(fx, 94), Vector2(fx + 4, 94), Color(0.95, 0.95, 0.9))
		
	# Glowing Amber Eyes
	_draw_circle(img, 110, 64, 8, c_gold_eye)
	_draw_circle(img, 146, 64, 8, c_gold_eye)
	_draw_rect(img, 112, 60, 3, 9, Color(0.1, 0.05, 0.0))
	_draw_rect(img, 144, 60, 3, 9, Color(0.1, 0.05, 0.0))
	
	# Fire Breathing Glow particles from nostrils
	_draw_magic_orb(img, 128, 96, c_fire)
	return img

func _generate_backgrounds() -> void:
	var w = 1280
	var h = 720
	
	# 1. Forest Background
	var bg_for = Image.create(w, h, false, Image.FORMAT_RGBA8)
	_fill_gradient(bg_for, Color(0.08, 0.16, 0.22), Color(0.02, 0.05, 0.08))
	_draw_forest_scenery(bg_for)
	bg_for.save_png("res://assets/backgrounds/bg_forest.png")
	
	# 2. Crypt Background
	var bg_cry = Image.create(w, h, false, Image.FORMAT_RGBA8)
	_fill_gradient(bg_cry, Color(0.12, 0.08, 0.2), Color(0.03, 0.02, 0.06))
	_draw_crypt_scenery(bg_cry)
	bg_cry.save_png("res://assets/backgrounds/bg_crypt.png")
	
	# 3. Fortress Background
	var bg_fort = Image.create(w, h, false, Image.FORMAT_RGBA8)
	_fill_gradient(bg_fort, Color(0.24, 0.1, 0.06), Color(0.08, 0.03, 0.02))
	_draw_fortress_scenery(bg_fort)
	bg_fort.save_png("res://assets/backgrounds/bg_fortress.png")
	
	# 4. Dragon's Peak Background
	var bg_drag = Image.create(w, h, false, Image.FORMAT_RGBA8)
	_fill_gradient(bg_drag, Color(0.3, 0.05, 0.08), Color(0.06, 0.01, 0.02))
	_draw_dragon_peak_scenery(bg_drag)
	bg_drag.save_png("res://assets/backgrounds/bg_dragon.png")
	print("  Generated Stage Backgrounds.")

func _fill_gradient(img: Image, c_top: Color, c_bottom: Color) -> void:
	for y in range(img.get_height()):
		var t = float(y) / float(img.get_height())
		var col = c_top.lerp(c_bottom, t)
		for x in range(img.get_width()):
			img.set_pixel(x, y, col)

func _draw_forest_scenery(img: Image) -> void:
	# Distant Trees & Moon
	_draw_circle_alpha(img, 1000, 180, 60, Color(0.95, 0.95, 0.85, 0.3))
	_draw_circle_alpha(img, 1000, 180, 45, Color(1.0, 1.0, 0.9, 0.8))
	
	# Back mountain silhouettes
	for x in range(1280):
		var my = 360 + int(sin(x * 0.005) * 60.0 + sin(x * 0.02) * 20.0)
		for y in range(my, 720):
			img.set_pixel(x, y, Color(0.05, 0.1, 0.14))
			
	# Foreground Grass Platform
	for x in range(1280):
		var gy = 480 + int(sin(x * 0.01) * 15.0)
		for y in range(gy, 720):
			var col = Color(0.12, 0.22, 0.14) if y < gy + 12 else Color(0.06, 0.12, 0.08)
			img.set_pixel(x, y, col)
			
	# Ancient Stone Pillars
	_draw_pillar(img, 180, 320, 60, 200, Color(0.18, 0.24, 0.28))
	_draw_pillar(img, 1100, 320, 60, 200, Color(0.18, 0.24, 0.28))

func _draw_crypt_scenery(img: Image) -> void:
	# Dungeon Brick Wall pattern
	for by in range(0, 500, 40):
		for bx in range(0, 1280, 80):
			var offset = 40 if (by / 40) % 2 == 1 else 0
			var x = bx + offset
			_draw_rect_outline(img, x, by, 76, 36, Color(0.18, 0.14, 0.26), 2)
			
	# Stone Floor
	for x in range(1280):
		for y in range(480, 720):
			var c = Color(0.1, 0.08, 0.16) if y % 40 != 0 else Color(0.05, 0.04, 0.08)
			img.set_pixel(x, y, c)
			
	# Glowing Torches on wall
	_draw_torch(img, 240, 260, Color(0.2, 0.9, 0.8))
	_draw_torch(img, 640, 240, Color(0.2, 0.9, 0.8))
	_draw_torch(img, 1040, 260, Color(0.2, 0.9, 0.8))

func _draw_fortress_scenery(img: Image) -> void:
	# Molten Lava flow in background
	for x in range(1280):
		for y in range(400, 720):
			var ly = 520 + int(sin(x * 0.02) * 25.0)
			if y >= ly:
				img.set_pixel(x, y, Color(0.9, 0.35, 0.08))
				
	# Heavy Iron Bridges & Fortifications
	_draw_rect(img, 0, 490, 1280, 30, Color(0.2, 0.22, 0.25))
	_draw_rect(img, 0, 520, 1280, 200, Color(0.12, 0.13, 0.16))
	# Iron Chains & Spikes
	for cx in [200, 400, 880, 1080]:
		_draw_rect(img, cx, 0, 10, 490, Color(0.3, 0.32, 0.36))

func _draw_dragon_peak_scenery(img: Image) -> void:
	# Volcanic sky with ash & lightning clouds
	for x in range(1280):
		var cy = 220 + int(sin(x * 0.008) * 40.0)
		for y in range(0, cy):
			img.set_pixel(x, y, Color(0.18, 0.05, 0.08))
			
	# Cragged Obsidian Cliff
	for x in range(1280):
		var cy = 470 + int(cos(x * 0.015) * 20.0 + sin(x * 0.04) * 10.0)
		for y in range(cy, 720):
			var col = Color(0.15, 0.08, 0.1) if (x + y) % 30 != 0 else Color(0.85, 0.2, 0.05)
			img.set_pixel(x, y, col)
			
	# Giant Lava Glow in center
	_draw_magic_orb(img, 640, 600, Color(1.0, 0.4, 0.1, 0.4))

func _draw_pillar(img: Image, px: int, py: int, pw: int, ph: int, col: Color) -> void:
	_draw_rect(img, px - 6, py, pw + 12, 16, col.lightened(0.2))
	_draw_rect(img, px, py + 16, pw, ph - 32, col)
	_draw_rect(img, px - 6, py + ph - 16, pw + 12, 16, col.lightened(0.2))

func _draw_torch(img: Image, tx: int, ty: int, flame_col: Color) -> void:
	_draw_rect(img, tx - 4, ty, 8, 30, Color(0.3, 0.2, 0.1))
	_draw_rect(img, tx - 8, ty - 6, 16, 8, Color(0.2, 0.2, 0.2))
	_draw_magic_orb(img, tx, ty - 14, Color(flame_col.r, flame_col.g, flame_col.b, 0.7))

func _generate_fx_and_icons() -> void:
	# 1. Slash Effect (128x128)
	var img_slash = Image.create(128, 128, false, Image.FORMAT_RGBA8)
	img_slash.fill(Color(0,0,0,0))
	for t in range(0, 90):
		var rad = deg_to_rad(t * 1.6)
		var cx = 64 + int(cos(rad) * 45.0)
		var cy = 64 + int(sin(rad) * 45.0)
		var c = Color(0.4, 0.85, 1.0, 0.9).lerp(Color(1.0, 1.0, 1.0, 0.0), float(t)/90.0)
		_draw_circle_alpha(img_slash, cx, cy, 6, c)
	img_slash.save_png("res://assets/sprites/slash.png")
	
	# 2. Spark (64x64)
	var img_spark = Image.create(64, 64, false, Image.FORMAT_RGBA8)
	img_spark.fill(Color(0,0,0,0))
	_draw_magic_orb(img_spark, 32, 32, Color(1.0, 0.9, 0.3, 0.9))
	_draw_rect(img_spark, 31, 8, 3, 48, Color(1.0, 1.0, 1.0))
	_draw_rect(img_spark, 8, 31, 48, 3, Color(1.0, 1.0, 1.0))
	img_spark.save_png("res://assets/sprites/spark.png")
	
	# 3. Fire FX (64x64)
	var img_fire = Image.create(64, 64, false, Image.FORMAT_RGBA8)
	img_fire.fill(Color(0,0,0,0))
	_draw_magic_orb(img_fire, 32, 36, Color(1.0, 0.3, 0.05, 0.85))
	_draw_magic_orb(img_fire, 32, 28, Color(1.0, 0.8, 0.1, 0.9))
	img_fire.save_png("res://assets/sprites/fire_fx.png")
	
	# 4. Thunder FX (64x64)
	var img_thun = Image.create(64, 64, false, Image.FORMAT_RGBA8)
	img_thun.fill(Color(0,0,0,0))
	_draw_magic_orb(img_thun, 32, 32, Color(0.3, 0.7, 1.0, 0.6))
	# Lightning bolt zigzag
	_draw_triangle(img_thun, Vector2(36, 6), Vector2(18, 34), Vector2(32, 34), Color(1.0, 1.0, 0.9))
	_draw_triangle(img_thun, Vector2(32, 30), Vector2(16, 58), Vector2(46, 26), Color(0.8, 0.95, 1.0))
	img_thun.save_png("res://assets/sprites/thunder_fx.png")
	
	# 5. UI Action Icons (64x64 each)
	_create_icon_sword().save_png("res://assets/sprites/icon_attack.png")
	_create_icon_magic().save_png("res://assets/sprites/icon_spell.png")
	_create_icon_shield().save_png("res://assets/sprites/icon_shield.png")
	_create_icon_potion().save_png("res://assets/sprites/icon_potion.png")
	print("  Generated FX and UI Icons.")

func _create_icon_sword() -> Image:
	var img = Image.create(64, 64, false, Image.FORMAT_RGBA8)
	img.fill(Color(0,0,0,0))
	_draw_circle(img, 32, 32, 28, Color(0.2, 0.25, 0.35))
	_draw_circle_outline(img, 32, 32, 28, Color(0.9, 0.75, 0.2), 2)
	# Crossed Swords
	_draw_sword_icon(img, 32, 32)
	return img

func _create_icon_magic() -> Image:
	var img = Image.create(64, 64, false, Image.FORMAT_RGBA8)
	img.fill(Color(0,0,0,0))
	_draw_circle(img, 32, 32, 28, Color(0.25, 0.15, 0.38))
	_draw_circle_outline(img, 32, 32, 28, Color(0.85, 0.4, 0.95), 2)
	_draw_magic_orb(img, 32, 32, Color(0.8, 0.4, 1.0, 0.9))
	# Math Sigma / Star symbol
	_draw_rect(img, 24, 20, 16, 4, Color(1, 1, 1))
	_draw_rect(img, 24, 40, 16, 4, Color(1, 1, 1))
	_draw_triangle(img, Vector2(24, 20), Vector2(34, 32), Vector2(28, 20), Color(1, 1, 1))
	_draw_triangle(img, Vector2(24, 44), Vector2(34, 32), Vector2(28, 44), Color(1, 1, 1))
	return img

func _create_icon_shield() -> Image:
	var img = Image.create(64, 64, false, Image.FORMAT_RGBA8)
	img.fill(Color(0,0,0,0))
	_draw_circle(img, 32, 32, 28, Color(0.15, 0.25, 0.3))
	_draw_circle_outline(img, 32, 32, 28, Color(0.3, 0.75, 0.9), 2)
	_draw_shield(img, 32, 32, Color(0.3, 0.5, 0.7), Color(0.9, 0.8, 0.2))
	return img

func _create_icon_potion() -> Image:
	var img = Image.create(64, 64, false, Image.FORMAT_RGBA8)
	img.fill(Color(0,0,0,0))
	_draw_circle(img, 32, 32, 28, Color(0.3, 0.15, 0.18))
	_draw_circle_outline(img, 32, 32, 28, Color(0.9, 0.3, 0.35), 2)
	# Flask Bottle
	_draw_rect(img, 28, 14, 8, 8, Color(0.6, 0.4, 0.2))
	_draw_circle(img, 32, 36, 14, Color(0.85, 0.9, 0.95, 0.6))
	_draw_circle(img, 32, 38, 11, Color(0.9, 0.15, 0.25))
	return img

func _draw_sword_icon(img: Image, cx: int, cy: int) -> void:
	for d in range(-14, 15):
		var px = cx + d
		var py = cy + d
		img.set_pixel(px, py, Color(0.9, 0.95, 1.0))
		img.set_pixel(px + 1, py, Color(0.7, 0.75, 0.8))
	_draw_rect(img, cx - 10, cy - 6, 8, 3, Color(0.9, 0.75, 0.2))

# ==================== AUDIO GENERATION ====================
func _generate_sound_effects() -> void:
	_create_wav("res://assets/audio/hit.wav", "noise_decay", 0.15, 220.0)
	_create_wav("res://assets/audio/crit.wav", "power_crit", 0.35, 440.0)
	_create_wav("res://assets/audio/correct.wav", "chime_major", 0.35, 523.25)
	_create_wav("res://assets/audio/wrong.wav", "buzz_low", 0.3, 110.0)
	_create_wav("res://assets/audio/heal.wav", "harp_arpeggio", 0.45, 392.0)
	_create_wav("res://assets/audio/victory.wav", "fanfare", 0.8, 440.0)
	_create_wav("res://assets/audio/level_up.wav", "level_up_fanfare", 0.6, 523.25)
	_create_wav("res://assets/audio/slash.wav", "sword_whoosh", 0.18, 300.0)
	print("  Generated Synthesized Audio WAVs.")

func _create_wav(filepath: String, sound_type: String, duration: float, base_freq: float) -> void:
	var sample_rate = 22050
	var total_samples = int(duration * sample_rate)
	var byte_data = PackedByteArray()
	
	for i in range(total_samples):
		var t = float(i) / float(sample_rate)
		var progress = float(i) / float(total_samples)
		var sample_val: float = 0.0
		
		match sound_type:
			"noise_decay":
				var env = (1.0 - progress) * (1.0 - progress)
				var noise = (randf() * 2.0 - 1.0) * 0.6
				var tone = sin(t * base_freq * TAU) * 0.4
				sample_val = (noise + tone) * env
			"power_crit":
				var env = (1.0 - progress)
				var freq = base_freq * (1.0 + sin(t * 40.0) * 0.2) + (1.0 - progress) * 300.0
				var tone = sin(t * freq * TAU) * 0.6
				var sub = sin(t * freq * 0.5 * TAU) * 0.3
				sample_val = (tone + sub) * env
			"chime_major":
				var note_idx = int(progress * 3.0)
				var freqs = [base_freq, base_freq * 1.25, base_freq * 1.5]
				var cur_f = freqs[mini(note_idx, 2)]
				var env = (1.0 - (progress * 3.0 - float(note_idx))) * (1.0 - progress * 0.5)
				sample_val = sin(t * cur_f * TAU) * 0.7 * env
			"buzz_low":
				var env = (1.0 - progress)
				var tone = (1.0 if sin(t * base_freq * TAU) > 0.0 else -1.0) * 0.4
				sample_val = tone * env
			"harp_arpeggio":
				var note_idx = int(progress * 4.0)
				var ratios = [1.0, 1.25, 1.5, 2.0]
				var cur_f = base_freq * ratios[mini(note_idx, 3)]
				var note_env = 1.0 - (progress * 4.0 - float(note_idx))
				sample_val = sin(t * cur_f * TAU) * 0.6 * note_env * (1.0 - progress * 0.3)
			"fanfare":
				var note_idx = int(progress * 4.0)
				var freqs = [440.0, 554.37, 659.25, 880.0]
				var cur_f = freqs[mini(note_idx, 3)]
				var env = (1.0 - progress * 0.3)
				var square = (0.5 if sin(t * cur_f * TAU) > 0.0 else -0.5)
				sample_val = (square * 0.4 + sin(t * cur_f * TAU) * 0.3) * env
			"level_up_fanfare":
				var note_idx = int(progress * 5.0)
				var freqs = [523.25, 659.25, 783.99, 987.77, 1046.5]
				var cur_f = freqs[mini(note_idx, 4)]
				var env = (1.0 - progress * 0.2)
				sample_val = sin(t * cur_f * TAU) * 0.65 * env
			"sword_whoosh":
				var env = sin(progress * PI)
				var noise = (randf() * 2.0 - 1.0) * 0.7
				var sweep = sin(t * (base_freq + progress * 600.0) * TAU) * 0.3
				sample_val = (noise + sweep) * env
			_:
				sample_val = sin(t * base_freq * TAU) * (1.0 - progress)
				
		sample_val = clampf(sample_val, -1.0, 1.0)
		var int16 = int(sample_val * 32767.0)
		byte_data.append(int16 & 0xFF)
		byte_data.append((int16 >> 8) & 0xFF)
		
	var file = FileAccess.open(filepath, FileAccess.WRITE)
	if file:
		# Write WAV Header (16-bit PCM, Mono, 22050 Hz)
		file.store_string("RIFF")
		file.store_32(36 + byte_data.size())
		file.store_string("WAVE")
		file.store_string("fmt ")
		file.store_32(16) # Subchunk1Size
		file.store_16(1)  # AudioFormat = PCM
		file.store_16(1)  # NumChannels = 1 (Mono)
		file.store_32(sample_rate) # SampleRate
		file.store_32(sample_rate * 2) # ByteRate
		file.store_16(2)  # BlockAlign
		file.store_16(16) # BitsPerSample
		file.store_string("data")
		file.store_32(byte_data.size())
		file.store_buffer(byte_data)
		file.close()

# ==================== DRAWING PRIMITIVES ====================
func _draw_rect(img: Image, x: int, y: int, w: int, h: int, col: Color) -> void:
	for dy in range(h):
		for dx in range(w):
			var px = x + dx
			var py = y + dy
			if px >= 0 and px < img.get_width() and py >= 0 and py < img.get_height():
				img.set_pixel(px, py, col)

func _draw_rect_outline(img: Image, x: int, y: int, w: int, h: int, col: Color, thickness: int) -> void:
	for dy in range(h):
		for dx in range(w):
			var is_edge = (dx < thickness or dx >= w - thickness or dy < thickness or dy >= h - thickness)
			if is_edge:
				var px = x + dx
				var py = y + dy
				if px >= 0 and px < img.get_width() and py >= 0 and py < img.get_height():
					img.set_pixel(px, py, col)

func _draw_circle(img: Image, cx: int, cy: int, r: int, col: Color) -> void:
	var r2 = r * r
	for dy in range(-r, r + 1):
		for dx in range(-r, r + 1):
			if dx * dx + dy * dy <= r2:
				var px = cx + dx
				var py = cy + dy
				if px >= 0 and px < img.get_width() and py >= 0 and py < img.get_height():
					img.set_pixel(px, py, col)

func _draw_circle_outline(img: Image, cx: int, cy: int, r: int, col: Color, thickness: int) -> void:
	var r_outer2 = r * r
	var r_inner2 = (r - thickness) * (r - thickness)
	for dy in range(-r, r + 1):
		for dx in range(-r, r + 1):
			var dist2 = dx * dx + dy * dy
			if dist2 <= r_outer2 and dist2 >= r_inner2:
				var px = cx + dx
				var py = cy + dy
				if px >= 0 and px < img.get_width() and py >= 0 and py < img.get_height():
					img.set_pixel(px, py, col)

func _draw_circle_alpha(img: Image, cx: int, cy: int, r: int, col: Color) -> void:
	var r2 = r * r
	for dy in range(-r, r + 1):
		for dx in range(-r, r + 1):
			if dx * dx + dy * dy <= r2:
				var px = cx + dx
				var py = cy + dy
				if px >= 0 and px < img.get_width() and py >= 0 and py < img.get_height():
					var bg = img.get_pixel(px, py)
					var blended = bg.blend(col)
					img.set_pixel(px, py, blended)

func _draw_triangle(img: Image, p1: Vector2, p2: Vector2, p3: Vector2, col: Color) -> void:
	var min_x = int(min(p1.x, min(p2.x, p3.x)))
	var max_x = int(max(p1.x, max(p2.x, p3.x)))
	var min_y = int(min(p1.y, min(p2.y, p3.y)))
	var max_y = int(max(p1.y, max(p2.y, p3.y)))
	
	for y in range(min_y, max_y + 1):
		for x in range(min_x, max_x + 1):
			var p = Vector2(x, y)
			var d1 = _sign(p, p1, p2)
			var d2 = _sign(p, p2, p3)
			var d3 = _sign(p, p3, p1)
			var has_neg = (d1 < 0) or (d2 < 0) or (d3 < 0)
			var has_pos = (d1 > 0) or (d2 > 0) or (d3 > 0)
			if not (has_neg and has_pos):
				if x >= 0 and x < img.get_width() and y >= 0 and y < img.get_height():
					img.set_pixel(x, y, col)

func _sign(p1: Vector2, p2: Vector2, p3: Vector2) -> float:
	return (p1.x - p3.x) * (p2.y - p3.y) - (p2.x - p3.x) * (p1.y - p3.y)
