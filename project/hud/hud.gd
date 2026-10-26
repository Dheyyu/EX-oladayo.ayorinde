extends CanvasLayer

@export var world: World
@export var ship: Ship

@onready var _score_label: Label = %ScoreLabel
@onready var _wave_label: Label = %WaveLabel
@onready var _life_icons: HBoxContainer = %LifeIcons
@onready var _announcement_label: Label = %AnnouncementLabel
@onready var _announcement_timer: Timer = $AnnouncementTimer


func _ready() -> void:
	world.score_changed.connect(_on_world_score_changed)
	world.wave_started.connect(_on_world_wave_started)
	ship.lives_changed.connect(_on_ship_lives_changed)
	world.wave_countdown_ticked.connect(_on_world_wave_countdown_ticked)
	_announcement_timer.timeout.connect(_announcement_label.hide)


func _show_lives(lives: int) -> void:
	for icon_index: int in _life_icons.get_child_count():
		var life_icon: Control = _life_icons.get_child(icon_index) as Control
		life_icon.visible = icon_index < lives


func _announce(message: String) -> void:
	_announcement_label.text = message
	_announcement_label.show()
	_announcement_timer.start()


func _on_world_score_changed(score: int) -> void:
	_score_label.text = "SCORE %d" % score


func _on_world_wave_started(wave_number: int) -> void:
	_wave_label.text = "WAVE %d" % wave_number
	_announce("WAVE %d" % wave_number)


func _on_world_wave_countdown_ticked(seconds_left: int) -> void:
	_announce("%d" % seconds_left)


func _on_ship_lives_changed(lives: int) -> void:
	_show_lives(lives)
