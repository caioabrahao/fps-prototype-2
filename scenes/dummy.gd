class_name DummyBot
extends CharacterBody3D

@onready var health_component: HealthComponent = $HealthComponent
@onready var health_bar: HealthBar3D = $HealthBar
@onready var weapon := $Head/WeaponHolder/Rifle
@onready var raycast: RayCast3D = $Head/RayCast3D
@onready var weapon_holder: Node3D = $Head/WeaponHolder
@onready var timer: Timer = $"../Timer"

func _ready() -> void:
	health_bar.initialize(health_component)
	weapon.initialize(self, raycast, null, weapon_holder)
	timer.start()
	timer.timeout.connect(_on_timer_timeout)
	$Hurtbox.initialize(health_component)
	
func _on_timer_timeout() -> void:
	weapon.shoot()
	
