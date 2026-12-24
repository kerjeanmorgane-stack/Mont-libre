extends CharacterBody3D

const SPEED := 5.0
const MOUSE_SENSITIVITY := 0.0025
const INTERACT_RADIUS := 3.5

var camera: Camera3D
var world
var hud
var yaw := 0.0
var pitch := 0.0
var nearby: Dictionary = {}
var last_hint := ""


func _ready() -> void:
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.35
	capsule.height = 1.8
	shape.shape = capsule
	shape.position = Vector3(0, 0.9, 0)
	add_child(shape)

	camera = Camera3D.new()
	camera.position = Vector3(0, 1.6, 0)
	add_child(camera)
	camera.make_current()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		yaw -= event.relative.x * MOUSE_SENSITIVITY
		pitch -= event.relative.y * MOUSE_SENSITIVITY
		pitch = clampf(pitch, -PI / 2.0 + 0.05, PI / 2.0 - 0.05)
		rotation.y = yaw
		camera.rotation.x = pitch
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			else:
				Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		elif event.keycode == KEY_E:
			interact()


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= 9.8 * delta

	var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if Input.is_key_pressed(KEY_Z):
		input_dir.y -= 1.0
	if Input.is_key_pressed(KEY_S):
		input_dir.y += 1.0
	if Input.is_key_pressed(KEY_Q):
		input_dir.x -= 1.0
	if Input.is_key_pressed(KEY_D):
		input_dir.x += 1.0
	input_dir = input_dir.limit_length(1.0)

	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction != Vector3.ZERO:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0.0, SPEED)
		velocity.z = move_toward(velocity.z, 0.0, SPEED)
	move_and_slide()
	_update_nearby()


func _update_nearby() -> void:
	nearby = {}
	if world == null:
		return
	var best_dist := INTERACT_RADIUS
	for item in world.interactables:
		var dist: float = global_position.distance_to(item.position)
		if dist < best_dist:
			best_dist = dist
			nearby = item
	var hint := ""
	if not nearby.is_empty():
		hint = "[E] %s" % nearby.label
	if hint != last_hint:
		last_hint = hint
		if hud != null and hud.has_method("set_hint"):
			hud.set_hint(hint)


func interact() -> void:
	if nearby.is_empty():
		return
	match nearby.kind:
		"taverne":
			GameState.rest()
		"forge":
			GameState.change_job()
		"marche":
			GameState.earn_money(10)
		"maison":
			GameState.cycle_family()
		"chateau":
			GameState.become_knight()
