extends Map

@onready var spawn_area: Area3D = $SpawnArea
@onready var spawn_door: Node3D = $SpawnDoor
@onready var objective_door: Node3D = $ObjectiveDoor


func _ready() -> void:
	spawn_area.body_entered.connect(_on_area_entered)
	objective_door.close_door()
	
func _on_area_entered(_body: Node3D) -> void:
	if not spawn_door.is_closed:
		return
	spawn_door.open_door()
