extends CharacterBody3D

@onready var health_component: HealthComponent = $HealthComponent
@onready var health_bar: HealthBar3D = $HealthBar
@onready var revolver: HitscanWeapon = $YellowMannequin/Mannequin/Armature/Skeleton3D/WeaponBoneAttachment/Blaster/Revolver
@onready var hitscan_raycast: RayCast3D = $YellowMannequin/Mannequin/Armature/Skeleton3D/Head/HitscanRaycast
# for testing purposes only:
@onready var camera_3d: Camera3D = get_viewport().get_camera_3d()

func _ready() -> void:
	health_bar.initialize(health_component)
	revolver.initialize(self, hitscan_raycast, null, $YellowMannequin/Mannequin/Armature/Skeleton3D/WeaponBoneAttachment/Blaster)
	for child:Hurtbox in find_children("*", "Hurtbox", true, false):
		child.initialize(health_component)
		
		
# for testing purposes only:
func get_click_point(cam: Camera3D, dist := 1000.0) -> Variant:
	var xy := get_viewport().get_mouse_position()
	var start := cam.project_ray_origin(xy)
	var stop := start + cam.project_ray_normal(xy) * dist
	var query := PhysicsRayQueryParameters3D.create(start, stop)
	query.collide_with_areas = true
	var hit := cam.get_world_3d().direct_space_state.intersect_ray(query)
	#print("Got click position: " + str(hit.get("position")))
	return hit.get("position")
	
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("aim"):
		var click_coord = get_click_point(camera_3d)
		if click_coord != null:
			$AIMovementComponent._go_to(click_coord)
	if event.is_action_pressed("shoot"):
		revolver.try_shoot()
