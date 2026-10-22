extends Control

@export var world_scene: PackedScene

@onready var _play_button: Button = %PlayButton


func _ready() -> void:
	_play_button.pressed.connect(_on_play_button_pressed)
	_play_button.grab_focus()


func _on_play_button_pressed() -> void:
	get_tree().change_scene_to_packed(world_scene)
