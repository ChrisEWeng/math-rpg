class_name Knight
extends Node2D

signal attack_hit
signal animation_finished

@onready var sprite: Sprite2D = $Sprite2D
@onready var slash_sprite: Sprite2D = $SlashSprite
@onready var spark_particles: CPUParticles2D = $SparkParticles
@onready var fire_particles: CPUParticles2D = $FireParticles
@onready var thunder_particles: CPUParticles2D = $ThunderParticles

var tex_idle: Texture2D
var tex_attack: Texture2D
var tex_cast: Texture2D
var tex_hurt: Texture2D
var tex_victory: Texture2D

var base_position: Vector2
var is_animating: bool = false
var idle_time: float = 0.0

func _ready() -> void:
	tex_idle = load("res://assets/sprites/knight_idle.png")
	tex_attack = load("res://assets/sprites/knight_attack.png")
	tex_cast = load("res://assets/sprites/knight_cast.png")
	tex_hurt = load("res://assets/sprites/knight_hurt.png")
	tex_victory = load("res://assets/sprites/knight_victory.png")
	
	sprite.texture = tex_idle
	base_position = position
	slash_sprite.visible = false

func _process(delta: float) -> void:
	if not is_animating:
		idle_time += delta * 3.0
		# Gentle idle breathing bob
		sprite.position.y = sin(idle_time) * 3.0

func set_pose(pose_name: String) -> void:
	match pose_name:
		"idle":
			sprite.texture = tex_idle
		"attack":
			sprite.texture = tex_attack
		"cast":
			sprite.texture = tex_cast
		"hurt":
			sprite.texture = tex_hurt
		"victory":
			sprite.texture = tex_victory

func play_attack(target_pos: Vector2, element: String = "arcane", on_hit: Callable = Callable()) -> void:
	is_animating = true
	var strike_pos = Vector2(target_pos.x - 140.0, base_position.y)
	
	var tween = create_tween()
	# Dash forward
	tween.tween_property(self, "position", strike_pos, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	
	# Strike frame
	tween.tween_callback(func():
		set_pose("attack")
		GameState.play_sfx("slash")
		_trigger_element_fx(element, strike_pos + Vector2(80, 0))
		if on_hit.is_valid():
			on_hit.call()
		attack_hit.emit()
	)
	
	# Hold strike impact
	tween.tween_interval(0.28)
	
	# Return back
	tween.tween_property(self, "position", base_position, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_callback(func():
		set_pose("idle")
		is_animating = false
		animation_finished.emit()
	)

func play_cast(element: String = "arcane", on_cast: Callable = Callable()) -> void:
	is_animating = true
	set_pose("cast")
	GameState.play_sfx("heal")
	
	var tween = create_tween()
	tween.tween_property(sprite, "scale", Vector2(1.2, 1.2), 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_callback(func():
		_trigger_element_fx(element, global_position)
		if on_cast.is_valid():
			on_cast.call()
	)
	tween.tween_property(sprite, "scale", Vector2(1.0, 1.0), 0.25)
	tween.tween_interval(0.2)
	tween.tween_callback(func():
		set_pose("idle")
		is_animating = false
		animation_finished.emit()
	)

func play_hurt() -> void:
	is_animating = true
	set_pose("hurt")
	GameState.play_sfx("hit")
	
	var tween = create_tween()
	# Shake and recoil backward
	tween.tween_property(self, "position:x", base_position.x - 25.0, 0.08)
	tween.parallel().tween_property(sprite, "modulate", Color(1.0, 0.3, 0.3, 1.0), 0.08)
	
	tween.tween_property(self, "position:x", base_position.x + 10.0, 0.08)
	tween.tween_property(self, "position:x", base_position.x, 0.1)
	tween.parallel().tween_property(sprite, "modulate", Color.WHITE, 0.15)
	
	tween.tween_interval(0.15)
	tween.tween_callback(func():
		set_pose("idle")
		is_animating = false
		animation_finished.emit()
	)

func play_victory() -> void:
	is_animating = true
	set_pose("victory")
	GameState.play_sfx("victory")
	
	var tween = create_tween()
	tween.tween_property(self, "position:y", base_position.y - 30.0, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "position:y", base_position.y, 0.2).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	spark_particles.emitting = true

func _trigger_element_fx(element: String, fx_pos: Vector2) -> void:
	slash_sprite.global_position = fx_pos
	slash_sprite.visible = true
	slash_sprite.scale = Vector2(0.5, 0.5)
	slash_sprite.modulate = Color(1.0, 1.0, 1.0, 1.0)
	
	var slash_tween = create_tween()
	slash_tween.tween_property(slash_sprite, "scale", Vector2(1.8, 1.8), 0.2)
	slash_tween.parallel().tween_property(slash_sprite, "modulate:a", 0.0, 0.22)
	slash_tween.tween_callback(func(): slash_sprite.visible = false)
	
	match element:
		"fire":
			fire_particles.global_position = fx_pos
			fire_particles.restart()
			fire_particles.emitting = true
		"lightning":
			thunder_particles.global_position = fx_pos
			thunder_particles.restart()
			thunder_particles.emitting = true
		_:
			spark_particles.global_position = fx_pos
			spark_particles.restart()
			spark_particles.emitting = true
