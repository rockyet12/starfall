extends Area2D

signal hit
signal orb_collected(points: int)

const SPEED := 640.0
const ACCELERATION := 5200.0
const FRICTION := 4200.0
const INVULNERABLE_TIME := 1.3
const EDGE_MARGIN := Vector2(24.0, 28.0)

var _ship := PackedVector2Array([
	Vector2(0.0, -19.0),
	Vector2(12.0, 11.0),
	Vector2(0.0, 5.0),
	Vector2(-12.0, 11.0),
])

var velocity := Vector2.ZERO
var alive := true

var _invuln := 0.0


func _ready() -> void:
	z_index = 5
	area_entered.connect(_on_area_entered)


func _process(delta: float) -> void:
	if _invuln > 0.0:
		_invuln = maxf(0.0, _invuln - delta)
		modulate.a = 0.3 if fmod(_invuln, 0.14) < 0.08 else 1.0
	else:
		modulate.a = 1.0

	rotation = lerp(rotation, clampf(velocity.x / SPEED, -1.0, 1.0) * 0.32, 12.0 * delta)
	queue_redraw()


func _physics_process(delta: float) -> void:
	if not alive:
		return

	var direction := Vector2(
		Input.get_axis("ui_left", "ui_right"),
		Input.get_axis("ui_up", "ui_down")
	)
	if Input.is_physical_key_pressed(KEY_A):
		direction.x -= 1.0
	if Input.is_physical_key_pressed(KEY_D):
		direction.x += 1.0
	if Input.is_physical_key_pressed(KEY_W):
		direction.y -= 1.0
	if Input.is_physical_key_pressed(KEY_S):
		direction.y += 1.0
	direction = direction.limit_length(1.0)

	if direction != Vector2.ZERO:
		velocity = velocity.move_toward(direction * SPEED, ACCELERATION * delta)
	else:
		velocity = velocity.move_toward(Vector2.ZERO, FRICTION * delta)

	position += velocity * delta
	var view := get_viewport_rect().size
	position = position.clamp(EDGE_MARGIN, view - EDGE_MARGIN)


func reset() -> void:
	alive = true
	visible = true
	monitoring = true
	_invuln = 0.0
	velocity = Vector2.ZERO
	rotation = 0.0
	modulate.a = 1.0
	position = get_viewport_rect().size * 0.5
	set_process(true)
	set_physics_process(true)
	queue_redraw()


func die() -> void:
	alive = false
	visible = false
	monitoring = false
	velocity = Vector2.ZERO
	set_process(false)
	set_physics_process(false)


func start_invulnerability() -> void:
	_invuln = INVULNERABLE_TIME


func _on_area_entered(area) -> void:
	if not alive:
		return

	if area.is_in_group("meteors"):
		if _invuln > 0.0:
			return
		area.shatter()
		hit.emit()
	elif area.is_in_group("orbs"):
		var points: int = area.points
		area.collect()
		orb_collected.emit(points)


func _draw() -> void:
	draw_circle(Vector2.ZERO, 30.0, Color(0.36, 0.95, 1.0, 0.05))
	draw_circle(Vector2.ZERO, 20.0, Color(0.36, 0.95, 1.0, 0.09))

	draw_colored_polygon(_ship, Color(0.06, 0.11, 0.16))
	var outline := _ship.duplicate()
	outline.append(_ship[0])
	draw_polyline(outline, Color(0.45, 0.96, 1.0), 2.2, true)
	draw_circle(Vector2(0.0, -3.0), 4.0, Color(0.9, 1.0, 1.0))

	var flame := 6.0 + sin(Time.get_ticks_msec() * 0.05) * 3.0
	var fire := Color(1.0, 0.55, 0.25, 0.9)
	draw_line(Vector2(-5.0, 10.0), Vector2(0.0, 12.0 + flame), fire, 2.5, true)
	draw_line(Vector2(5.0, 10.0), Vector2(0.0, 12.0 + flame), fire, 2.5, true)
