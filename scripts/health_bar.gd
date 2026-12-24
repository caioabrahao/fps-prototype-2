class_name HealthBar3D
extends Sprite3D

@export var show_only_when_damaged: bool = true
@export var max_visible_distance: float = 35.0

@onready var progress_bar: ProgressBar = $SubViewport/ProgressBar
@onready var sub_viewport: SubViewport = $SubViewport
var health_component: HealthComponent

func _ready() -> void:
	if show_only_when_damaged:
		self.visible = false

func initialize(char_health_component: HealthComponent) -> void:
	health_component = char_health_component
	health_component.health_changed.connect(update_health_bar)
	#$SubViewport/SegmentedHealthBar.initialize(health_component.current_health, health_component.max_health)
	update_health_bar(health_component.current_health, health_component.max_health)

func update_health_bar(current_health: float, max_health: float) -> void:
	if not health_component.is_node_ready():
		await health_component.ready
	progress_bar.max_value = max_health
	progress_bar.value = current_health
	
	$SubViewport/SegmentedHealthBar.update_segmented_healthbar(current_health, max_health)
	
	if show_only_when_damaged and current_health < max_health:
		self.visible = true
	
	sub_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	
func _process(_delta: float) -> void:
	if not self.visible:
		return
	var cam := get_viewport().get_camera_3d()
	if cam:
		var dist := global_position.distance_to(cam.global_position)
		self.visible = dist <= max_visible_distance and progress_bar.value < progress_bar.max_value
