#!/usr/bin/env python3
"""
Master Micro-Level Asset Generator for HCMUE (280 An Dương Vương, Quận 5, TP.HCM).
Synthesizes:
  - OpenStreetMap vector footprints (way#140703173)
  - Google Maps Satellite / Street View / 360° Photo Spheres
  - Official Sổ tay Sinh viên K51 (2025-2026) & SoDoHCMUE.jpg
  - 10 analyzed YouTube campus/POV/official videos (2019–July 2026)

Outputs:
  1. research/campus-macro-map.svg              (Updated v2 scale-accurate master map with all video corrections)
  2. research/micro-zone-1-2-abc-canteen.svg    (Micro blueprint: Gates 1-2, Parking, Nhà A, Nhà B, Nhà C, Căn tin)
  3. research/micro-zone-3-4-library-g-gym.svg  (Micro blueprint: Gate 221 NVC, NTĐ TDTT, GĐ D, HCMUS enclave, Nhà G 11 floors + Baobab)
  4. research/micro-zone-5-6-north-thth.svg     (Micro blueprint: Tòa H, Sân M blue court, French Colonial wing, Dãy J 5F, Dãy I 3F, THTH canteen)
  5. research/campus-micro-data.json            (Complete structured JSON for 2D top-down tilemap/RPG engines)
"""
import json
import math
from pathlib import Path
from xml.sax.saxutils import escape

ROOT = Path("/home/kimhoanglong/agent-collab/hcmue-tale/research")
OSM_PATH = ROOT / "raw" / "osm_hcmue.json"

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


# ======================== 1. VERIFIED MICRO BUILDING DATASET ========================
BUILDINGS = [
    {
        "id": "bldg_gate2_bookshop",
        "osmWayId": 1043358634,
        "code": "CỔNG 2 / NXB",
        "name": "Cổng số 2 (Tây) — Nhà sách giới thiệu SP, Quầy photo & Chốt bảo vệ",
        "zone": "zone_1_front_gate",
        "owner": "HCMUE",
        "category": "service",
        "floors": 2,
        "floorLabel": "1–2 tầng",
        "verifiedBy": ["StreetView 2024", "qePbhxra820 (2023)", "7MIoOTSc2co (07/2026)"],
        "palette": {"wall": "#F1F5F9", "accent": "#0284C7", "roof": "#64748B", "trim": "#10B981"},
        "circulation": {"elevators": 0, "stairs": 0, "corridorType": "exterior_driveway"},
        "microDetails": [
            "Vỉa hè Tây: xe đẩy ăn vặt dù cam → quầy photocopy & nhà sách 'GIỚI THIỆU SẢN PHẨM' (ghế nhựa đỏ)",
            "Cổng mặt đường ghi biển đỏ–trắng 'TRƯỜNG ĐH SƯ PHẠM TP.HCM — TRƯỜNG TRUNG HỌC THỰC HÀNH' + cây phố #29",
            "Qua cổng sắt lùa đen: bên trái là chốt bảo vệ trắng + nhà tường xanh bạc hà có bảng tin xanh; bên phải là đầu Tây Nhà A có chữ 'A' lớn & mái kính vòm cong"
        ],
    },
    {
        "id": "bldg_block_a",
        "osmWayId": 330262019,
        "code": "NHÀ A (6T)",
        "name": "Tòa nhà A — Khu Hiệu bộ, Hành chính, Sảnh A, Hội trường A & 7 Khoa",
        "zone": "zone_1_front_gate",
        "owner": "HCMUE",
        "category": "academic_admin",
        "floors": 6,
        "floorLabel": "6 tầng (Trệt + Lầu 1–5)",
        "verifiedBy": ["SoDoHCMUE", "K51 Handbook", "qePbhxra820", "baCaKfIenMY (2025)", "2FzfF2Bevj4 (03/2026)"],
        "palette": {"wall": "#F8FAFC", "ground": "#D97757", "roof": "#334155", "accent": "#7F1D1D", "tile": "#FEF3C7"},
        "circulation": {
            "elevators": 2,
            "elevatorNote": "2 thang máy nằm bên PHẢI cầu thang bộ trung tâm (khi đứng Sảnh A nhìn vào trong), ốp đá/gỗ màu đỏ đô (burgundy), bảng số tầng vuông xanh dương (1, 2, 3...)",
            "stairs": 3,
            "stairNote": "Cầu thang trung tâm ốp đá granite hồng–nâu có chiếu nghỉ cửa sổ kính vòng cung lớn nhìn ra bãi xe & Nhà C; thêm bậc tam cấp grand stairs mặt tiền 4 dải gạch đỏ",
            "corridorType": "single_loaded_open_north",
            "restrooms": "WC cải tạo hiện đại (nền đá xám, tường trắng bóng, 3 buồng HPL kem, bồn tiểu cảm ứng tự động, bàn đá đen)"
        },
        "floorPlan": {
            "Trệt": "Sảnh vòm màu đất nung xuyên từ bãi xe ra sân trước; đi từ Tây→Đông: A002, 5 bậc granite đen + ram dốc xe lăn inox, VP Đoàn–Hội (P.001), NXB ĐHSP (P.007), TT Tin học Thsp (P.004–005), Trạm Y tế (P.011), Ngân hàng Agribank, sân tự học mở góc Đông + ~6 bảng tin lớn; góc Đông mặt tiền ADV: Phòng ghi danh CN1 TT Ngoại ngữ",
            "Lầu 1 (Sảnh A)": "Sảnh thông tầng lộng lẫy lát gạch kem 60x60 với hoa văn ngôi sao 8 cánh khổng lồ chính giữa, cột tròn trắng đế đá nâu, ghế đá VNPT, hòm thư góp ý, bảng 'CÁC NGÀNH ĐÀO TẠO' (36 ngành) ngoài hiên trái; TT HTSV (P.101), TC–HC (P.104–105), Phòng Đào tạo (P.106–107), Phòng CTCT&HSSV (P.108–110), HTQT (P.111), KHCN (P.112), NXB (P.114), quầy thu học phí kiểu quầy ngân hàng",
            "Lầu 2": "Ban công nhìn xuống Sảnh A; TT PTKNSP (P.201), Khảo thí & ĐBCL (P.202/206), KH–TC (P.205), Thanh tra Đào tạo (P.209), NXB (P.212)",
            "Lầu 3": "Hành lang mở hướng Bắc, bảng tin Khoa GDCT & Khoa GDTH; Khoa GD Đặc biệt (P.301–302), GD Mầm non (P.306–307), GD Tiểu học (P.308–310)",
            "Lầu 4": "Khoa Tâm lý học (P.401–403), Tiếng Nga (P.405/407), Tiếng Trung (P.408/410–411), Tiếng Pháp (P.409/412)",
            "Lầu 5": "VP ETEP (P.502), Phòng CNTT (P.503), Hội trường A (A.509)"
        },
        "microDetails": [
            "Mặt tiền 280 ADV: Bậc tam cấp lớn có 4 dải gạch đỏ (chỗ sinh viên xếp chữ), tiểu cảnh chữ nổi 'I ❤️ HCMUE' & cây bonsai, hàng cau vua sau lưng hướng Bắc",
            "Phòng học lý thuyết Nhà A: KHÔNG điều hòa (4 quạt trần + 1 quạt tường bục giảng), bục giảng nâng 1 bậc, 2 bảng xanh + màn chiếu kéo, ghế gấp đệm xanh dương, kính dán decal ô vuông xanh ngọc"
        ],
    },
    {
        "id": "bldg_link_a_c",
        "osmWayId": 1085632350,
        "code": "NỐI A–C",
        "name": "Khối nối cánh Đông Nhà A ↔ Nhà C (lối thông Căn tin)",
        "zone": "zone_2_central_abc",
        "owner": "HCMUE",
        "category": "connector",
        "floors": 2,
        "floorLabel": "1–2 tầng",
        "verifiedBy": ["OSM", "Satellite", "qePbhxra820"],
        "palette": {"wall": "#E2E8F0", "accent": "#C2410C", "roof": "#94A3B8"},
        "circulation": {"elevators": 0, "stairs": 1, "corridorType": "covered_passage"},
        "microDetails": ["Hành lang kết nối góc Đông Nam Nhà A với cạnh Nam Nhà C và sân Căn tin Sư phạm"],
    },
    {
        "id": "bldg_block_c",
        "osmWayId": 330262017,
        "code": "NHÀ C (10T + Căn tin)",
        "name": "Tòa nhà C — 10 tầng học thuật, Vòm kính bán nguyệt & Căn tin Sư phạm ở Trệt",
        "zone": "zone_2_central_abc",
        "owner": "HCMUE",
        "category": "academic_admin",
        "floors": 11,
        "floorLabel": "Trệt (Căn tin) + Lầu 1–10",
        "verifiedBy": ["SoDoHCMUE", "K51 Handbook", "qePbhxra820", "baCaKfIenMY (2025)", "2FzfF2Bevj4 (03/2026)"],
        "palette": {"wall": "#FEF9EF", "ground": "#C97A5C", "glass": "#38BDF8", "roof": "#B45309", "tile": "#E8B4A0"},
        "circulation": {
            "elevators": 3,
            "elevatorNote": "3 thang máy nằm trên tường phẳng bên trong Vòm kính bán nguyệt đầu Đông (ốp đá cẩm thạch cam đất + xám, cửa bạc)",
            "stairs": 2,
            "stairNote": "1 cầu thang đá granite đen lớn uốn quanh cột tròn màu cam đất (bồn cây tròn ở chân thang) + 1 thang kín cạnh 3 thang máy + 1 cầu thang sáng ở sảnh kính đầu Tây",
            "corridorType": "double_loaded_indoor_with_accordion_gate",
            "roomNumbering": "Đi từ sảnh thang máy/cửa xếp sắt dọc hành lang kín: PHÒNG LẺ BÊN TRÁI (603, 701, 705, 707, 1001) — PHÒNG CHẴN BÊN PHẢI (702, 704, 706, 1002)",
            "skybridge": "Cầu vượt trên cao (cầu nối) thông trực tiếp sang Nhà B ở tầng giữa (L3–L5)",
            "restrooms": "WC nằm ở góc trên-phải bên trong Vòm kính bán nguyệt (đối diện dãy 3 thang máy)"
        },
        "floorPlan": {
            "Trệt (Căn tin Sư phạm)": "4 khu rõ rệt: (1) Xe Bánh mì Thổ Nhĩ Kỳ (Döner Kebab) + tượng đầu bếp hoạt hình + biển bắt buộc mua phiếu trong siêu thị; (2) Cửa hàng tiện lợi có máy lạnh + tủ gửi đồ 12 ngăn bên ngoài + quầy ăn mì cạnh cửa kính + quầy văn phòng phẩm; (3) Khu quầy ăn nóng/phiếu (Hủ tiếu, Bún gạo, Cơm tấm, Spaghetti đặc trưng, Quầy Chè, Quầy nước Xí muội/Trà đào/Bún thịt nướng); (4) Hành lang ăn uống có mái + cột tròn màu kem/cam đất + sân dù đỏ ngoài trời",
            "Lầu 1": "Vòm kính bán nguyệt kê bàn gỗ dài làm khu chờ/tự học; Phòng Sau Đại học (P.102–104), Khoa GD Quốc phòng (P.106/108), VP Công đoàn; Phòng QT–TB (P.004–006 ở tầng trệt/nền)",
            "Lầu 3": "Các Phòng máy tính (IT Labs) với cửa kính quan sát lớn, chia ô vách ngăn trắng đánh số (11–25+), tai nghe chụp tai treo bên hông",
            "Lầu 4": "Phòng học cải tạo có máy lạnh, màn hình cảm ứng tương tác trung tâm + 2 bảng kính trượt xanh nhạt",
            "Lầu 5": "Phòng học + phòng hội thảo vách kính + 3 ghế bành bọc nỉ đỏ mận ở sảnh cuối",
            "Lầu 6": "Khoa Tiếng Hàn (P.604/606), Tiếng Nhật (P.607/609); Phòng 603 logo KOICA có KỆ ĐỂ GIÀY GỖ nhiều tầng & tủ khóa ngay hành lang!",
            "Lầu 7": "Phòng học máy lạnh kiểu cũ (701–707): bàn gỗ vecni tối màu liền băng ghế dài, ghế tựa đỏ khung sắt (707)",
            "Lầu 8–9": "Khóa sau cửa xếp sắt (hạn chế vào khi không có lịch)",
            "Lầu 10": "Trung tâm Tiếng Pháp Châu Á – TBD (CREFAP): biển vòm xanh, quầy lễ tân gỗ cong ở hành lang, hội trường hội thảo cao cấp rèm đỏ đô & tường xanh hoàng gia"
        },
        "microDetails": [
            "Đầu mỗi hành lang L1–L10 đều có cửa xếp sắt màu kem (accordion gate) — nút thắt cổ chai khi chuyển tiết",
            "Dùng chung căn tin với sinh viên ĐH KHTN & ĐH Sài Gòn (meme '90% là nữ' & quy trình mua phiếu -> đổi món)"
        ],
    },
    {
        "id": "bldg_block_b",
        "osmWayId": 1085632346,
        "code": "NHÀ B (7T / Sảnh B)",
        "name": "Tòa nhà B — Tòa nhà lớn nhất trường (Sảnh B tự học, 10 Khoa, Hội trường B)",
        "zone": "zone_2_central_abc",
        "owner": "HCMUE",
        "category": "academic_main",
        "floors": 7,
        "floorLabel": "7 tầng (Trệt Sảnh B + Lầu 1–6)",
        "verifiedBy": ["SoDoHCMUE", "K51 Handbook", "qePbhxra820", "baCaKfIenMY (2025)", "2FzfF2Bevj4 (03/2026)"],
        "palette": {"wall": "#FFFFFF", "accent": "#881337", "louver": "#94A3B8", "roof": "#E2E8F0", "table": "#9F1239"},
        "circulation": {
            "elevators": 3,
            "elevatorNote": "3 thang máy cạnh nhau ở lõi giữa (ốp đá granite xám chấm + sọc ngang ĐỎ ĐÔ bản rộng + 2 màn hình thông tin đen giữa các cửa)",
            "stairs": 2,
            "stairNote": "Cầu thang trung tâm granite trắng–xám lan can inox dọc + cầu thang phụ granite đen cuối hành lang",
            "corridorType": "hybrid_double_loaded_indoor_plus_open_balcony",
            "skybridge": "Cầu vượt trên cao (cầu nối) thông trực tiếp cánh Đông sang Nhà C",
            "restrooms": "Có WC cải tạo đèn cảm biến chuyển động trên tuyến hành lang B–C"
        },
        "floorPlan": {
            "Trệt (Sảnh B)": "Nền nâng cao ~45cm (2–3 bậc + ram xe lăn), thoáng gió nhìn ra cây xanh & bãi xe; bàn dài mặt đỏ đô liền ghế tự học có Ổ ĐIỆN & BÌNH NƯỚC UỐNG miễn phí; tường cây dây leo giả, tủ AED/Sơ cứu trắng, màn hình Grab xanh trên cột, máy bán nước tự động Pepsi xanh dương/xanh lá ngay trái cầu thang",
            "Lầu 1": "Phòng học máy lạnh âm trần (VD: B.111), bàn gỗ sáng + ghế nệm nâu đỏ, cửa mở ra CẢ hành lang giữa lẫn ban công ngoài trời",
            "Lầu 2": "Phòng học chủ động (Active Learning, VD: B.206/B.209) bàn lục giác ghép cụm 6 người + bảng kính trắng bao quanh 4 tường; bộ phận thư viện cũ",
            "Lầu 3": "Phòng học lý thuyết máy lạnh (B.302/B.307), cửa chớp/rèm xanh dương",
            "Lầu 4": "6 Khoa Xã hội & Giáo dục: Khoa KHGD (P.401–402), Ngữ văn (P.403), P.404, Địa lý (P.407/410), Lịch sử (P.408–409), GD Chính trị (P.411)",
            "Lầu 5": "5 Khoa Tự nhiên dọc ban công nhìn sang mái Nhà A: Khoa Sinh học (P.501–502) → Vật lý (P.504/509) → máy photocopy giữa hành lang → Hóa học (P.505/508), Toán–Tin (P.503), CNTT (P.506–507) + HỘI TRƯỜNG B (cửa đôi gỗ gụ, thảm đỏ, rèm sân khấu xanh hoàng gia, màn LED lớn)",
            "Lầu 6": "Trung tâm Ngoại ngữ (P.601/602/608), Khoa Tiếng Anh (P.603/607), phòng B.606 (biển nổi tiếng 'không tập văn nghệ, nằm, ngủ'), cuối hành lang Đông là Phòng Trợ lý & Co-Office có cửa kính ngắm tháp Bitexco!"
        },
        "microDetails": [
            "Hành lang kép cực độc đáo cho tilemap: hành lang giữa trong nhà (lát gạch kem + ô nhấn 2x2 xám đậm chạy dọc tim đường) SONG SONG với ban công ngoài trời có con tiện trắng + lam chắn nắng xám",
            "Sảnh chờ thang máy mỗi tầng đều có khoảng ban công hóng gió sinh viên hay ngồi bệt nghỉ giải lao"
        ],
    },
    {
        "id": "bldg_gym_tdtt",
        "osmWayId": 1042586773,
        "code": "NHÀ THI ĐẤU TDTT",
        "name": "Nhà thi đấu Thể dục Thể thao & VP Khoa GD Thể chất (sát Cổng 221 NVC)",
        "zone": "zone_3_east_nvc_gym",
        "owner": "HCMUE",
        "category": "sports",
        "floors": 2,
        "floorLabel": "2 tầng (Mái dàn thép tôn xanh đậm)",
        "verifiedBy": ["GoogleMaps", "StreetView 2019", "K51 Handbook", "7tDYuOYQ_Ko", "baCaKfIenMY (2025)"],
        "palette": {"roof": "#065F46", "floor": "#9A3412", "wall": "#FEF3C7", "seat1": "#2563EB", "seat2": "#DC2626"},
        "circulation": {"elevators": 0, "stairs": 1, "corridorType": "indoor_arena"},
        "floorPlan": {
            "Trệt (Sân thi đấu)": "Cửa đôi sắt uốn hoa văn khung vàng kem; mặt sân tổng hợp màu ĐỎ ĐẤT / NÂU ĐỎ kẻ vạch trắng–vàng cho 3–4 sân cầu lông/bóng chuyền/pickleball, trụ bóng rổ di động bên trái, dãy bàn bóng bàn xanh dương sát tường sau, bảng viền 'I ♥ HCMUE', khán đài bê tông gắn ghế nhựa chia mảng Xanh–Đỏ–Vàng, ảnh Chủ tịch Hồ Chí Minh treo cao ở tường cuối",
            "Tầng 1 (Hành lang trên)": "Ban công hành lang nhìn xuống sân + Văn phòng Khoa Giáo dục Thể chất"
        },
        "microDetails": [
            "Bên ngoài có biển 'CẤM ĐỖ XE' gắn với truyền thuyết sinh viên mất xe máy năm 2015",
            "Cửa ra mặt đường nội bộ mở thẳng ra hành lang mái tôn xanh dương + tháp bồn nước bê tông + trục nối Cổng 221 Nguyễn Văn Cừ",
            "Mặt đường 221 NVC có biển Trung tâm BDVH & Văn phòng ghi danh Trung tâm Tin học"
        ],
    },
    {
        "id": "bldg_hall_d",
        "osmWayId": 1042586774,
        "code": "GIẢNG ĐƯỜNG D",
        "name": "Giảng đường D — Dãy phòng học phía Bắc Nhà B (giáp ranh ĐH KHTN)",
        "zone": "zone_4_mid_library_d",
        "owner": "HCMUE",
        "category": "academic_main",
        "floors": 3,
        "floorLabel": "3 tầng (bê tông lam chắn nắng ngang)",
        "verifiedBy": ["UP 2026 Diagram", "Hội thao Diagram", "baCaKfIenMY (2025)"],
        "palette": {"wall": "#CBD5E1", "accent": "#0284C7", "roof": "#64748B"},
        "circulation": {"elevators": 0, "stairs": 2, "corridorType": "single_loaded_open"},
        "microDetails": [
            "Khối chữ nhật dài 43m × 12m nằm dọc trục đường nhựa ngang Y=108m, giữa Tòa nhà G (Tây) và Nhà thi đấu TDTT (Đông)",
            "Lưng phía Bắc giáp sát ranh Căn tin ĐH Khoa học Tự nhiên ('ngõ giao thương' giữa hai trường)"
        ],
    },
    {
        "id": "bldg_library_g",
        "osmWayId": 1085632347,
        "code": "NHÀ G — THƯ VIỆN (11T)",
        "name": "Tòa nhà G: Thư viện & Nhà làm việc Giáo sư (11 tầng: Trệt + Lầu 1–10)",
        "zone": "zone_4_mid_library_g",
        "owner": "HCMUE",
        "category": "library",
        "floors": 11,
        "floorLabel": "11 tầng (Trệt + Lầu 1–10)",
        "verifiedBy": ["K51 Handbook", "7MIoOTSc2co (07/2026)", "I8OjBK4cL14 (06/2026)", "baCaKfIenMY (2025)", "2FzfF2Bevj4 (03/2026)"],
        "palette": {"wall": "#FFFFFF", "louver": "#1E293B", "lattice": "#EA580C", "accent": "#1D4ED8", "granite": "#334155"},
        "circulation": {
            "elevators": 2,
            "elevatorNote": "2 thang máy inox cạnh nhau (ốp đá granite xám đậm + sọc ngang đỏ) ở phía sau sảnh Trệt/Lầu 1 — đi thẳng Lầu 8 (Hội trường) & Lầu 9–10 không cần qua cổng từ thư viện!",
            "stairs": 2,
            "stairNote": "2 cầu thang mở đối xứng 2 bên Trệt lên Lầu 1 + cầu thang bộ nội bộ nằm bên PHẢI cụm 2 thang máy ở các tầng 1–10",
            "corridorType": "open_plan_reading_hall_with_rear_exit",
            "restrooms": "Có hành lang WC + cây nước uống bên phải sảnh Lầu 1 & mỗi tầng"
        },
        "floorPlan": {
            "Trệt (Sảnh chính)": "Ram dốc lối vào mặt Tây + cửa phụ 4 bậc mặt Nam; ngay cạnh ram Tây là CÂY BAO BÁP (Angola 1993); bên trong: Trạm trả sách 24/7 tự động sát cửa kính, quầy bảo vệ giữa kẹp 2 cổng xoay (turnstiles), bàn chờ tự học, cửa kính hậu nhìn ra hàng rào tôn xanh giáp ĐH KHTN & lõi 2 thang máy",
            "Lầu 1 (Hướng dẫn & Tủ đồ)": "Biển 'THƯ VIỆN' trên cửa trượt tự động, bảng danh bạ 11 tầng bên phải; 2 tấm cổng từ kính xanh dương; góc trái: khu check-in '2026 LIBRARY — I ❤️ HCMUE Library' & nón lá; bên phải: bàn trưng bày sách mới → Quầy hướng dẫn chữ L quét thẻ SV → Phòng gửi đồ vách kính chứa 150+ tủ sắt xám khóa móc xanh (BẮT BUỘC gửi balo/túi) + cây nước uống",
            "Lầu 2": "Sách Tiếng Việt (chỉ đọc tại chỗ — tối đa 2 cuốn/lượt), kệ sắt kem, dãy máy tính tra cứu OPAC (4–6+ máy), bàn đọc gỗ tối 4 chỗ & quầy bar sát cửa sổ",
            "Lầu 3": "Sách Tiếng Việt (đọc & mượn về) + MÁY MƯỢN TRẢ TỰ ĐỘNG 'SELF CHECK' (kiosk trắng–xanh dùng RFID)",
            "Lầu 4": "Sách Ngoại văn, Luận văn, Luận án (bìa cứng đỏ/xanh/đen, chỉ đọc tại chỗ), bàn sách mới khăn đỏ đô & kệ tạp chí gỗ nghiêng",
            "Lầu 5": "Bảng ghi 'Không gian văn hóa các nước' NHƯNG thực tế 06/2026 là khu tự học mở rất đẹp (bàn gỗ bán nguyệt lớn, ghế xanh, ổ cắm sàn — dự kiến mới dựng góc văn hóa các nước sau)",
            "Lầu 6": "Khu vực học nhóm: ~7–8 phòng vách kính khung nhôm đen dọc 2 bên hành lang (thấy rõ phòng 6.5, 6.6, 6.7), mỗi phòng 1 bàn họp dài 8–10 ghế (quy tắc: ≥5 người & đặt lịch online)",
            "Lầu 7": "Văn phòng Thư viện (Khu vực dành riêng cho nhân viên) — Phòng Giám đốc, họp, nghiệp vụ/CNTT",
            "Lầu 8": "Hội trường lớn (tổ chức lễ, hội thảo)",
            "Lầu 9–10": "Không gian làm việc Giáo sư"
        },
        "microDetails": [
            "Mặt đứng cực đặc trưng: khung trắng, mảng lam chắn nắng ngang màu ĐEN, hoa gió hình tròn/vuông trắng ở góc Tây Bắc, hoa gió màu CAM ĐẤT ở lõi thang giữa",
            "Cây Bao Báp (Adansonia digitata L., thầy Nguyễn Quý Tuấn mang hạt từ Angola về trồng năm 1993 — 1 trong 4 cây ở TP.HCM; truyền thuyết ôm/sờ cây sẽ có người yêu!)"
        ],
    },
    {
        "id": "bldg_hcmus_enclave_west",
        "osmWayId": 1085632348,
        "code": "⚠️ ĐH KHTN (Ngoài ranh)",
        "name": "Khối nhà 3 tầng vàng nhạt của ĐH Khoa học Tự nhiên (nằm xen bên phải đường Tây)",
        "zone": "zone_4_mid_library_d",
        "owner": "HCMUS",
        "category": "neighbor_enclave",
        "floors": 3,
        "floorLabel": "3 tầng (gạch bông gió vàng nhạt)",
        "verifiedBy": ["7MIoOTSc2co (07/2026 — narrator explicit confirmation)"],
        "palette": {"wall": "#FEF08A", "accent": "#64748B", "fence": "#94A3B8"},
        "circulation": {"elevators": 0, "stairs": 1, "corridorType": "restricted_neighbor"},
        "microDetails": [
            "QUAN TRỌNG: OSM vẽ khối này bên trong đa giác HCMUE và gán 'Lecture hall 2', nhưng video POV 07/2026 xác nhận đây là TÒA CỦA ĐH KHOA HỌC TỰ NHIÊN (ngăn bằng hàng rào lưới sắt xám bên phải trục đường Tây)!",
            "Trong game 2D nên làm hàng rào ngăn cách không cho đi vào (hoặc NPC sinh viên Tự Nhiên đứng nói chuyện qua hàng rào!)"
        ],
    },
    {
        "id": "bldg_hcmus_nuclear_lab",
        "osmWayId": 1184231460,
        "code": "⚠️ LAB VẬT LÝ KHTN",
        "name": "Lab Khoa Vật lý — Bộ môn Vật lý Hạt nhân (ĐH KHTN) & Hẻm 'Cây thí nghiệm CÓ ĐỘC'",
        "zone": "zone_4_mid_library_d",
        "owner": "HCMUS",
        "category": "neighbor_enclave",
        "floors": 2,
        "floorLabel": "2 tầng vàng nhạt",
        "verifiedBy": ["7MIoOTSc2co (07/2026 — sign photographed)", "2FzfF2Bevj4 (03/2026)"],
        "palette": {"wall": "#FDE68A", "accent": "#1E40AF", "fence": "#94A3B8"},
        "circulation": {"elevators": 0, "stairs": 1, "corridorType": "restricted_neighbor"},
        "microDetails": [
            "Biển xanh ngoài tường ghi rõ: 'ĐHQG TP.HCM — TRƯỜNG ĐH KHOA HỌC TỰ NHIÊN — KHOA VẬT LÝ — BỘ MÔN VẬT LÝ HẠT NHÂN - KỸ THUẬT HẠT NHÂN - VẬT LÝ Y KHOA'",
            "Con hẻm nhỏ áp sát khu vực này đi sang Nhà G có giá kệ cây ươm gắn biển viết tay: 'Cây thí nghiệm CÓ ĐỘC' (2FzfF2Bevj4 06:28) — cực chất làm prop bí ẩn!"
        ],
    },
    {
        "id": "bldg_block_h_south",
        "osmWayId": 1085632339,
        "code": "TÒA H (4T — TT Tin học)",
        "name": "Tòa H — Trung tâm Tin học (Phòng máy), Tổ GD Nữ công (H.103–105) & Mặt Nam Sân M",
        "zone": "zone_5_north_sports_hk",
        "owner": "HCMUE",
        "category": "academic_north",
        "floors": 4,
        "floorLabel": "4 tầng (Trệt + Lầu 1–3)",
        "verifiedBy": ["K51 Handbook", "7MIoOTSc2co (07/2026)", "baCaKfIenMY (2025)", "2FzfF2Bevj4 (03/2026)"],
        "palette": {"wall": "#F8FAFC", "accent": "#CA8A04", "awning": "#0284C7", "fireEscape": "#1E293B"},
        "circulation": {
            "elevators": 0,
            "stairs": 2,
            "stairNote": "Cầu thang nội bộ + cầu thang thoát hiểm bằng SẮT ĐEN lộ thiên rất dễ nhận diện ở góc Đông",
            "corridorType": "single_loaded_open"
        },
        "floorPlan": {
            "Trệt": "Mặt Tây chắn cuối trục đường mái tôn xanh có chữ 'H' vàng lớn & biển 'TRUNG TÂM TIN HỌC ĐHSP TP.HCM — PHÒNG HỌC / PHÒNG MÁY TÍNH' (PHÒNG MÁY TÍNH 04); mặt Nam có vòm viền vàng, chòi bảo vệ xanh dương nhìn ra bãi đậu ô tô Nhà G",
            "Lầu 1": "Tổ Giáo dục Nữ công (P.103, P.104, P.105 — dạy nấu tiệc, làm bánh Âu, hoa giấy nhún, trang điểm, cắt may!) + các phòng máy tính",
            "Lầu 2–3": "Phòng học, phòng máy thực hành & ban công mở nhìn thẳng sang Sân M sơn xanh dương ở phía Bắc!"
        },
        "microDetails": [
            "Dải cỏ xanh + đá bước dạo rộng ~3m ngăn cách mặt Bắc Tòa H với Sân M (sân bóng rổ sơn xanh dương)",
            "Cầu thang thoát hiểm sắt đen ngoài trời góc Đông là landmark định vị cực rõ"
        ],
    },
    {
        "id": "bldg_north_westwing",
        "osmWayId": 1085632343,
        "code": "CÁNH TÂY SÂN M (H/K)",
        "name": "Dãy cánh Tây ôm Sân M (giáp tường Hồ bơi & Nhà thi đấu Lam Sơn)",
        "zone": "zone_5_north_sports_hk",
        "owner": "HCMUE",
        "category": "academic_north",
        "floors": 3,
        "floorLabel": "2–3 tầng (tường trắng)",
        "verifiedBy": ["OSM", "tCbj6-Al1hM (2022)", "2FzfF2Bevj4 (03/2026)"],
        "palette": {"wall": "#F1F5F9", "accent": "#D97706", "roof": "#CBD5E1"},
        "circulation": {"elevators": 0, "stairs": 1, "corridorType": "single_loaded_open"},
        "microDetails": [
            "Chạy dọc biên Tây Sân M dài 49m, sát vách Hồ bơi Lam Sơn & Nhà thi đấu Lam Sơn",
            "Mép sân phía dãy này đặt trụ bảng rổ phía Tây của Sân M"
        ],
    },
    {
        "id": "bldg_north_eastwing_k",
        "osmWayId": 1085632342,
        "code": "DÃY K (4–5T — Phòng TN)",
        "name": "Dãy cánh Đông ôm Sân M (Cụm Dãy K — Phòng thí nghiệm & lớp học, giáp Block F KHTN)",
        "zone": "zone_5_north_sports_hk",
        "owner": "HCMUE",
        "category": "academic_north",
        "floors": 5,
        "floorLabel": "4–5 tầng (tường trắng, lan can sắt đen)",
        "verifiedBy": ["THTH 2025-2026 Map", "tCbj6-Al1hM (2022)", "2FzfF2Bevj4 (03/2026)"],
        "palette": {"wall": "#F8FAFC", "accent": "#1E293B", "booth": "#2563EB"},
        "circulation": {"elevators": 0, "stairs": 2, "corridorType": "single_loaded_open"},
        "microDetails": [
            "Tòa nhà trắng 4–5 tầng có cầu thang/ban công góc mở và lan can đen ôm mặt Đông Sân M",
            "Ngay sát chân dãy này dọc mép Đông Sân M (2025–2026) có một nhà tôn lắp ghép/container dài màu XANH DƯƠNG (kho dụng cụ thể thao/bốt trực sân)"
        ],
    },
    {
        "id": "bldg_thth_colonial_mid",
        "osmWayId": 1042586778,
        "code": "DÃY CỔ PHÁP (3T — THTH)",
        "name": "Dãy cổ Pháp mái ngói đỏ (3 tầng vàng nghệ — Biểu tượng Trường THPT Thực hành)",
        "zone": "zone_6_thth_ij",
        "owner": "HCMUE_THTH",
        "category": "highschool",
        "floors": 3,
        "floorLabel": "3 tầng (Trệt + Lầu 1–2, mái ngói đỏ đậm)",
        "verifiedBy": ["T3AXSK4ngrs", "tCbj6-Al1hM", "tAuQ2RYaYK8", "baCaKfIenMY (2025)", "2FzfF2Bevj4 (03/2026)"],
        "palette": {"wall": "#EAB308", "roof": "#991B1B", "shutter": "#3F6212", "bench": "#F8FAFC"},
        "circulation": {"elevators": 0, "stairs": 2, "corridorType": "double_sided_veranda_eaves"},
        "microDetails": [
            "CẬP NHẬT LỚN TỪ VIDEO: Đây mới chính là tòa kiến trúc cổ Pháp 3 tầng tường vàng nghệ + mái ngói đỏ đậm (không phải dãy cực Bắc!)",
            "Mặt Nam (nhìn ra Sân M): Gắn hàng chữ nổi lớn 'TRƯỜNG THPT THỰC HÀNH', có sảnh vòm đón cong mái đỏ ở giữa và 1 CÂY CỔ THỤ XÒE TÁN KHỔNG LỒ ngay trước sảnh",
            "Mặt Bắc (nhìn ra Sân cờ THTH): 3 tầng mái hiên ngói đỏ vươn ra chống bằng kèo sắt chéo, cửa lá sách gỗ xanh rêu, tủ kính 'BẢNG DANH DỰ' treo tường & hàng ghế đá trắng ngồi dưới hiên"
        ],
    },
    {
        "id": "bldg_block_j_thth",
        "osmWayId": 1085632340,
        "code": "DÃY J (5T — THTH)",
        "name": "Dãy J / Nhà J — Tòa chính Trường Trung học Thực hành (5 tầng, LED đỏ, Trống trường)",
        "zone": "zone_6_thth_ij",
        "owner": "HCMUE_THTH",
        "category": "highschool",
        "floors": 5,
        "floorLabel": "5 tầng (Trệt + Lầu 1–4, hiện đại)",
        "verifiedBy": ["K51 Handbook", "T3AXSK4ngrs", "tCbj6-Al1hM (2022)", "tAuQ2RYaYK8"],
        "palette": {"wall": "#F1F5F9", "interiorWall": "#EAB308", "louver": "#94A3B8", "led": "#EF4444"},
        "circulation": {
            "elevators": 0,
            "stairs": 1,
            "stairNote": "Lõi cầu thang bộ trung tâm nhô ra phía Đông (có chữ 'J' đen lớn ở Lầu 1, ban công chiếu nghỉ uốn cong Lầu 2–3, cửa sổ gạch kính hình mắt mèo ở Lầu 4)",
            "corridorType": "single_loaded_open_louvered"
        },
        "floorPlan": {
            "Trệt": "5 bậc tam cấp trắng, lan can con tiện trắng, dãy chậu cây nhỏ, bảng LED chữ đỏ chạy chữ tên trường + đồng hồ, cặp loa phát thanh vuông trắng, cửa sắt xếp lõi thang, TRỐNG TRƯỜNG GỖ ĐỎ đặt ngay hốc phải sảnh vào! Văn phòng THTH (bảng 'LỊCH CÔNG TÁC'), Ban Giám hiệu, Phòng Giám thị, Phòng Truyền thống (tượng Bác Hồ, tủ cúp), Phòng Giáo viên (có cây đàn guitar acoustic dựng góc phòng!)",
            "Lầu 1–4": "Mỗi cánh 2 gian lớp học hai bên lõi thang, lam nhôm chắn nắng ngang che nửa trên hành lang; phòng học cải tạo máy lạnh + bảng tương tác, phòng Lab Vật lý (cột điện thả từ trần xuống bàn thí nghiệm), phòng Tin học"
        },
        "microDetails": [
            "CẬP NHẬT LỚN TỪ VIDEO: Thực tế Dãy J cao 5 TẦNG hiện đại chứ không phải 2–3 tầng!",
            "Góc Tây Nam (khe hở ~1,5–2m giữa Dãy J và Dãy cổ Pháp): lối đi tắt có mái che nối xuống Sân M / trục đường Tây"
        ],
    },
    {
        "id": "bldg_block_i",
        "osmWayId": 1085632341,
        "code": "DÃY I (3T — I.101+)",
        "name": "Dãy I / Khu I — Cực Bắc khuôn viên (3 tầng hiện đại hóa + Căn tin góc Tây Bắc)",
        "zone": "zone_6_thth_ij",
        "owner": "HCMUE_THTH",
        "category": "highschool",
        "floors": 3,
        "floorLabel": "3 tầng (Trệt + Lầu 1–2)",
        "verifiedBy": ["tCbj6-Al1hM (03:28 plaque I.101)", "T3AXSK4ngrs", "tAuQ2RYaYK8"],
        "palette": {"wall": "#FEFCE8", "corridorWall": "#EAB308", "railing": "#64748B", "planter": "#B91C1C"},
        "circulation": {"elevators": 0, "stairs": 2, "corridorType": "single_loaded_open_x_railing"},
        "microDetails": [
            "CẬP NHẬT LỚN TỪ VIDEO: Dãy cực Bắc này là DÃY I (biển xanh đậm chữ trắng 'I.101' ở Lầu 1) — kiến trúc 3 tầng cải tạo màu kem/vàng nhạt, sàn hành lang phẳng, lan can ống thép đan chữ X, bồn hoa gạch đỏ + ghế băng gỗ khung sắt đen",
            "BẢNG BÓNG RỔ GẮN TƯỜNG: Bắt trực tiếp vào mép ban công Lầu 1 của Dãy I, đối diện trụ rổ di động bên Dãy cổ Pháp!",
            "CĂN TIN NHỎ GÓC TÂY BẮC (kẹp giữa đầu Tây Dãy I & đầu Bắc Dãy J): Nhà phụ mái ngói đỏ tường vàng có biển 'CĂN TIN', dù đỏ–trắng NESCAFÉ, bàn ghế nhựa xanh & bãi xe giáo viên",
            "Lưng phía Bắc sát tường THPT Chuyên Lê Hồng Phong"
        ],
    },
]

GATES = [
    {"id": "gate_1_main", "code": "CỔNG 1", "name": "Cổng chính (Lễ tân / Khai giảng / Tốt nghiệp) — 280 An Dương Vương", "x": 67.5, "y": 0.0, "status": "Đóng ngày thường, mở dịp lễ lớn; sát trạm xe buýt ĐH Sư phạm"},
    {"id": "gate_2_west", "code": "CỔNG 2", "name": "Cổng xe máy & Sinh viên (Chính hằng ngày) — 280 An Dương Vương", "x": 9.5, "y": 0.0, "status": "Mở hằng ngày; thẳng vào trục đường nội bộ Tây & rẽ phải vào trạm quẹt thẻ Bãi xe"},
    {"id": "gate_3_nvc", "code": "CỔNG 221 NVC", "name": "Cổng phụ — 221 Nguyễn Văn Cừ", "x": 175.0, "y": 109.0, "status": "2 trụ gạch nâu đèn đỉnh, kẹp giữa Circle K/GS25 (Nam) và Nhà thi đấu TDTT (Bắc), thông thẳng đường nhựa ngang Y=108m"},
]

SPECIAL_PROPS_AND_NOOKS = [
    {"id": "prop_baobab", "name": "Cây Bao Báp (Adansonia digitata L., Angola 1993)", "zone": "zone_4_mid_library_d", "x": 50.5, "y": 124.0, "lore": "1 trong 4 cây Bao Báp ở Sài Gòn (thầy Nguyễn Quý Tuấn – Khoa Sinh trồng năm 1993). Truyền thuyết sinh viên: ôm/sờ vào thân cây sẽ tìm được người yêu!"},
    {"id": "prop_toxic_plants", "name": "Hẻm kệ 'Cây thí nghiệm CÓ ĐỘC'", "zone": "zone_4_mid_library_d", "x": 42.0, "y": 144.0, "lore": "Con hẻm nắng sát Lab Vật lý KHTN đi sang Nhà G có kệ ươm cây gắn bảng viết tay 'Cây thí nghiệm CÓ ĐỘC' (03/2026)."},
    {"id": "prop_card_booth", "name": "Trạm quẹt thẻ xe mái giàn dây leo", "zone": "zone_2_central_abc", "x": 13.0, "y": 48.0, "lore": "Nút thắt 2–3 làn thanh chắn vàng–đen dưới mái tôn xanh rủ mành dây leo cúc tần Ấn Độ; nút kẹt xe kinh điển đầu giờ sáng."},
    {"id": "prop_skybridge_bc", "name": "Cầu vượt trên cao Nhà B ↔ Nhà C", "zone": "zone_2_central_abc", "x": 124.0, "y": 67.0, "lore": "Lối tắt trên cao nối cánh Đông Nhà B sang Nhà C — điểm chụp ảnh và trú mưa cực chill."},
    {"id": "prop_campus_cat", "name": "Mèo trường HCMUE", "zone": "zone_2_central_abc", "x": 106.0, "y": 54.0, "lore": "Chú mèo sinh sống trong khuôn viên hay nằm ngủ cạnh bồn cây gạch ngoài Nhà B/C (03/2026)."},
    {"id": "prop_kebab_mascot", "name": "Xe Kebab + Tượng đầu bếp & Luật mua phiếu Căn tin", "zone": "zone_2_central_abc", "x": 122.0, "y": 45.0, "lore": "Muốn ăn Bánh mì Thổ Nhĩ Kỳ / Chè / Spaghetti phải vào quầy mua phiếu trước rồi mới cầm phiếu ra đổi đồ ăn!"},
    {"id": "prop_no_parking_gym", "name": "Biển 'CẤM ĐỖ XE' ngoài Nhà thi đấu", "zone": "zone_3_east_nvc_gym", "x": 142.0, "y": 112.0, "lore": "Gắn với giai thoại 2015 sinh viên để xe ngoài biển cấm và bị trộm ngay cạnh chiếc Air Blade Thái."},
    {"id": "prop_aerobic_zone", "name": "Góc nhạc Aerobic remix suốt ngày", "zone": "zone_5_north_sports_hk", "x": 10.0, "y": 158.0, "lore": "Âm thanh đặc trưng khu sau trường giáp khu dân cư/công nhân: nhạc remix Aerobic phát từ sáng tới tối!"},
    {"id": "prop_thth_drum", "name": "Trống trường gỗ đỏ & Bảng LED chạy chữ (Dãy J)", "zone": "zone_6_thth_ij", "x": 8.5, "y": 254.0, "lore": "Trống gỗ đỏ trên giá ngay sảnh Dãy J; phía trên là bảng LED đỏ chạy tên trường & đồng hồ."},
    {"id": "prop_thth_canteen", "name": "Căn tin góc Tây Bắc THTH (Dù đỏ NESCAFÉ)", "zone": "zone_6_thth_ij", "x": 11.5, "y": 261.0, "lore": "Quán nhỏ mái ngói kẹp góc giữa Dãy I và Dãy J với dù đỏ–trắng NESCAFÉ và ghế nhựa xanh."},
    {"id": "prop_b606_sign", "name": "Biển 'Cấm nằm ngủ' phòng B.606 & View Bitexco", "zone": "zone_2_central_abc", "x": 118.0, "y": 82.0, "lore": "Lầu 6 Nhà B có biển dán giấy nhắc sinh viên không tập văn nghệ, tụ tập, nằm ngủ; cuối hành lang ngắm trọn tháp Bitexco."},
    {"id": "prop_koica_shoerack", "name": "Kệ để giày gỗ ngoài phòng KOICA (C.603)", "zone": "zone_2_central_abc", "x": 132.0, "y": 55.0, "lore": "Lầu 6 Nhà C (Khoa Hàn–Nhật) có kệ giày gỗ nhiều tầng & tủ locker đặt ngay ngoài cửa kính KOICA."},
]

OUTDOOR_ZONES = [
    {"id": "parking_central_west", "name": "Bãi giữ xe KHÔNG MÁI CHE (Sân A–B–C & Cánh Tây)", "x": 11, "y": 41, "w": 90, "h": 26, "type": "parking"},
    {"id": "parking_west_lane", "name": "Đường xe Tây + Giàn cây leo + Ghế đá", "x": 2, "y": 14, "w": 15, "h": 92, "type": "parking"},
    {"id": "canteen_patio", "name": "Sân Nhà C & Dù đỏ Căn tin", "x": 124, "y": 18, "w": 36, "h": 25, "type": "canteen"},
    {"id": "library_car_plaza", "name": "Sân đậu ô tô Nhà G & Cây Bao Báp", "x": 26, "y": 141, "w": 32, "h": 20, "type": "courtyard"},
    {"id": "san_m_blue_court", "name": "SÂN M — Sân bóng rổ sơn XANH DƯƠNG", "x": 8, "y": 181, "w": 35, "h": 52, "type": "sports_blue"},
    {"id": "thth_flag_courtyard", "name": "Sân cờ THTH (2 bảng rổ + Cột cờ)", "x": 10, "y": 249, "w": 48, "h": 13, "type": "courtyard"},
]

INTERNAL_PATHS = [
    {"osmWayId": 612147465, "name": "Trục đường nội bộ Tây (Cổng 2 → Ngã tư giữa, mái tôn xanh bên trái)"},
    {"osmWayId": 612135603, "name": "Đường sân mặt tiền Nhà A (Cổng 1 → Cổng 2)"},
    {"osmWayId": 140703188, "name": "Trục đường nhựa Đông–Tây Y=108m (nối ra Cổng phụ 221 NVC)"},
    {"osmWayId": 612135601, "name": "Nhánh nối Bắc Nhà B → Nhà G & Giảng đường D"},
    {"osmWayId": 140703193, "name": "Trục đường nội bộ Bắc (qua Tòa H → Sân M → Dãy J/I)"},
    {"osmWayId": 140703192, "name": "Lối vòng quanh Sân M"},
]

# Populate geometry into BUILDINGS & PATHS
campus_poly = [rot(*p) for p in cm]
buildings_full = []
for b in BUILDINGS:
    pts = way_rot_pts(b["osmWayId"])
    e = dict(b)
    e["areaM2"] = poly_area(pts)
    e["bbox"] = bbox(pts)
    e["polygonM"] = pts
    buildings_full.append(e)

paths_full = []
for p in INTERNAL_PATHS:
    pts = way_rot_pts(p["osmWayId"])
    e = dict(p)
    e["polylineM"] = pts
    paths_full.append(e)

# ======================== 2. SAVE COMPLETE MICRO JSON ========================
micro_json = {
    "meta": {
        "project": "hcmue-tale",
        "version": "2.0-micro-verified",
        "campus": "Trường Đại học Sư phạm TP.HCM (HCMUE) – Cơ sở chính 280 An Dương Vương, Phường Chợ Quán, Q.5",
        "sources": [
            "OpenStreetMap way#140703173",
            "Google Maps Satellite / Street View (2024) / 360 Photo Sphere",
            "Sổ tay Sinh viên K51 (2025-2026) & SoDoHCMUE.jpg",
            "10 YouTube Campus/POV/Official Videos (2019–07/2026)"
        ],
        "majorCorrectionsFromMacroV1": [
            "Tòa nhà G (Thư viện – Nhà làm việc Giáo sư) thực tế cao 11 TẦNG (Trệt + Lầu 1–10: L1–7 Thư viện, L8 Hội trường, L9–10 Giáo sư).",
            "Khối #9 (way#1085632348, OSM ghi nhầm Lecture hall 2) và #10 (way#1184231460) thực tế thuộc ĐH KHOA HỌC TỰ NHIÊN (Khoa Vật lý / Bộ môn Vật lý Hạt nhân) nằm xen vào ranh HCMUE.",
            "Cây Bao Báp (Angola 1993) nằm ngay cạnh ram dốc lối vào mặt Tây Tòa nhà G.",
            "Sân M (2025–2026) đã được sơn XANH DƯƠNG tươi mới kèm nhà tôn xanh lắp ghép ở mép Đông.",
            "Tòa H (way#1085632339, 4 tầng trắng có thang thoát hiểm sắt đen góc Đông) đặt Trung tâm Tin học & Tổ GD Nữ công (H.103–105).",
            "Dãy cổ Pháp 3 tầng tường vàng nghệ mái ngói đỏ là khối giữa way#1042586778 (giữa Sân M và Sân cờ THTH).",
            "Dãy J (way#1085632340) thực tế cao 5 TẦNG hiện đại (không phải 2–3 tầng), có bảng LED đỏ và trống trường gỗ đỏ.",
            "Dãy I cực Bắc (way#1085632341, biển I.101) là dãy 3 tầng hiện đại hóa màu kem/vàng nhạt, có bảng rổ gắn tường Lầu 1 và Căn tin mái ngói nhỏ (dù NESCAFÉ) ở góc Tây Bắc.",
            "Nhà C cao 10 tầng + Trệt (là Căn tin Sư phạm), đánh số phòng LẺ TRÁI / CHẴN PHẢI từ sảnh thang máy."
        ]
    },
    "campusGeometry": {
        "areaM2": poly_area(campus_poly),
        "areaHa": round(poly_area(campus_poly) / 10000.0, 2),
        "rotationDegCCW": round(math.degrees(theta), 2),
        "bboxM": bbox(campus_poly),
        "boundaryPolygonM": campus_poly,
    },
    "gates": GATES,
    "outdoorZones": OUTDOOR_ZONES,
    "internalPaths": paths_full,
    "buildings": buildings_full,
    "neighbors": [
        {"side": "Nam (đối diện 280 ADV)", "name": "Trường ĐH Sài Gòn (SGU), Agribank, BIDV, Hẻm 271 An Dương Vương, Trạm xe buýt ĐH Sư phạm", "gameHook": "Đối diện cổng chính; SV SGU hay sang ăn ké căn tin HCMUE"},
        {"side": "Đông (mặt tiền 221 NVC)", "name": "Đường Nguyễn Văn Cừ, Circle K, GS25 (219–221 NVC), đối diện Bộ Công an phía Nam & Texas Chicken / Bonchon", "gameHook": "Đi Cổng phụ 221 NVC ra mua đồ hồi máu 24/7 tại Circle K / GS25"},
        {"side": "Đông Bắc & Khối lõm #9–#10", "name": "Trường ĐH Khoa học Tự nhiên – ĐHQG TP.HCM (HCMUS — Block F, Căn tin KHTN, Lab Vật lý Hạt nhân)", "gameHook": "Ngõ giao thương sau Giảng đường D; hàng rào ngăn cạnh đường Tây; dùng chung căn tin & giao lưu"},
        {"side": "Tây Nam", "name": "Techcombank Q5, FamilyMart, tiệm photo, Trường TH Thực hành Sài Gòn, The Everrich Infinity", "gameHook": "Tiệm photo/in ấn ngay sát Cổng 2 trước giờ nộp tiểu luận"},
        {"side": "Tây Bắc", "name": "Hồ bơi Lam Sơn, Sân bóng đá & Nhà thi đấu Lam Sơn", "gameHook": "Tiếng còi và nước hồ bơi vọng qua tường cánh Tây Sân M"},
        {"side": "Bắc (sau Dãy I)", "name": "Trường THPT Chuyên Lê Hồng Phong & Hẻm 320 Trần Bình Trọng", "gameHook": "Đường biên tận cùng phía Bắc sau lưng Dãy I"}
    ],
    "transitions": [
        {"from": "street_an_duong_vuong", "to": "bldg_block_a", "via": "Cổng số 1 (Lễ tân — chỉ mở dịp lễ lớn) -> Bậc tam cấp 4 dải đỏ", "kind": "ceremonial_gate", "distanceM": 16},
        {"from": "street_an_duong_vuong", "to": "west_spine_road", "via": "Cổng số 2 (Xe máy & SV hằng ngày, sát Nhà sách NXB)", "kind": "main_daily_gate", "distanceM": 10},
        {"from": "west_spine_road", "to": "parking_central_west", "via": "Trạm quẹt thẻ xe mái dây leo (2–3 làn rào vàng–đen)", "kind": "checkpoint_bottleneck", "distanceM": 38},
        {"from": "parking_central_west", "to": "bldg_block_a", "via": "Sảnh vòm Trệt tường đất nung xuyên qua hàng cau vua", "kind": "walkway", "distanceM": 12},
        {"from": "bldg_block_a", "to": "bldg_block_c", "via": "Khối đệm nối cánh Đông Nhà A ↔ Sân Nhà C / Căn tin", "kind": "covered_corridor", "distanceM": 15},
        {"from": "parking_central_west", "to": "bldg_block_b", "via": "Ram xe lăn / 3 bậc lên Sảnh B tự học nâng nền (+45cm)", "kind": "walkway", "distanceM": 15},
        {"from": "parking_central_west", "to": "bldg_block_c", "via": "Vào thẳng Trệt (Căn tin Sư phạm) hoặc Cầu thang đá đen lên Lầu 1", "kind": "walkway_or_stairs", "distanceM": 18},
        {"from": "bldg_block_b", "to": "bldg_block_c", "via": "Cầu vượt trên cao B ↔ C (tầng 3–5, lối tắt không cần xuống sân)", "kind": "skybridge_shortcut", "distanceM": 12},
        {"from": "bldg_block_c", "to": "canteen_patio", "via": "Hành lang Căn tin mở ra Sân dù đỏ ngoài trời phía Nam Nhà C", "kind": "courtyard", "distanceM": 10},
        {"from": "bldg_block_b", "to": "east_west_road_y108", "via": "Lối ra phía Bắc Nhà B gặp trục đường nhựa Đông–Tây", "kind": "road", "distanceM": 10},
        {"from": "east_west_road_y108", "to": "bldg_gym_tdtt", "via": "Cửa sắt hoa văn khung vàng kem & biển 'Cấm đỗ xe'", "kind": "doorway", "distanceM": 30},
        {"from": "east_west_road_y108", "to": "street_nguyen_van_cu", "via": "Cổng phụ 221 Nguyễn Văn Cừ (ra Circle K / GS25)", "kind": "side_gate", "distanceM": 45},
        {"from": "east_west_road_y108", "to": "bldg_hall_d", "via": "Lối vào phía Nam Giảng đường D (giáp ngõ giao thương KHTN)", "kind": "walkway", "distanceM": 15},
        {"from": "west_spine_road", "to": "library_car_plaza", "via": "Đi thẳng trục Tây qua hàng rào khối ĐH KHTN (#9–#10) rồi rẽ phải vào sân Nhà G / Hẻm cây có độc", "kind": "road_and_alley", "distanceM": 55},
        {"from": "library_car_plaza", "to": "bldg_library_g", "via": "Ram dốc mặt Tây cạnh Cây Bao Báp -> Sảnh Trệt (hoặc cửa phụ 4 bậc mặt Nam)", "kind": "entrance_ramp", "distanceM": 12},
        {"from": "bldg_library_g_ground", "to": "bldg_library_g_floor1", "via": "2 cầu thang mở đối xứng (qua 2 cổng xoay Trệt) -> Cổng từ kính xanh + Tủ gửi đồ L1", "kind": "security_gate", "distanceM": 10},
        {"from": "bldg_library_g_ground", "to": "bldg_library_g_floor8_10", "via": "2 thang máy sau sảnh Trệt (đi thẳng Hội trường L8 & Giáo sư L9–10, bỏ qua cổng từ L1!)", "kind": "express_elevator", "distanceM": 10},
        {"from": "library_car_plaza", "to": "bldg_block_h_south", "via": "Đi Bắc qua bãi đậu ô tô & chòi bảo vệ xanh (hoặc đi thẳng đường Tây tới chữ 'H' vàng)", "kind": "courtyard", "distanceM": 20},
        {"from": "bldg_block_h_south", "to": "san_m_blue_court", "via": "Băng qua dải cỏ xanh + đá bước dạo ~3m phía Bắc Tòa H", "kind": "walkway", "distanceM": 8},
        {"from": "san_m_blue_court", "to": "thth_flag_courtyard", "via": "Hẻm mái che hẹp 1,5–2m ở góc Tây Nam giữa Dãy J và Dãy cổ Pháp", "kind": "covered_alley_shortcut", "distanceM": 18},
        {"from": "thth_flag_courtyard", "to": "bldg_block_j_thth", "via": "5 bậc tam cấp dưới bảng LED đỏ -> sảnh Trống trường gỗ đỏ", "kind": "entrance_steps", "distanceM": 8},
        {"from": "thth_flag_courtyard", "to": "bldg_block_i", "via": "Lối lên Dãy I (I.101+) & rẽ trái góc Tây Bắc vào Căn tin THTH (dù NESCAFÉ)", "kind": "courtyard", "distanceM": 12}
    ],
    "timeOfDayRhythm": [
        {"slot": "06:15–07:15", "label": "Ca 1 Sáng sớm ('6:30 trên giấy, 7:00 ngoài đời')", "crowd": "Rất đông tại Cổng 2, Trạm quẹt thẻ xe, 3 thang máy Nhà B & Nhà C", "events": "Xe bánh mì Kebab & quầy xôi Căn tin mở sớm; nhạc Aerobic bắt đầu vang ở góc Tây; học sinh THTH vào Sân cờ"},
        {"slot": "07:30–11:15", "label": "Giờ học sáng & Sinh hoạt CLB", "crowd": "Yên ắng hành lang; Sảnh B rải rác nhóm tự học cắm sạc; Thư viện Nhà G L2–L6 đông dần", "events": "Phòng Đào tạo / CTCT&HSSV (Nhà A L1) làm việc; lớp GDTC học trong Nhà thi đấu & Sân M; học sinh THTH đánh trống chuyển tiết"},
        {"slot": "11:15–13:00", "label": "Giờ cao điểm trưa (Canteen Rush)", "crowd": "Đông nghẹt tại Căn tin Nhà C (thêm SV ĐH KHTN & SGU sang ăn!), Sảnh B ngồi ăn/nghỉ trưa, thang máy Nhà B–C", "events": "Xếp hàng mua phiếu đổi cơm/Spaghetti/chè; mèo trường ngủ trưa dưới tán cây; SV nằm nghỉ trưa lén gần B.606"},
        {"slot": "13:30–17:00", "label": "Ca chiều & Mưa rào Sài Gòn", "crowd": "Đông ở Sân M & Sân cờ (CLB bóng rổ, flashmob, STEM) sau 16:00", "events": "Nếu đổ mưa: Bãi xe trung tâm không mái che kích hoạt sự kiện chạy che nón/áo mưa; Cầu vượt B↔C thành nơi trú mưa chill nhất trường"},
        {"slot": "17:30–21:00", "label": "Buổi tối (Ngoại ngữ, VSTEP & Hoàng hôn)", "crowd": "Khu Bắc (THTH, Sân M) vắng lặng; Nhà B L6 (TT Ngoại ngữ) & Nhà A CN1 vẫn sáng đèn; Nhà C khóa cửa xếp các tầng trên", "events": "Trạm trả sách 24/7 ở Trệt Nhà G vẫn sáng; Cổng 221 NVC hướng ra Circle K/GS25 sáng đèn đêm"}
    ],
    "soundscapes": [
        {"zone": "zone_1_front_gate", "ambient": "Tiếng xe cộ & còi xe buýt đường An Dương Vương, tiếng bước chân trên gạch Sảnh A, giọng nói nhỏ hành chính"},
        {"zone": "zone_2_central_abc", "ambient": "Tiếng động cơ xe máy tại trạm quẹt thẻ, tiếng rì rầm trò chuyện Sảnh B, tiếng chuông thang máy ting-tong, tiếng chảo/mua phiếu Căn tin"},
        {"zone": "zone_3_east_nvc_gym", "ambient": "Tiếng đập cầu lông/bóng chuyền vang trong mái tôn Nhà thi đấu, tiếng còi trọng tài, tiếng đường phố Nguyễn Văn Cừ"},
        {"zone": "zone_4_mid_library_d", "ambient": "Ngoài sân: tiếng gió qua tán Cây Bao Báp & lá khô; Trong Thư viện Nhà G: tiếng bíp cổng từ/máy SELF CHECK, điều hòa êm, tiếng lật trang giấy cực tĩnh"},
        {"zone": "zone_5_north_sports_hk", "ambient": "Tiếng đập bóng rổ trên mặt sân nhựa Sân M, nhạc Aerobic remix vọng từ góc Tây, tiếng còi & nước từ Hồ bơi Lam Sơn bên kia tường"},
        {"zone": "zone_6_thth_ij", "ambient": "Tiếng trống trường gỗ đỏ Dãy J vang giòn, tiếng cười nói học sinh cấp 3, tiếng chim sẻ trên mái ngói đỏ cổ Pháp"}
    ],
    "referenceVideos": [
        {"id": "7MIoOTSc2co", "date": "2026-07-18", "duration": "05:18", "title": "POV: Hướng dẫn đi vào Tòa thư viện HCMUE", "url": "https://www.youtube.com/watch?v=7MIoOTSc2co", "covers": "Cổng 1–2, đường Tây, ranh ĐH KHTN #9–#10, Tòa H, Cây Bao Báp, Trệt Nhà G"},
        {"id": "I8OjBK4cL14", "date": "2026-06-02", "duration": "05:43", "title": "Tổng quan về thư viện Trường Đại học Sư phạm TP. Hồ Chí Minh", "url": "https://www.youtube.com/watch?v=I8OjBK4cL14", "covers": "Trọn bộ Trệt + Lầu 1–6 + Danh bạ 11 tầng Tòa nhà G"},
        {"id": "2FzfF2Bevj4", "date": "2026-03-16", "duration": "12:41", "title": "Vlog #1: Một ngày đi học tại HCMUE mà chỉ nói Tiếng Trung (K51 2k7)", "url": "https://www.youtube.com/watch?v=2FzfF2Bevj4", "covers": "Cập nhật 2026: Căn tin, Nhà A, Hẻm Cây thí nghiệm có độc, Nhà G, Sân M xanh dương, Nhà C L7 (705/707), Mèo trường"},
        {"id": "baCaKfIenMY", "date": "2025-04-13", "duration": "12:10", "title": "Khám phá trường ĐH Sư phạm TP.HCM - HCMUE (Tường Học Đường)", "url": "https://www.youtube.com/watch?v=baCaKfIenMY", "covers": "Nhà A, Nhà B, Sảnh B (ổ điện/bình nước/AED/Grab), Bãi xe & Ngõ giao thương, Nhà thi đấu TDTT, Cây Bao Báp 1993, GĐ D/TT Tin học, Căn tin Spaghetti"},
        {"id": "qePbhxra820", "date": "2023-04-15", "duration": "13:07", "title": "Khám Phá Trường ĐH Sư Phạm TP.HCM (HCMUE) Cơ Sở 1 (Trung Hiếu Võ)", "url": "https://www.youtube.com/watch?v=qePbhxra820", "covers": "Cổng 2, Trạm quẹt thẻ, Bãi xe, toàn bộ Trệt–L3 Nhà A, Sảnh B & L1–L6 Nhà B, Căn tin 4 khu, L1–L10 Nhà C (KOICA, CREFAP)"},
        {"id": "7tDYuOYQ_Ko", "date": "2020-06-10", "duration": "16:24", "title": "Thăm trường ĐH Sư Phạm TP.HCM (Schannel)", "url": "https://www.youtube.com/watch?v=7tDYuOYQ_Ko", "covers": "Lore & văn hóa sinh viên, Cầu vượt B↔C, Căn tin dùng chung, Nhà thi đấu & giai thoại mất xe 2015, Cây Bao Báp, góc nhạc Aerobic"},
        {"id": "tCbj6-Al1hM", "date": "2022-07-14", "duration": "04:47", "title": "Giới thiệu Trường Trung học Thực hành ĐHSP TP.HCM - 2022", "url": "https://www.youtube.com/watch?v=tCbj6-Al1hM", "covers": "Dãy J 5T (LED đỏ), Dãy I (I.101), Dãy cổ Pháp 3T, Sân M, Sân cờ 2 bảng rổ, Phòng học/Lab Vật lý/Giáo viên/Truyền thống, Hội trường B"},
        {"id": "T3AXSK4ngrs", "date": "2022-07-09", "duration": "04:01", "title": "Giới thiệu Trường Trung học Thực hành ĐHSP TP.HCM (20 năm)", "url": "https://www.youtube.com/watch?v=T3AXSK4ngrs", "covers": "Flycam Nhà A (4 dải bậc đỏ), Trống trường gỗ đỏ Dãy J, Căn tin góc Tây Bắc dù NESCAFÉ, Phòng Tin học & WC"},
        {"id": "tAuQ2RYaYK8", "date": "2022-07-09", "duration": "03:52", "title": "Các hoạt động ngoại khóa Trường Trung học Thực hành ĐHSP TP.HCM", "url": "https://www.youtube.com/watch?v=tAuQ2RYaYK8", "covers": "6 CLB THTH, lễ hội Mì gói, Acoustic Night, STEM, tiểu cảnh I ❤️ HCMUE"},
        {"id": "m1Z1IOwbeWU", "date": "2020-06-06", "duration": "21:46", "title": "Test GoPro - Một Ngày Học Tại HCMUE (Hữu Phúc)", "url": "https://www.youtube.com/watch?v=m1Z1IOwbeWU", "covers": "Góc nhìn sinh viên học cuối tuần, nghỉ trưa lầu 5"}
    ],
    "specialPropsAndNooks": SPECIAL_PROPS_AND_NOOKS,
    "tilemapArchitecture": {
        "recommendedOverworldScale": "2.0 meters/tile (32px tile) -> ~91 x 138 tiles total, or split into 6 seamless scenes",
        "recommendedInteriorScale": "1.0 meter/tile (32px tile) for rooms, corridors, canteen, and 11-floor Library tower",
        "sceneList": [
            {"id": "scene_01_adv_front_gate_a", "name": "Mặt tiền 280 ADV, Cổng 1 & 2, Nhà A (Trệt & Sảnh A)"},
            {"id": "scene_02_parking_sanh_b_canteen", "name": "Bãi xe trung tâm/Tây, Sảnh B, Nhà C Trệt (Căn tin) & Sân dù đỏ"},
            {"id": "scene_03_abc_upper_skybridge", "name": "Tầng trên Nhà A–B–C, Cầu vượt B↔C, Hội trường B (L5), KOICA (C6), CREFAP (C10)"},
            {"id": "scene_04_nvc_gym_d", "name": "Cổng 221 NVC, Nhà thi đấu TDTT, Giảng đường D & Ngõ giao thương KHTN"},
            {"id": "scene_05_library_g_tower", "name": "Sân Nhà G, Cây Bao Báp, Hẻm cây có độc & Tháp Thư viện 11 tầng"},
            {"id": "scene_06_toah_sanm_thth_ij", "name": "Tòa H, Sân M xanh dương, Dãy cổ Pháp 3T, Sân cờ THTH, Dãy J 5T, Dãy I 3T & Căn tin Tây Bắc"}
        ]
    }
}

with open(ROOT / "campus-micro-data.json", "w", encoding="utf-8") as f:
    json.dump(micro_json, f, ensure_ascii=False, indent=2)


# ======================== 3. REBUILD MASTER MAP V2 (SVG) ========================
def build_master_svg():
    SCALE = 4.5
    X_MIN_W, X_MAX_W = -48.0, 212.0
    Y_MIN_W, Y_MAX_W = -34.0, 298.0
    MAP_W = (X_MAX_W - X_MIN_W) * SCALE
    MAP_H = (Y_MAX_W - Y_MIN_W) * SCALE
    LEGEND_W = 450
    PAD = 24
    SVG_W = int(MAP_W + LEGEND_W + PAD * 2)
    SVG_H = int(MAP_H + PAD * 2 + 58)

    sx = lambda x: round(PAD + (x - X_MIN_W) * SCALE, 1)
    sy = lambda y: round(PAD + 58 + (Y_MAX_W - y) * SCALE, 1)
    pstr = lambda pts: " ".join(f"{sx(x)},{sy(y)}" for x, y in pts)

    CAT = {
        "academic_admin":   ("#2563EB", "#DBEAFE", "#1E3A8A"),
        "academic_main":    ("#0284C7", "#E0F2FE", "#0C4A6E"),
        "library":          ("#7C3AED", "#EDE9FE", "#4C1D95"),
        "sports":           ("#059669", "#D1FAE5", "#064E3B"),
        "academic_north":   ("#D97706", "#FEF3C7", "#78350F"),
        "highschool":       ("#DC2626", "#FEE2E2", "#7F1D1D"),
        "connector":        ("#475569", "#CBD5E1", "#1E293B"),
        "service":          ("#64748B", "#F1F5F9", "#334155"),
        "neighbor_enclave": ("#6B21A8", "url(#hcmusHatch)", "#581C87"),
    }
    OUT_ST = {
        "courtyard":   ("#FDE68A", "#D97706", "0.45"),
        "parking":     ("#CBD5E1", "#475569", "0.55"),
        "canteen":     ("#FDBA74", "#C2410C", "0.55"),
        "sports_blue": ("#38BDF8", "#0369A1", "0.60"),
    }

    s = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{SVG_W}" height="{SVG_H}" viewBox="0 0 {SVG_W} {SVG_H}" font-family="DejaVu Sans, Arial, sans-serif">']
    s.append('<defs>')
    s.append(f'<clipPath id="mapClip"><rect x="{PAD}" y="{PAD+58}" width="{MAP_W}" height="{MAP_H}" rx="8"/></clipPath>')
    s.append('<pattern id="hcmusHatch" width="8" height="8" patternUnits="userSpaceOnUse" patternTransform="rotate(45)"><rect width="8" height="8" fill="#F3E8FF"/><line x1="0" y1="0" x2="0" y2="8" stroke="#9333EA" stroke-width="2"/></pattern>')
    s.append('</defs>')
    s.append(f'<rect width="{SVG_W}" height="{SVG_H}" fill="#F8FAFC"/>')

    # Header
    s.append(f'<rect x="0" y="0" width="{SVG_W}" height="58" fill="#0F172A"/>')
    s.append('<text x="24" y="26" fill="#FFFFFF" font-size="18" font-weight="bold">BẢN ĐỒ TỔNG THỂ HCMUE (V2 — ĐÃ HIỆU CHỈNH MICRO TỪ 10 VIDEO 2019–07/2026)</text>')
    s.append('<text x="24" y="46" fill="#94A3B8" font-size="11.5">280 An Dương Vương &amp; 221 Nguyễn Văn Cừ (3,06 ha) | OSM + Google Maps + Sổ tay K51 + POV Thực tế | Xoay 22,3° chuẩn lưới Top-down 2D</text>')

    map_x0, map_y0 = PAD, PAD + 58
    s.append(f'<rect x="{map_x0}" y="{map_y0}" width="{MAP_W}" height="{MAP_H}" fill="#EFF6FF" stroke="#CBD5E1" stroke-width="1.5" rx="8"/>')
    s.append('<g clip-path="url(#mapClip)">')

    # 10m grid
    for gx in range(-40, 211, 10):
        maj = gx % 50 == 0
        s.append(f'<line x1="{sx(gx)}" y1="{map_y0}" x2="{sx(gx)}" y2="{map_y0+MAP_H}" stroke="{"#CBD5E1" if maj else "#E2E8F0"}" stroke-width="{"1" if maj else "0.5"}"/>')
        if maj and gx >= 0:
            s.append(f'<text x="{sx(gx)+3}" y="{map_y0+13}" fill="#64748B" font-size="10">{gx}m</text>')
    for gy in range(-30, 301, 10):
        maj = gy % 50 == 0
        s.append(f'<line x1="{map_x0}" y1="{sy(gy)}" x2="{map_x0+MAP_W}" y2="{sy(gy)}" stroke="{"#CBD5E1" if maj else "#E2E8F0"}" stroke-width="{"1" if maj else "0.5"}"/>')
        if maj and gy >= 0:
            s.append(f'<text x="{map_x0+4}" y="{sy(gy)-3}" fill="#64748B" font-size="10">{gy}m</text>')

    # Neighbors
    for wid, lbl, fl, st in [
        (140703186, "ĐH KHOA HỌC TỰ NHIÊN\n(HCMUS - 227 NVC)", "#E2E8F0", "#94A3B8"),
        (140703181, "THPT CHUYÊN LÊ HỒNG PHONG", "#E2E8F0", "#94A3B8"),
        (140703177, "Hồ bơi\nLam Sơn", "#CFFAFE", "#67E8F9"),
        (140703175, "Sân bóng &amp;\nNTĐ Lam Sơn", "#DCFCE7", "#86EFAC"),
        (140703185, "TH Thực hành\nSài Gòn", "#E2E8F0", "#94A3B8"),
        (152993734, "ĐẠI HỌC SÀI GÒN (SGU - 273 An Dương Vương)", "#E2E8F0", "#94A3B8"),
    ]:
        if wid in ways:
            npts = way_rot_pts(wid)
            s.append(f'<polygon points="{pstr(npts)}" fill="{fl}" stroke="{st}" stroke-width="1" stroke-dasharray="4,3" opacity="0.72"/>')
            nb = bbox(npts)
            lx = max(X_MIN_W + 18, min(X_MAX_W - 22, nb["cx"]))
            ly = max(Y_MIN_W + 10, min(Y_MAX_W - 10, nb["cy"]))
            for i, ln in enumerate(lbl.split("\n")):
                s.append(f'<text x="{sx(lx)}" y="{sy(ly)+i*13}" text-anchor="middle" fill="#64748B" font-size="10" font-weight="bold">{ln}</text>')

    # Streets
    s.append(f'<rect x="{sx(-50)}" y="{sy(-2)}" width="{260*SCALE}" height="{20*SCALE}" fill="#CBD5E1" opacity="0.88"/>')
    s.append(f'<line x1="{sx(-50)}" y1="{sy(-12)}" x2="{sx(215)}" y2="{sy(-12)}" stroke="#FFFFFF" stroke-width="2" stroke-dasharray="12,10"/>')
    s.append(f'<text x="{sx(80)}" y="{sy(-15)}" text-anchor="middle" fill="#334155" font-size="13" font-weight="bold">ĐƯỜNG AN DƯƠNG VƯƠNG (280 ADV — Trạm xe buýt ĐH Sư phạm)</text>')

    s.append(f'<rect x="{sx(178)}" y="{sy(300)}" width="{24*SCALE}" height="{335*SCALE}" fill="#CBD5E1" opacity="0.88"/>')
    s.append(f'<line x1="{sx(190)}" y1="{sy(300)}" x2="{sx(190)}" y2="{sy(-35)}" stroke="#FFFFFF" stroke-width="2" stroke-dasharray="12,10"/>')
    s.append(f'<text x="{sx(193)}" y="{sy(75)}" text-anchor="middle" fill="#334155" font-size="13" font-weight="bold" transform="rotate(-90 {sx(193)} {sy(75)})">ĐƯỜNG NGUYỄN VĂN CỪ (Cổng phụ 221 NVC • Circle K • GS25)</text>')

    # Campus Boundary
    s.append(f'<polygon points="{pstr(campus_poly)}" fill="#FEFCE8" stroke="#15803D" stroke-width="3"/>')

    # Outdoor Zones
    for oz in OUTDOOR_ZONES:
        fl, st, op = OUT_ST[oz["type"]]
        s.append(f'<rect x="{sx(oz["x"])}" y="{sy(oz["y"]+oz["h"])}" width="{oz["w"]*SCALE}" height="{oz["h"]*SCALE}" fill="{fl}" stroke="{st}" stroke-width="1.3" stroke-dasharray="5,3" opacity="{op}" rx="4"/>')
        s.append(f'<text x="{sx(oz["x"]+oz["w"]/2)}" y="{sy(oz["y"]+oz["h"]/2)}" text-anchor="middle" fill="#0F172A" font-size="9.5" font-weight="bold">{escape(oz["name"])}</text>')

    # Paths
    for p in paths_full:
        s.append(f'<polyline points="{pstr(p["polylineM"])}" fill="none" stroke="#94A3B8" stroke-width="6" stroke-linecap="round" stroke-linejoin="round" opacity="0.75"/>')
        s.append(f'<polyline points="{pstr(p["polylineM"])}" fill="none" stroke="#FFFFFF" stroke-width="1.2" stroke-dasharray="6,6" opacity="0.9"/>')

    # Skybridge B <-> C
    s.append(f'<line x1="{sx(124)}" y1="{sy(70)}" x2="{sx(124)}" y2="{sy(63)}" stroke="#0F172A" stroke-width="6"/>')
    s.append(f'<line x1="{sx(124)}" y1="{sy(70)}" x2="{sx(124)}" y2="{sy(63)}" stroke="#FACC15" stroke-width="2.5" stroke-dasharray="3,2"/>')

    # Buildings
    for idx, b in enumerate(buildings_full, 1):
        st, fl, tc = CAT[b["category"]]
        dash = ' stroke-dasharray="5,3"' if b["owner"] == "HCMUS" else ""
        s.append(f'<polygon points="{pstr(b["polygonM"])}" fill="{fl}" stroke="{st}" stroke-width="2.2"{dash}/>')
        bx, by = b["bbox"]["cx"], b["bbox"]["cy"]
        s.append(f'<circle cx="{sx(bx)}" cy="{sy(by)-10}" r="9" fill="{st}"/>')
        s.append(f'<text x="{sx(bx)}" y="{sy(by)-6.5}" text-anchor="middle" fill="#FFFFFF" font-size="9.5" font-weight="bold">{idx}</text>')
        s.append(f'<text x="{sx(bx)}" y="{sy(by)+9}" text-anchor="middle" fill="{tc}" font-size="9" font-weight="bold">{escape(b["code"])}</text>')

    # Special Landmark Pins (Baobab, Toxic plants, Card booth, THTH canteen, Blue booth)
    for px, py, lbl, col in [
        (50.5, 126.0, "🌳 Cây Bao Báp (1993)", "#15803D"),
        (42.0, 146.0, "☠ Cây TN có độc", "#B91C1C"),
        (13.0, 48.0, "🎫 Quẹt thẻ xe", "#B45309"),
        (42.5, 206.0, "Nhà tôn xanh", "#1D4ED8"),
        (12.0, 260.0, "☕ Căn tin THTH", "#C2410C"),
    ]:
        s.append(f'<circle cx="{sx(px)}" cy="{sy(py)}" r="4.5" fill="{col}" stroke="#FFFFFF" stroke-width="1.5"/>')
        s.append(f'<rect x="{sx(px)+6}" y="{sy(py)-8}" width="{len(lbl)*5.6+8}" height="15" fill="#FFFFFF" stroke="{col}" stroke-width="1" rx="3" opacity="0.93"/>')
        s.append(f'<text x="{sx(px)+10}" y="{sy(py)+3}" fill="{col}" font-size="8.5" font-weight="bold">{escape(lbl)}</text>')

    # Gates
    for g in GATES:
        s.append(f'<circle cx="{sx(g["x"])}" cy="{sy(g["y"])}" r="8" fill="#EF4444" stroke="#FFFFFF" stroke-width="2"/>')
        s.append(f'<text x="{sx(g["x"])}" y="{sy(g["y"])+3.5}" text-anchor="middle" fill="#FFFFFF" font-size="9.5" font-weight="bold">G</text>')

    for gx, gy, w, txt in [
        (43, -2.5, 168, "CỔNG 1 — 280 ADV (Lễ lớn)"),
        (-16, -2.5, 148, "CỔNG 2 — Xe máy &amp; SV"),
        (138, 113, 145, "CỔNG PHỤ 221 NVC"),
    ]:
        s.append(f'<rect x="{sx(gx)}" y="{sy(gy)}" width="{w}" height="17" fill="#DC2626" rx="3"/>')
        s.append(f'<text x="{sx(gx)+w/2}" y="{sy(gy)+12}" text-anchor="middle" fill="#FFFFFF" font-size="9.5" font-weight="bold">{txt}</text>')

    # Compass + Scale bar
    cx_c, cy_c = sx(158), sy(265)
    s.append(f'<circle cx="{cx_c}" cy="{cy_c}" r="28" fill="#FFFFFF" stroke="#64748B" stroke-width="1.5" opacity="0.95"/>')
    ang = math.radians(22.32)
    nx, ny = cx_c + 20 * math.sin(ang), cy_c - 20 * math.cos(ang)
    s.append(f'<line x1="{cx_c}" y1="{cy_c}" x2="{nx:.1f}" y2="{ny:.1f}" stroke="#DC2626" stroke-width="2.5"/>')
    s.append(f'<circle cx="{nx:.1f}" cy="{ny:.1f}" r="3" fill="#DC2626"/>')
    s.append(f'<text x="{cx_c+10}" y="{cy_c-14}" fill="#DC2626" font-size="9.5" font-weight="bold">N thật</text>')
    s.append(f'<text x="{cx_c}" y="{cy_c+18}" text-anchor="middle" fill="#475569" font-size="8.5">+22.3°</text>')

    sbx, sby = sx(-40), sy(285)
    s.append(f'<rect x="{sbx-6}" y="{sby-18}" width="242" height="36" fill="#FFFFFF" stroke="#94A3B8" rx="4" opacity="0.92"/>')
    s.append(f'<rect x="{sbx}" y="{sby}" width="{25*SCALE}" height="6" fill="#0F172A"/>')
    s.append(f'<rect x="{sbx+25*SCALE}" y="{sby}" width="{25*SCALE}" height="6" fill="#FFFFFF" stroke="#0F172A"/>')
    s.append(f'<text x="{sbx}" y="{sby-4}" fill="#0F172A" font-size="9.5" font-weight="bold">0m</text>')
    s.append(f'<text x="{sbx+25*SCALE}" y="{sby-4}" text-anchor="middle" fill="#0F172A" font-size="9.5">25m</text>')
    s.append(f'<text x="{sbx+50*SCALE}" y="{sby-4}" text-anchor="end" fill="#0F172A" font-size="9.5" font-weight="bold">50m (=25 tile @2m)</text>')
    s.append('</g>')

    # Legend Panel
    lx0, ly = map_x0 + MAP_W + 16, map_y0
    s.append(f'<rect x="{lx0}" y="{ly}" width="{LEGEND_W-16}" height="{MAP_H}" fill="#FFFFFF" stroke="#CBD5E1" stroke-width="1.5" rx="8"/>')
    cy_l = ly + 26
    s.append(f'<text x="{lx0+14}" y="{cy_l}" fill="#0F172A" font-size="14" font-weight="bold">16 KHỐI CÔNG TRÌNH (ĐÃ XÁC MINH VIDEO)</text>')
    cy_l += 18
    s.append(f'<text x="{lx0+14}" y="{cy_l}" fill="#64748B" font-size="10">Gạch chéo tím = Khối của ĐH KHTN nằm xen ranh</text>')
    cy_l += 18
    for idx, b in enumerate(buildings_full, 1):
        st, fl, tc = CAT[b["category"]]
        s.append(f'<circle cx="{lx0+22}" cy="{cy_l-4}" r="8.5" fill="{st}"/>')
        s.append(f'<text x="{lx0+22}" y="{cy_l-0.5}" text-anchor="middle" fill="#FFFFFF" font-size="9" font-weight="bold">{idx}</text>')
        hdr = f'{b["code"]} — {b["areaM2"]:.0f} m² ({b["floorLabel"]})'
        s.append(f'<text x="{lx0+36}" y="{cy_l-1}" fill="#0F172A" font-size="10" font-weight="bold">{escape(hdr[:58])}</text>')
        cy_l += 14
        sub = b["name"][:60] + ("…" if len(b["name"]) > 60 else "")
        s.append(f'<text x="{lx0+36}" y="{cy_l-1}" fill="#475569" font-size="9">{escape(sub)}</text>')
        cy_l += 17

    cy_l += 10
    s.append(f'<line x1="{lx0+14}" y1="{cy_l}" x2="{lx0+LEGEND_W-30}" y2="{cy_l}" stroke="#E2E8F0"/>')
    cy_l += 20
    s.append(f'<text x="{lx0+14}" y="{cy_l}" fill="#0F172A" font-size="13" font-weight="bold">HIỆU CHỈNH LỚN SO VỚI BẢN MACRO V1</text>')
    cy_l += 18
    fixes = [
        "• Nhà G (Thư viện) cao 11 TẦNG (Trệt + L1–10), không phải 7T",
        "• Khối #9 &amp; #10 thuộc ĐH KHTN (Khoa Vật lý Hạt nhân)",
        "• Cây Bao Báp (1993) nằm sát ram dốc mặt Tây Nhà G",
        "• Tòa H (#11) 4T trắng + thang thoát hiểm đen (TT Tin học)",
        "• Sân M (2025–26) sơn XANH DƯƠNG + nhà tôn xanh mép Đông",
        "• Dãy cổ Pháp mái ngói đỏ 3T là khối giữa (#14, THTH)",
        "• Dãy J (#15) cao 5 TẦNG hiện đại + LED đỏ + trống trường",
        "• Dãy I (#16, I.101) cao 3T + Căn tin mái ngói góc Tây Bắc",
        "• Căn tin chính nằm ở TRỆT NHÀ C (luật mua phiếu đổi món)",
    ]
    for fx in fixes:
        s.append(f'<text x="{lx0+16}" y="{cy_l}" fill="#334155" font-size="10">{fx}</text>')
        cy_l += 17

    s.append('</svg>')
    (ROOT / "campus-macro-map.svg").write_text("\n".join(s), encoding="utf-8")


# ======================== 4. MICRO ARCHITECTURAL BLUEPRINT SVGs ========================
def svg_header(w, h, title, subtitle):
    return [
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}" font-family="DejaVu Sans, Arial, sans-serif">',
        f'<rect width="{w}" height="{h}" fill="#F8FAFC"/>',
        f'<rect x="0" y="0" width="{w}" height="62" fill="#0F172A"/>',
        f'<text x="24" y="28" fill="#FFFFFF" font-size="18" font-weight="bold">{escape(title)}</text>',
        f'<text x="24" y="49" fill="#94A3B8" font-size="11.5">{escape(subtitle)}</text>',
    ]


def box(s, x, y, w, h, fill, stroke, title="", lines=None, rx=6, sw=2, title_col="#0F172A", title_sz=11.5):
    s.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="{fill}" stroke="{stroke}" stroke-width="{sw}" rx="{rx}"/>')
    cy = y + 18
    if title:
        s.append(f'<text x="{x+10}" y="{cy}" fill="{title_col}" font-size="{title_sz}" font-weight="bold">{escape(title)}</text>')
        cy += 16
    if lines:
        for ln in lines:
            s.append(f'<text x="{x+10}" y="{cy}" fill="#334155" font-size="9.5">{escape(ln)}</text>')
            cy += 13.5


def badge(s, x, y, txt, bg="#DC2626", fg="#FFFFFF"):
    w = max(40, len(txt) * 6.2 + 12)
    s.append(f'<rect x="{x}" y="{y}" width="{w:.0f}" height="17" fill="{bg}" rx="3"/>')
    s.append(f'<text x="{x+w/2:.1f}" y="{y+12}" text-anchor="middle" fill="{fg}" font-size="9" font-weight="bold">{escape(txt)}</text>')


def build_micro_zone12_svg():
    """Micro Blueprint for Zone 1 & 2: 280 ADV Gates, Parking, Nhà A, Sảnh B, Nhà B, Nhà C & Căn tin."""
    W, H = 1600, 1140
    s = svg_header(
        W, H,
        "SƠ ĐỒ MICRO KHU 1 & 2 — CỔNG 280 ADV, BÃI XE, NHÀ A, SẢNH B, NHÀ B, NHÀ C & CĂN TIN",
        "Chi tiết mặt bằng Trệt + Cấu trúc tầng trên, lõi thang máy, cầu vượt B↔C, quy tắc đánh số phòng & vật thể tương tác cho Tilemap 2D"
    )

    # Background campus ground
    s.append('<rect x="20" y="78" width="1100" height="960" fill="#FEFCE8" stroke="#15803D" stroke-width="2.5" rx="8"/>')

    # --- NORTH ROAD Y=108m ---
    s.append('<rect x="20" y="78" width="1100" height="36" fill="#CBD5E1"/>')
    s.append('<text x="570" y="100" text-anchor="middle" fill="#1E293B" font-size="11.5" font-weight="bold">↑ TRỤC ĐƯỜNG NHỰA ĐÔNG–TÂY (Y = 108m) → ĐI ĐÔNG RA CỔNG PHỤ 221 NVC / NHÀ THI ĐẤU | ĐI BẮC LÊN NHÀ G (THƯ VIỆN) &amp; TÒA H ↑</text>')

    # --- WEST SPINE ROAD & PERGOLA ---
    s.append('<rect x="22" y="114" width="108" height="846" fill="#E2E8F0"/>')
    s.append('<rect x="22" y="114" width="22" height="846" fill="#38BDF8" opacity="0.55"/>')
    s.append('<text x="33" y="540" text-anchor="middle" fill="#0369A1" font-size="10" font-weight="bold" transform="rotate(-90 33 540)">MÁI TÔN XANH DƯƠNG + TƯỜNG DÂY LEO + HÀNG CÂY HOÀNG NAM (Ô TÔ ĐẬU DỌC)</text>')
    s.append('<text x="82" y="540" text-anchor="middle" fill="#334155" font-size="11" font-weight="bold" transform="rotate(-90 82 540)">TRỤC ĐƯỜNG NỘI BỘ TÂY (THẲNG TỪ CỔNG 2 LÊN KHU BẮC)</text>')
    box(s, 48, 700, 78, 88, "#ECFDF5", "#059669", "Công viên nhỏ", ["• Ghế đá VNPT", "• Bàn đá tròn", "• Chòi gỗ nhỏ", "• Cổng xếp inox"], title_sz=9.5)

    # --- NHÀ B (TOP CENTER, 7 FLOORS) ---
    box(s, 175, 130, 560, 290, "#E0F2FE", "#0284C7", "TÒA NHÀ B — 7 TẦNG (2.617 m² — LỚN NHẤT TRƯỜNG)", [], sw=2.5, title_col="#0C4A6E", title_sz=13)
    # Hybrid corridors diagram inside Nhà B
    s.append('<rect x="185" y="160" width="540" height="24" fill="#FFFFFF" stroke="#94A3B8" stroke-dasharray="4,2"/>')
    s.append('<text x="455" y="176" text-anchor="middle" fill="#475569" font-size="9.5" font-weight="bold">BAN CÔNG NGOÀI TRỜI PHÍA BẮC (Con tiện trắng + Lam chắn nắng xám)</text>')

    box(s, 185, 190, 200, 108, "#FFFFFF", "#0284C7", "Cánh Tây Nhà B (L1–L6)", [
        "• L1–3: Phòng máy lạnh âm trần",
        "  (B.111, B.206 bàn lục giác 6 chỗ)",
        "• L4: 6 Khoa XH–GD (Văn, Sử, Địa...)",
        "• L5: Khoa Sinh → Lý → Photo → Hóa",
        "• L5: Toán–Tin (503), CNTT (506–07)",
        "• L6: TT Ngoại ngữ & Tiếng Anh"
    ], title_sz=10)

    # Central Core of Nhà B
    box(s, 393, 190, 152, 108, "#FFF1F2", "#9F1239", "LÕI GIỮA NHÀ B", [
        "• 3 THANG MÁY (granite",
        "  xám + sọc đỏ đô + 2 TV)",
        "• Cầu thang bộ granite",
        "• Ban công hóng gió",
        "• Máy Pepsi xanh lá (Trệt)",
        "• L5 cạnh lõi: HỘI TRƯỜNG B"
    ], title_col="#881337", title_sz=10)

    box(s, 553, 190, 172, 108, "#FFFFFF", "#0284C7", "Cánh Đông Nhà B", [
        "• Hành lang giữa trong nhà",
        "  (gạch kem + ô 2x2 xám)",
        "• L6: B.606 (biển 'cấm ngủ')",
        "• Cuối Đông L6: Co-Office",
        "  (view tháp BITEXCO!)",
        "• Cầu thang phụ granite đen"
    ], title_sz=10)

    # Sảnh B Ground Plinth
    box(s, 185, 306, 540, 104, "#FFF7ED", "#EA580C", "TRỆT: SẢNH B — KHU TỰ HỌC MỞ NÂNG NỀN (+45cm, có ram xe lăn inox)", [
        "• Hàng bàn gỗ/sắt mặt ĐỎ ĐÔ liền ghế dài | Ổ ĐIỆN cắm laptop + BÌNH NƯỚC UỐNG miễn phí xung quanh",
        "• Tường cây dây leo giả (góc trái) + Tủ AED/Sơ cứu trắng + Màn hình Grab xanh trên cột + Máy bán nước tự động",
        "• Nơi diễn ra gian hàng CLB, sự kiện sinh viên, bảng thông báo tập trung — đông nhất giờ ra chơi!"
    ], title_col="#9A3412", title_sz=10.5)

    # --- SKYBRIDGE B <-> C ---
    s.append('<rect x="735" y="340" width="55" height="44" fill="#FEF08A" stroke="#0F172A" stroke-width="2.5" rx="4"/>')
    s.append('<text x="762.5" y="359" text-anchor="middle" fill="#0F172A" font-size="9" font-weight="bold">CẦU VƯỢT</text>')
    s.append('<text x="762.5" y="373" text-anchor="middle" fill="#9A3412" font-size="8.5" font-weight="bold">B ↔ C (L3–5)</text>')

    # --- NHÀ C + CĂN TIN (EAST, 10 FLOORS + GROUND) ---
    # Main body + curved rotunda on East
    s.append('<rect x="790" y="325" width="235" height="335" fill="#DBEAFE" stroke="#2563EB" stroke-width="2.5" rx="6"/>')
    s.append('<path d="M 1025 325 A 85 167.5 0 0 1 1025 660 Z" fill="#BAE6FD" stroke="#0284C7" stroke-width="2.5"/>')
    s.append('<text x="908" y="346" text-anchor="middle" fill="#1E3A8A" font-size="13" font-weight="bold">TÒA NHÀ C (10 TẦNG + TRỆT)</text>')
    s.append('<text x="1062" y="425" text-anchor="middle" fill="#0369A1" font-size="9.5" font-weight="bold" transform="rotate(90 1062 425)">VÒM KÍNH BÁN NGUYỆT XANH</text>')

    # Inside Rotunda (East)
    box(s, 965, 360, 118, 128, "#FFF1F2", "#BE123C", "Sảnh Vòm Đông", [
        "• 3 THANG MÁY",
        "  (đá cam–xám)",
        "• 2 cột tròn cam",
        "• Góc trên-phải:",
        "  NHÀ VỆ SINH (WC)",
        "• L1: Bàn tự học",
        "• Thang đá đen kín"
    ], title_col="#881337", title_sz=9.5)

    # Upper Floors summary in Nhà C
    box(s, 798, 360, 160, 148, "#FFFFFF", "#2563EB", "Lầu 1–10 (Hành lang kín)", [
        "• Đầu mỗi tầng: CỬA XẾP SẮT",
        "• Đánh số từ thang máy:",
        "  LẺ TRÁI | CHẴN PHẢI",
        "• L1: Sau ĐH, GDQP, Công đoàn",
        "• L3: Phòng máy IT (ô 11–25)",
        "• L4: Bảng cảm ứng | L5: Hội thảo",
        "• L6: KOICA (kệ giày gỗ 603!)",
        "• L7: 701–707 | L8–9: Khóa",
        "• L10: TT Pháp CREFAP"
    ], title_sz=9.5)

    # CĂN TIN SƯ PHẠM (Ground floor of Nhà C)
    box(s, 798, 516, 285, 136, "#FFEDD5", "#C2410C", "TRỆT NHÀ C: CĂN TIN SƯ PHẠM (Dùng chung SV KHTN & SGU)", [
        "1. Góc trái ngoài: XE BÁNH MÌ KEBAB + tượng đầu bếp (phải mua phiếu!)",
        "2. CỬA HÀNG TIỆN LỢI máy lạnh (tủ gửi đồ 12 ngăn bên ngoài, quầy mì)",
        "3. QUẦY ĂN NÓNG (Hủ tiếu 25k, Cơm tấm, Spaghetti đặc trưng, Chè, Trà đào)",
        "4. HÀNH LANG ĂN UỐNG (cột tròn cam đất, bàn gỗ 4 chỗ, ghế nhựa kem)",
        "   + Cầu thang đá đen lớn uốn quanh cột tròn cam nối lên Lầu 1"
    ], title_col="#9A3412", title_sz=9.5)

    # Sân Nhà C & Dù đỏ (South of Nhà C, East of Nhà A)
    box(s, 845, 672, 255, 130, "#FED7AA", "#EA580C", "SÂN NHÀ C & SÂN DÙ ĐỎ NGOÀI TRỜI", [
        "• Mái tôn đỏ lối vào + cây treo",
        "• Dãy bàn ăn dưới DÙ ĐỎ khổng lồ",
        "• Hầm/lối thông thoáng dưới nhà 3–4T",
        "• Điểm dừng: Mèo trường hay ngủ cạnh bồn gạch",
        "• Khối đệm nối trực tiếp cánh Đông Nhà A"
    ], title_col="#9A3412", title_sz=9.5)

    # --- CENTRAL PARKING COURTYARD (NO ROOF!) ---
    box(s, 175, 442, 595, 220, "#E2E8F0", "#475569", "SÂN TRUNG TÂM & BÃI GIỮ XE MÁY LỚN (100% KHÔNG MÁI CHE!)", [
        "• Lát gạch con sâu xám kẻ vạch xanh dương, rào ống sắt trắng–đỏ chia làn hàng trăm xe máy",
        "• Đặc sản thời tiết game: Trời mưa Sài Gòn = 100% ƯỚT NÓN BẢO HIỂM vì không có mái che!",
        "• Hàng CÂY CAU VUA cao thẳng tắp dọc mặt Bắc Nhà A + tán cây xanh mát quanh Sảnh B",
        "• Sân tổ chức lễ hội, hội chợ CLB, tiếp sức mùa thi; có lối đi bộ xuyên thẳng lên Sảnh B & Căn tin Nhà C"
    ], title_col="#1E293B", title_sz=11)

    # Card check booth between West spine road and parking yard
    box(s, 134, 520, 145, 92, "#FEF3C7", "#B45309", "TRẠM QUẸT THẺ XE", [
        "• Mái tôn xanh + rủ dây",
        "  leo cúc tần Ấn Độ",
        "• 2–3 làn rào vàng–đen",
        "• Nút kẹt xe giờ cao điểm!"
    ], title_col="#92400E", title_sz=9.5)

    # --- NHÀ A (SOUTH FRONTAGE, 6 FLOORS) ---
    box(s, 175, 682, 650, 232, "#DBEAFE", "#1D4ED8", "TÒA NHÀ A — 6 TẦNG (2.050 m² — MẶT TIỀN TÂN CỔ ĐIỂN, MÁI MANSARD XÁM ĐEN)", [], sw=2.5, title_col="#1E3A8A", title_sz=12.5)

    # North ground-floor canopy & facilities
    box(s, 185, 710, 630, 62, "#FFEDD5", "#C2410C", "TẦNG TRỆT (Mặt Bắc tường màu đất nung + Mái kính khung sắt uốn đen, đi từ Tây → Đông):", [
        "  A002 → 5 bậc granite đen + ram xe lăn → VP Đoàn–Hội (P.001) → NXB ĐHSP (P.007) → TT Tin học Thsp (P.004–005) → Trạm Y tế (P.011) → AGRIBANK → Sân tự học mở & 6 bảng tin"
    ], title_col="#9A3412", title_sz=9.5)

    box(s, 185, 780, 210, 124, "#FFFFFF", "#2563EB", "Cánh Tây Nhà A (L1–L5)", [
        "• Góc Tây ngoài: TT Thể thao",
        "  Giải trí & Sức khỏe + chữ 'A'",
        "• Hành lang MỞ hướng Bắc",
        "• Phòng học KHÔNG điều hòa",
        "  (4 quạt trần, ghế xanh dương)",
        "• L3: GDĐB, GDMN, GDTH",
        "• L4: Tâm lý, Nga, Trung, Pháp"
    ], title_sz=9.5)

    box(s, 405, 780, 195, 124, "#FEF9C3", "#A16207", "SẢNH A (LẦU 1) & LÕI THANG", [
        "• Nền gạch kem + NGÔI SAO",
        "  8 CÁNH khổng lồ chính giữa",
        "• Cột tròn trắng + Ghế đá VNPT",
        "• Cầu thang TRÁI (cửa kính cong)",
        "• 2 THANG MÁY PHẢI (đỏ đô)",
        "• Bảng '36 Ngành đào tạo' hiên trái",
        "• L5: Phòng CNTT & Hội trường A"
    ], title_col="#713F12", title_sz=9.5)

    box(s, 610, 780, 205, 124, "#FFFFFF", "#2563EB", "Cánh Đông Nhà A (Hành chính)", [
        "• L1: TT HTSV (101), TC–HC (104–05)",
        "• L1: PHÒNG ĐÀO TẠO (106–107)",
        "• L1: PHÒNG CTCT&HSSV (108–110)",
        "• L1: HTQT (111), KHCN (112)",
        "• L2: Khảo thí, KH–TC, Thanh tra",
        "• Quầy học phí kiểu ngân hàng",
        "• Góc Đông ADV: TT Ngoại ngữ CN1"
    ], title_sz=9.5)

    # Front apron & Grand Stairs
    s.append('<rect x="442" y="914" width="120" height="36" fill="#E2E8F0" stroke="#94A3B8"/>')
    for rx in (455, 482, 512, 539):
        s.append(f'<rect x="{rx}" y="914" width="12" height="36" fill="#DC2626" opacity="0.75"/>')
    s.append('<text x="502" y="936" text-anchor="middle" fill="#FFFFFF" font-size="8.5" font-weight="bold">BẬC TAM CẤP 4 DẢI ĐỎ</text>')
    badge(s, 575, 922, "I ❤️ HCMUE + Bonsai", "#BE123C")

    # West Gate 2 Bookshop
    box(s, 26, 868, 122, 84, "#F1F5F9", "#475569", "Cổng 2 / NXB", [
        "• Nhà sách & photo",
        "• Chốt bảo vệ trắng",
        "• Biển THTH mặt phố"
    ], title_sz=9.5)

    # An Duong Vuong Street
    s.append('<rect x="20" y="960" width="1100" height="78" fill="#94A3B8" rx="4"/>')
    s.append('<line x1="20" y1="999" x2="1120" y2="999" stroke="#FFFFFF" stroke-width="2.5" stroke-dasharray="16,12"/>')
    s.append('<text x="570" y="1026" text-anchor="middle" fill="#0F172A" font-size="13" font-weight="bold">ĐƯỜNG AN DƯƠNG VƯƠNG — Đối diện: TRƯỜNG ĐẠI HỌC SÀI GÒN (SGU) &amp; BIDV / Agribank</text>')

    badge(s, 45, 954, "CỔNG SỐ 2 (Xe máy & SV hằng ngày)", "#DC2626")
    badge(s, 415, 954, "CỔNG SỐ 1 (Cổng chính — mở dịp lễ) • Trạm xe buýt", "#B91C1C")
    badge(s, 790, 954, "CN1 TT Ngoại ngữ", "#1D4ED8")

    # Right Side Panel: Tileset & Gameplay Mechanics Guide for Zones 1–2
    box(s, 1140, 78, 440, 960, "#FFFFFF", "#CBD5E1", "HƯỚNG DẪN DỰNG TILEMAP 2D — KHU 1 & 2", [
        "",
        "1. BẢNG MÀU PIXEL ART ĐẶC TRƯNG:",
        "   • Nhà A: Tường trắng kem (#F8FAFC), Trệt đất nung",
        "     (#D97757), Mái mansard xám đen (#334155), Sảnh A",
        "     gạch kem có ngôi sao 8 cánh nâu–đỏ đô",
        "   • Nhà B: Trắng sáng (#FFFFFF), lam nhôm xám, bàn",
        "     tự học đỏ đô (#9F1239), thang máy sọc đỏ đô",
        "   • Nhà C: Vòm kính xanh dương (#38BDF8), gạch hành",
        "     lang hồng đất (#E8B4A0), cửa xếp sắt kem",
        "   • Sân & Bãi xe: Gạch con sâu xám + hàng cau vua",
        "",
        "2. LUỒNG DI CHUYỂN & NÚT THẮT CỔ CHAI:",
        "   • Vào Cổng 2 → thẳng trục Tây (mái xanh) hoặc rẽ",
        "     phải qua Trạm quẹt thẻ 2–3 làn (kẹt giờ cao điểm)",
        "   • Từ Bãi xe xuyên vào Trệt Nhà A, lên Sảnh B, hoặc",
        "     vào thẳng Căn tin Nhà C / cầu thang đá đen Lầu 1",
        "   • Shortcut đắt giá: CẦU VƯỢT B ↔ C (tầng 3–5)",
        "   • Nhà C đánh số phòng chuẩn: LẺ TRÁI / CHẴN PHẢI",
        "",
        "3. DANH SÁCH PROP TƯƠNG TÁC (UNDERTALE STYLE):",
        "   [1] Bảng 36 Ngành đào tạo (hiên trái Sảnh A)",
        "   [2] Quầy học phí kiểu ngân hàng (hàng 'rồng rắn')",
        "   [3] Máy bán nước Pepsi + Tủ AED + Ổ điện & Bình nước",
        "       miễn phí tại Sảnh B",
        "   [4] Biển 'Cấm tập văn nghệ, nằm ngủ' tại B.606",
        "   [5] Cửa kính cuối Lầu 6 Nhà B ngắm tháp Bitexco",
        "   [6] Luật Căn tin: Xe Kebab + tượng đầu bếp → bắt",
        "       mua phiếu ở Siêu thị → quay lại đổi đồ ăn!",
        "   [7] Tủ gửi đồ 12 ngăn ngoài Siêu thị Căn tin",
        "   [8] Kệ giày gỗ nhiều tầng ngoài phòng KOICA (C.603)",
        "   [9] Mèo trường nằm ngủ cạnh bồn gạch sân Nhà B/C",
        "  [10] Debuff mưa Sài Gòn: Bãi xe không mái → ướt nón!",
        "",
        "4. QUY ĐỔI KÍCH THƯỚC SCENE ĐỀ XUẤT:",
        "   • Scene Ngoài trời Khu 1–2 (2m/tile): ~85 × 55 tiles",
        "   • Interior Nhà A / B / C (1m/tile): mỗi tầng dài",
        "     ~60–95 tiles × sâu ~18–32 tiles (cắt 2 phòng/màn)",
    ], title_col="#0F172A", title_sz=13)

    # Bottom footer
    s.append(f'<text x="24" y="{H-18}" fill="#64748B" font-size="10">hcmue-tale Micro Blueprint 1/3 | Xác minh từ qePbhxra820 (2023), baCaKfIenMY (04/2025), 2FzfF2Bevj4 (03/2026), 7MIoOTSc2co (07/2026) &amp; Sổ tay SV K51</text>')
    s.append('</svg>')
    (ROOT / "micro-zone-1-2-abc-canteen.svg").write_text("\n".join(s), encoding="utf-8")


def build_micro_zone34_svg():
    """Micro Blueprint for Zone 3 & 4: Gate 221 NVC, NTĐ TDTT, GĐ D, HCMUS enclave, Nhà G 11-floor cutaway + Trệt/L1."""
    W, H = 1600, 1140
    s = svg_header(
        W, H,
        "SƠ ĐỒ MICRO KHU 3 & 4 — THÁP THƯ VIỆN NHÀ G (11 TẦNG), CÂY BAO BÁP, GĐ D, NHÀ THI ĐẤU & CỔNG 221 NVC",
        "Bao gồm mặt bằng toàn dải giữa (Y=105–160m), khối lõm ĐH KHTN, mặt bằng chi tiết Trệt & Lầu 1 Thư viện và mặt cắt đứng đủ 11 tầng (06–07/2026)"
    )

    # --- TOP HALF: HORIZONTAL PLAN OF ZONES 3 & 4 (Y = 105..160m) ---
    s.append('<rect x="20" y="76" width="1560" height="475" fill="#FEFCE8" stroke="#15803D" stroke-width="2.5" rx="8"/>')
    s.append('<text x="36" y="98" fill="#166534" font-size="12" font-weight="bold">PHẦN A — MẶT BẰNG NGANG KHU 3 &amp; 4 (DỌC TRỤC ĐƯỜNG NHỰA Y = 108m TỪ ĐƯỜNG TÂY SANG CỔNG PHỤ 221 NGUYỄN VĂN CỪ)</text>')

    # West road
    s.append('<rect x="28" y="108" width="70" height="390" fill="#E2E8F0"/>')
    s.append('<rect x="28" y="108" width="16" height="390" fill="#38BDF8" opacity="0.6"/>')
    s.append('<text x="65" y="300" text-anchor="middle" fill="#334155" font-size="10" font-weight="bold" transform="rotate(-90 65 300)">TRỤC ĐƯỜNG TÂY (LÊN TÒA H &amp; SÂN M ↑)</text>')

    # HCMUS Enclave #9 & #10 (Hatched!)
    s.append('<defs><pattern id="hcmusH2" width="8" height="8" patternUnits="userSpaceOnUse" patternTransform="rotate(45)"><rect width="8" height="8" fill="#F3E8FF"/><line x1="0" y1="0" x2="0" y2="8" stroke="#9333EA" stroke-width="2"/></pattern></defs>')
    box(s, 114, 150, 175, 295, "url(#hcmusH2)", "#7E22CE", "⚠️ KHỐI ĐH KHTN (#9)", [
        "• 3 tầng vàng nhạt gạch",
        "  bông gió (OSM ghi nhầm",
        "  Lecture hall 2!)",
        "• KHÔNG thuộc HCMUE",
        "• Ngăn bằng hàng rào lưới",
        "  sắt xám dọc đường Tây"
    ], title_col="#581C87", title_sz=10.5)

    box(s, 300, 150, 180, 200, "url(#hcmusH2)", "#7E22CE", "⚠️ LAB VẬT LÝ KHTN (#10)", [
        "• 2 tầng vàng nhạt",
        "• Biển xanh: KHOA VẬT LÝ",
        "  BỘ MÔN VẬT LÝ HẠT NHÂN",
        "  &amp; VẬT LÝ Y KHOA (ĐH KHTN)",
        "• Giáp sát hông Tây Nam",
        "  Tòa nhà G!"
    ], title_col="#581C87", title_sz=10)

    # Toxic Plant Alley!
    box(s, 300, 360, 180, 85, "#FEF2F2", "#DC2626", "☠ HẺM CÂY CÓ ĐỘC", [
        "• Kệ ươm cây gắn biển tay:",
        "  'Cây thí nghiệm CÓ ĐỘC'",
        "• Lối nắng nhỏ vào sân G"
    ], title_col="#991B1B", title_sz=9.5)

    # Car parking plaza & Baobab
    box(s, 492, 114, 155, 115, "#FEF3C7", "#D97706", "Sân Ô tô Nhà G", [
        "• Xe ô tô đậu sát lề",
        "• Nhìn thẳng Bắc sang",
        "  Tòa H (4T trắng +",
        "  thang sắt đen)"
    ], title_sz=9.5)

    box(s, 492, 238, 155, 195, "#DCFCE7", "#15803D", "🌳 CÂY BAO BÁP (1993)", [
        "• Adansonia digitata L.",
        "• Thầy Nguyễn Quý Tuấn",
        "  (Khoa Sinh) mang hạt từ",
        "  Angola trồng năm 1993",
        "• 1 trong 4 cây ở TP.HCM",
        "• Sát ram dốc Tây Nhà G",
        "• Lore: Ôm cây có bồ!",
        "• Kế bồn nước bê tông cao"
    ], title_col="#14532D", title_sz=9.5)

    # TÒA NHÀ G (Footprint in plan)
    box(s, 658, 130, 188, 315, "#EDE9FE", "#7C3AED", "TÒA NHÀ G — THƯ VIỆN", [
        "• 11 TẦNG (Trệt + L1–10)",
        "• 17,2m × 29,4m (345 m²)",
        "• Mặt Tây: Lam đen +",
        "  hoa gió trắng &amp; cam,",
        "  ram dốc vào Sảnh Trệt",
        "• Mặt Nam: Cửa phụ 4 bậc",
        "• Mặt Đông: Hẻm 1–3m +",
        "  hàng rào tôn xanh giáp",
        "  trực tiếp ĐH KHTN!",
        "",
        "  (Xem chi tiết Trệt, L1",
        "   &amp; mặt cắt 11 tầng ở",
        "   Phần B bên dưới ↓)"
    ], sw=2.8, title_col="#4C1D95", title_sz=11)

    # GIẢNG ĐƯỜNG D
    box(s, 862, 195, 240, 235, "#E0F2FE", "#0284C7", "GIẢNG ĐƯỜNG D (#7)", [
        "• 43m × 12m (499 m²), 3 tầng",
        "• Kiến trúc bê tông lam ngang,",
        "  mái hiên xanh dương tầng trệt",
        "• Lưng phía Bắc giáp sát",
        "  CĂN TIN ĐH KHTN ('ngõ giao",
        "  thương' giữa 2 trường!)",
        "• Phòng học tập trung &amp; máy tính",
        "  (PHÒNG MÁY TÍNH 04)"
    ], title_col="#0C4A6E", title_sz=11)

    # NHÀ THI ĐẤU TDTT
    box(s, 1118, 125, 345, 315, "#D1FAE5", "#059669", "NHÀ THI ĐẤU TDTT &amp; KHOA GDTC (#6)", [
        "• Mái dàn thép tôn xanh đậm + đèn LED cao áp",
        "• Cửa sắt hoa văn khung vàng kem; ảnh Bác Hồ tường cuối",
        "• MẶT SÂN ĐỎ NÂU: 3–4 sân cầu lông/bóng chuyền/pickleball",
        "  + Trụ bóng rổ di động (trái) + Bàn bóng bàn xanh (sau)",
        "  + Bảng viền 'I ♥ HCMUE'",
        "• KHÁN ĐÀI 3 MÀU GHẾ NHỰA: Xanh dương – Đỏ – Vàng",
        "• Tầng 1: Hành lang trên &amp; Văn phòng Khoa GD Thể chất",
        "• Cửa ngoài: Biển 'CẤM ĐỖ XE' (giai thoại mất xe 2015!)",
        "• Ghi chú: SV thường học GDTC thêm tại CV Lê Thị Riêng"
    ], sw=2.5, title_col="#064E3B", title_sz=11)

    # East-West Road Y=108m
    s.append('<rect x="28" y="458" width="1440" height="40" fill="#CBD5E1"/>')
    s.append('<line x1="28" y1="478" x2="1468" y2="478" stroke="#FFFFFF" stroke-width="2" stroke-dasharray="12,10"/>')
    s.append('<text x="740" y="482" text-anchor="middle" fill="#1E293B" font-size="11.5" font-weight="bold">TRỤC ĐƯỜNG NHỰA ĐÔNG–TÂY (Y = 108m) — Phía Nam là Tòa nhà B &amp; Nhà C — Phía Đông mở thẳng ra Cổng 221 Nguyễn Văn Cừ →</text>')

    # Nguyen Van Cu Street & Gate 221
    s.append('<rect x="1480" y="108" width="90" height="432" fill="#94A3B8" rx="4"/>')
    s.append('<text x="1525" y="325" text-anchor="middle" fill="#0F172A" font-size="12" font-weight="bold" transform="rotate(-90 1525 325)">ĐƯỜNG NGUYỄN VĂN CỪ (Circle K • GS25 • Đối diện Bộ Công an)</text>')
    badge(s, 1345, 468, "CỔNG PHỤ 221 NVC (2 trụ đá đèn)", "#DC2626")

    # --- BOTTOM HALF: LIBRARY NHÀ G MICRO INTERIOR (TRỆT + LẦU 1 + 11-FLOOR CUTAWAY) ---
    s.append('<rect x="20" y="568" width="1560" height="538" fill="#FFFFFF" stroke="#7C3AED" stroke-width="2.5" rx="8"/>')
    s.append('<text x="36" y="592" fill="#4C1D95" font-size="13" font-weight="bold">PHẦN B — MẶT BẰNG NỘI THẤT &amp; SƠ ĐỒ CẮT LỚP 11 TẦNG TÒA NHÀ G (THƯ VIỆN — NHÀ LÀM VIỆC GIÁO SƯ, XÁC MINH 06–07/2026)</text>')

    # B1: TRỆT (Ground Floor)
    box(s, 36, 608, 430, 480, "#F5F3FF", "#7C3AED", "MẶT BẰNG TRỆT (SẢNH CHÍNH — Mở cửa tự do)", [], title_col="#4C1D95", title_sz=11.5)
    box(s, 52, 638, 120, 88, "#FFFFFF", "#6D28D9", "Thang mở Trái", ["Lên Lầu 1", "(đối xứng)"], title_sz=9.5)
    box(s, 182, 638, 138, 88, "#E2E8F0", "#334155", "LÕI 2 THANG MÁY", ["• 2 thang inox", "• Đá xám + sọc đỏ", "• Đi thẳng L8–10!"], title_sz=9.5)
    box(s, 330, 638, 120, 88, "#FFFFFF", "#6D28D9", "Thang mở Phải", ["Lên Lầu 1", "(đối xứng)"], title_sz=9.5)
    badge(s, 178, 732, "Cửa hậu → Hàng rào tôn xanh ĐH KHTN", "#047857")

    box(s, 52, 764, 398, 92, "#FEF3C7", "#D97706", "Khu vực kiểm soát giữa sảnh Trệt", [
        "  [Cổng xoay Trái]  ◄──  QUẦY BẢO VỆ / LỄ TÂN  ──►  [Cổng xoay Phải]",
        "• Vạch xếp hàng sàn ('KHU VỰC XẾP HÀNG'), bàn chờ tự học sau sảnh"
    ], title_sz=9.5)

    box(s, 52, 870, 195, 118, "#E0F2FE", "#0284C7", "Khu ngồi chờ &amp; Đọc tự do", [
        "• Bàn gỗ + ghế chờ sát kính",
        "• Ram dốc lối vào từ mặt Tây",
        "  (ngay cạnh Cây Bao Báp)",
        "• Cửa phụ 4 bậc ở mặt Nam"
    ], title_sz=9.5)

    box(s, 258, 870, 192, 118, "#DBEAFE", "#1D4ED8", "TRẠM TRẢ SÁCH 24/7", [
        "• Kiosk tự động xám–xanh",
        "  sát cửa kính mặt trước!",
        "• Màn hình cảm ứng + khe",
        "  bỏ sách trả ngoài giờ",
        "• (Không đặt ngoài trời)"
    ], title_col="#1E3A8A", title_sz=9.5)

    badge(s, 140, 1012, "▲ RAM DỐC CỬA KÍNH ĐÔI MẶT TÂY (Từ Cây Bao Báp vào) ▲", "#7C3AED")
    badge(s, 155, 1042, "★ Cửa kính phụ 4 bậc ở đầu Nam (từ Lab KHTN sang) ★", "#475569")

    # B2: LẦU 1 (Floor 1 — Security Gate & Lockers)
    box(s, 484, 608, 466, 480, "#EFF6FF", "#2563EB", "MẶT BẰNG LẦU 1 (CỔNG TỪ, QUẦY THẺ &amp; 150+ TỦ GỬI ĐỒ)", [], title_col="#1E3A8A", title_sz=11.5)
    box(s, 500, 638, 220, 88, "#E2E8F0", "#334155", "Sảnh 2 Thang máy (Trái/Giữa)", [
        "• Cửa kính trượt mũi tên cam",
        "• 2 thang máy lên Lầu 2–10",
        "• Bảng số '1' xanh dương"
    ], title_sz=9.5)
    box(s, 730, 638, 204, 88, "#FFFFFF", "#475569", "Cầu thang nội bộ (Phải)", [
        "• Cầu thang bộ chính",
        "  nối các tầng L1 → L7",
        "• Hành lang WC &amp; cây nước"
    ], title_sz=9.5)

    box(s, 500, 740, 190, 150, "#FFF7ED", "#EA580C", "Khu Check-in (Bên Trái)", [
        "• Góc chụp ảnh 3D:",
        "  '2026 LIBRARY —",
        "   I ❤️ HCMUE Library'",
        "• Trang trí nón lá &amp; hoa gió",
        "• Tường xanh 'HCMUE LIBRARY'",
        "• Bàn đọc gỗ 4 chỗ"
    ], title_sz=9.5)

    box(s, 702, 740, 232, 150, "#F1F5F9", "#475569", "PHÒNG GỬI ĐỒ VÁCH KÍNH (Phải)", [
        "• 150+ TỦ SẮT XÁM khóa xanh",
        "  (đánh số #77–#150+)",
        "• LUẬT BẮT BUỘC: Phải gửi balo,",
        "  túi xách, túi laptop trước khi",
        "  lên Lầu 2–4!",
        "• Có cây nước uống miễn phí"
    ], title_col="#0F172A", title_sz=9.5)

    box(s, 500, 902, 205, 86, "#FEF9C3", "#CA8A04", "Bàn trưng bày sách mới", [
        "• Triển lãm sách theo chủ đề",
        "• Cửa trượt tự động có biển",
        "  'THƯ VIỆN' &amp; Danh bạ 11 tầng"
    ], title_sz=9.5)
    box(s, 715, 902, 219, 86, "#DBEAFE", "#1D4ED8", "QUẦY HƯỚNG DẪN CHỮ L", [
        "• Quét thẻ SV / CBGV để qua",
        "• Hướng dẫn tìm sách &amp; đăng ký",
        "  phòng học nhóm Lầu 6"
    ], title_sz=9.5)

    badge(s, 570, 1005, "⚡ CỔNG TỪ AN NINH (2 Tấm kính xanh dương — báo động nếu mang balo!) ⚡", "#DC2626")
    badge(s, 610, 1038, "▲ Lối từ 2 cầu thang mở Trệt đi lên Lầu 1 ▲", "#2563EB")

    # B3: 11-FLOOR VERTICAL CUTAWAY STACK
    box(s, 968, 608, 596, 480, "#F8FAFC", "#0F172A", "MẶT CẮT ĐỨNG 11 TẦNG — THÁP THƯ VIỆN NHÀ G (ĐÃ XÁC MINH 06/2026)", [], title_col="#0F172A", title_sz=11.5)
    floors_stack = [
        ("LẦU 9–10", "Không gian làm việc Giáo sư (Đi thẳng bằng 2 thang máy sau)", "#F1F5F9", "#475569"),
        ("LẦU 8",    "HỘI TRƯỜNG LỚN (Tổ chức lễ, hội thảo — đi thẳng từ Trệt)", "#FEF3C7", "#B45309"),
        ("LẦU 7",    "VĂN PHÒNG THƯ VIỆN (Chỉ nhân viên — Ban Giám đốc, nghiệp vụ/CNTT)", "#FEE2E2", "#B91C1C"),
        ("LẦU 6",    "KHU HỌC NHÓM: ~7–8 phòng kính (6.5, 6.6, 6.7...), bàn 8–10 ghế (≥5 người)", "#E0F2FE", "#0284C7"),
        ("LẦU 5",    "TỰ HỌC MỞ (bàn gỗ bán nguyệt, ổ cắm sàn) — Bảng ghi 'Văn hóa các nước' (chờ dựng!)", "#ECFDF5", "#059669"),
        ("LẦU 4",    "Sách Ngoại văn, Luận văn/Luận án bìa cứng (đọc tại chỗ), Tạp chí gỗ nghiêng", "#EDE9FE", "#7C3AED"),
        ("LẦU 3",    "Sách Tiếng Việt (ĐỌC &amp; MƯỢN VỀ) + MÁY MƯỢN TRẢ TỰ ĐỘNG 'SELF CHECK' RFID", "#DBEAFE", "#2563EB"),
        ("LẦU 2",    "Sách Tiếng Việt (chỉ đọc tại chỗ, max 2 cuốn) + Dãy PC tra cứu OPAC + Quầy bar cửa sổ", "#DBEAFE", "#1D4ED8"),
        ("LẦU 1",    "Cổng từ kính xanh + Quầy quét thẻ SV + 150+ Tủ khóa xám + Góc 'I ❤️ HCMUE Library'", "#FFEDD5", "#C2410C"),
        ("TRỆT",     "Sảnh chính mở + Trạm trả sách 24/7 + 2 Cổng xoay + 2 Thang máy sau + Cây Bao Báp ngoài cửa", "#F3E8FF", "#6D28D9"),
    ]
    fy = 636
    for fl_code, fl_desc, fl_bg, fl_st in floors_stack:
        s.append(f'<rect x="982" y="{fy}" width="568" height="39" fill="{fl_bg}" stroke="{fl_st}" stroke-width="1.5" rx="4"/>')
        s.append(f'<rect x="982" y="{fy}" width="84" height="39" fill="{fl_st}" rx="4"/>')
        s.append(f'<text x="1024" y="{fy+24}" text-anchor="middle" fill="#FFFFFF" font-size="10.5" font-weight="bold">{fl_code}</text>')
        s.append(f'<text x="1076" y="{fy+24}" fill="#0F172A" font-size="9.5" font-weight="bold">{fl_desc}</text>')
        fy += 44

    s.append(f'<text x="24" y="{H-14}" fill="#64748B" font-size="10">hcmue-tale Micro Blueprint 2/3 | Xác minh từ 7MIoOTSc2co (07/2026), I8OjBK4cL14 (06/2026), baCaKfIenMY (04/2025) &amp; 2FzfF2Bevj4 (03/2026)</text>')
    s.append('</svg>')
    (ROOT / "micro-zone-3-4-library-g-gym.svg").write_text("\n".join(s), encoding="utf-8")


def build_micro_zone56_svg():
    """Micro Blueprint for Zone 5 & 6: Tòa H, Sân M Blue Court, Dãy K, French Colonial Wing, Dãy J 5F, Dãy I 3F & THTH Courtyard."""
    W, H = 1600, 1140
    s = svg_header(
        W, H,
        "SƠ ĐỒ MICRO KHU 5 & 6 — TÒA H, SÂN M XANH DƯƠNG, DÃY K, DÃY CỔ PHÁP 3T, DÃY J 5T & DÃY I 3T (THTH)",
        "Cán chữ L cực Bắc (Y=160–275m) — Đối chiếu chính xác từ 3 video chính thức THTH + Vlog 2025–07/2026: 3 phong cách kiến trúc trong 1 màn hình!"
    )

    # Campus North Ground
    s.append('<rect x="130" y="106" width="930" height="970" fill="#FEFCE8" stroke="#15803D" stroke-width="2.5" rx="8"/>')

    # Neighbors surrounding the L-handle
    s.append('<rect x="130" y="72" width="930" height="30" fill="#E2E8F0" stroke="#94A3B8" stroke-dasharray="4,2" rx="4"/>')
    s.append('<text x="595" y="91" text-anchor="middle" fill="#475569" font-size="11" font-weight="bold">BẮC: TRƯỜNG THPT CHUYÊN LÊ HỒNG PHONG &amp; HẺM 320 TRẦN BÌNH TRỌNG</text>')

    s.append('<rect x="20" y="106" width="102" height="970" fill="#CFFAFE" stroke="#0891B2" stroke-dasharray="4,2" rx="6"/>')
    s.append('<text x="71" y="590" text-anchor="middle" fill="#0E7490" font-size="11.5" font-weight="bold" transform="rotate(-90 71 590)">TÂY: HỒ BƠI LAM SƠN • NHÀ THI ĐẤU &amp; SÂN BÓNG LAM SƠN</text>')

    s.append('<rect x="1068" y="106" width="72" height="970" fill="#F3E8FF" stroke="#9333EA" stroke-dasharray="4,2" rx="6"/>')
    s.append('<text x="1104" y="590" text-anchor="middle" fill="#6B21A8" font-size="11" font-weight="bold" transform="rotate(-90 1104 590)">ĐÔNG: ĐH KHOA HỌC TỰ NHIÊN (BLOCK F &amp; KHU D)</text>')

    # --- ZONE 6 (FAR NORTH): DÃY I (3T) + DÃY J (5T) + SÂN CỜ THTH + DÃY CỔ PHÁP (3T) ---
    # Dãy I (North)
    box(s, 325, 118, 720, 108, "#FEF9C3", "#CA8A04", "DÃY I — KHU I (3 TẦNG HIỆN ĐẠI HÓA: Trệt + Lầu 1–2 | Xác minh biển 'I.101')", [
        "• Tường khung kem/vàng nhạt, hành lang phẳng lan can ống thép đan chữ X, cửa nhôm kính nâu xám",
        "• Hàng bồn hoa gạch đỏ trồng cây bụi + ghế băng gỗ khung sắt đen + bảng tin kính khung đỏ ở Trệt",
        "• ĐỘC ĐÁO: 1 BẢNG RỔ BÓNG RỔ bắt thẳng lên mép ban công Lầu 1 hướng xuống Sân cờ!",
        "• Gồm phòng học I.101, I.102... và các lớp 10.2, 11.4, 11.5, 11.9, 12.1, 12.4"
    ], sw=2.5, title_col="#854D0E", title_sz=11)

    # THTH Small NW Corner Canteen
    box(s, 275, 185, 125, 76, "#FFEDD5", "#EA580C", "☕ CĂN TIN THTH", [
        "• Nhà phụ mái ngói",
        "• Dù đỏ NESCAFÉ",
        "• Ghế nhựa xanh"
    ], title_col="#9A3412", title_sz=9.5)

    # Dãy J (West, 5 FLOORS!)
    box(s, 144, 150, 126, 355, "#E2E8F0", "#1E293B", "DÃY J (5T!)", [
        "• Trệt + L1–4",
        "• Lõi thang bộ",
        "  nhô giữa gắn",
        "  chữ 'J' lớn",
        "• Cửa sổ mắt",
        "  mèo Lầu 4",
        "• 5 bậc tam cấp",
        "• BẢNG LED ĐỎ",
        "  chạy chữ tên",
        "  trường!",
        "• 🥁 TRỐNG",
        "  TRƯỜNG ĐỎ",
        "  ngay sảnh!",
        "• VP THTH, BGH,",
        "  P.Truyền thống,",
        "  P.Giáo viên",
        "  (có guitar!)",
        "• Lab Vật lý &amp;",
        "  Phòng Tin học"
    ], sw=2.5, title_col="#0F172A", title_sz=10.5)

    # Sân cờ THTH (48m x 13m)
    box(s, 282, 268, 763, 120, "#FFFBEB", "#D97706", "SÂN CỜ NỘI KHU TRƯỜNG TRUNG HỌC THỰC HÀNH (48m × 13m — Kiêm sân bóng rổ 2 bảng rổ đối diện!)", [
        "• Mặt bê tông xám kẻ vạch bóng rổ trắng | CỘT CỜ inox bệ bậc trắng ở giữa sân",
        "• Bắc: Bảng rổ gắn tường Lầu 1 Dãy I  ◄═══►  Nam: Trụ bóng rổ di động có đối trọng sắt bên Dãy cổ Pháp",
        "• Phía Đông mở trống (dựng sân khấu lễ, đuốc Hội thao Truyền thống; nhìn thẳng sang tòa 5 tầng vàng ĐH KHTN bên kia rào)"
    ], title_col="#92400E", title_sz=10.5)
    badge(s, 585, 258, "🏀 Bảng rổ gắn Lầu 1 Dãy I ↓", "#1D4ED8")
    badge(s, 585, 376, "🏀 Trụ rổ di động ↑", "#1D4ED8")
    badge(s, 455, 340, "🇻🇳 Cột cờ", "#DC2626")

    # Narrow SW covered passage between J and French Colonial wing
    s.append('<rect x="272" y="395" width="38" height="106" fill="#BAE6FD" stroke="#0284C7" stroke-width="1.5" stroke-dasharray="3,2"/>')
    s.append('<text x="291" y="448" text-anchor="middle" fill="#0369A1" font-size="8.5" font-weight="bold" transform="rotate(-90 291 448)">Hẻm mái che 1.5–2m</text>')

    # Dãy cổ Pháp 3 tầng mái ngói đỏ (Middle Bar #14!)
    box(s, 316, 398, 728, 108, "#FEE2E2", "#B91C1C", "DÃY CỔ PHÁP MÁI NGÓI ĐỎ — 3 TẦNG VÀNG NGHỆ (#14 — Biểu tượng Trường THPT Thực hành)", [
        "• MẶT BẮC (Sân cờ): Mái hiên ngói đỏ 3 tầng chống kèo sắt chéo, cửa lá sách gỗ xanh rêu, tủ kính 'BẢNG DANH DỰ' &amp; hàng ghế đá trắng",
        "• MẶT NAM (Sân M): Chữ nổi lớn 'TRƯỜNG THPT THỰC HÀNH', sảnh vòm đón cong mái đỏ ở giữa + CÂY CỔ THỤ XÒE TÁN KHỔNG LỒ ngay trước cửa!",
        "• Tương phản kiến trúc đắt giá: Cổ điển Pháp (Nam) vs. 5 tầng hiện đại (Tây) vs. 3 tầng cải tạo (Bắc) trong cùng 1 màn hình!"
    ], sw=2.5, title_col="#7F1D1D", title_sz=11)

    # --- ZONE 5 (SÂN M + CỤM H–K) ---
    # West Wing along Lam Son Pool
    box(s, 144, 520, 126, 375, "#F1F5F9", "#D97706", "CÁNH TÂY (#12)", [
        "• Dài 49m × 10m",
        "• 2–3 tầng trắng",
        "• Giáp tường Hồ",
        "  bơi &amp; NTĐ",
        "  Lam Sơn",
        "• Đặt trụ bóng",
        "  rổ phía Tây",
        "• Lối đường Tây",
        "  chạy dọc mép",
        "• Nghe tiếng",
        "  còi/bơi bên",
        "  kia rào!"
    ], title_col="#92400E", title_sz=10)

    # SÂN M — BRIGHT BLUE MULTI-SPORT COURT (2025-2026!)
    s.append('<rect x="284" y="520" width="540" height="352" fill="#38BDF8" stroke="#0369A1" stroke-width="2.5" rx="6" opacity="0.88"/>')
    # Court markings inside Sân M
    s.append('<rect x="314" y="565" width="480" height="260" fill="none" stroke="#FFFFFF" stroke-width="2.5"/>')
    s.append('<line x1="554" y1="565" x2="554" y2="825" stroke="#FFFFFF" stroke-width="2"/>')
    s.append('<circle cx="554" cy="695" r="42" fill="none" stroke="#FFFFFF" stroke-width="2"/>')
    s.append('<rect x="314" y="645" width="75" height="100" fill="none" stroke="#FFFFFF" stroke-width="2"/>')
    s.append('<rect x="719" y="645" width="75" height="100" fill="none" stroke="#FFFFFF" stroke-width="2"/>')
    s.append('<text x="554" y="550" text-anchor="middle" fill="#FFFFFF" font-size="14" font-weight="bold">SÂN M — SÂN THỂ THAO ĐA NĂNG SƠN XANH DƯƠNG (2025–2026)</text>')
    s.append('<text x="554" y="700" text-anchor="middle" fill="#0C4A6E" font-size="11.5" font-weight="bold">BÓNG RỔ • CẦU LÔNG • BÓNG CHUYỀN • PICKLEBALL • FLASHMOB</text>')
    badge(s, 452, 514, "🌳 Cây cổ thụ khổng lồ trước sảnh đỏ", "#15803D")

    # Blue corrugated prefab booth on East edge of Sân M
    s.append('<rect x="832" y="595" width="38" height="205" fill="#1D4ED8" stroke="#FFFFFF" stroke-width="2" rx="3"/>')
    s.append('<text x="851" y="698" text-anchor="middle" fill="#FFFFFF" font-size="8.5" font-weight="bold" transform="rotate(-90 851 698)">Nhà tôn xanh lắp ghép (2025–26)</text>')

    # Grassy strip with stepping stones between Sân M and Tòa H
    s.append('<rect x="284" y="876" width="540" height="22" fill="#86EFAC" stroke="#15803D" stroke-width="1"/>')
    s.append('<text x="554" y="891" text-anchor="middle" fill="#14532D" font-size="9" font-weight="bold">Dải cỏ xanh + đá bước dạo (~3m) ngăn Sân M với mặt Bắc Tòa H</text>')

    # East Wing (Dãy K, 4-5 floors)
    box(s, 882, 520, 162, 375, "#FEF3C7", "#D97706", "DÃY K (#13 — 4–5T)", [
        "• 4–5 tầng tường",
        "  trắng hiện đại,",
        "  lan can sắt đen",
        "• Phòng thí nghiệm",
        "  &amp; phòng học (sơ",
        "  đồ THTH 2025–26)",
        "• Có cầu thang góc",
        "  mở nhìn ra Sân M",
        "• Lưng sát Block F",
        "  ĐH KHTN"
    ], title_col="#78350F", title_sz=10.5)

    # South Transverse Wing: TÒA H (4T + Black Fire Escape!)
    box(s, 230, 906, 760, 154, "#FEF3C7", "#B45309", "TÒA H (#11 — 4 TẦNG TRẮNG, MẶT NAM CÓ VÒM VÀNG + CHÒI BẢO VỆ XANH + THANG THOÁT HIỂM SẮT ĐEN)", [
        "• Đầu Tây chắn trục đường nội bộ: Chữ 'H' vàng lớn + biển xanh 'TRUNG TÂM TIN HỌC ĐHSP TP.HCM — PHÒNG HỌC / PHÒNG MÁY TÍNH'",
        "• Tầng 1: TỔ GIÁO DỤC NỮ CÔNG (P.103, P.104, P.105 — nấu tiệc, làm bánh Âu, hoa giấy nhún, trang điểm, cắt may!) + Phòng máy tính 04",
        "• Mặt Bắc nhìn thẳng ra Sân M sơn xanh dương; mặt Nam nhìn xuống sân đậu ô tô của Tòa nhà G (Thư viện 11 tầng)",
        "• Góc Tây Nam (gần đường Tây): Vùng vang âm thanh nhạc Aerobic remix phát suốt từ sáng tới tối!"
    ], sw=2.5, title_col="#78350F", title_sz=10.5)
    badge(s, 146, 945, "Chữ 'H' vàng", "#CA8A04")
    badge(s, 910, 985, "Thang sắt đen", "#1E293B")
    badge(s, 725, 1034, "Chòi bảo vệ xanh", "#0284C7")
    badge(s, 450, 1068, "↓ Sân đậu ô tô Nhà G (Thư viện 11 tầng) & Cây Bao Báp ↓", "#7C3AED")

    # Right Side Panel: Micro Props & Clubs for Zones 5–6
    box(s, 1158, 106, 422, 970, "#FFFFFF", "#CBD5E1", "HƯỚNG DẪN DỰNG TILEMAP 2D — KHU 5 & 6", [
        "",
        "1. ĐIỂM ĐẶT SẮC CỦA KHU BẮC (WORLD-BUILDING):",
        "   • Cảm giác như bước sang 'thế giới thứ 2' ẩn sâu",
        "     trong cán chữ L phía sau trường Đại học!",
        "   • Tương phản 3 thời đại kiến trúc quanh Sân cờ:",
        "     (a) Dãy cổ Pháp 3T vàng nghệ + ngói đỏ (#14)",
        "     (b) Dãy J 5T hiện đại + lam nhôm + LED đỏ (#15)",
        "     (c) Dãy I 3T cải tạo kem/vàng + lan can X (#16)",
        "",
        "2. BẢNG MÀU PIXEL ART KHU 5–6:",
        "   • Sân M: Mặt sơn xanh dương tươi (#38BDF8), vạch",
        "     trắng, nhà tôn xanh đậm (#1D4ED8), dải cỏ xanh",
        "   • Dãy cổ Pháp: Vàng nghệ (#EAB308), mái ngói đỏ",
        "     đậm (#991B1B), cửa lá sách xanh rêu (#3F6212)",
        "   • Dãy J: Bê tông trắng xám (#E2E8F0), tường trong",
        "     vàng nghệ, chữ 'J' đen, LED chạy chữ đỏ (#EF4444)",
        "   • Tòa H: Trắng sáng, mái tôn xanh dương đầu Tây,",
        "     cầu thang thoát hiểm sắt đen góc Đông",
        "",
        "3. PROP TƯƠNG TÁC & EASTER EGGS (ĐÃ XÁC MINH):",
        "   [1] Tổ GD Nữ công (H.103–105): Mini-game làm bánh",
        "       Âu / nấu tiệc / làm hoa giấy cực độc lạ!",
        "   [2] Trống trường gỗ đỏ ngay sảnh Dãy J (tương tác",
        "       đánh trống chuyển tiết / đổi thời gian ngày!)",
        "   [3] Bảng LED đỏ Dãy J hiển thị đồng hồ/sự kiện",
        "   [4] Tủ kính 'BẢNG DANH DỰ' & ghế đá trắng dưới",
        "       hiên ngói đỏ (đọc lore/bảng xếp hạng)",
        "   [5] Phòng Giáo viên Dãy J có ĐÀN GUITAR ACOUSTIC",
        "       dựng góc phòng dưới câu châm ngôn trường",
        "   [6] Phòng Lab Vật lý có CỘT ĐIỆN THẢ TỪ TRẦN",
        "   [7] Căn tin nhỏ góc Tây Bắc (dù đỏ NESCAFÉ) — trạm",
        "       hồi máu bí mật cuối map cực Bắc!",
        "   [8] Hẻm mái che 1,5m góc Tây Nam Dãy J nối Sân M",
        "   [9] Âm thanh nền đặc trưng: Nhạc Aerobic remix",
        "       suốt ngày ở góc Tây + tiếng còi Hồ bơi Lam Sơn",
        "",
        "4. CÁC CLB HỌC SINH THTH (LÀM NPC/SIDE-QUEST):",
        "   • CLB Cỏ Ba Lá (tình nguyện, Halloween, Giờ Trái Đất)",
        "   • CLB Chuồn Chuồn Tre / CCT (Lễ hội Mì gói lớp 12!)",
        "   • CLB Văn nghệ Xung kích (Acoustic Night)",
        "   • CLB STEM (chế tạo máy bắn bóng ngoài sân)",
        "   • CLB Bóng rổ (tập luyện ở cả Sân M & Sân cờ)",
        "   • CLB Báo chí Truyền thông (nhiếp ảnh gia trường)",
    ], title_col="#0F172A", title_sz=13)

    s.append(f'<text x="24" y="{H-14}" fill="#64748B" font-size="10">hcmue-tale Micro Blueprint 3/3 | Xác minh từ T3AXSK4ngrs, tCbj6-Al1hM, tAuQ2RYaYK8, baCaKfIenMY (04/2025), 2FzfF2Bevj4 (03/2026) &amp; 7MIoOTSc2co (07/2026)</text>')
    s.append('</svg>')
    (ROOT / "micro-zone-5-6-north-thth.svg").write_text("\n".join(s), encoding="utf-8")


if __name__ == "__main__":
    build_master_svg()
    build_micro_zone12_svg()
    build_micro_zone34_svg()
    build_micro_zone56_svg()
    for p in [
        ROOT / "campus-macro-map.svg",
        ROOT / "micro-zone-1-2-abc-canteen.svg",
        ROOT / "micro-zone-3-4-library-g-gym.svg",
        ROOT / "micro-zone-5-6-north-thth.svg",
        ROOT / "campus-micro-data.json",
    ]:
        print(f"OK: {p.name:38s} ({p.stat().st_size:,} bytes)")
