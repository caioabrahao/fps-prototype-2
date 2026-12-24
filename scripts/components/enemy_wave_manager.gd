class_name EnemyWaveManager
extends Node

signal wave_started(wave_index: int)
signal wave_cleared(wave_index: int)
signal all_waves_cleared

@export var waves: Array[EnemyWave] = []
@export var spawn_points: Array[Node3D] = []
@export var enemy_parent: Node
@export var time_between_waves: float = 3.0

@export var spacing: float = 1.5
@export var columns: int = 3

@export var manequin_scene: PackedScene = preload("res://scenes/characters/manequin.tscn")
@export var evil_cube_scene: PackedScene = preload("res://scenes/evil_cube.tscn")
@onready var enemy_spawn_marker: Marker3D = $EnemySpawer

var _current_wave: int = -1
var _alive_enemies: int = 0
var _spawning: bool = false


func _ready() -> void:
	if enemy_parent == null:
		enemy_parent = get_parent()
	start_next_wave()
	
func start_next_wave() -> void:
	if _spawning:
		return
	_current_wave += 1
	if _current_wave >= waves.size():
		all_waves_cleared.emit()
		return
	
	var wave := waves[_current_wave]
	_spawning = true
	wave_started.emit(_current_wave)
	
	for i in wave.count:
		_spawn_enemy(wave, i)
		if i < wave.count - 1:
			await get_tree().create_timer(wave.spawn_interval).timeout
			
	_spawning = false
	_check_wave_cleared()
	
func _spawn_enemy(wave: EnemyWave, index: int) -> void:
	if wave.enemy_scene == null or spawn_points.is_empty():
		push_warning("No Enemy Scene or Spawn Point configured.")
		return
		
	var enemy := wave.enemy_scene.instantiate()
	enemy_parent.add_child.call_deferred(enemy)
	
	await enemy.ready
	
	var marker: Marker3D = spawn_points.pick_random()
	if enemy is Node3D and marker != null:
		enemy.global_position = _get_grid_position(marker, index)
		
	if "max_health" in enemy:
		enemy.max_health *= wave.health_multiplier
	if "speed" in enemy:
		enemy.speed *= wave.speed_multiplier

	_alive_enemies += 1
	if enemy.has_signal("has_died"):
		enemy.has_died.connect(_on_enemy_removed)

	
func _on_enemy_removed(_enemy: Node) -> void:
	_alive_enemies = max(_alive_enemies - 1, 0)
	_check_wave_cleared()

func _check_wave_cleared() -> void:
	if _spawning or _alive_enemies > 0:
		return

	wave_cleared.emit(_current_wave)
	if _current_wave + 1 < waves.size():
		await get_tree().create_timer(time_between_waves).timeout
		start_next_wave()
	else:
		all_waves_cleared.emit()
		
func _get_grid_position(marker: Node3D, index: int) -> Vector3:
	var row: int = index / columns
	var col := index % columns
	# Center the grid around the marker
	var x_offset := (col - (columns - 1) * 0.5) * spacing
	var z_offset := row * spacing
	return marker.global_position + marker.global_basis * Vector3(x_offset, 0.0, z_offset)
	
