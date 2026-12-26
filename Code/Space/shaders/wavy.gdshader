shader_type canvas_item;

// Optional texture override; leave unassigned to use the node's TEXTURE.
uniform sampler2D source_texture : source_color, filter_linear_mipmap, repeat_enable;
uniform bool use_source_texture = false;

// Wave controls
uniform vec2 amplitude = vec2(0.015, 0.02);          // Base warp strength in UV units
uniform float amplitude_scale_multiplier : hint_range(0.0, 10.0, 0.01) = 1.0; // Global amplitude scale
uniform vec2 frequency = vec2(10.0, 12.0);           // Number of waves across UV space
uniform vec2 speed = vec2(2.5, 2.0);                 // Animation speed (radians/sec)
uniform vec2 phase_coupling = vec2(1.0, 1.0);        // Cross-axis wave coupling
uniform float secondary_wave_mix : hint_range(0.0, 1.0) = 0.35;

// Edge handling when UVs warp outside [0, 1]
uniform bool wrap_edges = true;
uniform vec4 tint : source_color = vec4(1.0);

void fragment() {
	vec2 uv = UV;

	// Primary + secondary sine waves for a more organic ripple than a single axis
	float wave_x = sin(uv.y * frequency.y + TIME * speed.y + uv.x * frequency.x * 0.25 * phase_coupling.x);
	float wave_y = cos(uv.x * frequency.x + TIME * speed.x + uv.y * frequency.y * 0.25 * phase_coupling.y);

	float harmonic_x = sin((uv.x + uv.y) * frequency.x * 0.5 - TIME * speed.x * 0.7);
	float harmonic_y = cos((uv.y - uv.x) * frequency.y * 0.5 + TIME * speed.y * 0.8);

	vec2 effective_amplitude = amplitude * amplitude_scale_multiplier;

	vec2 offset = vec2(
		mix(wave_x, harmonic_x, secondary_wave_mix) * effective_amplitude.x,
		mix(wave_y, harmonic_y, secondary_wave_mix) * effective_amplitude.y
	);

	vec2 warped_uv = uv + offset;

	if (wrap_edges) {
		warped_uv = fract(warped_uv);
	} else if (warped_uv.x < 0.0 || warped_uv.x > 1.0 || warped_uv.y < 0.0 || warped_uv.y > 1.0) {
		COLOR = vec4(0.0);
	}

	vec4 tex_color = use_source_texture
		? texture(source_texture, warped_uv)
		: texture(TEXTURE, warped_uv);

	COLOR = tex_color * tint;
}