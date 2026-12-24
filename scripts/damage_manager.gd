extends CanvasLayer

@export var popup_scene: PackedScene = preload("res://scenes/damage_popup.tscn")
@export var pool_size: int = 48

var _pool: Array[Label] = []
var _active: Array[Dictionary] = []

func _ready() -> void:
	for i in pool_size:
		var lbl := popup_scene.instantiate() as Label
		lbl.visible = false
		add_child(lbl)
		_pool.append(lbl)
		
func spawn_damage(amount: float, world_pos: Vector3, is_crit := false) -> void:
	var lbl := _acquire()
	if lbl == null:
		return
		
	lbl.text = str(roundi(amount)) if is_equal_approx(amount, round(amount)) else "%.1f" % amount
	lbl.modulate = Color(1.0, 0.25, 0.25) if is_crit else Color.WHITE
	lbl.scale = Vector2.ONE * (1.35 if is_crit else 1.0)
	lbl.visible = true
	
	var jitter := Vector3(randf_range(-0.25, 0.25), randf_range(0.0, 0.25), randf_range(-0.25, 0.25))
	var entry := {
		"label": lbl,
		"world_pos": world_pos + jitter,
		"rise": 0.0,
		"age": 0.0,
		"lifetime": 0.65,
	}
	_active.append(entry)
	
	var tween := create_tween()
	tween.tween_property(lbl, "scale", Vector2.ONE * (1.1 if is_crit else 0.9), 0.12).set_ease(Tween.EASE_OUT)
	tween.tween_interval(0.25)
	tween.tween_property(lbl, "modulate:a", 0.0, 0.28)
	
func _process(delta: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return

	for i in range(_active.size() - 1, -1, -1):
		var e: Dictionary = _active[i]
		e["age"] += delta
		e["rise"] += 48.0 * delta

		if e["age"] >= e["lifetime"] or cam.is_position_behind(e["world_pos"]):
			var label: Label = e["label"]
			label.visible = false
			_pool.append(label)
			_active.remove_at(i)
			continue

		var screen_pos := cam.unproject_position(e["world_pos"])
		var lbl: Label = e["label"]
		lbl.position = screen_pos - lbl.size * 0.5 - Vector2(0.0, e["rise"])

	
func _acquire() -> Label:
	if not _pool.is_empty():
		return _pool.pop_back()
	if not _active.is_empty():
		var oldest: Dictionary = _active.pop_front()
		return oldest["label"]
	return null
