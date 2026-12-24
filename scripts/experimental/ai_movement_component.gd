class_name AIMovementComponent
extends Node3D

@export var movement_speed: float = 5.0
@export var turn_speed: float = 10.0
@onready var nav_agent: NavigationAgent3D = $NavigationAgent3D
var target: Node = null
var body: CharacterBody3D = null

@onready var anim_tree: AnimationTree = $"../YellowMannequin/Mannequin/AnimationTree"
@onready var state_machine: AnimationNodeStateMachinePlayback = anim_tree["parameters/playback"]

func _ready() -> void:
	anim_tree.active = true
	body = owner as CharacterBody3D
	nav_agent.velocity_computed.connect(_on_velocity_computed)

func _physics_process(delta: float) -> void:
	if not body:
		return
	if not body.is_on_floor():
		body.velocity += body.get_gravity() * delta

	if NavigationServer3D.map_get_iteration_id(nav_agent.get_navigation_map()) == 0:
		body.move_and_slide()
		return
	
	if not nav_agent.is_target_reachable():
		print("I cant reach in there!")
		nav_agent.target_position = global_position
		
	if nav_agent.is_navigation_finished():
		state_machine.travel("Idle")
		body.velocity.x = move_toward(body.velocity.x, 0.0, movement_speed)
		body.velocity.z = move_toward(body.velocity.z, 0.0, movement_speed)
		body.move_and_slide()
		return
		
	var next_path_pos: Vector3 = nav_agent.get_next_path_position()
	var direction: Vector3 = next_path_pos - body.global_position
	direction.y = 0.0
	
	if direction.length_squared() > 0.001:
		direction = direction.normalized()
		var target_angle = atan2(direction.x, direction.z)
		body.rotation.y = lerp_angle(body.rotation.y, target_angle, turn_speed * delta)
		
	var desired_velocity: Vector3 = direction * movement_speed
	
	if nav_agent.avoidance_enabled:
		nav_agent.set_velocity(desired_velocity)
	else:
		_on_velocity_computed(desired_velocity)
		
func _on_velocity_computed(safe_velocity: Vector3) -> void:
	state_machine.travel("Sprint")

	body.velocity.x = safe_velocity.x
	body.velocity.z = safe_velocity.z
	body.move_and_slide()
	
func _go_to(pos: Vector3) -> void:
	nav_agent.target_position = pos
	
	var next_pos := nav_agent.get_next_path_position()
	var desired_velocity: Vector3 = body.global_position.direction_to(next_pos) * movement_speed
	nav_agent.set_velocity(desired_velocity)
	
	var next_path_pos: Vector3 = nav_agent.get_next_path_position()
	var direction: Vector3 = (next_path_pos - body.global_position)
	direction.y = 0.0 # Evita inclinar o movimento para cima/baixo
	direction = direction.normalized()


	
