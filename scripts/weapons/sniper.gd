extends Node3D

@export var round_scene: PackedScene = preload("res://scenes/weapons/sniper_projectile.tscn")
@export var muzzle_speed := 420.0
@export var base_damage := 110.0
@export var max_aim_distance := 1000.0

@onready var muzzle: Marker3D = $Muzzle/Marker3D

func fire_sniper(camera: Camera3D, player_rid: RID) -> void:
	var space := camera.get_world_3d().direct_space_state
	var cam_origin := camera.global_position
	var cam_forward := -camera.global_transform.basis.z
	var aim_point := cam_origin + cam_forward * max_aim_distance

	var aim_query := PhysicsRayQueryParameters3D.create(cam_origin, aim_point)
	aim_query.exclude = [player_rid]
	aim_query.collide_with_areas = true
	var aim_hit := space.intersect_ray(aim_query)
	if not aim_hit.is_empty():
		aim_point = aim_hit.position

	var spawn_pos := muzzle.global_position
	var dir := (aim_point - spawn_pos).normalized()

	var round_instance := round_scene.instantiate()
	get_tree().current_scene.add_child(round_instance)
	round_instance.setup(spawn_pos, dir, muzzle_speed, base_damage, player_rid)
