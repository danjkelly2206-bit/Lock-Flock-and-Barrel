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
	_check(p.infinite_stamina, "stamina is infinite by default (for now)")
	p.infinite_stamina = false  # the checks below test stamina costs

	await _frames(40)
	_check(p.state_name() == "Walking", "starts on the ground")

	var start: Vector3 = p.global_position
	Input.action_press("move_forward")
	await _frames(3)
	_check(_flat_speed(p) < p.walk_speed * 0.5, "speeds up gradually, like a stick")
	await _frames(30)
	_check(p.global_position.distance_to(start) > 0.5, "walks forward")
	_check(p.noise < 0.1, "walking is quiet")
	var walk_speed: float = _flat_speed(p)
	var stamina_before_boost: float = p.stamina
	Input.action_press("boost")
	await _frames(40)
	_check(_flat_speed(p) > walk_speed * 1.4, "holding click boosts speed")
	_check(p.stamina < stamina_before_boost, "boosting costs stamina")
	Input.action_release("boost")
	Input.action_release("move_forward")
	await _frames(3)
	_check(_flat_speed(p) > 0.2, "slows down gradually")

	# Spin the camera right round while walking: the pigeon should swing round
	# and keep going, not stop.
	p._yaw = 0.0
	Input.action_press("move_forward")
	await _frames(40)
	var walk_min: float = 99.0
	p._yaw = PI
	for i in 30:
		await physics_frame
		walk_min = minf(walk_min, _flat_speed(p))
	_check(walk_min > p.walk_speed * 0.6, "a 180 degree camera turn while walking doesn't stop the pigeon")
	_check(p.velocity.z > 1.5, "walking follows the camera after a 180 degree turn")
	_check(absf(angle_difference(p._model.rotation.y, PI)) < 0.2, "the body faces where the camera points")
	Input.action_release("move_forward")
	p._yaw = 0.0
	await _frames(40)

	await _frames(10)
	var ground_y: float = p.global_position.y
	await _tap("jump")
	await _frames(4)
	_check(p.state_name() == "In the air" and p.global_position.y > ground_y + 0.1, "hops")

	var before: float = p.stamina
	var height_before: float = p.global_position.y
	Input.action_press("jump")
	await _frames(45)
	_check(p.state_name() == "Climbing", "climbs while Space is held")
	_check(p.global_position.y > height_before + 1.5, "holding Space gains height")
	_check(p.stamina < before, "climbing costs stamina")
	_check(p.noise > 0.5, "climbing is loud")
	Input.action_release("jump")

	p._yaw = 0.0
	p._pitch = -p.glide_pitch_offset  # resting camera angle = level glide
	var stamina_before_glide: float = p.stamina
	Input.action_press("glide")
	Input.action_press("move_forward")
	await _frames(40)
	_check(p.state_name() == "Gliding", "glides while Shift and W are held")
	_check(p.stamina >= stamina_before_glide - 0.01, "gliding costs no stamina")
	_check(p.velocity.y > -2.5, "a level glide falls slowly")
	_check(p.velocity.z < -3.0, "glides where the camera points (forward)")

	p._yaw = PI / 2.0  # camera turned to face left (-X)
	await _frames(40)
	_check(p.velocity.x < -3.0 and absf(p.velocity.z) < 2.0, "turning the camera steers the glide")

	p._yaw = PI / 2.0 + PI  # flick the camera right round, mid-glide
	var glide_min: float = 99.0
	for i in 60:
		await physics_frame
		glide_min = minf(glide_min, _flat_speed(p))
	_check(glide_min > 3.0, "a 180 degree camera flick mid-glide doesn't stall")
	_check(p.velocity.x > 3.0, "the glide turns all the way round to follow the camera")
	_check(absf(angle_difference(p._model.rotation.y, p._yaw)) < 0.2, "the body faces the glide direction")
	# Back into open space, heading -X again, so later checks have room.
	p.global_position = Vector3(20.0, p.global_position.y, 0.0)
	p._yaw = PI / 2.0
	p._heading = PI / 2.0

	p.global_position.y += 30.0  # room to dive
	var glide_speed_now: float = p.velocity.length()
	var stamina_before_dive: float = p.stamina
	p._pitch = -1.4  # camera looking steeply down
	await _frames(40)
	_check(p.state_name() == "Diving", "looking down tucks into a dive")
	_check(p.velocity.y < -6.0, "a dive heads steeply down")
	_check(p.velocity.length() > glide_speed_now + 2.0, "a dive speeds up")
	_check(p.stamina >= stamina_before_dive - 0.01, "diving costs no stamina")

	var dive_speed_now: float = p.velocity.length()
	var y_before_pull: float = p.global_position.y
	p._pitch = -p.glide_pitch_offset  # look level again
	await _frames(30)
	_check(p.velocity.y > -1.5, "pulls out of a dive within half a second")
	_check(y_before_pull - p.global_position.y < 6.0, "pulling out loses under 6 m of height")
	_check(p.velocity.length() > p.glide_speed, "keeps speed after pulling out")
	print("      (dive %.1f m/s, lost %.1f m pulling out, now %.1f m/s)" % [dive_speed_now, y_before_pull - p.global_position.y, p.velocity.length()])
	p._pitch = 0.5  # look up: swoop back up using the dive speed
	await _frames(20)
	_check(p.velocity.y > 1.0, "dive speed swoops you back up")
	_check(not p.glide_flapping, "no flapping when not boosting")

	# Boosting while gliding upward: flaps, but gives less lift than before.
	await _frames(120)  # let the swoop settle into a steady upward glide
	var y0: float = p.global_position.y
	await _frames(60)
	var climb_plain: float = p.global_position.y - y0
	var speed_plain: float = Vector2(p.velocity.x, p.velocity.z).length()
	Input.action_press("boost")
	await _frames(60)
	y0 = p.global_position.y
	await _frames(60)
	var climb_boost: float = p.global_position.y - y0
	var speed_boost: float = Vector2(p.velocity.x, p.velocity.z).length()
	_check(p.glide_flapping, "boosting while looking up flaps the wings")
	_check(p.noise > 0.5, "flapping while gliding is loud")
	var unboosted_flat: float = p._glide_speed * cos(p._climb)
	_check(speed_boost > unboosted_flat * 1.7, "boost still adds full forward speed")
	_check(climb_boost < climb_plain * 1.8 + 0.3, "boost adds less lift than a full rocket")
	print("      (1 s looking up: %.2f m plain, %.2f m boosted)" % [climb_plain, climb_boost])
	p._pitch = -p.glide_pitch_offset
	await _frames(5)
	_check(not p.glide_flapping, "looking level stops the flapping")
	Input.action_release("boost")

	# Right click: nose dive, whatever the camera is doing.
	p.global_position.y += 30.0
	await _frames(30)
	var stamina_before_nose: float = p.stamina
	Input.action_press("nose_dive")
	await _frames(30)
	var nose_speed: float = p.velocity.length()
	_check(p.state_name() == "Diving", "right click nose dives while gliding")
	_check(p.velocity.y < -0.9 * nose_speed, "the nose dive points almost straight down")
	_check(p.stamina >= stamina_before_nose - 0.01, "nose diving costs no stamina")
	Input.action_release("nose_dive")
	await _frames(30)
	_check(p.state_name() == "Gliding" and p.velocity.y > -2.0, "letting go with Shift held pulls out")
	Input.action_release("glide")
	Input.action_release("move_forward")
	p.global_position.y += 20.0
	await _frames(5)
	Input.action_press("nose_dive")
	await _frames(20)
	_check(p.state_name() == "Diving", "right click nose dives without Shift too")
	Input.action_release("nose_dive")
	p._pitch = -0.35
	await _frames(300)
	_check(p.state_name() == "Walking", "lands again")

	# Track touchdowns reported by the landed signal.
	var landings: Array = []
	p.landed.connect(func(speed: float, hard: bool) -> void: landings.append([speed, hard]))

	# Shift alone, high up: flutters with proper flaps, which drain stamina.
	p.global_position = Vector3(0.0, 25.0, 20.0)
	p.velocity = Vector3.ZERO
	p.stamina = 100.0
	Input.action_press("glide")
	await _frames(30)
	_check(p.state_name() == "Fluttering", "Shift with no movement key flutters")
	_check(p.flutter_flapping and p.noise > 0.5, "fluttering high up flaps properly (loud)")
	_check(p.stamina < 100.0, "fluttering high up drains stamina")
	_check(p.velocity.y > -1.2, "fluttering comes down slowly")

	# Seamless: flutter -> glide (press W) -> flutter (let go of W).
	var biggest_jump: float = 0.0
	var last_v: Vector3 = p.velocity
	Input.action_press("move_forward")
	for i in 90:
		await physics_frame
		biggest_jump = maxf(biggest_jump, (p.velocity - last_v).length())
		last_v = p.velocity
	_check(p.state_name() == "Gliding", "pressing W mid-flutter glides")
	var glide_v: float = _flat_speed(p)
	Input.action_release("move_forward")
	for i in 90:
		await physics_frame
		biggest_jump = maxf(biggest_jump, (p.velocity - last_v).length())
		last_v = p.velocity
	_check(p.state_name() == "Fluttering", "letting go of W goes back to fluttering")
	print("      (glided up to %.1f m/s; biggest speed change in one frame %.2f m/s)" % [glide_v, biggest_jump])
	_check(biggest_jump < 0.5, "flutter and glide blend without jumps")

	# Glide direction is camera + key: A glides off to the camera's left.
	p.global_position = Vector3(0.0, 25.0, 20.0)
	p._yaw = 0.0
	Input.action_press("move_left")
	await _frames(90)
	_check(p.state_name() == "Gliding" and p.velocity.x < -3.0 and absf(p.velocity.z) < 2.0, "Shift + A glides to the camera's left")
	Input.action_release("move_left")
	await _frames(30)

	# Shift alone, low down: small flutters, free.
	p.global_position = Vector3(0.0, 3.0, 20.0)
	p.velocity = Vector3.ZERO
	p.stamina = 100.0
	await _frames(20)
	_check(p.state_name() == "Fluttering" and not p.flutter_flapping, "fluttering low down is small flutters")
	_check(p.stamina >= 100.0 - 0.01, "fluttering low down is free")
	await _frames(240)
	Input.action_release("glide")

	# Landing flare: gliding fast into the ground with no stamina, Shift + W.
	Input.action_press("glide")
	Input.action_press("move_forward")
	p.global_position = Vector3(0.0, 4.0, 20.0)
	p._yaw = 0.0
	p._heading = 0.0
	p._pitch = -0.8  # looking down at the ground
	p.velocity = Vector3(0.0, -4.0, -11.0)
	p.stamina = 0.0
	var flare_seen := false
	var flare_start_height: float = -1.0
	var touchdown_flat: float = -1.0
	var touchdown_vy: float = 0.0
	var touchdown_z: float = 0.0
	for i in 120:
		var vy_before: float = p.velocity.y
		var flat_before: float = _flat_speed(p)
		await physics_frame
		if p.state_name() == "Landing" and not flare_seen:
			flare_seen = true
			flare_start_height = p.global_position.y
		if p.state_name() == "Walking" and touchdown_flat < 0.0:
			touchdown_flat = flat_before
			touchdown_vy = vy_before
			touchdown_z = p.global_position.z
			Input.action_release("move_forward")  # stop walking on after touchdown
	Input.action_release("move_forward")
	await _frames(60)
	Input.action_release("glide")
	p._pitch = -0.35
	var slide: float = absf(p.global_position.z - touchdown_z)
	print("      (flare from %.2f m, touchdown %.1f m/s forward, %.1f m/s down, slid %.2f m)" % [flare_start_height, touchdown_flat, touchdown_vy, slide])
	_check(flare_seen, "coming in fast near the ground flares")
	_check(p.state_name() != "Fluttering", "a flare under 17 m/s does not bounce")
	_check(flare_start_height > 0.0 and flare_start_height < 1.6, "the flare starts about a metre up")
	_check(touchdown_flat >= 0.0 and touchdown_flat < 4.0, "the flare slows forward speed dramatically")
	_check(touchdown_vy > -2.5, "the flare slows the descent")
	_check(slide < 1.0, "hardly slides after landing")
	_check(landings.size() > 0 and not landings[-1][1], "a flared landing is not a hard landing")

	# Flaring over 17 m/s: bounce up a little, then flutter down, for free.
	Input.action_press("glide")
	Input.action_press("nose_dive")
	p.global_position = Vector3(0.0, 30.0, 25.0)
	p._yaw = 0.0
	p._heading = 0.0
	p.velocity = Vector3(0.0, 0.0, -8.0)
	p.stamina = 100.0
	var top_speed: float = 0.0
	var flutter_start_x: float = 0.0
	var steering := false
	var flutter_touch_x: float = 0.0
	var flutter_start_y: float = -1.0
	var flutter_peak_y: float = -1.0
	var flutter_stamina: float = -1.0
	var flutter_touch_vy: float = 0.0
	var flutter_touched := false
	var flutter_time := 0.0
	for i in 600:
		var vy_before: float = p.velocity.y
		top_speed = maxf(top_speed, p.velocity.length())
		await physics_frame
		if p.state_name() == "Fluttering":
			flutter_time += 1.0 / 60.0
			if flutter_start_y < 0.0:
				flutter_start_y = p.global_position.y
				flutter_start_x = p.global_position.x
				flutter_stamina = p.stamina
			if flutter_time > 1.0 and not steering:
				steering = true
				Input.action_press("move_right")  # camera faces -Z, so right is +X: glide off sideways
			flutter_peak_y = maxf(flutter_peak_y, p.global_position.y)
		if flutter_start_y >= 0.0 and p.state_name() == "Walking" and not flutter_touched:
			flutter_touched = true
			flutter_touch_vy = vy_before
			flutter_touch_x = p.global_position.x
			Input.action_release("move_right")
	Input.action_release("glide")
	Input.action_release("nose_dive")
	Input.action_release("move_right")
	var steer_drift: float = flutter_touch_x - flutter_start_x
	print("      (nose dive reached %.1f m/s, steered %.1f m sideways while fluttering)" % [top_speed, steer_drift])
	_check(steer_drift > 3.0, "a movement key mid-flutter glides you that way")
	print("      (flutter from %.2f m, rose to %.2f m, lasted %.1f s, touchdown %.1f m/s down)" % [flutter_start_y, flutter_peak_y, flutter_time, flutter_touch_vy])
	_check(flutter_start_y >= 0.0, "flaring over 17 m/s starts a flutter")
	_check(flutter_peak_y > flutter_start_y + 0.3, "the fast flare bounces the pigeon up a little")
	_check(flutter_touched and flutter_touch_vy > -2.0, "it comes down softly")
	_check(p.stamina >= flutter_stamina - 0.01, "the flutter costs no stamina")

	# Looking up while fluttering brakes 20% harder.
	var step := 1.0 / 60.0
	p._heading = 0.0
	p._pitch = -p.glide_pitch_offset  # level
	p.flutter_flapping = false
	p.velocity = Vector3(0.0, 0.0, -10.0)
	p._flutter(step)
	var level_drop: float = 10.0 - _flat_speed(p)
	p._pitch = 0.4  # looking up
	p.velocity = Vector3(0.0, 0.0, -10.0)
	p._flutter(step)
	var up_drop: float = 10.0 - _flat_speed(p)
	print("      (flutter braking per frame: level %.3f m/s, looking up %.3f m/s)" % [level_drop, up_drop])
	_check(absf(up_drop / level_drop - 1.2) < 0.01, "looking up brakes the flutter 20% harder")
	p._pitch = -0.35
	p.velocity = Vector3.ZERO

	# Letting go of Shift mid-flutter drops the pigeon, and it can land hard.
	landings.clear()
	await _frames(2)  # right click was just released; let the pigeon see that
	Input.action_press("glide")
	Input.action_press("nose_dive")
	p.global_position = Vector3(0.0, 30.0, 25.0)
	p.velocity = Vector3(0.0, 0.0, -8.0)
	var released := false
	var dropped := false
	for i in 400:
		await physics_frame
		if p.state_name() == "Fluttering" and not released:
			await _frames(15)
			Input.action_release("glide")
			Input.action_release("nose_dive")
			released = true
			await _frames(2)
			dropped = p.state_name() == "In the air"
		if released and p.state_name() == "Walking":
			break
	Input.action_release("glide")
	Input.action_release("nose_dive")
	_check(released and dropped, "letting go of Shift ends the flutter")
	_check(landings.size() > 0 and landings[-1][1], "letting go too early can mean a hard landing")
	if landings.size() > 0:
		print("      (dropped out of the flutter, landed at %.1f m/s)" % landings[-1][0])

	# The same approach without Shift: no flare, a hard landing.
	landings.clear()
	p.global_position = Vector3(0.0, 4.0, 20.0)
	p._heading = 0.0
	p.velocity = Vector3(0.0, -4.0, -11.0)
	p.stamina = 0.0
	var flared_without_shift := false
	for i in 120:
		await physics_frame
		if p.state_name() == "Landing":
			flared_without_shift = true
	_check(not flared_without_shift, "no flare without Shift")
	_check(landings.size() > 0 and landings[0][1], "landing fast without Shift is reported as a hard landing")
	if landings.size() > 0:
		print("      (hard landing at %.1f m/s)" % landings[0][0])

	# A nose dive straight at the ground also flares instead of crashing.
	p.stamina = p.max_stamina
	p.global_position = Vector3(0.0, 12.0, 20.0)
	p.velocity = Vector3.ZERO
	Input.action_press("nose_dive")
	Input.action_press("glide")
	var dive_touch_speed: float = -1.0
	for i in 150:
		var speed_before: float = p.velocity.length()
		await physics_frame
		if p.state_name() == "Walking" and dive_touch_speed < 0.0:
			dive_touch_speed = speed_before
	Input.action_release("nose_dive")
	Input.action_release("glide")
	print("      (nose dive touchdown at %.1f m/s)" % dive_touch_speed)
	_check(dive_touch_speed >= 0.0 and dive_touch_speed < 4.5, "a nose dive into the ground with Shift held flares and lands softly")
	p.stamina = p.max_stamina

	# Floor friction: running fast then letting go stops quickly.
	p._yaw = 0.0
	Input.action_press("move_forward")
	Input.action_press("boost")
	await _frames(60)
	Input.action_release("boost")
	Input.action_release("move_forward")
	var stop_from: Vector3 = p.global_position
	await _frames(60)
	var stop_dist: float = p.global_position.distance_to(stop_from)
	print("      (stopped from a boosted run in %.2f m)" % stop_dist)
	_check(stop_dist < 1.6, "floor friction stops a run quickly")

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


func _flat_speed(p: Node) -> float:
	return Vector2(p.velocity.x, p.velocity.z).length()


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
