class_name TitleScreen
extends Control

@onready var btn_play: Button = $VBox/Buttons/BtnPlay
@onready var btn_shop: Button = $VBox/Buttons/BtnShop
@onready var btn_help: Button = $VBox/Buttons/BtnHelp
@onready var how_to_play_modal: HowToPlayModal = $HowToPlayModal
@onready var knight_art: TextureRect = $KnightIllustration

var bob_time: float = 0.0

func _ready() -> void:
	btn_play.pressed.connect(_on_play_pressed)
	btn_shop.pressed.connect(_on_shop_pressed)
	btn_help.pressed.connect(_on_help_pressed)
	btn_play.grab_focus()

func _process(delta: float) -> void:
	bob_time += delta * 2.5
	if knight_art:
		knight_art.position.y = -120.0 + sin(bob_time) * 6.0

func _on_play_pressed() -> void:
	GameState.play_sfx("correct")
	SceneManager.change_scene("res://scenes/dungeon_map.tscn")

func _on_shop_pressed() -> void:
	GameState.play_sfx("correct")
	SceneManager.change_scene("res://scenes/shop_menu.tscn")

func _on_help_pressed() -> void:
	GameState.play_sfx("correct")
	how_to_play_modal.show_modal()
