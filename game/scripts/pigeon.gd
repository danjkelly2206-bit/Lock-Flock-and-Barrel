extends CharacterBody3D
## Flight-test pigeon: walk, hop, climb, boost, glide, flutter and perch.
## Walking is quiet and free. Holding Space climbs and holding the left mouse
## button boosts: both are loud and drain stamina. In the air, Shift with a
## movement key glides (free); Shift alone flutters, which flaps and drains
## stamina high up but is free close to the ground.
##
## Movement is smoothed like an analogue stick: keys push a virtual stick that
## moves gradually, and the pigeon speeds up, slows down and turns gradually.

## Fired on every touchdown with the speed the pigeon hit the ground at.
## Later on, a hard landing will knock the pigeon over and hurt it.
signal landed(impact_speed: float, hard: bool)

enum State { GROUND, AIR, GLIDE, PERCHED, CLIMB, DIVE, FLARE, FLUTTER }
const STATE_NAMES := ["Walking", "In the air", "Gliding", "Perched", "Climbing", "Diving", "Landing", "Fluttering"]

@export_group("Movement")
@export var walk_speed := 2.5
@export var air_speed := 5.0
@export var glide_speed := 7.5
@export var boost_multiplier := 1.8
@export var hop_velocity := 4.0
@export var climb_speed := 4.5  # upward speed while Space is held
@export var climb_accel := 14.0
@export var gravity := 14.0
@export var glide_fall_speed := 1.2

@export_group("Gliding")
## Gliding flies where the camera points. The camera normally looks a bit down
## at the pigeon, so this much pitch is added to make that resting angle level.
@export var glide_pitch_offset := 0.35
@export var glide_min_speed := 3.0
@export var dive_speed := 18.0  # top speed in a dive
@export var glide_drag := 2.5  # pulls speed back towards glide_speed
## How fast a glide turns left and right to follow the camera, in radians per second.
@export var glide_heading_rate := 4.5
## How fast a glide tilts up and down to follow the camera, in radians per second.
@export var glide_turn_rate := 2.5
## At high speed the turn gets faster so a pull-out always takes about this
## many metres. Lower = tighter pull-outs.
@export var pull_out_radius := 3.5
## How much of the boost applies to upward speed while gliding, including
## swooping up out of a dive. 100% = full boost upwards (a rocket), 0% = boost
## only pushes you forward. Forward speed always gets the full boost.
@export_range(0.0, 100.0, 1.0, "suffix:%") var glide_boost_lift_percent := 20.0
## Holding right click points the pigeon almost straight down, whatever the
## camera is doing. This is how fast it tips over into that dive.
@export var nose_dive_turn_rate := 6.0
@export var dive_angle := 0.6  # pointing further down than this tucks the wings

@export_group("Smoothing")
## How fast the virtual stick moves (full tilt in about 1/value seconds).
@export var stick_speed := 5.0
@export var ground_accel := 12.0
@export var ground_decel := 12.0  # floor friction when slowing down
@export var air_accel := 6.0
@export var air_decel := 2.5
## How fast the pigeon turns to face where it is going, in radians per second.
@export var ground_turn_rate := 12.0
@export var air_turn_rate := 7.0
## How quickly the body model catches up with the heading (visual only).
@export var turn_speed := 20.0

@export_group("Landing")
## Coming in fast this close to the ground (metres) while holding Shift
## triggers a landing flare: nose up, wings spread, braking hard. It costs no
## stamina. Without Shift there is no flare and the landing can be hard.
@export var flare_height := 1.0
@export var flare_min_speed := 5.0  # slower than this lands normally
@export var flare_decel := 20.0  # how hard the flare brakes forward speed
## How hard the flare brakes a fall. Very fast falls start flaring higher than
## flare_height, just high enough to brake down to flare_sink in time.
@export var flare_fall_brake := 45.0
@export var flare_target_speed := 1.5  # forward speed it brakes down to
@export var flare_sink := 1.5  # fastest descent allowed during the flare
## Flaring faster than this (m/s) bounces the pigeon up a little, then it
## flutters down slowly. Free, like the normal flare.
@export var bounce_trigger_speed := 17.0
@export var bounce_velocity := 4.5  # upward kick; about 0.7 m of height
@export var flutter_sink := 1.0  # slow descent while fluttering down
@export var flutter_drift_speed := 1.0  # forward drift while fluttering
@export var flutter_decel := 8.0  # how gently a flutter brakes forward speed
## Fluttering within this many metres of the ground is free (small flutters).
## Higher up it flaps properly, which is loud and drains flutter_drain.
@export var flutter_free_height := 4.5
## Looking up while fluttering brakes forward speed this much harder.
@export_range(0.0, 200.0, 1.0, "suffix:%") var flutter_look_up_brake_percent := 20.0
## Touching down faster than this (m/s) counts as a hard landing.
@export var hard_landing_speed := 6.0

@export_group("Stamina")
@export var max_stamina := 600.0
@export var climb_drain := 22.0  # per second
@export var boost_drain := 16.0  # per second
@export var glide_drain := 0.0  # per second (gliding is free; boosting still drains)
@export var flutter_drain := 10.0  # per second, fluttering high up
## For testing: stamina never runs out.
@export var infinite_stamina := true
@export var ground_regen := 15.0  # per second
@export var perch_regen := 50.0  # per second

@export_group("Perching")
@export var perch_range := 2.5

@export_group("Camera")
@export var mouse_sensitivity := 0.003

var stamina := 600.0
var state: State = State.GROUND
var current_perch: Node3D = null
var noise := 0.0  # 0 = quiet, 1 = loud. Guards will use this later.
var boosting := false
var glide_flapping := false  # boosting while gliding and looking up
var flutter_flapping := false  # fluttering high up: proper flapping
var _nose_dive_lock := false  # after a bounce, right click must be pressed again

var _stick := Vector2.ZERO
var _glide_speed := 0.0
var _heading := 0.0  # direction of travel (yaw); always turns the short way round
var _climb := 0.0  # glide angle up (+) or down (-)
var _ground_ray: RayCast3D
var last_impact_speed := 0.0
var _yaw := 0.0
var _pitch := -0.35
var _spawn_position := Vector3.ZERO

@onready var _model: Node3D = $Model
@onready var _left_wing: Node3D = $Model/LeftWing
@onready var _right_wing: Node3D = $Model/RightWing
@onready var _camera_rig: Node3D = $CameraRig
@onready var _spring_arm: SpringArm3D = $CameraRig/SpringArm3D


func _ready() -> void:
	_setup_input()
	stamina = max_stamina
	_spawn_position = global_position
	_camera_rig.top_level = true
	_camera_rig.global_position = global_position + Vector3(0, 0.6, 0)
	_spring_arm.add_excluded_object(get_rid())
	_ground_ray = RayCast3D.new()
	_ground_ray.target_position = Vector3(0.0, -flare_height, 0.0)
	_ground_ray.add_exception(self)
	add_child(_ground_ray)
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var motion := event as InputEventMouseMotion
		_yaw -= motion.relative.x * mouse_sensitivity
		_pitch = clampf(_pitch - motion.relative.y * mouse_sensitivity, -1.4, 0.5)
	elif event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.is_pressed() \
			and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _physics_process(delta: float) -> void:
	# Virtual analogue stick: glides towards the keys instead of snapping.
	var raw := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	_stick = _stick.move_toward(raw, stick_speed * delta)
	var move_dir := Basis(Vector3.UP, _yaw) * Vector3(_stick.x, 0.0, _stick.y)

	if state == State.PERCHED:
		_physics_perched(delta, move_dir)
	else:
		_physics_moving(delta, move_dir)
	if global_position.y < -10.0:
		_respawn()
	noise = move_toward(noise, 0.0, delta * 0.8)
	_animate(delta)
	_update_camera(delta)


func _physics_moving(delta: float, move_dir: Vector3) -> void:
	var on_floor := is_on_floor()
	var has_stamina := stamina > 0.0
	var climbing := not on_floor and Input.is_action_pressed("jump") and has_stamina
	var airborne := not on_floor and not climbing
	var shift := Input.is_action_pressed("glide")
	var steering := move_dir.length() > 0.1
	if not Input.is_action_pressed("nose_dive"):
		_nose_dive_lock = false

	# Landing flare (Shift held, coming in fast near the ground). Over
	# bounce_trigger_speed it bounces you up instead, into a flutter, and the
	# nose dive waits until right click is pressed again.
	var flaring := airborne and shift and velocity.y < 0.0 \
			and (velocity.length() > flare_min_speed or state == State.FLARE) and _near_ground()
	if flaring and state != State.FLARE and state != State.FLUTTER \
			and velocity.length() > bounce_trigger_speed:
		velocity.y = bounce_velocity
		flaring = false
		_nose_dive_lock = true

	# Shift + a movement key glides; Shift alone flutters. Letting go of Shift
	# drops you, which can mean a hard landing.
	var nose_diving := airborne and Input.is_action_pressed("nose_dive") and not _nose_dive_lock
	var gliding := airborne and not flaring and (nose_diving or (shift and steering))
	var low := airborne and _ground_within(flutter_free_height)
	var fluttering := airborne and shift and not flaring and not gliding and (low or has_stamina)
	boosting = Input.is_action_pressed("boost") and has_stamina and (steering or gliding) \
			and not flaring and not fluttering

	# Vertical movement
	if on_floor and Input.is_action_just_pressed("jump"):
		velocity.y = hop_velocity
		noise = maxf(noise, 0.3)
	elif climbing:
		velocity.y = move_toward(velocity.y, climb_speed, climb_accel * delta)
		_change_stamina(-climb_drain * delta)
		noise = 1.0
	elif gliding or flaring or fluttering:
		pass  # handled below in _glide(), _flare() or _flutter()
	else:
		velocity.y -= gravity * delta

	# Horizontal movement: accelerate towards the target speed.
	var speed := walk_speed
	if not on_floor:
		speed = glide_speed if gliding else air_speed
	if boosting:
		speed *= boost_multiplier
		_change_stamina(-boost_drain * delta)
		noise = maxf(noise, 0.6)
	var target := move_dir * speed
	var flat := Vector2(velocity.x, velocity.z)
	var flat_target := Vector2(target.x, target.z)
	var speeding_up := flat_target.length() > flat.length() - 0.01
	var rate := 0.0
	if on_floor:
		rate = ground_accel if speeding_up else ground_decel
	else:
		rate = air_accel if speeding_up else air_decel
	flutter_flapping = fluttering and not low
	if flaring:
		_flare(delta)
	elif gliding:
		_glide(delta, move_dir)
	elif fluttering:
		_flutter(delta)
	else:
		glide_flapping = false
		# Turn the heading towards the input and change speed separately, so
		# turning swings the pigeon round instead of slowing it to a stop.
		if flat_target.length() > 0.05:
			var target_heading := atan2(-flat_target.x, -flat_target.y)
			var turn_rate := ground_turn_rate if on_floor else air_turn_rate
			_heading = rotate_toward(_heading, target_heading, turn_rate * delta)
		var flat_speed := move_toward(flat.length(), flat_target.length(), rate * delta)
		velocity.x = -sin(_heading) * flat_speed
		velocity.z = -cos(_heading) * flat_speed
	var impact_velocity := velocity
	move_and_slide()

	if is_on_floor() and not on_floor:
		last_impact_speed = impact_velocity.length()
		landed.emit(last_impact_speed, last_impact_speed > hard_landing_speed)
	if is_on_floor():
		if not boosting:
			_change_stamina(ground_regen * delta)
		state = State.GROUND
	elif climbing:
		state = State.CLIMB
	elif flaring:
		state = State.FLARE
	elif gliding:
		state = State.DIVE if _glide_pitch() < -dive_angle else State.GLIDE
	elif fluttering:
		state = State.FLUTTER
	else:
		state = State.AIR

	if Input.is_action_just_pressed("perch"):
		var perch := nearest_perch_in_range()
		if perch:
			_perch_on(perch)


func _physics_perched(delta: float, move_dir: Vector3) -> void:
	velocity = Vector3.ZERO
	boosting = false
	global_position = current_perch.global_position
	_change_stamina(perch_regen * delta)
	if Input.is_action_just_pressed("jump") or Input.is_action_just_pressed("perch"):
		current_perch = null
		velocity = move_dir * air_speed + Vector3.UP * hop_velocity
		if move_dir.length() > 0.1:
			_heading = atan2(-move_dir.x, -move_dir.z)
		state = State.AIR


## Glide where the camera and movement keys point: W glides where the camera
## looks, A/D glide off to the sides, S turns you round. Up and down follow the
## camera: pointing down speeds you up, pointing up slows you down, and
## pointing steeply down tucks into a dive.
func _glide(delta: float, move_dir: Vector3) -> void:
	var pitch := _glide_pitch()
	var glide_yaw := _yaw
	if move_dir.length() > 0.1:
		glide_yaw = atan2(-move_dir.x, -move_dir.z)
	var dir := Basis(Vector3.UP, glide_yaw) * Basis(Vector3.RIGHT, pitch) * Vector3.FORWARD
	if state != State.GLIDE and state != State.DIVE:
		# Start from the current speed (even a slow flutter) so it blends in.
		_glide_speed = clampf(velocity.length(), 0.5, dive_speed)
		_climb = atan2(velocity.y, Vector2(velocity.x, velocity.z).length())
	var diving := pitch < -dive_angle
	if not diving:
		_change_stamina(-glide_drain * delta)  # a tucked dive is free
	var speed := _glide_speed * (boost_multiplier if boosting else 1.0)
	var sink := 0.0 if diving else glide_fall_speed
	var target_dir := (dir * speed + Vector3.DOWN * sink).normalized()

	# Turn the flight path towards the camera at a set rate, keeping the speed,
	# so pulling out of a dive swoops instead of braking. Left/right (heading)
	# and up/down (climb) turn separately, so even a full 180 degree flick of
	# the camera always turns the short way round and never stalls.
	_heading = rotate_toward(_heading, glide_yaw, glide_heading_rate * delta)
	var target_climb := asin(clampf(target_dir.y, -1.0, 1.0))
	var climb_rate := maxf(glide_turn_rate, _glide_speed / pull_out_radius)
	if Input.is_action_pressed("nose_dive") and not _nose_dive_lock:
		climb_rate = maxf(climb_rate, nose_dive_turn_rate)
	_climb = move_toward(_climb, target_climb, climb_rate * delta)
	var new_dir := Vector3(-sin(_heading) * cos(_climb), sin(_climb), -cos(_heading) * cos(_climb))

	# Speed follows the actual flight path: heading down gains speed, heading
	# up trades it for height, and drag eases it back to the normal glide.
	_glide_speed += -new_dir.y * gravity * delta
	_glide_speed = move_toward(_glide_speed, glide_speed, glide_drag * delta)
	if _glide_speed < glide_min_speed:
		# Coming out of a flutter: pick up speed smoothly instead of snapping.
		_glide_speed = move_toward(_glide_speed, glide_min_speed, air_accel * delta)
	_glide_speed = minf(_glide_speed, dive_speed)
	velocity = new_dir * _glide_speed
	glide_flapping = false
	if boosting:
		# Boost pushes you forward at full strength, but adds less lift.
		velocity.x *= boost_multiplier
		velocity.z *= boost_multiplier
		if velocity.y > 0.0:
			velocity.y *= 1.0 + (boost_multiplier - 1.0) * glide_boost_lift_percent / 100.0
		# Looking up while boosting flaps the wings, which is loud.
		if pitch > 0.05:
			glide_flapping = true
			noise = 1.0


## Landing flare: nose up, wings spread, brake hard and slow the descent.
func _flare(delta: float) -> void:
	glide_flapping = false
	var flat := Vector2(velocity.x, velocity.z)
	var flat_speed := move_toward(flat.length(), flare_target_speed, flare_decel * delta)
	velocity.x = -sin(_heading) * flat_speed
	velocity.z = -cos(_heading) * flat_speed
	if velocity.y < -flare_sink:
		velocity.y = move_toward(velocity.y, -flare_sink, flare_fall_brake * delta)  # brake the fall
	else:
		velocity.y = maxf(velocity.y, -flare_sink)  # settle gently
	# Keep the glide in step so it carries on smoothly if you pull away.
	_glide_speed = velocity.length()
	_climb = atan2(velocity.y, flat_speed)


## Flutter: Shift with no movement key. Brakes gently to a slow forward drift
## and comes down slowly. High up it flaps properly, which is loud and drains
## stamina; close to the ground it is small, free flutters.
func _flutter(delta: float) -> void:
	glide_flapping = false
	if flutter_flapping:
		_change_stamina(-flutter_drain * delta)
		noise = maxf(noise, 0.8)
	var current := Vector2(velocity.x, velocity.z).length()
	var brake := flutter_decel
	if _glide_pitch() > 0.0:
		brake *= 1.0 + flutter_look_up_brake_percent / 100.0  # looking up brakes harder
	var rate := air_accel if flutter_drift_speed > current else brake
	var flat_speed := move_toward(current, flutter_drift_speed, rate * delta)
	velocity.x = -sin(_heading) * flat_speed
	velocity.z = -cos(_heading) * flat_speed
	velocity.y = move_toward(velocity.y, -flutter_sink, gravity * delta)
	_glide_speed = velocity.length()
	_climb = atan2(velocity.y, flat_speed)


func _near_ground() -> bool:
	# Look about a metre down, or further if falling too fast to stop in a metre.
	var fall := maxf(-velocity.y, 0.0)
	var stop_distance := (fall * fall - flare_sink * flare_sink) / (2.0 * flare_fall_brake) + 0.3
	_ground_ray.target_position = Vector3(0.0, -maxf(flare_height, stop_distance), 0.0)
	_ground_ray.force_raycast_update()
	return _ground_ray.is_colliding()


## True if there is ground (or anything solid) within this many metres below.
func _ground_within(distance: float) -> bool:
	var from := global_position + Vector3.UP * 0.1
	var query := PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * (distance + 0.1))
	query.exclude = [get_rid()]
	return not get_world_3d().direct_space_state.intersect_ray(query).is_empty()


func _glide_pitch() -> float:
	if Input.is_action_pressed("nose_dive") and not _nose_dive_lock:
		return -1.5  # almost straight down (exactly straight down loses the heading)
	return clampf(_pitch + glide_pitch_offset, -1.45, 0.4)


## Returns the closest perch within reach, or null.
func nearest_perch_in_range() -> Node3D:
	var best: Node3D = null
	var best_dist := perch_range
	for node in get_tree().get_nodes_in_group("perch"):
		var perch := node as Node3D
		if perch == null:
			continue
		var dist := global_position.distance_to(perch.global_position)
		if dist <= best_dist:
			best = perch
			best_dist = dist
	return best


func state_name() -> String:
	return STATE_NAMES[state]


func _perch_on(perch: Node3D) -> void:
	current_perch = perch
	velocity = Vector3.ZERO
	global_position = perch.global_position
	state = State.PERCHED


func _change_stamina(amount: float) -> void:
	if infinite_stamina and amount < 0.0:
		return
	stamina = clampf(stamina + amount, 0.0, max_stamina)


func _respawn() -> void:
	global_position = _spawn_position
	velocity = Vector3.ZERO
	current_perch = null
	state = State.AIR


func _animate(delta: float) -> void:
	# Turn smoothly towards the direction of travel.
	var flat := Vector3(velocity.x, 0.0, velocity.z)
	if flat.length() > 0.3 or state in [State.GLIDE, State.DIVE, State.FLARE, State.FLUTTER]:
		_model.rotation.y = lerp_angle(_model.rotation.y, _heading, clampf(turn_speed * delta, 0.0, 1.0))
	# Gliding and diving: point the body along the flight path.
	# Otherwise lean forward a little when going fast in the air.
	var lean := 0.0
	if state == State.FLARE:
		lean = 0.75  # nose up, braking with the wings
	elif state == State.FLUTTER:
		lean = 0.45 + sin(Time.get_ticks_msec() * 0.012) * 0.05  # upright, bobbing
	elif state == State.GLIDE or state == State.DIVE:
		lean = clampf(atan2(velocity.y, maxf(flat.length(), 0.1)), -1.3, 0.6)
	elif not is_on_floor():
		lean = -clampf(flat.length() / (glide_speed * boost_multiplier), 0.0, 1.0) * 0.35
	_model.rotation.x = lerpf(_model.rotation.x, lean, clampf(6.0 * delta, 0.0, 1.0))

	var sweep := 1.4  # folded: wings swept back along the body
	var lift := 0.0
	match state:
		State.CLIMB:
			sweep = 0.0
			lift = sin(Time.get_ticks_msec() * 0.03) * 0.7  # flapping
		State.GLIDE:
			sweep = 0.0  # spread out flat
			lift = -0.1
			if glide_flapping:
				lift = sin(Time.get_ticks_msec() * 0.03) * 0.7
		State.DIVE:
			sweep = 1.5  # tucked tight against the body
			lift = 0.0
		State.FLARE:
			sweep = -0.15  # spread wide and pushed forward
			lift = -0.35  # raised, cupping the air
		State.FLUTTER:
			sweep = -0.1
			if flutter_flapping:
				sweep = 0.0
				lift = sin(Time.get_ticks_msec() * 0.03) * 0.7  # proper flapping, high up
			else:
				lift = -0.15 + sin(Time.get_ticks_msec() * 0.06) * 0.4  # quick small flutters
		State.AIR:
			sweep = 0.4
			lift = 0.2
	var weight := clampf(20.0 * delta, 0.0, 1.0)
	_left_wing.rotation.y = lerpf(_left_wing.rotation.y, sweep, weight)
	_left_wing.rotation.z = lerpf(_left_wing.rotation.z, lift, weight)
	_right_wing.rotation.y = -_left_wing.rotation.y
	_right_wing.rotation.z = -_left_wing.rotation.z


func _update_camera(delta: float) -> void:
	var target := global_position + Vector3(0, 0.6, 0)
	_camera_rig.global_position = _camera_rig.global_position.lerp(target, clampf(10.0 * delta, 0.0, 1.0))
	_camera_rig.rotation = Vector3(_pitch, _yaw, 0.0)


func _setup_input() -> void:
	_add_action("move_forward", [KEY_W, KEY_UP])
	_add_action("move_back", [KEY_S, KEY_DOWN])
	_add_action("move_left", [KEY_A, KEY_LEFT])
	_add_action("move_right", [KEY_D, KEY_RIGHT])
	_add_action("jump", [KEY_SPACE])
	_add_action("glide", [KEY_SHIFT])
	_add_action("perch", [KEY_E])
	_add_mouse_action("boost", MOUSE_BUTTON_LEFT)
	_add_mouse_action("nose_dive", MOUSE_BUTTON_RIGHT)


func _add_mouse_action(action: StringName, button: MouseButton) -> void:
	if InputMap.has_action(action):
		return
	InputMap.add_action(action)
	var click := InputEventMouseButton.new()
	click.button_index = button
	InputMap.action_add_event(action, click)


func _add_action(action: StringName, keys: Array) -> void:
	if InputMap.has_action(action):
		return
	InputMap.add_action(action)
	for key in keys:
		var event := InputEventKey.new()
		event.physical_keycode = key
		InputMap.action_add_event(action, event)
