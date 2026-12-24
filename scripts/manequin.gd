extends CharacterBody3D

signal has_died

@onready var health_component: HealthComponent = $HealthComponent
@onready var anim_player := $MannequinModel/AnimationPlayer
@onready var anim_tree := $MannequinModel/AnimationTree

func _ready() -> void:
	health_component.initialize(self)
	health_component.has_died.connect(has_died.emit)
	$HealthBar.initialize(health_component)
	$ManequinAIComponent.initialize(self, $DetectionArea, anim_player, anim_tree)
	
	for child:Hurtbox in find_children("*", "Hurtbox", true, false):
		child.initialize(health_component)
	

func _on_hit(is_crit: bool) -> void:
	if not anim_player:
		return
	
	if is_crit:
		anim_player.play("Hit_Head")
	else:
		anim_player.play("Hit_Chest")
		
func take_damage(damage_info: DamageInfo) -> void:
	health_component.take_damage(damage_info)
