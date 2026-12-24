extends Area3D

signal objective_entered(objective_id: int)

@export var objective_id: int = 0
var is_reached: bool = false

func _ready() -> void:
	self.body_entered.connect(_on_body_entered)
	
func _on_body_entered(body: Node) -> void:
	if is_reached:
		return
	objective_entered.emit(objective_id)
	is_reached = true
	print(body.name + " reached objective " + str(objective_id))
		
