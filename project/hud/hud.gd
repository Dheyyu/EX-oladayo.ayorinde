extends CanvasLayer

@export var world: World
@export var ship: Ship

@onready var _score_label: Label = %ScoreLabel
@onready var _wave_label: Label = %WaveLabel
@onready var _life_icons: HBoxContainer = %LifeIcons


func _ready() -> void:
	world.score_changed.connect(_on_world_score_changed)
	world.wave_started.connect(_on_world_wave_started)
	ship.lives_changed.connect(_on_ship_lives_changed)


func _show_lives(lives: int) -> void:
	for icon_index: int in _life_icons.get_child_count():
		var life_icon: Control = _life_icons.get_child(icon_index) as Control
		life_icon.visible = icon_index < lives


func _on_world_score_changed(score: int) -> void:
	_score_label.text = "SCORE %d" % score


func _on_world_wave_started(wave_number: int) -> void:
	_wave_label.text = "WAVE %d" % wave_number


func _on_ship_lives_changed(lives: int) -> void:
	_show_lives(lives)
