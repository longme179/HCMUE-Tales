extends RefCounted
class_name BlockABuilder

const FLOOR_1_Y := 4.15
const FLOOR_1_H := 3.55
const FLOOR_2_Y := 7.70
const UPPER_STORIES_H := 14.00
const PORTICO_TOTAL_H := FLOOR_1_H + UPPER_STORIES_H
const GRAND_STAIR_TEX_SPAN_M := 8.75
const SLAB_CLEARANCE_M := 0.03
const FLOOR_1_CAP_Y := FLOOR_1_Y - 0.05
const FLOOR_1_SURFACE_Y := FLOOR_1_Y + SLAB_CLEARANCE_M
const FLOOR_1_PROP_Y := FLOOR_1_Y + 0.05
const END_APSES := [[21.0, 90.0, 270.0], [132.0, -90.0, 90.0]]
const STAIR_BAY_XS := [36.15, 116.85]
const APSE_Z_CENTER := -29.6
const STAIR_BAY_Z := -18.55


static func build(z1: Node3D, occlusion: BuildingOcclusionController) -> void:
	var block_a := Node3D.new()
	block_a.name = "bldg_block_a"
	block_a.add_to_group("harness_building")
	block_a.set_meta("building_id", "bldg_block_a")
	block_a.set_meta("width_m", 118.2)
	block_a.set_meta("depth_m", 24.3)
	block_a.set_meta("height_m", 25.5)
	block_a.set_meta("bbox_x_min", 17.4)
	block_a.set_meta("bbox_x_max", 135.6)
	block_a.set_meta("bbox_z_min", -40.6)
	block_a.set_meta("bbox_z_max", -16.3)
	z1.add_child(block_a)

	var groups := {
		"f0": [],
		"f0_caps": [],
		"f1": [],
		"f1_caps": [],
		"f2": [],
		"roof": [],
		"labels": [],
	}

	_build_ground_floor(block_a, z1, groups)
	_build_grand_front_stairs(block_a, z1)
	_build_interior_staircase(block_a, groups)
	_build_lau1_walkable_floor(block_a, z1, groups)
	_build_upper_floors_and_roofs(block_a, groups)

	if occlusion:
		occlusion.register_building(
			"bldg_block_a", 17.4, 135.6, -40.6, -16.3, 27.2,
			[0.0, FLOOR_1_Y, FLOOR_2_Y],
			{0: groups["f0"], 1: groups["f1"], 2: groups["f2"]},
			{0: groups["f0_caps"], 1: groups["f1_caps"], 2: []},
			groups["roof"],
			groups["labels"]
		)


static func _add_square_pillar(parent: Node3D, pos: Vector3, height_m: float, tex: String, out_meshes: Array, tint: Color = Color.WHITE) -> void:
	var p := PixelMaterialFactory.make_floor_slice_metric(
		parent, pos, Vector3(0.70, height_m, 0.70), tex, "", "", true, tint, Color.WHITE, Color.WHITE, 0.35
	)
	out_meshes.append_array(p["walls"])


static func _build_ground_floor(block_a: Node3D, z1: Node3D, groups: Dictionary) -> void:
	var f0: Array = groups["f0"]
	var f0_caps: Array = groups["f0_caps"]
	var f1: Array = groups["f1"]

	var gf_floor := PixelMaterialFactory.make_ground_patch_metric(
		block_a, Vector3(76.5, 0.08, -29.6), Vector2(111.0, 21.88),
		"res://assets/sprites/tiles_v2/tile_sanh_a_grey_v2", Color.WHITE, false
	)
	f0.append(gf_floor)

	for cap_spec in [
		[Vector3(47.65, FLOOR_1_CAP_Y, -29.6), Vector2(53.3, 22.0)],
		[Vector3(105.35, FLOOR_1_CAP_Y, -29.6), Vector2(53.3, 22.0)],
		[Vector3(76.5, FLOOR_1_CAP_Y, -26.1), Vector2(4.4, 15.0)],
		[Vector3(76.5, FLOOR_1_CAP_Y, -40.1), Vector2(4.4, 1.0)],
		[Vector3(76.5, FLOOR_1_CAP_Y, -17.45), Vector2(27.0, 2.30)],
	]:
		var cap := PixelMaterialFactory.make_ground_patch_metric(
			block_a, cap_spec[0] as Vector3, cap_spec[1] as Vector2,
			"res://assets/sprites/tiles_v2/tile_adv_sidewalk_v2", Color(0.90, 0.88, 0.84), true
		)
		f0_caps.append(cap)

	var tc_tex := "res://assets/sprites/buildings_v2/pillar_block_a_terracotta_v2"
	var cr_tex := "res://assets/sprites/buildings_v2/pillar_block_a_cream_v2"

	for i in range(16):
		var px := 21.5 + float(i) * ((131.5 - 21.5) / 15.0)
		_add_square_pillar(block_a, Vector3(px, 0.0, -40.15), 4.08, tc_tex, f0)

	for sx in [21.5, 28.0, 42.5, 50.0, 58.0, 65.5, 87.5, 95.0, 103.0, 110.5, 125.0, 131.5]:
		_add_square_pillar(block_a, Vector3(sx, 0.0, -19.05), 4.08, tc_tex, f0)

	for px_port in [64.6, 88.4]:
		_add_square_pillar(block_a, Vector3(px_port, 0.0, -16.8), 4.08, tc_tex, f0)

	for apse_spec in END_APSES:
		var ax: float = apse_spec[0]
		var a0: float = apse_spec[1]
		var a1: float = apse_spec[2]
		var apse_f0 := PixelMaterialFactory.make_curved_prism_metric(
			block_a, Vector3(ax, 0.0, APSE_Z_CENTER), 3.6, 10.6, 4.04, a0, a1, 14,
			"res://assets/sprites/buildings_v2/wall_block_a_terracotta_v2", "", true,
			Color.WHITE, Color.WHITE, 0.40, true
		)
		f0.append_array(apse_f0["walls"])
		var apse_cap0 := PixelMaterialFactory.make_curved_prism_metric(
			block_a, Vector3(ax, FLOOR_1_CAP_Y, APSE_Z_CENTER), 3.55, 10.55, 0.0, a0, a1, 14,
			"", "res://assets/sprites/tiles_v2/tile_adv_sidewalk_v2", false,
			Color.WHITE, Color(0.90, 0.88, 0.84)
		)
		f0_caps.append_array(apse_cap0["caps"])

	for bay_x in STAIR_BAY_XS:
		var bay_f0 := PixelMaterialFactory.make_curved_prism_metric(
			block_a, Vector3(bay_x, 0.0, STAIR_BAY_Z), 3.35, 2.45, 4.04, 0.0, 180.0, 12,
			"res://assets/sprites/buildings_v2/wall_block_a_terracotta_v2", "", true,
			Color.WHITE, Color.WHITE, 0.40, true
		)
		f0.append_array(bay_f0["walls"])

	for ix in [54.0, 61.5, 123.0, 129.5]:
		for iz in [-25.5, -33.8]:
			_add_square_pillar(block_a, Vector3(ix, 0.0, iz), 4.08, cr_tex, f0)

	var west_core := PixelMaterialFactory.make_floor_slice_metric(
		block_a, Vector3(35.75, 0.0, -29.6), Vector3(29.5, 4.04, 10.0),
		"res://assets/sprites/buildings_v2/wall_block_a_mint_classroom_v2",
		"", "", true, Color.WHITE, Color.WHITE, Color.WHITE, 0.35
	)
	f0.append_array(west_core["walls"])

	var east_core := PixelMaterialFactory.make_floor_slice_metric(
		block_a, Vector3(103.0, 0.0, -29.6), Vector3(30.0, 4.04, 10.0),
		"res://assets/sprites/buildings_v2/wall_block_a_mint_classroom_v2",
		"", "", true, Color.WHITE, Color.WHITE, Color.WHITE, 0.35
	)
	f0.append_array(east_core["walls"])

	var center_plinth := PixelMaterialFactory.make_floor_slice_metric(
		block_a, Vector3(76.5, 0.0, -21.59), Vector3(20.0, 4.04, 10.42),
		"res://assets/sprites/buildings_v2/wall_block_a_terracotta_v2",
		"", "", true, Color.WHITE, Color.WHITE, Color.WHITE, 0.40
	)
	f0.append_array(center_plinth["walls"])

	var gf_elev := PixelMaterialFactory.make_wall_quad_metric(
		block_a, Vector3(70.2, 0.0, -26.86), 3.33, 4.04,
		"res://assets/sprites/buildings_v2/wall_block_a_elevators_v2",
		false, 4.25, 0.25, Color.WHITE, false, false
	)
	gf_elev.rotation_degrees = Vector3(0.0, 180.0, 0.0)
	f0.append(gf_elev)

	var it_south := PixelMaterialFactory.make_wall_quad_metric(
		block_a, Vector3(95.0, 0.0, -24.54), 6.67, 4.12,
		"res://assets/sprites/buildings_v2/wall_block_a_it_center_v2",
		false, 4.25, 0.25, Color.WHITE, false, true
	)
	f0.append(it_south)

	var agri_south := PixelMaterialFactory.make_wall_quad_metric(
		block_a, Vector3(109.5, 0.0, -24.54), 6.67, 4.12,
		"res://assets/sprites/buildings_v2/wall_block_a_agribank_v2",
		false, 4.25, 0.25, Color.WHITE, false, true
	)
	f0.append(agri_south)

	var it_north := PixelMaterialFactory.make_wall_quad_metric(
		block_a, Vector3(95.0, 0.0, -34.66), 6.67, 4.12,
		"res://assets/sprites/buildings_v2/wall_block_a_it_center_v2",
		false, 4.25, 0.25, Color.WHITE, false, true
	)
	it_north.rotation_degrees = Vector3(0.0, 180.0, 0.0)
	f0.append(it_north)

	var agri_north := PixelMaterialFactory.make_wall_quad_metric(
		block_a, Vector3(109.5, 0.0, -34.66), 6.67, 4.12,
		"res://assets/sprites/buildings_v2/wall_block_a_agribank_v2",
		false, 4.25, 0.25, Color.WHITE, false, true
	)
	agri_north.rotation_degrees = Vector3(0.0, 180.0, 0.0)
	f0.append(agri_north)

	for bx in [25.5, 39.5, 58.0, 91.0, 102.5, 114.5]:
		f0.append(PixelMaterialFactory.make_upright_sprite_metric(
			block_a, Vector3(bx, 0.085, -23.6), "res://assets/sprites/props_v2/prop_chrome_bench_v2", 0.0, false
		))
	for bnx in [30.0, 44.0, 98.5, 112.5]:
		f0.append(PixelMaterialFactory.make_upright_sprite_metric(
			block_a, Vector3(bnx, 0.085, -35.6), "res://assets/sprites/props_v2/prop_chrome_bench_v2", 0.0, false
		))

	for tx_e in [122.0, 127.5, 132.0]:
		f0.append(PixelMaterialFactory.make_upright_sprite_metric(
			block_a, Vector3(tx_e, 0.085, -22.2), "res://assets/sprites/props_v2/prop_sanh_b_table_v2", 0.0, false
		))

	f0.append(PixelMaterialFactory.make_upright_sprite_metric(
		block_a, Vector3(20.5, 2.6, -18.45), "res://assets/sprites/props_v2/prop_sign_sports_v2", 0.0, false
	))

	for cl_x in [28.0, 44.0, 60.0, 76.5, 94.0, 110.0, 126.0]:
		Zone1ArtBuilder.add_night_lamp(z1, Vector3(cl_x, 3.6, -22.0), Color(1.0, 0.92, 0.74), 1.65, 11.0)
		Zone1ArtBuilder.add_night_lamp(z1, Vector3(cl_x, 3.6, -37.2), Color(1.0, 0.92, 0.74), 1.55, 10.5)

	for c_span in [[21.0, 32.7], [39.6, 63.0], [90.0, 113.4], [120.3, 132.0]]:
		var cx0: float = c_span[0]
		var cx1: float = c_span[1]
		var canopy := PixelMaterialFactory.make_ground_patch_metric(
			block_a, Vector3((cx0 + cx1) * 0.5, 3.65, -17.3), Vector2(cx1 - cx0, 2.6),
			"res://assets/sprites/buildings_v2/canopy_glass_curved_v2", Color.WHITE, true
		)
		canopy.rotation_degrees = Vector3(10.0, 0.0, 0.0)
		f1.append(canopy)


static func _build_grand_front_stairs(block_a: Node3D, z1: Node3D) -> void:
	var stairs_root := Node3D.new()
	stairs_root.name = "BlockAGrandStairs"
	stairs_root.position = Vector3(76.5, 0.0, 0.0)
	block_a.add_child(stairs_root)

	var lo_mat := PixelMaterialFactory.make_material(
		"res://assets/sprites/buildings_v2/stairs_block_a_grand_v2", Vector2(1.0, 4.02 / GRAND_STAIR_TEX_SPAN_M), 0.0, 1.0, false, 4.25, false, 0.0
	)
	var hi_mat := PixelMaterialFactory.make_material(
		"res://assets/sprites/buildings_v2/stairs_block_a_grand_v2", Vector2(1.0, 4.15 / GRAND_STAIR_TEX_SPAN_M), 0.0, 1.0, false, 4.25, false, 0.0
	)

	var lo_mesh := MeshInstance3D.new()
	var lo_plane := PlaneMesh.new()
	lo_plane.size = Vector2(17.0, 4.02)
	lo_mesh.mesh = lo_plane
	lo_mesh.position = Vector3(0.0, 0.975, -9.55)
	lo_mesh.rotation_degrees = Vector3(29.12, 0.0, 0.0)
	lo_mesh.material_override = lo_mat
	stairs_root.add_child(lo_mesh)

	var lo_body := StaticBody3D.new()
	var lo_cs := CollisionShape3D.new()
	var lo_bx := BoxShape3D.new()
	lo_bx.size = Vector3(17.0, 0.30, 4.10)
	lo_cs.shape = lo_bx
	lo_cs.position = Vector3(0.0, 0.84, -9.55)
	lo_cs.rotation_degrees = Vector3(29.12, 0.0, 0.0)
	lo_body.add_child(lo_cs)
	stairs_root.add_child(lo_body)

	PixelMaterialFactory.make_box_metric(
		stairs_root, Vector3(0.0, 0.0, -12.05), Vector3(17.0, 1.95, 1.50),
		"res://assets/sprites/buildings_v2/wall_block_a_terracotta_v2",
		"res://assets/sprites/tiles_v2/tile_courtyard_plaza_v2",
		true, false, 4.25
	)

	var hi_mesh := MeshInstance3D.new()
	var hi_plane := PlaneMesh.new()
	hi_plane.size = Vector2(17.0, 4.15)
	hi_mesh.mesh = hi_plane
	hi_mesh.position = Vector3(0.0, 3.05, -14.55)
	hi_mesh.rotation_degrees = Vector3(32.15, 0.0, 0.0)
	hi_mesh.material_override = hi_mat
	stairs_root.add_child(hi_mesh)

	var hi_body := StaticBody3D.new()
	var hi_cs := CollisionShape3D.new()
	var hi_bx := BoxShape3D.new()
	hi_bx.size = Vector3(17.0, 0.30, 4.24)
	hi_cs.shape = hi_bx
	hi_cs.position = Vector3(0.0, 2.91, -14.55)
	hi_cs.rotation_degrees = Vector3(32.15, 0.0, 0.0)
	hi_body.add_child(hi_cs)
	stairs_root.add_child(hi_body)

	PixelMaterialFactory.make_box_metric(
		stairs_root, Vector3(0.0, 0.0, -14.60), Vector3(16.6, 1.88, 3.40),
		"res://assets/sprites/buildings_v2/wall_block_a_terracotta_v2",
		"res://assets/sprites/buildings_v2/wall_block_a_terracotta_v2",
		true, false, 4.25
	)
	PixelMaterialFactory.make_box_metric(
		stairs_root, Vector3(0.0, 0.0, -15.60), Vector3(16.2, 3.05, 1.30),
		"res://assets/sprites/buildings_v2/wall_block_a_terracotta_v2",
		"res://assets/sprites/buildings_v2/wall_block_a_terracotta_v2",
		true, false, 4.25
	)

	for sx_side in [-8.8, 8.8]:
		PixelMaterialFactory.make_box_metric(
			stairs_root, Vector3(sx_side, 0.0, -10.275), Vector3(0.6, 2.2, 4.95),
			"res://assets/sprites/buildings_v2/wall_block_a_terracotta_v2",
			"res://assets/sprites/buildings_v2/wall_coping_cream_v2",
			true, false, 4.25
		)
		PixelMaterialFactory.make_box_metric(
			stairs_root, Vector3(sx_side, 0.0, -14.55), Vector3(0.6, 4.4, 3.40),
			"res://assets/sprites/buildings_v2/wall_block_a_terracotta_v2",
			"res://assets/sprites/buildings_v2/wall_coping_cream_v2",
			true, false, 4.25
		)

	var inter := Interactable3D.new()
	inter.position = Vector3(76.5, 0.0, -7.4)
	inter.setup("SPEAKER_NARRATOR", "narrator", "", ["OBJ_STAIRS_A_1", "OBJ_STAIRS_A_2"], 2.4)
	z1.add_child(inter)

	Zone1ArtBuilder.add_night_lamp(z1, Vector3(70.5, 7.2, -16.2), Color(1.0, 0.78, 0.42), 2.0, 13.0)
	Zone1ArtBuilder.add_night_lamp(z1, Vector3(76.5, 7.5, -16.0), Color(1.0, 0.80, 0.44), 2.0, 14.0)
	Zone1ArtBuilder.add_night_lamp(z1, Vector3(82.5, 7.2, -16.2), Color(1.0, 0.78, 0.42), 2.0, 13.0)
	Zone1ArtBuilder.add_night_lamp(z1, Vector3(30.0, 3.2, -16.5), Color(1.0, 0.82, 0.50), 1.9, 12.0)
	Zone1ArtBuilder.add_night_lamp(z1, Vector3(115.0, 3.2, -16.5), Color(1.0, 0.82, 0.50), 1.9, 12.0)


static func _build_interior_staircase(block_a: Node3D, groups: Dictionary) -> void:
	var f0: Array = groups["f0"]
	var run_m := 6.0
	var len_m := sqrt(run_m * run_m + FLOOR_1_Y * FLOOR_1_Y)
	var pitch_deg := rad_to_deg(atan2(FLOOR_1_Y, run_m))

	var sm := MeshInstance3D.new()
	var pl := PlaneMesh.new()
	pl.size = Vector2(4.0, len_m)
	sm.mesh = pl
	sm.position = Vector3(76.5, FLOOR_1_Y * 0.5, -36.6)
	sm.rotation_degrees = Vector3(-pitch_deg, 0.0, 0.0)
	sm.material_override = PixelMaterialFactory.make_material(
		"res://assets/sprites/buildings_v2/stairs_block_a_granite_v2",
		Vector2(4.0 * PixelMaterialFactory.PX_PER_M_X / 128.0, len_m * PixelMaterialFactory.PX_PER_M_YZ / 128.0),
		0.0, 1.0, false, 4.25, false, 0.0
	)
	block_a.add_child(sm)
	f0.append(sm)

	var sb := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = Vector3(4.0, 0.28, len_m + 0.16)
	cs.shape = bx
	cs.position = Vector3(76.5, FLOOR_1_Y * 0.5 - 0.13, -36.6)
	cs.rotation_degrees = Vector3(-pitch_deg, 0.0, 0.0)
	sb.add_child(cs)
	block_a.add_child(sb)


static func _build_lau1_walkable_floor(block_a: Node3D, z1: Node3D, groups: Dictionary) -> void:
	var f1: Array = groups["f1"]
	var f1_caps: Array = groups["f1_caps"]
	var f2: Array = groups["f2"]
	var labels: Array = groups["labels"]

	Zone1ArtBuilder.add_static_box_collider(block_a, Vector3(76.5, 3.85, -17.45), Vector3(27.0, 0.30, 2.30))
	Zone1ArtBuilder.add_static_box_collider(block_a, Vector3(45.95, 3.85, -29.6), Vector3(57.1, 0.30, 22.0))
	Zone1ArtBuilder.add_static_box_collider(block_a, Vector3(107.05, 3.85, -29.6), Vector3(57.1, 0.30, 22.0))
	Zone1ArtBuilder.add_static_box_collider(block_a, Vector3(76.5, 3.85, -26.1), Vector3(4.0, 0.30, 15.0))
	Zone1ArtBuilder.add_static_box_collider(block_a, Vector3(76.5, 3.85, -40.1), Vector3(4.0, 0.30, 1.0))

	Zone1ArtBuilder.add_static_box_collider(block_a, Vector3(76.5, FLOOR_1_Y, -40.48), Vector3(118.2, 1.25, 0.24))
	Zone1ArtBuilder.add_static_box_collider(block_a, Vector3(17.52, FLOOR_1_Y, -29.6), Vector3(0.24, 1.25, 22.0))
	Zone1ArtBuilder.add_static_box_collider(block_a, Vector3(135.48, FLOOR_1_Y, -29.6), Vector3(0.24, 1.25, 22.0))
	Zone1ArtBuilder.add_static_box_collider(block_a, Vector3(65.1, FLOOR_1_Y, -16.42), Vector3(4.2, 1.25, 0.24))
	Zone1ArtBuilder.add_static_box_collider(block_a, Vector3(87.9, FLOOR_1_Y, -16.42), Vector3(4.2, 1.25, 0.24))
	Zone1ArtBuilder.add_static_box_collider(block_a, Vector3(63.12, FLOOR_1_Y, -17.45), Vector3(0.24, 1.25, 2.2))
	Zone1ArtBuilder.add_static_box_collider(block_a, Vector3(89.88, FLOOR_1_Y, -17.45), Vector3(0.24, 1.25, 2.2))
	Zone1ArtBuilder.add_static_box_collider(block_a, Vector3(74.38, FLOOR_1_Y, -36.6), Vector3(0.24, 1.25, 6.0))
	Zone1ArtBuilder.add_static_box_collider(block_a, Vector3(78.62, FLOOR_1_Y, -36.6), Vector3(0.24, 1.25, 6.0))

	f1.append(PixelMaterialFactory.make_ground_patch_metric(
		block_a, Vector3(76.5, 4.18, -17.45), Vector2(27.0, 2.30),
		"res://assets/sprites/tiles_v2/tile_courtyard_plaza_v2", Color.WHITE, false
	))
	f1.append(PixelMaterialFactory.make_ground_patch_metric(
		block_a, Vector3(76.5, 4.18, -26.1), Vector2(29.0, 15.0),
		"res://assets/sprites/tiles_v2/tile_adv_sidewalk_v2", Color(0.98, 0.95, 0.88), false
	))
	f1.append(PixelMaterialFactory.make_ground_patch_metric(
		block_a, Vector3(68.25, 4.18, -37.1), Vector2(12.5, 7.0),
		"res://assets/sprites/tiles_v2/tile_sanh_a_grey_v2", Color.WHITE, false
	))
	f1.append(PixelMaterialFactory.make_ground_patch_metric(
		block_a, Vector3(84.75, 4.18, -37.1), Vector2(12.5, 7.0),
		"res://assets/sprites/tiles_v2/tile_sanh_a_grey_v2", Color.WHITE, false
	))

	f1.append(PixelMaterialFactory.make_ground_patch_metric(
		block_a, Vector3(76.5, 4.21, -25.2),
		Vector2(256.0 / PixelMaterialFactory.PX_PER_M_X, 182.0 / PixelMaterialFactory.PX_PER_M_YZ),
		"res://assets/sprites/tiles_v2/tile_lobby_compass_v2", Color.WHITE, false
	))

	for ic in [
		Vector3(71.2, FLOOR_1_Y, -21.8), Vector3(81.8, FLOOR_1_Y, -21.8),
		Vector3(71.2, FLOOR_1_Y, -29.2), Vector3(81.8, FLOOR_1_Y, -29.2),
	]:
		f1.append(PixelMaterialFactory.make_column_metric(
			block_a, ic, 0.52, FLOOR_1_H,
			"res://assets/sprites/buildings_v2/wall_block_a_column_v2", true, 4.25, true
		))

	for bx in [65.4, 87.6]:
		for bz in [-23.8, -29.0]:
			f1.append(PixelMaterialFactory.make_upright_sprite_metric(
				block_a, Vector3(bx, 4.20, bz), "res://assets/sprites/props_v2/prop_bench_vnpt_v2", 0.0, false
			))

	f1.append(PixelMaterialFactory.make_upright_sprite_metric(
		block_a, Vector3(66.5, FLOOR_1_PROP_Y, -18.15), "res://assets/sprites/props_v2/prop_directory_board_v2", 0.0, false
	))

	for urn_x in [73.1, 79.9]:
		f1.append(PixelMaterialFactory.make_upright_sprite_metric(
			block_a, Vector3(urn_x, FLOOR_1_SURFACE_Y, -17.85), "res://assets/sprites/props_v2/prop_potted_urn_v2", 0.012, true
		))
		Zone1ArtBuilder.add_static_box_collider(block_a, Vector3(urn_x, FLOOR_1_Y, -17.85), Vector3(0.76, 1.2, 0.76))

	for lobby_bonsai_x in [73.2, 79.8]:
		f1.append(PixelMaterialFactory.make_upright_sprite_metric(
			block_a, Vector3(lobby_bonsai_x, FLOOR_1_SURFACE_Y, -28.6), "res://assets/sprites/props_v2/prop_bonsai_pot_v2", 0.012, false
		))

	for rail_seg in [[63.66, 0.76], [66.28, 2.24], [86.72, 2.24], [89.34, 0.76]]:
		f1.append(PixelMaterialFactory.make_wall_quad_metric(
			block_a, Vector3(float(rail_seg[0]), FLOOR_1_Y, -16.80), float(rail_seg[1]), 1.12,
			"res://assets/sprites/buildings_v2/wall_block_a_balustrade_v2",
			false, 4.25, 0.0, Color.WHITE, false, false
		))
	for side_x in [63.14, 89.86]:
		var side_rail := PixelMaterialFactory.make_floor_slice_metric(
			block_a, Vector3(side_x, FLOOR_1_Y, -17.61), Vector3(0.28, 1.12, 1.62),
			"res://assets/sprites/buildings_v2/wall_block_a_balustrade_v2", "",
			"res://assets/sprites/buildings_v2/wall_coping_cream_v2", false
		)
		f1.append_array(side_rail["walls"])
		f1.append_array(side_rail["caps"])

	var l1_elev_shaft := PixelMaterialFactory.make_floor_slice_metric(
		block_a, Vector3(69.2, FLOOR_1_Y, -35.6), Vector3(4.0, FLOOR_1_H - SLAB_CLEARANCE_M, 3.6),
		"res://assets/sprites/buildings_v2/pillar_block_a_cream_v2", "", "", true
	)
	f1.append_array(l1_elev_shaft["walls"])

	var l1_elev := PixelMaterialFactory.make_wall_quad_metric(
		block_a, Vector3(69.2, FLOOR_1_Y, -33.74), 3.33, FLOOR_1_H - SLAB_CLEARANCE_M,
		"res://assets/sprites/buildings_v2/wall_block_a_elevators_v2",
		false, 4.25, 0.25, Color.WHITE, false, false
	)
	f1.append(l1_elev)

	for lx_door in [68.4, 84.6]:
		var entry_wall := PixelMaterialFactory.make_floor_slice_metric(
			block_a, Vector3(lx_door, FLOOR_1_Y, -18.65), Vector3(6.66, FLOOR_1_H - SLAB_CLEARANCE_M, 0.36),
			"res://assets/sprites/buildings_v2/wall_block_a_lobby_glass_v2", "", "", true
		)
		f1.append_array(entry_wall["walls"])
	for corner_x in [64.035, 88.965]:
		var corner_pier := PixelMaterialFactory.make_floor_slice_metric(
			block_a, Vector3(corner_x, FLOOR_1_Y, -18.65), Vector3(2.07, FLOOR_1_H - SLAB_CLEARANCE_M, 0.36),
			"res://assets/sprites/buildings_v2/pillar_block_a_cream_v2", "", "", true
		)
		f1.append_array(corner_pier["walls"])

	for col_x in [64.6, 68.4, 72.2, 80.8, 84.6, 88.4]:
		f1.append(PixelMaterialFactory.make_column_metric(
			block_a, Vector3(col_x, FLOOR_1_Y, -16.8), 0.56, FLOOR_1_H,
			"res://assets/sprites/buildings_v2/wall_block_a_column_v2", true, 4.25, true
		))
		f2.append(PixelMaterialFactory.make_column_metric(
			block_a, Vector3(col_x, FLOOR_2_Y, -16.8), 0.54, 10.65,
			"res://assets/sprites/buildings_v2/wall_block_a_column_v2", false
		))

	for pen_spec in [[66.5, -16.72], [70.3, -16.80], [74.63, -16.72], [78.37, -16.80], [82.7, -16.72], [86.5, -16.80]]:
		f1.append(PixelMaterialFactory.make_upright_sprite_metric(
			block_a, Vector3(float(pen_spec[0]), 6.55, float(pen_spec[1])), "res://assets/sprites/props_v2/prop_festive_pennants_v2", 0.02, false
		))

	for w_span in [[21.0, 62.0], [91.0, 132.0]]:
		var wx0: float = w_span[0]
		var wx1: float = w_span[1]
		var ww := wx1 - wx0
		var wcx := (wx0 + wx1) * 0.5

		var office_blk := PixelMaterialFactory.make_floor_slice_metric(
			block_a, Vector3(wcx, FLOOR_1_Y, -26.6), Vector3(ww, FLOOR_1_H - SLAB_CLEARANCE_M, 16.0),
			"res://assets/sprites/buildings_v2/wall_block_a_upper_v2",
			"res://assets/sprites/tiles_v2/tile_adv_sidewalk_v2",
			"res://assets/sprites/tiles_v2/tile_greybox_campus_v2",
			true, Color.WHITE, Color(0.95, 0.92, 0.85), Color(0.85, 0.84, 0.82), 0.0
		)
		f1.append_array(office_blk["walls"])
		f1.append_array(office_blk["floors"])
		f1_caps.append_array(office_blk["caps"])

		f1.append(PixelMaterialFactory.make_ground_patch_metric(
			block_a, Vector3(wcx, 4.18, -37.6), Vector2(ww, 6.0),
			"res://assets/sprites/tiles_v2/tile_sanh_a_grey_v2", Color.WHITE, false
		))
		f1_caps.append(PixelMaterialFactory.make_ground_patch_metric(
			block_a, Vector3(wcx, 7.67, -37.6), Vector2(ww, 6.0),
			"res://assets/sprites/tiles_v2/tile_greybox_campus_v2", Color(0.85, 0.84, 0.82), true
		))

		var bal := PixelMaterialFactory.make_wall_quad_metric(
			block_a, Vector3(wcx, FLOOR_1_Y, -40.54), ww, 1.35,
			"res://assets/sprites/buildings_v2/wall_block_a_balustrade_v2",
			false, 4.25, 0.0, Color.WHITE, false, false
		)
		bal.rotation_degrees = Vector3(0.0, 180.0, 0.0)
		f1.append(bal)

		var l1_cornice := PixelMaterialFactory.make_floor_slice_metric(
			block_a, Vector3(wcx, 7.62, -18.22), Vector3(ww, 0.24, 0.34),
			"res://assets/sprites/buildings_v2/pillar_block_a_cream_v2", "",
			"res://assets/sprites/tiles_v2/tile_adv_sidewalk_v2", false
		)
		f1.append_array(l1_cornice["walls"])
		f1.append_array(l1_cornice["caps"])

	f1_caps.append(PixelMaterialFactory.make_ground_patch_metric(
		block_a, Vector3(76.5, 7.67, -29.6), Vector2(29.0, 22.0),
		"res://assets/sprites/tiles_v2/tile_greybox_campus_v2", Color(0.85, 0.84, 0.82), true
	))

	for apse_f1_spec in END_APSES:
		var af1 := PixelMaterialFactory.make_curved_prism_metric(
			block_a, Vector3(float(apse_f1_spec[0]), FLOOR_1_Y, APSE_Z_CENTER), 3.6, 11.0, FLOOR_1_H - SLAB_CLEARANCE_M,
			float(apse_f1_spec[1]), float(apse_f1_spec[2]), 14,
			"res://assets/sprites/buildings_v2/wall_block_a_upper_v2",
			"res://assets/sprites/tiles_v2/tile_greybox_campus_v2", true,
			Color.WHITE, Color(0.85, 0.84, 0.82), 0.0, true
		)
		f1.append_array(af1["walls"])
		f1_caps.append_array(af1["caps"])

	for bay_f1_x in STAIR_BAY_XS:
		var bf1 := PixelMaterialFactory.make_curved_prism_metric(
			block_a, Vector3(bay_f1_x, FLOOR_1_Y, STAIR_BAY_Z), 3.35, 2.45, FLOOR_1_H - SLAB_CLEARANCE_M,
			0.0, 180.0, 12,
			"res://assets/sprites/buildings_v2/wall_block_a_glass_stair_v2",
			"res://assets/sprites/tiles_v2/tile_greybox_campus_v2", true,
			Color.WHITE, Color(0.85, 0.84, 0.82), 0.0, true
		)
		f1.append_array(bf1["walls"])
		f1_caps.append_array(bf1["caps"])

	for ac_x in [24.5, 31.5, 45.0, 56.0, 98.0, 109.0, 124.0]:
		f1.append(PixelMaterialFactory.make_upright_sprite_metric(
			block_a, Vector3(ac_x, 4.4, -18.42), "res://assets/sprites/props_v2/prop_ac_unit_v2", 0.0, false
		))

	var letter_a := Label3D.new()
	letter_a.text = "A"
	letter_a.font_size = 140
	letter_a.pixel_size = 0.0085
	letter_a.modulate = Color(0.14, 0.16, 0.22)
	letter_a.position = Vector3(22.5, 5.2, -18.35)
	block_a.add_child(letter_a)
	labels.append(letter_a)

	for lx in [68.0, 76.5, 85.0]:
		Zone1ArtBuilder.add_night_lamp(z1, Vector3(lx, 7.2, -25.2), Color(1.0, 0.92, 0.76), 1.65, 11.5)


static func _build_upper_floors_and_roofs(block_a: Node3D, groups: Dictionary) -> void:
	var f2: Array = groups["f2"]
	var roof: Array = groups["roof"]

	for wing in [
		{"x0": 21.0, "x1": 34.4, "z_c": -29.6, "d": 22.0, "roof_h": 4.2},
		{"x0": 37.9, "x1": 62.0, "z_c": -29.6, "d": 22.0, "roof_h": 3.8},
		{"x0": 91.0, "x1": 115.1, "z_c": -29.6, "d": 22.0, "roof_h": 3.8},
		{"x0": 118.6, "x1": 132.0, "z_c": -29.6, "d": 22.0, "roof_h": 4.2},
	]:
		var wx0: float = wing["x0"]
		var wx1: float = wing["x1"]
		var w_w := wx1 - wx0
		var w_cx := (wx0 + wx1) * 0.5
		var w_zc := float(wing["z_c"])
		var w_d := float(wing["d"])

		var f25 := PixelMaterialFactory.make_floor_slice_metric(
			block_a, Vector3(w_cx, FLOOR_2_Y, w_zc), Vector3(w_w, 14.00, w_d),
			"res://assets/sprites/buildings_v2/wall_block_a_upper_v2",
			"", "res://assets/sprites/buildings_v2/roof_mansard_slate_v2",
			false, Color.WHITE, Color.WHITE, Color.WHITE, 0.0
		)
		f2.append_array(f25["walls"])
		roof.append_array(f25["caps"])

		var roof_cornice := PixelMaterialFactory.make_floor_slice_metric(
			block_a, Vector3(w_cx, 21.48, w_zc + w_d * 0.5 + 0.21), Vector3(w_w, 0.32, 0.32),
			"res://assets/sprites/buildings_v2/pillar_block_a_cream_v2", "",
			"res://assets/sprites/tiles_v2/tile_adv_sidewalk_v2", false
		)
		f2.append_array(roof_cornice["walls"])
		f2.append_array(roof_cornice["caps"])

		var loggia := PixelMaterialFactory.make_wall_quad_metric(
			block_a, Vector3(w_cx, 18.25, w_zc + w_d * 0.5 + 0.05), w_w, 1.35,
			"res://assets/sprites/buildings_v2/wall_block_a_balustrade_v2",
			false, 4.25, 0.0, Color.WHITE, false, false
		)
		f2.append(loggia)

		for ny in [FLOOR_2_Y, 11.25, 14.80]:
			var n_bal := PixelMaterialFactory.make_wall_quad_metric(
				block_a, Vector3(w_cx, ny, w_zc - w_d * 0.5 - 0.05), w_w, 1.35,
				"res://assets/sprites/buildings_v2/wall_block_a_balustrade_v2",
				false, 4.25, 0.0, Color.WHITE, false, false
			)
			n_bal.rotation_degrees = Vector3(0.0, 180.0, 0.0)
			f2.append(n_bal)

		var r_sl := PixelMaterialFactory.make_floor_slice_metric(
			block_a, Vector3(w_cx, 21.70, w_zc), Vector3(w_w - 0.6, float(wing["roof_h"]), w_d - 1.2),
			"res://assets/sprites/buildings_v2/roof_mansard_slate_v2",
			"", "res://assets/sprites/buildings_v2/roof_mansard_slate_v2",
			false, Color.WHITE, Color.WHITE, Color(0.86, 0.88, 0.94), 0.0
		)
		roof.append_array(r_sl["walls"])
		roof.append_array(r_sl["caps"])

	for gbx in STAIR_BAY_XS:
		var gf2 := PixelMaterialFactory.make_floor_slice_metric(
			block_a, Vector3(gbx, FLOOR_2_Y, APSE_Z_CENTER), Vector3(3.5, 14.00, 22.0),
			"res://assets/sprites/buildings_v2/wall_block_a_glass_stair_v2", "",
			"res://assets/sprites/buildings_v2/roof_mansard_slate_v2", false
		)
		f2.append_array(gf2["walls"])
		roof.append_array(gf2["caps"])

		var bay_hi := PixelMaterialFactory.make_curved_prism_metric(
			block_a, Vector3(gbx, FLOOR_2_Y, STAIR_BAY_Z), 3.35, 2.45, 14.00,
			0.0, 180.0, 12,
			"res://assets/sprites/buildings_v2/wall_block_a_glass_stair_v2",
			"res://assets/sprites/buildings_v2/roof_mansard_slate_v2", false
		)
		f2.append_array(bay_hi["walls"])
		roof.append_array(bay_hi["caps"])

		var bay_dome := PixelMaterialFactory.make_curved_prism_metric(
			block_a, Vector3(gbx, 21.70, STAIR_BAY_Z), 3.15, 2.25, 2.70,
			0.0, 180.0, 12,
			"res://assets/sprites/buildings_v2/roof_mansard_slate_v2",
			"res://assets/sprites/buildings_v2/roof_mansard_slate_v2", false,
			Color.WHITE, Color(0.86, 0.88, 0.94)
		)
		roof.append_array(bay_dome["walls"])
		roof.append_array(bay_dome["caps"])

	for apse_hi_spec in END_APSES:
		var ax_hi: float = apse_hi_spec[0]
		var a0_hi: float = apse_hi_spec[1]
		var a1_hi: float = apse_hi_spec[2]
		var apse_f2 := PixelMaterialFactory.make_curved_prism_metric(
			block_a, Vector3(ax_hi, FLOOR_2_Y, APSE_Z_CENTER), 3.6, 11.0, 14.00,
			a0_hi, a1_hi, 14,
			"res://assets/sprites/buildings_v2/wall_block_a_upper_v2",
			"res://assets/sprites/buildings_v2/roof_mansard_slate_v2", false
		)
		f2.append_array(apse_f2["walls"])
		roof.append_array(apse_f2["caps"])

		var apse_roof := PixelMaterialFactory.make_curved_prism_metric(
			block_a, Vector3(ax_hi, 21.70, APSE_Z_CENTER), 3.3, 10.4, 4.2,
			a0_hi, a1_hi, 14,
			"res://assets/sprites/buildings_v2/roof_mansard_slate_v2",
			"res://assets/sprites/buildings_v2/roof_mansard_slate_v2", false,
			Color.WHITE, Color(0.86, 0.88, 0.94)
		)
		roof.append_array(apse_roof["walls"])
		roof.append_array(apse_roof["caps"])

	var cp_f2 := PixelMaterialFactory.make_floor_slice_metric(
		block_a, Vector3(76.5, FLOOR_2_Y, -29.4), Vector3(29.0, 14.00, 21.6),
		"res://assets/sprites/buildings_v2/wall_block_a_upper_v2", "",
		"res://assets/sprites/buildings_v2/roof_mansard_slate_v2", false
	)
	f2.append_array(cp_f2["walls"])
	roof.append_array(cp_f2["caps"])

	var portico_hi := PixelMaterialFactory.make_wall_quad_metric(
		block_a, Vector3(76.5, FLOOR_2_Y, -18.52), 24.0, UPPER_STORIES_H,
		"res://assets/sprites/buildings_v2/wall_block_a_portico_v2",
		false, 4.25, 0.0, Color.WHITE, true, true
	)
	var phi_mat := portico_hi.material_override as ShaderMaterial
	if phi_mat:
		phi_mat.set_shader_parameter("uv_scale", Vector2(1.0, UPPER_STORIES_H / PORTICO_TOTAL_H))
		phi_mat.set_shader_parameter("uv_offset", Vector2(0.0, 0.0))
	f2.append(portico_hi)

	var ent := PixelMaterialFactory.make_floor_slice_metric(
		block_a, Vector3(76.5, 18.35, -17.30), Vector3(26.5, 3.35, 2.20),
		"res://assets/sprites/buildings_v2/wall_block_a_upper_v2", "",
		"res://assets/sprites/buildings_v2/roof_mansard_slate_v2", false
	)
	roof.append_array(ent["walls"])
	roof.append_array(ent["caps"])

	var dome := PixelMaterialFactory.make_floor_slice_metric(
		block_a, Vector3(76.5, 21.70, -28.0), Vector3(27.5, 5.50, 21.0),
		"res://assets/sprites/buildings_v2/roof_mansard_slate_v2", "",
		"res://assets/sprites/buildings_v2/roof_mansard_slate_v2",
		false, Color.WHITE, Color.WHITE, Color(0.84, 0.87, 0.94), 0.0
	)
	roof.append_array(dome["walls"])
	roof.append_array(dome["caps"])
