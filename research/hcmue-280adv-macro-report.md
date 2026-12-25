# Nghiên cứu Sơ đồ Thiết kế Macro: Khuôn viên HCMUE (280 An Dương Vương)

> **Mục tiêu:** Xây dựng nền tảng dữ liệu không gian chuẩn tỉ lệ thật (Macro) của **Trường Đại học Sư phạm Thành phố Hồ Chí Minh – Cơ sở 1** để làm bản đồ cho dự án game **2D Top-down / Tilemap (`hcmue-tale`)**, làm cơ sở chọn khu vực đào sâu Micro theo cốt truyện.
>
> **Nguồn dữ liệu đã đối chiếu (mới nhất tới 2025–2026):**
> - Hình học vector chuẩn mét từ **OpenStreetMap** (`way#140703173`, 16 khối công trình, 6 trục đường nội bộ, các công trình lân cận).
> - Kiểm chứng trực quan **Google Maps (Map + Vệ tinh 2D Top-down + Street View 2024 + 360° Photo Sphere trong sân trường)**.
> - Danh bạ chính thức từ **Sổ tay Sinh viên Khóa 51 (2025–2026)** (`SO_TAY_SINH_VIEN_K51.pdf`, tr. 195–222) và cổng thông tin `hcmue.edu.vn`.
> - Đối chiếu 6 sơ đồ trường: Sơ đồ chính thức `SoDoHCMUE.jpg`, sơ đồ phân khu UP 2026, sơ đồ Hội thao SV, sơ đồ CungHocVui, sơ đồ phòng học Trường THTH (2025–2026) và Đoàn–Hội.

---

## 1. Tổng quan Địa lý & Hình học Chữ L đặc trưng

- **Địa chỉ chính:** Số **280 An Dương Vương**, Phường Chợ Quán (Phường 4 cũ), Quận 5, TP. Hồ Chí Minh.
- **Địa chỉ cổng phụ:** Số **221 Nguyễn Văn Cừ**, Phường Chợ Quán, Quận 5, TP. Hồ Chí Minh.
- **Diện tích khuôn viên:** **30.596 m² (~3,06 ha)**.
- **Hình dạng & kích thước (đã xoay `22,32°` theo mặt tiền An Dương Vương):**
  - Hình **chữ L ngược** rất đặc trưng, bao quanh **phía Nam và phía Tây** của Trường ĐH Khoa học Tự nhiên (HCMUS – 227 Nguyễn Văn Cừ).
  - **Chân chữ L (phía Nam, giáp An Dương Vương & Nguyễn Văn Cừ):** Rộng ~`141–177 m` (Đông–Tây), sâu ~`137 m` (Nam–Bắc).
  - **Cán chữ L (phía Tây Bắc, chạy sâu lên cực Bắc):** Rộng ~`65 m` (Đông–Tây), kéo dài từ `Y = 137 m` tới `Y = 275 m`.
- **Cảnh báo ranh giới quan trọng (tránh nhầm khi làm map):**
  - Khoảng đất lõm ở góc Đông Bắc (`X = 61..177 m, Y = 137..258 m`) **thuộc ĐH Khoa học Tự nhiên (HCMUS)** (gồm Block A/B/C/E/F, Block I 11 tầng, Canteen KHTN). Khi xem Google Maps rất dễ nhầm các dãy này vào HCMUE nếu không lọc theo ranh OSM.

### Tứ cận xung quanh (Rất hữu ích cho phông nền / ngoại cảnh game)
| Hướng (theo trục bản đồ đã xoay) | Tiếp giáp trực tiếp |
|---|---|
| **Nam (Mặt tiền chính)** | Đường **An Dương Vương** → đối diện là **Trường ĐH Sài Gòn (SGU)**, Agribank, Hẻm 271 An Dương Vương |
| **Đông (Mặt phụ)** | Đường **Nguyễn Văn Cừ**, **Circle K**, **GS25 (219–221 NVC)** → đối diện là Bộ Công an phía Nam, Texas Chicken, khu ăn uống |
| **Đông Bắc (Phần lõm chữ L)** | **Trường ĐH Khoa học Tự nhiên (HCMUS – 227 NVC)** (chung tường rào dài phía sau Giảng đường D và cánh Đông Sân M) |
| **Tây Nam** | **Techcombank Q5**, FamilyMart, tiệm photocopy, **Trường TH Thực hành Sài Gòn**, chung cư The Everrich Infinity |
| **Tây Bắc** | **Hồ bơi Lam Sơn**, **Sân bóng đá & Nhà thi đấu Lam Sơn** |
| **Bắc (Tận cùng)** | **Trường THPT Chuyên Lê Hồng Phong** & **Hẻm 320 Trần Bình Trọng** |

---

## 2. Bản đồ Sơ đồ & Dữ liệu Đã Xuất

- **Bản vẽ sơ đồ chuẩn tỉ lệ mét (SVG):** [campus-macro-map.svg](file:///home/kimhoanglong/agent-collab/hcmue-tale/research/campus-macro-map.svg) — Vẽ chính xác 16 khối nhà, 6 trục đường nội bộ, 3 cổng, 5 khu sân/tiện ích, lưới 10m, hướng Bắc thật (`+22,3°`) và chú giải quy đổi Tilemap.
- **Dữ liệu có cấu trúc cho Game Engine (JSON):** [campus-macro-data.json](file:///home/kimhoanglong/agent-collab/hcmue-tale/research/campus-macro-data.json) — Chứa tọa độ đa giác chuẩn mét, bounding box, metadata 16 khối nhà và đồ thị chuyển cảnh (Zone Transition Graph).
- **Sơ đồ gốc chính thức của trường:** [SoDoHCMUE.jpg](file:///home/kimhoanglong/agent-collab/hcmue-tale/research/raw/SoDoHCMUE.jpg).

---

## 3. Hành trình "Từ Cổng Đến Mọi Ngóc Ngách" (6 Phân Khu Macro)

### A. Hệ thống 3 Cổng Ra Vào
1. **Cổng chính (Lễ tân / Đi bộ) — 280 An Dương Vương (`X ≈ 67,5m, Y = 0m`):**
   - Cổng sắt rèn đen rộng dưới hàng cây lớn vỉa hè, dẫn thẳng vào **sảnh vòm 6 cột** mặt tiền **Nhà A** mang hàng chữ vàng *"TRƯỜNG ĐẠI HỌC SƯ PHẠM THÀNH PHỐ HỒ CHÍ MINH"*.
2. **Cổng xe máy / Bãi giữ xe Tây — 280 An Dương Vương (`X ≈ 9,5m, Y = 0m`):**
   - Nằm ở góc Tây Nam, kẹp giữa **Nhà sách & Giới thiệu sản phẩm (NXB ĐHSP)** / Techcombank (bên trái) và đầu Tây Nhà A (bên phải).
   - Có biển hiệu *"TRƯỜNG ĐẠI HỌC SƯ PHẠM TP.HCM — TRƯỜNG TRUNG HỌC THỰC HÀNH"* cùng chốt dù bảo vệ. Đây là cửa ngõ chạy thẳng vào **Bãi giữ xe lớn phía Tây** và trục đường nội bộ Bắc–Nam xuyên suốt toàn trường.
3. **Cổng phụ — 221 Nguyễn Văn Cừ (`X ≈ 175m, Y ≈ 109m`):**
   - Hai trụ ốp đá nâu vàng có đèn trên đỉnh, gắn biển xanh **"221 NGUYỄN VĂN CỪ"**, cánh cổng sắt xanh đậm; phía Nam sát **Circle K / GS25**, phía Bắc sát **Nhà thi đấu TDTT** và bảng **Trung tâm BDVH / VP ghi danh TT Tin học 221 NVC**.
   - Mở thẳng vào trục đường nhựa Đông–Tây (`Y ≈ 108m`) phía sau Nhà C & Nhà B.

---

### B. Chi tiết 6 Phân Khu & 16 Khối Công Trình

#### Khu 1 — Mặt tiền 280 An Dương Vương & Tòa nhà A
*Không khí: Trang nghiêm, kiến trúc tân cổ điển, khu trung tâm hành chính.*

| # | Khối nhà | Diện tích sàn (OSM) | Số tầng | Kiến trúc & Công năng chính (Sổ tay K51 2025–2026) | Mức xác minh |
|---|---|---|---|---|---|
| **1** | **Nhà sách NXB ĐHSP & Chốt cổng Tây** (`way#1043358634`) | `129 m²` | 1–2 tầng | Biển xanh *"Nhà sách và Giới thiệu sản phẩm"*, kế chốt bảo vệ cổng xe máy Tây. | Đã xác minh |
| **2** | **Tòa nhà A** (`way#330262019`) | `2.050 m²` (`118×24 m`) | **6 tầng** (Trệt + Lầu 1–5) | Mặt tiền trắng xám tân cổ điển, mái mansard xanh đen, cửa sổ vòm, cầu thang bo cong; tầng trệt phía sân trong có hàng vòm đất nung.<br>• **Trệt:** VP Đoàn–Hội (`P.001`), TT Tin học (`P.004–005`), NXB (`P.007`), Trạm Y tế (`P.011`). Đầu Đông mặt tiền: CN1 Trung tâm Ngoại ngữ.<br>• **Lầu 1:** TT Hỗ trợ SV & Khởi nghiệp (`P.101`), Phòng Tổ chức–Hành chính (`P.104–105`), **Phòng Đào tạo** (`P.106–107`), **Phòng CTCT & HSSV** (`P.108–110`), Hợp tác Quốc tế (`P.111`), KHCN & Môi trường (`P.112`), NXB (`P.114`).<br>• **Lầu 2:** TT Phát triển kỹ năng SP (`P.201`), Phòng Khảo thí & ĐBCL (`P.202/206`), Kế hoạch–Tài chính (`P.205`), Thanh tra Đào tạo (`P.209`), NXB (`P.212`).<br>• **Lầu 3:** Khoa GD Đặc biệt (`P.301–302`), GD Mầm non (`P.306–307`), GD Tiểu học (`P.308–310`).<br>• **Lầu 4:** Khoa Tâm lý (`P.401–403`), Tiếng Nga (`P.405/407`), Tiếng Trung (`P.408/410–411`), Tiếng Pháp (`P.409/412`).<br>• **Lầu 5:** VP ETEP (`P.502`), Phòng CNTT (`P.503`); khu vực **Hội trường A**. | Đã xác minh |

---

#### Khu 2 — Trái tim trường: Sân Trung tâm, Sảnh B, Nhà C, Bãi xe Tây & Căn tin
*Không khí: Nhộn nhịp nhất trường — "hub" tập trung sinh viên, sự kiện CLB, ăn trưa và cầu nối trên cao.*

| # | Khối nhà / Không gian | Diện tích | Số tầng | Kiến trúc & Công năng chính | Mức xác minh |
|---|---|---|---|---|---|
| **3** | **Khối nối Nhà A – Nhà C** (`way#1085632350`) | `141 m²` | Thấp tầng | Khối đệm góc Đông nối phía sau Nhà A sang cạnh Nam Nhà C và mở xuống khu Căn tin. | Đã xác minh hình học |
| **4** | **Tòa nhà C** (`way#330262017`) | `1.274 m²` (`60×24 m`) | **7–10 tầng** | Mặt Đông bo cong bằng kính xanh lam rất đặc trưng, mái ngói đỏ gạch, hàng cột tầng trệt.<br>• **Trệt:** Phòng Quản trị – Thiết bị (`P.004–006` — quản lý giảng đường, thiết bị, căn tin, bãi xe).<br>• **Lầu 1:** Phòng Sau Đại học (`P.102–104`), Khoa GD Quốc phòng (`P.106/108`), VP Công đoàn.<br>• **Lầu 2–5:** Các phòng học lý thuyết (`C.xyy`).<br>• **Lầu 6:** Khoa Tiếng Hàn Quốc (`P.604/606`), Khoa Tiếng Nhật (`P.607/609`). | Đã xác minh |
| **5** | **Tòa nhà B (Sảnh B)** (`way#1085632346`) | `2.617 m²` (`96×32 m`) | **7 tầng** (Trệt/Sảnh B + Lầu 1–6) | **Tòa nhà lớn nhất trường**, mái bằng trắng, hành lang rộng, có **cầu nối trên cao nối thẳng sang Nhà C**.<br>• **Trệt:** **Sảnh B** (không gian sinh hoạt chung, bảng thông báo, tổ chức sự kiện CLB, thang máy).<br>• **Lầu 1–3:** Giảng đường, phòng học lý thuyết, phòng máy.<br>• **Lầu 4:** Khoa KHGD (`P.401–402`), Ngữ văn (`P.403`), Phòng họp/bảo vệ `B.404`, Địa lý (`P.407/410`), Lịch sử (`P.408–409`), GD Chính trị (`P.411`).<br>• **Lầu 5:** Khoa Sinh học (`P.501–502`), Toán–Tin (`P.503`), Vật lý (`P.504/509`), Hóa học (`P.505/508`), CNTT (`P.506–507`) & **Hội trường B** (lầu 5).<br>• **Lầu 6:** Trung tâm Ngoại ngữ (`P.601/602/608`), Khoa Tiếng Anh (`P.603/607`), phòng thi VSTEP. | Đã xác minh |
| — | **Sân Trung tâm** | `~2.400 m²` | Ngoài trời | Giữa Nhà A, B, C; lát gạch hoa văn đỏ–xám, hàng cọ & cây xanh cao, nơi tập trung sự kiện/CLB và một phần chỗ để xe. | Đã xác minh |
| — | **Bãi giữ xe lớn phía Tây** | `~2.600 m²` | Ngoài trời có tán cây | Chạy dọc cạnh Tây Nhà A & Nhà B (`X = 3..32m`), giờ cao điểm đổi tiết cực đông — chi tiết rất "đời" cho game! | Đã xác minh |
| — | **Sân Nhà C & Căn tin Sư phạm (Nhà Ăn)** | `~900 m²` | Trệt / sân | Góc Đông Nam sau cánh Đông Nhà A & phía Nam Nhà C (`X ≈ 130m, Y ≈ 21.5m`) — "thiên đường cứu đói" giá sinh viên. | Đã xác minh |

---

#### Khu 3 — Trục Đông, Cổng phụ 221 Nguyễn Văn Cừ & Nhà thi đấu TDTT
*Không khí: Năng động thể thao, lối đi tắt quen thuộc ra khu ăn vặt Nguyễn Văn Cừ.*

| # | Khối nhà | Diện tích | Số tầng | Kiến trúc & Công năng chính | Mức xác minh |
|---|---|---|---|---|---|
| **6** | **Nhà thi đấu TDTT** (`way#1042586773`) | `649 m²` (`32×21 m`, mở rộng ra mặt 221 NVC) | 2 tầng (mái tôn xanh đậm) | Góc Đông Bắc chân chữ L, ngay phía Bắc cổng phụ 221 NVC.<br>• Sân thi đấu cầu lông/bóng chuyền/GDTC trong nhà.<br>• **Tầng 1:** Văn phòng **Khoa Giáo dục Thể chất**.<br>• Mặt tiền 221 NVC có biển Trung tâm BDVH & Văn phòng ghi danh Trung tâm Tin học. | Đã xác minh |

---

#### Khu 4 — Dải Trung tâm–Bắc: Nhà G (Thư viện 7 tầng), Giảng đường D & Giảng đường 2
*Không khí: Chuyển từ nhộn nhịp sang tĩnh lặng học thuật; nằm dọc phía Bắc trục đường nhựa Đông–Tây (`Y = 108m`).*

| # | Khối nhà | Diện tích | Số tầng | Kiến trúc & Công năng chính | Mức xác minh |
|---|---|---|---|---|---|
| **7** | **Giảng đường D** (`way#1042586774`) | `499 m²` (`43×12 m`) | Nhiều tầng | Nằm giữa Thư viện (Nhà G) và Nhà thi đấu TDTT, lưng giáp sát căn tin ĐH KHTN. | Xác minh theo sơ đồ Macro |
| **8** | **Nhà G — Tòa nhà Thư viện & Nhà làm việc Giáo sư** (`way#1085632347`) | `345 m²` (`17×29 m`) | **7 tầng** (Lầu 1–7) | Nằm góc Tây Bắc sau Nhà B, dọc nhánh đường trung tâm `X = 75m`.<br>• **Lầu 1:** Quầy hướng dẫn, tủ gửi túi xách, khu triển lãm sách.<br>• **Lầu 2–3:** Phòng đọc & kho sách Tiếng Việt.<br>• **Lầu 4:** Sách ngoại văn, luận văn, luận án, từ điển, tạp chí KH.<br>• **Lầu 5:** Không gian văn hóa các nước & khu tự học.<br>• **Lầu 6:** Phòng học nhóm sinh viên.<br>• **Lầu 7:** Ban Giám đốc, phòng họp, nghiệp vụ/CNTT. | Xác minh theo sơ đồ Macro + K51 |
| **9** | **Giảng đường 2** (`way#1085632348`) | `665 m²` (`20×35,5 m`) | 2–4 tầng | OSM gắn nhãn `Lecture hall 2`, đứng ngay ngã tư đường nội bộ Tây và đường ngang 221 NVC — cửa ngõ lên cụm phía Bắc. | Xác minh OSM, cần kiểm tra Micro |
| **10** | **Khối phụ trợ giữa GĐ 2 & Nhà G** (`way#1184231460`) | `156 m²` (`8×20 m`) | 1–2 tầng | Khối nhỏ kẹp giữa Giảng đường 2 và Nhà G (kho / kỹ thuật / WC / nhà xe — cần đối chiếu Micro). | Cần đối chiếu Micro |

---

#### Khu 5 — Cán chữ L phía Bắc: Sân M (Sân bóng rổ) & Cụm Dãy H – K
*Không khí: Nắng gió, hành lang dài khép kín, đậm chất "ngóc ngách ít người biết" ở sâu trong trường.*

| # | Khối nhà / Không gian | Diện tích | Công năng & Ghi chú | Mức xác minh |
|---|---|---|---|---|
| **11** | **Khối ngang Nam cụm Bắc** (`way#1085632339`) | `651 m²` | Đóng mặt Nam của Sân M; thuộc cụm **Dãy H** (Tầng 1 P.103–105: **Tổ Giáo dục Nữ công** — học nấu ăn, làm bánh, cắt may, trang điểm!) & **Dãy K** (Phòng thí nghiệm). | Cần chốt chữ cái từng cánh ở pha Micro |
| **12** | **Cánh Tây ôm Sân M** (`way#1085632343`) | `448 m²` | Chạy dọc ranh Tây sát **Hồ bơi Lam Sơn & Nhà thi đấu Lam Sơn** (có thể nghe tiếng còi/bơi từ bên kia tường!). | Cần chốt chữ cái từng cánh ở pha Micro |
| **13** | **Cánh Đông ôm Sân M** (`way#1085632342`) | `582 m²` | Chạy dọc ranh Đông sát **Block F ĐH KHTN**. | Cần chốt chữ cái từng cánh ở pha Micro |
| — | **Sân M — Sân bóng rổ / Thể thao đa năng** | `~1.800 m²` | Sân sơn xanh đậm kẻ vạch bóng rổ, rợp cây xung quanh, kẹp giữa 4 dãy nhà cụm Bắc. | Đã xác minh |

---

#### Khu 6 — Cực Bắc: Trường Trung học Thực hành (Nhà J) & Khu I mái ngói đỏ
*Không khí: Cổ kính, yên ả, một "thế giới riêng" của học sinh cấp 3 THTH & phòng máy/phòng học Khu I.*

| # | Khối nhà / Không gian | Diện tích | Kiến trúc & Công năng chính | Mức xác minh |
|---|---|---|---|---|
| **14** | **Dãy ngang giữa Sân M & Sân cờ** (`way#1042586778`) | `512 m²` | Ngăn cách Sân M với sân cờ nội khu THTH – Khu I. | Cần chốt chữ cái H/J ở pha Micro |
| **15** | **Nhà J — Trường Trung học Thực hành ĐHSP** (`way#1085632340`) | `421 m²` | Văn phòng, Ban Giám hiệu, phòng giám thị & khối lớp 10–12 Trường THTH ĐHSP. | Đã xác minh |
| **16** | **Khu I (Dãy I)** (`way#1085632341`) | `550 m²` | **Kiến trúc mái ngói đỏ đất nung cổ điển** hình chữ L cùng Nhà J ôm khoảng sân xanh cực Bắc, lưng sát tường THPT Chuyên Lê Hồng Phong. Nơi đặt nhiều phòng học/phòng máy (VD: `I.102`). | Đã xác minh |

---

## 4. Gợi ý Quy hoạch Bản đồ cho Game 2D Top-Down (`hcmue-tale`)

Vì phong cách **Undertale / RPG Maker / Pokémon** cần nhịp di chuyển cuốn hút (tránh việc người chơi đi bộ quá lâu trên hành lang trống), mình đề xuất **không nhồi 182×275 mét vào một map khổng lồ 1:1**, mà chia theo kiến trúc **Overworld + Interior Scenes**:

1. **Nén tỉ lệ ngoài trời ~2:1 đến 3:1** (`1 tile 32px ≈ 2m–3m` thực tế):
   - Toàn khuôn viên ngoài trời chỉ còn khoảng **`65 × 95 tiles`**, hoặc chia làm **6 Scene nối tiếp mượt mà** (trùng khớp với 6 Khu Macro ở trên), mỗi scene khoảng `35–50 tiles` — cực hợp cảm giác bước qua từng màn hình của *Undertale*.
2. **Các "mỏ vàng" thiết kế Level & Storytelling từ cấu trúc thật của HCMUE:**
   - **Cầu nối trên cao Nhà B ↔ Nhà C:** Shortcut cực thú vị giúp người chơi băng từ khu khoa học (Nhà B) sang khu Hàn–Nhật/Sau ĐH (Nhà C) mà không phải xuống sân.
   - **Tòa nhà Thư viện 7 tầng (Nhà G):** Cấu trúc tự nhiên như một "tháp 7 tầng" với chủ đề mỗi tầng khác hẳn nhau (Tủ gửi đồ → Sách Việt → Ngoại văn/Luận văn → Văn hóa các nước → Phòng học nhóm → Tầng 7 Ban Giám đốc).
   - **Bãi giữ xe Tây giờ cao điểm:** Mini-game né xe/xếp hàng lấy thẻ xe.
   - **Tổ Giáo dục Nữ công (Nhà H, lầu 1):** Side-quest nấu ăn/làm bánh Âu/làm hoa giấy cực độc lạ chỉ HCMUE mới có!
   - **Ranh giới chữ L với ĐH KHTN & Hồ bơi Lam Sơn:** Các "tường biên" tự nhiên tạo easter egg (nhìn qua rào thấy sân ĐH KHTN, nghe tiếng hồ bơi Lam Sơn, đi cổng phụ 221 NVC ra Circle K / GS25 mua vật phẩm hồi máu!).

---

## 5. Điểm Mù Hiện Tại & Lộ Trình Đào Sâu Micro (Bước Tiếp Theo)

Các nguồn công khai đã giúp ta hoàn thiện **~90% bức tranh Macro chuẩn tỉ lệ mét**, nhưng vẫn còn **5 nhóm chi tiết nội bộ** cần bổ sung khi đi vào pha **Micro**:

1. **Phân định chính xác tên từng cánh trong Cụm Bắc (khối #11, #12, #13, #14):** Cụ thể tòa nào là **Dãy H**, tòa nào là **Dãy K**, và khối nhỏ **#10** (`way#1184231460`) là công trình gì.
2. **Mặt bằng bên trong từng tầng (Interior Floorplans):** Vị trí chính xác thang máy, cầu thang bộ, nhà vệ sinh từng tầng, số thứ tự phòng chạy từ trái sang phải hay phải sang trái ở Nhà A, B, C, G.
3. **Vị trí chính xác của Hội trường A** (trong Nhà A) và **mặt bằng Hội trường B** (lầu 5 Nhà B).
4. **Hành lang, góc khuất & tiểu cảnh đặc trưng:** Vị trí cây nước uống, máy bán hàng tự động, bảng tin, ghế đá, góc CLB hay tập nhảy/tập kịch ở Sảnh B, khu vực lối đi hẹp cạnh Căn tin Sân C.
5. **Trải nghiệm thực tế / cập nhật năm 2025–2026:** Nếu có phòng ban mới dời hoặc góc nào đang sửa chữa.

### Đề xuất cách làm Pha Micro tiếp theo
Bạn có thể chọn **1 hoặc 2 khu vực xuất hiện đầu tiên trong cốt truyện game** (ví dụ: **Khu 1: Cổng 280 ADV + Nhà A** hoặc **Khu 2: Sân trung tâm + Sảnh B + Căn tin**), sau đó mình sẽ:
- Khai thác sâu **ảnh 360° Photo Sphere trong sân trường** + **video Campus Tour HCMUE trên YouTube** (có thể dùng `yt-dlp` + `ffmpeg` trích frame từng lối đi/hành lang/sảnh nếu bạn muốn) để vẽ **bản vẽ Micro chi tiết từng phòng, từng cửa, từng vật thể**!
- Kết hợp thêm nhận xét / chỉnh sửa từ bạn (nếu bạn có quen biết khuôn viên trường) để khóa bản thiết kế 100% chuẩn trước khi dựng tilemap.
