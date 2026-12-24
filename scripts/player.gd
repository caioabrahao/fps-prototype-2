class_name Player
extends CharacterBody3D

signal player_died

var can_control: bool = true

@onready var movement_component: MovementComponent = $MovementComponent
@onready var health_component: HealthComponent = $HealthComponent

@onready var camera: Camera3D = $Head/CameraPitch/CameraRecoil/Camera3D
@onready var collision_shape: CollisionShape3D = $CollisionShape3D
@onready var ceiling_check: ShapeCast3D = $CeilingCheck
#@onready var weapon := $Head/CameraPitch/CameraRecoil/WeaponHolder/Revolver
@onready var weapon: Node3D = $Head/CameraPitch/CameraRecoil/WeaponHolder/Sniper

@onready var aim_raycast: RayCast3D = $Head/CameraPitch/CameraRecoil/Camera3D/RayCast3D
@onready var head: Node3D = $Head
@onready var camera_recoil: Node3D = $Head/CameraPitch/CameraRecoil
@onready var camera_pitch: Node3D = $Head/CameraPitch
@onready var weapon_holder: Node3D = $Head/CameraPitch/CameraRecoil/WeaponHolder
@onready var hud: CanvasLayer = $HUD
@onready var hurtbox: Hurtbox = $Hurtbox

func _ready() -> void:
	movement_component.initialize(self, camera, collision_shape, ceiling_check, head, camera_pitch)
	#weapon.initialize(self, aim_raycast, camera_recoil, weapon_holder)
	hud.initialize(self, health_component, weapon)
	hurtbox.initialize(health_component)
	
func _unhandled_input(event: InputEvent) -> void:
	if not can_control:
		return
	if event.is_action_pressed("shoot"):
		#weapon.try_shoot()
		weapon.fire_sniper($Head/CameraPitch/CameraRecoil/Camera3D, self.get_rid())
	if event.is_action_pressed("pause"):
		$PauseMenu.toggle()

		
func take_damage(damage_info: DamageInfo) -> void:
	if not health_component:
		print("Entity " + self.name + " does not have a HealthComponent assigned to it")	
	health_component.take_damage(damage_info)
		
func _exit_tree() -> void:
	player_died.emit()
	
