extends CharacterBody3D
## Grass & Wind Kit - example character: a capsule with a WindPusher3D child, so the grass bends away from it.
## WASD / arrow keys move (relative to the camera), right mouse drag or Q/E turns the camera, mouse wheel zooms.
## Works on its own; replace it with your own character and keep the WindPusher3D child.

@export var speed := 4.5
@export var camera_distance := 5.5
@export var camera_height := 2.6
@export var mouse_sensitivity := 0.006
## Turn the camera slowly by itself (for demos and screenshots).
@export var auto_orbit := 0.0

var yaw := 0.6
var pitch := -0.32
var _drag := false
@onready var _cam: Camera3D = $CameraPivot/Camera3D
@onready var _pivot: Node3D = $CameraPivot
@onready var _body: Node3D = $Body


func _ready() -> void:
	_pivot.top_level = true
	_update_camera(0.0)


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_RIGHT or e.button_index == MOUSE_BUTTON_MIDDLE:
			_drag = e.pressed
		elif e.button_index == MOUSE_BUTTON_WHEEL_UP and e.pressed:
			camera_distance = maxf(2.0, camera_distance * 0.9)
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN and e.pressed:
			camera_distance = minf(30.0, camera_distance * 1.1)
	elif e is InputEventMouseMotion and _drag:
		yaw -= e.relative.x * mouse_sensitivity
		pitch = clampf(pitch - e.relative.y * mouse_sensitivity, -1.2, 0.25)


func _physics_process(delta: float) -> void:
	var inp := Vector2.ZERO
	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
		inp.y -= 1
	if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
		inp.y += 1
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
		inp.x -= 1
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
		inp.x += 1
	if Input.is_physical_key_pressed(KEY_Q):
		yaw += delta * 1.8
	if Input.is_physical_key_pressed(KEY_E):
		yaw -= delta * 1.8
	yaw += auto_orbit * delta
	var dir := Vector3(inp.x, 0, inp.y).rotated(Vector3.UP, yaw)
	if dir.length() > 1.0:
		dir = dir.normalized()
	velocity.x = dir.x * speed
	velocity.z = dir.z * speed
	if not is_on_floor():
		velocity.y -= 18.0 * delta
	else:
		velocity.y = -0.5
	move_and_slide()
	if dir.length() > 0.1:
		_body.rotation.y = lerp_angle(_body.rotation.y, atan2(-dir.x, -dir.z), minf(1.0, delta * 10.0))
	_update_camera(delta)


func _update_camera(_delta: float) -> void:
	_pivot.global_position = global_position + Vector3(0, 1.0, 0)
	_pivot.rotation = Vector3(pitch, yaw, 0)
	_cam.position = Vector3(0, 0, camera_distance)
