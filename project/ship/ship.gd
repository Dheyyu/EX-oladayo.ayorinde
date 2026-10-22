class_name Ship extends CharacterBody2D

@export var turn_speed_degrees: float = 240.0
@export var thrust_acceleration: float = 500.0
@export var max_speed: float = 450.0
@export var drift_deceleration: float = 80.0
@export var reverse_acceleration: float = 250.0


func _physics_process(delta: float) -> void:
	_turn(delta)
	_apply_thrust(delta)
	move_and_slide()
	_wrap_around_screen()


func _turn(delta: float) -> void:
	var turn_direction: float = Input.get_axis("turn_left", "turn_right")
	rotation += deg_to_rad(turn_speed_degrees) * turn_direction * delta


func _apply_thrust(delta: float) -> void:
	var forward: Vector2 = Vector2.RIGHT.rotated(rotation)
	if Input.is_action_pressed("thrust"):
		velocity += forward * thrust_acceleration * delta
	elif Input.is_action_pressed("reverse"):
		velocity -= forward * reverse_acceleration * delta
	else:
		velocity = velocity.move_toward(Vector2.ZERO, drift_deceleration * delta)
	velocity = velocity.limit_length(max_speed)


func _wrap_around_screen() -> void:
	var screen_size: Vector2 = get_viewport_rect().size
	position.x = wrapf(position.x, 0.0, screen_size.x)
	position.y = wrapf(position.y, 0.0, screen_size.y)
