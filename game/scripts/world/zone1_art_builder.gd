extends RefCounted
class_name Zone1ArtBuilder
## Builds the 100% Sea of Stars-Grade Zone 1 Starting Map (~150m x 60m) at STRICT 1:1 REAL-WORLD METERS!
## v2.3:
##   - Clean non-overlapping 3cm ground elevation tiers (Tier 0: 0.00, Tier 1: 0.03, Tier 2: 0.06, Tier 3: 0.09) -> ZERO Z-fighting!
##   - Block A & Gate 2 buildings cleanly sliced by floor level & registered with BuildingOcclusionController:
##       * Walking behind Block A at Ground level (Y=0) hides Lầu 1-5, upper portico & Mansard roof cleanly,
##         leaving ONLY Floor 0's interior floor slab & terracotta colonnade walls 100% visible!
##       * Climbing the walkable 4-red-runner Grand Central Stairs onto Lầu 1 (Y=4.15m) keeps Floor 1 fully visible
##         while hiding Lầu 2-5 & roof!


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
	# Warm Sunlit Patterned Courtyard Flagstones — Front Promenade (Z = -8.4..-18.8m) & Gate 1 Axis (Z = 0.0..-8.4m, ZERO overlap!)
	PixelMaterialFactory.make_ground_patch_metric(
		z1, Vector3(76.5, 0.03, -13.6), Vector2(124.0, 10.4),
		"res://assets/sprites/tiles_v2/tile_courtyard_plaza_v2"
	)
	PixelMaterialFactory.make_ground_patch_metric(
		z1, Vector3(75.12, 0.03, -4.2), Vector2(12.0, 8.4),
		"res://assets/sprites/tiles_v2/tile_courtyard_plaza_v2"
	)
	# West Spine Road Terrazzo Pedestrian Sidewalks on BOTH flanks (East flank starts cleanly at Z = -18.8m -> ZERO overlap with Courtyard Plaza!)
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

	# =========================================================================
	# 2. SYMMETRICAL FRONT LAWNS WITH ORGANIC TUFTED GRASS EDGES (TIER 2 & 3!)
	# =========================================================================
	var lawns := [
		{"x0": 18.5, "x1": 69.0, "z0": -0.7, "z1": -8.2},
		{"x0": 81.2, "x1": 134.0, "z0": -0.7, "z1": -8.2},
		{"x0": -0.35, "x1": 6.1, "z0": -14.0, "z1": -45.0},
	]
	for lw in lawns:
		var lx0: float = lw["x0"]
		var lx1: float = lw["x1"]
		var lz0: float = lw["z0"]
		var lz1: float = lw["z1"]
		var w := lx1 - lx0
		var d := absf(lz1 - lz0)
		var cx := (lx0 + lx1) * 0.5
		var cz := (lz0 + lz1) * 0.5
		PixelMaterialFactory.make_ground_patch_metric(
			z1, Vector3(cx, 0.06, cz), Vector2(w, d),
			"res://assets/sprites/tiles_v2/tile_lawn_grass_v2"
		)
		# TIER 3 (Y = 0.090m): Organic tufted grass overhang + white curb along South & North borders!
		PixelMaterialFactory.make_ground_patch_metric(
			z1, Vector3(cx, 0.09, lz0 + 0.15), Vector2(w, 0.88),
			"res://assets/sprites/tiles_v2/tile_lawn_edge_v2"
		)
		PixelMaterialFactory.make_ground_patch_metric(
			z1, Vector3(cx, 0.09, lz1 - 0.15), Vector2(w, 0.88),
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
			z1, Vector3(px, 0.0, 0.0), "res://assets/sprites/props_v2/prop_gate_pillar_v2", 0.0, true, false, 2.6
		)
		_add_static_box_collider(z1, Vector3(px, 0.0, 0.0), Vector3(0.65, 3.6, 0.65))
		_add_night_lamp(z1, Vector3(px, 3.55, 0.4), Color(1.0, 0.82, 0.44), 2.2, 11.0)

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
	_add_night_lamp(z1, Vector3(8.5, 2.6, 0.6), Color(1.0, 0.86, 0.56), 2.0, 8.5)

	var bk_slice := PixelMaterialFactory.make_floor_slice_metric(
		bookshop_root, Vector3(3.4, 0.0, -6.25), Vector3(6.0, 4.12, 12.3),
		"res://assets/sprites/buildings_v2/wall_bookshop_v2",
		"res://assets/sprites/tiles_v2/tile_adv_sidewalk_v2",
		"res://assets/sprites/buildings_v2/roof_greybox_v2",
		true, Color.WHITE, Color(0.92, 0.90, 0.86), Color(0.75, 0.78, 0.82), 0.35,
		"res://assets/sprites/buildings_v2/wall_greybox_v2"
	)
	_add_night_lamp(z1, Vector3(3.4, 2.8, 0.8), Color(0.92, 0.94, 1.0), 1.9, 8.5)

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

	for mpos in [Vector3(1.2, 0.01, 3.1), Vector3(9.4, 0.01, 2.9), Vector3(19.6, 0.01, 2.9), Vector3(15.6, 0.035, -19.5), Vector3(15.6, 0.035, -23.0), Vector3(15.6, 0.035, -31.5), Vector3(15.6, 0.035, -35.0)]:
		PixelMaterialFactory.make_upright_sprite_metric(
			z1, mpos, "res://assets/sprites/props_v2/prop_motorbike_v2", 0.0, true
		)
	for urn_pos in [Vector3(10.6, 0.01, 1.5), Vector3(16.9, 0.01, 1.5), Vector3(24.0, 0.035, -17.6), Vector3(31.5, 0.035, -17.6), Vector3(66.5, 0.035, -9.8), Vector3(84.5, 0.035, -9.8), Vector3(67.2, 4.15, -16.8), Vector3(83.8, 4.15, -16.8), Vector3(16.4, 0.035, -26.5)]:
		PixelMaterialFactory.make_upright_sprite_metric(
			z1, urn_pos, "res://assets/sprites/props_v2/prop_potted_urn_v2", 0.015, true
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
			z1, Vector3(g1x, 0.0, 0.0), "res://assets/sprites/props_v2/prop_gate1_pillar_v2", 0.0, true, false, 2.8
		)
		_add_night_lamp(z1, Vector3(g1x, 3.85, 0.5), Color(1.0, 0.84, 0.46), 2.2, 12.0)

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
					z1, Vector3(fx + 3.75, 0.0, 0.05), "res://assets/sprites/props_v2/prop_gate_pillar_v2", 0.0, true, false, 2.4
				)
				_add_night_lamp(z1, Vector3(fx + 3.75, 3.45, 0.5), Color(1.0, 0.82, 0.48), 2.0, 9.5)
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
			z1, Vector3(px, 0.065, -4.55), "res://assets/sprites/props_v2/prop_planter_ring_v2", 0.0, false
		)
		PixelMaterialFactory.make_upright_sprite_metric(
			z1, Vector3(px, 0.065, -4.6), "res://assets/sprites/props_v2/prop_palm_royal_v2", 0.055, true
		)
	for px_north in [28.0, 40.0, 52.0, 64.0, 86.0, 98.0, 110.0, 122.0]:
		PixelMaterialFactory.make_upright_sprite_metric(
			z1, Vector3(px_north, 0.01, -42.5), "res://assets/sprites/props_v2/prop_palm_royal_v2", 0.055, true
		)

	for lp_pos in [Vector3(21.5, 0.035, -8.8), Vector3(34.0, 0.035, -8.8), Vector3(50.0, 0.035, -8.8), Vector3(69.2, 0.035, -4.5), Vector3(81.2, 0.035, -4.5), Vector3(95.0, 0.035, -8.8), Vector3(114.0, 0.035, -8.8)]:
		PixelMaterialFactory.make_upright_sprite_metric(
			z1, lp_pos, "res://assets/sprites/props_v2/prop_lamp_post_v2", 0.0, true, false, 2.2
		)
		_add_night_lamp(z1, lp_pos + Vector3(0.0, 3.6, 0.5), Color(1.0, 0.80, 0.44), 2.0, 11.0)

	for tx in [64.2, 86.8]:
		PixelMaterialFactory.make_upright_sprite_metric(
			z1, Vector3(tx, 0.035, -10.8), "res://assets/sprites/props_v2/prop_tree_courtyard_v2", 0.04, true
		)

	PixelMaterialFactory.make_upright_sprite_metric(
		z1, Vector3(65.5, 0.065, -5.6), "res://assets/sprites/props_v2/prop_flagpole_v2", 0.02, true
	)
	PixelMaterialFactory.make_upright_sprite_metric(
		z1, Vector3(85.8, 0.065, -6.0), "res://assets/sprites/props_v2/prop_love_hcmue_v2", 0.0, true, false, 2.0
	)
	_add_interactable(z1, Vector3(85.8, 0.0, -5.2), "SPEAKER_NARRATOR", "narrator", "", ["OBJ_LOVE_SIGN_1", "OBJ_LOVE_SIGN_2"], 2.2)

	PixelMaterialFactory.make_upright_sprite_metric(
		z1, Vector3(62.2, 0.035, -14.8), "res://assets/sprites/props_v2/prop_board_36_v2", 0.0, true
	)
	_add_interactable(z1, Vector3(62.2, 0.0, -14.0), "SPEAKER_NARRATOR", "narrator", "", ["OBJ_BOARD_36_1", "OBJ_BOARD_36_2"], 2.0)

	# =========================================================================
	# 6. FULL 118.2m × 24.3m × 25.5m TÒA NHÀ A — CLEAN PER-FLOOR SLICES!
	# =========================================================================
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

	# Collect per-floor mesh lists for BuildingOcclusionController!
	var ba_f0_meshes: Array = []
	var ba_f0_caps: Array = []
	var ba_f1_meshes: Array = []
	var ba_f1_caps: Array = []
	var ba_f2_meshes: Array = [] # Lầu 2-5 upper stories
	var ba_roof_meshes: Array = []
	var ba_labels: Array = []

	var ba_gf := PixelMaterialFactory.make_open_colonnade_floor_metric(
		block_a, Vector3(76.5, 0.0, -29.6), Vector3(118.2, 4.15, 22.0),
		"res://assets/sprites/buildings_v2/pillar_block_a_cream_v2",
		"res://assets/sprites/tiles_v2/tile_sanh_a_grey_v2",
		"res://assets/sprites/tiles_v2/tile_adv_sidewalk_v2",
		0.68, 7.0, true, Color.WHITE, Color.WHITE, Color(0.90, 0.88, 0.84)
	)
	ba_f0_meshes.append_array(ba_gf["walls"])
	ba_f0_meshes.append_array(ba_gf["floors"])
	ba_f0_caps.append_array(ba_gf["caps"])

	var compass_medallion := PixelMaterialFactory.make_ground_patch_metric(
		block_a, Vector3(76.5, 0.11, -29.6), Vector2(256.0 / PixelMaterialFactory.PX_PER_M_X, 182.0 / PixelMaterialFactory.PX_PER_M_YZ),
		"res://assets/sprites/tiles_v2/tile_lobby_compass_v2"
	)
	ba_f0_meshes.append(compass_medallion)

	var west_core := PixelMaterialFactory.make_floor_slice_metric(
		block_a, Vector3(41.0, 0.0, -29.6), Vector3(36.0, 4.05, 10.0),
		"res://assets/sprites/buildings_v2/wall_block_a_mint_classroom_v2",
		"", "", true, Color.WHITE, Color.WHITE, Color.WHITE, 0.35
	)
	ba_f0_meshes.append_array(west_core["walls"])

	var east_core := PixelMaterialFactory.make_floor_slice_metric(
		block_a, Vector3(112.0, 0.0, -29.6), Vector3(36.0, 4.05, 10.0),
		"res://assets/sprites/buildings_v2/wall_block_a_mint_classroom_v2",
		"", "", true, Color.WHITE, Color.WHITE, Color.WHITE, 0.35
	)
	ba_f0_meshes.append_array(east_core["walls"])

	var conv_store := PixelMaterialFactory.make_wall_quad_metric(
		block_a, Vector3(28.5, 0.0, -24.54), 6.67, 4.12,
		"res://assets/sprites/buildings_v2/wall_block_a_storefront_conv_v2",
		false, 4.25, 0.25, Color.WHITE, false, true
	)
	ba_f0_meshes.append(conv_store)

	var it_center := PixelMaterialFactory.make_wall_quad_metric(
		block_a, Vector3(41.5, 0.0, -24.54), 6.67, 4.12,
		"res://assets/sprites/buildings_v2/wall_block_a_it_center_v2",
		false, 4.25, 0.25, Color.WHITE, false, true
	)
	ba_f0_meshes.append(it_center)

	var agribank := PixelMaterialFactory.make_wall_quad_metric(
		block_a, Vector3(101.0, 0.0, -24.54), 6.67, 4.12,
		"res://assets/sprites/buildings_v2/wall_block_a_agribank_v2",
		false, 4.25, 0.25, Color.WHITE, false, true
	)
	ba_f0_meshes.append(agribank)

	for lx in [65.2, 87.8]:
		var lobby_glass := PixelMaterialFactory.make_wall_quad_metric(
			block_a, Vector3(lx, 0.0, -24.54), 6.67, 4.12,
			"res://assets/sprites/buildings_v2/wall_block_a_lobby_glass_v2",
			false, 4.25, 0.25, Color.WHITE, false, true
		)
		ba_f0_meshes.append(lobby_glass)

	for bx in [24.0, 35.5, 53.0, 68.5, 84.5, 96.5, 114.0]:
		var bench := PixelMaterialFactory.make_upright_sprite_metric(
			block_a, Vector3(bx, 0.085, -23.6), "res://assets/sprites/props_v2/prop_chrome_bench_v2", 0.0, false
		)
		ba_f0_meshes.append(bench)

	for tx_e in [118.0, 123.5, 129.0]:
		var lounge_tbl := PixelMaterialFactory.make_upright_sprite_metric(
			block_a, Vector3(tx_e, 0.085, -22.2), "res://assets/sprites/props_v2/prop_sanh_b_table_v2", 0.0, false
		)
		ba_f0_meshes.append(lounge_tbl)

	var dir_board := PixelMaterialFactory.make_upright_sprite_metric(
		block_a, Vector3(71.8, 0.085, -24.2), "res://assets/sprites/props_v2/prop_directory_board_v2", 0.0, false
	)
	ba_f0_meshes.append(dir_board)

	for cl_x in [28.0, 44.0, 60.0, 76.5, 94.0, 110.0, 126.0]:
		_add_night_lamp(z1, Vector3(cl_x, 3.6, -22.0), Color(1.0, 0.92, 0.74), 1.65, 11.0)
		_add_night_lamp(z1, Vector3(cl_x, 3.6, -37.2), Color(1.0, 0.92, 0.74), 1.55, 10.5)

	for c_span in [[17.4, 61.5], [91.5, 135.6]]:
		var cx0: float = c_span[0]
		var cx1: float = c_span[1]
		var canopy := PixelMaterialFactory.make_ground_patch_metric(
			block_a, Vector3((cx0 + cx1) * 0.5, 3.65, -17.2), Vector2(cx1 - cx0, 2.8),
			"res://assets/sprites/buildings_v2/canopy_glass_curved_v2", Color.WHITE, true
		)
		canopy.rotation_degrees = Vector3(10.0, 0.0, 0.0)
		ba_f1_meshes.append(canopy)

	for ledge_span in [[17.4, 61.8], [91.2, 135.6]]:
		var lx0: float = ledge_span[0]
		var lx1: float = ledge_span[1]
		var lw := lx1 - lx0
		var lcx := (lx0 + lx1) * 0.5
		var l1_cornice := PixelMaterialFactory.make_floor_slice_metric(
			block_a, Vector3(lcx, 7.62, -18.22), Vector3(lw, 0.24, 0.34),
			"res://assets/sprites/buildings_v2/pillar_block_a_cream_v2", "",
			"res://assets/sprites/tiles_v2/tile_adv_sidewalk_v2", false
		)
		ba_f1_meshes.append_array(l1_cornice["walls"])
		ba_f1_meshes.append_array(l1_cornice["caps"])
		var roof_cornice := PixelMaterialFactory.make_floor_slice_metric(
			block_a, Vector3(lcx, 21.48, -18.18), Vector3(lw, 0.32, 0.42),
			"res://assets/sprites/buildings_v2/pillar_block_a_cream_v2", "",
			"res://assets/sprites/tiles_v2/tile_adv_sidewalk_v2", false
		)
		ba_f2_meshes.append_array(roof_cornice["walls"])
		ba_f2_meshes.append_array(roof_cornice["caps"])

	for ac_x in [24.5, 31.5, 45.0, 56.0, 98.0, 109.0, 124.0]:
		var ac := PixelMaterialFactory.make_upright_sprite_metric(
			block_a, Vector3(ac_x, 4.4, -18.42), "res://assets/sprites/props_v2/prop_ac_unit_v2", 0.0, false
		)
		ba_f1_meshes.append(ac)

	var sports_sign := PixelMaterialFactory.make_upright_sprite_metric(
		block_a, Vector3(20.5, 2.6, -18.45), "res://assets/sprites/props_v2/prop_sign_sports_v2", 0.0, false
	)
	ba_f0_meshes.append(sports_sign)

	var letter_a := Label3D.new()
	letter_a.text = "A"
	letter_a.font_size = 140
	letter_a.pixel_size = 0.0085
	letter_a.modulate = Color(0.14, 0.16, 0.22)
	letter_a.position = Vector3(22.5, 5.2, -18.35)
	block_a.add_child(letter_a)
	ba_labels.append(letter_a)

	# ---- FLOOR 1 (LẦU 1 / SẢNH A: Y = 4.15..7.70m = 3.55m) & FLOORS 2-5 (Y = 7.70..21.70m = 14.0m) + MANSARD ROOF ----
	for wing in [
		{"x0": 17.4, "x1": 34.4, "z_c": -29.3, "d": 22.6, "roof_h": 4.2},
		{"x0": 37.9, "x1": 62.0, "z_c": -29.6, "d": 22.0, "roof_h": 3.8},
		{"x0": 91.0, "x1": 115.1, "z_c": -29.6, "d": 22.0, "roof_h": 3.8},
		{"x0": 118.6, "x1": 135.6, "z_c": -29.3, "d": 22.6, "roof_h": 4.2},
	]:
		var wx0: float = wing["x0"]
		var wx1: float = wing["x1"]
		var w_w := wx1 - wx0
		var w_cx := (wx0 + wx1) * 0.5
		var w_zc := float(wing["z_c"])
		var w_d := float(wing["d"])

		# Floor 1 (Lầu 1) slice w/ clean Sảnh A interior floor slab!
		var f1 := PixelMaterialFactory.make_floor_slice_metric(
			block_a, Vector3(w_cx, 4.15, w_zc), Vector3(w_w, 3.55, w_d),
			"res://assets/sprites/buildings_v2/wall_block_a_upper_v2",
			"res://assets/sprites/tiles_v2/tile_adv_sidewalk_v2",
			"res://assets/sprites/tiles_v2/tile_greybox_campus_v2",
			false, Color.WHITE, Color(0.95, 0.92, 0.85), Color(0.85, 0.84, 0.82), 0.0
		)
		ba_f1_meshes.append_array(f1["walls"])
		ba_f1_meshes.append_array(f1["floors"])
		ba_f1_caps.append_array(f1["caps"])

		# Floors 2-5 upper stories
		var f25 := PixelMaterialFactory.make_floor_slice_metric(
			block_a, Vector3(w_cx, 7.70, w_zc), Vector3(w_w, 14.00, w_d),
			"res://assets/sprites/buildings_v2/wall_block_a_upper_v2",
			"",
			"res://assets/sprites/buildings_v2/roof_mansard_slate_v2",
			false, Color.WHITE, Color.WHITE, Color.WHITE, 0.0
		)
		ba_f2_meshes.append_array(f25["walls"])
		ba_roof_meshes.append_array(f25["caps"])

		# Dark Slate Mansard Roof Crown
		var r_sl := PixelMaterialFactory.make_floor_slice_metric(
			block_a, Vector3(w_cx, 21.70, w_zc), Vector3(w_w - 0.6, float(wing["roof_h"]), w_d - 1.2),
			"res://assets/sprites/buildings_v2/roof_mansard_slate_v2",
			"",
			"res://assets/sprites/buildings_v2/roof_mansard_slate_v2",
			false, Color.WHITE, Color.WHITE, Color(0.86, 0.88, 0.94), 0.0
		)
		ba_roof_meshes.append_array(r_sl["walls"])
		ba_roof_meshes.append_array(r_sl["caps"])

	# 2 Continuous Vertical Glass Stair Curtain-Wall Bays (split cleanly at Floor 1 vs Floors 2-5!)
	for gbx in [36.15, 116.85]:
		var gf1 := PixelMaterialFactory.make_floor_slice_metric(
			block_a, Vector3(gbx, 4.15, -29.8), Vector3(3.5, 3.55, 21.4),
			"res://assets/sprites/buildings_v2/wall_block_a_glass_stair_v2", "", "", false
		)
		ba_f1_meshes.append_array(gf1["walls"])
		var gf2 := PixelMaterialFactory.make_floor_slice_metric(
			block_a, Vector3(gbx, 7.70, -29.8), Vector3(3.5, 14.00, 21.4),
			"res://assets/sprites/buildings_v2/wall_block_a_glass_stair_v2", "",
			"res://assets/sprites/buildings_v2/roof_mansard_slate_v2", false
		)
		ba_f2_meshes.append_array(gf2["walls"])
		ba_roof_meshes.append_array(gf2["caps"])

	# GRAND CENTRAL PORTICO PAVILION (Floor 1 base vs Floors 2-5 + 6 Colossal Columns + Central Mansard Dome!)
	var cp_f1 := PixelMaterialFactory.make_floor_slice_metric(
		block_a, Vector3(76.5, 4.15, -29.2), Vector3(29.0, 3.55, 21.6),
		"res://assets/sprites/buildings_v2/wall_block_a_upper_v2",
		"res://assets/sprites/tiles_v2/tile_courtyard_plaza_v2",
		"res://assets/sprites/tiles_v2/tile_greybox_campus_v2",
		false, Color.WHITE, Color(0.95, 0.92, 0.84), Color(0.85, 0.84, 0.82), 0.0
	)
	ba_f1_meshes.append_array(cp_f1["walls"])
	ba_f1_meshes.append_array(cp_f1["floors"])
	ba_f1_caps.append_array(cp_f1["caps"])

	var cp_f2 := PixelMaterialFactory.make_floor_slice_metric(
		block_a, Vector3(76.5, 7.70, -29.2), Vector3(29.0, 14.00, 21.6),
		"res://assets/sprites/buildings_v2/wall_block_a_upper_v2", "",
		"res://assets/sprites/buildings_v2/roof_mansard_slate_v2", false
	)
	ba_f2_meshes.append_array(cp_f2["walls"])
	ba_roof_meshes.append_array(cp_f2["caps"])

	# Split Portico Arch Backdrop cleanly at Floor 1 (4.15..7.70m) vs Floors 2-5 (7.70..21.70m)
	# so climbing onto Lầu 1 hides Floors 2-5 cleanly with ZERO overhanging upper portico!
	var portico_lo := PixelMaterialFactory.make_wall_quad_metric(
		block_a, Vector3(76.5, 4.15, -18.35), 24.0, 3.55,
		"res://assets/sprites/buildings_v2/wall_block_a_portico_v2",
		false, 4.25, 0.0, Color.WHITE, true, true
	)
	var plo_mat := portico_lo.material_override as ShaderMaterial
	if plo_mat:
		plo_mat.set_shader_parameter("uv_scale", Vector2(1.0, 3.55 / 17.55))
		plo_mat.set_shader_parameter("uv_offset", Vector2(0.0, 14.00 / 17.55))
	ba_f1_meshes.append(portico_lo)

	var portico_hi := PixelMaterialFactory.make_wall_quad_metric(
		block_a, Vector3(76.5, 7.70, -18.35), 24.0, 14.00,
		"res://assets/sprites/buildings_v2/wall_block_a_portico_v2",
		false, 4.25, 0.0, Color.WHITE, true, true
	)
	var phi_mat := portico_hi.material_override as ShaderMaterial
	if phi_mat:
		phi_mat.set_shader_parameter("uv_scale", Vector2(1.0, 14.00 / 17.55))
		phi_mat.set_shader_parameter("uv_offset", Vector2(0.0, 0.0))
	ba_f2_meshes.append(portico_hi)

	for col_x in [65.5, 69.9, 74.3, 78.7, 83.1, 87.5]:
		var col_lo := PixelMaterialFactory.make_column_metric(
			block_a, Vector3(col_x, 4.15, -16.8), 0.58, 3.55,
			"res://assets/sprites/buildings_v2/wall_block_a_column_v2", false, 4.25, true
		)
		ba_f1_meshes.append(col_lo)
		var col_hi := PixelMaterialFactory.make_column_metric(
			block_a, Vector3(col_x, 7.70, -16.8), 0.56, 10.65,
			"res://assets/sprites/buildings_v2/wall_block_a_column_v2", false
		)
		ba_f2_meshes.append(col_hi)

	for pen_x in [67.7, 72.1, 76.5, 80.9, 85.3]:
		var pennant := PixelMaterialFactory.make_upright_sprite_metric(
			block_a, Vector3(pen_x, 6.75, -16.75), "res://assets/sprites/props_v2/prop_festive_pennants_v2", 0.025, false
		)
		ba_f1_meshes.append(pennant)

	# Projecting Portico Entablature Beam & Tall Central Mansard Dome Crown (Roof group! Trimmed cleanly to Z = -18.30m -> ZERO roof/wall overlap!)
	var ent := PixelMaterialFactory.make_floor_slice_metric(
		block_a, Vector3(76.5, 18.35, -17.20), Vector3(26.5, 3.35, 2.20),
		"res://assets/sprites/buildings_v2/wall_block_a_upper_v2", "",
		"res://assets/sprites/buildings_v2/roof_mansard_slate_v2", false
	)
	ba_roof_meshes.append_array(ent["walls"])
	ba_roof_meshes.append_array(ent["caps"])

	var dome := PixelMaterialFactory.make_floor_slice_metric(
		block_a, Vector3(76.5, 21.70, -28.0), Vector3(27.5, 5.50, 21.0),
		"res://assets/sprites/buildings_v2/roof_mansard_slate_v2", "",
		"res://assets/sprites/buildings_v2/roof_mansard_slate_v2",
		false, Color.WHITE, Color.WHITE, Color(0.84, 0.87, 0.94), 0.0
	)
	ba_roof_meshes.append_array(dome["walls"])
	ba_roof_meshes.append_array(dome["caps"])

	if occlusion:
		occlusion.register_building(
			"bldg_block_a", 17.4, 135.6, -40.6, -16.3, 27.2,
			[0.0, 4.15, 7.70],
			{0: ba_f0_meshes, 1: ba_f1_meshes, 2: ba_f2_meshes},
			{0: ba_f0_caps, 1: ba_f1_caps, 2: []},
			ba_roof_meshes,
			ba_labels
		)

	# GRAND CENTRAL STAIRS WITH WALKABLE RAMP COLLIDER + LẦU 1 PORTICO LANDING DECK!
	var stairs_root := Node3D.new()
	stairs_root.name = "BlockAGrandStairs"
	stairs_root.position = Vector3(75.5, 0.0, -13.65)
	block_a.add_child(stairs_root)

	var stairs_mesh := MeshInstance3D.new()
	var sp := PlaneMesh.new()
	sp.size = Vector2(17.0, 8.75)
	stairs_mesh.mesh = sp
	stairs_mesh.position = Vector3(0.0, 2.08, 0.0)
	stairs_mesh.rotation_degrees = Vector3(28.3, 0.0, 0.0)
	stairs_mesh.material_override = PixelMaterialFactory.make_material(
		"res://assets/sprites/buildings_v2/stairs_block_a_grand_v2", Vector2.ONE, 0.0, 1.0, false, 4.25, false, 0.0
	)
	stairs_root.add_child(stairs_mesh)

	# Walkable 3D ramp collider so player can physically climb up to Lầu 1 (+4.15m)!
	var ramp_body := StaticBody3D.new()
	var ramp_cs := CollisionShape3D.new()
	var ramp_bx := BoxShape3D.new()
	ramp_bx.size = Vector3(17.0, 0.3, 8.75)
	ramp_cs.shape = ramp_bx
	ramp_cs.position = Vector3(0.0, 1.94, 0.0)
	ramp_cs.rotation_degrees = Vector3(28.3, 0.0, 0.0)
	ramp_body.add_child(ramp_cs)
	stairs_root.add_child(ramp_body)

	# Walkable Lầu 1 Portico Landing Deck flush with top of stairs ramp (Y = 4.18m, Z = -17.45..-18.43m -> ZERO lip, ZERO Floor 1 slab overlap!)
	_add_static_box_collider(block_a, Vector3(76.5, 3.85, -17.94), Vector3(25.0, 0.30, 0.98))
	PixelMaterialFactory.make_ground_patch_metric(
		block_a, Vector3(76.5, 4.18, -17.94), Vector2(25.0, 0.98),
		"res://assets/sprites/tiles_v2/tile_courtyard_plaza_v2"
	)

	for sx_side in [-8.8, 8.8]:
		PixelMaterialFactory.make_box_metric(
			stairs_root, Vector3(sx_side, 0.0, 0.0), Vector3(0.6, 2.2, 7.8),
			"res://assets/sprites/buildings_v2/wall_block_a_column_v2",
			"res://assets/sprites/buildings_v2/wall_block_a_column_v2",
			true, false, 4.25
		)
	_add_interactable(z1, Vector3(75.5, 0.0, -9.2), "SPEAKER_NARRATOR", "narrator", "", ["OBJ_STAIRS_A_1", "OBJ_STAIRS_A_2"], 2.4)
	_add_night_lamp(z1, Vector3(70.5, 7.2, -16.2), Color(1.0, 0.78, 0.42), 2.0, 13.0)
	_add_night_lamp(z1, Vector3(76.5, 7.5, -16.0), Color(1.0, 0.80, 0.44), 2.0, 14.0)
	_add_night_lamp(z1, Vector3(82.5, 7.2, -16.2), Color(1.0, 0.78, 0.42), 2.0, 13.0)
	_add_night_lamp(z1, Vector3(30.0, 3.2, -16.5), Color(1.0, 0.82, 0.50), 1.9, 12.0)
	_add_night_lamp(z1, Vector3(115.0, 3.2, -16.5), Color(1.0, 0.82, 0.50), 1.9, 12.0)

	# East-End Neighbor: Foreign Language Center Branch 1 (floor-sliced!)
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

	# =========================================================================
	# 7. WEST SPINE ROAD, POCKET PARK, VNPT BENCHES, LAMPPOSTS & CARD-CHECK BOOTH
	# =========================================================================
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

	PixelVfxSprite3D.spawn(z1, "falling_leaves", Vector3(14.5, 0.2, -2.5), 1.0, false, 0.0)
	PixelVfxSprite3D.spawn(z1, "falling_leaves", Vector3(32.0, 0.2, -5.5), 1.0, false, 1.4)
	PixelVfxSprite3D.spawn(z1, "falling_leaves", Vector3(11.5, 0.2, -25.0), 1.0, false, 2.8)
	PixelVfxSprite3D.spawn(z1, "falling_leaves", Vector3(74.0, 0.2, -5.0), 1.0, false, 0.7)

	PixelVfxSprite3D.spawn(z1, "butterfly", Vector3(28.0, 0.35, -4.5), 0.75, false, 0.0)
	PixelVfxSprite3D.spawn(z1, "butterfly", Vector3(4.5, 0.35, -24.0), 0.75, false, 1.2)
	PixelVfxSprite3D.spawn(z1, "butterfly", Vector3(92.0, 0.35, -4.8), 0.75, false, 2.1)

	for mote_pos in [
		Vector3(10.81, 2.5, 0.2), Vector3(16.81, 2.5, 0.2),
		Vector3(21.5, 2.6, -8.6), Vector3(7.4, 2.6, -25.8), Vector3(71.12, 2.8, 0.2),
	]:
		PixelVfxSprite3D.spawn(z1, "lamp_motes", mote_pos, 0.85, true, mote_pos.x * 0.13)
