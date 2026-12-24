class_name EnemyAttackBehavior
extends Node

var perception_component: NPCPerceptionComponent
var hitscan_raycast: RayCast3D

func initialize(
	char_perception_component: NPCPerceptionComponent,
	char_hitscan_raycast: RayCast3D
) -> void:
	perception_component = char_perception_component
	hitscan_raycast = char_hitscan_raycast
	
func shoot_at() -> void:
	pass
	#look_at()
	#engage
	
