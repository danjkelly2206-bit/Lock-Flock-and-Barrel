extends SceneTree
## Automated check of the flight test. Run from the repo folder with:
##   Godot_v4.8-stable_win64_console.exe --headless --path game -s res://tests/flight_check.gd
## It plays the pigeon with simulated key presses and prints PASS or FAIL.

var _failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var main: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	var p: Node = main.get_node("Pigeon")

	await _frames(40)
	_check(p.state_name() == "Walking", "starts on the ground")

	var start: Vector3 = p.global_position
	Input.action_press("move_forward")
	await _frames(30)
	Input.action_release("move_forward")
	_check(p.global_position.distance_to(start) > 0.5, "walks forward")
	_check(p.noise < 0.1, "walking is quiet")

	await _frames(10)
	var ground_y: float = p.global_position.y
	await _tap("jump")
	await _frames(4)
	_check(p.state_name() == "In the air" and p.global_position.y > ground_y + 0.1, "hops")

	var before: float = p.stamina
	await _tap("jump")
	await _frames(2)  # a simulated press is seen one physics frame later
	_check(p.stamina < before, "flapping costs stamina")
	_check(p.noise > 0.5, "flapping is loud")

	Input.action_press("glide")
	await _frames(30)
	_check(p.state_name() == "Gliding", "glides while Shift is held")
	_check(p.velocity.y >= -p.glide_fall_speed - 0.01, "gliding limits falling speed")
	Input.action_release("glide")

	await _frames(180)
	_check(p.state_name() == "Walking", "lands again")

	var perch: Node3D = get_nodes_in_group("perch")[0]
	p.global_position = perch.global_position + Vector3(0.5, 0.2, 0)
	await _frames(1)
	await _tap("perch")
	await _frames(2)
	_check(p.state_name() == "Perched", "perches on a marked perch")
	_check(p.global_position.distance_to(perch.global_position) < 0.01, "snaps onto the perch")

	p.stamina = 10.0
	await _frames(60)
	_check(p.stamina > 30.0, "stamina refills while perched")

	await _tap("jump")
	await _frames(3)
	_check(p.state_name() == "In the air", "takes off from a perch")

	print("RESULT: %s" % ("PASS" if _failures == 0 else "FAIL (%d checks failed)" % _failures))
	quit(1 if _failures > 0 else 0)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _tap(action: StringName) -> void:
	Input.action_press(action)
	await physics_frame
	Input.action_release(action)


func _check(ok: bool, label: String) -> void:
	print("%s  %s" % ["ok  " if ok else "FAIL", label])
	if not ok:
		_failures += 1
