class_name ShopMenu
extends Control

@onready var gold_label: Label = $VBox/Header/GoldLabel
@onready var equip_label: Label = $VBox/CurrentEquipPanel/EquipLabel
@onready var btn_back: Button = $VBox/BottomBar/BtnBack
@onready var msg_label: Label = $VBox/MsgLabel
@onready var tabs: TabContainer = $VBox/ContentRow/TabContainer
@onready var preview_knight: Knight3D = $VBox/ContentRow/PreviewPanel/VBox/ViewportContainer/SubViewport/KnightPreview

var _preview_armor: String
var _preview_helmet: String
var _preview_sword: String

func _ready() -> void:
	btn_back.pressed.connect(_on_back_pressed)
	_preview_armor = GameState.catalog.equipped_armor
	_preview_helmet = GameState.catalog.equipped_helmet
	_preview_sword = GameState.catalog.equipped_sword
	_rebuild_tabs()
	update_shop_ui()

func update_shop_ui() -> void:
	gold_label.text = "Available Gold: %d" % GameState.profile.player_gold
	equip_label.text = "Rank: %s   |   Armor: %s   |   Helm: %s   |   Sword: %s" % [
		GameState.profile.get_rank_title(),
		GameState.catalog.equipped_armor.capitalize(),
		GameState.catalog.equipped_helmet.capitalize(),
		GameState.catalog.equipped_sword.capitalize(),
	]
	for tab in tabs.get_children():
		for btn in tab.get_children():
			if btn is Button and btn.has_meta("equip_key"):
				_update_btn(btn)

func _on_back_pressed() -> void:
	GameState.play_sfx("correct")
	SceneManager.change_scene("res://scenes/dungeon_map.tscn")

# ── Preview ──────────────────────────────────────────────────────────────────

func _preview_item(item_id: String) -> void:
	var data: Dictionary = GameState.catalog.COSMETIC_DATA.get(item_id, {})
	var category: String = data.get("category", "")
	match category:
		"armor":
			_preview_armor = item_id
		"helmet":
			_preview_helmet = item_id
		"sword":
			_preview_sword = item_id
	_apply_preview()

func _preview_reset() -> void:
	_preview_armor = GameState.catalog.equipped_armor
	_preview_helmet = GameState.catalog.equipped_helmet
	_preview_sword = GameState.catalog.equipped_sword
	_apply_preview()

func _apply_preview() -> void:
	if not is_instance_valid(preview_knight):
		return
	preview_knight.equip_armor(_preview_armor)
	preview_knight.equip_helmet(_preview_helmet)
	preview_knight.equip_sword(_preview_sword)

# ── Rebuild tabs from data ───────────────────────────────────────────────────

func _rebuild_tabs() -> void:
	for child in tabs.get_children():
		child.queue_free()
	_build_armor_tab()
	_build_helmet_tab()
	_build_sword_tab()

func _get_items(category: String) -> Array:
	var items: Array = []
	for key in GameState.catalog.COSMETIC_DATA:
		var d: Dictionary = GameState.catalog.COSMETIC_DATA[key]
		if d.get("category", "") == category:
			items.append(key)
	return items

func _build_tab(items: Array, owned_list: Array, equip_prop: String, tab_label: String) -> void:
	var scroll := ScrollContainer.new()
	scroll.name = tab_label
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tabs.add_child(scroll)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	scroll.add_child(grid)

	for item_id in items:
		var data: Dictionary = GameState.catalog.COSMETIC_DATA[item_id]
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(card)

		var vbox := VBoxContainer.new()
		vbox.add_theme_constant_override("separation", 4)
		card.add_child(vbox)

		# Color swatches row
		var swatch_row := HBoxContainer.new()
		swatch_row.add_theme_constant_override("separation", 0)
		vbox.add_child(swatch_row)

		var colors_to_show: Array[Color] = []
		if data.has("armor_color"):
			colors_to_show.append(data["armor_color"])
			if data.has("accent_color"):
				colors_to_show.append(data["accent_color"])
		elif data.has("helmet_color"):
			colors_to_show.append(data["helmet_color"])
			if data.has("plume_color"):
				colors_to_show.append(data["plume_color"])
		elif data.has("blade_color"):
			colors_to_show.append(data["blade_color"])
			if data.has("guard_color"):
				colors_to_show.append(data["guard_color"])
			if data.has("hilt_color"):
				colors_to_show.append(data["hilt_color"])
		else:
			colors_to_show.append(Color.WHITE)

		for c in colors_to_show:
			var swatch := ColorRect.new()
			swatch.custom_minimum_size = Vector2(0, 28)
			swatch.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			swatch.color = c
			swatch_row.add_child(swatch)

		# Name
		var name_lbl := Label.new()
		name_lbl.text = item_id.capitalize()
		name_lbl.add_theme_font_size_override("font_size", 14)
		name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vbox.add_child(name_lbl)

		# Description
		var desc_lbl := Label.new()
		desc_lbl.text = data.get("description", "")
		desc_lbl.add_theme_font_size_override("font_size", 11)
		desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_lbl.custom_minimum_size.y = 28
		vbox.add_child(desc_lbl)

		# Price label (for items that cost gold)
		var price: int = data.get("price", 0)
		if price > 0:
			var price_lbl := Label.new()
			price_lbl.text = "%d gold" % price
			price_lbl.add_theme_font_size_override("font_size", 11)
			price_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
			price_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			vbox.add_child(price_lbl)

		# Buy / Equip button
		var btn := Button.new()
		btn.set_meta("equip_key", item_id)
		btn.set_meta("owned_list", owned_list)
		btn.set_meta("equip_prop", equip_prop)
		btn.custom_minimum_size = Vector2(0, 32)
		btn.pressed.connect(_on_item_pressed.bind(item_id, owned_list, equip_prop))
		vbox.add_child(btn)

		# Hover to preview — mouse_entered / mouse_exited on the card
		card.mouse_entered.connect(_preview_item.bind(item_id))
		card.mouse_exited.connect(_preview_reset)

func _build_armor_tab() -> void:
	_build_tab(_get_items("armor"), GameState.catalog.owned_armors, "equipped_armor", "Armor")

func _build_helmet_tab() -> void:
	_build_tab(_get_items("helmet"), GameState.catalog.owned_helmets, "equipped_helmet", "Helmets")

func _build_sword_tab() -> void:
	_build_tab(_get_items("sword"), GameState.catalog.owned_swords, "equipped_sword", "Swords")

# ── Button state + actions ───────────────────────────────────────────────────

func _update_btn(btn: Button) -> void:
	var item_id: String = btn.get_meta("equip_key")
	var owned_list: Array = btn.get_meta("owned_list")
	var equip_prop: String = btn.get_meta("equip_prop")
	var price: int = GameState.catalog.COSMETIC_DATA[item_id].get("price", 0)
	var is_default: bool = price == 0

	if GameState.catalog[equip_prop] == item_id:
		btn.disabled = true
		btn.text = "Equipped"
	elif owned_list.has(item_id):
		btn.disabled = false
		btn.text = "Equip"
	elif is_default:
		btn.disabled = false
		btn.text = "Equip"
	else:
		btn.disabled = (GameState.profile.player_gold < price)
		btn.text = "Buy (%d gold)" % price

func _on_item_pressed(item_id: String, owned_list: Array, equip_prop: String) -> void:
	if owned_list.has(item_id) or GameState.catalog.COSMETIC_DATA[item_id].get("price", 0) == 0:
		GameState.catalog[equip_prop] = item_id
		msg_label.text = "Equipped %s!" % item_id.capitalize()
		GameState.play_sfx("correct")
	elif GameState.profile.player_gold >= GameState.catalog.COSMETIC_DATA[item_id]["price"]:
		GameState.profile.player_gold -= GameState.catalog.COSMETIC_DATA[item_id]["price"]
		owned_list.append(item_id)
		GameState.catalog[equip_prop] = item_id
		msg_label.text = "Purchased and equipped %s!" % item_id.capitalize()
		GameState.play_sfx("crit")
	else:
		msg_label.text = "Not enough gold!"
		GameState.play_sfx("wrong")
	_preview_reset()
	update_shop_ui()
