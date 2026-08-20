class_name FloatingText
extends Node2D

@onready var label: Label = $Label

func setup(text_content: String, color: Color = Color.WHITE, is_crit: bool = false, custom_scale: float = 1.0) -> void:
	# If called before ready
	if not label:
		label = $Label
	label.text = text_content
	label.modulate = color
	
	if is_crit:
		label.add_theme_font_size_override("font_size", 28)
		scale = Vector2(1.5, 1.5) * custom_scale
	else:
		label.add_theme_font_size_override("font_size", 20)
		scale = Vector2(1.0, 1.0) * custom_scale
		
	var tween = create_tween().set_parallel(true)
	var random_x = randf_range(-30, 30)
	var target_pos = position + Vector2(random_x, -70)
	
	# Float upward with arc
	tween.tween_property(self, "position", target_pos, 0.85).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	# Punch scale effect
	tween.tween_property(self, "scale", scale * 1.25, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.chain().tween_property(self, "scale", scale * 0.9, 0.65)
	# Fade out
	tween.chain().tween_property(self, "modulate:a", 0.0, 0.35)
	tween.chain().tween_callback(queue_free)
