class_name NPCPerceptionComponent
extends Area3D

var target_player: CharacterBody3D

func _ready() -> void:
	body_entered.connect(_on_detection_zone_body_entered)
	body_exited.connect(_on_detection_zone_body_exited)

func _on_detection_zone_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		target_player = body

func _on_detection_zone_body_exited(body: Node3D) -> void:
	if body == target_player:
		target_player = null
		
func get_current_target() -> CharacterBody3D:
	return target_player
