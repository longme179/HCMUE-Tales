extends RefCounted
class_name PixelMaterialFactory
## Sea of Stars v2.0 0-Mixel 1:1 Metric Material & Geometry Factory
## Enforces exact 1.0000:1.0000 screen-pixel texel ratio on EVERY surface:
##   - Horizontal surfaces (X x Z): U = 38.400 texel/m, V = 27.1529 texel/m
##   - Vertical front/back surfaces & upright sprites (X x Y): U = 38.400 texel/m, V = 27.1529 texel/m
##   - Zero world distortion: 1.0 Godot unit = 1.0 real-world meter on X, Y, Z!

const PIXEL_SHADER_PATH := "res://shaders/pixel_lit_3d.gdshader"
const PUDDLE_SHADER_PATH := "res://shaders/water_puddle_pixel.gdshader"
const SQRT2 := 1.41421356237
const PX_PER_M_X := 38.4
const PX_PER_M_YZ := 27.15290039756 # 38.4 / SQRT2

static var _pixel_shader: Shader
static var _puddle_shader: Shader
static var _tex_cache: Dictionary = {}


static func get_pixel_shader() -> Shader:
	if _pixel_shader == null:
		_pixel_shader = load(PIXEL_SHADER_PATH) as Shader
	return _pixel_shader


static func get_puddle_shader() -> Shader:
	if _puddle_shader == null:
		_puddle_shader = load(PUDDLE_SHADER_PATH) as Shader
	return _puddle_shader


static func load_tex_nearest(path: String) -> Texture2D:
	if _tex_cache.has(path):
		return _tex_cache[path] as Texture2D
	if not ResourceLoader.exists(path):
		return null
	var t := load(path) as Texture2D
	_tex_cache[path] = t
	return t


static func get_albedo_size(base_path: String) -> Vector2:
	var t := load_tex_nearest(base_path + "_albedo.png")
	if t:
		return Vector2(t.get_width(), t.get_height())
	return Vector2(64.0, 64.0)


static func make_material(
	base_path: String,
	uv_scale: Vector2 = Vector2.ONE,
	wind_strength: float = 0.0,
	emissive_energy: float = 1.8,
	cutaway: bool = false,
	cutaway_min_y: float = 4.25,
	is_character: bool = false,
	ground_ao_h: float = 0.0,
	tint: Color = Color.WHITE
) -> ShaderMaterial:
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
	mat.set_shader_parameter("cutaway_enabled", cutaway)
	mat.set_shader_parameter("cutaway_min_y", cutaway_min_y)
	mat.set_shader_parameter("is_character", is_character)
	mat.set_shader_parameter("ground_ao_height", ground_ao_h)
	mat.set_shader_parameter("tint_color", tint)
	return mat


## Exact 0-Mixel Horizontal Ground / Flat Surface (1.000:1.000 screen pixels!)
static func make_ground_patch_metric(
	parent: Node3D,
	center_pos: Vector3,
	size_xz: Vector2,
	tile_base_path: String,
	tint: Color = Color.WHITE,
	cast_shadow: bool = false
) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = size_xz
	mi.mesh = plane
	mi.position = center_pos
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var tex_sz := get_albedo_size(tile_base_path)
	var uv_s := Vector2(
		(size_xz.x * PX_PER_M_X) / tex_sz.x,
		(size_xz.y * PX_PER_M_YZ) / tex_sz.y
	)
	mi.material_override = make_material(tile_base_path, uv_s, 0.0, 1.8, false, 4.25, false, 0.0, tint)
	parent.add_child(mi)
	return mi


## Exact 0-Mixel Vertical Front/Back Wall Quad facing +Z (or rotated 180 deg)
static func make_wall_quad_metric(
	parent: Node3D,
	center_base_pos: Vector3,
	width_m: float,
	height_m: float,
	tex_base_path: String,
	cutaway: bool = false,
	cutaway_min_y: float = 4.25,
	ground_ao_h: float = 0.45,
	tint: Color = Color.WHITE,
	cast_shadow: bool = true,
	exact_fit_uv: bool = false
) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(width_m, height_m)
	mi.mesh = q
	mi.position = center_base_pos + Vector3(0.0, height_m * 0.5, 0.0)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var uv_s := Vector2.ONE
	if not exact_fit_uv:
		var tex_sz := get_albedo_size(tex_base_path)
		uv_s = Vector2(
			(width_m * PX_PER_M_X) / tex_sz.x,
			(height_m * PX_PER_M_YZ) / tex_sz.y
		)
	mi.material_override = make_material(tex_base_path, uv_s, 0.0, 1.8, cutaway, cutaway_min_y, false, ground_ao_h, tint)
	parent.add_child(mi)
	return mi


## Exact 0-Mixel Upright Sprite Prop in 1:1 Metric Space (px_w -> X, px_h -> Y with exact 1:1 screen pixels!)
static func make_upright_sprite_metric(
	parent: Node3D,
	base_pos: Vector3,
	prop_base_path: String,
	wind: float = 0.0,
	cast_shadows: bool = true,
	is_character: bool = false,
	emissive_energy: float = 2.0,
	cutaway: bool = false
) -> MeshInstance3D:
	var tex_sz := get_albedo_size(prop_base_path)
	var w_m := tex_sz.x / PX_PER_M_X
	var h_m := tex_sz.y / PX_PER_M_YZ
	var mi := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(w_m, h_m)
	mi.mesh = quad
	mi.position = base_pos + Vector3(0.0, h_m * 0.5, 0.0)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_shadows else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.material_override = make_material(prop_base_path, Vector2.ONE, wind, emissive_energy, cutaway, 4.25, is_character, 0.0, Color.WHITE)
	parent.add_child(mi)
	return mi


## Exact 0-Mixel 3D Architectural Block (front, back, sides, roof with independent exact metric UVs + optional collider & cutaway!)
static func make_box_metric(
	parent: Node3D,
	center_base_pos: Vector3,
	size_xyz: Vector3,
	front_tex: String,
	roof_tex: String,
	add_collider: bool = true,
	cutaway: bool = false,
	cutaway_min_y: float = 4.25,
	front_tint: Color = Color.WHITE,
	roof_tint: Color = Color.WHITE,
	ground_ao_h: float = 0.45
) -> Node3D:
	var root: Node3D = StaticBody3D.new() if add_collider else Node3D.new()
	root.position = center_base_pos
	parent.add_child(root)

	# Front wall (+Z)
	make_wall_quad_metric(root, Vector3(0.0, 0.0, size_xyz.z * 0.5), size_xyz.x, size_xyz.y, front_tex, cutaway, cutaway_min_y, ground_ao_h, front_tint, true)

	# Back wall (-Z)
	var back := make_wall_quad_metric(root, Vector3(0.0, 0.0, -size_xyz.z * 0.5), size_xyz.x, size_xyz.y, front_tex, cutaway, cutaway_min_y, ground_ao_h, front_tint, true)
	back.rotation_degrees = Vector3(0.0, 180.0, 0.0)

	# Side walls (+X, -X)
	var ftex_sz := get_albedo_size(front_tex)
	var side_uv := Vector2((size_xyz.z * PX_PER_M_X) / ftex_sz.x, (size_xyz.y * PX_PER_M_YZ) / ftex_sz.y)
	var side_mat := make_material(front_tex, side_uv, 0.0, 1.8, cutaway, cutaway_min_y, false, ground_ao_h, front_tint)
	var qs := QuadMesh.new()
	qs.size = Vector2(size_xyz.z, size_xyz.y)
	for sdir in [-1.0, 1.0]:
		var sw := MeshInstance3D.new()
		sw.mesh = qs
		sw.position = Vector3(sdir * size_xyz.x * 0.5, size_xyz.y * 0.5, 0.0)
		sw.rotation_degrees = Vector3(0.0, 90.0 * sdir, 0.0)
		sw.material_override = side_mat
		root.add_child(sw)

	# Top Roof (+Y)
	var roof := make_ground_patch_metric(root, Vector3(0.0, size_xyz.y, 0.0), Vector2(size_xyz.x, size_xyz.z), roof_tex, roof_tint, true)
	var rmat := roof.material_override as ShaderMaterial
	if rmat:
		rmat.set_shader_parameter("cutaway_enabled", cutaway)
		rmat.set_shader_parameter("cutaway_min_y", cutaway_min_y)

	if add_collider and root is StaticBody3D:
		var cs := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = size_xyz
		cs.shape = box
		cs.position = Vector3(0.0, size_xyz.y * 0.5, 0.0)
		root.add_child(cs)
	return root


## Classical 3D Cylindrical Column (e.g., Block A 6 Colossal Portico Columns)
static func make_column_metric(
	parent: Node3D,
	base_pos: Vector3,
	radius_m: float,
	height_m: float,
	tex_base_path: String,
	cutaway: bool = true,
	cutaway_min_y: float = 4.25,
	clean_cut_cap: bool = false
) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = radius_m * 0.94
	cyl.bottom_radius = radius_m
	cyl.height = height_m
	cyl.radial_segments = 12
	cyl.rings = 1
	if clean_cut_cap:
		cyl.cap_top = false
	mi.mesh = cyl
	mi.position = base_pos + Vector3(0.0, height_m * 0.5, 0.0)
	var tex_sz := get_albedo_size(tex_base_path)
	var uv_s := Vector2((2.0 * PI * radius_m * PX_PER_M_X) / tex_sz.x, (height_m * PX_PER_M_YZ) / tex_sz.y)
	mi.material_override = make_material(tex_base_path, uv_s, 0.0, 1.0, cutaway, cutaway_min_y, false, 0.35, Color.WHITE)
	parent.add_child(mi)
	if clean_cut_cap:
		var cap := MeshInstance3D.new()
		var cc := CylinderMesh.new()
		cc.top_radius = radius_m * 0.94
		cc.bottom_radius = radius_m * 0.94
		cc.height = 0.03
		cc.radial_segments = 12
		cap.mesh = cc
		cap.position = Vector3(0.0, height_m * 0.5 - 0.015, 0.0)
		cap.material_override = make_material(
			"res://assets/sprites/tiles_v2/tile_adv_sidewalk_v2", Vector2(0.5, 0.5),
			0.0, 1.0, false, 4.25, false, 0.0, Color(0.96, 0.93, 0.86)
		)
		mi.add_child(cap)
	return mi


const MIN_COPING_HEIGHT_M := 1.5
const WALKABLE_FLOOR_MAX_Y_M := 5.0
const COPING_CLEARANCE_M := 0.03
const NARROW_WALL_MAX_M := 1.25
const WALL_COPING_WIDTH_M := 0.42
const MIN_CUTAWAY_INNER_M := 0.2
const COPING_CREAM_TEX := "res://assets/sprites/buildings_v2/wall_coping_cream_v2"
const COPING_TERRACOTTA_TEX := "res://assets/sprites/buildings_v2/wall_coping_terracotta_v2"
const CUTAWAY_CAP_TEX := "res://assets/sprites/buildings_v2/wall_cutaway_cap_v2"


static func _add_wall_coping_and_cutaway(
	root: Node3D,
	center_base_pos: Vector3,
	size_xyz: Vector3,
	wall_tex: String,
	cap_tex: String,
	wall_tint: Color,
	walls: Array,
	coping_tex_override: String = ""
) -> void:
	if size_xyz.y < MIN_COPING_HEIGHT_M or (cap_tex != "" and center_base_pos.y >= WALKABLE_FLOOR_MAX_Y_M):
		return
	var coping_tex := coping_tex_override
	if coping_tex == "":
		coping_tex = COPING_TERRACOTTA_TEX if wall_tex.find("terracotta") != -1 else COPING_CREAM_TEX
	var y_top := size_xyz.y - COPING_CLEARANCE_M
	if size_xyz.x <= NARROW_WALL_MAX_M or size_xyz.z <= NARROW_WALL_MAX_M:
		walls.append(make_ground_patch_metric(
			root, Vector3(0.0, y_top, 0.0), Vector2(size_xyz.x, size_xyz.z),
			coping_tex, wall_tint, true
		))
		return
	var inner_w := size_xyz.x - WALL_COPING_WIDTH_M * 2.0
	var inner_d := size_xyz.z - WALL_COPING_WIDTH_M * 2.0
	for sdir in [-1.0, 1.0]:
		walls.append(make_ground_patch_metric(
			root, Vector3(sdir * (size_xyz.x * 0.5 - WALL_COPING_WIDTH_M * 0.5), y_top, 0.0),
			Vector2(WALL_COPING_WIDTH_M, size_xyz.z), coping_tex, wall_tint, true
		))
		walls.append(make_ground_patch_metric(
			root, Vector3(0.0, y_top, sdir * (size_xyz.z * 0.5 - WALL_COPING_WIDTH_M * 0.5)),
			Vector2(inner_w, WALL_COPING_WIDTH_M), coping_tex, wall_tint, true
		))
	if cap_tex == "" and inner_w > MIN_CUTAWAY_INNER_M and inner_d > MIN_CUTAWAY_INNER_M:
		walls.append(make_ground_patch_metric(
			root, Vector3(0.0, y_top, 0.0), Vector2(inner_w, inner_d),
			CUTAWAY_CAP_TEX, Color.WHITE, true
		))


## Exact 0-Mixel 3D Floor Slice returning separated { "walls": [...], "floor": [...], "cap": [...] }
## so BuildingOcclusionController can cleanly hide upper floors & ceiling caps while keeping
## ONLY the player's current floor slab + perimeter walls 100% visible!
static func make_floor_slice_metric(
	parent: Node3D,
	center_base_pos: Vector3,
	size_xyz: Vector3,
	wall_tex: String,
	floor_tex: String,
	cap_tex: String,
	add_collider: bool = false,
	wall_tint: Color = Color.WHITE,
	floor_tint: Color = Color.WHITE,
	cap_tint: Color = Color.WHITE,
	ground_ao_h: float = 0.0,
	back_side_wall_tex: String = ""
) -> Dictionary:
	var root: Node3D = StaticBody3D.new() if add_collider else Node3D.new()
	root.position = center_base_pos
	parent.add_child(root)

	var walls: Array = []
	var floors: Array = []
	var caps: Array = []
	var side_tex := back_side_wall_tex if back_side_wall_tex != "" else wall_tex

	# Front (+Z) & Back (-Z) walls
	walls.append(make_wall_quad_metric(root, Vector3(0.0, 0.0, size_xyz.z * 0.5), size_xyz.x, size_xyz.y, wall_tex, false, 4.25, ground_ao_h, wall_tint, true))
	var back := make_wall_quad_metric(root, Vector3(0.0, 0.0, -size_xyz.z * 0.5), size_xyz.x, size_xyz.y, side_tex, false, 4.25, ground_ao_h, wall_tint, true)
	back.rotation_degrees = Vector3(0.0, 180.0, 0.0)
	walls.append(back)

	# Side (+X, -X) walls
	var ftex_sz := get_albedo_size(side_tex)
	var side_uv := Vector2((size_xyz.z * PX_PER_M_X) / ftex_sz.x, (size_xyz.y * PX_PER_M_YZ) / ftex_sz.y)
	var side_mat := make_material(side_tex, side_uv, 0.0, 1.8, false, 4.25, false, ground_ao_h, wall_tint)
	var qs := QuadMesh.new()
	qs.size = Vector2(size_xyz.z, size_xyz.y)
	for sdir in [-1.0, 1.0]:
		var sw := MeshInstance3D.new()
		sw.mesh = qs
		sw.position = Vector3(sdir * size_xyz.x * 0.5, size_xyz.y * 0.5, 0.0)
		sw.rotation_degrees = Vector3(0.0, 90.0 * sdir, 0.0)
		sw.material_override = side_mat
		root.add_child(sw)
		walls.append(sw)

	# Interior floor slab at base of this floor (+0.08m above ground for Floor 0 to avoid ground Z-fighting!)
	if floor_tex != "":
		var fl_y := 0.08 if center_base_pos.y < 0.1 else 0.03
		floors.append(make_ground_patch_metric(root, Vector3(0.0, fl_y, 0.0), Vector2(size_xyz.x - 0.1, size_xyz.z - 0.1), floor_tex, floor_tint, false))

	_add_wall_coping_and_cutaway(root, center_base_pos, size_xyz, wall_tex, cap_tex, wall_tint, walls)

	# Top ceiling/roof cap of this floor
	if cap_tex != "":
		caps.append(make_ground_patch_metric(root, Vector3(0.0, size_xyz.y, 0.0), Vector2(size_xyz.x, size_xyz.z), cap_tex, cap_tint, true))

	if add_collider and root is StaticBody3D:
		var cs := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = size_xyz
		cs.shape = box
		cs.position = Vector3(0.0, size_xyz.y * 0.5, 0.0)
		root.add_child(cs)

	return {"root": root, "walls": walls, "floors": floors, "caps": caps}


static func _build_curved_fan_mesh(pts: Array[Vector2], y_pos: float, tex_path: String, tint: Color) -> MeshInstance3D:
	var tex_sz := get_albedo_size(tex_path)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var center_v := Vector3(0.0, y_pos, 0.0)
	for i in range(pts.size() - 1):
		var p0 := pts[i]
		var p1 := pts[i + 1]
		st.set_normal(Vector3.UP); st.set_uv(Vector2.ZERO); st.add_vertex(center_v)
		st.set_normal(Vector3.UP); st.set_uv(Vector2(p0.x * PX_PER_M_X / tex_sz.x, p0.y * PX_PER_M_YZ / tex_sz.y)); st.add_vertex(Vector3(p0.x, y_pos, p0.y))
		st.set_normal(Vector3.UP); st.set_uv(Vector2(p1.x * PX_PER_M_X / tex_sz.x, p1.y * PX_PER_M_YZ / tex_sz.y)); st.add_vertex(Vector3(p1.x, y_pos, p1.y))
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = make_material(tex_path, Vector2.ONE, 0.0, 1.8, false, 4.25, false, 0.0, tint)
	return mi


static func make_curved_prism_metric(
	parent: Node3D,
	center_base_pos: Vector3,
	radius_x: float,
	radius_z: float,
	height_m: float,
	angle_start_deg: float,
	angle_end_deg: float,
	segments: int,
	wall_tex: String,
	cap_tex: String = "",
	add_collider: bool = false,
	wall_tint: Color = Color.WHITE,
	cap_tint: Color = Color.WHITE,
	ground_ao_h: float = 0.0,
	add_top_coping: bool = false
) -> Dictionary:
	var root: Node3D = StaticBody3D.new() if add_collider else Node3D.new()
	root.position = center_base_pos
	parent.add_child(root)

	var walls: Array = []
	var caps: Array = []
	var segs := maxi(3, segments)
	var a0 := deg_to_rad(angle_start_deg)
	var a1 := deg_to_rad(angle_end_deg)
	var arc_pts: Array[Vector2] = []
	var arc_s: Array[float] = [0.0]
	for i in range(segs + 1):
		var t := float(i) / float(segs)
		var ang := lerpf(a0, a1, t)
		var pt := Vector2(cos(ang) * radius_x, sin(ang) * radius_z)
		arc_pts.append(pt)
		if i > 0:
			arc_s.append(arc_s[i - 1] + pt.distance_to(arc_pts[i - 1]))

	if wall_tex != "" and height_m > 0.001:
		var w_tex_sz := get_albedo_size(wall_tex)
		var v_top := (height_m * PX_PER_M_YZ) / w_tex_sz.y
		var st_wall := SurfaceTool.new()
		st_wall.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in range(segs):
			var p0 := arc_pts[i]
			var p1 := arc_pts[i + 1]
			var u0 := (arc_s[i] * PX_PER_M_X) / w_tex_sz.x
			var u1 := (arc_s[i + 1] * PX_PER_M_X) / w_tex_sz.x
			var n0 := Vector3(p0.x / maxf(0.01, radius_x * radius_x), 0.0, p0.y / maxf(0.01, radius_z * radius_z)).normalized()
			var n1 := Vector3(p1.x / maxf(0.01, radius_x * radius_x), 0.0, p1.y / maxf(0.01, radius_z * radius_z)).normalized()
			var b0 := Vector3(p0.x, 0.0, p0.y)
			var b1 := Vector3(p1.x, 0.0, p1.y)
			var t0 := Vector3(p0.x, height_m, p0.y)
			var t1 := Vector3(p1.x, height_m, p1.y)
			st_wall.set_normal(n0); st_wall.set_uv(Vector2(u0, v_top)); st_wall.add_vertex(b0)
			st_wall.set_normal(n1); st_wall.set_uv(Vector2(u1, v_top)); st_wall.add_vertex(b1)
			st_wall.set_normal(n1); st_wall.set_uv(Vector2(u1, 0.0)); st_wall.add_vertex(t1)
			st_wall.set_normal(n0); st_wall.set_uv(Vector2(u0, v_top)); st_wall.add_vertex(b0)
			st_wall.set_normal(n1); st_wall.set_uv(Vector2(u1, 0.0)); st_wall.add_vertex(t1)
			st_wall.set_normal(n0); st_wall.set_uv(Vector2(u0, 0.0)); st_wall.add_vertex(t0)

		var wall_mi := MeshInstance3D.new()
		wall_mi.mesh = st_wall.commit()
		wall_mi.material_override = make_material(wall_tex, Vector2.ONE, 0.0, 1.8, false, 4.25, false, ground_ao_h, wall_tint)
		root.add_child(wall_mi)
		walls.append(wall_mi)

	if add_top_coping and height_m >= MIN_COPING_HEIGHT_M:
		var coping_tex := COPING_TERRACOTTA_TEX if wall_tex.find("terracotta") != -1 else COPING_CREAM_TEX
		var c_tex_sz := get_albedo_size(coping_tex)
		var y_top := height_m - COPING_CLEARANCE_M
		var rx_scale := maxf(0.1, radius_x - WALL_COPING_WIDTH_M) / maxf(0.01, radius_x)
		var rz_scale := maxf(0.1, radius_z - WALL_COPING_WIDTH_M) / maxf(0.01, radius_z)
		var inner_pts: Array[Vector2] = []
		for p in arc_pts:
			inner_pts.append(Vector2(p.x * rx_scale, p.y * rz_scale))
		var st_rim := SurfaceTool.new()
		st_rim.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in range(segs):
			var p0 := arc_pts[i]
			var p1 := arc_pts[i + 1]
			var q0 := inner_pts[i]
			var q1 := inner_pts[i + 1]
			var vo0 := Vector3(p0.x, y_top, p0.y)
			var vo1 := Vector3(p1.x, y_top, p1.y)
			var vi0 := Vector3(q0.x, y_top, q0.y)
			var vi1 := Vector3(q1.x, y_top, q1.y)
			var uo0 := Vector2(p0.x * PX_PER_M_X / c_tex_sz.x, p0.y * PX_PER_M_YZ / c_tex_sz.y)
			var uo1 := Vector2(p1.x * PX_PER_M_X / c_tex_sz.x, p1.y * PX_PER_M_YZ / c_tex_sz.y)
			var ui0 := Vector2(q0.x * PX_PER_M_X / c_tex_sz.x, q0.y * PX_PER_M_YZ / c_tex_sz.y)
			var ui1 := Vector2(q1.x * PX_PER_M_X / c_tex_sz.x, q1.y * PX_PER_M_YZ / c_tex_sz.y)
			st_rim.set_normal(Vector3.UP); st_rim.set_uv(uo0); st_rim.add_vertex(vo0)
			st_rim.set_normal(Vector3.UP); st_rim.set_uv(uo1); st_rim.add_vertex(vo1)
			st_rim.set_normal(Vector3.UP); st_rim.set_uv(ui1); st_rim.add_vertex(vi1)
			st_rim.set_normal(Vector3.UP); st_rim.set_uv(uo0); st_rim.add_vertex(vo0)
			st_rim.set_normal(Vector3.UP); st_rim.set_uv(ui1); st_rim.add_vertex(vi1)
			st_rim.set_normal(Vector3.UP); st_rim.set_uv(ui0); st_rim.add_vertex(vi0)
		var rim_mi := MeshInstance3D.new()
		rim_mi.mesh = st_rim.commit()
		rim_mi.material_override = make_material(coping_tex, Vector2.ONE, 0.0, 1.8, false, 4.25, false, 0.0, wall_tint)
		root.add_child(rim_mi)
		walls.append(rim_mi)

		if cap_tex == "":
			var cut_mi := _build_curved_fan_mesh(inner_pts, y_top, CUTAWAY_CAP_TEX, Color.WHITE)
			root.add_child(cut_mi)
			walls.append(cut_mi)

	if cap_tex != "":
		var cap_mi := _build_curved_fan_mesh(arc_pts, height_m, cap_tex, cap_tint)
		root.add_child(cap_mi)
		caps.append(cap_mi)

	if add_collider and root is StaticBody3D:
		var pts := PackedVector3Array()
		pts.append(Vector3(0.0, 0.0, 0.0))
		pts.append(Vector3(0.0, height_m, 0.0))
		for p in arc_pts:
			pts.append(Vector3(p.x, 0.0, p.y))
			pts.append(Vector3(p.x, height_m, p.y))
		var shape := ConvexPolygonShape3D.new()
		shape.points = pts
		var cs := CollisionShape3D.new()
		cs.shape = shape
		root.add_child(cs)

	return {"root": root, "walls": walls, "caps": caps}


static func make_open_colonnade_floor_metric(
	parent: Node3D,
	center_base_pos: Vector3,
	size_xyz: Vector3,
	pillar_tex: String,
	floor_tex: String,
	cap_tex: String,
	pillar_size_m: float = 0.68,
	bay_spacing_x_m: float = 7.0,
	include_side_pillars: bool = true,
	pillar_tint: Color = Color.WHITE,
	floor_tint: Color = Color.WHITE,
	cap_tint: Color = Color.WHITE
) -> Dictionary:
	var root := Node3D.new()
	root.position = center_base_pos
	parent.add_child(root)

	var pillars: Array = []
	var floors: Array = []
	var caps: Array = []

	if floor_tex != "":
		var fl_y := 0.08 if center_base_pos.y < 0.1 else 0.03
		floors.append(make_ground_patch_metric(
			root, Vector3(0.0, fl_y, 0.0), Vector2(size_xyz.x - 0.12, size_xyz.z - 0.12),
			floor_tex, floor_tint, false
		))

	if cap_tex != "":
		caps.append(make_ground_patch_metric(
			root, Vector3(0.0, size_xyz.y, 0.0), Vector2(size_xyz.x, size_xyz.z),
			cap_tex, cap_tint, true
		))

	var half_x := size_xyz.x * 0.5 - pillar_size_m * 0.5 - 0.18
	var half_z := size_xyz.z * 0.5 - pillar_size_m * 0.5 - 0.18
	var count_x := maxi(2, int(round((half_x * 2.0) / maxf(2.5, bay_spacing_x_m))) + 1)
	var step_x := (half_x * 2.0) / float(count_x - 1)

	for ix in range(count_x):
		var px := -half_x + float(ix) * step_x
		for pz in [-half_z, half_z]:
			var p_slice := make_floor_slice_metric(
				root, Vector3(px, 0.0, pz), Vector3(pillar_size_m, size_xyz.y, pillar_size_m),
				pillar_tex, "", "", true, pillar_tint, Color.WHITE, Color.WHITE, 0.35
			)
			pillars.append_array(p_slice["walls"])

	if include_side_pillars and half_z > 4.0:
		var mid_z_count := maxi(1, int(round((half_z * 2.0) / maxf(4.5, bay_spacing_x_m))) - 1)
		for iz in range(1, mid_z_count + 1):
			var pz := -half_z + (half_z * 2.0) * (float(iz) / float(mid_z_count + 1))
			for px in [-half_x, half_x]:
				var sp_slice := make_floor_slice_metric(
					root, Vector3(px, 0.0, pz), Vector3(pillar_size_m, size_xyz.y, pillar_size_m),
					pillar_tex, "", "", true, pillar_tint, Color.WHITE, Color.WHITE, 0.35
				)
				pillars.append_array(sp_slice["walls"])

	return {"root": root, "walls": pillars, "floors": floors, "caps": caps}


static func make_puddle(parent: Node3D, pos: Vector3, size_xz: Vector2, is_puddle: bool = true) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = size_xz
	mi.mesh = plane
	mi.position = pos
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := ShaderMaterial.new()
	mat.shader = get_puddle_shader()
	mat.set_shader_parameter("is_puddle_shape", is_puddle)
	mat.set_shader_parameter("pixel_density", maxf(24.0, size_xz.x * PX_PER_M_X))
	mi.material_override = mat
	parent.add_child(mi)
	return mi


# ---- Backward-compatible wrappers (for AssetShowcase3D / legacy scripts) ----
static func make_ground_patch(parent: Node3D, pos: Vector3, size_xz: Vector2, tile_base_path: String, _tile_world_size: float = 2.0) -> MeshInstance3D:
	return make_ground_patch_metric(parent, pos, size_xz, tile_base_path)


static func make_upright_prop(parent: Node3D, pos: Vector3, prop_base_path: String, px_w: float, px_h: float, wind: float = 0.0, cast_shadows: bool = true) -> MeshInstance3D:
	var w_m := px_w / PX_PER_M_X
	var h_m := px_h / PX_PER_M_YZ
	var mi := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(w_m, h_m)
	mi.mesh = quad
	mi.position = pos + Vector3(0.0, h_m * 0.5, 0.0)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_shadows else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.material_override = make_material(prop_base_path, Vector2.ONE, wind)
	parent.add_child(mi)
	return mi


static func make_building_block(parent: Node3D, pos_center_base: Vector3, size_xyz: Vector3, front_tex: String, roof_tex: String, _front_uv: Vector2, _roof_uv: Vector2, add_collider: bool = true) -> Node3D:
	return make_box_metric(parent, pos_center_base, size_xyz, front_tex, roof_tex, add_collider, true, 4.25)
