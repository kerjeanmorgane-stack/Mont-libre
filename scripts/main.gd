extends Node2D

var player: CharacterBody2D
var camera: Camera2D

func _ready():
	# Créer le joueur
	player = preload("res://scenes/player.tscn").instantiate()
	player.position = Vector2(0, 0)
	add_child(player)
	
	# Créer la caméra qui suit le joueur
	camera = Camera2D.new()
	camera.position = Vector2(0, 0)
	camera.zoom = Vector2(2, 2)
	player.add_child(camera)
	camera.make_current()
	
	# Créer un monde simple avec des obstacles
	create_world()

func create_world():
	# Sol
	var ground = ColorRect.new()
	ground.color = Color(0.3, 0.5, 0.3)
	ground.size = Vector2(2000, 2000)
	ground.position = Vector2(-1000, -1000)
	add_child(ground)
	
	# Quelques obstacles low-poly (bâtiments simplifiés)
	for i in range(10):
		var building = ColorRect.new()
		building.color = Color(0.6, 0.4, 0.2)
		var pos_x = randf_range(-800, 800)
		var pos_y = randf_range(-800, 800)
		building.position = Vector2(pos_x, pos_y)
		building.size = Vector2(randf_range(50, 150), randf_range(50, 150))
		add_child(building)
