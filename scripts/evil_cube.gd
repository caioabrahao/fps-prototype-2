extends CharacterBody3D

@onready var detection_area: Area3D = $DetectionArea
@onready var health_component: HealthComponent = $HealthComponent
@onready var health_bar := $HealthBar
@onready var enemy_ai_component: EnemyAIComponent = $EnemyAIComponent

func _ready() -> void:
	health_component.initialize(self)
	health_bar.initialize(health_component)
	enemy_ai_component.initialize(self, detection_area)
	$Hurtbox.initialize(health_component)
