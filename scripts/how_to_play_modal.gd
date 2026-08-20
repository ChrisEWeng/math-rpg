class_name HowToPlayModal
extends Control

@onready var modal_panel: PanelContainer = $CenterContainer/ModalPanel
@onready var btn_close: Button = $CenterContainer/ModalPanel/VBox/BtnCloseHelp

func _ready() -> void:
	visible = false
	btn_close.pressed.connect(hide_modal)

func show_modal() -> void:
	visible = true
	modal_panel.scale = Vector2(0.85, 0.85)
	modal_panel.modulate.a = 0.0
	var tween = create_tween().set_parallel(true)
	tween.tween_property(modal_panel, "scale", Vector2(1.0, 1.0), 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(modal_panel, "modulate:a", 1.0, 0.15)
	btn_close.grab_focus()

func hide_modal() -> void:
	var tween = create_tween()
	tween.tween_property(modal_panel, "scale", Vector2(0.9, 0.9), 0.12)
	tween.parallel().tween_property(modal_panel, "modulate:a", 0.0, 0.12)
	tween.tween_callback(func(): visible = false)
