class_name World extends Node2D

signal wave_started(wave_number: int)
signal wave_countdown_ticked(seconds_left: int)
signal score_changed(score: int)

const _PIECES_PER_SPLIT: int = 2
const _SECONDS_PER_COUNT: float = 1.0

@export var ship: Ship
@export var game_over_screen: GameOver
@export var camera: ShakeCamera
@export var rock_break_shake: float = 0.3
@export var ship_hit_shake: float = 0.8
@export var seconds_before_game_over: float = 1.0
@export var rock_scene: PackedScene
@export var score_popup_scene: PackedScene
@export var first_wave_rock_count: int = 6
@export var rocks_added_per_wave: int = 2
@export var seconds_between_waves: float = 1.0
@export var countdown_from: int = 3
@export var safe_spawn_distance: float = 200.0
@export var min_rock_speed: float = 90.0
@export var max_rock_speed: float = 180.0
@export var rock_speed_added_per_wave: float = 15.0

var _wave_number: int = 0
var _rocks_remaining: int = 0
var _score: int = 0


func _ready() -> void:
	ship.destroyed.connect(_on_ship_destroyed)
	ship.lives_changed.connect(_on_ship_lives_changed)
	_begin_wave()


func _begin_wave() -> void:
	_wave_number += 1
	wave_started.emit(_wave_number)
	await _wait_seconds(_SECONDS_PER_COUNT)
	for seconds_left: int in range(countdown_from, 0, -1):
		wave_countdown_ticked.emit(seconds_left)
		await _wait_seconds(_SECONDS_PER_COUNT)
	_spawn_rocks_for_wave()


func _spawn_rocks_for_wave() -> void:
	var rock_count: int = first_wave_rock_count + (_wave_number - 1) * rocks_added_per_wave
	for _rock_number in rock_count:
		_spawn_rock(Rock.Size.BIG, _random_safe_spawn_position())


func _spawn_rock(rock_size: Rock.Size, spawn_position: Vector2) -> void:
	var rock: Rock = rock_scene.instantiate()
	rock.size = rock_size
	rock.position = spawn_position
	rock.velocity = _random_rock_velocity()
	rock.destroyed.connect(_on_rock_destroyed)
	add_child.call_deferred(rock)
	_rocks_remaining += 1


func _random_rock_velocity() -> Vector2:
	var direction: Vector2 = Vector2.RIGHT.rotated(randf() * TAU)
	var wave_speed_bonus: float = (_wave_number - 1) * rock_speed_added_per_wave
	return direction * (randf_range(min_rock_speed, max_rock_speed) + wave_speed_bonus)


func _random_safe_spawn_position() -> Vector2:
	var spawn_position: Vector2 = _random_edge_position()
	while _is_too_close_to_ship(spawn_position):
		spawn_position = _random_edge_position()
	return spawn_position


func _random_edge_position() -> Vector2:
	var screen_size: Vector2 = get_viewport_rect().size
	if randf() < 0.5:
		return Vector2(randf() * screen_size.x, 0.0)
	return Vector2(0.0, randf() * screen_size.y)


func _is_too_close_to_ship(point: Vector2) -> bool:
	return is_instance_valid(ship) and point.distance_to(ship.position) < safe_spawn_distance


func _split_rock(rock: Rock) -> void:
	if rock.size == Rock.Size.SMALL:
		return
	var smaller_size: Rock.Size = (rock.size - 1) as Rock.Size
	for _piece_number in _PIECES_PER_SPLIT:
		_spawn_rock(smaller_size, rock.position)


func _start_next_wave_after_pause() -> void:
	await _wait_seconds(seconds_between_waves)
	_begin_wave()


func _wait_seconds(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _add_points(points: int) -> void:
	_score += points
	score_changed.emit(_score)


func _show_score_popup(points: int, popup_position: Vector2) -> void:
	var popup: ScorePopup = score_popup_scene.instantiate()
	popup.points = points
	popup.position = popup_position
	add_child(popup)


func _on_rock_destroyed(rock: Rock, was_shot: bool) -> void:
	camera.shake(rock_break_shake)
	_rocks_remaining -= 1
	if was_shot:
		_add_points(rock.get_points())
		_show_score_popup(rock.get_points(), rock.position)
	_split_rock(rock)
	if _rocks_remaining == 0:
		_start_next_wave_after_pause()


func _on_ship_destroyed() -> void:
	await _wait_seconds(seconds_before_game_over)
	game_over_screen.show_results(_score, _wave_number)


func _on_ship_lives_changed(_lives: int) -> void:
	camera.shake(ship_hit_shake)
