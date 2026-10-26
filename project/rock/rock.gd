class_name Rock extends Area2D

signal destroyed(rock: Rock, was_shot: bool)

enum Size { SMALL, MEDIUM, BIG }

const _COLLISION_RADIUS_BY_SIZE: Dictionary[Size, float] = {
	Size.SMALL: 13.0,
	Size.MEDIUM: 20.0,
	Size.BIG: 42.0,
}

const _POINTS_BY_SIZE: Dictionary[Size, int] = {
	Size.SMALL: 100,
	Size.MEDIUM: 50,
	Size.BIG: 20,
}

@export var big_texture: Texture2D
@export var medium_texture: Texture2D
@export var small_texture: Texture2D
@export var max_spin_degrees: float = 90.0
@export var break_sound: AudioStream
@export var break_volume_db: float = -12.0
@export var debris_scene: PackedScene

var size: Size = Size.BIG
var velocity: Vector2 = Vector2.ZERO

var _spin_speed: float = 0.0

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _collision_shape: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	_sprite.texture = _texture_for_size()
	_collision_shape.shape = _circle_for_size()
	_spin_speed = deg_to_rad(randf_range(-max_spin_degrees, max_spin_degrees))
	area_entered.connect(_on_area_entered)
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	position += velocity * delta
	rotation += _spin_speed * delta
	_wrap_around_screen()


func get_points() -> int:
	return _POINTS_BY_SIZE[size]


func _texture_for_size() -> Texture2D:
	match size:
		Size.SMALL:
			return small_texture
		Size.MEDIUM:
			return medium_texture
	return big_texture


func _circle_for_size() -> CircleShape2D:
	var circle: CircleShape2D = CircleShape2D.new()
	circle.radius = _COLLISION_RADIUS_BY_SIZE[size]
	return circle


func _wrap_around_screen() -> void:
	var screen_size: Vector2 = get_viewport_rect().size
	position.x = wrapf(position.x, 0.0, screen_size.x)
	position.y = wrapf(position.y, 0.0, screen_size.y)


func _on_area_entered(area: Area2D) -> void:
	if area is Laser:
		area.queue_free()
		_break_apart(true)


func _on_body_entered(body: Node2D) -> void:
	var ship: Ship = body as Ship
	if ship != null and ship.try_take_hit():
		_break_apart(false)


func _break_apart(was_shot: bool) -> void:
	_play_break_sound()
	_spawn_debris()
	destroyed.emit(self, was_shot)
	queue_free()


func _play_break_sound() -> void:
	var sound_player: AudioStreamPlayer = AudioStreamPlayer.new()
	sound_player.stream = break_sound
	sound_player.volume_db = break_volume_db
	sound_player.autoplay = true
	sound_player.finished.connect(sound_player.queue_free)
	add_sibling.call_deferred(sound_player)


func _spawn_debris() -> void:
	var debris: RockDebris = debris_scene.instantiate()
	debris.position = position
	add_sibling.call_deferred(debris)
