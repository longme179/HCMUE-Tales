extends RefCounted
class_name Zone1ArtBuilder

const FENCE_PILLAR_Z_OFFSET_M := 0.04
const CAR_COLLIDER_SIZE := Vector3(3.6, 1.8, 1.5)


static func add_night_lamp(parent: Node3D, pos: Vector3, col: Color, energy: float, rng: float) -> OmniLight3D:
	return _add_night_lamp(parent, pos, col, energy, rng)


static func add_static_box_collider(parent: Node3D, center_base: Vector3, size_xyz: Vector3) -> void:
	_add_static_box_collider(parent, center_base, size_xyz)


static func add_interactable(
	parent: Node3D,
	pos: Vector3,
	spk: String,
	voice: String,
	portrait: String,
	keys: Array[String],
	radius: float = 1.6,
	emp: int = 0,
	flag: String = "",
	is_save: bool = false
) -> void:
	_add_interactable(parent, pos, spk, voice, portrait, keys, radius, emp, flag, is_save)


static func _add_night_lamp(parent: Node3D, pos: Vector3, col: Color, energy: float, rng: float) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.position = pos
	l.light_color = col
	l.light_energy = 0.0
	l.omni_range = rng
	l.omni_attenuation = 1.6
	l.shadow_enabled = false
	l.visible = false
	l.set_meta("base_energy", energy)
	l.add_to_group("campus_night_lights")
	parent.add_child(l)
	return l


static func _add_interactable(parent: Node3D, pos: Vector3, spk: String, voice: String, portrait: String, keys: Array[String], radius: float = 1.6, emp: int = 0, flag: String = "", is_save: bool = false) -> void:
	var inter := Interactable3D.new()
	inter.position = pos
	inter.setup(spk, voice, portrait, keys, radius, emp, flag, is_save)
	parent.add_child(inter)


static func _add_static_box_collider(parent: Node3D, center_base: Vector3, size_xyz: Vector3) -> void:
	var sb := StaticBody3D.new()
	sb.position = center_base
	var cs := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = size_xyz
	cs.shape = bx
	cs.position = Vector3(0.0, size_xyz.y * 0.5, 0.0)
	sb.add_child(cs)
	parent.add_child(sb)


static func build_zone1(parent: Node3D, occlusion: BuildingOcclusionController) -> void:
	var z1 := Node3D.new()
	z1.name = "Zone1SeaOfStars"
	parent.add_child(z1)

	# =========================================================================
	# 1. CLEAN NON-FIGHTING GROUND ELEVATION TIERS (0.00 / 0.03 / 0.06 / 0.09m!)
	# =========================================================================
	# TIER 0 (Y = 0.000m): Strictly non-overlapping base terrains!
	# 280 An Duong Vuong Street Asphalt (Z = +4.2..+24.0m)
	PixelMaterialFactory.make_ground_patch_metric(
		z1, Vector3(78.0, 0.0, 14.1), Vector2(212.0, 19.8),
		"res://assets/sprites/tiles_v2/tile_adv_asphalt_v2"
	)
	# 280 ADV 4.2m-Wide Terrazzo Sidewalk (Z = 0.0..+4.2m — meets asphalt cleanly at Z = 4.2m!)
	PixelMaterialFactory.make_ground_patch_metric(
		z1, Vector3(78.0, 0.0, 2.1), Vector2(212.0, 4.2),
		"res://assets/sprites/tiles_v2/tile_adv_sidewalk_v2"
	)
	# Campus Front Yard & West Spine Base Drive (Z = 0.0..-54.0m — meets greybox cleanly at Z = -54.0m!)
	PixelMaterialFactory.make_ground_patch_metric(
		z1, Vector3(76.0, 0.0, -27.0), Vector2(184.0, 54.0),
		"res://assets/sprites/tiles_v2/tile_campus_drive_v2"
	)

	# TIER 1 (Y = 0.030m): Strictly non-overlapping road markings, courtyard plazas & sidewalks!
	# Zebra Crosswalk outside Bookshop / West edge of Gate 2 (Z = 5.0..14.0m)
	PixelMaterialFactory.make_ground_patch_metric(
		z1, Vector3(7.0, 0.03, 9.5), Vector2(7.0, 9.0),
		"res://assets/sprites/tiles_v2/tile_crosswalk_v2"
	)
	# Smooth vehicular driveway aprons cutting cleanly across sidewalk into asphalt (Z = 0.0..4.35m -> ZERO hairline seam!)
	PixelMaterialFactory.make_ground_patch_metric(
		z1, Vector3(13.81, 0.03, 2.175), Vector2(6.4, 4.35),
		"res://assets/sprites/tiles_v2/tile_campus_drive_v2"
	)
	PixelMaterialFactory.make_ground_patch_metric(
		z1, Vector3(75.12, 0.03, 2.175), Vector2(8.4, 4.35),
		"res://assets/sprites/tiles_v2/tile_campus_drive_v2"
	)
	for curb_span in [[21.0, 32.7], [39.6, 61.4], [91.6, 113.4], [120.3, 132.0]]:
		var sx0: float = curb_span[0]
		var sx1: float = curb_span[1]
		PixelMaterialFactory.make_ground_patch_metric(
			z1, Vector3((sx0 + sx1) * 0.5, 0.03, -17.95), Vector2(sx1 - sx0, 1.50),
			"res://assets/sprites/tiles_v2/tile_adv_sidewalk_v2"
		)
	PixelMaterialFactory.make_ground_patch_metric(
		z1, Vector3(41.0, 0.03, -4.60), Vector2(44.0, 0.85),
		"res://assets/sprites/tiles_v2/tile_parking_lane_yellow_v2"
	)
	PixelMaterialFactory.make_ground_patch_metric(
		z1, Vector3(111.5, 0.03, -4.60), Vector2(43.0, 0.85),
		"res://assets/sprites/tiles_v2/tile_parking_lane_yellow_v2"
	)
	for stall_span in [[21.5, 32.0], [40.5, 59.5], [93.5, 112.5], [121.0, 131.5]]:
		var st0: float = stall_span[0]
		var st1: float = stall_span[1]
		PixelMaterialFactory.make_ground_patch_metric(
			z1, Vector3((st0 + st1) * 0.5, 0.03, -15.30), Vector2(st1 - st0, 2.40),
			"res://assets/sprites/tiles_v2/tile_parking_stall_white_v2"
		)
	PixelMaterialFactory.make_ground_patch_metric(
		z1, Vector3(7.15, 0.03, -31.0), Vector2(1.9, 38.0),
		"res://assets/sprites/tiles_v2/tile_adv_sidewalk_v2"
	)
	PixelMaterialFactory.make_ground_patch_metric(
		z1, Vector3(16.45, 0.03, -34.4), Vector2(1.9, 31.2),
		"res://assets/sprites/tiles_v2/tile_adv_sidewalk_v2"
	)

	# Iconic Red-and-White Painted Saigon Street Curb (0.16m tall 3D curb along Z = 4.2m)
	for seg in [[-28.0, 10.6], [17.0, 70.9], [79.3, 184.0]]:
		var sx0: float = seg[0]
		var sx1: float = seg[1]
		PixelMaterialFactory.make_box_metric(
			z1, Vector3((sx0 + sx1) * 0.5, 0.0, 4.2), Vector3(sx1 - sx0, 0.16, 0.28),
			"res://assets/sprites/tiles_v2/tile_curb_redwhite_v2",
			"res://assets/sprites/tiles_v2/tile_curb_redwhite_v2",
			false, false, 4.25, Color.WHITE, Color.WHITE, 0.0
		)

	# TIER 2 (Y = 0.060m): Storm drain grates, rainwater puddles, and manicured lawns!
	for dg_pos in [Vector3(11.2, 0.06, 4.55), Vector3(16.2, 0.06, 4.55), Vector3(8.5, 0.06, -22.0), Vector3(15.0, 0.06, -31.0), Vector3(70.5, 0.06, 4.55)]:
		PixelMaterialFactory.make_ground_patch_metric(
			z1, dg_pos, Vector2(1.15, 0.85),
			"res://assets/sprites/props_v2/prop_drain_grate_v2"
		)

	PixelMaterialFactory.make_puddle(z1, Vector3(23.2, 0.06, -12.6), Vector2(2.8, 1.7), true)
	PixelMaterialFactory.make_puddle(z1, Vector3(11.8, 0.06, -24.5), Vector2(2.6, 1.6), true)
	PixelMaterialFactory.make_puddle(z1, Vector3(95.0, 0.06, -12.0), Vector2(3.2, 1.9), true)

	var leaf_patch_sz := Vector2(64.0 / PixelMaterialFactory.PX_PER_M_X, 48.0 / PixelMaterialFactory.PX_PER_M_YZ)
	for lf_pos in [
		Vector3(19.5, 0.06, -11.4), Vector3(36.5, 0.06, -12.4), Vector3(53.0, 0.06, -12.2),
		Vector3(61.5, 0.06, -11.0), Vector3(91.5, 0.06, -11.0), Vector3(109.5, 0.06, -12.5),
		Vector3(24.0, 0.06, 2.4), Vector3(48.0, 0.06, 2.4), Vector3(88.0, 0.06, 2.4),
		Vector3(9.5, 0.06, -18.5), Vector3(13.5, 0.06, -38.5),
	]:
		PixelMaterialFactory.make_ground_patch_metric(
			z1, lf_pos, leaf_patch_sz,
			"res://assets/sprites/props_v2/prop_leaf_scatter_v2"
		)

	var wp_x0 := -0.35
	var wp_x1 := 6.1
	var wp_z0 := -14.0
	var wp_z1 := -45.0
	var wp_w := wp_x1 - wp_x0
	var wp_d := absf(wp_z1 - wp_z0)
	var wp_cx := (wp_x0 + wp_x1) * 0.5
	var wp_cz := (wp_z0 + wp_z1) * 0.5
	PixelMaterialFactory.make_ground_patch_metric(
		z1, Vector3(wp_cx, 0.06, wp_cz), Vector2(wp_w, wp_d),
		"res://assets/sprites/tiles_v2/tile_lawn_grass_v2"
	)
	PixelMaterialFactory.make_ground_patch_metric(
		z1, Vector3(wp_cx, 0.09, wp_z0 + 0.15), Vector2(wp_w, 0.88),
		"res://assets/sprites/tiles_v2/tile_lawn_edge_v2"
	)
	PixelMaterialFactory.make_ground_patch_metric(
		z1, Vector3(wp_cx, 0.09, wp_z1 - 0.15), Vector2(wp_w, 0.88),
		"res://assets/sprites/tiles_v2/tile_lawn_edge_v2"
	)
	# Trimmed East tufted edge along West Pocket Park (strictly between Z=-14.6 and Z=-44.4 -> ZERO overlap with N/S edges!)
	var west_park_edge := PixelMaterialFactory.make_ground_patch_metric(
		z1, Vector3(6.15, 0.09, -29.5), Vector2(29.8, 0.88),
		"res://assets/sprites/tiles_v2/tile_lawn_edge_v2"
	)
	west_park_edge.rotation_degrees = Vector3(0.0, 90.0, 0.0)

	# =========================================================================
	# 3. GATE 2 (6.0m CLEAR, X=13.81m), GUARD BOOTH, BOOKSHOP & WEST NEIGHBOR
	# =========================================================================
	var gate2_node := Node3D.new()
	gate2_node.name = "gate_2"
	gate2_node.position = Vector3(13.81, 0.0, 0.0)
	gate2_node.add_to_group("harness_landmark")
	gate2_node.set_meta("landmark_id", "gate_2")
	gate2_node.set_meta("clear_width_m", 6.0)
	gate2_node.set_meta("pillar_height_m", 3.68)
	z1.add_child(gate2_node)

	for px in [10.81, 16.81]:
		PixelMaterialFactory.make_upright_sprite_metric(
			z1, Vector3(px, 0.0, FENCE_PILLAR_Z_OFFSET_M), "res://assets/sprites/props_v2/prop_gate_pillar_v2", 0.0, true, false, 1.05
		)
		_add_static_box_collider(z1, Vector3(px, 0.0, 0.0), Vector3(0.65, 3.6, 0.65))
		_add_night_lamp(z1, Vector3(px, 3.55, 0.4), Color(1.0, 0.82, 0.44), 1.65, 11.0)

	PixelMaterialFactory.make_upright_sprite_metric(
		z1, Vector3(18.6, 0.8, 0.18), "res://assets/sprites/props_v2/prop_vine_canopy_v2", 0.03, true
	)
	PixelMaterialFactory.make_upright_sprite_metric(
		z1, Vector3(22.2, 0.7, 0.21), "res://assets/sprites/props_v2/prop_vine_canopy_v2", 0.03, true
	)

	# Gate 2 Bookshop & Guard Booth Complex (registered in harness_building AND BuildingOcclusionController!)
	var bookshop_root := Node3D.new()
	bookshop_root.name = "bldg_gate2_bookshop"
	bookshop_root.add_to_group("harness_building")
	bookshop_root.set_meta("building_id", "bldg_gate2_bookshop")
	bookshop_root.set_meta("width_m", 10.6)
	bookshop_root.set_meta("depth_m", 12.3)
	bookshop_root.set_meta("height_m", 4.27)
	bookshop_root.set_meta("bbox_x_min", 0.4)
	bookshop_root.set_meta("bbox_x_max", 11.0)
	bookshop_root.set_meta("bbox_z_min", -12.4)
	bookshop_root.set_meta("bbox_z_max", -0.1)
	z1.add_child(bookshop_root)

	var gb_slice := PixelMaterialFactory.make_floor_slice_metric(
		bookshop_root, Vector3(8.5, 0.0, -1.7), Vector3(4.17, 4.27, 3.2),
		"res://assets/sprites/buildings_v2/wall_guard_booth_v2",
		"res://assets/sprites/tiles_v2/tile_adv_sidewalk_v2",
		"res://assets/sprites/buildings_v2/roof_greybox_v2",
		true, Color.WHITE, Color(0.92, 0.90, 0.86), Color(0.82, 0.80, 0.76), 0.35,
		"res://assets/sprites/buildings_v2/wall_greybox_v2"
	)
	_add_night_lamp(z1, Vector3(8.5, 2.6, 0.6), Color(1.0, 0.86, 0.56), 1.35, 8.5)

	var bk_slice := PixelMaterialFactory.make_floor_slice_metric(
		bookshop_root, Vector3(3.4, 0.0, -6.25), Vector3(6.0, 4.12, 12.3),
		"res://assets/sprites/buildings_v2/wall_bookshop_v2",
		"res://assets/sprites/tiles_v2/tile_adv_sidewalk_v2",
		"res://assets/sprites/buildings_v2/roof_greybox_v2",
		true, Color.WHITE, Color(0.92, 0.90, 0.86), Color(0.75, 0.78, 0.82), 0.35,
		"res://assets/sprites/buildings_v2/wall_greybox_v2"
	)
	_add_night_lamp(z1, Vector3(3.4, 2.8, 0.8), Color(0.92, 0.94, 1.0), 1.30, 8.5)

	if occlusion:
		occlusion.register_building(
			"bldg_gate2_bookshop", 0.4, 11.0, -12.4, -0.1, 4.27,
			[0.0],
			{0: gb_slice["walls"] + gb_slice["floors"] + bk_slice["walls"] + bk_slice["floors"]},
			{0: gb_slice["caps"] + bk_slice["caps"]},
			[]
		)

	# Street-front Neighboring Shop West of Bookshop (2F, floor-sliced!)
	var wn_f0 := PixelMaterialFactory.make_floor_slice_metric(
		z1, Vector3(-8.2, 0.0, -7.5), Vector3(15.6, 4.1, 14.5),
		"res://assets/sprites/buildings_v2/wall_greybox_v2",
		"res://assets/sprites/tiles_v2/tile_adv_sidewalk_v2",
		"res://assets/sprites/tiles_v2/tile_greybox_campus_v2",
		true, Color(0.92, 0.90, 0.85), Color(0.9, 0.88, 0.84), Color(0.8, 0.8, 0.82), 0.45
	)
	var wn_f1 := PixelMaterialFactory.make_floor_slice_metric(
		z1, Vector3(-8.2, 4.1, -7.5), Vector3(15.6, 4.1, 14.5),
		"res://assets/sprites/buildings_v2/wall_greybox_v2",
		"",
		"res://assets/sprites/buildings_v2/roof_greybox_v2",
		false, Color(0.92, 0.90, 0.85), Color.WHITE, Color(0.72, 0.74, 0.78), 0.0
	)
	if occlusion:
		occlusion.register_building(
			"bldg_west_neighbor", -16.0, -0.4, -14.75, -0.25, 8.2,
			[0.0, 4.1],
			{0: wn_f0["walls"] + wn_f0["floors"], 1: wn_f1["walls"]},
			{0: wn_f0["caps"], 1: []},
			wn_f1["caps"]
		)

	# Gate 2 Street Snack Cart, Parked Motorbikes & Potted Bougainvillea Urns
	PixelMaterialFactory.make_upright_sprite_metric(
		z1, Vector3(6.4, 0.01, 2.75), "res://assets/sprites/props_v2/prop_snack_cart_v2", 0.015, true
	)
	_add_static_box_collider(z1, Vector3(6.4, 0.0, 2.75), Vector3(2.4, 2.0, 1.1))
	_add_night_lamp(z1, Vector3(6.4, 2.1, 3.0), Color(1.0, 0.76, 0.38), 1.9, 7.5)

	for mpos in [
		Vector3(1.2, 0.01, 3.1), Vector3(9.4, 0.01, 2.9), Vector3(19.6, 0.01, 2.9),
		Vector3(15.6, 0.035, -19.5), Vector3(15.6, 0.035, -23.0), Vector3(15.6, 0.035, -31.5), Vector3(15.6, 0.035, -35.0),
		Vector3(60.2, 0.035, -12.60), Vector3(58.2, 0.035, -12.70), Vector3(92.8, 0.035, -12.60),
	]:
		PixelMaterialFactory.make_upright_sprite_metric(
			z1, mpos, "res://assets/sprites/props_v2/prop_motorbike_v2", 0.0, true
		)
	for urn_pos in [Vector3(10.6, 0.01, 1.5), Vector3(16.9, 0.01, 1.5), Vector3(66.5, 0.035, -8.8), Vector3(86.5, 0.035, -8.8), Vector3(16.4, 0.035, -26.5)]:
		PixelMaterialFactory.make_upright_sprite_metric(
			z1, urn_pos, "res://assets/sprites/props_v2/prop_potted_urn_v2", 0.015, true
		)
	for bonsai_pos in [
		Vector3(23.0, 0.035, -17.85), Vector3(31.5, 0.035, -17.85), Vector3(48.0, 0.035, -17.85),
		Vector3(102.5, 0.035, -17.85), Vector3(121.5, 0.035, -17.85), Vector3(130.0, 0.035, -17.85),
	]:
		PixelMaterialFactory.make_upright_sprite_metric(
			z1, bonsai_pos, "res://assets/sprites/props_v2/prop_bonsai_pot_v2", 0.012, true
		)
	for car_spec in [
		[Vector3(28.0, 0.035, -5.35), "res://assets/sprites/props_v2/prop_car_sedan_v2"],
		[Vector3(44.5, 0.035, -5.35), "res://assets/sprites/props_v2/prop_car_dark_v2"],
		[Vector3(104.5, 0.035, -5.35), "res://assets/sprites/props_v2/prop_car_sedan_v2"],
		[Vector3(121.5, 0.035, -5.35), "res://assets/sprites/props_v2/prop_car_dark_v2"],
		[Vector3(26.5, 0.035, -15.35), "res://assets/sprites/props_v2/prop_car_dark_v2"],
		[Vector3(50.5, 0.035, -15.35), "res://assets/sprites/props_v2/prop_car_sedan_v2"],
		[Vector3(103.5, 0.035, -15.35), "res://assets/sprites/props_v2/prop_car_dark_v2"],
		[Vector3(126.5, 0.035, -15.35), "res://assets/sprites/props_v2/prop_car_sedan_v2"],
	]:
		var cpos: Vector3 = car_spec[0]
		PixelMaterialFactory.make_upright_sprite_metric(z1, cpos, String(car_spec[1]), 0.0, true)
		_add_static_box_collider(z1, cpos, CAR_COLLIDER_SIZE)

	for umb_pos in [Vector3(20.0, 0.035, -5.1), Vector3(56.5, 0.035, -5.1), Vector3(95.5, 0.035, -5.1)]:
		PixelMaterialFactory.make_upright_sprite_metric(
			z1, umb_pos, "res://assets/sprites/props_v2/prop_patio_umbrella_maroon_v2", 0.012, true
		)
		_add_static_box_collider(z1, umb_pos, Vector3(0.65, 2.2, 0.65))
	for cone_pos in [
		Vector3(21.4, 0.035, -16.2), Vector3(22.3, 0.035, -16.2),
		Vector3(60.6, 0.035, -10.8), Vector3(92.4, 0.035, -10.8),
	]:
		PixelMaterialFactory.make_upright_sprite_metric(
			z1, cone_pos, "res://assets/sprites/props_v2/prop_traffic_cone_v2", 0.0, true
		)
	for bol_pos in [Vector3(55.2, 0.035, -4.1), Vector3(96.8, 0.035, -4.1), Vector3(18.8, 0.035, -4.1), Vector3(134.0, 0.035, -4.1)]:
		PixelMaterialFactory.make_upright_sprite_metric(
			z1, bol_pos, "res://assets/sprites/props_v2/prop_bollard_red_v2", 0.0, true
		)

	# =========================================================================
	# 4. PERIMETER WROUGHT-IRON FENCE & CEREMONIAL GATE 1 (8.0m CLOSED, X=75.12m)
	# =========================================================================
	var gate1_node := Node3D.new()
	gate1_node.name = "gate_1"
	gate1_node.position = Vector3(75.12, 0.0, 0.0)
	gate1_node.add_to_group("harness_landmark")
	gate1_node.set_meta("landmark_id", "gate_1")
	gate1_node.set_meta("clear_width_m", 8.0)
	gate1_node.set_meta("pillar_height_m", 4.0)
	z1.add_child(gate1_node)

	PixelMaterialFactory.make_upright_sprite_metric(
		z1, Vector3(75.12, 0.0, -0.04), "res://assets/sprites/props_v2/prop_gate1_closed_v2", 0.0, true
	)
	_add_static_box_collider(z1, Vector3(75.12, 0.0, 0.0), Vector3(8.0, 2.8, 0.5))
	_add_interactable(z1, Vector3(75.12, 0.0, 0.8), "SPEAKER_NARRATOR", "narrator", "", ["OBJ_GATE1_1", "OBJ_GATE1_2"], 2.2)

	for g1x in [71.12, 79.12]:
		PixelMaterialFactory.make_upright_sprite_metric(
			z1, Vector3(g1x, 0.0, 0.0), "res://assets/sprites/props_v2/prop_gate1_pillar_v2", 0.0, true, false, 1.25
		)
		_add_night_lamp(z1, Vector3(g1x, 3.85, 0.5), Color(1.0, 0.84, 0.46), 1.8, 12.0)

	for span_arr in [[17.2, 70.7], [79.6, 136.5]]:
		var fx: float = span_arr[0]
		var fx_end: float = span_arr[1]
		_add_static_box_collider(z1, Vector3((fx + fx_end) * 0.5, 0.0, 0.0), Vector3(fx_end - fx, 2.5, 0.45))
		var bay_idx := 0
		while fx + 1.8 < fx_end:
			var bx := fx + 1.875
			PixelMaterialFactory.make_upright_sprite_metric(
				z1, Vector3(bx, 0.0, 0.0), "res://assets/sprites/props_v2/prop_fence_iron_v2", 0.0, true
			)
			PixelMaterialFactory.make_upright_sprite_metric(
				z1, Vector3(bx, 0.06, -0.55), "res://assets/sprites/props_v2/prop_hedge_clipped_v2", 0.02, true
			)
			if bay_idx % 2 == 1 and fx + 3.75 < fx_end - 1.0:
				PixelMaterialFactory.make_upright_sprite_metric(
					z1, Vector3(fx + 3.75, 0.0, 0.05), "res://assets/sprites/props_v2/prop_gate_pillar_v2", 0.0, true, false, 1.0
				)
				_add_night_lamp(z1, Vector3(fx + 3.75, 3.45, 0.5), Color(1.0, 0.82, 0.48), 1.65, 9.5)
			fx += 3.75
			bay_idx += 1

	PixelMaterialFactory.make_upright_sprite_metric(
		z1, Vector3(64.2, 0.01, 3.15), "res://assets/sprites/props_v2/prop_bus_stop_v2", 0.0, true, false, 2.2
	)
	_add_night_lamp(z1, Vector3(64.2, 2.5, 3.5), Color(0.84, 0.92, 1.0), 2.0, 9.0)

	for rx in [23.0, 26.4, 33.0, 36.4, 43.0, 46.4, 53.0, 56.4, 86.0, 89.4, 96.0, 99.4, 106.0, 116.0, 126.0]:
		PixelMaterialFactory.make_upright_sprite_metric(
			z1, Vector3(rx, 0.01, 3.95), "res://assets/sprites/props_v2/prop_curb_rail_v2", 0.0, true
		)

	for ox in [-12.0, -2.0, 9.2, 19.6, 29.8, 39.8, 49.8, 59.6, 82.8, 92.8, 102.8, 112.8, 122.8, 132.8, 144.0, 155.0]:
		PixelMaterialFactory.make_upright_sprite_metric(
			z1, Vector3(ox, 0.01, 3.75), "res://assets/sprites/props_v2/prop_tree_oil_v2", 0.045, true
		)

	# =========================================================================
	# 5. FRONT YARD LANDMARKS: ROYAL PALMS, LAMPPOSTS, FLAGPOLE, I ♥ HCMUE
	# =========================================================================
	for px in [25.0, 38.0, 52.0, 98.0, 112.0, 126.0]:
		PixelMaterialFactory.make_upright_sprite_metric(
			z1, Vector3(px, 0.035, -1.65), "res://assets/sprites/props_v2/prop_planter_ring_v2", 0.0, false
		)
		PixelMaterialFactory.make_upright_sprite_metric(
			z1, Vector3(px, 0.035, -1.70), "res://assets/sprites/props_v2/prop_palm_royal_v2", 0.055, true
		)
	for px_north in [28.0, 40.0, 52.0, 64.0, 86.0, 98.0, 110.0, 122.0]:
		PixelMaterialFactory.make_upright_sprite_metric(
			z1, Vector3(px_north, 0.01, -42.5), "res://assets/sprites/props_v2/prop_palm_royal_v2", 0.055, true
		)

	for lp_pos in [Vector3(21.5, 0.035, -2.1), Vector3(34.0, 0.035, -2.1), Vector3(50.0, 0.035, -2.1), Vector3(69.2, 0.035, -3.2), Vector3(81.2, 0.035, -3.2), Vector3(95.0, 0.035, -2.1), Vector3(114.0, 0.035, -2.1)]:
		PixelMaterialFactory.make_upright_sprite_metric(
			z1, lp_pos, "res://assets/sprites/props_v2/prop_lamp_post_v2", 0.0, true, false, 2.2
		)
		_add_night_lamp(z1, lp_pos + Vector3(0.0, 3.6, 0.5), Color(1.0, 0.80, 0.44), 2.0, 11.0)

	for bed_spec in [
		{"cx": 67.3, "a0": 90.0, "a1": 180.0, "dir": -1.0},
		{"cx": 85.7, "a0": 0.0, "a1": 90.0, "dir": 1.0},
	]:
		var bcx: float = bed_spec["cx"]
		var ba0: float = bed_spec["a0"]
		var ba1: float = bed_spec["a1"]
		var bdir: float = bed_spec["dir"]
		PixelMaterialFactory.make_curved_prism_metric(
			z1, Vector3(bcx, 0.0, -16.2), 5.8, 5.4, 0.34, ba0, ba1, 12,
			"res://assets/sprites/buildings_v2/wall_coping_cream_v2",
			"res://assets/sprites/tiles_v2/tile_lawn_grass_v2", true
		)
		PixelMaterialFactory.make_upright_sprite_metric(
			z1, Vector3(bcx + bdir * 2.5, 0.34, -14.1), "res://assets/sprites/props_v2/prop_tree_courtyard_v2", 0.04, true
		)
		for sh_pt in [
			Vector3(bdir * 1.2, 0.34, -12.6), Vector3(bdir * 3.1, 0.34, -12.9),
			Vector3(bdir * 4.4, 0.34, -14.5), Vector3(bdir * 1.4, 0.34, -14.9),
		]:
			PixelMaterialFactory.make_upright_sprite_metric(
				z1, Vector3(bcx + sh_pt.x, sh_pt.y, sh_pt.z), "res://assets/sprites/props_v2/prop_shrub_hedge_v2", 0.015, true
			)
		for fl_off in [Vector3(bdir * 2.0, 0.34, -11.9), Vector3(bdir * 4.1, 0.34, -13.6)]:
			PixelMaterialFactory.make_upright_sprite_metric(
				z1, Vector3(bcx + fl_off.x, fl_off.y, fl_off.z), "res://assets/sprites/props_v2/prop_flower_cluster_v2", 0.015, false
			)
		var r1 := PixelMaterialFactory.make_upright_sprite_metric(
			z1, Vector3(bcx + bdir * 2.1, 0.0, -11.15), "res://assets/sprites/props_v2/prop_planter_rail_v2", 0.0, true
		)
		r1.rotation_degrees = Vector3(0.0, bdir * -18.0, 0.0)
		var r2 := PixelMaterialFactory.make_upright_sprite_metric(
			z1, Vector3(bcx + bdir * 4.45, 0.0, -13.05), "res://assets/sprites/props_v2/prop_planter_rail_v2", 0.0, true
		)
		r2.rotation_degrees = Vector3(0.0, bdir * -58.0, 0.0)

	for fl_pos in [
		Vector3(3.2, 0.065, -21.0), Vector3(3.4, 0.065, -30.5), Vector3(3.2, 0.065, -39.5),
		Vector3(24.0, 0.035, -1.2), Vector3(44.0, 0.035, -1.2), Vector3(106.0, 0.035, -1.2), Vector3(124.0, 0.035, -1.2),
	]:
		PixelMaterialFactory.make_upright_sprite_metric(
			z1, fl_pos, "res://assets/sprites/props_v2/prop_flower_cluster_v2", 0.015, false
		)
	for sh_fence in [
		Vector3(28.5, 0.035, -1.1), Vector3(48.5, 0.035, -1.1), Vector3(62.5, 0.035, -1.1),
		Vector3(90.5, 0.035, -1.1), Vector3(104.5, 0.035, -1.1), Vector3(122.5, 0.035, -1.1),
	]:
		PixelMaterialFactory.make_upright_sprite_metric(
			z1, sh_fence, "res://assets/sprites/props_v2/prop_shrub_hedge_v2", 0.018, true
		)
	for ban_x in [59.8, 92.5]:
		PixelMaterialFactory.make_upright_sprite_metric(
			z1, Vector3(ban_x, 0.035, -2.2), "res://assets/sprites/props_v2/prop_campus_banner_v2", 0.012, true
		)

	PixelMaterialFactory.make_upright_sprite_metric(
		z1, Vector3(65.5, 0.035, -2.8), "res://assets/sprites/props_v2/prop_flagpole_v2", 0.02, true
	)
	PixelMaterialFactory.make_upright_sprite_metric(
		z1, Vector3(85.8, 0.035, -3.0), "res://assets/sprites/props_v2/prop_love_hcmue_v2", 0.0, true, false, 2.0
	)
	_add_interactable(z1, Vector3(85.8, 0.0, -2.2), "SPEAKER_NARRATOR", "narrator", "", ["OBJ_LOVE_SIGN_1", "OBJ_LOVE_SIGN_2"], 2.2)

	PixelMaterialFactory.make_upright_sprite_metric(
		z1, Vector3(62.2, 0.035, -14.8), "res://assets/sprites/props_v2/prop_board_36_v2", 0.0, true
	)
	_add_interactable(z1, Vector3(62.2, 0.0, -14.0), "SPEAKER_NARRATOR", "narrator", "", ["OBJ_BOARD_36_1", "OBJ_BOARD_36_2"], 2.0)

	BlockABuilder.build(z1, occlusion)

	var flc_slice := PixelMaterialFactory.make_floor_slice_metric(
		z1, Vector3(144.0, 0.0, -7.2), Vector3(14.0, 4.2, 13.6),
		"res://assets/sprites/buildings_v2/wall_flc_branch1_v2",
		"res://assets/sprites/tiles_v2/tile_adv_sidewalk_v2",
		"res://assets/sprites/buildings_v2/roof_greybox_v2",
		true
	)
	if occlusion:
		occlusion.register_building(
			"bldg_flc_branch1", 137.0, 151.0, -14.0, -0.4, 4.2,
			[0.0],
			{0: flc_slice["walls"] + flc_slice["floors"]},
			{0: flc_slice["caps"]},
			[]
		)

	for ty in [-16.0, -24.5, -33.0, -41.5]:
		PixelMaterialFactory.make_upright_sprite_metric(
			z1, Vector3(2.8, 0.065, ty), "res://assets/sprites/props_v2/prop_tree_courtyard_v2", 0.04, true
		)
	for by in [-19.5, -28.0, -37.0]:
		PixelMaterialFactory.make_upright_sprite_metric(
			z1, Vector3(4.9, 0.065, by), "res://assets/sprites/props_v2/prop_bench_vnpt_v2", 0.0, true
		)
		PixelMaterialFactory.make_upright_sprite_metric(
			z1, Vector3(6.8, 0.035, by + 0.4), "res://assets/sprites/props_v2/prop_trash_bin_v2", 0.0, true
		)
	for lpy in [-16.5, -26.0, -35.5, -44.0]:
		PixelMaterialFactory.make_upright_sprite_metric(
			z1, Vector3(7.4, 0.035, lpy), "res://assets/sprites/props_v2/prop_lamp_post_v2", 0.0, true, false, 2.2
		)
		_add_night_lamp(z1, Vector3(7.4, 3.6, lpy + 0.5), Color(1.0, 0.80, 0.44), 1.9, 10.5)
	PixelMaterialFactory.make_upright_sprite_metric(
		z1, Vector3(17.2, 0.035, -7.8), "res://assets/sprites/props_v2/prop_lamp_post_v2", 0.0, true, false, 2.2
	)
	_add_night_lamp(z1, Vector3(17.2, 3.6, -7.4), Color(1.0, 0.82, 0.46), 1.95, 11.5)
	_add_interactable(z1, Vector3(4.9, 0.0, -19.0), "SPEAKER_NARRATOR", "narrator", "", ["OBJ_BENCH_VNPT_1", "OBJ_BENCH_VNPT_2"], 1.8)

	PixelMaterialFactory.make_upright_sprite_metric(
		z1, Vector3(13.0, 0.01, -48.0), "res://assets/sprites/props_v2/prop_card_booth_v2", 0.03, true, false, 2.2
	)
	_add_interactable(z1, Vector3(13.0, 0.0, -46.6), "SPEAKER_NARRATOR", "narrator", "", ["OBJ_CARD_BOOTH_1", "OBJ_CARD_BOOTH_2"], 2.2)
	_add_night_lamp(z1, Vector3(13.0, 3.1, -47.2), Color(0.84, 0.96, 1.0), 2.0, 10.5)

	for bay_z in [-22.0, -33.2]:
		PixelMaterialFactory.make_ground_patch_metric(
			z1, Vector3(13.8, 0.032, bay_z), Vector2(2.6, 5.2),
			"res://assets/sprites/tiles_v2/tile_parking_bay_v2"
		)

	PixelLeafParticles3D.spawn(z1, Vector3(14.5, 5.2, -2.5), Vector3(4.5, 0.7, 3.2), 16)
	PixelLeafParticles3D.spawn(z1, Vector3(32.0, 5.2, -5.5), Vector3(5.5, 0.7, 3.5), 18)
	PixelLeafParticles3D.spawn(z1, Vector3(11.5, 5.2, -25.0), Vector3(4.5, 0.7, 4.5), 16)
	PixelLeafParticles3D.spawn(z1, Vector3(76.5, 5.4, -5.0), Vector3(6.5, 0.7, 3.5), 20)

	PixelVfxSprite3D.spawn(z1, "butterfly", Vector3(28.0, 0.35, -4.5), 0.75, false, 0.0)
	PixelVfxSprite3D.spawn(z1, "butterfly", Vector3(4.5, 0.35, -24.0), 0.75, false, 1.2)
	PixelVfxSprite3D.spawn(z1, "butterfly", Vector3(92.0, 0.35, -4.8), 0.75, false, 2.1)

	for mote_pos in [
		Vector3(10.81, 2.65, 0.08), Vector3(16.81, 2.65, 0.08),
		Vector3(21.5, 2.6, -8.6), Vector3(7.4, 2.6, -25.8), Vector3(71.12, 2.8, 0.08),
	]:
		PixelVfxSprite3D.spawn(z1, "lamp_motes", mote_pos, 0.60, true, mote_pos.x * 0.13)
