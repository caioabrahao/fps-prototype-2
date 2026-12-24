extends Node

func get_percent(current: float, maximum: float) -> float:
	if maximum == 0.0:
		return 0.0
	return (current / maximum) * 100.0
