extends CharacterBody3D
## Flight-test pigeon: walk, hop, flap, glide and perch, with stamina.
## Walking is quiet and free. Flapping is loud and costs stamina.
## Gliding drains stamina slowly. Standing and perching refill it.

enum State { GROUND, AIR, GLIDE, PERCHED }
const STATE_NAMES := ["Walking", "In the air", "Gliding", "Perched"]

@export_group("Movement")
@export var walk_speed := 2.5
@export var air_speed := 5.0
@export var glide_speed := 7.5
@export var hop_velocity := 4.0
@export var flap_velocity := 5.0
@export var gravity := 14.0
@export var glide_fall_speed := 1.2

@export_group("Stamina")
@export var max_stamina := 100.0
@export var flap_cost := 12.0
@export var glide_drain := 6.0  # per second
@export var ground_regen := 12.0  # per second
@export var perch_regen := 40.0  # per second

@export_group("Perching")
@export var perch_range := 2.5

@export_group("Camera")
@export var mouse_sensitivity := 0.003

var stamina := 100.0
var state: State = State.GROUND
var current_perch: Node3D = null
var noise := 0.0  # 0 = quiet, 1 = loud. Guards will use this later.

var _yaw := 0.0
var _pitch := -0.35
var _flap_timer := 0.0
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
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var motion := event as InputEventMouseMotion
		_yaw -= motion.relative.x * mouse_sensitivity
		_pitch = clampf(_pitch - motion.relative.y * mouse_sensitivity, -1.2, 0.5)
	elif event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.is_pressed() \
			and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _physics_process(delta: float) -> void:
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var move_dir := Basis(Vector3.UP, _yaw) * Vector3(input_dir.x, 0.0, input_dir.y)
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
	var gliding := not on_floor and Input.is_action_pressed("glide") and stamina > 0.0

	if Input.is_action_just_pressed("jump"):
		if on_floor:
			velocity.y = hop_velocity
			noise = maxf(noise, 0.3)
		elif stamina >= flap_cost:
			velocity.y = flap_velocity
			_change_stamina(-flap_cost)
			noise = 1.0
			_flap_timer = 0.35

	if gliding:
		velocity.y = maxf(velocity.y - gravity * delta, -glide_fall_speed)
		_change_stamina(-glide_drain * delta)
	else:
		velocity.y -= gravity * delta

	var speed := walk_speed
	if not on_floor:
		speed = glide_speed if gliding else air_speed
	var target := move_dir * speed
	if gliding and move_dir.length() < 0.1:
		# With no input, a glide carries on in the direction the pigeon faces.
		var forward := -_model.global_transform.basis.z
		forward.y = 0.0
		target = forward.normalized() * glide_speed
	var weight := clampf((10.0 if on_floor else 3.0) * delta, 0.0, 1.0)
	velocity.x = lerpf(velocity.x, target.x, weight)
	velocity.z = lerpf(velocity.z, target.z, weight)
	move_and_slide()

	if is_on_floor():
		_change_stamina(ground_regen * delta)
		state = State.GROUND
	else:
		state = State.GLIDE if gliding else State.AIR

	if Input.is_action_just_pressed("perch"):
		var perch := nearest_perch_in_range()
		if perch:
			_perch_on(perch)


func _physics_perched(delta: float, move_dir: Vector3) -> void:
	velocity = Vector3.ZERO
	global_position = current_perch.global_position
	_change_stamina(perch_regen * delta)
	if Input.is_action_just_pressed("jump") or Input.is_action_just_pressed("perch"):
		current_perch = null
		velocity = move_dir * air_speed + Vector3.UP * hop_velocity
		state = State.AIR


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
	stamina = clampf(stamina + amount, 0.0, max_stamina)


func _respawn() -> void:
	global_position = _spawn_position
	velocity = Vector3.ZERO
	current_perch = null
	state = State.AIR


func _animate(delta: float) -> void:
	var flat := Vector3(velocity.x, 0.0, velocity.z)
	if flat.length() > 0.3:
		var target_yaw := atan2(-flat.x, -flat.z)
		_model.rotation.y = lerp_angle(_model.rotation.y, target_yaw, clampf(10.0 * delta, 0.0, 1.0))

	_flap_timer = maxf(_flap_timer - delta, 0.0)
	var sweep := 1.4  # folded: wings swept back along the body
	var lift := 0.0
	match state:
		State.GLIDE:
			sweep = 0.0  # spread out flat
			lift = -0.1
		State.AIR:
			sweep = 0.0 if _flap_timer > 0.0 else 0.4
			lift = sin(Time.get_ticks_msec() * 0.03) * 0.7 if _flap_timer > 0.0 else 0.2
	var weight := clampf(20.0 * delta, 0.0, 1.0)
	_left_wing.rotation.y = lerpf(_left_wing.rotation.y, sweep, weight)
	_left_wing.rotation.z = lerpf(_left_wing.rotation.z, lift, weight)
	_right_wing.rotation.y = -_left_wing.rotation.y
	_right_wing.rotation.z = -_left_wing.rotation.z


func _update_camera(delta: float) -> void:
	var target := global_position + Vector3(0, 0.6, 0)
	_camera_rig.global_position = _camera_rig.global_position.lerp(target, clampf(12.0 * delta, 0.0, 1.0))
	_camera_rig.rotation = Vector3(_pitch, _yaw, 0.0)


func _setup_input() -> void:
	_add_action("move_forward", [KEY_W, KEY_UP])
	_add_action("move_back", [KEY_S, KEY_DOWN])
	_add_action("move_left", [KEY_A, KEY_LEFT])
	_add_action("move_right", [KEY_D, KEY_RIGHT])
	_add_action("jump", [KEY_SPACE])
	_add_action("glide", [KEY_SHIFT])
	_add_action("perch", [KEY_E])


func _add_action(action: StringName, keys: Array) -> void:
	if InputMap.has_action(action):
		return
	InputMap.add_action(action)
	for key in keys:
		var event := InputEventKey.new()
		event.physical_keycode = key
		InputMap.action_add_event(action, event)
