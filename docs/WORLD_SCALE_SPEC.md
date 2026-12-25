# HCMUE Tales — Đặc Tả Tỷ Lệ 1:1 Đời Thực & Bản Đồ Toàn Trường (v1.0)

> **Cơ sở địa lý chuẩn mét:** OpenStreetMap `way#140703173` (`30.595 m² ≈ 3.06 ha`, xoay `22.32°` ngược chiều kim đồng hồ để mặt tiền **280 An Dương Vương** nằm ngang theo trục `X`), [campus-micro-data.json](file:///home/kimhoanglong/agent-collab/hcmue-tale/research/campus-micro-data.json), và đối chiếu trực tiếp từ 10 video thực địa HCMUE (`7MIoOTSc2co`, `baCaKfIenMY`, `qePbhxra820`, `2FzfF2Bevj4`, `I8OjBK4cL14`, `T3AXSK4ngrs`, `tCbj6-Al1hM`).
>
> **3 Điều Kiện Bắt Buộc Tuyệt Đối (Non-Negotiable):**
> 1. **1 đơn vị thế giới = 1.000 mét thực tế** trên cả 3 trục `X, Y, Z`.
> 2. **Kích thước 1:1:** Người chơi cao `1.70 m` ngoài đời → đúng **`1.70 m`** trong game; cổng rộng `y` mét ngoài đời → đúng **`y` mét** trong game; tòa nhà dài/sâu/cao bao nhiêu mét ngoài đời → đúng bấy nhiêu mét trong game.
> 3. **Thời gian di chuyển 1:1:** Đi bộ một quãng mất `x` giây ngoài đời → mất đúng **`x` giây** trong game (`1.40 m/s` đi bộ sinh viên, `3.40 m/s` chạy bộ).

---

## 1. Hệ Tọa Độ Chuẩn Mét Toàn Khuôn Viên (`181.3 m × 274.7 m`)

Toàn bộ 6 phân khu ngoài trời của HCMUE 280 An Dương Vương tồn tại trong **1 không gian 3D liền mạch duy nhất** (chia chunk theo tọa độ mét, chỉ chuyển cảnh khi bước qua cửa vào nội thất trong nhà / lên lầu):

| Trục Godot 3D | Ý nghĩa địa lý thực tế | Phạm vi toàn khuôn viên + ngoại cảnh |
| :---: | :--- | :--- |
| **`+X` (Đông)** | Dọc mặt tiền 280 An Dương Vương từ Tây sang Đông | `X ∈ [-4.5, +176.7] m` (mặt tiền 280 ADV: `X = 0.0..141.23 m`; mở rộng ngoại cảnh `X = -22..+195 m`) |
| **`-Z` (Bắc — sâu vào trường)** | Từ ranh hàng rào 280 ADV đi sâu vào Bãi xe → Nhà B → Nhà G → Sân M → Dãy I | `Z = -Y_osm`, tức `Z = 0.0 m` tại **hàng rào 280 ADV**, `Z = -274.7 m` tại lưng cực Bắc Dãy I |
| **`+Z` (Nam — ra đường phố)** | Vỉa hè và lòng đường 280 An Dương Vương | Vỉa hè: `Z = 0.0..+4.2 m`; lòng đường ADV: `Z = +4.2..+18.5 m` (tim đường OSM tại `Z = +16.24 m`) |
| **`+Y` (Độ cao)** | Cao độ tuyệt đối so với mặt sân/vỉa hè (`0.0 m`) | Sảnh B `+0.45 m`, Lầu 1 Nhà A `+4.15 m`, đỉnh mái Nhà A `+27.2 m`, đỉnh Tháp G / Nhà C `+40.0 m` |

### Quy đổi tọa độ từ [campus-micro-data.json](file:///home/kimhoanglong/agent-collab/hcmue-tale/research/campus-micro-data.json):
```text
godot_x = osm_x
godot_z = -osm_y
godot_y = elevation_m
```

---

## 2. Hợp Đồng Kích Thước 1:1 & Thời Gian Di Chuyển Thực Tế

### 2.1. Thông Số Nhân Vật & Vận Tốc
| Thông số | Giá trị chuẩn 1:1 | Ghi chú kiểm định |
| :--- | :---: | :--- |
| **Chiều cao người chơi (sinh viên)** | **`1.70 m`** | Collider Capsule `height = 1.70 m`, `radius = 0.24 m`; visual quad `0.625 m × 1.70 m` (`24 × 46 px` trên `640×360`) |
| **Tốc độ đi bộ bình thường** | **`1.40 m/s`** (`5.04 km/h`) | Tốc độ đi bộ trung bình ngoài đời của sinh viên cao `1.70 m` |
| **Tốc độ chạy bộ (`Shift` / `X`)** | **`3.40 m/s`** (`12.24 km/h`) | Tốc độ chạy bộ thực tế khi đi học trễ |
| **Nhảy / Trèo bậc kiểu *Sea of Stars*** | Cao tối đa **`0.65 m`** (nhảy/bước), leo gờ **`≤ 1.0 m`** | Bước qua bó vỉa `0.16 m`, bồn hoa `0.45 m`, bậc thềm Sảnh B `0.45 m`, bậc tam cấp `4` bậc Cổng 2 / Nhà A |

### 2.2. Bảng Mốc Đo Khoảng Cách & Thời Gian Bắt Buộc (Harness Sẽ Chạy Mô Phỏng Thực Tế!)

| Tuyến đường chuẩn (đi bộ thẳng theo trục thực tế) | Tọa độ đầu → cuối (m) | Khoảng cách thực (m) | Thời gian đi bộ `1.40 m/s` | Thời gian chạy `3.40 m/s` |
| :--- | :---: | :---: | :---: | :---: |
| **Cổng 2 → Cổng 1 (dọc vỉa hè 280 ADV)** | `(13.81, 2.0) → (75.12, 2.0)` | **`61.31 m`** | **`43.79 s`** (±1.5%) | **`18.03 s`** (±1.5%) |
| **Trọn mặt tiền Nhà A (đầu Tây → đầu Đông)** | `(17.4, -12.5) → (135.6, -12.5)` | **`118.20 m`** | **`84.43 s`** | **`34.76 s`** |
| **Cổng 1 → Chân bậc tam cấp Nhà A** | `(75.12, 0.0) → (75.12, -10.0)` | **`10.00 m`** | **`7.14 s`** | **`2.94 s`** |
| **Cổng 2 → Trạm quẹt thẻ Bãi xe (dọc trục Tây)** | `(13.81, 0.0) → (13.0, -48.0)` | **`48.01 m`** | **`34.29 s`** | **`14.12 s`** |
| **Cổng 2 → Sảnh B (qua Bãi xe trung tâm)** | `(13.81, 0.0) → (81.6, -68.0)` | **`~96.0 m`** | **`~68.6 s`** | **`~28.2 s`** |
| **Cổng 2 → Cây Bao Báp / Thư viện Nhà G** | `(13.81, 0.0) → (50.5, -124.0)` | **`~152 m`** (theo đường) | **`~108.6 s`** (`1p49s`) | **`~44.7 s`** |
| **Cổng 2 → Cổng phụ 221 Nguyễn Văn Cừ** | `(13.81, 0.0) → (175.0, -109.0)` | **`~230 m`** (theo đường) | **`~164.3 s`** (`2p44s`) | **`~67.6 s`** |
| **Cổng 2 (280 ADV) → Cực Bắc Dãy I THTH** | `(13.81, 0.0) → (10.0, -262.0)` | **`~266 m`** (theo đường) | **`~190.0 s`** (`3p10s`) | **`~78.2 s`** |

---

## 3. Danh Mục 16 Khối Công Trình Toàn Trường (Chuẩn Mét & Chiều Cao Thực 1:1)

Mọi tòa nhà trong cả **Vùng 1 hoàn thiện mỹ thuật** lẫn **khung 1:1 greybox toàn trường 3.06 ha** đều được sinh từ đúng tọa độ đa giác `polygonM` trong [campus-micro-data.json](file:///home/kimhoanglong/agent-collab/hcmue-tale/research/campus-micro-data.json) với chiều cao thực tế từng tầng:

| # | ID Khối nhà | Phân khu | Kích thước mặt bằng (`W × D`) | Số tầng | Chiều cao thực (`Y`) | Mức hoàn thiện Chặng B |
| :---: | :--- | :---: | :---: | :---: | :---: | :---: |
| 1 | `bldg_gate2_bookshop` (NXB & Chốt bảo vệ) | **Vùng 1** | `10.6 m × 12.3 m` | 1–2T | `4.25 m` (biển đỏ) / `6.5 m` (sau) | **100% *Sea of Stars*** |
| 2 | `bldg_block_a` (Tòa nhà A — Hiệu bộ) | **Vùng 1** | **`118.2 m × 24.3 m`** | **6T** | **`25.5 m`** cánh / **`27.2 m`** vòm giữa | **100% *Sea of Stars*** |
| 3 | `bldg_link_a_c` (Khối nối A–C) | Vùng 2 | `12.5 m × 11.6 m` | 2T | `7.8 m` | Greybox 1:1 + biển tên |
| 4 | `bldg_block_c` (Nhà C + Căn tin) | Vùng 2 | `59.6 m × 23.6 m` | **11T** | **`39.5 m`** | Greybox 1:1 + vòm kính khối |
| 5 | `bldg_block_b` (Nhà B — Sảnh B) | Vùng 2 | **`95.9 m × 32.0 m`** | **7T** | **`26.8 m`** (+ thềm `0.45 m`) | Greybox 1:1 + thềm `0.45 m` |
| 6 | `bldg_gym_tdtt` (Nhà thi đấu TDTT) | Vùng 3 | `31.9 m × 21.2 m` | 2T | `10.5 m` (mái tôn xanh) | Greybox 1:1 + cổng 221 NVC |
| 7 | `bldg_hall_d` (Giảng đường D) | Vùng 4 | `43.2 m × 12.0 m` | 3T | `11.5 m` | Greybox 1:1 |
| 8 | `bldg_library_g` (Tháp Thư viện G) | Vùng 4 | `17.2 m × 29.4 m` | **11T** | **`40.2 m`** | Greybox 1:1 + ghim Bao Báp |
| 9 | `bldg_hcmus_enclave_west` (ĐH KHTN) | Vùng 4 | `20.0 m × 35.6 m` | 3T | `11.5 m` (rào kín) | Greybox 1:1 + hàng rào ngăn |
| 10 | `bldg_hcmus_nuclear_lab` (Lab KHTN) | Vùng 4 | `8.0 m × 19.6 m` | 2T | `7.8 m` (rào kín) | Greybox 1:1 + hẻm cây độc |
| 11 | `bldg_block_h_south` (Tòa H) | Vùng 5 | `42.5 m × 16.8 m` | 4T | `15.2 m` | Greybox 1:1 |
| 12 | `bldg_north_westwing` (Cánh Tây Sân M) | Vùng 5 | `9.8 m × 49.2 m` | 3T | `11.2 m` | Greybox 1:1 |
| 13 | `bldg_north_eastwing_k` (Dãy K) | Vùng 5 | `14.9 m × 50.4 m` | 5T | `18.6 m` | Greybox 1:1 |
| 14 | `bldg_thth_colonial_mid` (Dãy cổ Pháp) | Vùng 6 | `44.8 m × 12.6 m` | 3T | `12.5 m` (mái ngói đỏ) | Greybox 1:1 |
| 15 | `bldg_block_j_thth` (Dãy J — THTH) | Vùng 6 | `11.4 m × 38.3 m` | 5T | `18.8 m` | Greybox 1:1 |
| 16 | `bldg_block_i` (Dãy I — Cực Bắc) | Vùng 6 | `51.0 m × 11.6 m` | 3T | `11.6 m` | Greybox 1:1 |

---

## 4. Đặc Tả Chi Tiết Map Phần Khởi Đầu — Vùng 1 (`X ∈ [-12, +152] m`, `Z ∈ [-54, +18] m`)

Mọi kích thước dưới đây đã được đối chiếu chéo từ ảnh/video thực tế (`7MIoOTSc2co`, `baCaKfIenMY`, `qePbhxra820`) theo mốc người cao `1.70 m` và xe Toyota Innova cao `1.795 m`:

### 4.1. Tuyến Phố & Vỉa Hè 280 An Dương Vương (`Z = 0.0..+18.0 m`)
- **Lòng đường An Dương Vương (`Z = +4.2..+18.0 m`):** 4 làn nhựa đường xám xanh ấm, vạch kẻ đường đứt khúc, **vạch qua đường trắng (zebra crosswalk)** ngay trước Cổng 2 (`X = 4.0..12.5 m`), mép lề sơn bó vỉa đỏ–trắng (`0.16 m` cao).
- **Vỉa hè (`Z = 0.0..+4.2 m`, rộng `4.2 m`):** Lát gạch bê tông `40×40 cm`, hàng **cây dầu cổ thụ (`18–24 m`)** cách đều `~9–10 m` trong bồn bê tông vuông `1.2×1.2 m` (đánh số thân cây trắng `#30`, `#28`...), lan can ống sắt đen cao `0.80 m` nối giữa các gốc cây phía Đông Cổng 2, **Trạm xe buýt ĐH Sư phạm** màu xanh dương gần Cổng 1 (`X ≈ 64 m`), biển xanh đỗ xe thu phí, **xe đẩy ăn vặt dù cam/xanh + bàn ghế nhựa đỏ + thùng đá xanh** sát góc Cổng 2 (`X ≈ 8.5 m`) và xe bánh tráng trộn bên Đông Cổng 2 (`X ≈ 20 m`).
- **Ngoại cảnh đệm 2 đầu (`X = -12..0 m` và `X = 141.2..156 m`):** Tiếp nối vỉa hè, cây phố, tiệm photo & đầu nhà lân cận phía Tây + **CN1 Trung tâm Ngoại ngữ** (mái vòm kem–xanh dương, biển `TRUNG TÂM NGOẠI NGỮ - PHÒNG GHI DANH`) ở góc Đông (`X = 136..146 m`) để camera **không bao giờ lộ vùng trống/void**!

### 4.2. Cổng Số 2 (Tây Nam — Điểm Spawn Khởi Đầu, `X = 11.0..17.0 m`, `Z = 0.0 m`)
- **Độ rộng thông thủy:** **`6.0 m`** (giữa 2 trụ cổng vuông `0.55×0.55 m`, tim trụ tại `X = 10.7 m` và `X = 17.3 m`).
- **2 trụ cổng chuẩn thực địa:** Đế ốp gạch thẻ đất nung (`1.0 m` cao) + thân trụ sắt rèn đen hoa văn hở (`2.2 m`) + mũ chóp & đèn cầu thủy tinh trắng (`0.45 m`, tổng cao `3.65 m`, phát sáng emissive về tối).
- **Cánh cổng sắt lùa đen (`2.5 m` cao):** Đang mở trượt về phía Đông sau trụ phải; phía trên mép Đông hàng rào có **giàn dây leo hoa sử quân tử phủ xanh rủ dài `~9 m`**.
- **Chốt bảo vệ & Nhà sách NXB (`X = 0.4..10.7 m`, `Z = 0.0..-12.3 m`):**
  - Chốt bảo vệ tường trắng (`4.2 m W × 3.2 m D × 3.0 m H`), chân ốp gạch thẻ đất nung `0.5 m`, cửa sổ song trắng, **tủ bảng tin kính viền xanh dương** mặt trước, trên nóc gắn **biển đỏ–trắng lớn (`cao tới 4.25 m`)**: *TRƯỜNG ĐH SƯ PHẠM TP.HCM — TRƯỜNG TRUNG HỌC THỰC HÀNH*.
  - Kề bên trái là tiệm **`PHOTOCOPY - IN MÀU`** và **Nhà sách & Giới thiệu sản phẩm NXB ĐHSP** (mái hiên xanh đậm, ghế nhựa đỏ).

### 4.3. Hàng Rào Mặt Tiền & Cổng Số 1 Lễ Tân (`X = 17.3..141.2 m`, `Z = 0.0 m`)
- **Hàng rào sắt rèn đen:** Chân tường gạch đất nung `0.60 m` + khung sắt rèn mũi giáo cao `1.90 m` (tổng **`2.50 m`**), chia khoang mỗi `3.8 m` bằng trụ sắt đen đèn cầu cao `3.4 m`, lót phía trong là hàng cây xanh cắt tỉa cao `1.8 m`.
- **Cổng số 1 (`X = 71.1..79.1 m`, tâm `75.12 m`):** Rộng thông thủy **`8.0 m`**, 2 cánh cổng sắt rèn đen cao **`2.7 m`** đang **đóng** (đúng thực tế ngày thường!), kẹp bởi 2 trụ cổng lớn cao **`4.0 m`** có bảng địa chỉ đá granite `280 An Dương Vương`.

### 4.4. Toàn Bộ Mặt Tiền Tòa Nhà A (`118.2 m`) & Sân Trước (`Z = 0.0..-40.6 m`)
- **Sân trước & Đường nhựa nội bộ (`Z = 0.0..-17.5 m`):**
  - **2 thảm cỏ chữ nhật đối xứng** phía Tây (`X = 20..68 m`) và phía Đông (`X = 83..133 m`), `Z = -0.8..-8.2 m`: bó vỉa trắng thấp `0.20 m`, viền cây chuỗi ngọc, cụm hoa đỏ/hồng, bonsai tỉa tròn, **Cột cờ Tổ quốc**, tiểu cảnh chữ nổi 3D **`I ♥ HCMUE`** (`X ≈ 86 m, Z ≈ -6.5 m`), **hàng cau vua cao `11–13 m`** điểm xuyết hài hòa.
  - **Trục đường nhựa chữ T:** Nhánh từ Cổng 1 vào chân bậc tam cấp (`8.0 m` rộng) giao với **đường nhựa chạy ngang trước mặt Nhà A** (`Z = -8.5..-16.5 m`, rộng `8.0 m`) nối liền từ Cổng 2 sang hết cánh Đông.
- **Bậc Tam Cấp Trung Tâm (`X = 67.0..84.0 m`, rộng `17.0 m`, `Z = -9.8..-17.5 m`):**
  - Dựng bậc đá 3D thực đi lên độ cao `Lầu 1` (`+4.15 m`) gồm **đúng 4 dải gạch đỏ đất nung** (mỗi dải rộng `1.6 m`) xen 3 khoảng đá trắng, tay vịn inox mảnh, 2 cây bóng mát tròn cao `10 m` ôm hai vai thang, và bảng **`CÁC NGÀNH ĐÀO TẠO (36 ngành)`** ở hiên trái.
- **Khối Kiến Trúc Tòa Nhà A (`X = 17.4..135.6 m`, sâu `24.3 m`, cao `25.5–27.2 m`):**
  - Chia đúng **7 phân đoạn đối xứng** khớp `118.2 m`:
    1. *Khối đầu Tây bo tròn (`17 m`, 4 nhịp cửa sổ)* — chữ **`A`** đen lớn trên tường tầng 2, **4 bậc đá granite đen + biển xanh `TRUNG TÂM THỂ THAO GIẢI TRÍ & SỨC KHỎE`** ở khoang cực Tây.
    2. *Khe kính cầu thang đứng cánh Tây (`3.5 m`, cao suốt 5 tầng).*
    3. *Cánh Tây chính (`24 m`, 6 nhịp cửa sổ + 4 cửa áp mái trắng).*
    4. *Sảnh Trung Tâm Tân Cổ Điển (`29 m`)* — **6 cột tròn lớn cao 4 tầng (`14.2 m`)**, 3 khung cửa kính vòm bán nguyệt lớn (cửa giữa cao rộng nhất vào Sảnh A), hàng chữ vàng đồng **`TRƯỜNG ĐẠI HỌC SƯ PHẠM THÀNH PHỐ HỒ CHÍ MINH`** trên dải Lầu 5, mái vòm cổ điển đỉnh `27.2 m`.
    5. *Cánh Đông chính (`24 m`, 6 nhịp cửa sổ + 4 cửa áp mái trắng).*
    6. *Khe kính cầu thang đứng cánh Đông (`3.5 m`).*
    7. *Khối đầu Đông bo tròn (`17 m`, 4 nhịp cửa sổ).*
  - *Mái kính vòm cong:* Chạy dọc tầng trệt đất nung (`#C87D5A`) cả 2 cánh, vươn ra `2.8 m`, cao thông thủy `3.45 m`, đỡ bằng công-xon sắt đen uốn chữ C.
  - *Mặt Bắc (sau Nhà A, `Z = -40.6 m`):* Hàng **cau vua formal** dọc lối xuyên Sảnh Trệt đất nung ra Bãi giữ xe trung tâm (kích hoạt shader Cutaway tự động khi người chơi vòng ra phía sau Nhà A!).

### 4.5. Trục Đường Tây Từ Cổng 2 Tới Trạm Quẹt Thẻ (`X = 0.0..17.4 m`, `Z = 0.0..-54.0 m`)
- Đường nhựa nội bộ rộng `6.5–8.0 m` chạy thẳng lên phía Bắc sát tường Tây có **mái tôn xanh dương**, **hàng cây hoàng nam dáng tháp**, dải công viên mini bên trái (**ghế đá VNPT**, bàn đá tròn, bồn cây), dẫn thẳng tới **Trạm quẹt thẻ xe mái giàn dây leo (`X = 13.0 m, Z = -48.0 m`)** — điểm chuyển tiếp tự nhiên sang Vùng 2 (Bãi xe `90×26 m`, Sảnh B & Căn tin Nhà C)!

---

## 5. HUD Kiểm Chứng Tỷ Lệ 1:1 (`F3`) & Kiến Trúc Harness Tự Động

### 5.1. Overlay Kiểm Chứng Trong Game (`F3` — Mặc Định ẨN)
Khi chơi bình thường: **0% HUD thừa** (đúng *Sea of Stars*). Khi bấm **`F3`**, hiện bảng nhỏ gọn ở góc trên-trái cho phép bạn tự kiểm chứng trực tiếp bằng mắt:
- Tọa độ thực tế trên khuôn viên: `X = 13.81 m | Y_campus = 0.00 m | Elev = 0.00 m`
- Vùng & mốc đang đứng: `Vùng 1 — Cổng số 2 (280 An Dương Vương)`
- Tốc độ tức thời: `1.40 m/s (WALK)` hoặc `3.40 m/s (JOG)`
- Chiều cao nhân vật xác nhận: `Player = 1.70 m (46 px @ 640×360)`
- **Bấm giờ quãng đường (`F4` Reset / Start Stopwatch):** Hiện `Dist = 61.31 m | Time = 43.8 s` để tự đi từ Cổng 2 sang Cổng 1 kiểm chứng ngay điều kiện `x` giây ngoài đời = `x` giây trong game!

### 5.2. Hợp Đồng Tự Động Hóa Của Bộ Harness (`tools/harness/`)
Mọi lần sửa map ở Chặng B đều phải chạy qua `python3 tools/harness/run_all.py` và đạt **100% PASS** ở cả 4 cổng:

| Cổng Harness | Script thực thi | Nội dung kiểm định bắt buộc |
| :--- | :--- | :--- |
| **Gate 1 — Asset 0-Mixel Audit** | `tools/pixel_pipeline/audit_assets.py` | 100% PNG đạt alpha nhị phân `0/255`, không vỡ lưới, Normal Map hướng `+Z` chuẩn đơn vị. |
| **Gate 2 — 1:1 Metric & Travel-Time Harness** | `tools/harness/metric_scale_harness.gd` (Godot headless) | Kiểm tra `player_height == 1.70 ± 0.01 m`, `camera.size == 9.375 ± 0.02 m`, `pitch == -45.0°`, mật độ texel sàn/tường/sprite lệch `≤ 1.0%`, kích thước `Block A == 118.2×24.3 m`, `Gate 2 == 6.0 m`, `Gate 1 == 8.0 m`, khoảng cách `Gate 2 ↔ Gate 1 == 61.31 m`, và **mô phỏng vật lý `CharacterBody3D` đi bộ thật** từ Cổng 2 → Cổng 1 xác nhận thời gian `43.79 s ± 1.5%` (đi bộ `1.40 m/s`) và `18.03 s ± 1.5%` (chạy `3.40 m/s`)! |
| **Gate 3 — Vulkan Screenshot Capture** | `tools/harness/capture_views.gd` (Godot RTX 4050 Vulkan) | Chụp trực tiếp buffer gốc **`640 × 360`** tại 6 góc chuẩn (Cổng 2 sáng, Mặt tiền Nhà A sáng, Cổng 1 & Bậc tam cấp, Trục Tây/Trạm thẻ, Hoàng hôn 17:00, Đêm 19:30). |
| **Gate 4 — Sea of Stars Visual Benchmark** | `tools/harness/visual_benchmark.py` | So sánh định lượng 10 chỉ số hình ảnh (độ sáng, cháy trắng `≤ 0.5%`, độ phẳng `≤ 0.52`, mật độ cụm pixel `≥ 0.24`, tỷ lệ `mid/hard ≥ 2.8`, tách nhiệt ấm–lạnh, 0% void) với tập frame gốc *Sea of Stars* + tự ghép **Contact Sheet Side-by-Side** để duyệt trực quan! |
