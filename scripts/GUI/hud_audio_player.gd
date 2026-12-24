extends AudioStreamPlayer

const HITMARKER_PIANO = preload("uid://ct7pi0qg33nhb")

func play_hitmarker_sound(percent: float, sequence: int = 1, is_crit: bool = false):
	var clamped := clampf(percent, 0.0, 1.0)
	volume_db = linear_to_db(clamped)
	
	var base_pitch := 1.15 if is_crit else 0.8
	pitch_scale = base_pitch + (sequence/100.0+0.2)
	#pitch_scale = base_pitch * randf_range(0.95, 1.05)
	
	stream = HITMARKER_PIANO 
	play()
