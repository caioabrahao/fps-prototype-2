class_name ManequinAIComponent
extends Node

var body: CharacterBody3D
@onready var nav_agent: NavigationAgent3D = $"../NavigationAgent3D"

enum State {
	IDLE,
	CHASE,
	ATTACK
}

@export var movement_speed := 2.0
@export var attack_range := 1.5
@export var attack_damage := 20.0
@export var attack_cooldown := 1.0
@export var turn_speed:= 4.0

var state := State.IDLE
var target: CharacterBody3D = null
var detection_area: Area3D
var attack_timer := 0.0
var anim_player: AnimationPlayer
var anim_tree: AnimationTree
var state_machine: AnimationNodeStateMachinePlayback
var chase_duration: float = 0

func initialize(
		char_body: CharacterBody3D, 
		char_detection_area: Area3D, 
		char_anim_player: AnimationPlayer = null,
		char_anim_tree: AnimationTree = null
	) -> void:
	body = char_body
	detection_area = char_detection_area
	detection_area.body_entered.connect(_on_body_entered)
	detection_area.body_exited.connect(_on_body_exited)
	
	if char_anim_player:
		anim_player = char_anim_player
	if char_anim_tree:
		anim_tree = char_anim_tree
		state_machine = anim_tree.get("parameters/playback")
		
	nav_agent.velocity_computed.connect(_on_velocity_computed)
	
var world_motion
func _physics_process(delta: float) -> void:
	if not body.is_on_floor():
		body.velocity += body.get_gravity() * delta
	if not target:
		state = State.IDLE
		return
	var root_motion_pos: Vector3 = anim_tree.get_root_motion_position()
	var current_rotation = body.quaternion
		
	nav_agent.target_position = target.global_position
	
	if not nav_agent.is_target_reachable():
		state = State.IDLE
		
	if nav_agent.is_navigation_finished():
		#body.velocity.x = 0.0
		#body.velocity.z = 0.0
		#body.move_and_slide()
		nav_agent.set_velocity(Vector3.ZERO)
		return
		
	match state:
		State.IDLE:
			idle(delta)

		State.CHASE:
			world_motion = current_rotation * root_motion_pos
			var next_pos := nav_agent.get_next_path_position()
			var desired_velocity: Vector3 = body.global_position.direction_to(next_pos) * movement_speed
			nav_agent.set_velocity(desired_velocity)
			chase(delta)

		State.ATTACK:
			attack()

	body.move_and_slide()
	
func idle(delta)  -> void:
	#body.velocity.x = 0
	#body.velocity.z = 0
	nav_agent.set_velocity(Vector3.ZERO)
	
	state_machine.travel("UAL2_Zombie_Idle")
	if chase_duration >= 0:
		chase_duration -= delta

	if target:
		state = State.CHASE
		
func chase(delta)  -> void:
	if not target:
		state = State.IDLE
		return
	
	if chase_duration <= 20:
		chase_duration += delta

	if chase_duration >= 5.0:
		state_machine.travel("Jog")
	else:
		state_machine.travel("Walk")
	
	var distance = body.global_position.distance_to(target.global_position)
	if distance <= attack_range:
		state = State.ATTACK
		return
				
	var next_path_pos: Vector3 = nav_agent.get_next_path_position()
	var direction: Vector3 = (next_path_pos - body.global_position)
	direction.y = 0.0 # Evita inclinar o movimento para cima/baixo
	direction = direction.normalized()
	
	if direction.length_squared() > 0.001:
		direction = direction.normalized()
		var target_angle = atan2(direction.x, direction.z)
		body.rotation.y = lerp_angle(body.rotation.y, target_angle, turn_speed * delta)
	
	body.velocity.x = world_motion.x / delta
	body.velocity.z = world_motion.z / delta

	


func attack()  -> void:
	if not target:
		state = State.IDLE
		return
	
	var distance = body.global_position.distance_to(target.global_position)

	if distance > attack_range:
		state = State.CHASE
		return
		
	state_machine.travel("UAL2_Zombie_Scratch")
		
	nav_agent.set_velocity(Vector3.ZERO)

	# (!!) the damage is being dealt by the animation itself with a method calling keyframe! 
	
func damage_target() -> void:
	if not target:
		return
	target.take_damage(DamageInfo.new(attack_damage, self, target))

func _on_body_entered(target_body: Node3D):
	if target_body.is_in_group("player"):
		target = target_body

func _on_body_exited(target_body: Node3D):
	if target_body == target:
		target = null
		
func _on_velocity_computed(safe_velocity: Vector3) -> void:
	body.velocity = safe_velocity
	body.move_and_slide()
