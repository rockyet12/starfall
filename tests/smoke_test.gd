extends SceneTree

var _main: Node
var _failures := 0


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	_main = load("res://scenes/main.tscn").instantiate()
	root.add_child(_main)
	await process_frame
	await process_frame

	_check(not _main.running, "boots into the title screen")
	_check(_main.get_node("World/Player").visible == false, "player hidden on the title screen")

	_main._start_game()
	await process_frame
	_check(_main.running, "game starts")
	_check(_main.score == 0 and _main.lives == 3, "fresh run has zero score and three lives")

	for i in 180:
		await process_frame
	_check(_main.elapsed > 1.0, "clock advances (elapsed=%.3f)" % _main.elapsed)
	_check(_main.get_node("World/Meteors").get_child_count() > 0, "meteors spawn")

	var score_before: int = _main.score
	_main._on_orb_collected(25)
	_check(_main.score == score_before + 25, "orbs add score")

	var player = _main.get_node("World/Player")
	var meteor = load("res://scenes/meteor.tscn").instantiate()
	meteor.position = player.position
	_main.get_node("World/Meteors").add_child(meteor)
	await physics_frame
	await physics_frame
	_check(_main.lives == 2, "collision with a meteor costs a life")

	_main._on_player_hit()
	_main._on_player_hit()
	await process_frame
	_check(not _main.running, "third hit ends the run")
	_check(_main.best >= _main.score, "best score is kept")

	_main._start_game()
	await process_frame
	_check(_main.running and _main.lives == 3 and _main.score == 0, "restart resets the run")

	if _failures > 0:
		print("SMOKE FAILED: %d check(s)" % _failures)
		quit(1)
	else:
		print("SMOKE OK")
		quit(0)


func _check(condition: bool, label: String) -> void:
	if condition:
		print("  ok   %s" % label)
	else:
		_failures += 1
		printerr("  FAIL %s" % label)
