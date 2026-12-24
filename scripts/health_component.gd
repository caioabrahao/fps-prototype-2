class_name HealthComponent
extends Node

signal health_changed
signal has_died

@export var death_particles_scene: PackedScene = preload("res://scenes/death_particles.tscn")
@export var max_health: float = 200.0
@export var is_invincible: bool = false
var current_health: float 
var body: Node3D

func initialize(p_node: Node3D) -> void:
	body = p_node # currently unused!
	
func _ready() -> void:
	current_health = clamp(max_health, 0, max_health)
	body = get_parent()
	#print("Health Component Active for: " + body.name)
	
func take_damage(damage_info: DamageInfo) -> void:
	if is_invincible:
		print(body.name + "is Invincible. No damage registered")
		return
	if current_health - damage_info.amount <= 0:
		print(body.name + " died by " + damage_info.dealer.name)
		_die()
	current_health -= damage_info.amount
	health_changed.emit(current_health, max_health)
	print(body.name + " took " + str(damage_info.amount) + " from " + damage_info.dealer.name + "(HP is now " + str(current_health) + ")")

func _die() -> void:
	if death_particles_scene:
		var fx := death_particles_scene.instantiate() as Node3D
		get_tree().current_scene.add_child(fx)
		fx.global_position = body.global_position + Vector3(0, 1.0, 0)
		has_died.emit(owner)
		
	body.queue_free()
