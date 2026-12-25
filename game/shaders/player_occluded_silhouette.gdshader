shader_type spatial;
render_mode unshaded, depth_test_disabled, depth_draw_never, cull_disabled;

// HCMUE Tales v2.4 — Clean Behind-Wall Pixel Silhouette Overlay
// Draws a subtle, pixel-crisp luminous silhouette ONLY where the player sprite is
// occluded behind a Floor-0 wall, awning, or tree trunk (Vulkan Reverse-Z depth check).
// Zero effect when the player is directly visible!

uniform sampler2D albedo_tex : source_color, filter_nearest;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
uniform vec2 uv_scale = vec2(0.25, 0.25);
uniform vec2 uv_offset = vec2(0.0, 0.0);
uniform vec3 silhouette_tint : source_color = vec3(0.55, 0.84, 1.0);
uniform float silhouette_alpha : hint_range(0.0, 1.0) = 0.72;

varying vec2 v_uv;

void vertex() {
	v_uv = UV * uv_scale + uv_offset;
}

void fragment() {
	vec4 col = texture(albedo_tex, v_uv);
	if (col.a < 0.5) {
		discard;
	}
	// Godot 4.3+ Vulkan Forward+ uses Reverse-Z: closer surfaces have LARGER depth values!
	// If scene_depth is meaningfully greater than FRAGCOORD.z, an opaque wall/tree is in front.
	float scene_depth = texture(depth_tex, SCREEN_UV).r;
	if (scene_depth <= FRAGCOORD.z + 0.00025) {
		discard;
	}
	// Crisp 1px hand-pixeled dark-teal outline around the silhouette so it blends with Sea of Stars art!
	vec2 texel = vec2(1.0) / vec2(textureSize(albedo_tex, 0));
	float a_l = texture(albedo_tex, v_uv + vec2(-texel.x, 0.0)).a;
	float a_r = texture(albedo_tex, v_uv + vec2(texel.x, 0.0)).a;
	float a_u = texture(albedo_tex, v_uv + vec2(0.0, -texel.y)).a;
	float a_d = texture(albedo_tex, v_uv + vec2(0.0, texel.y)).a;
	bool is_outline = (a_l < 0.5 || a_r < 0.5 || a_u < 0.5 || a_d < 0.5);
	float lum = dot(col.rgb, vec3(0.299, 0.587, 0.114));
	vec3 fill_col = mix(silhouette_tint * 0.58, silhouette_tint * 1.10, smoothstep(0.12, 0.75, lum));
	ALBEDO = is_outline ? vec3(0.12, 0.28, 0.48) : fill_col;
	ALPHA = is_outline ? 0.88 : silhouette_alpha;
}
