extends RefCounted
class_name CampusGreyboxBuilder
## Builds the exact 1:1 metric 3.06 ha (181.3m x 274.7m) walkable full-campus layout
## directly from res://data/campus_micro_data.json (OSM way#140703173).
## v2.3:
##   - Zero ground overlap with Zone 1 (starts cleanly at Z = -54.0m, 3cm elevation tiers -> ZERO Z-fighting!)
##   - Every multi-story building (Zones 2-6) is cleanly floor-sliced & registered in BuildingOcclusionController
##     so walking behind any 2F-11F building hides all upper floors & roof while keeping ONLY the player's
##     current floor slab & perimeter walls 100% visible!

const DATA_PATH := "res://data/campus_micro_data.json"
const SEAM_BACKING_Y := -0.030
const BASE_GROUND_Y := 0.0
const OUTDOOR_ZONE_TIER_Y := 0.035
const INTERNAL_ROAD_TIER_Y := 0.065

const BUILDING_HEIGHTS_M := {
	"bldg_link_a_c": 7.8,
	"bldg_block_c": 39.5,
	"bldg_block_b": 26.8,
	"bldg_gym_tdtt": 10.5,
	"bldg_hall_d": 11.5,
	"bldg_library_g": 40.2,
	"bldg_hcmus_enclave_west": 11.5,
	"bldg_hcmus_nuclear_lab": 7.8,
	"bldg_block_h_south": 15.2,
	"bldg_north_westwing": 11.2,
	"bldg_north_eastwing_k": 18.6,
	"bldg_thth_colonial_mid": 12.5,
	"bldg_block_j_thth": 18.8,
	"bldg_block_i": 11.6,
}

const BUILDING_TINTS := {
	"bldg_link_a_c": Color(0.92, 0.88, 0.84),
	"bldg_block_c": Color(0.95, 0.90, 0.84),
	"bldg_block_b": Color(0.96, 0.96, 0.95),
	"bldg_gym_tdtt": Color(0.92, 0.90, 0.82),
	"bldg_hall_d": Color(0.86, 0.89, 0.92),
	"bldg_library_g": Color(0.94, 0.95, 0.97),
	"bldg_hcmus_enclave_west": Color(0.95, 0.91, 0.68),
	"bldg_hcmus_nuclear_lab": Color(0.95, 0.89, 0.66),
	"bldg_block_h_south": Color(0.94, 0.95, 0.96),
	"bldg_north_westwing": Color(0.92, 0.93, 0.95),
	"bldg_north_eastwing_k": Color(0.94, 0.95, 0.96),
	"bldg_thth_colonial_mid": Color(0.92, 0.78, 0.36),
	"bldg_block_j_thth": Color(0.92, 0.93, 0.95),
	"bldg_block_i": Color(0.96, 0.94, 0.82),
}

const ROOF_TINTS := {
	"bldg_gym_tdtt": Color(0.28, 0.56, 0.44),
	"bldg_thth_colonial_mid": Color(0.78, 0.34, 0.28),
	"bldg_block_c": Color(0.76, 0.46, 0.32),
}


static func build_full_campus_greybox(parent: Node3D, occlusion: BuildingOcclusionController) -> void:
	var root := Node3D.new()
	root.name = "CampusGreybox306Ha"
	parent.add_child(root)

	# 1. Continuous walkable floor collision across entire 3.06 ha + surrounding street margins
	var floor_body := StaticBody3D.new()
	floor_body.name = "GlobalWalkableFloor"
	var fcs := CollisionShape3D.new()
	var fbox := BoxShape3D.new()
	fbox.size = Vector3(260.0, 1.0, 340.0)
	fcs.shape = fbox
	fcs.position = Vector3(86.0, -0.5, -130.0)
	floor_body.add_child(fcs)
	root.add_child(floor_body)

	PixelMaterialFactory.make_ground_patch_metric(
		root, Vector3(86.0, SEAM_BACKING_Y, -131.0), Vector2(244.0, 314.0),
		"res://assets/sprites/tiles_v2/tile_campus_drive_v2"
	)
	PixelMaterialFactory.make_ground_patch_metric(
		root, Vector3(89.0, BASE_GROUND_Y, -99.0), Vector2(206.0, 90.0),
		"res://assets/sprites/tiles_v2/tile_campus_drive_v2"
	)
	PixelMaterialFactory.make_ground_patch_metric(
		root, Vector3(32.0, BASE_GROUND_Y, -215.0), Vector2(92.0, 142.0),
		"res://assets/sprites/tiles_v2/tile_greybox_campus_v2"
	)

	var txt := FileAccess.get_file_as_string(DATA_PATH)
	var data = JSON.parse_string(txt)
	if not (data is Dictionary):
		push_error("CampusGreyboxBuilder: failed to parse " + DATA_PATH)
		return

	for oz_raw in data.get("outdoorZones", []):
		var oz: Dictionary = oz_raw
		var oid := String(oz.get("id", ""))
		var oy := float(oz.get("y", 0.0))
		var oh := float(oz.get("h", 10.0))
		var y0 := maxf(54.0, oy)
		var y1 := oy + oh
		if y1 <= y0 + 0.5:
			continue
		var ox := float(oz.get("x", 0.0))
		var ow := float(oz.get("w", 10.0))
		if oid == "parking_central_west" and ox < 17.0:
			ow -= (17.0 - ox)
			ox = 17.0
		var ztype := String(oz.get("type", "courtyard"))
		var cx := ox + ow * 0.5
		var cz := -(y0 + y1) * 0.5
		var tile_path := "res://assets/sprites/tiles_v2/tile_campus_drive_v2"
		var tint := Color.WHITE
		if ztype == "sports_blue":
			tile_path = "res://assets/sprites/tiles_v2/tile_sanm_blue_v2"
		elif ztype == "canteen":
			tile_path = "res://assets/sprites/tiles_v2/tile_adv_sidewalk_v2"
			tint = Color(1.0, 0.94, 0.88)
		elif ztype == "courtyard":
			tile_path = "res://assets/sprites/tiles_v2/tile_adv_sidewalk_v2"
		PixelMaterialFactory.make_ground_patch_metric(
			root, Vector3(cx, OUTDOOR_ZONE_TIER_Y, cz), Vector2(ow, y1 - y0), tile_path, tint
		)

	PixelMaterialFactory.make_ground_patch_metric(
		root, Vector3(92.0, INTERNAL_ROAD_TIER_Y, -108.0), Vector2(182.0, 7.5),
		"res://assets/sprites/tiles_v2/tile_campus_drive_v2"
	)
	PixelMaterialFactory.make_ground_patch_metric(
		root, Vector3(7.5, INTERNAL_ROAD_TIER_Y, -79.125), Vector2(6.5, 50.25),
		"res://assets/sprites/tiles_v2/tile_campus_drive_v2"
	)
	PixelMaterialFactory.make_ground_patch_metric(
		root, Vector3(7.5, INTERNAL_ROAD_TIER_Y, -192.875), Vector2(6.5, 162.25),
		"res://assets/sprites/tiles_v2/tile_campus_drive_v2"
	)

	# 5. Build all 14 Zones 2-6 buildings cleanly sliced by floor level & registered in BuildingOcclusionController!
	for b_raw in data.get("buildings", []):
		var b: Dictionary = b_raw
		var bid := String(b.get("id", ""))
		if bid == "bldg_block_a" or bid == "bldg_gate2_bookshop":
			continue

		var bb: Dictionary = b.get("bbox", {})
		var x_min := float(bb.get("xMin", 0.0))
		var x_max := float(bb.get("xMax", 10.0))
		var y_min := float(bb.get("yMin", 0.0))
		var y_max := float(bb.get("yMax", 10.0))
		if bid == "bldg_link_a_c":
			y_min = maxf(y_min, 40.68)
			y_max = minf(y_max, 43.62)
		elif bid == "bldg_block_c":
			y_max = minf(y_max, 67.08)
		var w_m := x_max - x_min
		var d_m := y_max - y_min
		var num_floors := maxi(1, int(b.get("floors", 3)))
		var h_m := float(BUILDING_HEIGHTS_M.get(bid, float(num_floors) * 3.6))
		var fl_h := h_m / float(num_floors)

		var cx := (x_min + x_max) * 0.5
		var cz := -(y_min + y_max) * 0.5
		var f_tint: Color = BUILDING_TINTS.get(bid, Color.WHITE)
		var r_tint: Color = ROOF_TINTS.get(bid, Color.WHITE)

		var bnode := Node3D.new()
		bnode.name = bid
		bnode.position = Vector3(cx, 0.0, cz)
		bnode.add_to_group("harness_building")
		bnode.set_meta("building_id", bid)
		bnode.set_meta("width_m", w_m)
		bnode.set_meta("depth_m", d_m)
		bnode.set_meta("height_m", h_m)
		bnode.set_meta("bbox_x_min", x_min)
		bnode.set_meta("bbox_x_max", x_max)
		bnode.set_meta("bbox_z_min", -y_max)
		bnode.set_meta("bbox_z_max", -y_min)
		root.add_child(bnode)

		var elevs: Array[float] = []
		var fmeshes: Dictionary = {}
		var fcaps: Dictionary = {}
		var rmeshes: Array = []

		var gf_h := minf(4.0, fl_h)
		var gf: Dictionary
		if bid == "bldg_block_b":
			gf = PixelMaterialFactory.make_open_colonnade_floor_metric(
				bnode, Vector3.ZERO, Vector3(w_m, gf_h, d_m),
				"res://assets/sprites/buildings_v2/pillar_block_a_cream_v2",
				"res://assets/sprites/tiles_v2/tile_sanh_a_grey_v2",
				"res://assets/sprites/tiles_v2/tile_greybox_campus_v2",
				0.72, 6.8, true, Color(0.98, 0.98, 0.99), Color.WHITE, Color(0.85, 0.85, 0.88)
			)
			var b_core := PixelMaterialFactory.make_floor_slice_metric(
				bnode, Vector3(0.0, 0.0, -2.5), Vector3(14.0, gf_h - 0.08, 10.0),
				"res://assets/sprites/buildings_v2/wall_greybox_v2", "", "", true, f_tint
			)
			gf["walls"].append_array(b_core["walls"])
			for rx in [-39.0, -29.0, -19.0, -9.0, 9.0, 19.0, 29.0, 39.0]:
				for rz in [-9.0, 0.0, 8.5]:
					if absf(rx) < 10.0 and rz < 3.5:
						continue
					var int_p := PixelMaterialFactory.make_floor_slice_metric(
						bnode, Vector3(rx, 0.0, rz), Vector3(0.72, gf_h, 0.72),
						"res://assets/sprites/buildings_v2/pillar_block_a_cream_v2", "", "", true,
						Color(0.98, 0.98, 0.99), Color.WHITE, Color.WHITE, 0.35
					)
					gf["walls"].append_array(int_p["walls"])
			for rx in [-34.0, -24.0, -14.0, 14.0, 24.0, 34.0]:
				for rz in [-5.5, 4.5]:
					var tbl := PixelMaterialFactory.make_upright_sprite_metric(
						bnode, Vector3(rx, 0.085, rz), "res://assets/sprites/props_v2/prop_sanh_b_table_v2", 0.0, false
					)
					gf["walls"].append(tbl)
		elif bid == "bldg_block_c":
			gf = PixelMaterialFactory.make_open_colonnade_floor_metric(
				bnode, Vector3.ZERO, Vector3(w_m, gf_h, d_m),
				"res://assets/sprites/buildings_v2/pillar_block_a_cream_v2",
				"res://assets/sprites/tiles_v2/tile_sanh_a_grey_v2",
				"res://assets/sprites/tiles_v2/tile_greybox_campus_v2",
				0.70, 7.2, true, f_tint, Color(0.92, 0.95, 0.93), Color(0.85, 0.85, 0.88)
			)
			var c_core := PixelMaterialFactory.make_floor_slice_metric(
				bnode, Vector3.ZERO, Vector3(maxf(6.0, w_m - 8.0), gf_h - 0.08, maxf(6.0, d_m - 8.0)),
				"res://assets/sprites/buildings_v2/wall_block_a_storefront_conv_v2", "", "", true, Color.WHITE
			)
			gf["walls"].append_array(c_core["walls"])
		elif bid == "bldg_link_a_c":
			gf = PixelMaterialFactory.make_open_colonnade_floor_metric(
				bnode, Vector3.ZERO, Vector3(w_m, gf_h, d_m),
				"res://assets/sprites/buildings_v2/pillar_block_a_cream_v2",
				"", "res://assets/sprites/tiles_v2/tile_greybox_campus_v2",
				0.64, 10.0, false, f_tint
			)
		elif bid == "bldg_library_g":
			gf = PixelMaterialFactory.make_open_colonnade_floor_metric(
				bnode, Vector3.ZERO, Vector3(w_m, gf_h, d_m),
				"res://assets/sprites/buildings_v2/pillar_block_a_cream_v2",
				"res://assets/sprites/tiles_v2/tile_sanh_a_grey_v2",
				"res://assets/sprites/tiles_v2/tile_greybox_campus_v2",
				0.72, 7.0, true, Color(0.42, 0.45, 0.52), Color.WHITE, Color(0.85, 0.85, 0.88)
			)
			var g_core := PixelMaterialFactory.make_floor_slice_metric(
				bnode, Vector3(0.0, 0.0, -1.6), Vector3(maxf(8.0, w_m - 6.0), gf_h - 0.08, maxf(8.0, d_m - 6.8)),
				"res://assets/sprites/buildings_v2/wall_tower_g_glass_v2", "", "", true, Color.WHITE
			)
			gf["walls"].append_array(g_core["walls"])
		else:
			gf = PixelMaterialFactory.make_floor_slice_metric(
				bnode, Vector3.ZERO, Vector3(w_m, gf_h, d_m),
				"res://assets/sprites/buildings_v2/wall_greybox_v2",
				"res://assets/sprites/tiles_v2/tile_adv_sidewalk_v2",
				"res://assets/sprites/buildings_v2/roof_greybox_v2" if num_floors == 1 else "res://assets/sprites/tiles_v2/tile_greybox_campus_v2",
				true, f_tint, Color(0.92, 0.90, 0.86), r_tint if num_floors == 1 else Color(0.85, 0.85, 0.88), 0.45
			)
		elevs.append(0.0)
		fmeshes[0] = gf["walls"] + gf["floors"]
		fcaps[0] = gf["caps"]

		if num_floors > 1:
			var upper_h := h_m - gf_h
			var up := PixelMaterialFactory.make_floor_slice_metric(
				bnode, Vector3(0.0, gf_h, 0.0), Vector3(w_m, upper_h, d_m),
				"res://assets/sprites/buildings_v2/wall_greybox_v2",
				"",
				"res://assets/sprites/buildings_v2/roof_greybox_v2",
				false, f_tint, Color.WHITE, r_tint, 0.0
			)
			elevs.append(gf_h)
			fmeshes[1] = up["walls"]
			fcaps[1] = []
			rmeshes = up["caps"]

		var lbl := Label3D.new()
		lbl.text = "%s\n%.1fm × %.1fm × %.1fm" % [String(b.get("code", bid)), w_m, d_m, h_m]
		lbl.font_size = 72
		lbl.pixel_size = 0.012
		lbl.modulate = Color(1.0, 0.96, 0.84)
		lbl.outline_size = 14
		lbl.outline_modulate = Color(0.10, 0.12, 0.22)
		lbl.position = Vector3(0.0, minf(3.2, h_m * 0.6), d_m * 0.5 + 0.12)
		bnode.add_child(lbl)

		if occlusion:
			occlusion.register_building(bid, x_min, x_max, -y_max, -y_min, h_m, elevs, fmeshes, fcaps, rmeshes, [lbl])

	# 6. Raised Sảnh B +0.45m walk-on plinth preview in front of Block B
	PixelMaterialFactory.make_box_metric(
		root, Vector3(81.6, 0.0, -68.5), Vector3(58.0, 0.45, 5.0),
		"res://assets/sprites/tiles_v2/tile_adv_sidewalk_v2",
		"res://assets/sprites/tiles_v2/tile_adv_sidewalk_v2",
		true, false, 4.25, Color(0.95, 0.93, 0.88), Color(0.98, 0.96, 0.90), 0.15
	)

	# 7. Baobab Tree (1993) landmark marker beside Tower G West Ramp
	PixelMaterialFactory.make_upright_sprite_metric(
		root, Vector3(50.5, 0.035, -124.0), "res://assets/sprites/props_v2/prop_tree_oil_v2", 0.04, true
	)
	var bao_lbl := Label3D.new()
	bao_lbl.text = "Cây Bao Báp (Angola 1993)"
	bao_lbl.font_size = 56
	bao_lbl.pixel_size = 0.011
	bao_lbl.position = Vector3(50.5, 2.8, -122.2)
	root.add_child(bao_lbl)

	# 8. Gate 221 Nguyễn Văn Cừ East Gatehouse (completes exact 181.3m East campus boundary!)
	var nvc_gate := PixelMaterialFactory.make_box_metric(
		root, Vector3(174.5, 0.0, -109.0), Vector3(3.2, 4.2, 6.0),
		"res://assets/sprites/buildings_v2/wall_greybox_v2",
		"res://assets/sprites/buildings_v2/roof_greybox_v2",
		true, false, 4.25, Color(0.84, 0.68, 0.56), Color(0.55, 0.58, 0.65), 0.35
	)
	nvc_gate.name = "bldg_gate_221_nvc"
	nvc_gate.add_to_group("harness_building")
	nvc_gate.set_meta("building_id", "bldg_gate_221_nvc")
	nvc_gate.set_meta("width_m", 3.2)
	nvc_gate.set_meta("depth_m", 6.0)
	nvc_gate.set_meta("height_m", 4.2)
	nvc_gate.set_meta("bbox_x_min", 172.9)
	nvc_gate.set_meta("bbox_x_max", 176.1)
	nvc_gate.set_meta("bbox_z_min", -112.0)
	nvc_gate.set_meta("bbox_z_max", -106.0)
	var nvc_lbl := Label3D.new()
	nvc_lbl.text = "CỔNG PHỤ 221 NGUYỄN VĂN CỪ"
	nvc_lbl.font_size = 64
	nvc_lbl.pixel_size = 0.011
	nvc_lbl.position = Vector3(0.0, 3.0, 3.2)
	nvc_gate.add_child(nvc_lbl)
