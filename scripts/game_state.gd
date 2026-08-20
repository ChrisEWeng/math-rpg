class_name GameStateSingleton
extends Node

signal stats_changed

var profile: PlayerProfile
var catalog: EquipCatalog
var stages: StageDirectory

var sfx_players: Dictionary = {}

func _ready() -> void:
	profile = PlayerProfile.new()
	catalog = EquipCatalog.new()
	stages = StageDirectory.new()
	profile.stats_changed.connect(func(): stats_changed.emit())
	_init_sfx()

func _init_sfx() -> void:
	var sfx_list = ["hit", "crit", "correct", "wrong", "victory", "slash", "heal"]
	for sfx in sfx_list:
		var stream = load("res://assets/audio/%s.wav" % sfx)
		if stream:
			var p = AudioStreamPlayer.new()
			p.stream = stream
			p.volume_db = -4.0
			add_child(p)
			sfx_players[sfx] = p

func play_sfx(sfx_name: String) -> void:
	if sfx_players.has(sfx_name):
		sfx_players[sfx_name].play()

func complete_stage(stage_id: int) -> void:
	profile.total_enemies_defeated += 1
	if stage_id >= stages.unlocked_stage and stages.unlocked_stage < 4:
		stages.unlocked_stage = stage_id + 1
