
shader_type canvas_item;
render_mode unshaded, blend_add;

uniform vec4 hit_color : source_color = vec4(1.0, 0.95, 0.85, 1.0);

uniform float hit_strength : hint_range(0.0, 1.0) = 0.0;

uniform float size : hint_range(0.005, 0.08) = 0.025;
uniform float gap : hint_range(0.005, 0.05) = 0.012;
uniform float thickness : hint_range(0.0005, 0.01) = 0.003;

uniform float edge_blur : hint_range(0.0001, 0.01) = 0.002;
uniform float glow_strength : hint_range(0.0, 2.0) = 0.5;
uniform float glow_radius : hint_range(0.001, 0.02) = 0.006;

void fragment() {
	vec2 p = UV - vec2(0.5);

	// Correct aspect ratio.
	p.x *= SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;

	float alpha = 0.0;
	float glow = 0.0;

	for (int i = 0; i < 4; i++) {
		float angle = 0.785398 + float(i) * 1.570796;

		vec2 dir = vec2(cos(angle), sin(angle));
		vec2 normal = vec2(-dir.y, dir.x);

		float along = dot(p, dir) - gap;
		float across = abs(dot(p, normal));

		// Taper the shard towards both ends.
		float t = clamp(along / size, 0.0, 1.0);
		float width = thickness * sin(t * 3.14159265);

		// Shard shape.
		float longitudinal = max(-along, along - size);
		float lateral = across - width;

		float d = max(longitudinal, lateral);

		// Soft edges.
		float shard = 1.0 - smoothstep(
			-edge_blur,
			edge_blur,
			d
		);

		// Diffuse outer glow.
		float shard_glow = exp(
			-max(d, 0.0) / glow_radius
		);

		alpha = max(alpha, shard);
		glow = max(glow, shard_glow);
	}

	float final_alpha = (
		alpha + glow * glow_strength
	) * hit_strength;

	COLOR = vec4(
		hit_color.rgb * final_alpha,
		final_alpha
	);
}
