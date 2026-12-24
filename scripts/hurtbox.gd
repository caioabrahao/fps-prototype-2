class_name Hurtbox
extends Area3D

signal gets_hit

@export var damage_multiplier: float = 1.0
@export var is_critical: bool = false
var health_component: HealthComponent

func _ready() -> void:
	set_collision_layer_value(1, false)
	set_collision_layer_value(5, true)
	set_collision_mask_value(1, false)

func initialize(char_health_component: HealthComponent):
	health_component = char_health_component

func apply_hit(damage_info: DamageInfo) -> bool:
	if health_component:
		var final_damage: DamageInfo = damage_info
		final_damage.amount *= damage_multiplier
		if not health_component.owner is Player:
			DamageManager.spawn_damage(damage_info.amount, damage_info.hit_position, is_critical)
		health_component.take_damage(final_damage)
		gets_hit.emit(is_critical)
		return is_critical
	else:
		push_warning("No Health Component Found!")
		return false
