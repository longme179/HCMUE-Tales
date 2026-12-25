shader_type canvas_item;

// HCMUE Tales — Pixel-Perfect Blit + Sub-Pixel Camera Smoothing + Sea of Stars Subtle Bloom & God-Rays
// Renders the 642x362 SubViewport onto the screen cleanly with ZERO mixel shimmering!

uniform vec2 viewport_size = vec2(642.0, 362.0);
uniform vec2 subpixel_offset = vec2(0.0, 0.0); // In [0..1) source pixels
uniform float bloom_strength : hint_range(0.0, 1.5) = 0.30;
uniform float bloom_threshold : hint_range(0.5, 1.2) = 0.86;
uniform vec3 grade_tint : source_color = vec3(1.0, 0.99, 0.97);
uniform float grade_saturation : hint_range(0.5, 1.5) = 1.06;
uniform float godray_strength : hint_range(0.0, 0.4) = 0.08;
uniform vec3 godray_color : source_color = vec3(1.0, 0.86, 0.55);

void fragment() {
	// Map visible 640x360 region inside 642x362 padded SubViewport + sub-pixel camera offset
	vec2 target_px = UV * vec2(640.0, 360.0) + vec2(1.0, 1.0) + subpixel_offset;
	vec2 base_uv = clamp(floor(target_px) + vec2(0.5), vec2(0.5), viewport_size - vec2(0.5)) / viewport_size;
	vec3 base_col = texture(TEXTURE, base_uv).rgb;

	// Delicate Sea of Stars bloom (only hits emissive / sunlit glint pixels > threshold)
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
		bloom = (bloom / 8.0) * bloom_strength * 2.2;
	}

	// Subtle diagonal Saigon sunbeams (god-rays) snapped gently to pixel feel
	vec3 rays = vec3(0.0);
	if (godray_strength > 0.001) {
		vec2 puv = floor(UV * vec2(320.0, 180.0)) / vec2(320.0, 180.0);
		float beam = sin((puv.x * 1.6 + puv.y * 0.9) * 14.0 + TIME * 0.25) * 0.5 + 0.5;
		beam = pow(beam, 3.0) * (1.0 - puv.y * 0.85) * smoothstep(0.0, 0.6, puv.x);
		rays = godray_color * beam * godray_strength;
	}

	vec3 final_col = (base_col + bloom + rays) * grade_tint;

	// Gentle vibrancy boost (Sea of Stars rich palette)
	float luma = dot(final_col, vec3(0.299, 0.587, 0.114));
	final_col = mix(vec3(luma), final_col, grade_saturation);

	COLOR = vec4(clamp(final_col, 0.0, 1.0), 1.0);
}
