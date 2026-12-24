extends Node3D
class_name WorldGenerator

const SIZE := 96
const HALF := SIZE / 2.0
const VILLAGE_FLAT_RADIUS := 18.0

var rng := RandomNumberGenerator.new()
var noise := FastNoiseLite.new()
var heights := PackedFloat32Array()
var interactables: Array[Dictionary] = []
var world_root: Node3D


func generate(p_seed: int) -> void:
	rng.seed = p_seed
	noise.seed = p_seed
	noise.frequency = 0.018
	noise.fractal_octaves = 3
	interactables.clear()
	world_root = Node3D.new()
	world_root.name = "World"
	add_child(world_root)
	_compute_heights()
	_build_terrain()
	_build_castle()
	_build_village()
	_build_forest()
	_build_lighting()


func _h(x: int, z: int) -> float:
	return heights[z * (SIZE + 1) + x]


func _compute_heights() -> void:
	heights.resize((SIZE + 1) * (SIZE + 1))
	for z in range(SIZE + 1):
		for x in range(SIZE + 1):
			var wx := float(x) - HALF
			var wz := float(z) - HALF
			var dist := sqrt(wx * wx + wz * wz)
			var flat := clampf((dist - VILLAGE_FLAT_RADIUS) / 22.0, 0.0, 1.0)
			heights[z * (SIZE + 1) + x] = noise.get_noise_2d(wx, wz) * 6.0 * flat


func height_at(wx: float, wz: float) -> float:
	var fx := clampf(wx + HALF, 0.0, SIZE - 0.001)
	var fz := clampf(wz + HALF, 0.0, SIZE - 0.001)
	var x0 := int(floor(fx))
	var z0 := int(floor(fz))
	var tx := fx - x0
	var tz := fz - z0
	var h0 := lerpf(_h(x0, z0), _h(x0 + 1, z0), tx)
	var h1 := lerpf(_h(x0, z0 + 1), _h(x0 + 1, z0 + 1), tx)
	return lerpf(h0, h1, tz)


func _build_terrain() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for z in range(SIZE):
		for x in range(SIZE):
			var p00 := Vector3(x - HALF, _h(x, z), z - HALF)
			var p10 := Vector3(x + 1 - HALF, _h(x + 1, z), z - HALF)
			var p01 := Vector3(x - HALF, _h(x, z + 1), z + 1 - HALF)
			var p11 := Vector3(x + 1 - HALF, _h(x + 1, z + 1), z + 1 - HALF)
			st.add_vertex(p00)
			st.add_vertex(p01)
			st.add_vertex(p10)
			st.add_vertex(p10)
			st.add_vertex(p01)
			st.add_vertex(p11)
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.36, 0.55, 0.28)
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = mat
	world_root.add_child(mi)

	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var hms := HeightMapShape3D.new()
	hms.map_width = SIZE + 1
	hms.map_depth = SIZE + 1
	hms.map_data = heights
	shape.shape = hms
	body.add_child(shape)
	world_root.add_child(body)


func _build_lighting() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, -35, 0)
	sun.light_color = Color(1.0, 0.93, 0.78)
	sun.light_energy = 1.1
	sun.shadow_enabled = true
	world_root.add_child(sun)

	var env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.38, 0.55, 0.85)
	sky_mat.sky_horizon_color = Color(0.75, 0.82, 0.9)
	sky.sky_material = sky_mat
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.ambient_light_energy = 0.6
	env.environment = environment
	world_root.add_child(env)


func _add_box(parent: Node3D, size: Vector3, pos: Vector3, color: Color, rot_y: float = 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mi.mesh = mesh
	mi.position = pos
	mi.rotation.y = rot_y
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mi.material_override = mat
	parent.add_child(mi)
	return mi


func _add_cylinder(parent: Node3D, top_radius: float, bottom_radius: float, height: float, pos: Vector3, color: Color, segments: int = 8) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = top_radius
	mesh.bottom_radius = bottom_radius
	mesh.height = height
	mesh.radial_segments = segments
	mi.mesh = mesh
	mi.position = pos
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mi.material_override = mat
	parent.add_child(mi)
	return mi


func _add_collision(parent: Node3D, size: Vector3, pos: Vector3) -> void:
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	shape.position = pos
	body.add_child(shape)
	parent.add_child(body)


func _register_interactable(pos: Vector3, kind: String, label: String, icon_pos: Vector3 = Vector3.INF) -> void:
	interactables.append({"position": pos, "kind": kind, "label": label})
	if icon_pos == Vector3.INF:
		icon_pos = pos + Vector3(0, 4.5, 0)
	_add_icon(icon_pos, kind, label)


func _add_icon(pos: Vector3, kind: String, label: String) -> void:
	var body := StaticBody3D.new()
	body.collision_layer = 2
	body.collision_mask = 0
	body.position = pos
	body.set_meta("interact_kind", kind)
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 1.5
	shape.shape = sphere
	body.add_child(shape)
	world_root.add_child(body)
	var sprite := Sprite3D.new()
	sprite.texture = load("res://icons/%s.png" % kind)
	sprite.pixel_size = 0.02
	sprite.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sprite.no_depth_test = true
	sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sprite.double_sided = true
	body.add_child(sprite)


func _build_castle() -> void:
	var castle := Node3D.new()
	castle.position = Vector3(0, 0, -4)
	world_root.add_child(castle)
	var stone := Color(0.62, 0.6, 0.58)
	var dark_roof := Color(0.35, 0.22, 0.2)

	_add_cylinder(castle, 5.0, 6.0, 12.0, Vector3(0, 6, 0), stone, 8)
	_add_cylinder(castle, 0.0, 6.5, 4.0, Vector3(0, 14, 0), dark_roof, 8)
	for corner in [Vector3(-7, 0, -7), Vector3(7, 0, -7), Vector3(-7, 0, 7), Vector3(7, 0, 7)]:
		_add_cylinder(castle, 2.0, 2.2, 16.0, corner + Vector3(0, 8, 0), stone, 8)
		_add_cylinder(castle, 0.0, 2.8, 4.0, corner + Vector3(0, 18, 0), dark_roof, 8)
	_add_box(castle, Vector3(3, 5, 1), Vector3(0, 2.5, 6.2), Color(0.25, 0.16, 0.1))
	_add_collision(castle, Vector3(16, 12, 16), Vector3(0, 6, 0))
	_register_interactable(Vector3(0, 0, 5), "chateau", "Château", Vector3(0, 22, -4))


func _build_house(pos: Vector3, rot_y: float, kind: String, label: String, scale_factor: float = 1.0) -> void:
	var house := Node3D.new()
	house.position = pos
	house.rotation.y = rot_y
	world_root.add_child(house)
	var wall_color := Color(0.85, 0.78, 0.62).lerp(Color(0.7, 0.6, 0.5), rng.randf())
	var roof_color := Color(0.55, 0.25, 0.18).lerp(Color(0.4, 0.3, 0.25), rng.randf())
	var w := 4.0 * scale_factor
	var d := 5.0 * scale_factor
	var h := 3.0 * scale_factor

	_add_box(house, Vector3(w, h, d), Vector3(0, h / 2.0, 0), wall_color)
	var roof := _add_cylinder(house, 0.0, w * 0.82, 2.2 * scale_factor, Vector3(0, h + 1.1 * scale_factor, 0), roof_color, 4)
	roof.rotation.y = PI / 4.0
	_add_box(house, Vector3(1.1, 1.9, 0.2), Vector3(0, 0.95, d / 2.0 + 0.05), Color(0.3, 0.18, 0.1))
	_add_collision(house, Vector3(w, h, d), Vector3(0, h / 2.0, 0))
	_register_interactable(pos + Vector3(0, 0, d / 2.0 + 1.5).rotated(Vector3.UP, rot_y), kind, label, pos + Vector3(0, h + 2.2 * scale_factor + 1.5, 0))


func _build_village() -> void:
	_build_house(Vector3(13, 0, 9), -PI * 0.75, "taverne", "Taverne", 1.3)
	_build_house(Vector3(-13, 0, 7), PI * 0.75, "forge", "Forge", 1.1)
	_build_house(Vector3(-14, 0, -8), PI * 0.25, "maison", "Maison familiale")
	_build_house(Vector3(14, 0, -10), -PI * 0.25, "maison", "Maison familiale")

	var stall := Node3D.new()
	stall.position = Vector3(2, 0, 15)
	world_root.add_child(stall)
	_add_box(stall, Vector3(6, 0.3, 3), Vector3(0, 1.0, 0), Color(0.45, 0.3, 0.18))
	for sx in [-2.7, 2.7]:
		for sz in [-1.2, 1.2]:
			_add_box(stall, Vector3(0.2, 2.6, 0.2), Vector3(sx, 1.3, sz), Color(0.35, 0.22, 0.12))
	_add_box(stall, Vector3(6.5, 0.2, 3.6), Vector3(0, 2.7, 0), Color(0.6, 0.2, 0.2))
	_add_collision(stall, Vector3(6, 1.2, 3), Vector3(0, 0.6, 0))
	_register_interactable(Vector3(2, 0, 17.5), "marche", "Marché", Vector3(2, 4.5, 15))

	var house_count := rng.randi_range(5, 7)
	for i in range(house_count):
		var angle := TAU * float(i) / float(house_count) + rng.randf_range(-0.2, 0.2)
		var radius := rng.randf_range(20.0, 26.0)
		var pos := Vector3(cos(angle) * radius, 0, sin(angle) * radius)
		pos.y = height_at(pos.x, pos.z)
		_build_house(pos, -angle + PI / 2.0, "maison", "Maison", rng.randf_range(0.85, 1.15))


func _build_forest() -> void:
	var tree_count := 90
	var placed := 0
	var attempts := 0
	while placed < tree_count and attempts < tree_count * 20:
		attempts += 1
		var wx := rng.randf_range(-HALF + 4, HALF - 4)
		var wz := rng.randf_range(-HALF + 4, HALF - 4)
		var dist := sqrt(wx * wx + wz * wz)
		if dist < 30.0:
			continue
		var cluster := noise.get_noise_2d(wx * 2.0 + 1000.0, wz * 2.0 + 1000.0)
		if cluster < -0.1 and rng.randf() > 0.25:
			continue
		var too_close := false
		for item in interactables:
			if item.position.distance_to(Vector3(wx, 0, wz)) < 5.0:
				too_close = true
				break
		if too_close:
			continue
		_add_tree(Vector3(wx, height_at(wx, wz), wz), rng.randf_range(0.8, 1.5))
		placed += 1


func _add_tree(pos: Vector3, scale_factor: float) -> void:
	var tree := Node3D.new()
	tree.position = pos
	world_root.add_child(tree)
	var trunk_h := 2.2 * scale_factor
	_add_cylinder(tree, 0.22 * scale_factor, 0.35 * scale_factor, trunk_h, Vector3(0, trunk_h / 2.0, 0), Color(0.35, 0.24, 0.14), 6)
	var green := Color(0.18, 0.42, 0.2).lerp(Color(0.3, 0.5, 0.22), rng.randf())
	_add_cylinder(tree, 0.0, 1.7 * scale_factor, 3.2 * scale_factor, Vector3(0, trunk_h + 1.4 * scale_factor, 0), green, 7)
	_add_cylinder(tree, 0.0, 1.2 * scale_factor, 2.4 * scale_factor, Vector3(0, trunk_h + 3.0 * scale_factor, 0), green.lightened(0.08), 7)
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = 0.4 * scale_factor
	cyl.height = trunk_h * 2.0
	shape.shape = cyl
	shape.position = Vector3(0, trunk_h, 0)
	body.add_child(shape)
	tree.add_child(body)
