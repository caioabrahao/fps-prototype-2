extends ColorRect

var owner_health_component: HealthComponent
@onready var shader: ShaderMaterial = self.material as ShaderMaterial

func _ready() -> void:
	shader.set_shader_parameter("intensity", 0.0)

func initialize(char_health_component: HealthComponent) -> void:
	owner_health_component = char_health_component
	char_health_component.health_changed.connect(_update_health_shader)
	owner_health_component.has_died.connect(_on_death)
	
	
func _update_health_shader(current_hp: float, max_hp: float) -> void:
	var percent = MathUtils.get_percent(current_hp, max_hp)
	if percent > 65:
		var tween := create_tween()
		tween.tween_property(shader, "shader_parameter/intensity", 0.00, 1)\
			.set_trans(Tween.TRANS_SINE)\
			.set_ease(Tween.EASE_OUT)
	elif percent > 50:
		var tween := create_tween()
		tween.tween_property(shader, "shader_parameter/intensity", 0.2, 1)\
			.set_trans(Tween.TRANS_SINE)\
			.set_ease(Tween.EASE_OUT)
	elif percent > 25:
		var tween := create_tween()
		tween.tween_property(shader, "shader_parameter/intensity", 0.12, 1)\
			.set_trans(Tween.TRANS_SINE)\
			.set_ease(Tween.EASE_OUT)
	elif percent <= 25:
		var tween := create_tween()
		tween.tween_property(shader, "shader_parameter/intensity", 0.35, 1)\
			.set_trans(Tween.TRANS_SINE)\
			.set_ease(Tween.EASE_OUT)
			
func _on_death() -> void:
	shader.set_shader_parameter("intensity", 0.0)
