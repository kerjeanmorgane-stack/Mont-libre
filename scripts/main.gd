extends Node3D

var player: CharacterBody3D
var camera: Camera3D
var speed = 5.0
var mouse_sensitivity = 0.002
var yaw = 0.0
var pitch = 0.0

# Variables pour la liberté totale du joueur
var player_name = "Joueur"
var job = "Sans emploi"
var family_status = "Célibataire"
var wealth = 0
var happiness = 50
var day = 1

func _ready():
	# Créer le joueur en première personne
	player = CharacterBody3D.new()
	player.position = Vector3(0, 1, 0)
	add_child(player)
	
	# Caméra à la première personne
	camera = Camera3D.new()
	camera.position = Vector3(0, 0, 0)
	player.add_child(camera)
	camera.make_current()
	
	# Capturer la souris
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
	# Créer le monde
	create_world()
	
	# Créer un corps simple pour le joueur (visible en regardant vers le bas)
	create_player_body()
	
	update_display()

func _input(event):
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		yaw -= event.relative.x * mouse_sensitivity
		pitch -= event.relative.y * mouse_sensitivity
		pitch = clamp(pitch, -PI/2 + 0.01, PI/2 - 0.01)
		player.rotation.y = yaw
		camera.rotation.x = pitch
	
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_ESCAPE:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		elif event.keycode == KEY_J:
			change_job()
		elif event.keycode == KEY_F:
			toggle_family()
		elif event.keycode == KEY_E:
			earn_money()
		elif event.keycode == KEY_R:
			rest()

func _physics_process(delta):
	var input_dir = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var direction = (player.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction != Vector3.ZERO:
		player.velocity.x = direction.x * speed
		player.velocity.z = direction.z * speed
	else:
		player.velocity.x = move_toward(player.velocity.x, 0, speed)
		player.velocity.z = move_toward(player.velocity.z, 0, speed)
	
	player.velocity.y -= 9.8 * delta
	player.move_and_slide()

func create_world():
	# Sol infini simple
	var ground = MeshInstance3D.new()
	var plane_mesh = PlaneMesh.new()
	plane_mesh.size = Vector2(200, 200)
	plane_mesh.subdivide_width = 10
	plane_mesh.subdivide_depth = 10
	ground.mesh = plane_mesh
	var ground_mat = StandardMaterial3D.new()
	ground_mat.albedo_color = Color(0.3, 0.6, 0.3)
	ground.material_override = ground_mat
	add_child(ground)
	
	# Lumière directionnelle (soleil)
	var sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-45, -30, 0)
	sun.light_color = Color(1, 0.95, 0.8)
	sun.light_energy = 1.2
	add_child(sun)
	
	# Environnement
	var env = WorldEnvironment.new()
	var environment = Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky = Sky.new()
	var sky_mat = ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.4, 0.6, 1.0)
	sky_mat.sky_horizon_color = Color(0.7, 0.8, 1.0)
	sky.sky_material = sky_mat
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.environment = environment
	add_child(env)
	
	# Créer quelques bâtiments low-poly
	for i in range(15):
		create_building()

func create_building():
	var building = MeshInstance3D.new()
	var box_mesh = BoxMesh.new()
	box_mesh.size = Vector3(randf_range(2, 5), randf_range(3, 8), randf_range(2, 5))
	building.mesh = box_mesh
	
	var mat = StandardMaterial3D.new()
	var colors = [Color(0.6, 0.4, 0.2), Color(0.7, 0.5, 0.3), Color(0.5, 0.3, 0.1)]
	mat.albedo_color = colors[randi() % colors.size()]
	building.material_override = mat
	
	var angle = randf() * TAU
	var dist = randf_range(10, 50)
	building.position = Vector3(cos(angle) * dist, box_mesh.size.y / 2, sin(angle) * dist)
	
	add_child(building)
	
	# Collision
	var static_body = StaticBody3D.new()
	var collision = CollisionShape3D.new()
	var shape = BoxShape3D.new()
	shape.size = box_mesh.size
	collision.shape = shape
	collision.position = building.position
	static_body.add_child(collision)
	add_child(static_body)

func create_player_body():
	# Corps simple visible en première personne (juste les pieds/corps bas)
	var body = MeshInstance3D.new()
	var capsule = CapsuleMesh.new()
	capsule.radius = 0.3
	capsule.height = 1.0
	body.mesh = capsule
	
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0.2, 0.4, 0.8)
	body.material_override = mat
	
	body.position = Vector3(0, -0.5, 0)
	player.add_child(body)
	
	# Collision du joueur
	var collision = CollisionShape3D.new()
	var shape = CapsuleShape3D.new()
	shape.radius = 0.3
	shape.height = 1.8
	collision.shape = shape
	collision.position = Vector3(0, 0.9, 0)
	player.add_child(collision)

func change_job():
	var jobs = ["Sans emploi", "Développeur", "Artisan", "Commerçant", "Artiste", "Enseignant"]
	var current_index = jobs.find(job)
	job = jobs[(current_index + 1) % jobs.size()]
	print("Nouveau métier : ", job)
	update_display()

func toggle_family():
	if family_status == "Célibataire":
		family_status = "En couple"
	elif family_status == "En couple":
		family_status = "Famille"
	else:
		family_status = "Célibataire"
	print("Statut : ", family_status)
	update_display()

func earn_money():
	wealth += 10
	happiness = min(100, happiness + 5)
	print("Gagnez de l'argent ! Total : ", wealth, "€")
	update_display()

func rest():
	happiness = min(100, happiness + 10)
	day += 1
	print("Journée ", day, " - Bonheur : ", happiness)
	update_display()

func update_display():
	print("=== ", player_name, " ===")
	print("Métier : ", job)
	print("Famille : ", family_status)
	print("Argent : ", wealth, "€")
	print("Bonheur : ", happiness, "/100")
	print("Jour : ", day)
	print("=================")
