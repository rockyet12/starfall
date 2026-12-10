extends Node2D

const STAR_COUNT := 170
const SPEED_MIN := 14.0
const SPEED_MAX := 110.0

var _stars: Array[Vector3] = []
var _sizes: Array[float] = []


func _ready() -> void:
	z_index = -10
	var view := get_viewport_rect().size
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	for i in STAR_COUNT:
		_stars.append(Vector3(
			rng.randf_range(0.0, view.x),
			rng.randf_range(0.0, view.y),
			rng.randf_range(SPEED_MIN, SPEED_MAX)
		))
		_sizes.append(rng.randf_range(0.7, 2.1))
	queue_redraw()


func _process(delta: float) -> void:
	var view := get_viewport_rect().size
	for i in _stars.size():
		var star := _stars[i]
		star.y += star.z * delta
		if star.y > view.y + 4.0:
			star.y = -4.0
			star.x = randf_range(0.0, view.x)
		_stars[i] = star
	queue_redraw()


func _draw() -> void:
	for i in _stars.size():
		var star := _stars[i]
		var depth := inverse_lerp(SPEED_MIN, SPEED_MAX, star.z)
		var color := Color(0.55, 0.72, 1.0, lerpf(0.18, 0.75, depth))
		draw_circle(Vector2(star.x, star.y), _sizes[i] * lerpf(0.7, 1.3, depth), color)
