## FloatingText3D – Spawns a 2D label that floats up and fades.
## Attach to a CanvasLayer, pass a world position which is projected to screen.
class_name FloatingText3D
extends Label

var _velocity: Vector2 = Vector2(randf_range(-18, 18), -110.0)
var _life: float = 1.0
var _elapsed: float = 0.0
var _camera: Camera3D

func setup(text_str: String, color: Color, is_crit: bool, cam: Camera3D, scale_mul: float = 1.0) -> void:
	text = text_str
	modulate = color
	_camera = cam
	
	var font_size := 28 if is_crit else 20
	font_size = int(font_size * scale_mul)
	add_theme_font_size_override("font_size", font_size)
	add_theme_color_override("font_outline_color", Color.BLACK)
	add_theme_constant_override("outline_size", 5)
	
	if is_crit:
		_velocity = Vector2(randf_range(-20, 20), -140.0)
		_life = 1.3
		scale = Vector2(1.25, 1.25)

func setup_at_world(text_str: String, color: Color, is_crit: bool, 
					world_pos: Vector3, cam: Camera3D, scale_mul: float = 1.0) -> void:
	setup(text_str, color, is_crit, cam, scale_mul)
	if cam:
		var screen_pos := cam.unproject_position(world_pos)
		position = screen_pos + Vector2(-size.x * 0.5, -20.0)

func _process(delta: float) -> void:
	_elapsed += delta
	position += _velocity * delta
	_velocity.y += 40.0 * delta  # Gravity slow-down
	modulate.a = 1.0 - (_elapsed / _life)
	if _elapsed >= _life:
		queue_free()
