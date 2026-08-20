class_name DungeonMap
extends Control

@onready var stats_label: Label = $VBox/TopPanel/HBox/StatsLabel
@onready var gold_label: Label = $VBox/TopPanel/HBox/GoldLabel
@onready var cards_container: HBoxContainer = $VBox/CardsContainer

@onready var btn_shop: Button = $VBox/BottomBar/HBox/BtnShop
@onready var btn_title: Button = $VBox/BottomBar/HBox/BtnTitle

func _ready() -> void:
	btn_shop.pressed.connect(_on_shop_pressed)
	btn_title.pressed.connect(_on_title_pressed)
	
	GameState.stats_changed.connect(update_ui)
	update_ui()

func update_ui() -> void:
	stats_label.text = "🛡️ Sir Knight — %s   %s" % [
		GameState.profile.get_rank_title(),
		GameState.profile.get_hearts_display(),
	]
	stats_label.modulate = GameState.profile.get_rank_color()
	gold_label.text = "💰 Gold: %d  |  🔥 Best Streak: %d" % [GameState.profile.player_gold, GameState.profile.math_streak_record]
	_update_stage_cards()

func _update_stage_cards() -> void:
	for stage_id in range(1, 5):
		var card = cards_container.get_node_or_null("StageCard%d" % stage_id)
		if not card:
			continue
			
		var data = GameState.stages.STAGE_INFO.get(stage_id, {})
		var is_unlocked = (stage_id <= GameState.stages.unlocked_stage)
		
		var title_lbl = card.get_node("VBox/TitleLabel") as Label
		var math_lbl = card.get_node("VBox/MathTypeLabel") as Label
		var enemy_lbl = card.get_node("VBox/EnemyLabel") as Label
		var enter_btn = card.get_node("VBox/BtnEnter") as Button
		var lock_overlay = card.get_node_or_null("LockOverlay") as Control
		
		title_lbl.text = "Stage %d: %s" % [stage_id, data.get("name", "")]
		math_lbl.text = "📐 Math: %s" % MathGenerator.TIER_NAMES.get(data.get("tier", 0), "")
		enemy_lbl.text = "👹 %d Encounters • Boss: %s" % [GameState.stages.ENCOUNTERS_PER_STAGE, data.get("enemy_name", "")]
		
		if is_unlocked:
			enter_btn.disabled = false
			enter_btn.text = "⚔️ Enter Battle"
			if lock_overlay:
				lock_overlay.visible = false
			enter_btn.modulate = Color.WHITE
		else:
			enter_btn.disabled = true
			enter_btn.text = "🔒 Locked"
			if lock_overlay:
				lock_overlay.visible = true
			enter_btn.modulate = Color(0.6, 0.6, 0.6)
			
		if not enter_btn.pressed.is_connected(_on_enter_stage.bind(stage_id)):
			enter_btn.pressed.connect(_on_enter_stage.bind(stage_id))

func _on_enter_stage(stage_id: int) -> void:
	GameState.play_sfx("correct")
	GameState.stages.current_stage_id = stage_id
	GameState.stages.current_encounter_index = 0
	SceneManager.change_scene("res://scenes/infinity_arena_3d.tscn")

func _on_shop_pressed() -> void:
	GameState.play_sfx("correct")
	SceneManager.change_scene("res://scenes/shop_menu.tscn")

func _on_title_pressed() -> void:
	GameState.play_sfx("correct")
	SceneManager.change_scene("res://scenes/title_screen.tscn")
