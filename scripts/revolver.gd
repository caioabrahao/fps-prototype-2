extends HitscanWeapon

func _init() -> void:
	bullet_damage = 50
	max_ammo = 6
	recoil_multiplier = 2.0
	kickback_multiplier = 2.2
	
func shoot() -> void:
	super()
	$AudioStreamPlayer3D.play_revolver_shot()
