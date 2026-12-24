extends CanvasLayer

@onready var timer_label: Label = $Control/VBoxContainer/TimerLabel

func _ready() -> void:
	self.hide()

func update_respawn_timer_label(time: float) -> void:
	timer_label.text = "%.1f" % time
