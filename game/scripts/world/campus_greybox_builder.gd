extends RefCounted
class_name CampusGreyboxBuilder
## Builds the exact 1:1 metric 3.06 ha (181.3m x 274.7m) walkable full-campus layout
## directly from res://data/campus_micro_data.json (OSM way#140703173).
##   - Zones 2-6: Accurate 1:1 building volumes (with cutaway > 4.25m), real outdoor yards
##     (Open Parking, Bright Blue San M, Library Plaza, THTH Flag Courtyard), internal roads,
##     and Gate 221 NVC so players can walk the ENTIRE 3.06 ha campus at 1:1 real-world time!
##   - Zone 1 buildings (bldg_gate2_bookshop & bldg_block_a) are delegated to Zone1ArtBuilder.

const DATA_PATH := "res://data/campus_micro_data.json"

# Exact real-world institutional heights per building (from WORLD_SCALE_SPEC.md)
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

# Subtle architectural tint per building so Zones 2-6 read clearly on walk-through
const BUILDING_TINTS := {
	"bldg_link_a_c": Color(0.92, 0.88, 0.84),
	"bldg_block_c": Color(0.95, 0.90, 0.84),
	"bldg_block_b": Color(0.96, 0.96, 0.95),
	"bldg_gym_tdtt": Color(0.92, 0.90, 0.82),
	"bldg_hall_d": Color(0.86, 0.89, 0.92),
	"bldg_library_g": Color(0.94, 0.95, 0.97),
	"bldg_hcmus_enclave_west": Color(0.95, 0.91, 0.68), # HCMUS enclave pale yellow!
	"bldg_hcmus_nuclear_lab": Color(0.95, 0.89, 0.66),
	"bldg_block_h_south": Color(0.94, 0.95, 0.96),
	"bldg_north_westwing": Color(0.92, 0.93, 0.95),
	"bldg_north_eastwing_k": Color(0.94, 0.95, 0.96),
	"bldg_thth_colonial_mid": Color(0.92, 0.78, 0.36), # Ochre-yellow French Colonial THTH!
	"bldg_block_j_thth": Color(0.92, 0.93, 0.95),
	"bldg_block_i": Color(0.96, 0.94, 0.82),
}

const ROOF_TINTS := {
	"bldg_gym_tdtt": Color(0.28, 0.56, 0.44), # Dark green metal roof!
	"bldg_thth_colonial_mid": Color(0.78, 0.34, 0.28), # Classic French red tile roof!
	"bldg_block_c": Color(0.76, 0.46, 0.32),
}


static func build_full_campus_greybox(parent: Node3D) -> void:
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

	# 2. Full-campus greybox ground base (Zones 2-6 North of Z = -40m)
	# Southern foot of L-shape (Zones 2, 3, 4: X=-14..192, Z=-144..-40)
	PixelMaterialFactory.make_ground_patch_metric(
		root, Vector3(89.0, -0.01, -92.0), Vector2(206.0, 104.0),
		"res://assets/sprites/tiles_v2/tile_greybox_campus_v2"
	)
	# Northern stem of L-shape (Zones 5 & 6: X=-14..78, Z=-286..-144)
	PixelMaterialFactory.make_ground_patch_metric(
		root, Vector3(32.0, -0.01, -215.0), Vector2(92.0, 142.0),
		"res://assets/sprites/tiles_v2/tile_greybox_campus_v2"
	)

	var txt := FileAccess.get_file_as_string(DATA_PATH)
	var data = JSON.parse_string(txt)
	if not (data is Dictionary):
		push_error("CampusGreyboxBuilder: failed to parse " + DATA_PATH)
		return

	# 3. Outdoor zones from JSON (Parking, Sân M Blue Court, THTH Flag Courtyard, Library Plaza)
	for oz_raw in data.get("outdoorZones", []):
		var oz: Dictionary = oz_raw
		var ox := float(oz.get("x", 0.0))
		var oy := float(oz.get("y", 0.0))
		var ow := float(oz.get("w", 10.0))
		var oh := float(oz.get("h", 10.0))
		var ztype := String(oz.get("type", "courtyard"))
		var cx := ox + ow * 0.5
		var cz := -(oy + oh * 0.5)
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
			root, Vector3(cx, 0.005, cz), Vector2(ow, oh), tile_path, tint
		)

	# 4. Internal East-West Road Y=108m (Z=-108m) connecting to Gate 221 NVC + North Spine Road
	PixelMaterialFactory.make_ground_patch_metric(
		root, Vector3(92.0, 0.01, -108.0), Vector2(182.0, 7.5),
		"res://assets/sprites/tiles_v2/tile_campus_drive_v2"
	)
	PixelMaterialFactory.make_ground_patch_metric(
		root, Vector3(7.5, 0.01, -162.0), Vector2(6.5, 224.0),
		"res://assets/sprites/tiles_v2/tile_campus_drive_v2"
	)

	# 5. Build all 14 Zones 2-6 buildings at exact 1:1 OSM coordinates & heights (skipping Zone 1 art buildings!)
	for b_raw in data.get("buildings", []):
		var b: Dictionary = b_raw
		var bid := String(b.get("id", ""))
		if bid == "bldg_block_a" or bid == "bldg_gate2_bookshop":
			continue # Crafted in full Sea of Stars detail by Zone1ArtBuilder!

		var bb: Dictionary = b.get("bbox", {})
		var x_min := float(bb.get("xMin", 0.0))
		var x_max := float(bb.get("xMax", 10.0))
		var y_min := float(bb.get("yMin", 0.0))
		var y_max := float(bb.get("yMax", 10.0))
		var w_m := x_max - x_min
		var d_m := y_max - y_min
		var h_m := float(BUILDING_HEIGHTS_M.get(bid, float(b.get("floors", 3)) * 3.6))

		var cx := (x_min + x_max) * 0.5
		var cz := -(y_min + y_max) * 0.5
		var f_tint: Color = BUILDING_TINTS.get(bid, Color.WHITE)
		var r_tint: Color = ROOF_TINTS.get(bid, Color.WHITE)

		var bnode := PixelMaterialFactory.make_box_metric(
			root,
			Vector3(cx, 0.0, cz),
			Vector3(w_m, h_m, d_m),
			"res://assets/sprites/buildings_v2/wall_greybox_v2",
			"res://assets/sprites/buildings_v2/roof_greybox_v2",
			true,
			h_m > 5.0, # Smart 6-11 story pixel-dithered cutaway!
			4.25,
			f_tint,
			r_tint,
			0.45
		)
		bnode.name = bid
		bnode.add_to_group("harness_building")
		bnode.set_meta("building_id", bid)
		bnode.set_meta("width_m", w_m)
		bnode.set_meta("depth_m", d_m)
		bnode.set_meta("height_m", h_m)
		bnode.set_meta("bbox_x_min", x_min)
		bnode.set_meta("bbox_x_max", x_max)
		bnode.set_meta("bbox_z_min", -y_max)
		bnode.set_meta("bbox_z_max", -y_min)

		# Clear 1:1 architectural signpost on South front face for easy real-time walking inspection
		var lbl := Label3D.new()
		lbl.text = "%s\n%.1fm × %.1fm × %.1fm" % [String(b.get("code", bid)), w_m, d_m, h_m]
		lbl.font_size = 72
		lbl.pixel_size = 0.012
		lbl.modulate = Color(1.0, 0.96, 0.84)
		lbl.outline_size = 14
		lbl.outline_modulate = Color(0.10, 0.12, 0.22)
		lbl.position = Vector3(0.0, minf(3.2, h_m * 0.6), d_m * 0.5 + 0.12)
		bnode.add_child(lbl)

	# 6. Raised Sảnh B +0.45m walk-on plinth preview in front of Block B
	PixelMaterialFactory.make_box_metric(
		root, Vector3(81.6, 0.0, -68.5), Vector3(58.0, 0.45, 5.0),
		"res://assets/sprites/tiles_v2/tile_adv_sidewalk_v2",
		"res://assets/sprites/tiles_v2/tile_adv_sidewalk_v2",
		true, false, 4.25, Color(0.95, 0.93, 0.88), Color(0.98, 0.96, 0.90), 0.15
	)

	# 7. Baobab Tree (1993) landmark marker beside Tower G West Ramp (X=50.5, Z=-124.0)
	PixelMaterialFactory.make_upright_sprite_metric(
		root, Vector3(50.5, 0.0, -124.0), "res://assets/sprites/props_v2/prop_tree_oil_v2", 0.04, true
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
