# HCMUE Tales — Thiết Kế Khuôn Viên & World-Building (280 An Dương Vương)

Kho lưu trữ nghiên cứu không gian, sơ đồ kiến trúc chuẩn tỉ lệ mét (Macro + Micro) và dữ liệu nền phục vụ dự án game **2D Top-down / Tilemap** lấy bối cảnh **Trường Đại học Sư phạm TP. Hồ Chí Minh (HCMUE) – Cơ sở chính 280 An Dương Vương, Quận 5**.

## Cấu trúc tài liệu chính

### 1. Bộ Bản Vẽ Sơ Đồ (SVG Vector — Mở trực tiếp trên trình duyệt hoặc Illustrator/Inkscape)
- **[research/campus-macro-map.svg](research/campus-macro-map.svg)** — Bản đồ tổng thể toàn khuôn viên (`3,06 ha`, xoay `22,3°` theo mặt tiền An Dương Vương) chuẩn tỉ lệ mét, vẽ đủ **16 khối công trình**, tứ cận xung quanh, 2 khối ĐH KHTN xen ranh, 3 cổng và các landmark đặc trưng.
- **[research/micro-zone-1-2-abc-canteen.svg](research/micro-zone-1-2-abc-canteen.svg)** — Sơ đồ Micro **Khu 1 & 2**: Cổng 1 & 2 (280 ADV), Trạm quẹt thẻ xe, Bãi xe trung tâm không mái che, Nhà A (6T), Sảnh B & Nhà B (7T, hành lang kép, Cầu vượt B↔C), Nhà C (10T + Vòm kính bán nguyệt) & **Căn tin Sư phạm** 4 khu.
- **[research/micro-zone-3-4-library-g-gym.svg](research/micro-zone-3-4-library-g-gym.svg)** — Sơ đồ Micro **Khu 3 & 4**: Cổng phụ 221 Nguyễn Văn Cừ, Nhà thi đấu TDTT (sàn đỏ nâu + khán đài 3 màu), Giảng đường D, khối ĐH KHTN xen ranh + Hẻm *Cây thí nghiệm CÓ ĐỘC*, **Cây Bao Báp (1993)**, mặt bằng Trệt/Lầu 1 và mặt cắt đứng đủ **11 tầng Tháp Thư viện Nhà G**.
- **[research/micro-zone-5-6-north-thth.svg](research/micro-zone-5-6-north-thth.svg)** — Sơ đồ Micro **Khu 5 & 6**: Tòa H (4T + thang sắt đen), **Sân M sơn xanh dương**, Dãy K (4–5T), **Dãy cổ Pháp mái ngói đỏ 3T**, Hẻm mái che 1,5m, Sân cờ THTH (2 bảng rổ đối diện), **Dãy J 5T** (LED đỏ + trống trường), **Dãy I 3T** (`I.101`) & Căn tin góc Tây Bắc (dù NESCAFÉ).

### 2. Dữ Liệu Có Cấu Trúc & Hồ Sơ Thiết Kế Game
- **[research/campus-micro-data.json](research/campus-micro-data.json)** — Single Source of Truth dạng JSON cho game engine: tọa độ đa giác chuẩn mét 16 khối nhà, cấu trúc tầng, lõi thang/WC, chiều đánh số phòng, bảng màu pixel-art (`palette`), đồ thị 22 tuyến chuyển cảnh (`transitions`), nhịp sống theo khung giờ (`timeOfDayRhythm`), âm thanh nền (`soundscapes`), 12 prop/ngóc ngách và mục lục 10 video tham chiếu.
- **[research/hcmue-280adv-micro-blueprint.md](research/hcmue-280adv-micro-blueprint.md)** — Hồ sơ thiết kế Micro chi tiết toàn khuôn viên & 9 hiệu chỉnh lớn so với bản đồ mạng.
- **[research/hcmue-world-bible-and-routing.md](research/hcmue-world-bible-and-routing.md)** — Danh bạ đầy đủ 23 Khoa/Tổ + 21 Phòng/Trung tâm + 36 Ngành (Sổ tay SV K51 2025–2026), ma trận tuyến đường/lối tắt, nhịp sống ngày–đêm, soundscape và bảng 10 link video YouTube tham chiếu.
- **[research/hcmue-280adv-macro-report.md](research/hcmue-280adv-macro-report.md)** — Báo cáo nền giai đoạn 1 (Macro).

### 3. Script Sinh Bản Vẽ & Dữ Liệu Gốc
- **[research/scripts/build_micro_assets.py](research/scripts/build_micro_assets.py)** — Chạy `python3 research/scripts/build_micro_assets.py` để tái tạo toàn bộ 4 file SVG và `campus-micro-data.json` từ `research/raw/osm_hcmue.json`.
- `research/raw/videos/` — Các file `.mp4` tham chiếu được giữ cục bộ (bị ignore trong `.gitignore` để không làm nặng repo); xem danh sách 10 link YouTube trong [research/hcmue-world-bible-and-routing.md](research/hcmue-world-bible-and-routing.md#4-danh-mục-10-video-tham-chiếu-trực-quan-cho-pixel-art--tileset) nếu cần tải lại trên máy khác.
