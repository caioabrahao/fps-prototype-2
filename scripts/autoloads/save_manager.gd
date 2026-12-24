extends Node

const SETTINGS_PATH := "user://settings.cfg"
const SAVE_PATH := "user://save_data.tres"

#var game_data: Dictionary = {
#	"player_level": 1,
#	"player_xp": 0,
#	"unlocked_levels": ["level_1"]
#}

func _ready() -> void:
	# Automatically apply saved settings the moment the game boots
	load_settings()
	#load_game()
	
# --- SETTINGS (Audio, Video, Controls) ---

func save_setting(section: String, key: String, value: Variant) -> void:
	var config := ConfigFile.new()
	# Load existing file first so we don't overwrite other sections/keys
	config.load(SETTINGS_PATH)
	config.set_value(section, key, value)
	config.save(SETTINGS_PATH)

func get_setting(section: String, key: String, default: Variant = null) -> Variant:
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) != OK:
		return default
	return config.get_value(section, key, default)

func load_settings() -> void:
	# Apply saved audio bus volumes on startup
	for bus_name in ["Master", "Music", "SFX"]:
		var bus_idx := AudioServer.get_bus_index(bus_name)
		if bus_idx == -1:
			continue
		var vol: float = get_setting("audio", bus_name, 1.0)
		AudioServer.set_bus_volume_db(bus_idx, linear_to_db(vol))
		AudioServer.set_bus_mute(bus_idx, vol <= 0.001)

# --- GAMEPLAY PROGRESSION (Levels, XP, Unlocks) ---

#func save_game() -> void:
#	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
#	if file:
#		file.store_var(game_data)
#
#func load_game() -> void:
#	if not FileAccess.file_exists(SAVE_PATH):
#		return
#	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
#	if file:
#		var loaded = file.get_var()
#		if loaded is Dictionary:
#			# Merge loaded keys so newly added default keys aren't lost on older saves
#			game_data.merge(loaded, true)
