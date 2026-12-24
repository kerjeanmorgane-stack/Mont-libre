extends Node3D

const WorldGeneratorScript = preload("res://scripts/world_generator.gd")
const PlayerScript = preload("res://scripts/player.gd")
const HudScript = preload("res://scripts/hud.gd")

var world
var player: CharacterBody3D
var hud


func _ready() -> void:
	hud = HudScript.new()
	add_child(hud)
	hud.regenerate_requested.connect(_regenerate_world)
	_spawn_world(GameState.world_seed)
	_spawn_player()
	hud.player = player


func _spawn_world(p_seed: int) -> void:
	if world != null:
		world.queue_free()
	world = WorldGeneratorScript.new()
	add_child(world)
	world.generate(p_seed)
	if player != null:
		player.world = world


func _spawn_player() -> void:
	player = PlayerScript.new()
	player.position = Vector3(0, 1.5, 10)
	player.world = world
	player.hud = hud
	add_child(player)


func _regenerate_world() -> void:
	GameState.world_seed = randi()
	_spawn_world(GameState.world_seed)
	player.position = Vector3(0, 1.5, 10)
	GameState.announce("Nouveau monde médiéval généré ! Seed #%d" % GameState.world_seed)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_G:
		_regenerate_world()
