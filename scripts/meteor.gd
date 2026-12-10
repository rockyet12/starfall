extends Area2D

var velocity := Vector2.ZERO

var _shape := PackedVector2Array()
var _shattering := false


func _ready() -> void:
	z_index = 2
	rotation = randf() * TAU
	for i in 8:
		var angle := TAU * float(i) / 8.0
		var radius := 15.0 * randf_range(0.78, 1.08)
		_shape.append(Vector2(cos(angle), sin(angle)) * radius)
	queue_redraw()


func setup(velocity_: Vector2, size_: float) -> void:
	velocity = velocity_
	scale = Vector2.ONE * size_


func _physics_process(delta: float) -> void:
	if _shattering:
		return

	position += velocity * delta
	var view := get_viewport_rect().size
	if position.y > view.y + 90.0 or position.x < -140.0 or position.x > view.x + 140.0:
		queue_free()


func shatter() -> void:
	if _shattering:
		return
	_shattering = true
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)

	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "scale", scale * 1.9, 0.22)
	tween.tween_property(self, "modulate:a", 0.0, 0.22)
	tween.chain().tween_callback(queue_free)


func _draw() -> void:
	if _shape.is_empty():
		return

	draw_circle(Vector2.ZERO, 20.0, Color(1.0, 0.45, 0.3, 0.06))
	var outline := _shape.duplicate()
	outline.append(_shape[0])
	draw_colored_polygon(_shape, Color(0.16, 0.1, 0.14))
	draw_polyline(outline, Color(1.0, 0.48, 0.35), 2.0, true)
	draw_circle(Vector2(-3.0, -2.0), 5.0, Color(1.0, 0.62, 0.42, 0.55))
	draw_circle(Vector2(4.0, 3.0), 3.0, Color(1.0, 0.72, 0.5, 0.35))
