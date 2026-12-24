extends Node3D

@onready var muzzle_flash_sprite: Sprite3D = $Muzzle/Sprite3D
@onready var muzzle_flash_light: OmniLight3D = $Muzzle/OmniLight3D

func _trigger_muzzle_flash() -> void:
	var tween := create_tween()
	tween.tween_property(muzzle_flash_sprite, "visible", true, 0.02)
	tween.tween_property(muzzle_flash_light, "visible", true, 0.02)
	tween.tween_property(muzzle_flash_sprite, "visible", false, 0.07)
	tween.tween_property(muzzle_flash_light, "visible", false, 0.07)
