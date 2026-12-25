# HCMUE Tales — Game Indie 2.5D-in-3D (Godot 4.7.2 • *Sea of Stars* Pipeline × *Deltarune* Gameplay • i18n)

Dự án game RPG 2.5D-in-3D lấy bối cảnh chuẩn tỉ lệ thật tại **Trường Đại học Sư phạm TP. Hồ Chí Minh (HCMUE) – Cơ sở chính 280 An Dương Vương, Quận 5**.

## Chạy nhanh Milestone 1 (Godot 4.7.2 Vulkan Forward+)

```bash
# Chạy trực tiếp bản playable Khu 1 & 2 (280 ADV, Nhà A, Bãi xe, Sảnh B, Căn tin Nhà C)
godot --path game

# Mở trực tiếp Phòng Duyệt Pixel Art & Shader 2.5D-in-3D (AssetShowcase3D)
godot --path game res://scenes/tools/AssetShowcase3D.tscn

# Tái tạo & kiểm định 0-mixel toàn bộ bộ Font Việt 1:1 + 99 Pixel Art & Normal Map PNG
python3 tools/pixel_pipeline/build_bitmap_font.py
python3 tools/pixel_pipeline/craft_m1_assets.py
python3 tools/pixel_pipeline/audit_assets.py
```

**Điều khiển PC (chuẩn Deltarune):**
- `WASD / Mũi tên`: Di chuyển | `Shift / X`: Chạy nhanh (`RUN`) | `Z / Enter`: Tương tác / Tiếp tục thoại
- `C / Esc`: Mở Menu Hồ sơ Tân sinh viên (Đổi ngôn ngữ `VI ↔ EN`, Lưu nhanh, mở Showcase)
- `L`: Đổi nóng ngôn ngữ **Tiếng Việt ↔ English** | `[` / `]`: Tua **chu kỳ nắng Sài Gòn 24 giờ**
- `F2`: Chuyển qua lại giữa **Khuôn viên HCMUE** và **`AssetShowcase3D`** (trong Showcase: `1–4` soi Final/Albedo/Normal/Emissive, `5` Zoom cận `×2`, `Space` xoay mặt trời tự động, rê chuột điều khiển đèn đuốc 3D!)

## Tài liệu thiết kế & Kiến trúc
- **[docs/GDD.md](docs/GDD.md)** — Bản Đặc Tả Thiết Kế Trò Chơi (v2.0 — Godot 4.7.2, Light World 6 khu ↔ Dark World Lầu 5 Nhà G, Party 3 người, 4 Soul Modes Sư phạm, i18n `.po`).
- **[docs/RENDERING_PIPELINE.md](docs/RENDERING_PIPELINE.md)** — Đặc tả kỹ thuật Custom 2.5D-in-3D Rendering Pipeline (`640×360` Orthographic `√2`, Texel Snapping + Sub-Pixel Blit, Albedo/Normal/ORM/Emissive, Puddle Reflection, 24h Sun Cycle).

## Cấu trúc tài liệu nghiên cứu khuôn viên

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
