extends Node3D

@export_group("Mouse Sway")
@export var sway_position_amount: float = 0.00015
@export var sway_rotation_amount: float = 0.0015
@export var max_sway_position: float = 0.03
@export var max_sway_rotation: float = 0.06
@export var sway_smoothness: float = 12.0

@export_group("Strafe Tilt")
@export var strafe_tilt_amount: float = 0.035
@export var strafe_smoothness: float = 10.0

@export_group("Weapon Kickback")
@export var kick_snappiness: float = 22.0
@export var kick_return_speed: float = 14.0

var mouse_input: Vector2 = Vector2.ZERO
var base_position: Vector3 = Vector3.ZERO
var base_rotation: Vector3 = Vector3.ZERO

var current_kick_pos: Vector3 = Vector3.ZERO
var target_kick_pos: Vector3 = Vector3.ZERO
var current_kick_rot: Vector3 = Vector3.ZERO
var target_kick_rot: Vector3 = Vector3.ZERO

func _ready() -> void:
	# Preserve whatever resting offset you set for the weapon in the editor
	base_position = position
	base_rotation = rotation

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		mouse_input = event.relative

func _process(delta: float) -> void:
	# 1. Mouse Sway (lags slightly opposite to mouse movement)
	var target_sway_pos := Vector3(
		clampf(-mouse_input.x * sway_position_amount, -max_sway_position, max_sway_position),
		clampf(mouse_input.y * sway_position_amount, -max_sway_position, max_sway_position),
		0.0
	)
	var target_sway_rot := Vector3(
		clampf(-mouse_input.y * sway_rotation_amount, -max_sway_rotation, max_sway_rotation),
		clampf(-mouse_input.x * sway_rotation_amount, -max_sway_rotation, max_sway_rotation),
		0.0
	)

	# 2. Strafe Tilt (rolls slightly into left/right movement)
	var strafe_dir := Input.get_axis("move_left", "move_right")
	var target_strafe_roll := -strafe_dir * strafe_tilt_amount

	# 3. Spring Kickback Decay
	target_kick_pos = target_kick_pos.lerp(Vector3.ZERO, kick_return_speed * delta)
	current_kick_pos = current_kick_pos.lerp(target_kick_pos, kick_snappiness * delta)

	target_kick_rot = target_kick_rot.lerp(Vector3.ZERO, kick_return_speed * delta)
	current_kick_rot = current_kick_rot.lerp(target_kick_rot, kick_snappiness * delta)

	# 4. Combine Base Offset + Sway + Strafe Tilt + Kickback
	var final_pos := base_position + target_sway_pos + current_kick_pos
	var final_rot := base_rotation + target_sway_rot + current_kick_rot
	final_rot.z += target_strafe_roll

	position = position.lerp(final_pos, sway_smoothness * delta)
	rotation = Vector3(
		lerp_angle(rotation.x, final_rot.x, sway_smoothness * delta),
		lerp_angle(rotation.y, final_rot.y, sway_smoothness * delta),
		lerp_angle(rotation.z, final_rot.z, strafe_smoothness * delta)
	)

	# Reset frame mouse delta so sway returns to center when mouse stops
	mouse_input = Vector2.ZERO

# Call this from your weapon script whenever a shot is fired
func add_kickback(kick_back: float = 0.06, kick_up: float = 0.015, muzzle_rise_deg: float = 3.5, roll_deg: float = 1.5) -> void:
	# +Z moves backward toward the camera in Godot's right-handed coordinate system
	target_kick_pos += Vector3(0.0, kick_up, kick_back)
	target_kick_rot += Vector3(
		deg_to_rad(muzzle_rise_deg),
		0.0,
		deg_to_rad(randf_range(-roll_deg, roll_deg))
	)
