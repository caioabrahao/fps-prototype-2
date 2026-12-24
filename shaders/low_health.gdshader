
shader_type canvas_item;

uniform vec4 pulse_color : source_color = vec4(0.8, 0.02, 0.02, 1.0);
uniform float intensity : hint_range(0.0, 1.0) = 0.35;
uniform float pulse_speed : hint_range(0.0, 5.0) = 1.5;
uniform float border_size : hint_range(0.0, 1.0) = 0.35;
uniform float softness : hint_range(0.01, 1.0) = 0.5;

void fragment() {
	vec2 uv = UV;

	// Distance from the closest screen edge.
	float edge = min(
		min(uv.x, 1.0 - uv.x),
		min(uv.y, 1.0 - uv.y)
	);

	// Create a soft vignette around the borders.
	float vignette = 1.0 - smoothstep(
		0.0,
		border_size * softness,
		edge
	);

	// Subtle breathing pulse.
	float pulse = 0.5 + 0.5 * sin(TIME * pulse_speed);

	float alpha = vignette * intensity * (0.65 + pulse * 0.35);

	COLOR = vec4(pulse_color.rgb, alpha);
}
