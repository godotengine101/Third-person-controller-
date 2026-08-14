extends CharacterBody3D

@export_group("Camera")
@export_range(0.0, 1.0) var drag_sensitivity := 0.05
@export_range(0.001, 0.2) var camera_rotation_speed := 0.05

@export_group("Movement")
@export var move_speed := 8.0
@export var acceleration := 20.0
@export var rotation_speed := 12.0
@export var gravity := 30.0
@export var jump_velocity := 15.0
@export var fall_multiplier := 2.0

var _camera_input_direction := Vector2.ZERO
var _last_touch_position: Vector2 = Vector2.ZERO
var _is_dragging := false
var _last_movement_direction := Vector3.BACK

@onready var _camera_pivot: Node3D = $CameraPivot
@onready var _camera: Camera3D = $CameraPivot/SpringArm3D/Camera
@onready var _skin: MeshInstance3D = $PlayerMesh

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			_is_dragging = true
			_last_touch_position = event.position
		else:
			_is_dragging = false

func _unhandled_input(event: InputEvent) -> void:
	if _is_dragging and event is InputEventScreenDrag:
		var drag_delta = event.relative
		_camera_input_direction = drag_delta * drag_sensitivity

func _physics_process(delta: float) -> void:
	_camera_pivot.rotation.x -= _camera_input_direction.y * camera_rotation_speed
	_camera_pivot.rotation.x = clamp(_camera_pivot.rotation.x, -PI/6.0, PI/3.0)
	_camera_pivot.rotation.y -= _camera_input_direction.x * camera_rotation_speed

	_camera_input_direction = Vector2.ZERO
	
	var raw_input := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	
	var forward := -_camera.global_transform.basis.z
	forward.y = 0
	forward = forward.normalized()
	
	var right := _camera.global_transform.basis.x
	right.y = 0
	right = right.normalized()
	
	var move_direction := (forward * -raw_input.y + right * raw_input.x)
	if move_direction.length() > 0:
		move_direction = move_direction.normalized()
	
	velocity = velocity.move_toward(move_direction * move_speed, acceleration * delta)
	
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity
	if not is_on_floor():
		velocity.y -= gravity * fall_multiplier * delta
	
	move_and_slide()
	
	if move_direction.length() > 0.2:
		_last_movement_direction = move_direction
		
	if _last_movement_direction.length() > 0.1:
		var model_forward := -_skin.global_transform.basis.z
		model_forward.y = 0
		model_forward = model_forward.normalized()

		var angle := model_forward.signed_angle_to(_last_movement_direction, Vector3.UP)

		_skin.rotation.y = lerp_angle(_skin.rotation.y, _skin.rotation.y + angle, rotation_speed * delta)
