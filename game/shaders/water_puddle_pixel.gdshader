shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled;

// HCMUE Tales — Sea of Stars v2.1 Pixel-Snapped Rainwater Puddle Shader
// Renders a crisp dark wet-asphalt rim ring + sky-blue/golden reflection gradient + animated pixel ripples!

uniform bool is_puddle_shape = true;
uniform float pixel_density = 48.0;
uniform vec3 sky_day_col : source_color = vec3(0.46, 0.72, 0.88);
uniform vec3 sky_night_col : source_color = vec3(0.14, 0.22, 0.44);
uniform vec3 wet_rim_col : source_color = vec3(0.24, 0.26, 0.34);

global uniform float night_factor;

void fragment() {
	vec2 q = floor(UV * pixel_density) / pixel_density;
	vec2 p = (q - 0.5) * 2.0;

	// Organic scalloped puddle contour (pixel-snapped, zero smooth blur!)
	float ang = atan(p.y, p.x);
	float wobble = 0.14 * sin(ang * 3.0 + 0.6) + 0.09 * cos(ang * 5.0 - 0.8);
	float r = length(p) + wobble;

	if (is_puddle_shape && r > 0.92) {
		discard;
	}

	// Dark wet-asphalt outer rim (r in 0.74..0.92) grounds puddle naturally into road!
	if (is_puddle_shape && r > 0.74) {
		ALBEDO = wet_rim_col * mix(1.0, 0.45, night_factor);
		ROUGHNESS = 0.25;
		SPECULAR = 0.6;
		ALPHA = 0.78;
	} else {
		// Sky & foliage reflection gradient inside water + crisp Sea of Stars cyan-white ripple lines!
		float wave = sin(q.y * 28.0 + TIME * 2.4 + sin(q.x * 16.0)) * 0.5 + 0.5;
		float glint = step(0.84, wave) * step(0.55, sin(q.x * 22.0 - TIME * 1.6) * 0.5 + 0.5);
		vec3 sky_col = mix(sky_day_col, sky_night_col, night_factor);
		vec3 water_col = mix(sky_col * 0.72, sky_col * 1.08, clamp(1.0 - q.y * 0.85, 0.0, 1.0));
		water_col += vec3(0.22, 0.28, 0.32) * glint * mix(1.0, 0.4, night_factor);
		ALBEDO = water_col;
		ROUGHNESS = 0.10;
		SPECULAR = 0.85;
		ALPHA = 0.88;
	}
}
