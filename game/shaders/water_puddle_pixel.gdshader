shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled;

// HCMUE Tales — Sea of Stars Pixel-Snapped Water Puddle & Glossy Marble Reflection Shader
// Used for Saigon rainwater puddles in the open-air parking lot and glossy Sảnh A marble tiles.

uniform vec4 shallow_color : source_color = vec4(0.24, 0.42, 0.58, 0.82);
uniform vec4 sky_reflect_color : source_color = vec4(0.66, 0.82, 0.96, 1.0);
uniform vec4 sun_glint_color : source_color = vec4(1.0, 0.95, 0.76, 1.0);
uniform float pixel_density : hint_range(8.0, 128.0) = 32.0;
uniform float ripple_speed : hint_range(0.1, 4.0) = 1.1;
uniform float puddle_edge_softness : hint_range(0.05, 0.5) = 0.14;
uniform bool is_puddle_shape = true;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

void fragment() {
	// Snap UV strictly to pixel grid — 0% mixel ripples!
	vec2 puv = floor(UV * pixel_density) / pixel_density;
	vec2 centered = (puv - vec2(0.5)) * 2.0;

	if (is_puddle_shape) {
		// Organic pixel-snapped puddle silhouette
		float ang = atan(centered.y, centered.x);
		float wobble = 0.76 + 0.14 * sin(ang * 3.0 + 0.8) + 0.08 * cos(ang * 5.0 - 0.4);
		float dist = length(centered);
		if (dist > wobble) {
			discard;
		}
	}

	// Pixelated horizontal wave shimmer (classic 16-bit Sea of Stars water bands)
	float wave1 = sin(puv.y * 28.0 + TIME * ripple_speed * 2.2 + sin(puv.x * 14.0) * 1.5);
	float wave2 = cos(puv.x * 22.0 - TIME * ripple_speed * 1.6);
	float shimmer = step(0.55, (wave1 + wave2) * 0.5);
	float sparkle = step(0.92, hash21(floor(puv * pixel_density) + floor(TIME * 2.5)));

	// Subtle Fresnel-like sky blend
	float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.0);
	vec3 col = mix(shallow_color.rgb, sky_reflect_color.rgb, clamp(0.35 + fresnel * 0.45 + shimmer * 0.18, 0.0, 1.0));
	col = mix(col, sun_glint_color.rgb, sparkle * 0.75);

	ALBEDO = col;
	ROUGHNESS = 0.12;
	SPECULAR = 0.85;
	ALPHA = shallow_color.a;
	EMISSION = sun_glint_color.rgb * sparkle * 0.45;
}
