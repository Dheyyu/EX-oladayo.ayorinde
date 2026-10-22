class_name Laser extends Area2D

@export var speed: float = 900.0
@export var lifetime_seconds: float = 1.0

var _seconds_alive: float = 0.0


func _physics_process(delta: float) -> void:
	position += Vector2.RIGHT.rotated(rotation) * speed * delta
	_seconds_alive += delta
	if _seconds_alive >= lifetime_seconds:
		queue_free()
