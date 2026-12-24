class_name GameManager

extends Node3D

@export var player_scene: PackedScene = preload("res://scenes/player.tscn")

@onready var level_map: Map = $Map
@onready var respawn_timer: Timer = $RespawnTimer
@onready var death_screen: CanvasLayer = $DeathScreen

func _ready() -> void:
	spawn_player()
	respawn_timer.timeout.connect(spawn_player)

func spawn_player() -> void:
	death_screen.hide()
	var new_player := player_scene.instantiate()
	get_tree().current_scene.add_child(new_player)
	new_player.player_died.connect(_on_player_death)
	if level_map.player_spawn_marker:
		new_player.global_transform = level_map.player_spawn_marker.global_transform
	else:
		push_error("No Player Spawn Found!")
		new_player.global_position = Vector3(0, 5, 0)
	print("Player Spawned")
	
func _on_player_death() -> void:
	death_screen.show()
	respawn_timer.start()
	
func _process(_delta: float) -> void:
	if not respawn_timer.is_stopped():
		death_screen.update_respawn_timer_label(respawn_timer.time_left)
	
	
