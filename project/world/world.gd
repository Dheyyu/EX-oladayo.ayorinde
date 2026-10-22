class_name World extends Node2D

const _PIECES_PER_SPLIT: int = 2

@export var rock_scene: PackedScene
@export var rocks_per_wave: int = 4
@export var min_rock_speed: float = 60.0
@export var max_rock_speed: float = 140.0


func _ready() -> void:
	_spawn_wave()


func _spawn_wave() -> void:
	for _rock_number in rocks_per_wave:
		_spawn_rock(Rock.Size.BIG, _random_edge_position())


func _spawn_rock(rock_size: Rock.Size, spawn_position: Vector2) -> void:
	var rock: Rock = rock_scene.instantiate()
	rock.size = rock_size
	rock.position = spawn_position
	rock.velocity = _random_rock_velocity()
	rock.destroyed.connect(_on_rock_destroyed)
	add_child.call_deferred(rock)


func _random_rock_velocity() -> Vector2:
	var direction: Vector2 = Vector2.RIGHT.rotated(randf() * TAU)
	return direction * randf_range(min_rock_speed, max_rock_speed)


func _random_edge_position() -> Vector2:
	var screen_size: Vector2 = get_viewport_rect().size
	if randf() < 0.5:
		return Vector2(randf() * screen_size.x, 0.0)
	return Vector2(0.0, randf() * screen_size.y)


func _on_rock_destroyed(rock: Rock) -> void:
	if rock.size == Rock.Size.SMALL:
		return
	var smaller_size: Rock.Size = (rock.size - 1) as Rock.Size
	for _piece_number in _PIECES_PER_SPLIT:
		_spawn_rock(smaller_size, rock.position)
