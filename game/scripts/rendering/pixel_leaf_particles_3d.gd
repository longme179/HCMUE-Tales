extends GPUParticles3D
class_name PixelLeafParticles3D

const LEAF_TEX_PATH := "res://assets/sprites/vfx/vfx_leaf_particle_albedo.png"


static func spawn(
	parent: Node3D,
	center_pos: Vector3,
	box_extents: Vector3 = Vector3(5.0, 0.7, 3.8),
	leaf_amount: int = 18
) -> PixelLeafParticles3D:
	var p := PixelLeafParticles3D.new()
	p.position = center_pos
	p.amount = leaf_amount
	p.lifetime = 8.5
	p.preprocess = 5.0
	p.randomness = 0.35
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.visibility_aabb = AABB(
		Vector3(-box_extents.x - 4.0, -7.5, -box_extents.z - 4.0),
		Vector3((box_extents.x + 4.0) * 2.0, 10.5, (box_extents.z + 4.0) * 2.0)
	)

	var proc := ParticleProcessMaterial.new()
	proc.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	proc.emission_box_extents = box_extents
	proc.direction = Vector3(0.45, -1.0, 0.20)
	proc.spread = 32.0
	proc.initial_velocity_min = 0.25
	proc.initial_velocity_max = 0.65
	proc.gravity = Vector3(0.18, -0.52, 0.08)
	proc.damping_min = 0.25
	proc.damping_max = 0.55
	proc.angular_velocity_min = -45.0
	proc.angular_velocity_max = 45.0
	proc.angle_min = -180.0
	proc.angle_max = 180.0
	proc.scale_min = 0.85
	proc.scale_max = 1.15
	proc.turbulence_enabled = true
	proc.turbulence_noise_strength = 0.65
	proc.turbulence_noise_scale = 2.4
	proc.turbulence_noise_speed_random = 0.4
	proc.anim_offset_min = 0.0
	proc.anim_offset_max = 1.0
	proc.anim_speed_min = 0.0
	proc.anim_speed_max = 0.0
	p.process_material = proc

	var quad := QuadMesh.new()
	quad.size = Vector2(0.24, 0.24)
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = PixelMaterialFactory.load_tex_nearest(LEAF_TEX_PATH)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	mat.alpha_scissor_threshold = 0.5
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mat.particles_anim_h_frames = 4
	mat.particles_anim_v_frames = 1
	mat.particles_anim_loop = false
	mat.roughness = 0.90
	quad.material = mat
	p.draw_pass_1 = quad

	parent.add_child(p)
	return p
