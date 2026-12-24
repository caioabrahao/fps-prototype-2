class_name EnemyAIComponent
extends Node

var body: CharacterBody3D

enum State {
	IDLE,
	CHASE,
	ATTACK
}
var state := State.IDLE
var target: CharacterBody3D = null
var detection_area: Area3D

@export var movement_speed := 5.0
@export var attack_range := 2.0
@export var attack_damage := 20.0
@export var attack_cooldown := 1.0
@export var rotation_speed:= 5.0

var attack_timer := 0.0

func initialize(char_body: CharacterBody3D, char_detection_area: Area3D) -> void:
	body = char_body
	detection_area = char_detection_area
	detection_area.body_entered.connect(_on_body_entered)
	detection_area.body_exited.connect(_on_body_exited)
	

func _physics_process(delta: float) -> void:
	if not body.is_on_floor():
		body.velocity += body.get_gravity() * delta
	match state:
		State.IDLE:
			idle()

		State.CHASE:
			chase(delta)

		State.ATTACK:
			attack()

	body.move_and_slide()
	
func idle()  -> void:
	body.velocity.x = 0
	body.velocity.z = 0

	if target:
		state = State.CHASE
		
func chase(delta)  -> void:
	if not target:
		state = State.IDLE
		return

	var distance = body.global_position.distance_to(target.global_position)

	if distance <= attack_range:
		state = State.ATTACK
		return

	var direction = body.global_position.direction_to(target.global_position)
	var target_angle := atan2(-direction.x, -direction.z)

	body.velocity.x = direction.x * movement_speed
	body.velocity.z = direction.z * movement_speed
	body.rotation.y = rotate_toward(body.rotation.y, target_angle, rotation_speed * delta)


func attack()  -> void:
	if not target:
		state = State.IDLE
		return
	
	var distance = body.global_position.distance_to(target.global_position)

	if distance > attack_range:
		state = State.CHASE
		return
		
	body.velocity.x = 0
	body.velocity.z = 0

	attack_timer -= get_physics_process_delta_time()

	if attack_timer <= 0:
		print("Im atacking: " + target.name + " !")
		target.take_damage(DamageInfo.new(attack_damage, self, target))
		attack_timer = attack_cooldown

func _on_body_entered(target_body: Node3D):
	if target_body.is_in_group("player"):
		target = target_body


func _on_body_exited(target_body: Node3D):
	if target_body == target:
		target = null
