extends Area3D

func _ready() -> void:
	self.body_entered.connect(_on_body_entered)
	
func _on_body_entered(body: Node3D) -> void:
	if body.has_method("take_damage"):
		body.take_damage(DamageInfo.new(9999999, self, body))
