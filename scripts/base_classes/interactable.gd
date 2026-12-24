class_name Interactable
extends CollisionObject3D

signal interacted(interactor: Node)

@export var prompt_message: String = "Interact"
@export var is_enabled: bool = true

func interact(interactor: Node) -> void:
	if not is_enabled:
		return
	interacted.emit(interactor)
