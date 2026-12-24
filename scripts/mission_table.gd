extends Interactable

@onready var mission_screen: Control = $MissionMenuLayer/MissionScreen
var active_player: Node = null

func _ready() -> void:
	mission_screen.hide()
	interacted.connect(_on_interacted)
	
func _on_interacted(interactor: Node) -> void:
	active_player = interactor
	
	mission_screen.show()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	if "can_control" in active_player.movement_component:
		active_player.movement_component.can_control = false
	is_enabled = false
	
func close_menu() -> void:
	mission_screen.hide()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
	if "can_control" in active_player.movement_component:
		active_player.movement_component.can_control = true
	
	active_player = null
	is_enabled = true
	
func _unhandled_input(event: InputEvent) -> void:
	if mission_screen.visible and event.is_action_pressed("ui_cancel"):
		close_menu()
		get_viewport().set_input_as_handled()
