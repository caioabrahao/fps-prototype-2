class_name MovementComponent
extends Node

var body: CharacterBody3D

@export_group("Movement")
@export var move_speed: float = 6.0
@export var ground_accel: float = 25.0
@export var ground_friction: float = 22.0
@export var air_accel: float = 12.0
@export var crouch_speed: float = 3.2

@export_group("Jumping & Gravity")
@export var jump_velocity: float = 7.0
@export var coyote_time: float = 0.14
@export var jump_buffer_time: float = 0.14

@export_group("Head Bob")
@export var bob_frequency: float = 2.2
@export var bob_amplitude_y: float = 0.04
@export var bob_amplitude_x: float = 0.025
@export var bob_reset_speed: float = 10.0

var current_eye_height: float = 1.6
var bob_timer: float = 0.0
var bob_offset: Vector2 = Vector2.ZERO
var dip_offset: float = 0.0

@export_group("Camera")
@export var mouse_sensitivity: float = 0.002

@export_group("Crouching")
@export var stand_height: float = 1.8
@export var crouch_height: float = 1.0
@export var stand_eye_height: float = 1.6
@export var crouch_eye_height: float = 0.85
@export var crouch_transition_speed: float = 14.0

var can_control: bool = true
var is_crouching: bool = false
var coyote_timer: float = 0.0
var jump_buffer_timer: float = 0.0

@export_group("Landing Dip")
@export var min_dip_speed: float = 3.0
@export var max_dip_speed: float = 18.0
@export var max_dip_depth: float = 0.22
@export var dip_recovery_speed: float = 14.0

@onready var camera: Camera3D
@onready var collision_shape: CollisionShape3D
@onready var capsule: CapsuleShape3D
@onready var ceiling_check: ShapeCast3D
@onready var head: Node3D
@onready var camera_pitch: Node3D

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	set_physics_process(false)

func initialize(
	character_body: CharacterBody3D,
	char_camera: Camera3D,
	char_collision_shape: CollisionShape3D,
	char_ceiling_check: ShapeCast3D,
	char_head: Node3D,
	char_camera_pitch: Node3D
	) -> void:
	body = character_body
	print("Movement initialized with body: ", body.name)
	set_physics_process(true)
	
	body.floor_snap_length = 0.25
	body.floor_max_angle = deg_to_rad(48.0)
	current_eye_height = stand_eye_height
	
	capsule = body.collision_shape.shape
	camera = char_camera
	collision_shape = char_collision_shape
	ceiling_check = char_ceiling_check
	head = char_head
	camera_pitch = char_camera_pitch
	
func _unhandled_input(event: InputEvent) -> void:
	if not can_control:
		return

	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		body.rotate_y(-event.relative.x * mouse_sensitivity)
		camera_pitch.rotate_x(-event.relative.y * mouse_sensitivity)
		camera_pitch.rotation.x = clamp(camera_pitch.rotation.x, deg_to_rad(-88.0), deg_to_rad(88.0))
	if event.is_action_pressed("pause"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if event.is_action_pressed("shoot"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		
func _physics_process(delta: float) -> void:
	_update_gravity(delta)
	_update_crouching(delta)
	_handle_jump(delta)
	_handle_movement(delta)
	
	
	var was_on_floor := body.is_on_floor()
	var pre_land_fall_speed := -body.velocity.y
	body.move_and_slide()
	
	_landing_impact_dip(delta, was_on_floor, pre_land_fall_speed)
	_procedural_head_bob(delta)

	
func _update_crouching(delta: float) -> void:
	var wants_crouch := can_control and Input.is_action_pressed("crouch")
	if wants_crouch:
		is_crouching = true
	elif is_crouching and not ceiling_check.is_colliding():
		is_crouching = false
		
	var target_height := crouch_height if is_crouching else stand_height
	var target_eye := crouch_eye_height if is_crouching else stand_eye_height
	
	capsule.height = move_toward(capsule.height, target_height, crouch_transition_speed * delta)
	collision_shape.position.y = capsule.height * 0.5
	current_eye_height = lerp(current_eye_height, target_eye, crouch_transition_speed * delta)

func _update_gravity(delta: float) -> void:
	if body.is_on_floor():
		coyote_timer = coyote_time
	else:
		coyote_timer -= delta
		body.velocity += body.get_gravity() * delta
		
func _handle_jump(delta: float) -> void:
	if not can_control:
		jump_buffer_timer = 0.0
		return
	if Input.is_action_just_pressed("jump"):
			jump_buffer_timer = jump_buffer_time
	else:
		jump_buffer_timer -= delta
		
	if jump_buffer_timer > 0.0 and coyote_timer > 0.0 and not ceiling_check.is_colliding():
		body.velocity.y = jump_velocity
		jump_buffer_timer = 0.0
		coyote_timer = 0.0
		
func _handle_movement(delta: float) -> void:
	var input_dir: Vector2 = Vector2.ZERO
	if can_control:
		input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_backward")

	var direction := (body.transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()
	
	var current_speed := crouch_speed if (is_crouching and body.is_on_floor()) else move_speed
	var horizontal_vel := Vector2(body.velocity.x, body.velocity.z)
	var target_vel := Vector2(direction.x, direction.z) * current_speed

	if body.is_on_floor():
		var rate := ground_accel if direction.length() > 0.0 else ground_friction
		horizontal_vel = horizontal_vel.move_toward(target_vel, rate * move_speed * delta)
	else:
		horizontal_vel = horizontal_vel.move_toward(target_vel, air_accel * move_speed * delta)

	body.velocity.x = horizontal_vel.x
	body.velocity.z = horizontal_vel.y
	
func _procedural_head_bob(delta: float) -> void:
	var planar_speed := Vector2(body.velocity.x, body.velocity.z).length()
	if body.is_on_floor() and planar_speed > 0.2:
		bob_timer += delta * planar_speed * bob_frequency
		var crouch_scale := 0.5 if is_crouching else 1.0
		var target_bob := Vector2(
			cos(bob_timer * 0.5) * bob_amplitude_x * crouch_scale,
			sin(bob_timer) * bob_amplitude_y * crouch_scale
		)
		bob_offset = bob_offset.lerp(target_bob, bob_reset_speed * delta)
	else:
		bob_timer = 0.0
		bob_offset = bob_offset.lerp(Vector2.ZERO, bob_reset_speed * delta)

	head.position.x = bob_offset.x
	head.position.y = current_eye_height + bob_offset.y  + dip_offset
	
func _landing_impact_dip(delta: float, was_on_floor: bool, pre_land_fall_speed: float) -> void:
	if not was_on_floor and body.is_on_floor() and pre_land_fall_speed > min_dip_speed:
		var impact_ratio := inverse_lerp(min_dip_speed, max_dip_speed, pre_land_fall_speed)
		dip_offset = -clampf(impact_ratio, 0.0, 1.0) * max_dip_depth
	else:
		dip_offset = lerp(dip_offset, 0.0, dip_recovery_speed * delta)
		
func _exit_tree() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
