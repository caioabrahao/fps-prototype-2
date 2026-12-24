extends Label

var weapon: Node

func initialize(char_weapon: Node):
	weapon = char_weapon
	if weapon.has_signal("ammo_changed"):
		weapon.ammo_changed.connect(_update_ammo_label)
		_update_ammo_label(weapon.current_ammo, weapon.max_ammo)
	
func _update_ammo_label(current_ammo: int, max_ammo: int) -> void:
	self.text = "%d / %d" % [current_ammo, max_ammo]
	
