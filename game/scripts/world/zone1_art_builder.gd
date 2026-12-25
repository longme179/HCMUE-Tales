extends RefCounted
class_name Zone1ArtBuilder
## Builds the 100% Sea of Stars-Grade Zone 1 Starting Map (~150m x 60m) at STRICT 1:1 REAL-WORLD METERS!
## Covers:
##   - 280 An Duong Vuong Street, Zebra Crosswalk, Red-White Saigon Curb, Rainwater Puddles
##   - 4.2m Wide Terrazzo Sidewalk, Street Oil Trees (#30, #28...), Pedestrian Rails, Bus Stop, Snack Cart
##   - Gate 2 (6.0m clear opening, X=13.81m), Guard Booth w/ Crimson THTH Sign, NXB Bookshop & Photocopy, Vine Canopy
##   - Wrought-Iron Perimeter Fence, Clipped Hedges, Ceremonial Gate 1 (8.0m closed, X=75.12m)
##   - Front Yard Driveways, Symmetrical Tufted-Edge Lawns, Flagpole, I ♥ HCMUE, Royal Palms, 36 Majors Board
##   - Full 118.2m x 24.3m x 25.5m Block A (7-segment symmetry, Terracotta Ground Colonnade, Curved Glass Canopy,
##     6 Colossal 3D Columns, Arched Portico w/ Gold Lettering, 4-Red-Stripe Grand Stairs, Slate Mansard Roof + Cutaway!)
##   - West Spine Road + Pocket Park + VNPT Benches -> Vine-Draped Card-Check Booth (Z = -48.0m)


static func _add_night_lamp(parent: Node3D, pos: Vector3, col: Color, energy: float, rng: float) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.position = pos
	l.light_color = col
	l.light_energy = 0.0 # Driven dynamically by CampusAtmosphereController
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


static func build_zone1(parent: Node3D) -> void:
	var z1 := Node3D.new()
	z1.name = "Zone1SeaOfStars"
	parent.add_child(z1)

	# =========================================================================
	# 1. STREET, SIDEWALK, CURBS, CROSSWALK & CAMPUS DRIVEWAYS (100% 0-MIXEL!)
	# =========================================================================
	# 280 An Duong Vuong Street Asphalt (extended -28..184m X, Z = 4.2..24.0m -> ZERO edge void!)
	PixelMaterialFactory.make_ground_patch_metric(
		z1, Vector3(78.0, 0.0, 14.1), Vector2(212.0, 19.8),
		"res://assets/sprites/tiles_v2/tile_adv_asphalt_v2"
	)
	# Zebra Crosswalk outside Bookshop / West edge of Gate 2 (X = 3.5..10.5m, Z = 5.0..14.0m)
	PixelMaterialFactory.make_ground_patch_metric(
		z1, Vector3(7.0, 0.012, 9.5), Vector2(7.0, 9.0),
		"res://assets/sprites/tiles_v2/tile_crosswalk_v2"
	)
	# 280 ADV 4.2m-Wide Terrazzo Sidewalk (40x40cm tiles, X = -28..184m, Z = 0.0..4.2m)
	PixelMaterialFactory.make_ground_patch_metric(
		z1, Vector3(78.0, 0.02, 2.1), Vector2(212.0, 4.2),
		"res://assets/sprites/tiles_v2/tile_adv_sidewalk_v2"
	)
	# Smooth concrete vehicular driveway aprons cutting through sidewalk at Gate 2 & Gate 1
	PixelMaterialFactory.make_ground_patch_metric(
		z1, Vector3(13.81, 0.028, 2.1), Vector2(6.4, 4.3),
		"res://assets/sprites/tiles_v2/tile_campus_drive_v2"
	)
	PixelMaterialFactory.make_ground_patch_metric(
		z1, Vector3(75.12, 0.028, 2.1), Vector2(8.4, 4.3),
		"res://assets/sprites/tiles_v2/tile_campus_drive_v2"
	)

	# Iconic Red-and-White Painted Saigon Street Curb (0.16m tall 3D curb along Z = 4.2m, split at Gate 2 & Gate 1)
	for seg in [[-28.0, 10.6], [17.0, 70.9], [79.3, 184.0]]:
		var sx0: float = seg[0]
		var sx1: float = seg[1]
		PixelMaterialFactory.make_box_metric(
			z1, Vector3((sx0 + sx1) * 0.5, 0.0, 4.2), Vector3(sx1 - sx0, 0.16, 0.28),
			"res://assets/sprites/tiles_v2/tile_curb_redwhite_v2",
			"res://assets/sprites/tiles_v2/tile_curb_redwhite_v2",
			false, false, 4.25, Color.WHITE, Color.WHITE, 0.0
		)

	# Front Yard & West Spine Campus Internal Drive (X = -16..168m, Z = 0.0..-54.0m)
	PixelMaterialFactory.make_ground_patch_metric(
		z1, Vector3(76.0, 0.01, -27.0), Vector2(184.0, 54.0),
		"res://assets/sprites/tiles_v2/tile_campus_drive_v2"
	)

	# Warm Sunlit HCMUE Patterned Courtyard Flagstones across Block A Front Promenade & Gate 1 Ceremonial Axis!
	PixelMaterialFactory.make_ground_patch_metric(
		z1, Vector3(76.5, 0.02, -13.6), Vector2(124.0, 10.6),
		"res://assets/sprites/tiles_v2/tile_courtyard_plaza_v2"
	)
	PixelMaterialFactory.make_ground_patch_metric(
		z1, Vector3(75.12, 0.022, -4.6), Vector2(12.2, 9.2),
		"res://assets/sprites/tiles_v2/tile_courtyard_plaza_v2"
	)

	# West Spine Road Terrazzo Pedestrian Sidewalks on BOTH flanks (X = 6.2..8.1m & X = 15.5..17.4m, Z = -12..-50m!)
	PixelMaterialFactory.make_ground_patch_metric(
		z1, Vector3(7.15, 0.022, -31.0), Vector2(1.9, 38.0),
		"res://assets/sprites/tiles_v2/tile_adv_sidewalk_v2"
	)
	PixelMaterialFactory.make_ground_patch_metric(
		z1, Vector3(16.45, 0.022, -31.0), Vector2(1.9, 38.0),
		"res://assets/sprites/tiles_v2/tile_adv_sidewalk_v2"
	)
	# Painted road edge curb lines + storm drain grates along West Spine & 280 ADV gutters
	for dg_pos in [Vector3(11.2, 0.024, 4.4), Vector3(16.2, 0.024, 4.4), Vector3(8.3, 0.024, -22.0), Vector3(15.2, 0.024, -31.0), Vector3(70.5, 0.024, 4.4)]:
		PixelMaterialFactory.make_ground_patch_metric(
			z1, dg_pos, Vector2(1.15, 0.85),
			"res://assets/sprites/props_v2/prop_drain_grate_v2"
		)

	# Subtle shimmering Saigon rainwater puddles with dark wet-rim & sky reflections
	PixelMaterialFactory.make_puddle(z1, Vector3(23.2, 0.015, -12.6), Vector2(2.8, 1.7), true)
	PixelMaterialFactory.make_puddle(z1, Vector3(11.8, 0.015, -24.5), Vector2(2.6, 1.6), true)
	PixelMaterialFactory.make_puddle(z1, Vector3(95.0, 0.015, -12.0), Vector2(3.2, 1.9), true)

	# =========================================================================
	# 2. SYMMETRICAL FRONT LAWNS WITH ORGANIC TUFTED GRASS EDGES (NO RECTANGLES!)
	# =========================================================================
	var lawns := [
		{"x0": 18.5, "x1": 69.5, "z0": -0.7, "z1": -8.2}, # West Front Lawn
		{"x0": 80.7, "x1": 134.0, "z0": -0.7, "z1": -8.2}, # East Front Lawn
		{"x0": -1.5, "x1": 6.2, "z0": -14.0, "z1": -45.0}, # West Pocket Park Lawn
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
			z1, Vector3(cx, 0.03, cz), Vector2(w, d),
			"res://assets/sprites/tiles_v2/tile_lawn_grass_v2"
		)
		# Organic tufted grass overhang + white curb strip along South & North borders!
		PixelMaterialFactory.make_ground_patch_metric(
			z1, Vector3(cx, 0.045, lz0 + 0.15), Vector2(w, 0.88),
			"res://assets/sprites/tiles_v2/tile_lawn_edge_v2"
		)
		PixelMaterialFactory.make_ground_patch_metric(
			z1, Vector3(cx, 0.045, lz1 - 0.15), Vector2(w, 0.88),
			"res://assets/sprites/tiles_v2/tile_lawn_edge_v2"
		)
	# East tufted grass curb border along West Pocket Park facing West Spine Road (X = 6.2m, Z = -14..-45m!)
	var west_park_edge := PixelMaterialFactory.make_ground_patch_metric(
		z1, Vector3(6.2, 0.046, -29.5), Vector2(31.0, 0.88),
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

	# Twin Gate 2 Pillars (center 13.81m -> West 10.81m, East 16.81m = exact 6.0m opening!)
	for px in [10.81, 16.81]:
		PixelMaterialFactory.make_upright_sprite_metric(
			z1, Vector3(px, 0.0, 0.0), "res://assets/sprites/props_v2/prop_gate_pillar_v2", 0.0, true, false, 2.6
		)
		_add_static_box_collider(z1, Vector3(px, 0.0, 0.0), Vector3(0.65, 3.6, 0.65))
		_add_night_lamp(z1, Vector3(px, 3.55, 0.4), Color(1.0, 0.82, 0.44), 3.2, 11.0)

	# Lush Rangoon Creeper Vine Canopy cascading over East side of Gate 2!
	PixelMaterialFactory.make_upright_sprite_metric(
		z1, Vector3(18.6, 0.8, 0.18), "res://assets/sprites/props_v2/prop_vine_canopy_v2", 0.03, true
	)
	PixelMaterialFactory.make_upright_sprite_metric(
		z1, Vector3(22.2, 0.7, 0.18), "res://assets/sprites/props_v2/prop_vine_canopy_v2", 0.03, true
	)

	# Gate 2 Bookshop & Guard Booth Complex (bldg_gate2_bookshop: X=0.4..11.0, Z=-0.1..-12.4 -> 10.6m x 12.3m!)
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

	# Guard Booth right beside West Gate 2 pillar (4.17m W x 3.2m D x 4.27m H incl. crimson THTH signboard!)
	PixelMaterialFactory.make_box_metric(
		bookshop_root, Vector3(8.5, 0.0, -1.7), Vector3(4.17, 4.27, 3.2),
		"res://assets/sprites/buildings_v2/wall_guard_booth_v2",
		"res://assets/sprites/buildings_v2/roof_greybox_v2",
		true, false, 4.25, Color.WHITE, Color(0.82, 0.80, 0.76), 0.35
	)
	_add_night_lamp(z1, Vector3(8.5, 2.6, 0.6), Color(1.0, 0.86, 0.56), 2.4, 8.5)

	# NXB ĐHSP Bookshop & Photocopy Storefront immediately West of Guard Booth (6.0m W x 12.3m D x 4.12m H)
	PixelMaterialFactory.make_box_metric(
		bookshop_root, Vector3(3.4, 0.0, -6.25), Vector3(6.0, 4.12, 12.3),
		"res://assets/sprites/buildings_v2/wall_bookshop_v2",
		"res://assets/sprites/buildings_v2/roof_greybox_v2",
		true, false, 4.25, Color.WHITE, Color(0.75, 0.78, 0.82), 0.35
	)
	_add_night_lamp(z1, Vector3(3.4, 2.8, 0.8), Color(0.92, 0.94, 1.0), 2.2, 8.5)

	# Street-front Neighboring Shop West of Bookshop (X=-16..-0.2m -> prevents left camera edge void!)
	PixelMaterialFactory.make_box_metric(
		z1, Vector3(-8.2, 0.0, -7.5), Vector3(15.6, 8.2, 14.5),
		"res://assets/sprites/buildings_v2/wall_greybox_v2",
		"res://assets/sprites/buildings_v2/roof_greybox_v2",
		true, true, 4.25, Color(0.92, 0.90, 0.85), Color(0.72, 0.74, 0.78), 0.45
	)

	# Gate 2 Street Snack Cart (BÒ BÍA + Orange Umbrella + Red Plastic Table/Stools + Blue Cooler)
	PixelMaterialFactory.make_upright_sprite_metric(
		z1, Vector3(6.4, 0.02, 2.75), "res://assets/sprites/props_v2/prop_snack_cart_v2", 0.015, true
	)
	_add_static_box_collider(z1, Vector3(6.4, 0.0, 2.75), Vector3(2.4, 2.0, 1.1))
	_add_night_lamp(z1, Vector3(6.4, 2.1, 3.0), Color(1.0, 0.76, 0.38), 2.2, 7.5)

	# Parked Saigon Motorbikes & Potted Bougainvillea Urns along Gate 2 & Front Courtyard
	for mpos in [Vector3(1.2, 0.02, 3.1), Vector3(9.4, 0.02, 2.9), Vector3(19.6, 0.02, 2.9), Vector3(15.6, 0.02, -19.5), Vector3(15.6, 0.02, -23.0), Vector3(15.6, 0.02, -31.5), Vector3(15.6, 0.02, -35.0)]:
		PixelMaterialFactory.make_upright_sprite_metric(
			z1, mpos, "res://assets/sprites/props_v2/prop_motorbike_v2", 0.0, true
		)
	for urn_pos in [Vector3(10.6, 0.02, 1.5), Vector3(16.9, 0.02, 1.5), Vector3(24.0, 0.02, -17.6), Vector3(31.5, 0.02, -17.6), Vector3(66.5, 0.02, -9.8), Vector3(84.5, 0.02, -9.8), Vector3(67.2, 4.15, -16.8), Vector3(83.8, 4.15, -16.8), Vector3(16.4, 0.02, -26.5)]:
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

	# Gate 1 Closed Ornate Double-Leaf Iron Gate + Monumental Pillars
	PixelMaterialFactory.make_upright_sprite_metric(
		z1, Vector3(75.12, 0.0, 0.0), "res://assets/sprites/props_v2/prop_gate1_closed_v2", 0.0, true
	)
	_add_static_box_collider(z1, Vector3(75.12, 0.0, 0.0), Vector3(8.0, 2.8, 0.5))
	_add_interactable(z1, Vector3(75.12, 0.0, 0.8), "SPEAKER_NARRATOR", "narrator", "", ["OBJ_GATE1_1", "OBJ_GATE1_2"], 2.2)

	for g1x in [71.12, 79.12]:
		PixelMaterialFactory.make_upright_sprite_metric(
			z1, Vector3(g1x, 0.0, 0.0), "res://assets/sprites/props_v2/prop_gate1_pillar_v2", 0.0, true, false, 2.8
		)
		_add_night_lamp(z1, Vector3(g1x, 3.85, 0.5), Color(1.0, 0.84, 0.46), 3.4, 12.0)

	# Wrought-iron fence bays along 280 ADV (West of Gate 1: 17.2..70.7m, East of Gate 1: 79.6..136.5m)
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
			# Clipped lush hedge backing the iron fence inside campus
			PixelMaterialFactory.make_upright_sprite_metric(
				z1, Vector3(bx, 0.02, -0.55), "res://assets/sprites/props_v2/prop_hedge_clipped_v2", 0.02, true
			)
			if bay_idx % 2 == 1 and fx + 3.75 < fx_end - 1.0:
				PixelMaterialFactory.make_upright_sprite_metric(
					z1, Vector3(fx + 3.75, 0.0, 0.05), "res://assets/sprites/props_v2/prop_gate_pillar_v2", 0.0, true, false, 2.4
				)
				_add_night_lamp(z1, Vector3(fx + 3.75, 3.45, 0.5), Color(1.0, 0.82, 0.48), 2.4, 9.5)
			fx += 3.75
			bay_idx += 1

	# Iconic HCMC Royal-Blue Bus Stop Shelter ("Trạm xe buýt ĐH Sư phạm") outside Gate 1!
	PixelMaterialFactory.make_upright_sprite_metric(
		z1, Vector3(64.2, 0.02, 3.15), "res://assets/sprites/props_v2/prop_bus_stop_v2", 0.0, true, false, 2.2
	)
	_add_night_lamp(z1, Vector3(64.2, 2.5, 3.5), Color(0.84, 0.92, 1.0), 2.5, 9.0)

	# Black tubular pedestrian guardrails along outer sidewalk curb East of Gate 2
	for rx in [23.0, 26.4, 33.0, 36.4, 43.0, 46.4, 53.0, 56.4, 86.0, 89.4, 96.0, 99.4, 106.0, 116.0, 126.0]:
		PixelMaterialFactory.make_upright_sprite_metric(
			z1, Vector3(rx, 0.02, 3.95), "res://assets/sprites/props_v2/prop_curb_rail_v2", 0.0, true
		)

	# Towering Mature Saigon Street Oil Trees ("Cây dầu") along 280 ADV Curb (every ~9.5m!)
	for ox in [-12.0, -2.0, 9.2, 19.6, 29.8, 39.8, 49.8, 59.6, 82.8, 92.8, 102.8, 112.8, 122.8, 132.8, 144.0, 155.0]:
		PixelMaterialFactory.make_upright_sprite_metric(
			z1, Vector3(ox, 0.02, 3.75), "res://assets/sprites/props_v2/prop_tree_oil_v2", 0.045, true
		)

	# =========================================================================
	# 5. FRONT YARD LANDMARKS: ROYAL PALMS, FLAGPOLE, I ♥ HCMUE, 36 MAJORS, TREES
	# =========================================================================
	# Royal Palms accenting East & West front lawns (with stone planter rings!) + formal row behind North facade of Block A!
	for px in [25.0, 38.0, 52.0, 98.0, 112.0, 126.0]:
		PixelMaterialFactory.make_upright_sprite_metric(
			z1, Vector3(px, 0.03, -4.55), "res://assets/sprites/props_v2/prop_planter_ring_v2", 0.0, false
		)
		PixelMaterialFactory.make_upright_sprite_metric(
			z1, Vector3(px, 0.03, -4.6), "res://assets/sprites/props_v2/prop_palm_royal_v2", 0.055, true
		)
	for px_north in [28.0, 40.0, 52.0, 64.0, 86.0, 98.0, 110.0, 122.0]:
		PixelMaterialFactory.make_upright_sprite_metric(
			z1, Vector3(px_north, 0.01, -42.5), "res://assets/sprites/props_v2/prop_palm_royal_v2", 0.055, true
		)

	# Ornate Campus Lampposts along Front Courtyard & Gate 1 Ceremonial Plaza (glowing warmly at Sunset 17:00 & Night!)
	for lp_pos in [Vector3(21.5, 0.02, -8.8), Vector3(34.0, 0.02, -8.8), Vector3(50.0, 0.02, -8.8), Vector3(69.2, 0.02, -4.5), Vector3(81.2, 0.02, -4.5), Vector3(95.0, 0.02, -8.8), Vector3(114.0, 0.02, -8.8)]:
		PixelMaterialFactory.make_upright_sprite_metric(
			z1, lp_pos, "res://assets/sprites/props_v2/prop_lamp_post_v2", 0.0, true, false, 2.2
		)
		_add_night_lamp(z1, lp_pos + Vector3(0.0, 3.6, 0.5), Color(1.0, 0.80, 0.44), 2.1, 11.0)

	# Two prominent rounded courtyard shade trees flanking the Grand Central Stairs shoulders!
	for tx in [64.2, 86.8]:
		PixelMaterialFactory.make_upright_sprite_metric(
			z1, Vector3(tx, 0.03, -10.8), "res://assets/sprites/props_v2/prop_tree_courtyard_v2", 0.04, true
		)

	# Vietnamese Flagpole (West of central axial drive) & "I ♥ HCMUE" Floral Check-In (East of central drive!)
	PixelMaterialFactory.make_upright_sprite_metric(
		z1, Vector3(65.5, 0.03, -5.6), "res://assets/sprites/props_v2/prop_flagpole_v2", 0.02, true
	)
	PixelMaterialFactory.make_upright_sprite_metric(
		z1, Vector3(85.8, 0.03, -6.0), "res://assets/sprites/props_v2/prop_love_hcmue_v2", 0.0, true, false, 2.0
	)
	_add_interactable(z1, Vector3(85.8, 0.0, -5.2), "SPEAKER_NARRATOR", "narrator", "", ["OBJ_LOVE_SIGN_1", "OBJ_LOVE_SIGN_2"], 2.2)

	# 36 Majors Board outside left flank of Grand Stairs
	PixelMaterialFactory.make_upright_sprite_metric(
		z1, Vector3(62.2, 0.01, -14.8), "res://assets/sprites/props_v2/prop_board_36_v2", 0.0, true
	)
	_add_interactable(z1, Vector3(62.2, 0.0, -14.0), "SPEAKER_NARRATOR", "narrator", "", ["OBJ_BOARD_36_1", "OBJ_BOARD_36_2"], 2.0)

	# =========================================================================
	# 6. FULL 118.2m × 24.3m × 25.5m TÒA NHÀ A (7-SEGMENT NEOCLASSICAL MASSING!)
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

	# Main Ground Floor Terracotta Colonnade Core (Y = 0.0..4.15m, full 118.2m x 22.0m, Z = -18.6..-40.6m)
	PixelMaterialFactory.make_box_metric(
		block_a, Vector3(76.5, 0.0, -29.6), Vector3(118.2, 4.15, 22.0),
		"res://assets/sprites/buildings_v2/wall_block_a_terracotta_v2",
		"res://assets/sprites/buildings_v2/roof_mansard_slate_v2",
		true, false, 4.25, Color.WHITE, Color.WHITE, 0.45
	)

	# Continuous Curved Black-Steel & Cyan-Glass Canopy projecting 2.8m over Ground Colonnade (West & East wings!)
	for c_span in [[17.4, 61.5], [91.5, 135.6]]:
		var cx0: float = c_span[0]
		var cx1: float = c_span[1]
		var canopy := PixelMaterialFactory.make_ground_patch_metric(
			block_a, Vector3((cx0 + cx1) * 0.5, 3.65, -17.2), Vector2(cx1 - cx0, 2.8),
			"res://assets/sprites/buildings_v2/canopy_glass_curved_v2", Color.WHITE, true
		)
		canopy.rotation_degrees = Vector3(10.0, 0.0, 0.0) # Gentle forward slope matching real canopy!

	# Royal-Blue "TRUNG TÂM THỂ THAO GIẢI TRÍ & SỨC KHỎE" sign at West end bay of Block A + big black letter "A"!
	PixelMaterialFactory.make_upright_sprite_metric(
		block_a, Vector3(20.5, 2.6, -18.45), "res://assets/sprites/props_v2/prop_sign_sports_v2", 0.0, false
	)
	var letter_a := Label3D.new()
	letter_a.text = "A"
	letter_a.font_size = 140
	letter_a.pixel_size = 0.0085
	letter_a.modulate = Color(0.14, 0.16, 0.22)
	letter_a.position = Vector3(22.5, 5.2, -18.35)
	block_a.add_child(letter_a)

	# Upper Neoclassical White Stories (Lầu 1-5: Y = 4.15..21.70m = 17.55m, Cutaway enabled > 4.25m!)
	# West End Pavilion (17.4..34.4m), Main West Wing (37.9..62.0m), Main East Wing (91.0..115.1m), East End Pavilion (118.6..135.6m)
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
		PixelMaterialFactory.make_box_metric(
			block_a, Vector3(w_cx, 4.15, float(wing["z_c"])), Vector3(w_w, 17.55, float(wing["d"])),
			"res://assets/sprites/buildings_v2/wall_block_a_upper_v2",
			"res://assets/sprites/buildings_v2/roof_mansard_slate_v2",
			false, true, 4.25, Color.WHITE, Color.WHITE, 0.0
		)
		# Dark Slate Mansard Roof Crown (Y = 21.70..25.50m)
		PixelMaterialFactory.make_box_metric(
			block_a, Vector3(w_cx, 21.70, float(wing["z_c"])), Vector3(w_w - 0.6, float(wing["roof_h"]), float(wing["d"]) - 1.2),
			"res://assets/sprites/buildings_v2/roof_mansard_slate_v2",
			"res://assets/sprites/buildings_v2/roof_mansard_slate_v2",
			false, true, 4.25, Color.WHITE, Color(0.86, 0.88, 0.94), 0.0
		)

	# 2 Continuous 5-Story Dark-Green Vertical Glass Stair Curtain-Wall Bays (X=34.4..37.9 & X=115.1..118.6)
	for gbx in [36.15, 116.85]:
		PixelMaterialFactory.make_box_metric(
			block_a, Vector3(gbx, 4.15, -29.8), Vector3(3.5, 17.55, 21.4),
			"res://assets/sprites/buildings_v2/wall_block_a_glass_stair_v2",
			"res://assets/sprites/buildings_v2/roof_mansard_slate_v2",
			false, true, 4.25
		)

	# GRAND CENTRAL PORTICO PAVILION (X = 62.0..91.0m = 29.0m wide, projecting forward to Z = -17.4m!)
	# Backing arched glass wall w/ Gold University Lettering (recessed behind the 6 colossal columns!)
	PixelMaterialFactory.make_box_metric(
		block_a, Vector3(76.5, 4.15, -29.2), Vector3(29.0, 17.55, 21.6),
		"res://assets/sprites/buildings_v2/wall_block_a_upper_v2",
		"res://assets/sprites/buildings_v2/roof_mansard_slate_v2",
		false, true, 4.25
	)
	PixelMaterialFactory.make_wall_quad_metric(
		block_a, Vector3(76.5, 4.15, -18.35), 24.0, 17.55,
		"res://assets/sprites/buildings_v2/wall_block_a_portico_v2",
		true, 4.25, 0.0, Color.WHITE, true, true
	)
	# 6 Colossal Smooth White 3D Classical Columns spanning Lầu 1-4 (14.2m tall, at Z = -16.8m!)
	for col_x in [65.5, 69.9, 74.3, 78.7, 83.1, 87.5]:
		PixelMaterialFactory.make_column_metric(
			block_a, Vector3(col_x, 4.15, -16.8), 0.58, 14.2,
			"res://assets/sprites/buildings_v2/wall_block_a_column_v2",
			true, 4.25
		)
	# Projecting Portico Entablature Beam & Tall Central Mansard Dome Crown (total ridge 27.2m!)
	PixelMaterialFactory.make_box_metric(
		block_a, Vector3(76.5, 18.35, -17.5), Vector3(26.5, 3.35, 2.8),
		"res://assets/sprites/buildings_v2/wall_block_a_upper_v2",
		"res://assets/sprites/buildings_v2/roof_mansard_slate_v2",
		false, true, 4.25
	)
	PixelMaterialFactory.make_box_metric(
		block_a, Vector3(76.5, 21.70, -28.0), Vector3(27.5, 5.50, 21.0),
		"res://assets/sprites/buildings_v2/roof_mansard_slate_v2",
		"res://assets/sprites/buildings_v2/roof_mansard_slate_v2",
		false, true, 4.25, Color.WHITE, Color(0.84, 0.87, 0.94), 0.0
	)

	# GRAND CENTRAL STAIRS WITH EXACTLY 4 CRIMSON-RED RUNNER STRIPES (X=67.0..84.0m, Z=-9.8..-17.5m, rising 0..4.15m!)
	var stairs_root := Node3D.new()
	stairs_root.name = "BlockAGrandStairs"
	stairs_root.position = Vector3(75.5, 0.0, -13.65)
	block_a.add_child(stairs_root)
	# Sloped visual surface matching exact 17.0m width x 8.75m slope length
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
	# Solid side balustrade walls framing the grand stairs
	for sx_side in [-8.8, 8.8]:
		PixelMaterialFactory.make_box_metric(
			stairs_root, Vector3(sx_side, 0.0, 0.0), Vector3(0.6, 2.2, 7.8),
			"res://assets/sprites/buildings_v2/wall_block_a_column_v2",
			"res://assets/sprites/buildings_v2/wall_block_a_column_v2",
			true, false, 4.25
		)
	_add_interactable(z1, Vector3(75.5, 0.0, -9.2), "SPEAKER_NARRATOR", "narrator", "", ["OBJ_STAIRS_A_1", "OBJ_STAIRS_A_2"], 2.4)
	# Warm Portico Sconces & Front Colonnade Lamps (activate softly at 17:00 Sunset & full warm glow at 19:30 Night!)
	_add_night_lamp(z1, Vector3(70.5, 7.2, -16.2), Color(1.0, 0.78, 0.42), 2.2, 13.0)
	_add_night_lamp(z1, Vector3(76.5, 7.5, -16.0), Color(1.0, 0.80, 0.44), 2.2, 14.0)
	_add_night_lamp(z1, Vector3(82.5, 7.2, -16.2), Color(1.0, 0.78, 0.42), 2.2, 13.0)
	_add_night_lamp(z1, Vector3(30.0, 3.2, -16.5), Color(1.0, 0.82, 0.50), 2.0, 12.0)
	_add_night_lamp(z1, Vector3(115.0, 3.2, -16.5), Color(1.0, 0.82, 0.50), 2.0, 12.0)

	# East-End Neighbor: Foreign Language Center Branch 1 (X=137..151m, Z=-0.2..-14m)
	PixelMaterialFactory.make_box_metric(
		z1, Vector3(144.0, 0.0, -7.2), Vector3(14.0, 4.2, 13.6),
		"res://assets/sprites/buildings_v2/wall_flc_branch1_v2",
		"res://assets/sprites/buildings_v2/roof_greybox_v2",
		true, false, 4.25
	)

	# =========================================================================
	# 7. WEST SPINE ROAD, POCKET PARK, VNPT BENCHES, LAMPPOSTS & CARD-CHECK BOOTH
	# =========================================================================
	# Lush shade trees, planter rings, VNPT stone benches, recycling bins & ornate lampposts along West Pocket Park!
	for ty in [-16.0, -24.5, -33.0, -41.5]:
		PixelMaterialFactory.make_upright_sprite_metric(
			z1, Vector3(2.8, 0.03, ty), "res://assets/sprites/props_v2/prop_tree_courtyard_v2", 0.04, true
		)
	for by in [-19.5, -28.0, -37.0]:
		PixelMaterialFactory.make_upright_sprite_metric(
			z1, Vector3(4.9, 0.03, by), "res://assets/sprites/props_v2/prop_bench_vnpt_v2", 0.0, true
		)
		PixelMaterialFactory.make_upright_sprite_metric(
			z1, Vector3(6.8, 0.025, by + 0.4), "res://assets/sprites/props_v2/prop_trash_bin_v2", 0.0, true
		)
	for lpy in [-16.5, -26.0, -35.5, -44.0]:
		PixelMaterialFactory.make_upright_sprite_metric(
			z1, Vector3(7.4, 0.025, lpy), "res://assets/sprites/props_v2/prop_lamp_post_v2", 0.0, true, false, 2.2
		)
		_add_night_lamp(z1, Vector3(7.4, 3.6, lpy + 0.5), Color(1.0, 0.80, 0.44), 2.1, 10.5)
	_add_interactable(z1, Vector3(4.9, 0.0, -19.0), "SPEAKER_NARRATOR", "narrator", "", ["OBJ_BENCH_VNPT_1", "OBJ_BENCH_VNPT_2"], 1.8)

	# Vine-Draped Parking Card-Check Booth at exact real-world position (X=13.0m, Z=-48.0m!)
	PixelMaterialFactory.make_upright_sprite_metric(
		z1, Vector3(13.0, 0.01, -48.0), "res://assets/sprites/props_v2/prop_card_booth_v2", 0.03, true, false, 2.2
	)
	_add_interactable(z1, Vector3(13.0, 0.0, -46.6), "SPEAKER_NARRATOR", "narrator", "", ["OBJ_CARD_BOOTH_1", "OBJ_CARD_BOOTH_2"], 2.2)
	_add_night_lamp(z1, Vector3(13.0, 3.1, -47.2), Color(0.84, 0.96, 1.0), 2.8, 10.5)
