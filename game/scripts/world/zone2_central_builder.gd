extends RefCounted
class_name Zone2CentralBuilder

const BLOCK_B_X0 := 33.6
const BLOCK_B_X1 := 129.6
const BLOCK_B_Z0 := -99.0
const BLOCK_B_Z1 := -67.1
const BLOCK_B_H := 26.8
const BLOCK_B_GF_H := 4.0

const BLOCK_C_X0 := 101.7
const BLOCK_C_X1 := 161.3
const BLOCK_C_Z0 := -67.08
const BLOCK_C_Z1 := -43.7
const BLOCK_C_H := 39.5
const BLOCK_C_GF_H := 4.0

const LINK_AC_X0 := 111.0
const LINK_AC_X1 := 123.5
const LINK_AC_Z0 := -43.62
const LINK_AC_Z1 := -40.68
const LINK_AC_H := 7.8
const LINK_AC_GF_H := 4.0

const SANH_B_PLINTH_H := 0.45
const SANH_B_RAMP_WIDTH_M := 5.0
const SANH_B_RAMP_LEN_M := 1.30
const SANH_B_RAMP_PITCH_DEG := 20.2
const SANH_B_RAMP_Z := -63.48
const SANH_B_RAMP_THICK_M := 0.16
const SAVE_STAR_FRAMES := 4


static func build_zone2(parent: Node3D, occlusion: BuildingOcclusionController) -> Dictionary:
	var z2 := Node3D.new()
	z2.name = "Zone2CentralCampus"
	parent.add_child(z2)

	_build_central_parking(z2)
	var save_star_mat := _build_block_b_and_sanh_b(z2, occlusion)
	_build_block_c_and_canteen(z2, occlusion)
	_build_link_a_c(z2, occlusion)
	_build_bc_covered_walkway(z2)

	PixelLeafParticles3D.spawn(z2, Vector3(42.0, 5.2, -52.0), Vector3(6.0, 0.7, 4.0), 16)
	PixelLeafParticles3D.spawn(z2, Vector3(148.0, 5.2, -32.0), Vector3(5.5, 0.7, 4.0), 16)

	return {"save_star_mat": save_star_mat}


static func _create_building_root(
	parent: Node3D,
	id: String,
	x0: float,
	x1: float,
	z0: float,
	z1: float,
	height_m: float
) -> Node3D:
	var node := Node3D.new()
	node.name = id
	node.position = Vector3((x0 + x1) * 0.5, 0.0, (z0 + z1) * 0.5)
	node.add_to_group("harness_building")
	node.set_meta("building_id", id)
	node.set_meta("width_m", x1 - x0)
	node.set_meta("depth_m", z1 - z0)
	node.set_meta("height_m", height_m)
	node.set_meta("bbox_x_min", x0)
	node.set_meta("bbox_x_max", x1)
	node.set_meta("bbox_z_min", z0)
	node.set_meta("bbox_z_max", z1)
	parent.add_child(node)
	return node


static func _build_central_parking(z2: Node3D) -> void:
	for stall_z in [-48.2, -59.2]:
		PixelMaterialFactory.make_ground_patch_metric(
			z2, Vector3(58.0, 0.03, stall_z), Vector2(72.0, 2.40),
			"res://assets/sprites/tiles_v2/tile_parking_stall_white_v2"
		)

	PixelMaterialFactory.make_puddle(z2, Vector3(38.0, 0.06, -54.0), Vector2(4.0, 2.4), true)
	PixelMaterialFactory.make_puddle(z2, Vector3(68.0, 0.06, -55.2), Vector2(4.4, 2.6), true)
	Zone1ArtBuilder.add_interactable(z2, Vector3(38.0, 0.0, -54.0), "SPEAKER_NARRATOR", "narrator", "", ["OBJ_PARKING_PUDDLE_1", "OBJ_PARKING_PUDDLE_2"], 2.4)

	var leaf_sz := Vector2(64.0 / PixelMaterialFactory.PX_PER_M_X, 48.0 / PixelMaterialFactory.PX_PER_M_YZ)
	for lf in [
		Vector3(24.0, 0.06, -46.0), Vector3(52.0, 0.06, -53.8), Vector3(84.0, 0.06, -54.2),
		Vector3(96.0, 0.06, -47.5), Vector3(31.0, 0.06, -63.0),
	]:
		PixelMaterialFactory.make_ground_patch_metric(z2, lf, leaf_sz, "res://assets/sprites/props_v2/prop_leaf_scatter_v2")

	for row_spec in [
		{"z": -47.8, "xs": [24.0, 28.0, 32.0, 44.0, 48.0, 52.0, 64.0, 68.0, 72.0, 84.0, 88.0]},
		{"z": -58.8, "xs": [24.0, 28.0, 32.0, 46.0, 50.0, 54.0, 76.0, 80.0, 84.0, 92.0]},
	]:
		var rz: float = row_spec["z"]
		var xs: Array = row_spec["xs"]
		for idx in range(xs.size()):
			var mx := float(xs[idx])
			var z_stagger := rz + (0.08 if idx % 2 == 1 else 0.0)
			PixelMaterialFactory.make_upright_sprite_metric(
				z2, Vector3(mx, 0.035, z_stagger), "res://assets/sprites/props_v2/prop_motorbike_v2", 0.0, true
			)
			Zone1ArtBuilder.add_static_box_collider(z2, Vector3(mx, 0.0, z_stagger), Vector3(1.5, 1.1, 0.7))

	for rx in [22.0, 42.0, 62.0, 82.0]:
		PixelMaterialFactory.make_upright_sprite_metric(
			z2, Vector3(rx, 0.035, -53.0), "res://assets/sprites/props_v2/prop_bollard_red_v2", 0.0, true
		)
	for tx in [20.5, 98.5]:
		for tz in [-48.5, -59.5]:
			PixelMaterialFactory.make_upright_sprite_metric(
				z2, Vector3(tx, 0.035, tz), "res://assets/sprites/props_v2/prop_tree_courtyard_v2", 0.04, true
			)
	for lp_x in [30.0, 58.0, 86.0]:
		var lp := Vector3(lp_x, 0.035, -52.2)
		PixelMaterialFactory.make_upright_sprite_metric(
			z2, lp, "res://assets/sprites/props_v2/prop_lamp_post_v2", 0.0, true, false, 2.2
		)
		Zone1ArtBuilder.add_night_lamp(z2, lp + Vector3(0.0, 3.6, 0.5), Color(1.0, 0.84, 0.52), 1.8, 12.0)


static func _build_block_b_and_sanh_b(z2: Node3D, occlusion: BuildingOcclusionController) -> ShaderMaterial:
	var w_m := BLOCK_B_X1 - BLOCK_B_X0
	var d_m := BLOCK_B_Z1 - BLOCK_B_Z0
	var cx := (BLOCK_B_X0 + BLOCK_B_X1) * 0.5
	var cz := (BLOCK_B_Z0 + BLOCK_B_Z1) * 0.5
	var bnode := _create_building_root(z2, "bldg_block_b", BLOCK_B_X0, BLOCK_B_X1, BLOCK_B_Z0, BLOCK_B_Z1, BLOCK_B_H)

	var gf := PixelMaterialFactory.make_open_colonnade_floor_metric(
		bnode, Vector3.ZERO, Vector3(w_m, BLOCK_B_GF_H, d_m),
		"res://assets/sprites/buildings_v2/pillar_sanh_b_white_v2",
		"res://assets/sprites/tiles_v2/tile_sanh_b_marble_v2",
		"res://assets/sprites/tiles_v2/tile_greybox_campus_v2",
		0.72, 6.8, true, Color.WHITE, Color.WHITE, Color(0.86, 0.86, 0.88)
	)
	var f0: Array = gf["walls"] + gf["floors"]
	var f0_caps: Array = gf["caps"]

	var b_core := PixelMaterialFactory.make_floor_slice_metric(
		bnode, Vector3(0.0, 0.0, -2.5), Vector3(14.0, BLOCK_B_GF_H - 0.08, 10.0),
		"res://assets/sprites/buildings_v2/pillar_block_a_cream_v2", "", "", true
	)
	f0.append_array(b_core["walls"])

	var b_elev := PixelMaterialFactory.make_wall_quad_metric(
		bnode, Vector3(0.0, 0.0, 2.58), 3.33, BLOCK_B_GF_H - 0.12,
		"res://assets/sprites/buildings_v2/wall_block_a_elevators_v2",
		false, 4.25, 0.25, Color.WHITE, false, false
	)
	f0.append(b_elev)

	var pepsi := PixelMaterialFactory.make_upright_sprite_metric(
		bnode, Vector3(-4.2, 0.085, 3.15), "res://assets/sprites/props_v2/prop_pepsi_vending_v2", 0.0, true, false, 1.35
	)
	f0.append(pepsi)
	Zone1ArtBuilder.add_static_box_collider(bnode, Vector3(-4.2, 0.0, 3.15), Vector3(1.0, 2.1, 0.85))
	Zone1ArtBuilder.add_interactable(z2, Vector3(cx - 4.2, 0.0, cz + 3.9), "SPEAKER_NARRATOR", "narrator", "", ["OBJ_PEPSI_1", "OBJ_PEPSI_2"], 1.9)
	Zone1ArtBuilder.add_night_lamp(z2, Vector3(cx - 4.2, 1.8, cz + 3.8), Color(0.38, 0.86, 1.0), 1.9, 8.5)

	for rx in [-39.0, -29.0, -19.0, -9.0, 9.0, 19.0, 29.0, 39.0]:
		for rz in [-9.0, 0.0, 8.5]:
			if absf(rx) < 10.0 and rz < 3.5:
				continue
			var int_p := PixelMaterialFactory.make_floor_slice_metric(
				bnode, Vector3(rx, 0.0, rz), Vector3(0.72, BLOCK_B_GF_H, 0.72),
				"res://assets/sprites/buildings_v2/pillar_sanh_b_white_v2", "", "", true,
				Color.WHITE, Color.WHITE, Color.WHITE, 0.35
			)
			f0.append_array(int_p["walls"])

	for rx in [-34.0, -24.0, -14.0, 14.0, 24.0, 34.0]:
		for rz in [-6.0, 2.5, 10.5]:
			f0.append(PixelMaterialFactory.make_upright_sprite_metric(
				bnode, Vector3(rx, 0.085, rz), "res://assets/sprites/props_v2/prop_sanh_b_table_v2", 0.0, false
			))
			Zone1ArtBuilder.add_static_box_collider(bnode, Vector3(rx, 0.0, rz), Vector3(2.1, 0.9, 1.1))
	Zone1ArtBuilder.add_interactable(z2, Vector3(cx - 14.0, 0.0, cz + 10.5), "SPEAKER_NARRATOR", "narrator", "", ["OBJ_SANHB_TABLES_1", "OBJ_SANHB_TABLES_2"], 2.2)

	for bx_pot in [-42.0, -22.0, 22.0, 42.0]:
		f0.append(PixelMaterialFactory.make_upright_sprite_metric(
			bnode, Vector3(bx_pot, 0.085, 14.4), "res://assets/sprites/props_v2/prop_bonsai_pot_v2", 0.012, false
		))

	for sl_x in [-30.0, -10.0, 10.0, 30.0]:
		Zone1ArtBuilder.add_night_lamp(z2, Vector3(cx + sl_x, 3.5, cz + 6.0), Color(1.0, 0.94, 0.80), 1.65, 13.0)
		Zone1ArtBuilder.add_night_lamp(z2, Vector3(cx + sl_x, 3.5, cz - 6.0), Color(1.0, 0.94, 0.80), 1.55, 12.5)

	var up := PixelMaterialFactory.make_floor_slice_metric(
		bnode, Vector3(0.0, BLOCK_B_GF_H, 0.0), Vector3(w_m, BLOCK_B_H - BLOCK_B_GF_H, d_m),
		"res://assets/sprites/buildings_v2/wall_block_b_upper_v2", "",
		"res://assets/sprites/buildings_v2/roof_greybox_v2", false,
		Color.WHITE, Color.WHITE, Color(0.84, 0.86, 0.90), 0.0
	)
	var f1: Array = up["walls"]
	var roof: Array = up["caps"]

	var lbl := Label3D.new()
	lbl.text = "B"
	lbl.font_size = 136
	lbl.pixel_size = 0.0085
	lbl.modulate = Color(0.16, 0.24, 0.36)
	lbl.position = Vector3(-43.0, 5.4, d_m * 0.5 + 0.14)
	bnode.add_child(lbl)

	if occlusion:
		occlusion.register_building(
			"bldg_block_b", BLOCK_B_X0, BLOCK_B_X1, BLOCK_B_Z0, BLOCK_B_Z1, BLOCK_B_H,
			[0.0, BLOCK_B_GF_H],
			{0: f0, 1: f1},
			{0: f0_caps, 1: []},
			roof,
			[lbl]
		)

	PixelMaterialFactory.make_box_metric(
		z2, Vector3(72.0, 0.0, -65.5), Vector3(58.0, SANH_B_PLINTH_H, 2.8),
		"res://assets/sprites/buildings_v2/wall_coping_cream_v2",
		"res://assets/sprites/tiles_v2/tile_sanh_b_marble_v2",
		true, false, 4.25
	)
	var marble_sz := PixelMaterialFactory.get_albedo_size("res://assets/sprites/tiles_v2/tile_sanh_b_marble_v2")
	for ramp_x in [58.0, 81.6]:
		var ramp_m := MeshInstance3D.new()
		var rp := PlaneMesh.new()
		rp.size = Vector2(SANH_B_RAMP_WIDTH_M, SANH_B_RAMP_LEN_M)
		ramp_m.mesh = rp
		ramp_m.position = Vector3(ramp_x, SANH_B_PLINTH_H * 0.5, SANH_B_RAMP_Z)
		ramp_m.rotation_degrees = Vector3(SANH_B_RAMP_PITCH_DEG, 0.0, 0.0)
		ramp_m.material_override = PixelMaterialFactory.make_material(
			"res://assets/sprites/tiles_v2/tile_sanh_b_marble_v2",
			Vector2(SANH_B_RAMP_WIDTH_M * PixelMaterialFactory.PX_PER_M_X / marble_sz.x, SANH_B_RAMP_LEN_M * PixelMaterialFactory.PX_PER_M_YZ / marble_sz.y),
			0.0, 1.0, false, 4.25, false, 0.0
		)
		z2.add_child(ramp_m)
		var rb := StaticBody3D.new()
		var rcs := CollisionShape3D.new()
		var rbx := BoxShape3D.new()
		rbx.size = Vector3(SANH_B_RAMP_WIDTH_M, SANH_B_RAMP_THICK_M, SANH_B_RAMP_LEN_M + 0.06)
		rcs.shape = rbx
		rcs.position = Vector3(ramp_x, SANH_B_PLINTH_H * 0.5 - SANH_B_RAMP_THICK_M * 0.5, SANH_B_RAMP_Z)
		rcs.rotation_degrees = Vector3(SANH_B_RAMP_PITCH_DEG, 0.0, 0.0)
		rb.add_child(rcs)
		z2.add_child(rb)

	var star := PixelMaterialFactory.make_upright_prop(
		z2, Vector3(81.6, SANH_B_PLINTH_H + 0.35, -65.2), "res://assets/sprites/props_v2/prop_save_star_v2", 16.0, 16.0, 0.0, false
	)
	var star_mat := star.material_override as ShaderMaterial
	if star_mat:
		star_mat.set_shader_parameter("uv_scale", Vector2(1.0 / float(SAVE_STAR_FRAMES), 1.0))
		star_mat.set_shader_parameter("emissive_energy", 1.55)
	Zone1ArtBuilder.add_interactable(z2, Vector3(81.6, SANH_B_PLINTH_H, -65.2), "SPEAKER_NARRATOR", "narrator", "", ["OBJ_SAVE_SANHB_1", "OBJ_SAVE_SANHB_2"], 1.9, 0, "", true)
	Zone1ArtBuilder.add_night_lamp(z2, Vector3(81.6, 1.9, -65.0), Color(1.0, 0.88, 0.44), 1.75, 7.5)
	return star_mat


static func _build_block_c_and_canteen(z2: Node3D, occlusion: BuildingOcclusionController) -> void:
	var w_m := BLOCK_C_X1 - BLOCK_C_X0
	var d_m := BLOCK_C_Z1 - BLOCK_C_Z0
	var cx := (BLOCK_C_X0 + BLOCK_C_X1) * 0.5
	var cz := (BLOCK_C_Z0 + BLOCK_C_Z1) * 0.5
	var cnode := _create_building_root(z2, "bldg_block_c", BLOCK_C_X0, BLOCK_C_X1, BLOCK_C_Z0, BLOCK_C_Z1, BLOCK_C_H)

	var gf := PixelMaterialFactory.make_open_colonnade_floor_metric(
		cnode, Vector3.ZERO, Vector3(w_m, BLOCK_C_GF_H, d_m),
		"res://assets/sprites/buildings_v2/pillar_sanh_b_white_v2",
		"res://assets/sprites/tiles_v2/tile_canteen_floor_v2",
		"res://assets/sprites/tiles_v2/tile_greybox_campus_v2",
		0.70, 7.2, true, Color(0.98, 0.94, 0.88), Color.WHITE, Color(0.85, 0.85, 0.88)
	)
	var f0: Array = gf["walls"] + gf["floors"]
	var f0_caps: Array = gf["caps"]

	for col_x in [-18.0, -11.8, 11.8, 18.0]:
		f0.append(PixelMaterialFactory.make_column_metric(
			cnode, Vector3(col_x, 0.0, 6.8), 0.44, BLOCK_C_GF_H,
			"res://assets/sprites/buildings_v2/wall_block_a_column_v2", false, 4.25, true
		))

	var c_core := PixelMaterialFactory.make_floor_slice_metric(
		cnode, Vector3(0.0, 0.0, -1.2), Vector3(32.0, BLOCK_C_GF_H - 0.08, 9.6),
		"res://assets/sprites/buildings_v2/wall_block_a_mint_classroom_v2", "", "", true
	)
	f0.append_array(c_core["walls"])

	f0.append(PixelMaterialFactory.make_wall_quad_metric(
		cnode, Vector3(-7.5, 0.0, 3.68), 6.67, BLOCK_C_GF_H - 0.12,
		"res://assets/sprites/buildings_v2/wall_block_c_counter_v2",
		false, 4.25, 0.2, Color.WHITE, false, false
	))
	f0.append(PixelMaterialFactory.make_wall_quad_metric(
		cnode, Vector3(7.5, 0.0, 3.68), 6.67, BLOCK_C_GF_H - 0.12,
		"res://assets/sprites/buildings_v2/wall_block_c_minimart_v2",
		false, 4.25, 0.2, Color.WHITE, false, false
	))

	var rear_arches := PixelMaterialFactory.make_wall_quad_metric(
		cnode, Vector3(0.0, 0.0, -6.08), 10.0, BLOCK_C_GF_H - 0.12,
		"res://assets/sprites/buildings_v2/wall_block_c_arches_v2",
		false, 4.25, 0.2, Color.WHITE, false, false
	)
	rear_arches.rotation_degrees = Vector3(0.0, 180.0, 0.0)
	f0.append(rear_arches)

	f0.append(PixelMaterialFactory.make_upright_sprite_metric(
		cnode, Vector3(1.8, 0.085, 4.05), "res://assets/sprites/props_v2/prop_lockers_12_v2", 0.0, false
	))
	Zone1ArtBuilder.add_static_box_collider(cnode, Vector3(1.8, 0.0, 4.05), Vector3(1.4, 2.0, 0.6))
	Zone1ArtBuilder.add_interactable(z2, Vector3(cx + 1.8, 0.0, cz + 4.8), "SPEAKER_NARRATOR", "narrator", "", ["OBJ_LOCKERS_1", "OBJ_LOCKERS_2"], 2.0)

	f0.append(PixelMaterialFactory.make_upright_sprite_metric(
		cnode, Vector3(-1.8, 0.085, 4.05), "res://assets/sprites/props_v2/prop_bonsai_pot_v2", 0.012, false
	))

	for tx in [-21.0, -13.0, -5.0, 3.0, 11.0, 19.0]:
		f0.append(PixelMaterialFactory.make_upright_sprite_metric(
			cnode, Vector3(tx, 0.085, 8.2), "res://assets/sprites/props_v2/prop_canteen_green_table_v2", 0.0, false
		))
		Zone1ArtBuilder.add_static_box_collider(cnode, Vector3(tx, 0.0, 8.2), Vector3(1.4, 0.9, 0.9))

	for cl_x in [-16.0, 0.0, 16.0]:
		Zone1ArtBuilder.add_night_lamp(z2, Vector3(cx + cl_x, 3.5, cz + 6.5), Color(1.0, 0.90, 0.72), 1.7, 12.0)

	var up := PixelMaterialFactory.make_floor_slice_metric(
		cnode, Vector3(0.0, BLOCK_C_GF_H, 0.0), Vector3(w_m, BLOCK_C_H - BLOCK_C_GF_H, d_m),
		"res://assets/sprites/buildings_v2/wall_block_c_tower_v2", "",
		"res://assets/sprites/buildings_v2/roof_greybox_v2", false,
		Color.WHITE, Color.WHITE, Color(0.76, 0.46, 0.34), 0.0
	)
	var f1: Array = up["walls"]
	var roof: Array = up["caps"]

	var sw_curve := PixelMaterialFactory.make_curved_prism_metric(
		cnode, Vector3(-w_m * 0.5 + 2.6, BLOCK_C_GF_H, d_m * 0.5 - 2.6), 2.8, 2.8, BLOCK_C_H - BLOCK_C_GF_H,
		90.0, 180.0, 10,
		"res://assets/sprites/buildings_v2/wall_block_c_tower_v2",
		"res://assets/sprites/buildings_v2/roof_greybox_v2", false,
		Color.WHITE, Color(0.76, 0.46, 0.34)
	)
	f1.append_array(sw_curve["walls"])
	roof.append_array(sw_curve["caps"])

	var lbl := Label3D.new()
	lbl.text = "C"
	lbl.font_size = 136
	lbl.pixel_size = 0.0085
	lbl.modulate = Color(0.16, 0.28, 0.42)
	lbl.position = Vector3(-24.0, 5.6, d_m * 0.5 + 0.14)
	cnode.add_child(lbl)

	if occlusion:
		occlusion.register_building(
			"bldg_block_c", BLOCK_C_X0, BLOCK_C_X1, BLOCK_C_Z0, BLOCK_C_Z1, BLOCK_C_H,
			[0.0, BLOCK_C_GF_H],
			{0: f0, 1: f1},
			{0: f0_caps, 1: []},
			roof,
			[lbl]
		)

	PixelMaterialFactory.make_ground_patch_metric(
		z2, Vector3(149.0, 0.03, -32.2), Vector2(24.0, 22.4),
		"res://assets/sprites/tiles_v2/tile_canteen_patio_v2"
	)

	PixelMaterialFactory.make_upright_sprite_metric(
		z2, Vector3(142.5, 0.035, -39.5), "res://assets/sprites/props_v2/prop_kebab_cart_v2", 0.0, true, false, 1.25
	)
	Zone1ArtBuilder.add_static_box_collider(z2, Vector3(142.5, 0.0, -39.5), Vector3(1.8, 1.8, 1.1))
	Zone1ArtBuilder.add_night_lamp(z2, Vector3(142.5, 2.4, -38.6), Color(1.0, 0.80, 0.42), 1.85, 9.5)

	for umb_pos in [
		Vector3(142.0, 0.035, -32.0), Vector3(149.5, 0.035, -32.0),
		Vector3(156.5, 0.035, -32.0), Vector3(145.5, 0.035, -25.5), Vector3(154.0, 0.035, -25.5),
	]:
		PixelMaterialFactory.make_upright_sprite_metric(
			z2, umb_pos, "res://assets/sprites/props_v2/prop_umbrella_red_v2", 0.015, true
		)
		PixelMaterialFactory.make_upright_sprite_metric(
			z2, umb_pos + Vector3(0.0, 0.0, 0.95), "res://assets/sprites/props_v2/prop_canteen_green_table_v2", 0.0, false
		)
		Zone1ArtBuilder.add_static_box_collider(z2, umb_pos, Vector3(0.7, 2.0, 0.7))

	PixelMaterialFactory.make_upright_sprite_metric(
		z2, Vector3(139.2, 0.035, -34.2), "res://assets/sprites/props_v2/prop_campus_cat_v2", 0.0, true
	)
	Zone1ArtBuilder.add_interactable(
		z2, Vector3(139.2, 0.0, -34.2), "SPEAKER_CAT", "cat",
		"res://assets/sprites/portraits/portrait_cat.png", ["NPC_CAT_1", "NPC_CAT_2"], 1.8, 1, "pet_campus_cat"
	)

	for pot_pos in [Vector3(138.8, 0.035, -36.5), Vector3(159.2, 0.035, -38.5), Vector3(159.2, 0.035, -24.0)]:
		PixelMaterialFactory.make_upright_sprite_metric(
			z2, pot_pos, "res://assets/sprites/props_v2/prop_bonsai_pot_v2", 0.012, true
		)


static func _build_link_a_c(z2: Node3D, occlusion: BuildingOcclusionController) -> void:
	var w_m := LINK_AC_X1 - LINK_AC_X0
	var d_m := LINK_AC_Z1 - LINK_AC_Z0
	var lnode := _create_building_root(z2, "bldg_link_a_c", LINK_AC_X0, LINK_AC_X1, LINK_AC_Z0, LINK_AC_Z1, LINK_AC_H)

	var gf := PixelMaterialFactory.make_open_colonnade_floor_metric(
		lnode, Vector3.ZERO, Vector3(w_m, LINK_AC_GF_H, d_m),
		"res://assets/sprites/buildings_v2/pillar_sanh_b_white_v2", "",
		"res://assets/sprites/tiles_v2/tile_greybox_campus_v2",
		0.64, 10.0, false, Color.WHITE, Color.WHITE, Color(0.86, 0.86, 0.88)
	)
	var up := PixelMaterialFactory.make_floor_slice_metric(
		lnode, Vector3(0.0, LINK_AC_GF_H, 0.0), Vector3(w_m, LINK_AC_H - LINK_AC_GF_H, d_m),
		"res://assets/sprites/buildings_v2/wall_link_ac_skybridge_v2", "",
		"res://assets/sprites/buildings_v2/roof_greybox_v2", false,
		Color.WHITE, Color.WHITE, Color(0.80, 0.82, 0.86), 0.0
	)
	if occlusion:
		occlusion.register_building(
			"bldg_link_a_c", LINK_AC_X0, LINK_AC_X1, LINK_AC_Z0, LINK_AC_Z1, LINK_AC_H,
			[0.0, LINK_AC_GF_H],
			{0: gf["walls"], 1: up["walls"]},
			{0: gf["caps"], 1: []},
			up["caps"]
		)


static func _build_bc_covered_walkway(z2: Node3D) -> void:
	PixelMaterialFactory.make_ground_patch_metric(
		z2, Vector3(136.5, 0.03, -71.5), Vector2(12.0, 7.0),
		"res://assets/sprites/tiles_v2/tile_adv_sidewalk_v2"
	)
	PixelMaterialFactory.make_ground_patch_metric(
		z2, Vector3(136.5, 3.65, -71.5), Vector2(12.0, 6.2),
		"res://assets/sprites/buildings_v2/canopy_bc_ribbed_v2", Color.WHITE, true
	)
	for px in [131.0, 136.5, 142.0]:
		for pz in [-68.8, -74.2]:
			PixelMaterialFactory.make_floor_slice_metric(
				z2, Vector3(px, 0.0, pz), Vector3(0.32, 3.62, 0.32),
				"res://assets/sprites/buildings_v2/pillar_sanh_b_white_v2", "", "", true
			)
	for tx in [133.5, 139.5]:
		for tz in [-70.2, -72.8]:
			PixelMaterialFactory.make_upright_sprite_metric(
				z2, Vector3(tx, 0.035, tz), "res://assets/sprites/props_v2/prop_canteen_green_table_v2", 0.0, false
			)
			Zone1ArtBuilder.add_static_box_collider(z2, Vector3(tx, 0.0, tz), Vector3(1.4, 0.9, 0.9))
