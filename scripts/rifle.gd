class_name Rifle
extends Node3D

signal ammo_changed

@export var bullet_damage: float = 15.0
@export var max_ammo: int = 12
@export var shot_delay: float = 1.5
var shot_delay_timer: float = 0
var current_ammo: int

@onready var muzzle_flash_sprite: Sprite3D = $Muzzle/Sprite3D
@onready var muzzle_flash_light: OmniLight3D = $Muzzle/OmniLight3D
@onready var anim_player: AnimationPlayer = $AnimationPlayer


var holder: CharacterBody3D
var aim_raycast: RayCast3D
var can_shoot: bool = true
var camera_recoil: Node3D
var weapon_holder: Node3D

func _ready() -> void:
	current_ammo = clamp(max_ammo, 0, max_ammo)
	shot_delay = anim_player.get_animation("cycle").length

func initialize(
	char_holder: CharacterBody3D, 
	source: RayCast3D, 
	char_camera_recoil: Node3D,
	char_weapon_holder: Node3D
	) -> void:
	holder = char_holder
	aim_raycast = source
	camera_recoil = char_camera_recoil
	weapon_holder = char_weapon_holder
	print("Raycast received by Weapon!")
		
func shoot() -> void:
	if not aim_raycast:
		print("No raycast received by Weapon!")
		return
	if not can_shoot:
		return
	if current_ammo <= 0:
		return
		
	can_shoot = false
	shot_delay_timer = shot_delay
	
	current_ammo -= 1
	ammo_changed.emit(current_ammo, max_ammo)

	_trigger_muzzle_flash()
	if holder is Player:
		camera_recoil.add_recoil(1.8, 0.4, 0.3)
		weapon_holder.add_kickback(0.06, 0.015, 3.5)
	
	aim_raycast.force_raycast_update()
	if not aim_raycast.is_colliding():
		return
	var hit_object = aim_raycast.get_collider()
	var health = hit_object.get_node_or_null("HealthComponent")
	var hit_position: Vector3 = aim_raycast.get_collision_point()
	if health:
		var hit: DamageInfo = DamageInfo.new(bullet_damage, holder, hit_object, hit_position)
		health.take_damage(hit)

	if current_ammo == 0:
		_realod()
	else:
		anim_player.play("cycle")
		
func _physics_process(delta: float) -> void:
	if shot_delay_timer > 0.0:
		shot_delay_timer -= delta
		if shot_delay_timer <= 0.0:
			can_shoot = true
		
func _trigger_muzzle_flash() -> void:
	var tween := create_tween()
	tween.tween_property(muzzle_flash_sprite, "visible", true, 0.02)
	tween.tween_property(muzzle_flash_light, "visible", true, 0.02)
	tween.tween_property(muzzle_flash_sprite, "visible", false, 0.07)
	tween.tween_property(muzzle_flash_light, "visible", false, 0.07)
	
func _realod() -> void:
	can_shoot = false
	current_ammo = max_ammo
	ammo_changed.emit(current_ammo, max_ammo)
	anim_player.play("reload")
	await anim_player.animation_finished
	can_shoot = true
