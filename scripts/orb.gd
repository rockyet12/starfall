extends Area2D

const LIFETIME := 7.0
const FADE_TIME := 1.2
const POINTS := 25

var points := POINTS

var _age := 0.0
var _phase := 0.0
var _taken := false


func _ready() -> void:
	z_index = 1
	_phase = randf() * TAU
	queue_redraw()


func _process(delta: float) -> void:
	if _taken:
		return

	_age += delta
	_phase += delta * 3.0

	if _age > LIFETIME:
		visible = fmod(_age, 0.25) < 0.14
		if _age > LIFETIME + FADE_TIME:
			queue_free()

	queue_redraw()


func collect() -> void:
	if _taken:
		return
	_taken = true
	set_process(false)
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)

	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "scale", scale * 2.2, 0.18)
	tween.tween_property(self, "modulate:a", 0.0, 0.18)
	tween.chain().tween_callback(queue_free)


func _draw() -> void:
	var pulse := 1.0 + sin(_phase) * 0.08
	draw_circle(Vector2.ZERO, 24.0 * pulse, Color(0.36, 0.95, 1.0, 0.07))
	draw_circle(Vector2.ZERO, 16.0 * pulse, Color(0.36, 0.95, 1.0, 0.16))
	draw_arc(Vector2.ZERO, 16.0 * pulse, 0.0, TAU, 40, Color(0.45, 0.96, 1.0, 0.85), 2.0, true)
	draw_circle(Vector2.ZERO, 5.0, Color(0.86, 1.0, 1.0))
