class_name SceneManagerSingleton
extends CanvasLayer

var is_transitioning: bool = false
var color_rect: ColorRect

func _ready() -> void:
	layer = 100
	color_rect = ColorRect.new()
	color_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	color_rect.color = Color(0.04, 0.05, 0.08, 0.0)
	color_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(color_rect)

func change_scene(scene_path: String) -> void:
	if is_transitioning:
		return
	is_transitioning = true
	color_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	
	var tween = create_tween()
	tween.tween_property(color_rect, "color:a", 1.0, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_callback(func():
		var err = get_tree().change_scene_to_file(scene_path)
		if err != OK:
			push_error("Failed to load scene: %s" % scene_path)
	)
	tween.tween_interval(0.05)
	tween.tween_property(color_rect, "color:a", 0.0, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_callback(func():
		color_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		is_transitioning = false
	)
