shader_type canvas_item;

// HCMUE Tales v2.3 — Clean Pixel-Perfect Blit + Sub-Pixel Camera Smoothing (ZERO Scanlines!)
// Renders exact central 640x360 pixels from the 642x362 padded SubViewport.
// Removed the old quantized sin() diagonal stripe pass that caused visible scanline artifacts!

uniform vec2 viewport_size = vec2(642.0, 362.0);
uniform vec2 subpixel_offset = vec2(0.0, 0.0); // In [-1..1] source pixels
uniform float bloom_strength : hint_range(0.0, 1.5) = 0.24;
uniform float bloom_threshold : hint_range(0.5, 1.2) = 0.88;
uniform vec3 grade_tint : source_color = vec3(1.0, 0.99, 0.97);
uniform float grade_saturation : hint_range(0.5, 1.5) = 1.05;
uniform float godray_strength : hint_range(0.0, 0.4) = 0.05;
uniform vec3 godray_color : source_color = vec3(1.0, 0.86, 0.55);

void fragment() {
	// Exact pixel-centered sampling from 642x362 SubViewport + sub-pixel camera remainder
	vec2 target_px = UV * vec2(640.0, 360.0) + vec2(1.0, 1.0) + subpixel_offset;
	vec2 base_uv = clamp(floor(target_px) + vec2(0.5), vec2(0.5), viewport_size - vec2(0.5)) / viewport_size;
	vec3 base_col = texture(TEXTURE, base_uv).rgb;

	// Surgical emissive-only bloom (only bright lamp cores > threshold)
	vec3 bloom = vec3(0.0);
	if (bloom_strength > 0.001) {
		const vec2 offs[8] = vec2[](
			vec2(1.0, 0.0), vec2(-1.0, 0.0), vec2(0.0, 1.0), vec2(0.0, -1.0),
			vec2(2.0, 1.0), vec2(-2.0, 1.0), vec2(2.0, -1.0), vec2(-2.0, -1.0)
		);
		for (int i = 0; i < 8; i++) {
			vec2 suv = clamp(floor(target_px + offs[i] * 1.5) + vec2(0.5), vec2(0.5), viewport_size - vec2(0.5)) / viewport_size;
			vec3 s = texture(TEXTURE, suv).rgb;
			float lum = dot(s, vec3(0.299, 0.587, 0.114));
			bloom += s * max(lum - bloom_threshold, 0.0);
		}
		bloom = (bloom / 8.0) * bloom_strength * 2.0;
	}

	// Smooth, subtle corner warm sunlit atmosphere (ZERO repeating stripes / ZERO scanlines!)
	vec3 sun_glow = vec3(0.0);
	if (godray_strength > 0.001) {
		float d = length((UV - vec2(0.88, 0.08)) * vec2(1.2, 1.6));
		float soft_wash = pow(clamp(1.0 - d * 0.72, 0.0, 1.0), 2.4);
		sun_glow = godray_color * soft_wash * godray_strength * 0.55;
	}

	vec3 final_col = (base_col + bloom + sun_glow) * grade_tint;

	float luma = dot(final_col, vec3(0.299, 0.587, 0.114));
	final_col = mix(vec3(luma), final_col, grade_saturation);

	COLOR = vec4(clamp(final_col, 0.0, 1.0), 1.0);
}
