extends CanvasLayer

@onready var health_bar: ProgressBar = $Root/MarginContainer/HBoxContainer/HealthBar
@onready var ammo_label: Label = $Root/MarginContainer/BottomRight/AmmoLabel
@onready var low_health_overlay: ColorRect = $Root/LowHealthOverlay
@onready var hitmarker: ColorRect = $Root/Hitmarker

var hud_owner: CharacterBody3D 
var owner_health_component: HealthComponent

func initialize(char_hud_owner: CharacterBody3D, char_health_component: HealthComponent, char_weapon: Node) -> void:
	hud_owner = char_hud_owner
	owner_health_component = char_health_component
	
	health_bar.initialize(char_health_component)
	if char_weapon:
		ammo_label.initialize(char_weapon)
	$Root/MarginContainer/HBoxContainer/SegmentedHealthBar.initialize(owner_health_component.current_health, owner_health_component.max_health)
	low_health_overlay.initialize(owner_health_component)
	hitmarker.initialize(hud_owner.weapon)
