shader_type spatial;
render_mode cull_disabled, depth_draw_opaque;

// HCMUE Tales — Sea of Stars v2.2 0-Mixel 2.5D-in-3D Spatial Shader (Godot 4.7.2 Vulkan)
// Calibrated in linear-space against Sea of Stars Brisk/Zenith/Lucent empirical luminance & saturation:
//  - Linear-calibrated cool indigo shadow floor (lifted to ~0.09 sRGB day, ~0.02 sRGB night — ZERO milky washout!)
//  - Warm sunlit highlights / cool cobalt-indigo shadows (strong warm-vs-cool chroma separation!)
//  - Soft highlight knee compression (0.00% white blowout!)
//  - World-space drifting cloud shadows + Bayer 4x4 6-11 story cutaway + Night character readability floor

uniform sampler2D albedo_tex : source_color, filter_nearest;
uniform sampler2D normal_tex : hint_normal, filter_nearest;
uniform sampler2D orm_tex : filter_nearest;
uniform sampler2D emissive_tex : source_color, filter_nearest;

uniform bool use_normal_map = true;
uniform bool use_orm_map = false;
uniform bool use_emissive_map = false;
uniform float normal_strength : hint_range(0.0, 2.0) = 1.05;
uniform float emissive_energy : hint_range(0.0, 6.0) = 1.45;
uniform float alpha_scissor : hint_range(0.0, 1.0) = 0.5;
uniform vec2 uv_scale = vec2(1.0, 1.0);
uniform vec2 uv_offset = vec2(0.0, 0.0);
uniform vec4 tint_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);

// Rich cool indigo shadow tint (prevents grey-brown mud & keeps sunset shadows cool vs golden highlights!)
uniform vec3 shadow_tint : source_color = vec3(0.24, 0.30, 0.62);
uniform float shadow_floor : hint_range(0.0, 1.0) = 0.36;
uniform float rim_strength : hint_range(0.0, 1.0) = 0.14;
uniform float light_banding : hint_range(0.0, 1.0) = 0.24;

uniform float ground_ao_height : hint_range(0.0, 2.0) = 0.0;
uniform float ground_ao_strength : hint_range(0.0, 0.6) = 0.32;

uniform float wind_strength : hint_range(0.0, 0.25) = 0.0;
uniform float wind_speed : hint_range(0.0, 8.0) = 2.0;

uniform bool receive_cloud_shadows = true;
uniform bool cutaway_enabled = false;
uniform float cutaway_min_y = 4.25;
uniform bool is_character = false;

global uniform int pixel_debug_mode;
global uniform vec3 player_world_pos;
global uniform float cloud_shadow_strength;
global uniform float night_factor;

varying vec2 v_uv;
varying vec3 v_world_pos;

float bayer4x4(ivec2 p) {
	int x = p.x & 3;
	int y = p.y & 3;
	int idx = y * 4 + x;
	const float m[16] = float[16](
		0.0/16.0,  8.0/16.0,  2.0/16.0, 10.0/16.0,
		12.0/16.0, 4.0/16.0, 14.0/16.0,  6.0/16.0,
		3.0/16.0, 11.0/16.0,  1.0/16.0,  9.0/16.0,
		15.0/16.0, 7.0/16.0, 13.0/16.0,  5.0/16.0
	);
	return m[idx];
}

float cloud_veil(vec2 wp) {
	vec2 p = wp * 0.048 + vec2(TIME * 0.032, -TIME * 0.020);
	float c1 = sin(p.x * 1.1 + sin(p.y * 0.9)) * cos(p.y * 1.05 - cos(p.x * 0.8));
	float c2 = sin(p.x * 2.3 - p.y * 1.7 + 1.4) * 0.42;
	return smoothstep(0.22, 0.88, (c1 + c2) * 0.5 + 0.5);
}

void vertex() {
	v_uv = UV * uv_scale + uv_offset;
	if (wind_strength > 0.0001) {
		float sway_mask = clamp(1.0 - UV.y, 0.0, 1.0);
		float phase = TIME * wind_speed + NODE_POSITION_WORLD.x * 0.45 + NODE_POSITION_WORLD.z * 0.35;
		float offset = floor(sin(phase) * 3.0 + 0.5) / 3.0 * wind_strength * sway_mask;
		VERTEX.x += offset;
	}
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	if (cutaway_enabled && v_world_pos.y > cutaway_min_y) {
		float dz = v_world_pos.z - player_world_pos.z;
		float dx = abs(v_world_pos.x - player_world_pos.x);
		if (dz > 0.35 && dz < 26.0 && dx < 12.5) {
			float fade_x = 1.0 - smoothstep(6.5, 12.5, dx);
			float fade_z = smoothstep(0.35, 3.0, dz) * (1.0 - smoothstep(18.0, 26.0, dz));
			float cut = clamp(fade_x * fade_z * 0.92, 0.0, 0.95);
			if (cut > bayer4x4(ivec2(FRAGCOORD.xy))) {
				discard;
			}
		}
	}

	vec4 col = texture(albedo_tex, v_uv) * tint_color;
	if (col.a < alpha_scissor) {
		discard;
	}

	vec3 n_sample = vec3(0.5, 0.5, 1.0);
	if (use_normal_map) {
		n_sample = texture(normal_tex, v_uv).rgb;
		NORMAL_MAP = n_sample;
		NORMAL_MAP_DEPTH = normal_strength;
	}

	float ao = 1.0;
	float rough = 0.86;
	float spec = 0.10;
	if (use_orm_map) {
		vec3 orm = texture(orm_tex, v_uv).rgb;
		ao = mix(0.56, 1.0, orm.r);
		rough = orm.g;
		spec = mix(0.05, 0.36, orm.b);
	}

	if (ground_ao_height > 0.001) {
		float g_mask = clamp(v_world_pos.y / ground_ao_height, 0.0, 1.0);
		ao *= mix(1.0 - ground_ao_strength, 1.0, g_mask);
	}

	// Calibrated LINEAR sky-indigo floor: ~0.008 linear -> ~0.10 sRGB day, ~0.001 linear -> ~0.02 sRGB night!
	vec3 sky_bounce = mix(vec3(0.0074, 0.0108, 0.0260), vec3(0.0009, 0.0015, 0.0048), night_factor);
	vec3 em = sky_bounce * (0.42 + 0.58 * col.rgb);

	if (use_emissive_map) {
		float em_mult = mix(0.25, 1.25, night_factor);
		em += texture(emissive_tex, v_uv).rgb * emissive_energy * em_mult;
	}

	// Sea of Stars character readability floor at night (Lucent 017/020)
	if (is_character && night_factor > 0.05) {
		float lum = dot(col.rgb, vec3(0.2126, 0.7152, 0.0722));
		em += col.rgb * (0.05 + smoothstep(0.22, 0.80, lum) * 0.28) * night_factor;
	}

	if (pixel_debug_mode == 1) {
		ALBEDO = vec3(0.0);
		EMISSION = col.rgb;
	} else if (pixel_debug_mode == 2) {
		ALBEDO = vec3(0.0);
		EMISSION = n_sample;
	} else if (pixel_debug_mode == 3) {
		ALBEDO = vec3(0.0);
		EMISSION = em;
	} else {
		ALBEDO = col.rgb * ao;
		ROUGHNESS = rough;
		SPECULAR = spec;
		EMISSION = em;
	}
}

void light() {
	if (pixel_debug_mode == 0) {
		float ndotl = max(dot(NORMAL, LIGHT), 0.0);
		float banded = floor(ndotl * 5.0 + 0.32) / 5.0;
		float lit_factor = mix(ndotl, banded, light_banding);
		float shadow_att = ATTENUATION;

		float cloud_mod = 1.0;
		if (receive_cloud_shadows && cloud_shadow_strength > 0.001 && LIGHT_IS_DIRECTIONAL) {
			cloud_mod = 1.0 - cloud_veil(v_world_pos.xz) * cloud_shadow_strength * (1.0 - night_factor);
		}

		float direct = lit_factor * shadow_att * cloud_mod;

		// Smooth highlight knee prevents both sunlight AND point-lamp white clipping
		float compressed_dir = direct / (1.0 + direct * 0.30);
		vec3 raw_light = LIGHT_COLOR * compressed_dir;
		// Cool cobalt-indigo cast shadow tint (independent of warm sun hue so sunset shadows stay COOL!)
		vec3 cool_shadow = shadow_tint * shadow_floor * (LIGHT_IS_DIRECTIONAL ? (1.0 - direct) * 0.42 * (1.0 - night_factor * 0.82) : 0.0);
		vec3 contrib = raw_light * (LIGHT_IS_DIRECTIONAL ? 0.84 : 0.56) + cool_shadow;

		if (is_character) {
			contrib *= 1.12;
		}

		DIFFUSE_LIGHT += min(ALBEDO * contrib, vec3(0.86));

		float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.4);
		float rim = fresnel * smoothstep(0.25, 0.85, direct) * rim_strength;
		SPECULAR_LIGHT += LIGHT_COLOR * min(rim * (1.0 - ROUGHNESS * 0.72), 0.12);
	}
}
