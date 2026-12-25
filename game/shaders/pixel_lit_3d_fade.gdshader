shader_type spatial;
render_mode blend_mix, depth_draw_always, cull_back;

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
uniform float building_opacity : hint_range(0.0, 1.0) = 1.0;

uniform vec3 shadow_tint : source_color = vec3(0.24, 0.30, 0.62);
uniform float shadow_floor : hint_range(0.0, 1.0) = 0.36;
uniform float rim_strength : hint_range(0.0, 1.0) = 0.14;
uniform float light_banding : hint_range(0.0, 1.0) = 0.24;

uniform float ground_ao_height : hint_range(0.0, 2.0) = 0.0;
uniform float ground_ao_strength : hint_range(0.0, 0.6) = 0.32;
uniform bool receive_cloud_shadows = true;

global uniform int pixel_debug_mode;
global uniform float cloud_shadow_strength;
global uniform float night_factor;

varying vec2 v_uv;
varying vec3 v_world_pos;

float cloud_veil(vec2 wp) {
	vec2 p = wp * 0.048 + vec2(TIME * 0.032, -TIME * 0.020);
	float c1 = sin(p.x * 1.1 + sin(p.y * 0.9)) * cos(p.y * 1.05 - cos(p.x * 0.8));
	float c2 = sin(p.x * 2.3 - p.y * 1.7 + 1.4) * 0.42;
	return smoothstep(0.22, 0.88, (c1 + c2) * 0.5 + 0.5);
}

void vertex() {
	v_uv = UV * uv_scale + uv_offset;
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec4 col = texture(albedo_tex, v_uv) * tint_color;
	if (col.a < alpha_scissor || building_opacity <= 0.005) {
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

	vec3 sky_bounce = mix(vec3(0.0092, 0.0132, 0.0305), vec3(0.0009, 0.0015, 0.0048), night_factor);
	vec3 em = sky_bounce * (0.42 + 0.58 * col.rgb);

	if (use_emissive_map) {
		float em_mult = mix(0.25, 1.25, night_factor);
		em += texture(emissive_tex, v_uv).rgb * emissive_energy * em_mult;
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
	ALPHA = building_opacity;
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
		float compressed_dir = direct / (1.0 + direct * 0.30);
		vec3 raw_light = LIGHT_COLOR * compressed_dir;
		vec3 cool_shadow = shadow_tint * shadow_floor * (LIGHT_IS_DIRECTIONAL ? (1.0 - direct) * 0.42 * (1.0 - night_factor * 0.82) : 0.0);
		vec3 contrib = raw_light * (LIGHT_IS_DIRECTIONAL ? 0.84 : 0.56) + cool_shadow;

		DIFFUSE_LIGHT += min(ALBEDO * contrib, vec3(0.86));

		float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.4);
		float rim = fresnel * smoothstep(0.25, 0.85, direct) * rim_strength;
		SPECULAR_LIGHT += LIGHT_COLOR * min(rim * (1.0 - ROUGHNESS * 0.72), 0.12);
	}
}
