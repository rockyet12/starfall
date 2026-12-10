extends Node2D

const MeteorScene := preload("res://scenes/meteor.tscn")
const OrbScene := preload("res://scenes/orb.tscn")

const START_LIVES := 3
const MAX_METEORS := 40
const METEOR_INTERVAL_START := 0.9
const METEOR_INTERVAL_MIN := 0.2
const METEOR_INTERVAL_RAMP := 0.011
const ORB_INTERVAL := 1.7
const RESTART_LOCK := 0.7

@onready var world: Node2D = $World
@onready var meteors: Node2D = $World/Meteors
@onready var orbs: Node2D = $World/Orbs
@onready var player = $World/Player
@onready var hud = $HUD

var score := 0
var best := 0
var lives := START_LIVES
var running := false
var elapsed := 0.0

var _meteor_timer := 0.0
var _orb_timer := 0.0
var _score_timer := 0.0
var _shake := 0.0
var _restart_lock := 0.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	player.hit.connect(_on_player_hit)
	player.orb_collected.connect(_on_orb_collected)
	player.die()
	hud.set_values(score, lives, best, START_LIVES)
	hud.show_title(true)


func _process(delta: float) -> void:
	_update_shake(delta)
	if _restart_lock > 0.0:
		_restart_lock = maxf(0.0, _restart_lock - delta)
	if not running:
		return

	elapsed += delta
	_score_timer += delta
	if _score_timer >= 1.0:
		_score_timer -= 1.0
		score += 1
		hud.set_values(score, lives, best, START_LIVES)

	_meteor_timer -= delta
	if _meteor_timer <= 0.0:
		_meteor_timer = _meteor_interval()
		_spawn_meteor()

	_orb_timer -= delta
	if _orb_timer <= 0.0:
		_orb_timer = ORB_INTERVAL * _rng.randf_range(0.8, 1.2)
		_spawn_orb()


func _unhandled_input(event: InputEvent) -> void:
	if running or _restart_lock > 0.0:
		return

	var wants_start := event.is_action_pressed("ui_accept")
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		wants_start = true
	if wants_start:
		_start_game()


func _meteor_interval() -> float:
	return maxf(METEOR_INTERVAL_MIN, METEOR_INTERVAL_START - elapsed * METEOR_INTERVAL_RAMP)


func _spawn_meteor() -> void:
	if meteors.get_child_count() >= MAX_METEORS:
		return
	var view := get_viewport_rect().size
	var speed_scale := 1.0 + minf(elapsed, 75.0) * 0.02
	var meteor = MeteorScene.instantiate()
	meteor.position = Vector2(_rng.randf_range(50.0, view.x - 50.0), -60.0)
	meteor.setup(
		Vector2(_rng.randf_range(-80.0, 80.0), _rng.randf_range(190.0, 260.0)) * speed_scale,
		_rng.randf_range(0.55, 1.45)
	)
	meteors.add_child(meteor)


func _spawn_orb() -> void:
	var view := get_viewport_rect().size
	var orb = OrbScene.instantiate()
	orb.position = Vector2(
		_rng.randf_range(80.0, view.x - 80.0),
		_rng.randf_range(100.0, view.y - 110.0)
	)
	orbs.add_child(orb)


func _start_game() -> void:
	for node in meteors.get_children():
		node.queue_free()
	for node in orbs.get_children():
		node.queue_free()

	score = 0
	lives = START_LIVES
	elapsed = 0.0
	_meteor_timer = 0.5
	_orb_timer = ORB_INTERVAL * 0.8
	_score_timer = 0.0
	running = true

	player.reset()
	hud.show_title(false)
	hud.show_game_over(false, 0, 0)
	hud.set_values(score, lives, best, START_LIVES)


func _game_over() -> void:
	running = false
	best = maxi(best, score)
	player.die()
	_shake = 1.8
	_burst(player.global_position, Color("7be7ff"), 26)
	_restart_lock = RESTART_LOCK
	hud.set_values(score, lives, best, START_LIVES)
	hud.show_game_over(true, score, best)


func _on_player_hit() -> void:
	if not running:
		return

	lives -= 1
	_shake = 1.0
	_burst(player.global_position, Color("ff7a5c"), 16)

	if lives <= 0:
		_game_over()
	else:
		player.start_invulnerability()
		hud.set_values(score, lives, best, START_LIVES)


func _on_orb_collected(points: int) -> void:
	if not running:
		return

	score += points
	_burst(player.global_position, Color("5cf2ff"), 12)
	hud.set_values(score, lives, best, START_LIVES)


func _update_shake(delta: float) -> void:
	if _shake <= 0.0:
		world.position = Vector2.ZERO
		return
	_shake = maxf(0.0, _shake - delta * 2.6)
	var amount := _shake * _shake * 12.0
	world.position = Vector2(_rng.randf_range(-amount, amount), _rng.randf_range(-amount, amount))


func _burst(at: Vector2, color: Color, amount: int) -> void:
	var particles := CPUParticles2D.new()
	particles.position = at
	particles.one_shot = true
	particles.emitting = true
	particles.amount = amount
	particles.lifetime = 0.55
	particles.explosiveness = 0.92
	particles.direction = Vector2.UP
	particles.spread = 180.0
	particles.gravity = Vector2(0.0, 260.0)
	particles.initial_velocity_min = 80.0
	particles.initial_velocity_max = 340.0
	particles.scale_amount_min = 1.2
	particles.scale_amount_max = 3.4
	particles.color = color
	particles.z_index = 8
	add_child(particles)
	get_tree().create_timer(1.2).timeout.connect(particles.queue_free)
