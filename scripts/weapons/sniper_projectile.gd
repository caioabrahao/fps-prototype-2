extends Area3D

@export var lifetime := 3.0

var velocity := Vector3.ZERO
var damage := 100.0
var headshot_multiplier := 2.5
var shooter_rid: RID
var _age := 0.0

func setup(start_pos: Vector3, dir: Vector3, speed: float, dmg: float, shooter: RID) -> void:
	global_position = start_pos
	velocity = dir.normalized() * speed
	damage = dmg
	shooter_rid = shooter
	look_at(global_position + velocity, Vector3.UP)
	
func _physics_process(delta: float) -> void:
	_age += delta
	if _age >= lifetime:
		queue_free()
		return
		
	velocity.y -= gravity * delta
	var next_pos := global_position + velocity * delta
	
	var query := PhysicsRayQueryParameters3D.create(global_position, next_pos)
	query.exclude = [shooter_rid]
	query.collide_with_areas = true # catches separate head hitbox Area3Ds
	query.collide_with_bodies = true
	
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		_on_hit(hit)
		return
		
	global_position = next_pos
	if velocity.length_squared() > 0.001:
		look_at(global_position + velocity, Vector3.UP)

func _on_hit(hit: Dictionary) -> void:
	var collider: Object = hit.collider
	var final_damage := damage

	if collider.has_method("take_damage"):
		collider.take_damage(final_damage, hit.position, velocity.normalized())
	queue_free()
