extends Node3D
## Builds the grey-box park for the flight test: ground, paths, benches,
## lamp posts, trees, a statue, a kiosk, a tall building and a fountain.
## Yellow discs mark perches (press E near one).

const GROUND := Color(0.45, 0.52, 0.43)
const PATH := Color(0.68, 0.66, 0.62)
const WOOD := Color(0.55, 0.4, 0.28)
const METAL := Color(0.3, 0.32, 0.35)
const STONE := Color(0.7, 0.7, 0.68)
const BARK := Color(0.4, 0.3, 0.22)
const LEAVES := Color(0.35, 0.55, 0.3)
const LAMP := Color(0.95, 0.9, 0.7)
const KIOSK := Color(0.75, 0.55, 0.45)
const AWNING := Color(0.8, 0.3, 0.3)
const BUILDING := Color(0.6, 0.6, 0.64)
const WATER := Color(0.4, 0.6, 0.8)
const HEDGE := Color(0.25, 0.42, 0.25)
const PERCH := Color(1.0, 0.85, 0.1)

var _materials := {}


func _ready() -> void:
	_add_environment()
	_block(Vector3(70, 1, 70), Vector3(0, -0.5, 0), GROUND)
	_flat(Vector3(3, 0.02, 66), Vector3(0, 0.01, 0), PATH)
	_flat(Vector3(66, 0.02, 3), Vector3(0, 0.012, 0), PATH)

	_statue(Vector3.ZERO)
	for bench in [
		[Vector3(4, 0, 5), PI], [Vector3(-4, 0, 5), PI],
		[Vector3(4, 0, -5), 0.0], [Vector3(-4, 0, -5), 0.0],
		[Vector3(9, 0, 1.8), PI], [Vector3(-9, 0, -1.8), 0.0],
	]:
		_bench(bench[0], bench[1])
	for lamp in [Vector3(2.5, 0, 10), Vector3(-2.5, 0, -10), Vector3(10, 0, 2.5), Vector3(-10, 0, -2.5)]:
		_lamp(lamp)
	for tree in [Vector3(12, 0, 12), Vector3(-14, 0, 10), Vector3(15, 0, -12), Vector3(-12, 0, -16), Vector3(22, 0, 4)]:
		_tree(tree)
	_kiosk(Vector3(10, 0, -8))
	_building(Vector3(-20, 0, -20))
	_fountain(Vector3(-10, 0, 8))
	_boundary()


func _add_environment() -> void:
	var sky := Sky.new()
	sky.sky_material = ProceduralSkyMaterial.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var world_env := WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.shadow_enabled = true
	sun.rotation_degrees = Vector3(-50, -30, 0)
	add_child(sun)


# --- Park pieces -----------------------------------------------------------

func _bench(pos: Vector3, rot_y: float) -> void:
	var g := _group(pos, rot_y)
	_block(Vector3(1.8, 0.08, 0.5), Vector3(0, 0.45, 0), WOOD, g)
	_block(Vector3(1.8, 0.5, 0.06), Vector3(0, 0.75, 0.22), WOOD, g)
	_block(Vector3(0.08, 0.41, 0.4), Vector3(-0.8, 0.205, 0), METAL, g)
	_block(Vector3(0.08, 0.41, 0.4), Vector3(0.8, 0.205, 0), METAL, g)
	_perch(Vector3(0, 1.0, 0.22), g)


func _lamp(pos: Vector3) -> void:
	var g := _group(pos)
	_cylinder(0.07, 4.0, Vector3(0, 2.0, 0), METAL, g)
	_block(Vector3(0.4, 0.25, 0.4), Vector3(0, 4.125, 0), LAMP, g)
	_perch(Vector3(0, 4.25, 0), g)


func _tree(pos: Vector3) -> void:
	var g := _group(pos)
	_cylinder(0.25, 3.0, Vector3(0, 1.5, 0), BARK, g)
	_sphere(1.8, Vector3(0, 4.3, 0), LEAVES, g)
	_block(Vector3(1.6, 0.14, 0.14), Vector3(1.0, 2.0, 0), BARK, g)
	_perch(Vector3(1.6, 2.07, 0), g)


func _statue(pos: Vector3) -> void:
	var g := _group(pos)
	_block(Vector3(2.4, 1.4, 2.4), Vector3(0, 0.7, 0), STONE, g)
	_block(Vector3(0.7, 2.0, 0.5), Vector3(0, 2.4, 0), STONE, g)
	_sphere(0.32, Vector3(0, 3.72, 0), STONE, g)
	_perch(Vector3(0, 4.04, 0), g)
	_perch(Vector3(1.0, 1.4, 1.0), g)


func _kiosk(pos: Vector3) -> void:
	var g := _group(pos)
	_block(Vector3(3, 2.4, 2), Vector3(0, 1.2, 0), KIOSK, g)
	_block(Vector3(3.4, 0.08, 1.0), Vector3(0, 2.2, -1.4), AWNING, g)
	_perch(Vector3(1.2, 2.4, 0.6), g)
	_perch(Vector3(0, 2.24, -1.8), g)


func _building(pos: Vector3) -> void:
	var g := _group(pos)
	_block(Vector3(8, 6, 8), Vector3(0, 3, 0), BUILDING, g)
	_perch(Vector3(3.6, 6.0, 3.6), g)
	_perch(Vector3(-3.6, 6.0, 3.6), g)


func _fountain(pos: Vector3) -> void:
	var g := _group(pos)
	_cylinder(2.0, 0.6, Vector3(0, 0.3, 0), STONE, g)
	_flat_disc(1.7, Vector3(0, 0.61, 0), WATER, g)
	_perch(Vector3(1.85, 0.6, 0), g)


func _boundary() -> void:
	# Low hedges you can see, plus invisible walls so you can't fly off the map.
	for side in [
		[Vector3(70, 1, 1), Vector3(0, 0.5, 34.5)], [Vector3(70, 1, 1), Vector3(0, 0.5, -34.5)],
		[Vector3(1, 1, 70), Vector3(34.5, 0.5, 0)], [Vector3(1, 1, 70), Vector3(-34.5, 0.5, 0)],
	]:
		_block(side[0], side[1], HEDGE)
		_wall(Vector3(side[0].x, 40, side[0].z), side[1] + Vector3(0, 20, 0))


# --- Building blocks -------------------------------------------------------

func _group(pos: Vector3, rot_y: float = 0.0) -> Node3D:
	var g := Node3D.new()
	g.position = pos
	g.rotation.y = rot_y
	add_child(g)
	return g


func _block(size: Vector3, pos: Vector3, color: Color, parent: Node3D = null) -> StaticBody3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var shape := BoxShape3D.new()
	shape.size = size
	return _solid(mesh, shape, pos, color, parent)


func _cylinder(radius: float, height: float, pos: Vector3, color: Color, parent: Node3D = null) -> StaticBody3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	var shape := CylinderShape3D.new()
	shape.radius = radius
	shape.height = height
	return _solid(mesh, shape, pos, color, parent)


func _sphere(radius: float, pos: Vector3, color: Color, parent: Node3D = null) -> StaticBody3D:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	var shape := SphereShape3D.new()
	shape.radius = radius
	return _solid(mesh, shape, pos, color, parent)


func _solid(mesh: PrimitiveMesh, shape: Shape3D, pos: Vector3, color: Color, parent: Node3D) -> StaticBody3D:
	mesh.material = _material(color)
	var body := StaticBody3D.new()
	body.position = pos
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.mesh = mesh
	body.add_child(mesh_instance)
	var collision := CollisionShape3D.new()
	collision.shape = shape
	body.add_child(collision)
	(parent if parent else self).add_child(body)
	return body


func _flat(size: Vector3, pos: Vector3, color: Color) -> void:
	# Visual only, such as paths painted on the ground.
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = _material(color)
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.mesh = mesh
	mesh_instance.position = pos
	add_child(mesh_instance)


func _flat_disc(radius: float, pos: Vector3, color: Color, parent: Node3D) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = 0.02
	mesh.material = _material(color)
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.mesh = mesh
	mesh_instance.position = pos
	parent.add_child(mesh_instance)


func _wall(size: Vector3, pos: Vector3) -> void:
	var body := StaticBody3D.new()
	body.position = pos
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	add_child(body)


func _perch(pos: Vector3, parent: Node3D) -> void:
	var marker := Marker3D.new()
	marker.position = pos
	marker.add_to_group("perch")
	parent.add_child(marker)
	_flat_disc(0.2, Vector3(0, 0.012, 0), PERCH, marker)


func _material(color: Color) -> StandardMaterial3D:
	if not _materials.has(color):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = color
		_materials[color] = mat
	return _materials[color]
