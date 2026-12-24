extends RayCast3D

@onready var prompt_label: Label = $CanvasLayer/Label

var current_interactable: Interactable = null

func _physics_process(_delta: float) -> void:
	var hit := get_collider()
	
	if hit is Interactable and hit.is_enabled:
		if current_interactable != hit:
			current_interactable = hit
			if prompt_label:
				prompt_label.text = "[E] " + hit.prompt_message
				prompt_label.show()
	else:
		if current_interactable != null:
			current_interactable = null
			if prompt_label:
				prompt_label.hide()
					
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and current_interactable:
		current_interactable.interact(owner)
		get_viewport().set_input_as_handled()
