extends Panel

const SETTINGS_PATH := "user://audio_settings.cfg"
const CRITICAL_HITMARKER = preload("uid://c1f05wamsrqp1")
const REVOLVER_SHOT_1 = preload("uid://bnkb02ssftixk")
const BTN_HOVER = preload("uid://o76yht4nkce0")
const HITMARKER_SOFT = preload("uid://dekka214fwknu")


@onready var back_btn: Button = $VBoxContainer/BackBtn
@onready var master_slider: HSlider = %MasterSlider
@onready var ui_slider: HSlider = %UISlider
@onready var sfx_slider: HSlider = %SFXSlider
@onready var preview_player: AudioStreamPlayer = $PreviewPlayer
var audio_bus_list := ["Master", "UI", "SFX"]

func _ready() -> void:
	self.hide()
	
	back_btn.pressed.connect(_on_back_pressed)
	sfx_slider.drag_ended.connect(_play_preview_sound.bind(CRITICAL_HITMARKER))
	ui_slider.drag_ended.connect(_play_preview_sound.bind(BTN_HOVER))
	master_slider.drag_ended.connect(_play_preview_sound.bind(REVOLVER_SHOT_1))
	_setup_slider(master_slider, "Master")
	_setup_slider(ui_slider, "UI")
	_setup_slider(sfx_slider, "SFX")
	
func _setup_slider(slider: HSlider, bus_name: String) -> void:
	var bus_idx := AudioServer.get_bus_index(bus_name)
	slider.value = db_to_linear(AudioServer.get_bus_volume_db(bus_idx))
	slider.value_changed.connect(_on_slider_value_changed.bind(bus_name, bus_idx))

func _on_slider_value_changed(value: float, bus_name: String, bus_idx: int) -> void:
	AudioServer.set_bus_volume_db(bus_idx, linear_to_db(value))
	AudioServer.set_bus_mute(bus_idx, value <= 0.001)
	SaveManager.save_setting("audio", bus_name, value)
	
func _play_preview_sound(value_changed: bool, preview_track: AudioStream = HITMARKER_SOFT) -> void:
	preview_player.stream = preview_track
	if value_changed and not preview_player.playing:
		preview_player.play()
	
func _save_volumes() -> void:
	var config := ConfigFile.new()
	for bus_name in audio_bus_list:
		var bus_idx := AudioServer.get_bus_index(bus_name)
		var linear_vol := db_to_linear(AudioServer.get_bus_volume_db(bus_idx))
		config.set_value("audio", bus_name, linear_vol)
	config.save(SETTINGS_PATH)
	
func _load_volumes() -> void:
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) != OK:
		return # No save file yet; keep default bus volumes
		
	for bus_name in audio_bus_list:
		var bus_idx := AudioServer.get_bus_index(bus_name)
		var saved_vol: float = config.get_value("audio", bus_name, 1.0)
		AudioServer.set_bus_volume_db(bus_idx, linear_to_db(saved_vol))
		AudioServer.set_bus_mute(bus_idx, saved_vol <= 0.001)
	
func _on_back_pressed() -> void:
	self.hide()


func open() -> void:
	self.show()
func close() -> void:
	self.hide()
