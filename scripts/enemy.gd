class_name Enemy
extends Node2D

signal attack_hit
signal animation_finished
signal died

@onready var sprite: Sprite2D = $Sprite2D
@onready var hearts_label: Label = $HeartsLabel
@onready var name_label: Label = $NameLabel
@onready var hit_particles: CPUParticles2D = $HitParticles

var enemy_name: String = "Goblin Scout"
var max_hearts: int = 3
var current_hearts: int = 3

var base_position: Vector2
var sprite_idle_y: float = -64.0
var is_animating: bool = false
var idle_time: float = 0.0
var is_dead: bool = false

func _ready() -> void:
	base_position = position

func _process(delta: float) -> void:
	if not is_animating and not is_dead:
		idle_time += delta * 2.5
		sprite.position.y = sprite_idle_y + sin(idle_time) * 4.0

func setup(stage_data: Dictionary) -> void:
	enemy_name = stage_data.get("enemy_name", "Monster")
	max_hearts = stage_data.get("hearts", 3)
	current_hearts = max_hearts
	is_dead = false
	visible = true
	modulate = Color.WHITE
	
	name_label.text = enemy_name
	var sprite_path = stage_data.get("sprite_path", "res://assets/sprites/enemy_goblin.png")
	var tex = load(sprite_path)
	if tex:
		sprite.texture = tex
		if stage_data.get("enemy_type") == "dragon":
			sprite.scale = Vector2(1.15, 1.15)
			sprite_idle_y = -90.0
			sprite.position = Vector2(0, sprite_idle_y)
			hearts_label.position.y = -220
			name_label.position.y = -250
		else:
			sprite.scale = Vector2(1.6, 1.6)
			sprite_idle_y = -64.0
			sprite.position = Vector2(0, sprite_idle_y)
			hearts_label.position.y = -150
			name_label.position.y = -180
			
	_update_hearts_display()

func _update_hearts_display() -> void:
	hearts_label.text = GameState.profile.get_enemy_hearts_display(current_hearts, max_hearts)

func take_damage(hearts_amount: int) -> void:
	current_hearts = maxi(0, current_hearts - hearts_amount)
	_update_hearts_display()
	
	is_animating = true
	hit_particles.restart()
	hit_particles.emitting = true
	
	var tween = create_tween()
	tween.tween_property(self, "position:x", base_position.x + 25.0, 0.08)
	tween.parallel().tween_property(sprite, "modulate", Color(1.0, 0.2, 0.2, 1.0), 0.08)
	
	tween.tween_property(self, "position:x", base_position.x - 10.0, 0.08)
	tween.tween_property(self, "position:x", base_position.x, 0.1)
	tween.parallel().tween_property(sprite, "modulate", Color.WHITE, 0.12)
	
	if current_hearts <= 0:
		is_dead = true
		tween.tween_interval(0.2)
		tween.tween_callback(func():
			_play_death_animation()
		)
	else:
		tween.tween_callback(func():
			is_animating = false
			animation_finished.emit()
		)

func _play_death_animation() -> void:
	var tween = create_tween().set_parallel(true)
	tween.tween_property(sprite, "modulate:a", 0.0, 0.6)
	tween.tween_property(sprite, "scale", sprite.scale * 0.7, 0.6)
	tween.tween_property(hearts_label, "modulate:a", 0.0, 0.3)
	tween.tween_property(name_label, "modulate:a", 0.0, 0.3)
	tween.chain().tween_callback(func():
		is_animating = false
		died.emit()
	)

func play_attack(target_pos: Vector2, on_hit: Callable = Callable()) -> void:
	if is_dead:
		return
		
	is_animating = true
	var strike_pos = Vector2(target_pos.x + 130.0, base_position.y)
	
	var tween = create_tween()
	tween.tween_property(self, "position", strike_pos, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	
	tween.tween_callback(func():
		GameState.play_sfx("hit")
		if on_hit.is_valid():
			on_hit.call()
		attack_hit.emit()
	)
	
	tween.tween_interval(0.25)
	
	tween.tween_property(self, "position", base_position, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_callback(func():
		is_animating = false
		animation_finished.emit()
	)
