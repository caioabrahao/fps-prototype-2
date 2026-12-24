extends Control

@export var hp_per_segment: float = 25.0
@export var gap: float = 2.0
@export var skew: float = 0.0 # Set to 0.0 for straight blocks
@export var fill_color: Color = Color(0.778, 0.165, 0.183, 1.0)
@export var bg_color: Color = Color(0.12, 0.14, 0.18, 0.65)

var max_health: float
var current_health: float

func initialize(char_health: float, char_max_health: float) -> void:
	current_health = char_health
	max_health = char_max_health


func update_segmented_healthbar(current: float, max_hp: float) -> void:
	current_health = clampf(current, 0.0, max_hp)
	max_health = max_hp
	queue_redraw()
	

func _draw() -> void:
	var count := ceili(max_health / hp_per_segment)
	var usable_w := size.x - gap * maxf(0, count - 1) - absf(skew)
	if usable_w <= 0.0:
		return

	var seg_w := usable_w / float(count)

	for i in count:
		var seg_start := i * hp_per_segment
		var seg_cap := minf(hp_per_segment, max_health - seg_start)
		var x := i * (seg_w + gap) + maxf(0.0, skew)
		var w := seg_w * (seg_cap / hp_per_segment)

		_draw_block(x, w, bg_color)

		var fill_ratio := clampf((current_health - seg_start) / seg_cap, 0.0, 1.0)
		if fill_ratio > 0.0:
			_draw_block(x, w * fill_ratio, fill_color)

func _draw_block(x: float, w: float, col: Color) -> void:
	var pts := PackedVector2Array([
		Vector2(x, 0.0),
		Vector2(x + w, 0.0),
		Vector2(x + w - skew, size.y),
		Vector2(x - skew, size.y),
	])
	draw_colored_polygon(pts, col)
