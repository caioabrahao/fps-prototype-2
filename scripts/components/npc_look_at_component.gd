class_name NPCLookAtComponent
extends Node

## ADD DEPENDENCY INJECTION LATER!

var owner_body : CharacterBody3D

@export var turn_speed: float = 5.0
var target_player: Node3D = null
var is_turning_body: bool = false

@onready var head_look_at: LookAtModifier3D = $"../YellowMannequin/Mannequin/Armature/Skeleton3D/HeadLookAt"
@onready var spine_look_at: LookAtModifier3D = $"../YellowMannequin/Mannequin/Armature/Skeleton3D/SpineLookAt"
@onready var anim_tree: AnimationTree = $"../YellowMannequin/Mannequin/AnimationTree"
@onready var detection_zone: NPCPerceptionComponent = $"../DetectionZone"

@export var turn_deadzone_deg: float = 75.0 # Angle before the legs start turning
@export var body_turn_speed: float = 4.0

var look_tween: Tween
var is_looking: bool = true

func initialize(body: CharacterBody3D) -> void:
	pass
	
func look_at(target: Node3D = null) -> void:
	if not target.camera:
		await target.camera.ready
	var path = spine_look_at.get_path_to(target.camera)
	spine_look_at.target_node = path
	head_look_at.target_node = path
	_tween_look_influence(1.0)
	
	is_looking = true
	
func stop_looking_at() -> void:
	_tween_look_influence(0.0, true)
	
	is_looking = false

func _ready() -> void:
	detection_zone.body_entered.connect(_on_detection_zone_body_entered)
	detection_zone.body_exited.connect(_on_detection_zone_body_exited)
	owner_body = owner # maybe remove layer? idk

func _on_detection_zone_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		target_player = body
		
		look_at(body)

func _on_detection_zone_body_exited(body: Node3D) -> void:
	if body == target_player:
		target_player = null
		
	stop_looking_at()

func _physics_process(delta: float) -> void:
	if not owner_body.is_on_floor():
		owner_body.velocity += owner_body.get_gravity() * delta
		owner_body.move_and_slide()
		
	if not target_player:
		return
	if not is_looking:
		return
		
	var to_player = target_player.global_position - owner_body.global_position
	to_player.y = 0.0
	if to_player.length_squared() < 0.001:
		return
	to_player = to_player.normalized()
	
	var target_blend: float = 1.0 if is_turning_body else 0.0
	var current_blend: float = anim_tree.get("parameters/Idle/Blend2/blend_amount")
	anim_tree.set("parameters/Idle/Blend2/blend_amount", move_toward(current_blend, target_blend, 5.0 * delta))
	
	var forward = owner_body.global_transform.basis.z
	var angle_diff = rad_to_deg(forward.angle_to(to_player))

	# Hysteresis: commit to the bit 
	if angle_diff > turn_deadzone_deg:
		is_turning_body = true
	elif angle_diff < 15.0:
		is_turning_body = false

	if is_turning_body:
		var target_yaw = atan2(to_player.x, to_player.z) # Remove minus signs if model faces +Z
		owner_body.rotation.y = lerp_angle(owner_body.rotation.y, target_yaw, body_turn_speed * delta)
	
			
func _tween_look_influence(target_value: float, clear_target_on_finish: bool = false) -> void:
	if look_tween:
		look_tween.kill()
	look_tween = create_tween()
	look_tween.tween_property(head_look_at, "influence", target_value, 0.35).set_trans(Tween.TRANS_SINE)
	if clear_target_on_finish:
		look_tween.tween_callback(func(): head_look_at.target_node = NodePath(""))
