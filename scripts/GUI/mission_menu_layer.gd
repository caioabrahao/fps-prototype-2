extends CanvasLayer

@export var mission_prototype_scene: PackedScene = preload("res://scenes/levels/mission_prototype.tscn")

func _ready() -> void:
	$MissionScreen/VBoxContainer/Mission1.pressed.connect(_on_mission1_selected)
	
func _on_mission1_selected() -> void:
	print("Selected Mission One")
	get_tree().change_scene_to_packed(mission_prototype_scene)
	
