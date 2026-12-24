class_name HurtboxController
extends Node

var body_hurtbox: Area3D
var head_hurtbox: Area3D
var health_component: HealthComponent
var component_owner: CharacterBody3D
var anim_player: AnimationPlayer

@export var damage_multiplier: float = 1.0
@export var is_critical: bool = false


func initialize(
		char_component_owner: CharacterBody3D,
		char_body_hurtbox: Area3D, 
		char_head_hurtbox: Area3D,
		char_health_component: HealthComponent,
	):
	component_owner = char_component_owner
	body_hurtbox = char_body_hurtbox
	head_hurtbox = char_head_hurtbox
	health_component = char_health_component
	
	for child in find_children("*", "Hurtbox", true, false):
		print("Found Hurtbox")
		child.initialize(health_component)
		child.gets_hit.connect(component_owner._on_hit)
	

	
	
