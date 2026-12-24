extends Node3D

@onready var door_trigger: Area3D = $DoorTrigger
@onready var door_box: CSGBox3D = $DoorBox
var is_closed := false
var open_position: Vector3

func _ready() -> void:
	if door_trigger:
		door_trigger.body_entered.connect(close_door)
	open_position = door_box.position

func close_door(_body: Node = null) -> void:
	if is_closed:
		return
	var tween = create_tween()
	tween.tween_property(door_box, "position", Vector3(0, 2.2, 0), 2)
	tween.set_ease(Tween.EASE_OUT)
	is_closed = true
	
func open_door(_body: Node = null) -> void:
	if not is_closed:
		return
	var tween = create_tween()
	tween.tween_property(door_box, "position", open_position, 2)
	tween.set_ease(Tween.EASE_OUT)
	is_closed = false
	
