class_name ScorePopup extends Node2D

@export var rise_pixels: float = 40.0
@export var lifetime_seconds: float = 0.7

var points: int = 0

@onready var _label: Label = $Label


func _ready() -> void:
	_label.text = "+%d" % points
	_float_away()


func _float_away() -> void:
	var tween: Tween = create_tween().set_parallel()
	tween.tween_property(self, "position:y", position.y - rise_pixels, lifetime_seconds)
	tween.tween_property(self, "modulate:a", 0.0, lifetime_seconds)
	tween.chain().tween_callback(queue_free)
