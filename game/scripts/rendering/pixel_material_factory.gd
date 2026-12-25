extends RefCounted
class_name PixelMaterialFactory
## Loads 4-channel hand-crafted pixel material packs (albedo, normal, orm, emissive)
## onto our custom Sea of Stars pixel_lit_3d.gdshader with strict 0-mixel NEAREST filtering.

const PIXEL_SHADER_PATH := "res://shaders/pixel_lit_3d.gdshader"
const PUDDLE_SHADER_PATH := "res://shaders/water_puddle_pixel.gdshader"
const SQRT2 := 1.41421356

static var _pixel_shader: Shader
static var _puddle_shader: Shader


static func get_pixel_shader() -> Shader:
	if _pixel_shader == null:
		_pixel_shader = load(PIXEL_SHADER_PATH) as Shader
	return _pixel_shader


static func get_puddle_shader() -> Shader:
	if _puddle_shader == null:
		_puddle_shader = load(PUDDLE_SHADER_PATH) as Shader
	return _puddle_shader


static func load_tex_nearest(path: String) -> Texture2D:
	if not ResourceLoader.exists(path):
		return null
	return load(path) as Texture2D


static func make_material(base_path: String, uv_scale: Vector2 = Vector2.ONE, wind_strength: float = 0.0, emissive_energy: float = 2.0) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = get_pixel_shader()
	var albedo := load_tex_nearest(base_path + "_albedo.png")
	var normal := load_tex_nearest(base_path + "_normal.png")
	var orm := load_tex_nearest(base_path + "_orm.png")
	var emissive := load_tex_nearest(base_path + "_emissive.png")

	if albedo:
		mat.set_shader_parameter("albedo_tex", albedo)
	mat.set_shader_parameter("use_normal_map", normal != null)
	if normal:
		mat.set_shader_parameter("normal_tex", normal)
	mat.set_shader_parameter("use_orm_map", orm != null)
	if orm:
		mat.set_shader_parameter("orm_tex", orm)
	mat.set_shader_parameter("use_emissive_map", emissive != null)
	if emissive:
		mat.set_shader_parameter("emissive_tex", emissive)
	mat.set_shader_parameter("emissive_energy", emissive_energy)
	mat.set_shader_parameter("uv_scale", uv_scale)
	mat.set_shader_parameter("wind_strength", wind_strength)
	return mat


static func make_ground_patch(parent: Node3D, pos: Vector3, size_xz: Vector2, tile_base_path: String, tile_world_size: float = 2.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = size_xz
	mi.mesh = plane
	mi.position = pos
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var uv_s := Vector2(size_xz.x / tile_world_size, size_xz.y / tile_world_size)
	mi.material_override = make_material(tile_base_path, uv_s)
	parent.add_child(mi)
	return mi


static func make_puddle(parent: Node3D, pos: Vector3, size_xz: Vector2, is_puddle: bool = true) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = size_xz
	mi.mesh = plane
	mi.position = pos + Vector3(0.0, 0.02, 0.0)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := ShaderMaterial.new()
	mat.shader = get_puddle_shader()
	mat.set_shader_parameter("is_puddle_shape", is_puddle)
	mat.set_shader_parameter("pixel_density", maxf(16.0, size_xz.x * 16.0))
	mi.material_override = mat
	parent.add_child(mi)
	return mi


static func make_upright_prop(parent: Node3D, pos: Vector3, prop_base_path: String, px_w: float, px_h: float, wind: float = 0.0, cast_shadows: bool = true) -> MeshInstance3D:
	# 16px = 1.0 world unit; upright quad height compensated by SQRT2 so 45-deg ortho projection is 1:1!
	var w_world := px_w / 16.0
	var h_world := (px_h / 16.0) * SQRT2
	var mi := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(w_world, h_world)
	mi.mesh = quad
	mi.position = pos + Vector3(0.0, h_world * 0.5, 0.0)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_shadows else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.material_override = make_material(prop_base_path, Vector2.ONE, wind)
	parent.add_child(mi)
	return mi


static func make_building_block(parent: Node3D, pos_center_base: Vector3, size_xyz: Vector3, front_tex: String, roof_tex: String, front_uv: Vector2, roof_uv: Vector2, add_collider: bool = true) -> Node3D:
	var root := StaticBody3D.new() if add_collider else Node3D.new()
	root.position = pos_center_base
	parent.add_child(root)

	# Front wall (+Z facing camera)
	var front := MeshInstance3D.new()
	var qf := QuadMesh.new()
	qf.size = Vector2(size_xyz.x, size_xyz.y)
	front.mesh = qf
	front.position = Vector3(0.0, size_xyz.y * 0.5, size_xyz.z * 0.5)
	front.material_override = make_material(front_tex, front_uv)
	root.add_child(front)

	# Back wall (-Z, casts clean shadow)
	var back := MeshInstance3D.new()
	back.mesh = qf
	back.position = Vector3(0.0, size_xyz.y * 0.5, -size_xyz.z * 0.5)
	back.rotation_degrees = Vector3(0.0, 180.0, 0.0)
	back.material_override = make_material(front_tex, front_uv)
	root.add_child(back)

	# Left & Right side walls
	var qs := QuadMesh.new()
	qs.size = Vector2(size_xyz.z, size_xyz.y)
	var side_mat := make_material(front_tex, Vector2(maxf(1.0, front_uv.x * (size_xyz.z / maxf(1.0, size_xyz.x))), front_uv.y))
	for side_dir in [-1.0, 1.0]:
		var sw := MeshInstance3D.new()
		sw.mesh = qs
		sw.position = Vector3(side_dir * size_xyz.x * 0.5, size_xyz.y * 0.5, 0.0)
		sw.rotation_degrees = Vector3(0.0, 90.0 * side_dir, 0.0)
		sw.material_override = side_mat
		root.add_child(sw)

	# Top Roof (+Y)
	var roof := MeshInstance3D.new()
	var pr := PlaneMesh.new()
	pr.size = Vector2(size_xyz.x, size_xyz.z)
	roof.mesh = pr
	roof.position = Vector3(0.0, size_xyz.y, 0.0)
	roof.material_override = make_material(roof_tex, roof_uv)
	root.add_child(roof)

	if add_collider and root is StaticBody3D:
		var cs := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = size_xyz
		cs.shape = box
		cs.position = Vector3(0.0, size_xyz.y * 0.5, 0.0)
		root.add_child(cs)
	return root
