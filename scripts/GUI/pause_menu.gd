extends CanvasLayer

@onready var resume_btn: Button = $Control/MarginContainer/VBoxContainer/Buttons/ResumeBtn
@onready var options_btn: Button = $Control/MarginContainer/VBoxContainer/Buttons/OptionsBtn
@onready var quit_btn: Button = $Control/MarginContainer/VBoxContainer/Buttons/QuitBtn
@onready var sound_config_panel: Panel = $Control/SoundConfigPanel

var is_open: bool = false

func _ready() -> void:
	self.hide()
	resume_btn.pressed.connect(_on_resume_pressed)
	options_btn.pressed.connect(_on_options_pressed)
	quit_btn.pressed.connect(_on_quit_pressed)
	
func _on_resume_pressed() -> void:
	close()
	
func _on_options_pressed() -> void:
	sound_config_panel.open()
	
func _on_quit_pressed() -> void:
	get_tree().quit()

func toggle() -> void:
	if is_open:
		close()
	else:
		open()

func open() -> void:
	if is_open:
		return
	self.show()
	is_open = true

func close() -> void:
	if not is_open:
		return
	self.hide()
	sound_config_panel.close()
	is_open = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
