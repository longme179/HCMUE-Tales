# HCMUE Tales — Đặc Tả Phong Cách Mỹ Thuật & Dựng Hình *Sea of Stars* (v1.0)

> **Cơ sở đo đạc thực nghiệm:** Toàn bộ thông số trong tài liệu này được trích xuất trực tiếp từ **5 đoạn gameplay 1080p60 PC gốc (No Commentary)** của *Sea of Stars* (`Mooncradle`, `Zenith Academy`, `Port Town of Brisk`, `Moorlands`, `Town of Lucent`), khôi phục về lưới pixel gốc **`640 × 360`** bằng phép kiểm tra bước nhảy gradient (`stride=3`, đỉnh cạnh tại `x % 3 == 2, y % 3 == 2` với độ sắc nét >4× nội bộ khối `3×3`), kết hợp giải phẫu trực quan bản render Vulkan M1 (`probe_m1_vulkan.png`).
>
> **Nguyên tắc tối thượng:** Giống *Sea of Stars* về **phong cách dựng hình, ánh sáng, mật độ cụm pixel, tỷ lệ hình khối và ngôn ngữ chất liệu**, nhưng **100% khác nội dung** (bối cảnh đời thực Trường ĐH Sư phạm TP.HCM — 280 An Dương Vương, Sài Gòn). **Tuyệt đối 0% mixel, 0% ảnh AI tạo mờ/nhòe.**

---

## 1. Hệ Toán Học Camera & Quy Luật 0-Mixel Khóa Từ Footage *Sea of Stars*

### 1.1. Tỷ Lệ Nhân Vật & Kiến Trúc Đo Thực Tế Trên `640 × 360`
Đo trực tiếp tọa độ pixel gốc `[x0, y0, x1, y1]` (không tính hàng bóng chân) từ các frame gameplay chuẩn:

| Nguồn frame *Sea of Stars* | Đối tượng đo | Kích thước pixel gốc (`640×360`) | Tỷ lệ màn hình |
| :--- | :--- | :---: | :---: |
| `brisk_004.png` (`[222,54,244,100]`) | NPC thanh niên đứng thẳng mặt phố | **`23 × 47 px`** | `13.1%` chiều cao |
| `brisk_002.png` (`[426,150,456,199]`) | Garl (thanh niên, dáng đi thẳng) | **`31 × 50 px`** | `13.9%` chiều cao |
| `moorlands_012.png` (`[139,120,168,168]`) | Garl (đứng thẳng chính diện) | **`30 × 49 px`** | `13.6%` chiều cao |
| `moorlands_010` / `brisk_002` | Zale / Valere (thanh niên, dáng thẳng) | **`23–26 × 45–47 px`** | `12.5–13.1%` |
| `zenith_001.png` (`[305,125,328,183]`) | Trưởng lão Moraine (người lớn cao) | **`24 × 58 px`** | `16.1%` chiều cao |
| `brisk_023.png` (tòa nhà mặt phố) | Khung cửa gỗ tầng trệt | **`60 px` cao** (cánh cửa lùi `45 px`) | `~1.3×` người |
| `brisk_023.png` (tòa nhà mặt phố) | Chiều cao tường 1 tầng vs Chiều sâu mái phẳng | **`85 px` tường : `83 px` mái** | Tỷ lệ **`1.02 : 1`** |

### 1.2. Khóa Thông Số Chiếu 1:1 Đời Thực (`1.70 m` = `46 px`)
Tỷ lệ `tường : mái ≈ 1 : 1` xác nhận *Sea of Stars* dùng **phép chiếu Trực giao (Orthographic) góc chúc `-45.0°`** (`sin 45° = cos 45° = 1/√2 ≈ 0.70710678`), hoàn toàn không có điểm tụ phối cảnh.

Khi áp vào **thế giới 3D chuẩn mét thực 1:1:1** (`1.0 Godot unit = 1.0 m` trên cả 3 trục `X, Y, Z`):
- **Độ phân giải gốc:** `640 × 360 px` (SubViewport thế giới `642 × 362 px` có viền đệm `1 px` cho sub-pixel camera smoothing; blit nhân nguyên `×2 / ×3 / ×6` lên màn hình).
- **Khóa Camera Orthographic:**
  - `projection = PROJECTION_ORTHOGONAL`
  - `rotation_degrees = Vector3(-45.0, 0.0, 0.0)`
  - **`camera.size = 9.375` m** (số nhị phân chính xác `150 / 16`, không sai số dấu phẩy động khi snap texel!)
- **Mật độ pixel màn hình suy ra trực tiếp:**
  - Trục ngang Đông–Tây (`X`): **`P_x = 360 / 9.375 = 38.400 px / mét`** (`2.604 cm / px`).
  - Trục đứng (`Y`) & trục sâu Nam–Bắc (`Z`): **`P_yz = 38.400 / √2 = 27.1529 px / mét`**.
- **Đối chiếu khớp gần như tuyệt đối với *Sea of Stars*:**
  - **Sinh viên cao `1.70 m` × vai `0.60 m`:** Chiếu lên màn hình đúng **`23.0 × 46.2 px`** (khung sprite chuẩn **`24 × 46 px`**, khớp `23 × 47 px` của `brisk_004.png` tới `99%`!).
  - **Cửa ra vào cao `2.20 m`:** Chiếu đúng **`59.7 px`** (khớp `60 px` của `brisk_023.png`!).
  - **Tầng nhà tiêu chuẩn `3.55 m`:** Chiếu đúng **`96.4 px`**; **Tầng trệt Nhà A `4.15 m`:** **`112.7 px`**.
  - **Khung hình `640 × 360` bao quát thực địa:** **`16.67 m` rộng (`X`) × `13.26 m` sâu (`Z`)**.

### 1.3. Định Luật Texel 0-Mixel (Sửa Triệt Để Lỗi Co Giãn Của M1)
Trong M1, mặt đất `PlaneMesh` không bù `√2` trong khi sprite đứng có bù `√2`, gây lệch tỷ lệ pixel giữa sàn và nhân vật. Từ giờ trở đi, **mọi bề mặt 3D bắt buộc tuân thủ cùng 1 mật độ texel trên mặt phẳng chiếu:**

| Loại bề mặt trong thế giới 3D | Mật độ texel trục `U` | Mật độ texel trục `V` | Kích thước 1 texel trên `640×360` |
| :--- | :---: | :---: | :---: |
| **Mặt ngang (`X × Z`: đường, vỉa hè, sân, mái bằng)** | `38.400 texel/m` (theo `X`) | `27.1529 texel/m` (theo `Z`) | **`1.0000 × 1.0000 px`** |
| **Mặt đứng Nam/Bắc (`X × Y`: mặt tiền tòa nhà, rào sắt)** | `38.400 texel/m` (theo `X`) | `27.1529 texel/m` (theo `Y`) | **`1.0000 × 1.0000 px`** |
| **Sprite đứng (`X × Y`: nhân vật, cây, bảng hiệu, prop)** | `38.400 texel/m` (theo `X`) | `27.1529 texel/m` (theo `Y`) | **`1.0000 × 1.0000 px`** |
| **Mặt vát `45°` (góc bo cong Nhà A, hông bậc thang)** | Bù `cos(45°)` theo hình chiếu ngang | `27.1529 texel/m` (theo `Y`) | **`1.0000 × 1.0000 px`** |

- Toàn bộ sampler texture bắt buộc dùng **`filter_nearest`**, `alpha ∈ {0, 255}` (không bán trong suốt trừ shader nước/bóng mây/cutaway), không mipmap, không nén lossy.
- Không gian thế giới 3D giữ nguyên **`1.0 unit = 1.0 m`** trên cả 3 trục → bóng đổ 3D, va chạm vật lý, tốc độ di chuyển `m/s` và độ cao `1.70 m` đều chuẩn vật lý tuyệt đối.

---

## 2. Chẩn Đoán 8 Lỗi Chết Người Của Bản M1 Cần Loại Bỏ Hoàn Toàn

Giải phẫu trực quan `probe_m1_vulkan.png` so sánh với `brisk_001/002/004/023`, `zenith_001/013`, `moorlands_010/012` và `lucent_017/020`:

1. **Cháy sáng & Bloom tràn lan trên mặt tiền (`blown_pct = 2.75%` vs chuẩn Brisk `0.01%–0.04%`):** Toàn bộ tường trắng Nhà A bị nổ sáng thành khối trắng/vàng bệt, mất sạch đố cửa kính và gờ cột. → **Khắc phục:** Giới hạn cường độ nắng + Tonemap ACES/AgX chặt; Bloom chỉ được kích hoạt với ngưỡng `emissive > 1.25` (chỉ áp cho đèn cầu cổng, đèn đường, màn hình LED/Pepsi, tuyệt đối không ăn vào tường vôi trắng!).
2. **Mặt nền quá tối & phẳng lì (`lum_mean = 0.116`, `flat_ratio = 84.3%`, `mid_edge = 0.079` vs chuẩn Brisk `lum_mean = 0.40`, `flat_ratio = 31%`, `mid_edge = 0.45`):** Cảnh 8h30 sáng nhìn tối âm u như chạng vạng, trong khi nền lại thiếu cụm chi tiết pixel. → **Khắc phục:** Nâng mức phơi sáng ban ngày chuẩn nhiệt đới Sài Gòn; vẽ cụm pixel hữu cơ (`pixel clusters`) giàu tầng sắc độ trên mọi bề mặt.
3. **Gạch lát quá chói viền & thảm cỏ cắt hình chữ nhật sắc lẹm:** Đường ron gạch đen-trắng tương phản mạnh gây rối mắt, bãi cỏ là 2 hình chữ nhật cắt thẳng tắp không có rìa cỏ chồm hay bó vỉa. → **Khắc phục:** Nền đi bộ giữ tương phản nội bộ thấp (`< 12–15%` chênh lệch sáng) để nhân vật & bóng đổ nổi bật; mọi ranh giới cỏ–gạch–nhựa đều có **bó vỉa đá 3D có độ dày** hoặc **cụm lá cỏ răng cưa `3–8 px` + bóng rìa đất `1–2 px`**.
4. **Cây hình cầu 3D tô gradient mịn (nhìn như bóng nhựa):** Tán cây M1 vẽ bằng `ellipse()` mịn + bóng tròn mờ. → **Khắc phục:** Chuyển hoàn toàn sang **tán lá phân cụm thủ công (`12–25` cụm lá răng cưa `8–16 px`, 4–5 bậc màu hue-shift rõ ranh giới)** và **bóng đổ theo hình dáng tán lá/tàu cau thật** (như bóng tàu cọ trên cát ở `brisk_002.png`).
5. **Tòa nhà phẳng như dán giấy & mái đen sì không chi tiết:** Không có gờ mái (parapet coping), không mái hiên nhô ra đổ bóng, không cửa sổ lùi sâu, không phào chỉ phân tầng, không độ cũ/rêu/vết nước mưa. → **Khắc phục:** Dựng khối kiến trúc 3D có chiều sâu thật (hốc hành lang tầng trệt lùi sâu `2.5 m`, mái kính vòm cong nhô ra `2.8 m` đổ bóng, 6 cột tròn lớn sảnh A nhô khối, phào ngang chia tầng, mái mansard có gân ngói & cửa sổ áp mái trắng).
6. **Vùng trống tím `17%` màn hình bên trái & viền đen cửa sổ:** Camera không khóa biên hoặc thiếu cảnh quan lân cận phía Tây (Nhà sách NXB, tiệm photo, vỉa hè phố An Dương Vương). → **Khắc phục:** Kéo dài đường phố, vỉa hè, hàng cây dầu và khối lân cận vượt ra ngoài vùng đi được ít nhất `15 m` mỗi phía + kẹp biên camera sạch.
7. **Nhân vật lùn `34 px` (tỷ lệ trẻ con) & dáng cứng:** Nhỏ hơn 25% so với chuẩn người trẻ trưởng thành `45–47 px` của *Sea of Stars*. → **Khắc phục:** Vẽ lại toàn bộ bộ nhân vật sinh viên/bảo vệ/cô bán hàng ở kích thước **`24 × 46 px` (`1.70 m`)**, tỷ lệ `3.1` đầu, viền màu thông minh (nâu đậm ấm ở tóc/da, xanh tím đậm ở giày/quần), đầy đủ frame thở (idle), đi bộ 6–8 frame, chạy 6–8 frame và nhảy/trèo bậc.
8. **HUD chữ to chiếm `15%` màn hình khi đang đi bộ:** M1 dán cố định thanh tiêu đề trên và thanh phím tắt dưới. → **Khắc phục:** **0% HUD cố định khi khám phá tự do** (đúng chuẩn *Sea of Stars*); bảng thông số kiểm chứng 1:1 (`F3`) và hộp thoại chỉ xuất hiện khi bật/tương tác.

---

## 3. Ngôn Ngữ Mỹ Thuật Chi Tiết Cho Từng Hạng Mục

### 3.1. Bảng Màu Tổng Thể Sài Gòn × *Sea of Stars* (Warm Sun / Cool Indigo Shadow)
Quy luật chuyển sắc (Hue Shifting) bắt buộc cho **mọi ramp màu (4–6 bậc)**:
- **Vùng nhận nắng (Highlights):** Dịch hue về phía **vàng kem / đào ấm** (`#FFF0C8` – `#F0D49A`, chỉ số `R - B` dương rõ `+0.18` đến `+0.35`).
- **Vùng trung gian (Midtones):** Giữ độ bão hòa tươi (`S ≈ 0.45–0.65`), tránh xám bùn.
- **Vùng bóng đổ & kẽ tối (Shadows):** Dịch hue sang **xanh chàm / tím lam mát** (`H = 215°–265°`), **tuyệt đối không kéo xuống đen tuyền `#000000`** (`lum_p05` ban ngày giữ ở `0.09–0.14`, ban đêm giữ ở `0.01–0.04`).
- **Phân cấp tương phản (Value Hierarchy):**
  1. Mặt sàn đi bộ (nhựa đường, vỉa hè 40×40, cỏ): tương phản nội bộ **thấp** (sạch, êm mắt).
  2. Tường đứng, bồn hoa, hàng rào, bậc thang: tương phản **trung bình–cao**, có viền góc sáng `1–2 px` (rim highlight) ở cạnh trên và bóng tiếp xúc nền (ground AO `2–4 px`) ở chân tường.
  3. Nhân vật & điểm tương tác: tương phản **cao nhất**, luôn giữ sàn sáng tối thiểu trên tóc/da/áo ngay cả ban đêm (`V ≥ 80%` ở điểm nhấn như `lucent_017/020`) để không bao giờ bị chìm vào bóng tối.

### 3.2. Mặt Đất & Ranh Giới Vật Liệu (Ground & Transitions)
- **Vỉa hè 280 An Dương Vương:** Gạch terrazzo/bê tông `40×40 cm` (`~15×11 px` trên chiếu `45°`) màu xám kem ấm, biến thiên nhẹ giữa các viên, xen vết nứt mảnh, lá dầu rụng, vết ẩm quanh gốc cây, **bó vỉa sơn đỏ–trắng** dày `16 cm` (`4–5 px` mặt đứng có bóng hắt xuống mép nhựa đường) và vạch qua đường trắng hơi mòn ở Cổng 2.
- **Đường nhựa An Dương Vương & đường nội bộ:** Không dùng màu đen đặc — dùng xám xanh tím ấm (`#4A4D5C` → `#5E606E` ngoài nắng) với hạt nhựa siêu mịn, vệt bánh xe mờ, rãnh thoát nước ven lề và vũng nước nông phản chiếu bầu trời/hàng cây.
- **Bãi cỏ & bồn cây trước Nhà A:** Cỏ nhiệt đới xanh vàng tươi ngoài nắng (`#8AD24B` → `#4FA243`) ngả xanh ngọc đậm trong bóng (`#1D5446`); **rìa cỏ nhô răng cưa `3–6 px` chồm nhẹ qua mép bó vỉa trắng**, xen cụm hoa nhỏ đỏ/vàng, chậu bonsai tỉa tròn, và bóng đổ hắt xuống lối đi.

### 3.3. Kiến Trúc Có Chiều Sâu 3D Thực (Nhà A, Cổng 1 & 2, Nhà Sách)
Áp dụng công thức **4–6 dải vật liệu đứng mỗi tầng** của `brisk_023.png` & `zenith_001.png`:
- **Tòa nhà A (`118.2 m`, 6 tầng + mái Mansard):**
  - *Tầng trệt đất nung (`4.15 m`):* Không phải tường phẳng — dựng **hành lang vòm/cột lùi sâu `2.6 m`** có khoảng tối nội thất ấm bên trong, trụ vuông `#C87D5A` có chân đá xám chống bẩn, chỉ phào trắng chạy ngang ở cao độ `4.1 m`, và **mái kính vòm cong khung sắt đen** nhô ra `2.8 m` (bán trong suốt nhẹ có độ bóng specular & đổ bóng mờ lên hàng cột).
  - *Lầu 1–4 trắng kem (`#F0EFEA`):* Tường có **gradient độ sáng theo tầng** (tối dịu ngay dưới mái hiên/gờ phào, sáng ấm ở thân tường, vết thời gian nhẹ ở kẽ chỉ), cửa sổ kính xanh đen lùi sâu `0.35 m` vào trong tường với bệ cửa nổi `2 px` đón nắng, **6 cột tròn lớn cao 4 tầng** ở sảnh trung tâm dựng khối trụ 3D thực (`CylinderMesh`/đa giác bát giác với Normal Map mượt + đầu cột cổ điển).
  - *Lầu 5 & Mái Mansard:* Dải chữ nổi vàng đồng **`TRƯỜNG ĐẠI HỌC SƯ PHẠM THÀNH PHỐ HỒ CHÍ MINH`** sắc nét; mái Mansard xám đá xanh `#323B4B` vẽ từng hàng ngói/sườn đứng + cửa sổ áp mái trắng nổi khối + vòm trung tâm cao hơn.
  - *Bậc tam cấp chính (`17 m` rộng, `4.1 m` cao):* Dựng bậc thang 3D thực với **đúng 4 dải gạch đỏ đất nung**, lan can kim loại mảnh và 2 bồn cây bên hông.
- **Cổng 1, Cổng 2 & Hàng rào sắt:** Dựng đúng chân trụ ốp gạch thẻ đất nung (`1.0 m`), thân trụ sắt rèn hoa văn rỗng (`2.2 m`, đổ bóng rỗng xuống vỉa hè!), đèn cầu thủy tinh trắng phát sáng dịu về chiều/tối, giàn hoa sử quân tử phủ xanh rủ xuống phía Đông Cổng 2.

### 3.4. Cây Cối, Bóng Mây & Khí Quyển Sống Động
- **3 tầng cây chuẩn thực tế 280 ADV:**
  1. *Cây dầu cổ thụ vỉa hè (`18–24 m`, đánh số `28`, `30` trắng trên thân):* Thân vỏ sần nâu xám, tán cao nhiều cụm lá dày đổ bóng râm lớn có lỗ nắng lốm đốm (dappled light) lên vỉa hè & xe đẩy ăn vặt.
  2. *Hàng cau vua (`10–14 m`):* Thân xám sáng có đốt vòng, `7–9` tàu lá hình lông chim cong mềm đung đưa theo gió (quantized pixel sway) và **đổ bóng đúng hình tàu cau** xuống bãi cỏ/sân gạch.
  3. *Cây bóng mát hai bên bậc tam cấp (`9–11 m`) & hàng rào cây xanh cắt tỉa (`1.5–2.2 m`).*
- **Bóng mây trôi (Drifting Cloud Shadows):** Một lớp mặt nạ bóng mây kích thước lớn (`45–70 m`) trôi chậm chéo qua toàn khuôn viên `3.06 ha`, giảm sáng `~18–24%` và dịch lạnh nhẹ sang lam-chàm khi đi qua — chi tiết đặc trưng làm khung cảnh *Sea of Stars* có chiều sâu sống động tức thì!
- **Ánh sáng 24h Sài Gòn & Cutaway 6–11 tầng:**
  - *Ban ngày (`08:30` mặc định khởi đầu):* Nắng xiên Đông Nam ấm áp, đổ bóng dài sắc nét `~35°`, bóng đổ màu xanh tím sáng (lifted ambient), không cháy trắng.
  - *Hoàng hôn (`17:00`):* Nắng cam hổ phách thấp xiên qua hàng cột Nhà A và tán cau vua.
  - *Ban đêm (`19:30`, chuẩn `lucent_017/020`):* Nền xanh chàm sâu (`V ≈ 6–10%`), đèn cầu cổng, đèn đường 280 ADV, cửa sổ sảnh A & tủ bảng tin chốt bảo vệ bật đèn điểm ấm (`#FFBB55`) hắt lên vỉa hè/cỏ; nhân vật vẫn giữ sàn sáng rõ (`V ≥ 80%`).
  - *Shader Cutaway thông minh:* Khi người chơi đi vào vùng phía Bắc (sau lưng) một tòa nhà cao `6–11` tầng, shader kiểm tra tọa độ thế giới của nhân vật và áp mặt nạ **Bayer 4×4 pixel-dither fade** sạch sẽ cho các tầng phía trên cao độ `+4.5 m` trong bán kính quanh nhân vật, trong khi **bóng đổ 3D của toàn bộ tòa nhà vẫn giữ nguyên vẹn!**

---

## 4. Bảng Chỉ Số Định Lượng Bắt Buộc Cho Visual Benchmark Harness

Mọi ảnh chụp gốc **`640 × 360`** từ Vulkan Forward+ (không letterbox, không HUD cố định) phải nằm trong dải đo đạc trực tiếp từ *Sea of Stars*:

| Chỉ số kiểm định | Bản M1 (Thất bại) | Chuẩn *Sea of Stars* (Đo thực tế) | Cổng PASS bắt buộc của Harness |
| :--- | :---: | :---: | :---: |
| **Chênh lệch độ sáng trung bình ban ngày (`lum_mean`)** | `0.116` (quá tối) | `0.366 – 0.422` (`brisk`) | **`0.28 – 0.48`** |
| **Độ sáng vùng tối `lum_p05` ban ngày (chống đen bệt)** | `0.040` | `0.105 – 0.127` (`brisk`) | **`0.06 – 0.18`** |
| **Tỷ lệ pixel cháy trắng (`blown_pct`, RGB ≥ 250/245/220)** | **`2.750%`** (cháy nặng!) | `0.010% – 0.042%` | **`≤ 0.50%`** |
| **Độ bão hòa màu trung bình (`sat_mean`)** | `0.569` | `0.480 – 0.597` | **`0.35 – 0.65`** |
| **Tỷ lệ vùng phẳng lì (`flat_ratio`, grad < 0.015)** | **`0.843`** (trống rỗng!) | `0.295 – 0.357` | **`≤ 0.52`** |
| **Độ giàu cụm pixel mềm (`mid_edge`, 0.03 ≤ grad < 0.18)** | **`0.079`** (quá sơ sài!) | `0.420 – 0.463` | **`≥ 0.24`** |
| **Tỷ lệ cụm mềm / nét gắt (`mid_to_hard`)** | `1.55` | `4.57 – 6.54` | **`≥ 2.80`** |
| **Tách nhiệt Nắng ấm – Bóng mát (`hi_warm - sh_warm`)** | `+0.112` | `+0.136 – +0.333` (`brisk/zenith`) | **`≥ +0.10`** |
| **Tỷ lệ vùng void rìa màn hình (đơn sắc sát cạnh)** | **`17.0%`** (lộ nền tím!) | `0.0%` | **`≤ 1.0%`** |
| **Sàn sáng đọc được nhân vật ban đêm (`night_char_v_max`)** | Chưa kiểm | `0.88 – 1.00` (`lucent`) | **`≥ 0.72`** |
| **Độ lệch lưới 0-Mixel (`texel_aspect_error`)** | `29.3%` (lỗi `√2` sàn!) | `0.0%` | **`≤ 1.0%`** |
