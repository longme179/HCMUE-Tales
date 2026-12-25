# HCMUE Tales — Kiến Trúc Custom Rendering Pipeline (Chuẩn *Sea of Stars* trên Godot 4.7.2)

> Tài liệu đặc tả kỹ thuật cho bộ dựng hình **2.5D-in-3D Pixel-Perfect Vulkan** của `HCMUE Tales`, đảm bảo đạt chất lượng ánh sáng, bóng đổ, phản chiếu và chiều sâu tiệm cận ***Sea of Stars*** mà **tuyệt đối không phát sinh lỗi mixel hay rung hạt pixel (shimmering)**.

---

## 1. Sơ Đồ Luồng Dựng Hình (Multi-Pass Pipeline Architecture)

```text
[3D World Scene — Không gian 3D thật (mặt đất, bậc thang, tường tòa nhà, cây nhiều lớp, Sprite3D nhân vật)]
        │
        ▼ (Orthographic Camera3D nghiêng góc 45°, bù tỉ lệ trục Y = √2, Texel-Snapped theo lưới 16px/1m)
┌─────────────────────────────────────────────────────────────────────────────────────────┐
│ SubViewport 3D: 642 × 362 px  (640×360 + viền đệm 1px mỗi cạnh cho Sub-Pixel Smoothing) │
│  • Pass 1 — Geometry & Material (Custom pixel_lit_3d.gdshader):                         │
│      - Albedo (TEXTURE_FILTER_NEAREST, alpha cứng 0/1)                                  │
│      - Normal Map 2D (tính ánh sáng nổi khối + Rim Light ấm trên cạnh vật thể)          │
│      - ORM Map (R=AO/Height, G=Roughness, B=Wetness/Specular)                           │
│      - Emissive Map (LED Dãy J, máy Pepsi, cổng từ Thư viện, Dark Fountain)             │
│  • Pass 2 — Real-Time 3D Lighting & Shadows (Vulkan Forward+):                          │
│      - DirectionalLight3D (Mặt trời/Trăng 24h, PCF Shadow Map bám lưới pixel)           │
│      - OmniLight3D / SpotLight3D động (đèn Căn tin, đuốc/phép thuật Dark World)         │
│      - Ambient màu xanh tím lạnh (Shadow Tint) tránh bóng đổ bị xám đục                 │
│  • Pass 3 — Planar Reflection & Water/Puddle Shader (water_puddle_pixel.gdshader):      │
│      - Camera phản chiếu phụ (mirror Y) cho vũng mưa bãi xe, sàn gạch bóng Sảnh A,      │
│        và hồ mực Dark World; gợn sóng pixel-snapped bằng bảng nhiễu rời rạc             │
│  • Pass 4 — Atmospheric & Post-Processing (Vulkan CompositorEffect / Post Shader):      │
│      - Tia nắng (God-Rays / Sunbeams) nhẹ qua tán Cây Bao Báp & hàng cau vua            │
│      - Soft Bloom có ngưỡng chỉ bắt vào kênh Emissive (không làm nhòe pixel thường!)    │
│      - Day-Night Color Grading LUT (Sáng trong trẻo / Trưa nắng gắt / Hoàng hôn vàng /  │
│        Đêm xanh tím)                                                                    │
└─────────────────────────────────────────────────────────────────────────────────────────┘
        │
        ▼ (Blit SubViewport lên Màn hình thật qua pixel_blit.gdshader:
           NEAREST filter + bù sub-pixel camera offset + Integer Scaling ×2/×3/×6!)
┌─────────────────────────────────────────────────────────────────────────────────────────┐
│ SubViewport UI Overlay: 640 × 360 px (Unlit — Không chịu ảnh hưởng ánh sáng/bloom 3D)   │
│  • Hộp thoại Deltarune + Chân dung vẽ tay 64×64 + Bitmap Pixel Font Tiếng Việt 1:1      │
│  • Battle Box 60fps, Soul 4 chế độ, Thanh TP, Menu i18n & Save Point UI                 │
└─────────────────────────────────────────────────────────────────────────────────────────┘
```

---

## 2. Giải Pháp Toán Học Đảm Bảo 0% Mixel & Không Rung Hạt (Zero-Shimmer)

### A. Tỉ Lệ Chiếu Orthographic `45°` & Bù Hình Học `√2`
- Trong không gian 3D, đặt `Camera3D` ở chế độ **`PROJECTION_ORTHOGONAL`**, góc chúc xuống **`-45°`** trên trục X:
  - Chiều rộng nhìn thấy: `40 tiles × 16px = 640px`.
  - Chiều cao nhìn thấy: `22.5 tiles × 16px = 360px` (`camera.size = 22.5` đơn vị thế giới khi `1 tile = 1.0 unit`).
- Vì góc chiếu `45°` làm ngắn trục Z (mặt đất) và trục Y (tường đứng) theo hệ số `cos(45°) = sin(45°) = 1/√2 ≈ 0.7071`:
  - **Mặt sàn & chiều sâu 3D** giãn hệ số `√2 = 1.41421356` theo trục Z (hoặc dùng `1 tile sàn = 1.0 × 1.41421356` trên mặt phẳng XZ).
  - **Tường đứng & Sprite3D nhân vật** đặt đứng vuông góc mặt sàn với chiều cao giãn hệ số `√2` (hoặc nghiêng billboard theo camera) → **1 pixel trên texture sàn và 1 pixel trên sprite nhân vật chiếu xuống màn hình có kích thước BẰNG NHAU CHÍNH XÁC 1.0000 PIXEL!**

### B. Texel Snapping + Sub-Pixel Camera Smoothing (Bí kíp mượt như *Sea of Stars*)
1. Giả sử vị trí mục tiêu mượt của camera trong không gian nhìn (`view space`) là `(cam_x, cam_y)`.
2. Làm tròn camera 3D xuống bội số chính xác của `1 texel` (`texel_size = camera.size / 360.0`):
   ```gdscript
   var snapped_x := floor(cam_x / texel_size) * texel_size
   var snapped_y := floor(cam_y / texel_size) * texel_size
   var subpixel_px := Vector2((cam_x - snapped_x) / texel_size, (cam_y - snapped_y) / texel_size)
   ```
3. Render `SubViewport` ở kích thước **`642 × 362`** (dư 1 pixel mỗi cạnh) tại vị trí `(snapped_x, snapped_y)` → mọi hạt pixel trên địa hình, bóng đổ và tường đứng **đứng yên tuyệt đối, không bao giờ nhấp nháy cạnh**.
4. Khi trình chiếu `SubViewport` lên màn hình thật (`1920×1080` ở tỉ lệ `×3`), dịch nhẹ UV blit đúng phần dư `subpixel_px` → camera lướt mượt ở `60–120fps` trong khi toàn bộ thế giới pixel art vẫn giữ lưới 1:1 hoàn hảo!

---

## 3. Quy Chuẩn Bộ 4 Kênh Vật Liệu Cho Mọi Asset Pixel Art Thủ Công

Mỗi nhóm tileset, tòa nhà, prop hoặc nhân vật đặt trong `res://assets/sprites/<category>/` gồm tối đa 4 tệp `.png` đồng kích thước (mọi tệp đều không nén mất dữ liệu, không anti-aliasing):

| Tệp | Bắt buộc? | Nội dung & Quy tắc vẽ thủ công |
|---|---|---|
| `<name>_albedo.png` | Bắt buộc | Màu pixel art vẽ tay theo **Master Palette ấm kiểu *Sea of Stars*** (chuyển sắc hue-shift tự nhiên, viền màu có sắc độ thay vì đen kịt, `alpha ∈ {0, 255}`). |
| `<name>_normal.png` | Khuyến nghị mọi khối nổi/nhân vật | Tangent-space Normal Map (`RGB = (N * 0.5 + 0.5) * 255`): phần trên sáng xanh lá (`+Y`), phải đỏ (`+X`), hướng camera xanh dương (`+Z`). Tạo độ lồi cho cột đá, mái ngói cong, tán cây và cơ thể nhân vật. |
| `<name>_orm.png` | Tùy chọn | Kênh `R` = Ambient Occlusion / độ lún khe gạch, `G` = Roughness (gạch thô `0.9`, sàn Sảnh A bóng `0.25`, vũng nước `0.05`), `B` = Wetness / Specular boost. |
| `<name>_emissive.png` | Tùy chọn | Chỉ tô màu ở những pixel tự phát sáng (chữ LED đỏ Dãy J, màn hình máy Pepsi/Grab, đèn Căn tin, cổng từ xanh Nhà G, sao Save Point, phép thuật Dark World) — đi thẳng vào kênh Bloom! |

### Quy trình Kiểm Định Tự Động (`tools/pixel_pipeline/audit_assets.py`)
Mọi tài sản trước khi commit đều chạy qua script Python (`Pillow + numpy`):
1. **Kiểm tra lưới (`Grid Check`):** Kích thước ảnh phải khớp quy chuẩn (`16×16` tileset, `24×38` nhân vật, `64×64` chân dung...).
2. **Kiểm tra 0-Mixel (`Alpha & Edge Check`):** Không có pixel bán trong suốt lỗi (`0 < alpha < 255`) trên `albedo.png`; không có khối màu phóng đại sai tỉ lệ.
3. **Kiểm tra Normal Map (`Unit Vector Check`):** Mọi pixel không trong suốt trên `normal.png` phải có vector hướng về phía camera (`Z > 0`) và chuẩn hóa gần đơn vị (`|N| ∈ [0.92, 1.08]`).
4. **Kiểm tra Shader (`Shader Validation`):** Chạy `godot --headless --check-only` + `glslangValidator` cho mọi compute shader Vulkan.

---

## 4. Chu Kỳ Ánh Sáng 24 Giờ Sài Gòn (Dynamic Sun Controller)

Một node `CampusAtmosphereController` điều khiển đồng bộ góc `DirectionalLight3D`, màu nắng, màu bóng đổ `Environment.ambient_light_color`, cường độ đèn nhân tạo và LUT màu:

| Giờ trong game | Góc nắng 3D | Màu nắng | Màu bóng đổ (Ambient) | Không khí & Đèn tự bật |
|---|---|---|---|---|
| **06:30 (Sáng sớm)** | Thấp phía Đông, bóng đổ dài về Tây | Vàng đào dịu `#FFE4B5` | Xanh lam mát `#5B7FA6` | Sương nhẹ sân trường, đèn Căn tin vừa mở |
| **11:30 (Trưa Sài Gòn)** | Cao gần đỉnh đầu, bóng đổ ngắn sắc | Trắng nắng ấm `#FFF9E8` | Xanh trời đậm `#4E74A8` | Nắng rực trên Sân M xanh dương & Bãi xe |
| **17:15 (Hoàng hôn)** | Thấp phía Tây, bóng dài phủ Sân A–B–C | Cam hổ phách `#FF9E57` | Tím chàm sâu `#4A3F78` | **Cảnh signature *Sea of Stars*!** Tia nắng xiên qua lam đen Lầu 5 Nhà G & Cây Bao Báp |
| **19:30 (Buổi tối)** | Ánh trăng dịu phía Bắc | Xanh bạc `#8AB4F8` | Xanh đêm sâu `#1A2242` | Tự bật `OmniLight3D` & `Emissive`: đèn đường ADV, LED đỏ Dãy J, máy Pepsi Sảnh B, Trạm trả sách 24/7, đèn 221 NVC |

---

## 5. Scene Duyệt Mỹ Thuật Trực Tiếp (`scenes/tools/AssetShowcase3D.tscn`)

Ngay từ Milestone 1, dự án có sẵn một scene độc lập trong Godot 4 để bạn mở lên duyệt pixel art bất cứ lúc nào:
- Trưng bày toàn bộ **Tileset, Công trình mẫu, Props (Cây Bao Báp, Trạm thẻ, Ghế đá, Máy Pepsi, Trống trường...), Bộ 3 Nhân vật & Chân dung `64×64`** trong cùng môi trường 2.5D-in-3D thật.
- **Thanh trượt giờ mặt trời `00:00 – 24:00`** (hoặc bấm `Space` cho mặt trời xoay vòng xem bóng đổ 3D chạy mượt qua từng tòa nhà!).
- **Đèn đuốc di theo con trỏ chuột** để kiểm tra độ nổi khối của Normal Map trên từng sprite.
- **Phím tắt `1 / 2 / 3 / 4 / 5`:** Chuyển tức thời giữa chế độ xem **Final Render (`×3`) / Albedo thuần / Normal Map / Emissive / Zoom cận cảnh `×6` soi từng pixel!**
