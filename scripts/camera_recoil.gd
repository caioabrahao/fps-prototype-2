extends Node3D

@export var snappiness: float = 18.0
@export var return_speed: float = 10.0

var current_rotation: Vector3 = Vector3.ZERO
var target_rotation: Vector3 = Vector3.ZERO

func _process(delta: float) -> void:
	# Smoothly decay the target recoil back toward zero
	target_rotation = target_rotation.lerp(Vector3.ZERO, return_speed * delta)
	# Smoothly snap current rotation toward the target
	current_rotation = current_rotation.lerp(target_rotation, snappiness * delta)
	rotation = current_rotation

# Call this from your weapon script whenever a shot is fired
func add_recoil(pitch: float, yaw: float, roll: float = 0.0) -> void:
	target_rotation += Vector3(
		deg_to_rad(pitch),
		deg_to_rad(randf_range(-yaw, yaw)),
		deg_to_rad(randf_range(-roll, roll))
	)
