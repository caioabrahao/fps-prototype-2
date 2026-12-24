extends ColorRect

@onready var hit_material: ShaderMaterial = self.material as ShaderMaterial
@onready var sfx_player: AudioStreamPlayer = $"../../AudioStreamPlayer"

@export var max_streak_lifetime: float = 1

var hit_streak := 0
var streak_lifetime := 0.0
var hit_strength := 0.0

func initialize(player_weapon: Node3D) -> void:
	player_weapon.hit_confirmed.connect(_on_hit_confirmed)
	
func _on_hit_confirmed(damage: float, is_critical = false) -> void:
	hit_streak += 1
	streak_lifetime = max_streak_lifetime
	hit_strength += damage / 150

	sfx_player.play_hitmarker_sound(hit_strength/2, hit_streak, is_critical)
	hit_material.set_shader_parameter(
		"hit_strength",
		hit_strength
	)
	print("Hit streak is " + str(hit_streak))
	
	
func _process(delta: float) -> void:
	if streak_lifetime > 0.0:
		streak_lifetime -= delta
	else:
		hit_streak = 0
	
	if hit_material.get_shader_parameter("hit_strength") > 0:
		hit_strength -= delta
		hit_material.set_shader_parameter(
			"hit_strength",
			hit_strength
		)
	
