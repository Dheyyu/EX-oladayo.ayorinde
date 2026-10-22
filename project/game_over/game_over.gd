class_name GameOver extends CanvasLayer

const _MAIN_MENU_SCENE_UID: String = "uid://sr5myjx3nhgn"

@onready var _score_label: Label = %ScoreLabel
@onready var _wave_label: Label = %WaveLabel
@onready var _play_again_button: Button = %PlayAgainButton
@onready var _main_menu_button: Button = %MainMenuButton


func _ready() -> void:
	hide()
	_play_again_button.pressed.connect(_on_play_again_button_pressed)
	_main_menu_button.pressed.connect(_on_main_menu_button_pressed)


func show_results(score: int, wave_number: int) -> void:
	_score_label.text = "SCORE %d" % score
	_wave_label.text = "REACHED WAVE %d" % wave_number
	show()


func _on_play_again_button_pressed() -> void:
	get_tree().reload_current_scene()


func _on_main_menu_button_pressed() -> void:
	get_tree().change_scene_to_file(_MAIN_MENU_SCENE_UID)
