#!/usr/bin/env python3
"""
Generate scale-accurate Macro 2D Top-Down SVG map and structured JSON dataset
for HCMUE (Trường Đại học Sư phạm TP.HCM - 280 An Dương Vương, Quận 5)
from OpenStreetMap polygons + verified Google Maps / Sổ tay K51 (2025-2026) data.
"""
import json
import math
from pathlib import Path
from xml.sax.saxutils import escape

ROOT = Path("/home/kimhoanglong/agent-collab/hcmue-tale/research")
OSM_PATH = ROOT / "raw" / "osm_hcmue.json"
SVG_OUT = ROOT / "campus-macro-map.svg"
JSON_OUT = ROOT / "campus-macro-data.json"

with open(OSM_PATH, encoding="utf-8") as f:
    osm = json.load(f)

nodes = {e["id"]: e for e in osm["elements"] if e["type"] == "node"}
ways = {e["id"]: e for e in osm["elements"] if e["type"] == "way"}

campus = ways[140703173]
cpts = [(nodes[nid]["lon"], nodes[nid]["lat"]) for nid in campus["nodes"]]
min_lon = min(p[0] for p in cpts)
min_lat = min(p[1] for p in cpts)
mean_lat = (min_lat + max(p[1] for p in cpts)) / 2.0


def to_m(lon: float, lat: float) -> tuple[float, float]:
    return (
        (lon - min_lon) * 111320.0 * math.cos(math.radians(mean_lat)),
        (lat - min_lat) * 110540.0,
    )


cm = [to_m(lon, lat) for lon, lat in cpts]
# Front An Duong Vuong vector: v15 -> v18
dx, dy = cm[18][0] - cm[15][0], cm[18][1] - cm[15][1]
theta = math.atan2(dy, dx)
ox, oy = cm[15]


def rot(x: float, y: float) -> tuple[float, float]:
    rx, ry = x - ox, y - oy
    ct, st = math.cos(-theta), math.sin(-theta)
    return (round(rx * ct - ry * st, 2), round(rx * st + ry * ct, 2))


def way_rot_pts(wid: int) -> list[tuple[float, float]]:
    w = ways[wid]
    return [rot(*to_m(nodes[nid]["lon"], nodes[nid]["lat"])) for nid in w["nodes"] if nid in nodes]


def poly_area(pts: list[tuple[float, float]]) -> float:
    return round(
        abs(sum(pts[i][0] * pts[i + 1][1] - pts[i + 1][0] * pts[i][1] for i in range(len(pts) - 1))) / 2.0,
        1,
    )


def bbox(pts: list[tuple[float, float]]) -> dict:
    xs = [p[0] for p in pts]
    ys = [p[1] for p in pts]
    return {
        "xMin": round(min(xs), 1),
        "xMax": round(max(xs), 1),
        "yMin": round(min(ys), 1),
        "yMax": round(max(ys), 1),
        "widthM": round(max(xs) - min(xs), 1),
        "depthM": round(max(ys) - min(ys), 1),
        "cx": round((min(xs) + max(xs)) / 2.0, 1),
        "cy": round((min(ys) + max(ys)) / 2.0, 1),
    }


# Verified + structured metadata for all 16 OSM building footprints inside way#140703173
BUILDINGS_META = [
    {
        "id": "bldg_gate_west_bookshop",
        "osmWayId": 1043358634,
        "code": "NXB / Cổng Tây",
        "name": "Nhà sách NXB ĐHSP & Trạm bảo vệ cổng Tây",
        "zone": "zone_1_front_gate",
        "category": "service",
        "floors": "1-2 tầng",
        "confidence": "verified",
        "architecture": "Mặt tiền biển xanh 'Nhà sách và Giới thiệu sản phẩm', ngay cạnh cổng xe máy Tây & Techcombank.",
        "highlights": ["Nhà sách & Giới thiệu sản phẩm (NXB ĐHSP)", "Trạm bảo vệ / chốt xe cổng Tây 280 ADV"],
    },
    {
        "id": "bldg_block_a",
        "osmWayId": 330262019,
        "code": "NHÀ A",
        "name": "Tòa nhà A (Khu Hiệu bộ, Hành chính & Các Khoa KHGD/Ngoại ngữ)",
        "zone": "zone_1_front_gate",
        "category": "academic_admin",
        "floors": "6 tầng (Trệt + Lầu 1–5)",
        "confidence": "verified",
        "architecture": "Tân cổ điển màu trắng xám, mái mansard xanh đen, sảnh vòm kính trung tâm 6 cột lớn với hàng chữ vàng tên trường; tầng trệt mái vòm đất nung phía sân trong.",
        "highlights": [
            "Trệt: VP Đoàn–Hội (P.001), TT Tin học (P.004–005), NXB (P.007), Trạm Y tế (P.011)",
            "Lầu 1: TT HTSV (P.101), TC-HC (P.104–105), Phòng Đào tạo (P.106–107), CTCT&HSSV (P.108–110), HTQT (P.111), KHCN (P.112), NXB (P.114)",
            "Lầu 2: PTKNSP (P.201), Khảo thí (P.202/206), KH-TC (P.205), Thanh tra (P.209), NXB (P.212)",
            "Lầu 3: Khoa GD Đặc biệt (P.301–302), GD Mầm non (P.306–307), GD Tiểu học (P.308–310)",
            "Lầu 4: Khoa Tâm lý (P.401–403), Tiếng Nga (P.405/407), Tiếng Trung (P.408/410–411), Tiếng Pháp (P.409/412)",
            "Lầu 5: VP ETEP (P.502), Phòng CNTT (P.503); Hội trường A; đầu Đông mặt tiền: CN1 TT Ngoại ngữ",
        ],
    },
    {
        "id": "bldg_link_a_c",
        "osmWayId": 1085632350,
        "code": "Nối A–C",
        "name": "Khối đệm / Lối nối Nhà A – Nhà C (kế Căn tin)",
        "zone": "zone_2_central_abc",
        "category": "connector",
        "floors": "Thấp tầng / cầu nối",
        "confidence": "verified_geometry",
        "architecture": "Khối kết nối giữa cánh Đông Nhà A và cạnh Nam Nhà C, mở ra Sân Nhà C & Căn tin Sư phạm.",
        "highlights": ["Lối thông hành giữa Nhà A, Nhà C và khu Căn tin Sư phạm"],
    },
    {
        "id": "bldg_block_c",
        "osmWayId": 330262017,
        "code": "NHÀ C",
        "name": "Tòa nhà C (Giảng đường, Sau Đại học, QT-TB, Khoa Hàn & Nhật)",
        "zone": "zone_2_central_abc",
        "category": "academic_admin",
        "floors": "7–10 tầng (Trệt + Lầu 1–6+, mặt dựng kính bo cong cao tầng)",
        "confidence": "verified",
        "architecture": "Mặt Đông bo cong kính xanh lam rất đặc trưng, mái ngói đỏ gạch bậc thang, hàng cột tầng trệt, nối cầu hành lang trên cao sang Nhà B.",
        "highlights": [
            "Trệt: Phòng Quản trị – Thiết bị (P.004–006, quản lý giảng đường, căn tin, bãi xe)",
            "Lầu 1: Phòng Sau Đại học (P.102–104), Khoa GD Quốc phòng (P.106/108), VP Công đoàn",
            "Lầu 2–5: Hệ thống phòng học lý thuyết & phòng chức năng (C.xyy)",
            "Lầu 6: Khoa Tiếng Hàn Quốc (P.604/606), Khoa Tiếng Nhật (P.607/609)",
            "Phía Nam tòa nhà (Sân Nhà C): Căn tin Sư phạm (Nhà Ăn)",
        ],
    },
    {
        "id": "bldg_block_b",
        "osmWayId": 1085632346,
        "code": "NHÀ B (Sảnh B)",
        "name": "Tòa nhà B (Tòa nhà trung tâm lớn nhất — Sảnh B, 10 Khoa, Hội trường B)",
        "zone": "zone_2_central_abc",
        "category": "academic_main",
        "floors": "7 tầng (Trệt/Sảnh B + Lầu 1–6)",
        "confidence": "verified",
        "architecture": "Tòa nhà rộng nhất trường (2.617 m²), mái bằng trắng sáng, hành lang trắng nhiều tầng, cầu nối trên cao nối trực tiếp sang Nhà C, mặt Tây có lam cửa sổ lớn của Hội trường B.",
        "highlights": [
            "Trệt: Sảnh B (trái tim sinh hoạt, sự kiện CLB, bảng thông báo, thang máy)",
            "Lầu 1–3: Giảng đường, phòng học lý thuyết, phòng máy thực hành",
            "Lầu 4: Khoa KHGD (P.401–402), Ngữ văn (P.403), P.404, Địa lý (P.407/410), Lịch sử (P.408–409), GD Chính trị (P.411)",
            "Lầu 5: Khoa Sinh (P.501–502), Toán–Tin (P.503), Vật lý (P.504/509), Hóa (P.505/508), CNTT (P.506–507) & Hội trường B",
            "Lầu 6: Trung tâm Ngoại ngữ (P.601/602/608), Khoa Tiếng Anh (P.603/607), phòng thi VSTEP",
        ],
    },
    {
        "id": "bldg_gym_tdtt",
        "osmWayId": 1042586773,
        "code": "NHÀ THI ĐẤU TDTT",
        "name": "Nhà thi đấu Thể dục Thể thao & VP Khoa GD Thể chất",
        "zone": "zone_3_east_nvc_gym",
        "category": "sports",
        "floors": "2 tầng (khối mái vòm tôn xanh đậm)",
        "confidence": "verified",
        "architecture": "Mái tôn xanh đậm đặc trưng nằm góc Đông Bắc sát cổng phụ 221 Nguyễn Văn Cừ (mặt đường có cụm Trung tâm BDVH / VP ghi danh TT Tin học 221 NVC).",
        "highlights": [
            "Sân thi đấu đa năng trong nhà (cầu lông, bóng chuyền, hội thao, học GDTC)",
            "Tầng 1: Văn phòng Khoa Giáo dục Thể chất",
            "Sát cổng phụ 221 Nguyễn Văn Cừ & Circle K / GS25",
        ],
    },
    {
        "id": "bldg_hall_d",
        "osmWayId": 1042586774,
        "code": "GIẢNG ĐƯỜNG D",
        "name": "Giảng đường D / Dãy D (Bắc Nhà B)",
        "zone": "zone_4_mid_library_d",
        "category": "academic_main",
        "floors": "Nhiều tầng (cần xác minh Micro)",
        "confidence": "verified_macro_diagram",
        "architecture": "Khối nhà chữ nhật dài (43m × 12m) nằm dọc trục Đông–Tây phía Bắc đường nội bộ ngang, giữa Thư viện (Nhà G) và Nhà thi đấu TDTT, lưng giáp ranh ĐH KHTN.",
        "highlights": ["Giảng đường / phòng học tập trung phía Bắc Nhà B", "Giáp ranh khuôn viên ĐH Khoa học Tự nhiên (căn tin KHTN ở ngay bên kia tường)"],
    },
    {
        "id": "bldg_library_g",
        "osmWayId": 1085632347,
        "code": "NHÀ G (THƯ VIỆN)",
        "name": "Tòa nhà Thư viện – Nhà làm việc Giáo sư (Nhà G)",
        "zone": "zone_4_mid_library_d",
        "category": "library",
        "floors": "7 tầng (Lầu 1–7)",
        "confidence": "verified_macro_diagram",
        "architecture": "Tòa nhà 7 tầng nằm góc Tây Bắc phía sau Nhà B (dọc đường nội bộ trung tâm dẫn lên khu Bắc).",
        "highlights": [
            "Lầu 1: Quầy hướng dẫn, gửi túi xách, trưng bày/triển lãm sách",
            "Lầu 2–3: Phòng đọc & kho sách Tiếng Việt",
            "Lầu 4: Sách ngoại văn, luận văn, luận án, từ điển, tạp chí KH",
            "Lầu 5: Không gian văn hóa các nước & khu tự học",
            "Lầu 6: Phòng học nhóm sinh viên",
            "Lầu 7: Ban Giám đốc, phòng họp & bộ phận nghiệp vụ/CNTT",
        ],
    },
    {
        "id": "bldg_lecture_hall_2",
        "osmWayId": 1085632348,
        "code": "GĐ 2 / Cụm Tây Bắc",
        "name": "Giảng đường 2 (OSM: Lecture hall 2) / Khối chuyển tiếp khu Bắc",
        "zone": "zone_4_mid_library_d",
        "category": "academic_main",
        "floors": "2–4 tầng (cần xác minh Micro)",
        "confidence": "verified_osm_pending_micro",
        "architecture": "Khối nhà 20m × 35,5m (665 m²) nằm ngay ngã tư đường nội bộ Bắc–Nam và đường ngang 221 NVC, ngay phía Bắc Bãi giữ xe Tây.",
        "highlights": ["OSM gắn nhãn 'Lecture hall 2'", "Cửa ngõ chuyển tiếp từ khu Đại học (A–B–C) sang trục phía Bắc (H–I–J–K–M)"],
    },
    {
        "id": "bldg_mid_annex",
        "osmWayId": 1184231460,
        "code": "Khối phụ trợ",
        "name": "Khối phụ trợ giữa GĐ 2 và Nhà G",
        "zone": "zone_4_mid_library_d",
        "category": "service",
        "floors": "1–2 tầng (cần xác minh Micro)",
        "confidence": "inferred_pending_micro",
        "architecture": "Khối nhỏ 8m × 20m (156 m²) nằm kẹp giữa Giảng đường 2 và Nhà G (Thư viện).",
        "highlights": ["Cần đối chiếu thực địa/video ở pha Micro (nhà xe/kho/WC/phòng kỹ thuật)"],
    },
    {
        "id": "bldg_north_southwing",
        "osmWayId": 1085632339,
        "code": "Cụm Dãy H / K (Nam)",
        "name": "Khối ngang Nam cụm phía Bắc (thuộc cụm Dãy H / K)",
        "zone": "zone_5_north_sports_hk",
        "category": "academic_north",
        "floors": "2–3 tầng (cần xác minh Micro)",
        "confidence": "inferred_pending_micro",
        "architecture": "Khối ngang 42,5m × 16,7m (651 m²) ngăn cách khu Giảng đường 2 với Sân thể thao đa năng (Sân M).",
        "highlights": ["Thuộc cụm các dãy G–H–I–J–K–M phía Bắc", "Nhà H tầng 1 có Tổ Giáo dục Nữ công (P.103–105); Dãy K có Phòng thí nghiệm (sơ đồ THTH 2025–2026)"],
    },
    {
        "id": "bldg_north_westwing",
        "osmWayId": 1085632343,
        "code": "Cánh Tây Sân M (H/K)",
        "name": "Dãy cánh Tây ôm Sân M (giáp ranh Hồ bơi & Sân Lam Sơn)",
        "zone": "zone_5_north_sports_hk",
        "category": "academic_north",
        "floors": "2–3 tầng (cần xác minh Micro)",
        "confidence": "inferred_pending_micro",
        "architecture": "Dãy dài 10m × 49m (448 m²) chạy dọc biên Tây giáp Hồ bơi Lam Sơn & Nhà thi đấu Lam Sơn.",
        "highlights": ["Ôm mặt Tây của Sân M (Sân bóng rổ / thể thao đa năng)", "Thuộc cụm phòng học/thí nghiệm Dãy H–K"],
    },
    {
        "id": "bldg_north_eastwing",
        "osmWayId": 1085632342,
        "code": "Cánh Đông Sân M (H/K)",
        "name": "Dãy cánh Đông ôm Sân M (giáp ranh ĐH KHTN Block F)",
        "zone": "zone_5_north_sports_hk",
        "category": "academic_north",
        "floors": "2–3 tầng (cần xác minh Micro)",
        "confidence": "inferred_pending_micro",
        "architecture": "Dãy dài 15m × 50m (582 m²) chạy dọc biên Đông giáp Block F ĐH Khoa học Tự nhiên.",
        "highlights": ["Ôm mặt Đông của Sân M (Sân bóng rổ)", "Thuộc cụm phòng học/thí nghiệm Dãy H–K"],
    },
    {
        "id": "bldg_north_midbar",
        "osmWayId": 1042586778,
        "code": "Dãy ngang THTH (H/J)",
        "name": "Khối ngang giữa Sân M và Sân cờ Khu I–J",
        "zone": "zone_6_thth_ij",
        "category": "highschool",
        "floors": "2–3 tầng",
        "confidence": "inferred_pending_micro",
        "architecture": "Khối ngang 45m × 13m (512 m²) đóng khung mặt Bắc của Sân M và mở sang sân cờ nội khu Trường THTH – Khu I.",
        "highlights": ["Cầu nối không gian giữa Sân M và cụm lớp học Trường Trung học Thực hành"],
    },
    {
        "id": "bldg_block_j_thth",
        "osmWayId": 1085632340,
        "code": "NHÀ J (THTH)",
        "name": "Nhà J — Trường Trung học Thực hành ĐHSP",
        "zone": "zone_6_thth_ij",
        "category": "highschool",
        "floors": "2–3 tầng (mái xám/ngói)",
        "confidence": "verified",
        "architecture": "Khối dọc 11,4m × 38,3m (421 m²) ở góc Tây Bắc cùng, tiếp nối trực tiếp với Khu I.",
        "highlights": ["Văn phòng, Ban Giám hiệu, phòng giám thị & lớp học khối 10–12 Trường Trung học Thực hành ĐHSP"],
    },
    {
        "id": "bldg_block_i",
        "osmWayId": 1085632341,
        "code": "KHU I (DÃY I)",
        "name": "Khu I / Dãy I (Mái ngói đỏ lịch sử — Cực Bắc khuôn viên)",
        "zone": "zone_6_thth_ij",
        "category": "highschool",
        "floors": "2–3 tầng (mái ngói đỏ cổ điển)",
        "confidence": "verified",
        "architecture": "Khối kiến trúc mái ngói đỏ đất nung cổ điển dài 51m × 11,6m (550 m²), tạo thành chữ L với Nhà J ôm lấy khoảng sân xanh trong cùng, lưng sát tường THPT Chuyên Lê Hồng Phong.",
        "highlights": [
            "Google Maps pin 'Khu I ĐH Sư Phạm Tp.HCM' rơi chính xác lên khối này",
            "Gồm các phòng học/phòng máy (VD: I102 Khoa CNTT từng tổ chức thi) và không gian sinh hoạt THTH",
            "Điểm tận cùng phía Bắc khuôn viên, ngay sát Hẻm 320 Trần Bình Trọng & THPT Chuyên Lê Hồng Phong",
        ],
    },
]

GATES = [
    {
        "id": "gate_main_pedestrian",
        "name": "Cổng chính (Lễ tân / Đi bộ) — 280 An Dương Vương",
        "x": 67.5,
        "y": 0.0,
        "street": "Đường An Dương Vương (phía Nam)",
        "details": "Cổng sắt rèn đen rộng ngay trước sảnh vòm 6 cột Nhà A, hàng cây xanh vỉa hè, đối diện ĐH Sài Gòn.",
    },
    {
        "id": "gate_west_vehicle",
        "name": "Cổng xe máy / Bãi giữ xe Tây — 280 An Dương Vương",
        "x": 9.5,
        "y": 0.0,
        "street": "Đường An Dương Vương (góc Tây Nam)",
        "details": "Giữa Nhà sách NXB ĐHSP / Techcombank và đầu Tây Nhà A; có bảng 'ĐHSP TP.HCM – Trường THTH' & chốt dù bảo vệ; dẫn thẳng vào Bãi giữ xe Tây và trục đường nội bộ Bắc–Nam.",
    },
    {
        "id": "gate_east_nvc",
        "name": "Cổng phụ — 221 Nguyễn Văn Cừ",
        "x": 175.0,
        "y": 109.0,
        "street": "Đường Nguyễn Văn Cừ (phía Đông)",
        "details": "Hai trụ gạch nâu vàng có đèn đỉnh, biển xanh '221 NGUYỄN VĂN CỪ', cửa sắt xanh đậm; kẹp giữa Circle K/GS25 (Nam) và Nhà thi đấu TDTT (Bắc); nối thẳng đường nhựa ngang sau Nhà B & C.",
    },
]

OUTDOOR_ZONES = [
    {
        "id": "courtyard_front_abc",
        "name": "Sân Trung tâm (Sân trước Sảnh B / Giữa Nhà A–B–C)",
        "x": 18, "y": 41, "w": 84, "h": 26,
        "type": "courtyard",
        "details": "Sân lát gạch hoa văn đỏ–xám, hàng cọ & cây bóng mát, khu sinh hoạt tập trung, hội chợ CLB, lễ khai giảng và một phần bãi xe.",
    },
    {
        "id": "parking_west",
        "name": "Bãi giữ xe lớn phía Tây",
        "x": 3, "y": 14, "w": 29, "h": 90,
        "type": "parking",
        "details": "Khu gửi xe máy sinh viên & giảng viên chạy dọc phía Tây Nhà A và Nhà B dưới tán cây, nối trực tiếp từ cổng xe máy Tây 280 ADV.",
    },
    {
        "id": "canteen_yard_c",
        "name": "Sân Nhà C & Căn tin Sư phạm (Nhà Ăn)",
        "x": 124, "y": 18, "w": 36, "h": 25,
        "type": "canteen",
        "details": "Góc Đông Nam sau cánh Đông Nhà A & phía Nam Nhà C; vị trí Căn tin Sư phạm (pin Google Maps: X=130.1, Y=21.5) & chỗ ngồi ăn uống/nghỉ trưa.",
    },
    {
        "id": "court_m_basketball",
        "name": "Sân M — Sân bóng rổ / Thể thao đa năng",
        "x": 8, "y": 181, "w": 35, "h": 52,
        "type": "sports_court",
        "details": "Sân thể thao ngoài trời sơn xanh đậm/xám có kẻ vạch bóng rổ, được bao bọc bởi 4 dãy nhà cụm Bắc (Tây/Đông/Nam/Bắc).",
    },
    {
        "id": "courtyard_thth_flag",
        "name": "Sân cờ nội khu THTH – Khu I",
        "x": 10, "y": 249, "w": 48, "h": 13,
        "type": "courtyard",
        "details": "Khoảng sân xanh khép kín giữa Dãy J, Khu I mái ngói đỏ và dãy ngang phía Nam.",
    },
]

INTERNAL_PATHS = [
    {"osmWayId": 612147465, "name": "Trục đường nội bộ Tây (Cổng xe máy -> Ngã tư giữa)", "type": "spine_road"},
    {"osmWayId": 612135603, "name": "Đường sân mặt tiền Nhà A", "type": "front_drive"},
    {"osmWayId": 140703188, "name": "Trục đường nhựa ngang Đông–Tây (từ đường Tây ra Cổng 221 NVC)", "type": "east_west_road"},
    {"osmWayId": 612135601, "name": "Nhánh nối Bắc Nhà B -> Nhà G (Thư viện) & Giảng đường D", "type": "branch_road"},
    {"osmWayId": 140703193, "name": "Trục đường nội bộ phía Bắc (dọc ranh Tây lên Sân M & Khu I/J)", "type": "north_spine"},
    {"osmWayId": 140703192, "name": "Lối vòng quanh Sân M", "type": "courtyard_path"},
]

# Build structured JSON payload
campus_poly = [rot(*p) for p in cm]
buildings_json = []
for b in BUILDINGS_META:
    pts = way_rot_pts(b["osmWayId"])
    entry = dict(b)
    entry["areaM2"] = poly_area(pts)
    entry["bbox"] = bbox(pts)
    entry["polygonM"] = pts
    buildings_json.append(entry)

paths_json = []
for p in INTERNAL_PATHS:
    pts = way_rot_pts(p["osmWayId"])
    entry = dict(p)
    entry["polylineM"] = pts
    paths_json.append(entry)

# 2D Game Room/Zone Transition Graph (for Undertale / RPG Maker style maps)
GAME_GRAPH = {
    "recommendedTileScales": {
        "realistic_1_to_1": {"metersPerTile": 1.0, "pixelPerTile": 32, "fullCampusTiles": "182 x 275 tiles (nên cắt thành 6-8 map/scene rời)"},
        "undertale_compressed_2x": {"metersPerTile": 2.0, "pixelPerTile": 32, "fullCampusTiles": "91 x 138 tiles (vừa đẹp cho overworld liên thông hoặc 6 scene lớn)"},
        "rpg_stylized_3x": {"metersPerTile": 3.0, "pixelPerTile": 32, "fullCampusTiles": "61 x 92 tiles (nhịp đi bộ nhanh, không bị loãng hành lang)"},
    },
    "macroZones": [
        {"id": "zone_1_front_gate", "name": "Khu 1: Mặt tiền 280 ADV & Nhà A", "theme": "Trang nghiêm, cổ điển, nơi làm thủ tục/quest hành chính & Đoàn–Hội"},
        {"id": "zone_2_central_abc", "name": "Khu 2: Sân Trung tâm, Sảnh B, Nhà C & Căn tin", "theme": "Nhộn nhịp nhất trường — hub trung tâm, CLB, canteen, cầu nối trên cao B↔C"},
        {"id": "zone_3_east_nvc_gym", "name": "Khu 3: Trục Đông, Cổng 221 NVC & Nhà thi đấu TDTT", "theme": "Thể thao, náo nhiệt giờ tan học, cửa thông sang trục ăn vặt Nguyễn Văn Cừ"},
        {"id": "zone_4_mid_library_d", "name": "Khu 4: Thư viện Nhà G (7 tầng), Giảng đường D & GĐ 2", "theme": "Yên tĩnh, học thuật, dungeon nhiều tầng (7 tầng thư viện) & vùng chuyển tiếp"},
        {"id": "zone_5_north_sports_hk", "name": "Khu 5: Trục Bắc, Sân M (Bóng rổ) & Cụm Dãy H–K", "theme": "Nắng gió thể thao, hành lang dài giáp Hồ bơi Lam Sơn, phòng nữ công & phòng thí nghiệm"},
        {"id": "zone_6_thth_ij", "name": "Khu 6: Trường Trung học Thực hành (Nhà J) & Khu I mái ngói đỏ", "theme": "Cổ kính, yên ả, góc sâu cùng cực Bắc giáp THPT Chuyên Lê Hồng Phong"},
    ],
    "transitions": [
        {"from": "street_an_duong_vuong", "to": "zone_1_front_gate", "via": "gate_main_pedestrian", "kind": "gate"},
        {"from": "street_an_duong_vuong", "to": "parking_west", "via": "gate_west_vehicle", "kind": "gate"},
        {"from": "zone_1_front_gate", "to": "zone_2_central_abc", "via": "Sảnh vòm xuyên Nhà A / Lối hông Tây & Đông", "kind": "walkway"},
        {"from": "bldg_block_a", "to": "bldg_block_c", "via": "bldg_link_a_c", "kind": "corridor"},
        {"from": "bldg_block_b", "to": "bldg_block_c", "via": "Cầu hành lang trên cao B↔C (xác minh từ ảnh vệ tinh)", "kind": "skybridge"},
        {"from": "zone_2_central_abc", "to": "canteen_yard_c", "via": "Sân Nhà C (phía Nam Nhà C, sau cánh Đông Nhà A)", "kind": "courtyard"},
        {"from": "parking_west", "to": "zone_2_central_abc", "via": "Lối vào Sảnh B & Sân Trung tâm", "kind": "walkway"},
        {"from": "zone_2_central_abc", "to": "zone_4_mid_library_d", "via": "Trục đường nhựa ngang Y=108m & nhánh X=75m", "kind": "road"},
        {"from": "zone_4_mid_library_d", "to": "zone_3_east_nvc_gym", "via": "Trục đường nhựa ngang đi Đông ra 221 NVC", "kind": "road"},
        {"from": "zone_3_east_nvc_gym", "to": "street_nguyen_van_cu", "via": "gate_east_nvc", "kind": "gate"},
        {"from": "parking_west", "to": "zone_5_north_sports_hk", "via": "Trục đường nội bộ Tây đi thẳng Bắc qua GĐ 2", "kind": "road"},
        {"from": "zone_4_mid_library_d", "to": "zone_5_north_sports_hk", "via": "Hành lang/lối giữa GĐ 2 – Nhà G lên cụm H/K", "kind": "walkway"},
        {"from": "zone_5_north_sports_hk", "to": "zone_6_thth_ij", "via": "Xuyên Sân M (Sân bóng rổ) & trục đường Tây lên Nhà J / Khu I", "kind": "walkway"},
    ],
}

data_out = {
    "campus": {
        "name": "Trường Đại học Sư phạm Thành phố Hồ Chí Minh (HCMUE) – Cơ sở 1",
        "address": "Số 280 An Dương Vương, Phường Chợ Quán (Phường 4 cũ), Quận 5, TP. Hồ Chí Minh",
        "sideGateAddress": "Số 221 Nguyễn Văn Cừ, Phường Chợ Quán, Quận 5, TP. Hồ Chí Minh",
        "osmWayId": 140703173,
        "areaM2": poly_area(campus_poly),
        "areaHa": round(poly_area(campus_poly) / 10000.0, 2),
        "coordinateSystem": {
            "description": "Local Cartesian meters rotated so An Duong Vuong frontage aligns horizontally along Y=0 (West->East = +X, into campus South->North = +Y).",
            "originLatLon": [round(campus_pts_lat := cpts[15][1], 7), round(campus_pts_lon := cpts[15][0], 7)],
            "rotationDegCCWFromEast": round(math.degrees(theta), 2),
            "trueNorthAngleDegFromPlusY": round(math.degrees(theta), 2),
        },
        "bboxM": bbox(campus_poly),
        "boundaryPolygonM": campus_poly,
    },
    "gates": GATES,
    "outdoorZones": OUTDOOR_ZONES,
    "internalPaths": paths_json,
    "buildings": buildings_json,
    "neighbors": [
        {"side": "Nam (đối diện 280 ADV)", "name": "Trường Đại học Sài Gòn (SGU), Agribank, Hẻm 271 An Dương Vương"},
        {"side": "Đông Bắc (lõm trong chữ L)", "name": "Trường Đại học Khoa học Tự nhiên – ĐHQG TP.HCM (HCMUS, 227 Nguyễn Văn Cừ)"},
        {"side": "Đông (mặt tiền NVC)", "name": "Đường Nguyễn Văn Cừ, Circle K, GS25 (219–221 NVC), đối diện Bộ Công an & Texas Chicken"},
        {"side": "Tây Nam", "name": "Techcombank Q5, FamilyMart, tiệm photo, Trường TH Thực hành Sài Gòn, The Everrich Infinity"},
        {"side": "Tây Bắc", "name": "Hồ bơi Lam Sơn, Sân bóng đá & Nhà thi đấu Lam Sơn"},
        {"side": "Bắc (sau Khu I)", "name": "Trường THPT Chuyên Lê Hồng Phong & Hẻm 320 Trần Bình Trọng"},
    ],
    "gameDesign": GAME_GRAPH,
}

with open(JSON_OUT, "w", encoding="utf-8") as f:
    json.dump(data_out, f, ensure_ascii=False, indent=2)

# ======================== GENERATE SCALE-ACCURATE SVG ========================
# Map world X in [-55..215] (270m), Y in [-38..300] (338m)
# Scale: 4.5 px per meter -> SVG ~ 1215 x 1521 + right legend panel (420px) => 1640 x 1540
SCALE = 4.5
X_MIN_W, X_MAX_W = -48.0, 212.0
Y_MIN_W, Y_MAX_W = -34.0, 298.0
MAP_W = (X_MAX_W - X_MIN_W) * SCALE
MAP_H = (Y_MAX_W - Y_MIN_W) * SCALE
LEGEND_W = 430
PAD = 24
SVG_W = int(MAP_W + LEGEND_W + PAD * 2)
SVG_H = int(MAP_H + PAD * 2 + 56)  # +56 header


def sx(x: float) -> float:
    return round(PAD + (x - X_MIN_W) * SCALE, 1)


def sy(y: float) -> float:
    return round(PAD + 56 + (Y_MAX_W - y) * SCALE, 1)


def pts_str(pts: list[tuple[float, float]]) -> str:
    return " ".join(f"{sx(x)},{sy(y)}" for x, y in pts)


CAT_COLORS = {
    "academic_admin": ("#2563EB", "#DBEAFE", "#1E3A8A"),   # Blue
    "academic_main":  ("#0284C7", "#E0F2FE", "#0C4A6E"),   # Sky
    "library":        ("#7C3AED", "#EDE9FE", "#4C1D95"),   # Purple
    "sports":         ("#059669", "#D1FAE5", "#064E3B"),   # Emerald
    "academic_north": ("#D97706", "#FEF3C7", "#78350F"),   # Amber
    "highschool":     ("#DC2626", "#FEE2E2", "#7F1D1D"),   # Red (terracotta)
    "connector":      ("#475569", "#CBD5E1", "#1E293B"),   # Slate
    "service":        ("#64748B", "#F1F5F9", "#334155"),   # Cool grey
}

OUTDOOR_STYLES = {
    "courtyard":    ("#FDE68A", "#D97706", "0.45"),
    "parking":      ("#CBD5E1", "#475569", "0.55"),
    "canteen":      ("#FDBA74", "#C2410C", "0.55"),
    "sports_court": ("#6EE7B7", "#047857", "0.55"),
}

svg = []
svg.append(f'<svg xmlns="http://www.w3.org/2000/svg" width="{SVG_W}" height="{SVG_H}" viewBox="0 0 {SVG_W} {SVG_H}" font-family="DejaVu Sans, Arial, sans-serif">')
svg.append(f'<rect width="{SVG_W}" height="{SVG_H}" fill="#F8FAFC"/>')

# Title banner
svg.append(f'<rect x="0" y="0" width="{SVG_W}" height="56" fill="#0F172A"/>')
svg.append('<text x="24" y="26" fill="#FFFFFF" font-size="18" font-weight="bold">SƠ ĐỒ MACRO KHUÔN VIÊN HCMUE — CƠ SỞ CHÍNH 280 AN DƯƠNG VƯƠNG (CHUẨN TỈ LỆ MÉT CHO GAME 2D)</text>')
svg.append('<text x="24" y="45" fill="#94A3B8" font-size="12">Nguồn: OpenStreetMap (way#140703173, 3,06 ha) + Google Maps Vệ tinh/Street View + Sổ tay SV K51 (2025–2026) | Đã xoay 22,3° để mặt tiền An Dương Vương nằm ngang</text>')

# Map background + clip
map_x0, map_y0 = PAD, PAD + 56
svg.append(f'<defs><clipPath id="mapClip"><rect x="{map_x0}" y="{map_y0}" width="{MAP_W}" height="{MAP_H}" rx="8"/></clipPath></defs>')
svg.append(f'<rect x="{map_x0}" y="{map_y0}" width="{MAP_W}" height="{MAP_H}" fill="#EFF6FF" stroke="#CBD5E1" stroke-width="1.5" rx="8"/>')

svg.append('<g clip-path="url(#mapClip)">')

# 10m coordinate grid
for gx in range(-40, 211, 10):
    major = (gx % 50 == 0)
    col = "#CBD5E1" if major else "#E2E8F0"
    sw = "1.0" if major else "0.5"
    svg.append(f'<line x1="{sx(gx)}" y1="{map_y0}" x2="{sx(gx)}" y2="{map_y0+MAP_H}" stroke="{col}" stroke-width="{sw}"/>')
    if major and gx >= 0:
        svg.append(f'<text x="{sx(gx)+3}" y="{map_y0+13}" fill="#64748B" font-size="10">{gx}m</text>')
for gy in range(-30, 301, 10):
    major = (gy % 50 == 0)
    col = "#CBD5E1" if major else "#E2E8F0"
    sw = "1.0" if major else "0.5"
    svg.append(f'<line x1="{map_x0}" y1="{sy(gy)}" x2="{map_x0+MAP_W}" y2="{sy(gy)}" stroke="{col}" stroke-width="{sw}"/>')
    if major and gy >= 0:
        svg.append(f'<text x="{map_x0+4}" y="{sy(gy)-3}" fill="#64748B" font-size="10">{gy}m</text>')

# Neighboring institutions polygons (subtle context!)
NEIGHBOR_WAYS = [
    (140703186, "ĐH KHOA HỌC TỰ NHIÊN\n(HCMUS - 227 NVC)", "#E2E8F0", "#94A3B8"),
    (140703181, "THPT CHUYÊN LÊ HỒNG PHONG", "#E2E8F0", "#94A3B8"),
    (140703177, "Hồ bơi\nLam Sơn", "#CFFAFE", "#67E8F9"),
    (140703175, "Sân bóng &\nNTĐ Lam Sơn", "#DCFCE7", "#86EFAC"),
    (140703185, "TH Thực hành\nSài Gòn", "#E2E8F0", "#94A3B8"),
    (152993734, "ĐẠI HỌC SÀI GÒN (SGU - 273 An Dương Vương)", "#E2E8F0", "#94A3B8"),
]
for wid, label, fill, stroke in NEIGHBOR_WAYS:
    if wid in ways:
        npts = way_rot_pts(wid)
        svg.append(f'<polygon points="{pts_str(npts)}" fill="{fill}" stroke="{stroke}" stroke-width="1" stroke-dasharray="4,3" opacity="0.7"/>')
        nb = bbox(npts)
        # Clamp label inside map view
        lx = max(X_MIN_W + 18, min(X_MAX_W - 22, nb["cx"]))
        ly = max(Y_MIN_W + 10, min(Y_MAX_W - 10, nb["cy"]))
        lines = label.split("\n")
        for idx, ln in enumerate(lines):
            svg.append(f'<text x="{sx(lx)}" y="{sy(ly) + idx*13}" text-anchor="middle" fill="#64748B" font-size="10" font-weight="bold">{escape(ln)}</text>')

# Main roads: An Duong Vuong (Y=-14) & Nguyen Van Cu (X=186)
svg.append(f'<rect x="{sx(-50)}" y="{sy(-2)}" width="{(260)*SCALE}" height="{20*SCALE}" fill="#CBD5E1" opacity="0.85"/>')
svg.append(f'<line x1="{sx(-50)}" y1="{sy(-12)}" x2="{sx(215)}" y2="{sy(-12)}" stroke="#FFFFFF" stroke-width="2" stroke-dasharray="12,10"/>')
svg.append(f'<text x="{sx(80)}" y="{sy(-15)}" text-anchor="middle" fill="#334155" font-size="13" font-weight="bold">ĐƯỜNG AN DƯƠNG VƯƠNG (Mặt tiền chính — 280 ADV)</text>')

svg.append(f'<rect x="{sx(178)}" y="{sy(300)}" width="{24*SCALE}" height="{335*SCALE}" fill="#CBD5E1" opacity="0.85"/>')
svg.append(f'<line x1="{sx(190)}" y1="{sy(300)}" x2="{sx(190)}" y2="{sy(-35)}" stroke="#FFFFFF" stroke-width="2" stroke-dasharray="12,10"/>')
svg.append(f'<text x="{sx(193)}" y="{sy(75)}" text-anchor="middle" fill="#334155" font-size="13" font-weight="bold" transform="rotate(-90 {sx(193)} {sy(75)})">ĐƯỜNG NGUYỄN VĂN CỪ (Cổng phụ 221 NVC)</text>')

# HCMUE Campus Boundary Polygon
svg.append(f'<polygon points="{pts_str(campus_poly)}" fill="#FEFCE8" stroke="#15803D" stroke-width="3"/>')

# Outdoor Zones (Parking, Courtyards, Canteen, Basketball Court)
for oz in OUTDOOR_ZONES:
    fill, stroke, op = OUTDOOR_STYLES[oz["type"]]
    svg.append(
        f'<rect x="{sx(oz["x"])}" y="{sy(oz["y"]+oz["h"])}" width="{oz["w"]*SCALE}" height="{oz["h"]*SCALE}" '
        f'fill="{fill}" stroke="{stroke}" stroke-width="1.2" stroke-dasharray="5,3" opacity="{op}" rx="4"/>'
    )
    cx = oz["x"] + oz["w"] / 2.0
    cy = oz["y"] + oz["h"] / 2.0
    svg.append(f'<text x="{sx(cx)}" y="{sy(cy)}" text-anchor="middle" fill="#1E293B" font-size="9.5" font-weight="bold">{escape(oz["name"])}</text>')

# Internal pathways from OSM
for p in paths_json:
    svg.append(f'<polyline points="{pts_str(p["polylineM"])}" fill="none" stroke="#94A3B8" stroke-width="6" stroke-linecap="round" stroke-linejoin="round" opacity="0.75"/>')
    svg.append(f'<polyline points="{pts_str(p["polylineM"])}" fill="none" stroke="#FFFFFF" stroke-width="1.2" stroke-dasharray="6,6" opacity="0.9"/>')

# Skybridge B <-> C visual indicator
svg.append(f'<line x1="{sx(127)}" y1="{sy(70)}" x2="{sx(127)}" y2="{sy(63)}" stroke="#0F172A" stroke-width="5"/>')
svg.append(f'<line x1="{sx(127)}" y1="{sy(70)}" x2="{sx(127)}" y2="{sy(63)}" stroke="#FACC15" stroke-width="2" stroke-dasharray="3,2"/>')

# All 16 Buildings from exact OSM polygons
for idx, b in enumerate(buildings_json, 1):
    stroke, fill, text_col = CAT_COLORS[b["category"]]
    dashed = ' stroke-dasharray="4,2"' if b["confidence"] == "inferred_pending_micro" else ""
    svg.append(f'<polygon points="{pts_str(b["polygonM"])}" fill="{fill}" stroke="{stroke}" stroke-width="2"{dashed}/>')
    bx, by = b["bbox"]["cx"], b["bbox"]["cy"]
    # Number badge + short code
    svg.append(f'<circle cx="{sx(bx)}" cy="{sy(by)-10}" r="9" fill="{stroke}"/>')
    svg.append(f'<text x="{sx(bx)}" y="{sy(by)-6.5}" text-anchor="middle" fill="#FFFFFF" font-size="9.5" font-weight="bold">{idx}</text>')
    svg.append(f'<text x="{sx(bx)}" y="{sy(by)+9}" text-anchor="middle" fill="{text_col}" font-size="9.5" font-weight="bold">{escape(b["code"])}</text>')

# Gates
for g in GATES:
    svg.append(f'<circle cx="{sx(g["x"])}" cy="{sy(g["y"])}" r="8" fill="#EF4444" stroke="#FFFFFF" stroke-width="2"/>')
    svg.append(f'<text x="{sx(g["x"])}" y="{sy(g["y"])+3.5}" text-anchor="middle" fill="#FFFFFF" font-size="10" font-weight="bold">G</text>')

# Gate callout labels
svg.append(f'<rect x="{sx(43)}" y="{sy(-2.5)}" width="165" height="17" fill="#DC2626" rx="3"/>')
svg.append(f'<text x="{sx(43)+82.5}" y="{sy(-2.5)+12}" text-anchor="middle" fill="#FFFFFF" font-size="9.5" font-weight="bold">CỔNG CHÍNH 280 ADV (Đi bộ)</text>')

svg.append(f'<rect x="{sx(-18)}" y="{sy(-2.5)}" width="145" height="17" fill="#DC2626" rx="3"/>')
svg.append(f'<text x="{sx(-18)+72.5}" y="{sy(-2.5)+12}" text-anchor="middle" fill="#FFFFFF" font-size="9.5" font-weight="bold">CỔNG XE MÁY (Tây)</text>')

svg.append(f'<rect x="{sx(142)}" y="{sy(113)}" width="142" height="17" fill="#DC2626" rx="3"/>')
svg.append(f'<text x="{sx(142)+71}" y="{sy(113)+12}" text-anchor="middle" fill="#FFFFFF" font-size="9.5" font-weight="bold">CỔNG PHỤ 221 NVC</text>')

# Compass Rose (showing True North rotated +22.3° clockwise from map Up)
comp_x, comp_y = sx(158), sy(265)
svg.append(f'<circle cx="{comp_x}" cy="{comp_y}" r="28" fill="#FFFFFF" stroke="#64748B" stroke-width="1.5" opacity="0.95"/>')
# True North arrow rotated +22.32 deg CW
ang_n = math.radians(22.32)
nx, ny = comp_x + 20 * math.sin(ang_n), comp_y - 20 * math.cos(ang_n)
svg.append(f'<line x1="{comp_x}" y1="{comp_y}" x2="{nx:.1f}" y2="{ny:.1f}" stroke="#DC2626" stroke-width="2.5"/>')
svg.append(f'<circle cx="{nx:.1f}" cy="{ny:.1f}" r="3" fill="#DC2626"/>')
svg.append(f'<text x="{comp_x+10}" y="{comp_y-14}" fill="#DC2626" font-size="9.5" font-weight="bold">N thật</text>')
svg.append(f'<text x="{comp_x}" y="{comp_y+18}" text-anchor="middle" fill="#475569" font-size="8.5">+22.3°</text>')

# Scale Bar (50 meters = 225 px)
sb_x, sb_y = sx(-40), sy(285)
svg.append(f'<rect x="{sb_x-6}" y="{sb_y-18}" width="242" height="36" fill="#FFFFFF" stroke="#94A3B8" rx="4" opacity="0.92"/>')
svg.append(f'<rect x="{sb_x}" y="{sb_y}" width="{25*SCALE}" height="6" fill="#0F172A"/>')
svg.append(f'<rect x="{sb_x+25*SCALE}" y="{sb_y}" width="{25*SCALE}" height="6" fill="#FFFFFF" stroke="#0F172A"/>')
svg.append(f'<text x="{sb_x}" y="{sb_y-4}" fill="#0F172A" font-size="9.5" font-weight="bold">0m</text>')
svg.append(f'<text x="{sb_x+25*SCALE}" y="{sb_y-4}" text-anchor="middle" fill="#0F172A" font-size="9.5">25m</text>')
svg.append(f'<text x="{sb_x+50*SCALE}" y="{sb_y-4}" text-anchor="end" fill="#0F172A" font-size="9.5" font-weight="bold">50m (=25 tile @2m)</text>')

svg.append('</g>')  # end mapClip

# ======================== RIGHT LEGEND PANEL ========================
lx0 = map_x0 + MAP_W + 16
ly = map_y0
svg.append(f'<rect x="{lx0}" y="{ly}" width="{LEGEND_W-16}" height="{MAP_H}" fill="#FFFFFF" stroke="#CBD5E1" stroke-width="1.5" rx="8"/>')

cur_y = ly + 26
svg.append(f'<text x="{lx0+14}" y="{cur_y}" fill="#0F172A" font-size="14" font-weight="bold">DANH MỤC 16 KHỐI CÔNG TRÌNH</text>')
cur_y += 18
svg.append(f'<text x="{lx0+14}" y="{cur_y}" fill="#64748B" font-size="10">Viền liền = đã xác minh | Viền đứt = cần đối chiếu Micro</text>')
cur_y += 18

for idx, b in enumerate(buildings_json, 1):
    stroke, fill, text_col = CAT_COLORS[b["category"]]
    svg.append(f'<circle cx="{lx0+22}" cy="{cur_y-4}" r="8.5" fill="{stroke}"/>')
    svg.append(f'<text x="{lx0+22}" y="{cur_y-0.5}" text-anchor="middle" fill="#FFFFFF" font-size="9" font-weight="bold">{idx}</text>')
    title = f'{b["code"]} — {b["areaM2"]:.0f} m² ({b["floors"]})'
    svg.append(f'<text x="{lx0+36}" y="{cur_y-1}" fill="#0F172A" font-size="10.5" font-weight="bold">{escape(title[:54])}</text>')
    cur_y += 14
    sub = b["name"]
    if len(sub) > 58:
        sub = sub[:57] + "…"
    svg.append(f'<text x="{lx0+36}" y="{cur_y-1}" fill="#475569" font-size="9.5">{escape(sub)}</text>')
    cur_y += 17

# Legend section 2: Color & Symbol Key
cur_y += 10
svg.append(f'<line x1="{lx0+14}" y1="{cur_y}" x2="{lx0+LEGEND_W-30}" y2="{cur_y}" stroke="#E2E8F0"/>')
cur_y += 22
svg.append(f'<text x="{lx0+14}" y="{cur_y}" fill="#0F172A" font-size="13" font-weight="bold">CHÚ GIẢI PHÂN LOẠI &amp; KHU VỰC</text>')
cur_y += 18

legend_items = [
    ("#2563EB", "#DBEAFE", "Hành chính & Học tập chính (Nhà A, C)"),
    ("#0284C7", "#E0F2FE", "Giảng đường trung tâm (Nhà B, GĐ D, GĐ 2)"),
    ("#7C3AED", "#EDE9FE", "Thư viện – Nhà làm việc Giáo sư (Nhà G, 7 tầng)"),
    ("#059669", "#D1FAE5", "Thể thao trong nhà (Nhà thi đấu TDTT)"),
    ("#D97706", "#FEF3C7", "Cụm phía Bắc (Dãy H / K — cần đối chiếu Micro)"),
    ("#DC2626", "#FEE2E2", "Trường THTH (Nhà J) & Khu I mái ngói đỏ"),
    ("#D97706", "#FDE68A", "Sân trung tâm / Sân cờ"),
    ("#C2410C", "#FDBA74", "Căn tin Sư phạm (Sân Nhà C)"),
    ("#475569", "#CBD5E1", "Bãi giữ xe Tây"),
    ("#047857", "#6EE7B7", "Sân M — Sân bóng rổ ngoài trời"),
]
for st_c, fl_c, lbl in legend_items:
    svg.append(f'<rect x="{lx0+16}" y="{cur_y-10}" width="16" height="12" fill="{fl_c}" stroke="{st_c}" stroke-width="1.5" rx="2"/>')
    svg.append(f'<text x="{lx0+40}" y="{cur_y}" fill="#1E293B" font-size="10.5">{escape(lbl)}</text>')
    cur_y += 20

# Game 2D Tilemap Quick Reference Box
cur_y += 12
svg.append(f'<rect x="{lx0+14}" y="{cur_y}" width="{LEGEND_W-44}" height="150" fill="#F1F5F9" stroke="#94A3B8" rx="6"/>')
cur_y += 20
svg.append(f'<text x="{lx0+24}" y="{cur_y}" fill="#0F172A" font-size="12" font-weight="bold">THAM CHIẾU TILEMAP CHO GAME 2D</text>')
cur_y += 18
tile_notes = [
    "• Kích thước khuôn viên xoay chuẩn: ~181m × 275m (3,06 ha)",
    "• Hình dạng chữ L ôm Nam & Tây ĐH Khoa học Tự nhiên",
    "• Tỉ lệ 1:1 (1m = 1 tile): 182 × 275 tiles (nên tách 6 scene)",
    "• Tỉ lệ Undertale (2m = 1 tile): 91 × 138 tiles",
    "• Tỉ lệ RPG nhanh (3m = 1 tile): 61 × 92 tiles",
    "• 3 cổng ra vào: 280 ADV (đi bộ), 280 ADV (xe máy), 221 NVC",
    "• Điểm kết nối đắt giá: Cầu nối trên cao Nhà B ↔ Nhà C",
]
for note in tile_notes:
    svg.append(f'<text x="{lx0+24}" y="{cur_y}" fill="#334155" font-size="10">{escape(note)}</text>')
    cur_y += 16

svg.append('</svg>')

with open(SVG_OUT, "w", encoding="utf-8") as f:
    f.write("\n".join(svg))

print(f"Generated SVG: {SVG_OUT} ({SVG_OUT.stat().st_size:,} bytes, {SVG_W}x{SVG_H}px)")
print(f"Generated JSON: {JSON_OUT} ({JSON_OUT.stat().st_size:,} bytes, {len(buildings_json)} buildings)")
