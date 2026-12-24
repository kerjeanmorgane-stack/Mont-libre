extends CharacterBody3D

const SPEED := 5.0
const MOUSE_SENSITIVITY := 0.0025
const INTERACT_RADIUS := 3.5
const JOYSTICK_RADIUS := 60.0
const ICON_LAYER := 2

var camera: Camera3D
var world
var hud
var yaw := 0.0
var pitch := 0.0
var nearby: Dictionary = {}
var last_hint := ""

var joystick_active := false
var joystick_id := -1
var joystick_origin := Vector2.ZERO
var joystick_vec := Vector2.ZERO
var look_id := -1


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
		_look(event.relative)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var vp := get_viewport().get_visible_rect().size
		var click_pos := vp / 2.0 if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED else event.position
		call_deferred("_click_at", click_pos)
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			else:
				Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		elif event.keycode == KEY_E:
			interact()
	elif event is InputEventScreenTouch:
		_touch(event)
	elif event is InputEventScreenDrag:
		_drag(event)


func _look(relative: Vector2) -> void:
	yaw -= relative.x * MOUSE_SENSITIVITY
	pitch -= relative.y * MOUSE_SENSITIVITY
	pitch = clampf(pitch, -PI / 2.0 + 0.05, PI / 2.0 - 0.05)
	rotation.y = yaw
	camera.rotation.x = pitch


func _touch(event: InputEventScreenTouch) -> void:
	if event.pressed:
		var vp := get_viewport().get_visible_rect().size
		if event.position.x < vp.x * 0.5 and event.position.y > vp.y * 0.5:
			joystick_active = true
			joystick_id = event.index
			joystick_origin = event.position
			joystick_vec = Vector2.ZERO
		else:
			look_id = event.index
			call_deferred("_click_at", event.position)
	elif event.index == joystick_id:
		joystick_active = false
		joystick_id = -1
		joystick_vec = Vector2.ZERO
	elif event.index == look_id:
		look_id = -1


func _drag(event: InputEventScreenDrag) -> void:
	if event.index == joystick_id and joystick_active:
		joystick_vec = (event.position - joystick_origin).limit_length(JOYSTICK_RADIUS) / JOYSTICK_RADIUS
	elif event.index == look_id:
		_look(event.relative * 1.5)


func _click_at(screen_pos: Vector2) -> void:
	if camera == null:
		return
	var from := camera.project_ray_origin(screen_pos)
	var to := from + camera.project_ray_normal(screen_pos) * 40.0
	var query := PhysicsRayQueryParameters3D.create(from, to, ICON_LAYER)
	var result := get_world_3d().direct_space_state.intersect_ray(query)
	if result.is_empty():
		return
	var collider = result.collider
	if collider != null and collider.has_meta("interact_kind"):
		_do_interaction(collider.get_meta("interact_kind"))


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
	input_dir += joystick_vec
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
		hint = "%s  [E / clic icône]" % nearby.label
	if hint != last_hint:
		last_hint = hint
		if hud != null and hud.has_method("set_hint"):
			hud.set_hint(hint)


func interact() -> void:
	if nearby.is_empty():
		return
	_do_interaction(nearby.kind)


func _do_interaction(kind: String) -> void:
	match kind:
		"taverne":
			GameState.rest()
		"forge":
			GameState.change_job()
		"marche":
			GameState.earn_money(10)
		"maison":
			GameState.cycle_family()
		"chateau":
			GameState.castle_interaction()
