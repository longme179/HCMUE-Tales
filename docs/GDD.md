# HCMUE Tales — Bản Đặc Tả Thiết Kế Trò Chơi (Game Design Document v2.0)

> **Tình trạng:** Đã chốt toàn bộ kiến trúc thương mại (Desktop / Steam) qua phiên `/grill-me` (v2.0 — chuyển hướng sang **Godot 4.7.2 + Custom 2.5D-in-3D Rendering Pipeline chuẩn *Sea of Stars***).
> **Tài liệu kỹ thuật kèm theo:** [docs/RENDERING_PIPELINE.md](RENDERING_PIPELINE.md) (đặc tả chi tiết từng shader & render pass).
> **Nền tảng tư liệu bản đồ:** Dựng trực tiếp từ bộ hồ sơ chuẩn tỉ lệ mét [research/campus-micro-data.json](../research/campus-micro-data.json), 4 bản vẽ SVG Micro và [research/hcmue-world-bible-and-routing.md](../research/hcmue-world-bible-and-routing.md).

---

## 1. Tầm Nhìn & Trụ Cột Thiết Kế (Core Pillars)

1. **Tựa game Indie Desktop / Steam hoàn chỉnh (Solo Dev + AI):**
   - Phát triển trên **`Godot 4.7.2` (Vulkan Forward+, GDScript + GLSL)** — 100% mã nguồn mở, file scene/shader dạng text sạch sẽ, xuất native đa nền tảng (Windows, Linux, macOS / Steam) với hiệu năng cao.
2. **Đồ họa Pixel Art thủ công + Custom 2.5D-in-3D Pipeline chuẩn *Sea of Stars* (0% Mixel):**
   - Khóa cứng lưới pixel gốc **`640 × 360` (16:9, nhân nguyên `×3 = 1080p`, `×6 = 4K`)** — đúng độ phân giải gốc của *Sea of Stars*!
   - Không gian **3D thật chiếu qua Camera Orthographic bù tỉ lệ `√2`** với kỹ thuật **Texel Snapping + Sub-Pixel Camera Smoothing**: vừa **0% mixel / không rung hạt**, vừa cuộn camera mượt `60–120fps`.
   - Ánh sáng **Hybrid HD-Pixel kiểu *Sea of Stars***: mỗi asset pixel art vẽ thủ công gồm bộ 4 kênh vật liệu (`Albedo + Normal + Roughness/Wetness + Emissive`), phản ứng theo **chu kỳ mặt trời 24h đổ bóng 3D thật**, đèn điểm động (rim light ấm + bóng đổ xanh tím lạnh), phản chiếu vũng mưa/sàn gạch bóng, tia nắng (god-rays) qua tán cây và bloom dịu.
   - Tuyệt đối **không dùng AI image generator** gây mờ/mixel. Mọi asset xuất `.png` chuẩn lưới (mở chỉnh trực tiếp bằng `LibreSprite` / Aseprite), kiểm định tự động 0-mixel và duyệt trực tiếp qua scene **`AssetShowcase3D.tscn`** (có thanh kéo giờ mặt trời 24h & đèn di chuột).
3. **Lối chơi *Deltarune* + Bản sắc Sư Phạm:**
   - **Light World** (khuôn viên HCMUE 280 An Dương Vương chân thực, ấm áp, đi thông suốt cả 6 phân khu) ↔ **Dark World** (các *Dark Fountain / Vết nứt Học thuật* ẩn trong công trình biểu tượng của trường).
   - **Chuyển cảnh Battle liền mạch trên nền 2.5D-in-3D có ánh sáng động** (như *Sea of Stars*), nổi phía trên là **Battle Box `60fps` sắc nét kiểu *Deltarune*** với đủ 5 lệnh `FIGHT / ACT / ITEM / SPARE (Recruit) / DEFEND`, thanh `TP` + `Graze`, **4 Soul Modes theo khối ngành** và chỉ số **Thấu hiểu / Điểm Rèn Luyện**.
4. **Kiến trúc Đa Ngôn Ngữ (`i18n`) chuẩn thương mại:**
   - Dùng **Gettext `.po` + `TranslationServer`** tích hợp sẵn của Godot 4 (tương thích Poedit/Weblate/Steam).
   - Khởi đầu hoàn thiện **`vi` + `en`** (đổi ngôn ngữ nóng trong game) cùng **Bitmap Pixel Font Latin+Việt 1:1 (0 mixel)**, sẵn sàng cho cộng đồng/tương lai mở rộng thêm **6 ngoại ngữ đào tạo tại HCMUE** (`fr`, `ja`, `ko`, `zh`, `ru`).

---

## 2. Kiến Trúc Kỹ Thuật & Quy Chuẩn Khóa Cứng

| Hạng mục | Quy chuẩn khóa cứng |
|---|---|
| **Engine & Renderer** | **Godot 4.7.2 (Vulkan Forward+)** • **GDScript** + **GLSL (`.gdshader` & Vulkan Compute `CompositorEffect`)** |
| **Virtual Resolution** | **`640 × 360 px`** (`SubViewport` 3D pixel-locked, 16:9; nhân nguyên `×2 = 720p`, `×3 = 1080p`, `×6 = 4K`) |
| **Chống Mixel & Rung hạt** | `TEXTURE_FILTER_NEAREST` bắt buộc, `alpha` cứng trên sprite, Camera 3D Texel Snapping + Sub-Pixel Screen Blit Offset |
| **Kích thước Tile & Sprite** | Tile **`16 × 16 px`** (`1.0m` hoặc `2.0m` 3D unit chuẩn), Nhân vật **`~24 × 38 px`** (chi tiết chuẩn *Sea of Stars*, 4/8 hướng), Chân dung thoại **`64 × 64 px`** |
| **Material Pack mỗi Asset** | `*_albedo.png` (màu vẽ tay), `*_normal.png` (normal map 2D chuẩn hóa), `*_orm.png` (R=Height/AO, G=Roughness, B=Wetness/Specular), `*_emissive.png` (phát sáng) |
| **Kiểm định tự động** | Script Python (`Pillow` + `numpy`) kiểm tra: kích thước lưới, 0% mixel/blur, độ dài vector Normal Map chuẩn, màu đúng Master Palette; kiểm tra shader bằng `glslangValidator` & `godot --headless` |
| **i18n & Bitmap Font** | `TranslationServer` (`.po` files trong `locales/vi.po`, `locales/en.po`) + **Bitmap Pixel Font Việt/Anh `.fnt/.png` 1:1** gắn `RichTextLabel` (hỗ trợ `[shake]`, `[wave]`, đổi màu, tốc độ chữ) |
| **Điều khiển (PC)** | Bàn phím chuẩn Deltarune: `WASD / Mũi tên` (di chuyển), `Z / Enter` (tương tác / xác nhận), `X / Shift` (hủy / `RUN`), `C / Tab / Esc` (Menu) |
| **Âm thanh (Audio)** | Web/Godot AudioStream: **SFX & Character Voice Blips** tích hợp + **BGM Manager mở slot `.ogg / .mp3`** trong `res://assets/audio/bgm/` với crossfade mượt theo khu vực |
| **Lưu tiến độ (Save)** | 3 slot lưu trong `user://saves/slot_*.json` (kèm xuất/nhập file backup) tại các **Save Points** biểu tượng của trường |

---

## 3. Thế Giới Quan, Bản Đồ & Phạm Vi Chương 1

### A. Light World — Khuôn Viên HCMUE 280 An Dương Vương (Đi Thông Suốt 6 Phân Khu 2.5D-in-3D)
Dựng trực tiếp từ tọa độ mét chuẩn trong `research/campus-micro-data.json`:
1. **Khu 1 — Mặt tiền 280 ADV & Tòa nhà A (6T):** Cổng 1 (mở dịp lễ), Cổng 2 (spawn hằng ngày, sát Nhà sách NXB), bậc tam cấp 3D 4 dải gạch đỏ, tiểu cảnh `I ❤️ HCMUE`; **nội thất mở sẵn:** Trệt Nhà A (Đoàn–Hội, NXB, TT Tin học, Trạm Y tế, Agribank) & Sảnh A Lầu 1 (sàn gạch bóng phản chiếu hoa văn ngôi sao 8 cánh, bảng 36 ngành, Phòng Đào tạo & CTCT–HSSV).
2. **Khu 2 — Bãi xe, Sảnh B, Nhà B (7T), Nhà C (10T) & Căn tin Sư phạm:** Trục đường Tây mái tôn xanh, công viên ghế đá VNPT, **Trạm quẹt thẻ mái dây leo** (lá rủ đung đưa gió!), Bãi xe trung tâm không mái che (vũng nước mưa phản chiếu bầu trời!), **nội thất mở sẵn:** Sảnh B tự học nâng nền `+45cm` (bàn đỏ đô, ổ điện, bình nước, tường cây giả, tủ AED, máy Pepsi phát sáng), **Căn tin Sư phạm Trệt Nhà C** 4 khu (luật mua phiếu đổi Kebab/Spaghetti/Chè, tủ 12 ngăn, sân dù đỏ, mèo trường), Cầu vượt 3D `B ↔ C` bắc ngang trên cao & vòm kính bán nguyệt Nhà C phản chiếu ánh nắng.
3. **Khu 3 — Trục Đông, Cổng phụ 221 NVC & Nhà thi đấu TDTT:** Đường nhựa ngang `Y=108m`, biển `CẤM ĐỖ XE` huyền thoại ngoài Nhà thi đấu mái tôn xanh đậm, Cổng phụ 221 NVC (kết nối Circle K / GS25).
4. **Khu 4 — Dải giữa, Khối ĐH KHTN xen ranh & Tháp Thư viện Nhà G (11T):** Giảng đường D giáp *Ngõ giao thương* KHTN, hàng rào lưới sắt ngăn 2 khối vàng nhạt của ĐH KHTN (Lab Vật lý Hạt nhân), **Hẻm kệ `"Cây thí nghiệm CÓ ĐỘC"`**, **Cây Bao Báp (Angola 1993 — tia nắng xuyên tán lá & Save Point!)**, **nội thất mở sẵn:** Trệt Nhà G (Trạm trả sách 24/7 phát sáng, 2 cổng xoay, 2 thang máy sau) & Lầu 1 Thư viện (cổng từ kính xanh phát glow, quầy quét thẻ SV, 150+ tủ sắt xám, góc *I ❤️ HCMUE Library*).
5. **Khu 5 — Tòa H (4T), Sân M Xanh Dương & Dãy K (4–5T):** Chữ `H` vàng (TT Tin học + Tổ GD Nữ công), thang thoát hiểm sắt đen 3D, **Sân M sơn xanh dương (2025–2026)** + nhà tôn xanh, góc vang nhạc Aerobic remix, tường giáp Hồ bơi Lam Sơn.
6. **Khu 6 — Cực Bắc: Trường Trung học Thực hành:** Dãy cổ Pháp 3T mái ngói đỏ (`BẢNG DANH DỰ`, cây cổ thụ khổng lồ đổ bóng khắp sân), hẻm mái che `1,5m`, Sân cờ 2 bảng rổ đối diện, **Dãy J 5T** (bảng LED đỏ phát sáng bloom, **trống trường gỗ đỏ — Save Point**), **Dãy I 3T** (`I.101`) & **Căn tin nhỏ góc Tây Bắc (dù đỏ NESCAFÉ)**.

### B. Dark World Chương 1 — *Lầu 5 Tòa Nhà G: "Vương Quốc Chưa Viết" (The Unwritten Floor)*
- Khởi nguồn từ sự thật 2026: Lầu 5 Nhà G mang biển *"Không gian Văn hóa các nước"* nhưng thực tế đang để trống.
- Khi **Tân sinh viên** cùng **Đồng đội 1** lên Lầu 5 lúc hoàng hôn (ánh nắng vàng rực đổ dài qua hàng lam đen của Nhà G!), khoảng trống tầng 5 mở ra **Dark Fountain** biến hóa thành **Vương Quốc Chưa Viết** — nơi ánh sáng ma thuật, mặt nước phản chiếu bầu trời sách vở, những cuốn giáo trình chưa ai mượn và các nền văn hóa chưa kịp thành hình tạo nên một thế giới kỳ ảo đầy chiều sâu.

---

## 4. Bộ 3 Nhân Vật (Party) & Hệ Thống Chiến Đấu

- **Bộ 3 Nhân vật (không khóa cố định khóa học):**
  1. **Tân sinh viên (Player):** Người chơi đặt tên & chọn nhánh/khoa khởi đầu (ảnh hưởng màu áo đồng phục/huy hiệu Light World & câu thoại riêng). Năng lực `Thấu hiểu` (`ACT`) & điều khiển Soul.
  2. **Đồng đội 1 (Light World → Dark World, kiểu Susie):** Sinh viên năm trên cá tính thẳng thắn, hay trốn tiết ngồi Sảnh B / nghiện Kebab & Spaghetti Căn tin; ban đầu thích `FIGHT`, dần trưởng thành và mở khóa `ACT` phối hợp.
  3. **Đồng đội 2 (Cư dân Dark World Lầu 5 Nhà G, kiểu Ralsei):** *Thủ thư Tập sự / Linh hồn Giáo trình* canh giữ tầng 5 bỏ trống — chuyên phép trị liệu, `SPARE` và giấu bí mật về các Vết nứt Học thuật khắp HCMUE.
- **Chiến đấu trên nền 2.5D-in-3D động + Battle Box `60fps`:**
  - Chuyển trận mượt ngay trên bối cảnh ánh sáng đang đứng (không cắt màn hình đen), đội hình 3 người dàn hàng, ánh sáng phép thuật tương tác trực tiếp lên Normal Map nhân vật & mặt sàn!
  - Đủ 5 lệnh `FIGHT` (căn nhịp timing), `ACT` (đơn & phối hợp), `ITEM` (đồ ăn Căn tin), `SPARE` (`Recruit`), `DEFEND` (`+TP`) + cơ chế **`Graze`** né sát đạn tăng `TP`.
  - **4 Soul Modes theo khối ngành:** **Đỏ** (Tâm — Tự do 8 hướng) • **Xanh dương** (Thể chất/Vật lý — Trọng lực nhảy) • **Xanh lá** (Sư phạm — Khiên 4 hướng che chở) • **Vàng** (Toán–Tin — Bắn tia logic phản biện).
  - **Chỉ số Thấu hiểu / Điểm Rèn Luyện:** Kết nối lựa chọn Light World + Dark World, mở khóa hội thoại & nhánh kết cục.

---

## 5. Danh Mục Audio Slots (Drop-in `.ogg` / `.mp3` trong `res://assets/audio/bgm/`)

- `lw_campus_morning.ogg` — Light World HCMUE sáng/trưa
- `lw_campus_sunset.ogg` — Light World chiều hoàng hôn Sài Gòn
- `lw_canteen_bustle.ogg` — Căn tin Nhà C & Sảnh B
- `lw_library_quiet.ogg` — Thư viện Nhà G
- `lw_thth_nostalgia.ogg` — Khu Bắc THTH & Dãy cổ Pháp
- `dw_unwritten_floor.ogg` — Dark World Chương 1 (Lầu 5 Nhà G)
- `battle_normal.ogg` — Chiến đấu thường
- `battle_boss_ch1.ogg` — Boss cuối Chương 1

---

## 6. Lộ Trình 5 Milestone (Chuẩn *Sea of Stars* trên Godot 4.7.2)

| Milestone | Mục tiêu & Tiêu chí nghiệm thu |
|---|---|
| **M1 — Custom 2.5D-in-3D Rendering Pipeline + i18n + `AssetShowcase3D` + Demo Khu 1–2** | Khởi tạo project Godot 4.7.2 (Vulkan Forward+); xây trọn bộ **Custom Rendering Pipeline `640×360`** (Orthographic `√2` Camera + Texel Snapping + Sub-Pixel Blit, Custom Pixel-Lit Normal/Height/Emissive Shader, Planar Puddle/Floor Reflection Shader, Chu kỳ mặt trời 24h đổ bóng 3D thật, Bloom/LUT `CompositorEffect`); hệ thống **`i18n` Gettext `.po` (`vi`/`en` hot-swap)** + **Bitmap Pixel Font Việt 1:1**; script kiểm định 0-mixel; scene **`AssetShowcase3D.tscn`**; vẽ thủ công đợt 1 (Khu 1–2: Cổng 280 ADV, Nhà A, Bãi xe + Trạm thẻ, Sảnh B, Căn tin Nhà C + Tân sinh viên `24×38` + Chân dung `64×64`) đi dạo, chạy nhanh, nói chuyện & đổi giờ mặt trời ngay trong game! |
| **M2 — Hoàn thiện Light World 2.5D-in-3D Toàn Trường (6 Phân Khu + Nội Thất Cốt Lõi)** | Dựng thủ công Khu 3–4 (Cổng 221 NVC, Nhà thi đấu, GĐ D, Rào ĐH KHTN + Hẻm *Cây có độc*, Cây Bao Báp với god-rays, Trệt & Lầu 1 Nhà G) và Khu 5–6 (Tòa H, Sân M xanh dương, Dãy cổ Pháp 3T mái ngói đỏ, Sân cờ, Dãy J 5T bảng LED & trống trường, Dãy I 3T, Căn tin Tây Bắc); chuyển cảnh liền mạch, Save Points, Inventory & chuỗi quest nhập học mở đầu. |
| **M3 — Party 3 Người & Hệ Thống Chiến Đấu Deltarune trên Nền 2.5D-in-3D** | Caterpillar Follow 3 nhân vật trong không gian 3D (leo bậc thang/cầu vượt mượt); chuyển cảnh Battle liền mạch giữ nguyên ánh sáng 3D; Battle Box `60fps` đầy đủ (`FIGHT/ACT/ITEM/SPARE/DEFEND`, `TP`, `Graze`, **4 Soul Modes Sư phạm**, hiệu ứng ánh sáng phép thuật tương tác Normal Map & Điểm Rèn Luyện). |
| **M4 — Dark World Chương 1 (*Lầu 5 Nhà G: Vương Quốc Chưa Viết*)** | Bộ Tileset, Water/Ink-Reflection & Sprite Dark World vẽ thủ công; kịch bản trọn vẹn Chương 1 cùng Đồng đội 1 & Thủ thư Lầu 5; phòng giải đố ánh sáng/bóng đổ, kẻ địch & Boss cuối Chương 1 + hệ quả lựa chọn. |
| **M5 — Đánh Bóng, Kiểm Định Toàn Diện & Xuất Bản Desktop / Steam** | Rà soát `vi.po`/`en.po` 100%, kiểm định 0-mixel toàn dự án, tối ưu FPS, gắn bộ nhạc nền `.ogg/.mp3`, xuất build Windows / Linux / macOS hoàn chỉnh. |
