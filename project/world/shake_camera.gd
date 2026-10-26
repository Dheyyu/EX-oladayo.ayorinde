class_name ShakeCamera extends Camera2D

@export var max_offset_pixels: float = 12.0
@export var trauma_decay_per_second: float = 2.5

var _trauma: float = 0.0


func _process(delta: float) -> void:
	_trauma = maxf(_trauma - trauma_decay_per_second * delta, 0.0)
	var shake_strength: float = _trauma * _trauma
	var random_direction: Vector2 = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0))
	offset = random_direction * max_offset_pixels * shake_strength


func shake(trauma_added: float) -> void:
	_trauma = minf(_trauma + trauma_added, 1.0)
