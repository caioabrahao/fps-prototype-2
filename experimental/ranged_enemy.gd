extends CharacterBody3D

enum State { IDLE, CHASE, STRAFE_ATTACK }

@export var move_speed := 5.0
@export var strafe_speed := 4.2
@export var preferred_range := 10.0
@export var attack_cooldown := 1.2
@export var strafe_flip_interval := 2.4

@onready var vision_area: Area3D = $PerceptionArea
@onready var sight_ray: RayCast3D = $UAL2_Standard/Armature/Skeleton3D/Head/SightRay
@onready var anim_tree: AnimationTree = $UAL2_Standard/AnimationTree
var state_machine: AnimationNodeStateMachinePlayback

var state: State = State.IDLE
var target: Node3D = null
var strafe_dir := 1.0
var strafe_timer := 0.0
var attack_timer := 0.0

func _ready() -> void:
	vision_area.body_entered.connect(_on_vision_body_entered)
	vision_area.body_exited.connect(_on_vision_body_exited)
	$PerceptionArea/CollisionShape3D.shape.radius = preferred_range + 2.0
	state_machine = anim_tree.get("parameters/playback")

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	attack_timer = maxf(attack_timer - delta, 0.0)

	if target == null:
		state = State.IDLE
		velocity.x = move_toward(velocity.x, 0.0, move_speed * delta * 8.0)
		velocity.z = move_toward(velocity.z, 0.0, move_speed * delta * 8.0)
		move_and_slide()
		return

	var to_target := target.global_position - global_position
	var flat_to_target := Vector3(to_target.x, 0.0, to_target.z)
	var dist := flat_to_target.length()
	var forward := flat_to_target.normalized() if dist > 0.001 else Vector3.ZERO

	# Virar o NPC de frente para o jogador no plano XZ
	if forward != Vector3.ZERO:
		var yaw := atan2(forward.x, forward.z)
		rotation.y = lerp_angle(rotation.y, yaw, delta * 10.0)

	# Atualizar RayCast para verificar linha de visão
	sight_ray.target_position = sight_ray.to_local(target.global_position + Vector3(0.0, 1.2, 0.0))
	sight_ray.force_raycast_update()
	var has_los := sight_ray.is_colliding() #and sight_ray.get_collider() == target

	state = State.STRAFE_ATTACK if has_los else State.CHASE

	match state:
		State.CHASE:
			state_machine.travel("Chase")
			var desired := forward * move_speed
			velocity.x = desired.x
			velocity.z = desired.z
		State.STRAFE_ATTACK:
			state_machine.travel("Attack")
			strafe_timer -= delta
			if strafe_timer <= 0.0:
				strafe_dir *= -1.0
				strafe_timer = strafe_flip_interval * randf_range(0.75, 1.35)

			# Vetor lateral perpendicular a forward no plano XZ
			var right := Vector3(-forward.z, 0.0, forward.x)
			var strafe_vec := right * strafe_dir * strafe_speed

			# Ajuste suave de distância para não colar nem fugir demais
			var range_error := dist - preferred_range
			var radial_vec := forward * clampf(range_error * 0.6, -1.0, 1.0) * (move_speed * 0.5)

			velocity.x = strafe_vec.x + radial_vec.x
			velocity.z = strafe_vec.z + radial_vec.z

			if attack_timer <= 0.0:
				_perform_attack()
				attack_timer = attack_cooldown

	move_and_slide()

func _perform_attack() -> void:
	# Instanciar projétil ou aplicar dano se o alvo tiver método compatível
	velocity.x = 0
	velocity.z = 0
	if target.has_method("take_damage"):
		target.take_damage(DamageInfo.new(10, self, target))

func _on_vision_body_entered(body: Node) -> void:
	if body is Player:
		target = body
		strafe_dir = -1.0 if randf() < 0.5 else 1.0
		strafe_timer = strafe_flip_interval

func _on_vision_body_exited(body: Node) -> void:
	if body == target:
		target = null
