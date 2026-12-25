shader_type spatial;
render_mode cull_disabled, depth_draw_opaque;

// HCMUE Tales — Sea of Stars Hybrid HD-Pixel Spatial Shader (Godot 4.7.2 Vulkan)
// Supports 4-channel hand-crafted pixel material packs with 0% mixel (filter_nearest).

uniform sampler2D albedo_tex : source_color, filter_nearest;
uniform sampler2D normal_tex : hint_normal, filter_nearest;
uniform sampler2D orm_tex : filter_nearest;
uniform sampler2D emissive_tex : source_color, filter_nearest;

uniform bool use_normal_map = true;
uniform bool use_orm_map = false;
uniform bool use_emissive_map = false;
uniform float normal_strength : hint_range(0.0, 2.0) = 1.0;
uniform float emissive_energy : hint_range(0.0, 6.0) = 2.0;
uniform float alpha_scissor : hint_range(0.0, 1.0) = 0.5;
uniform vec2 uv_scale = vec2(1.0, 1.0);
uniform vec2 uv_offset = vec2(0.0, 0.0);
uniform vec4 tint_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);

// Sea of Stars atmospheric shadow tint & warm rim light
uniform vec3 shadow_tint : source_color = vec3(0.28, 0.34, 0.54);
uniform float shadow_floor : hint_range(0.0, 1.0) = 0.32;
uniform float rim_strength : hint_range(0.0, 1.0) = 0.22;
uniform float light_banding : hint_range(0.0, 1.0) = 0.25; // subtle hybrid Sea of Stars feel

// Subtle pixel-snapped wind sway for palm fronds, foliage & vine curtains
uniform float wind_strength : hint_range(0.0, 0.25) = 0.0;
uniform float wind_speed : hint_range(0.0, 8.0) = 2.2;

// Debug view mode for AssetShowcase3D: 0=Final, 1=Albedo, 2=Normal, 3=Emissive
global uniform int pixel_debug_mode;

varying vec2 v_uv;

void vertex() {
	v_uv = UV * uv_scale + uv_offset;
	if (wind_strength > 0.0001) {
		float sway_mask = clamp(1.0 - UV.y, 0.0, 1.0);
		float phase = TIME * wind_speed + NODE_POSITION_WORLD.x * 0.7 + NODE_POSITION_WORLD.z * 0.5;
		// Quantize sway slightly to feel organic yet crisp on 640x360
		float offset = floor(sin(phase) * 3.0 + 0.5) / 3.0 * wind_strength * sway_mask;
		VERTEX.x += offset;
	}
}

void fragment() {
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
	float rough = 0.82;
	float spec = 0.18;
	if (use_orm_map) {
		vec3 orm = texture(orm_tex, v_uv).rgb;
		ao = mix(0.45, 1.0, orm.r);
		rough = orm.g;
		spec = mix(0.15, 0.85, orm.b);
	}

	vec3 em = vec3(0.0);
	if (use_emissive_map) {
		em = texture(emissive_tex, v_uv).rgb * emissive_energy;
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
		// Blend smooth diffuse with soft Sea of Stars step-banding
		float banded = floor(ndotl * 4.0 + 0.35) / 4.0;
		float lit_factor = mix(ndotl, banded, light_banding);
		float shadow_att = ATTENUATION;
		float direct = lit_factor * shadow_att;

		// Cool cobalt-violet shadow tint instead of flat muddy gray
		vec3 lit_contrib = mix(shadow_tint * shadow_floor, vec3(1.0), direct);
		DIFFUSE_LIGHT += ALBEDO * LIGHT_COLOR * lit_contrib * 0.85;

		// Warm sunlit rim highlight on silhouette edges
		float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
		float rim = fresnel * smoothstep(0.15, 0.75, ndotl * shadow_att) * rim_strength;
		SPECULAR_LIGHT += LIGHT_COLOR * rim * (1.0 - ROUGHNESS * 0.5);
	}
}
