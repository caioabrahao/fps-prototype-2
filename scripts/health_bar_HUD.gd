extends ProgressBar

var owner_health_component: HealthComponent

func initialize(char_health_component: HealthComponent) -> void:
	owner_health_component = char_health_component
	
	char_health_component.health_changed.connect(_update_health_bar)
	_update_health_bar(char_health_component.current_health, char_health_component.max_health)
	
func _update_health_bar(health: float, max_health: float) -> void:
	self.max_value = max_health
	self.value = health
	$"../SegmentedHealthBar".update_segmented_healthbar(health,max_health)
