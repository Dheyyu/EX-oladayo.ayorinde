class_name Ship extends CharacterBody2D

signal lives_changed(lives: int)
signal destroyed

@export var turn_speed_degrees: float = 240.0
@export var thrust_acceleration: float = 500.0
@export var max_speed: float = 450.0
@export var drift_deceleration: float = 80.0
@export var reverse_acceleration: float = 250.0
@export var laser_scene: PackedScene
@export var fire_sound: AudioStream
@export var seconds_between_shots: float = 0.25
@export var screen_margin: float = 30.0
@export var max_lives: int = 3
@export var hit_sound: AudioStream
@export var destroyed_sound: AudioStream

var _seconds_until_next_shot: float = 0.0
var _lives: int = 0

@onready var _muzzle: Marker2D = $Muzzle
@onready var _invincibility_timer: Timer = $InvincibilityTimer
@onready var _animation_player: AnimationPlayer = $AnimationPlayer


func _ready() -> void:
	_lives = max_lives
	_invincibility_timer.timeout.connect(_on_invincibility_timer_timeout)


func _physics_process(delta: float) -> void:
	_turn(delta)
	_apply_thrust(delta)
	move_and_slide()
	_stay_on_screen()
	_fire_when_ready(delta)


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


func _stay_on_screen() -> void:
	var top_left_limit: Vector2 = Vector2(screen_margin, screen_margin)
	var bottom_right_limit: Vector2 = get_viewport_rect().size - top_left_limit
	var clamped_position: Vector2 = position.clamp(top_left_limit, bottom_right_limit)
	if clamped_position.x != position.x:
		velocity.x = 0.0
	if clamped_position.y != position.y:
		velocity.y = 0.0
	position = clamped_position


func _fire_when_ready(delta: float) -> void:
	_seconds_until_next_shot -= delta
	if Input.is_action_pressed("shoot") and _seconds_until_next_shot <= 0.0:
		_fire_laser()
		_seconds_until_next_shot = seconds_between_shots


func _fire_laser() -> void:
	var laser: Laser = laser_scene.instantiate()
	add_sibling(laser)
	laser.global_position = _muzzle.global_position
	laser.global_rotation = global_rotation
	_play_sound(fire_sound)


func _play_sound(sound: AudioStream) -> void:
	var sound_player: AudioStreamPlayer = AudioStreamPlayer.new()
	sound_player.stream = sound
	add_sibling(sound_player)
	sound_player.play()
	sound_player.finished.connect(sound_player.queue_free)


func try_take_hit() -> bool:
	if not _invincibility_timer.is_stopped():
		return false
	_lives -= 1
	lives_changed.emit(_lives)
	if _lives <= 0:
		_explode()
	else:
		_play_sound(hit_sound)
		_invincibility_timer.start()
		_animation_player.play("blink")
	return true


func _explode() -> void:
	_play_sound(destroyed_sound)
	destroyed.emit()
	queue_free()


func _on_invincibility_timer_timeout() -> void:
	_animation_player.stop()
