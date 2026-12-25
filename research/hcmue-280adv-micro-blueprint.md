# Hồ sơ Thiết kế Micro Toàn Khuôn Viên HCMUE (280 An Dương Vương)

> **Phiên bản:** `v2.0 — Micro-Verified` (Chuẩn bị đầy đủ để dựng **Tilemap 2D Top-down** cho `hcmue-tale`).
> **Cơ sở dữ liệu đối chiếu:**
> - **Hình học chuẩn mét:** OpenStreetMap (`way#140703173`, `30.595 m² ≈ 3,06 ha`, xoay `22,32°` theo trục đường An Dương Vương).
> - **10 video thực tế (2019 – tháng 07/2026):** `7MIoOTSc2co` (POV Thư viện 07/2026), `I8OjBK4cL14` (Tổng quan Thư viện chính thức 06/2026), `2FzfF2Bevj4` (Vlog K51 03/2026), `baCaKfIenMY` (Tường Học Đường 04/2025), `qePbhxra820` (Trung Hiếu Võ 04/2023), `7tDYuOYQ_Ko` (Schannel 06/2020), `m1Z1IOwbeWU` (GoPro 06/2020), và 3 video chính thức của **Trường Trung học Thực hành ĐHSP** (`T3AXSK4ngrs`, `tCbj6-Al1hM`, `tAuQ2RYaYK8`).
> - **Tài liệu chính thức:** Sổ tay Sinh viên Khóa 51 (2025–2026, tr. 195–222), sơ đồ `SoDoHCMUE.jpg`, ảnh vệ tinh & Street View 2024.

---

## 1. Bộ Bản Vẽ & Dữ Liệu Đã Xuất (Sẵn sàng dùng cho Tiled / Godot / RPG Maker)

| Tài liệu | Công dụng chính |
|---|---|
| [campus-macro-map.svg](file:///home/kimhoanglong/agent-collab/hcmue-tale/research/campus-macro-map.svg) | **Bản đồ tổng thể chuẩn tỉ lệ mét (V2)** — Đã sửa toàn bộ vị trí/số tầng theo video 2025–2026, gạch chéo tím 2 khối ĐH KHTN xen ranh, gắn ghim Cây Bao Báp, Hẻm cây có độc, Trạm quẹt thẻ, Nhà tôn xanh & Căn tin THTH. |
| [micro-zone-1-2-abc-canteen.svg](file:///home/kimhoanglong/agent-collab/hcmue-tale/research/micro-zone-1-2-abc-canteen.svg) | **Sơ đồ Micro Khu 1–2:** Cổng 1 & 2 (280 ADV), Nhà sách NXB, Trạm quẹt thẻ xe, Bãi xe không mái che, Trệt & Sảnh A, Sảnh B tự học, Nhà B hành lang kép + Cầu vượt B↔C, Nhà C vòm kính bán nguyệt + Căn tin Sư phạm 4 khu. |
| [micro-zone-3-4-library-g-gym.svg](file:///home/kimhoanglong/agent-collab/hcmue-tale/research/micro-zone-3-4-library-g-gym.svg) | **Sơ đồ Micro Khu 3–4:** Cổng phụ 221 NVC, Nhà thi đấu TDTT (sàn đỏ nâu + khán đài 3 màu), Giảng đường D, Khối lõm ĐH KHTN + Hẻm *Cây thí nghiệm CÓ ĐỘC*, **Cây Bao Báp (1993)**, **Mặt bằng Trệt + Lầu 1 & Mặt cắt đứng đủ 11 tầng Tháp Thư viện Nhà G**. |
| [micro-zone-5-6-north-thth.svg](file:///home/kimhoanglong/agent-collab/hcmue-tale/research/micro-zone-5-6-north-thth.svg) | **Sơ đồ Micro Khu 5–6:** Tòa H (4T + thang sắt đen), **Sân M sơn xanh dương (2025–2026)** + nhà tôn xanh, Dãy K (4–5T), **Dãy cổ Pháp mái ngói đỏ 3T**, Hẻm mái che 1,5m, Sân cờ THTH (2 bảng rổ đối diện), **Dãy J 5T** (LED đỏ + trống trường), **Dãy I 3T** (`I.101`) & Căn tin nhỏ góc Tây Bắc (dù NESCAFÉ). |
| [campus-micro-data.json](file:///home/kimhoanglong/agent-collab/hcmue-tale/research/campus-micro-data.json) | **CSDL JSON đầy đủ:** Đa giác chuẩn mét của 16 khối công trình, số tầng thật, vị trí thang máy/cầu thang/WC, chiều đánh số phòng, bảng màu pixel-art (`palette`), 12 prop/ngóc ngách đặc trưng và kiến trúc chia 6 Scene cho game 2D. |

---

## 2. 9 Hiệu Chỉnh Lớn Khám Phá Từ Video Thực Tế (Không Có Trên Bản Đồ Mạng!)

1. **Tòa nhà G (Thư viện – Nhà làm việc Giáo sư) cao 11 TẦNG (`Trệt + Lầu 1–10`)**, không phải 7 tầng (`Lầu 1–7` là Thư viện, `Lầu 8` là Hội trường lớn, `Lầu 9–10` là Không gian làm việc Giáo sư).
2. **Phát hiện 2 khối nhà của ĐH Khoa học Tự nhiên (HCMUS) nằm xen sâu trong ranh OSM:** Khối `#9` (`way#1085632348`, 3 tầng vàng nhạt gạch bông gió — OSM ghi nhầm `Lecture hall 2`) và khối `#10` (`way#1184231460`, 2 tầng vàng nhạt gắn biển *Khoa Vật lý – Bộ môn Vật lý Hạt nhân, ĐH KHTN*) đều nằm sau hàng rào ngăn cách bên phải đường Tây!
3. **Vị trí chính xác của Cây Bao Báp (Angola 1993):** Đứng ngay cạnh **ram dốc lối vào mặt Tây Tòa nhà G (Thư viện)** (gần bồn nước bê tông cao) — truyền thuyết sinh viên bảo ôm/sờ cây sẽ có người yêu!
4. **Cổng số 1 vs. Cổng số 2 (280 An Dương Vương):** **Cổng số 1** (chính giữa Nhà A) **đóng ngày thường**, chỉ mở dịp lễ lớn (khai giảng, tốt nghiệp). Toàn bộ sinh viên đi học hằng ngày vào bằng **Cổng số 2** ở góc Tây Nam (bên cạnh nhà sách NXB & biển đỏ Trường THTH).
5. **Bãi giữ xe trung tâm 100% KHÔNG MÁI CHE:** Trải rộng ngay giữa sân Nhà A – Nhà B – Nhà C (`gạch con sâu xám`), lối vào phải qua **Trạm quẹt thẻ 2–3 làn mái giàn dây leo** rủ kín.
6. **Căn tin Sư phạm nằm ở TRỆT NHÀ C** với **quy trình mua phiếu 2 bước** (xem món → mua phiếu ở quầy/siêu thị → cầm phiếu ra đổi Kebab, Spaghetti, Chè, Cơm tấm) và **dùng chung với sinh viên ĐH KHTN & ĐH Sài Gòn**.
7. **Sân M đã được nâng cấp sơn XANH DƯƠNG tươi (2025–2026)**, có thêm **nhà tôn xanh lắp ghép** dọc mép Đông và dải cỏ đá bước dạo ngăn với mặt Bắc **Tòa H** (4 tầng trắng có cầu thang thoát hiểm sắt đen lộ thiên góc Đông).
8. **Dãy cổ Pháp 3 tầng tường vàng nghệ mái ngói đỏ là khối giữa (`way#1042586778`)** nằm kẹp giữa Sân M (Nam) và Sân cờ THTH (Bắc) — không phải dãy cực Bắc!
9. **Dãy J (`way#1085632340`) thực tế cao 5 TẦNG hiện đại** (có bảng LED chạy chữ đỏ + trống trường gỗ đỏ), còn **Dãy I cực Bắc (`way#1085632341`, biển `I.101`) là dãy 3 tầng hiện đại hóa** có bảng bóng rổ bắt thẳng lên mép ban công Lầu 1 và 1 **Căn tin mái ngói nhỏ (dù đỏ NESCAFÉ)** nép góc Tây Bắc!

---

## 3. Chi Tiết Thiết Kế Micro Từng Phân Khu (Từ Cổng Đến Mọi Ngóc Ngách)

### Khu 1: Mặt tiền 280 An Dương Vương & Tòa nhà A (6 tầng)
- **Vỉa hè & 2 Cổng phía Nam:**
  - *Ngoài Cổng số 2 (Tây Nam):* Xe đẩy ăn vặt dù cam → Quầy photo & Nhà sách giới thiệu sản phẩm (ghế nhựa đỏ) → Biển mặt phố đỏ–trắng *"TRƯỜNG ĐH SƯ PHẠM TP.HCM — TRƯỜNG TRUNG HỌC THỰC HÀNH"* → Cổng sắt lùa đen. Qua cổng: trái là chốt bảo vệ trắng + nhà tường xanh bạc hà có bảng tin; phải là đầu Tây Nhà A gắn chữ **`A`** lớn, mái kính vòm cong, 4 bậc lên *TT Thể thao Giải trí & Sức khỏe*.
  - *Ngoài Cổng số 1 (Giữa mặt tiền):* Trạm xe buýt ĐH Sư phạm, hàng rào sắt rèn đen, sân đậu ô tô, **bậc tam cấp lớn có 4 dải gạch đỏ**, tiểu cảnh 3D **`I ❤️ HCMUE`** + cây bonsai. Đối diện đường là **ĐH Sài Gòn (SGU)** & BIDV/Agribank.
  - *Góc Đông mặt tiền:* Phòng ghi danh **CN1 Trung tâm Ngoại ngữ ĐHSP**.
- **Bên trong Tòa nhà A (`Trệt + Lầu 1–5`):**
  - **Trệt** (sảnh vòm tường màu đất nung, mái kính khung sắt đen uốn phía Bắc nhìn ra hàng cau vua): Đi Tây → Đông lần lượt là `A002` → 5 bậc granite đen + ram xe lăn inox → **VP Đoàn–Hội (`P.001`)** → **NXB ĐHSP (`P.007`)** → **TT Tin học Thsp (`P.004–005`)** → **Trạm Y tế (`P.011`)** → **Agribank** → Sân tự học mở góc Đông (~6 bảng tin xanh–trắng).
  - **Lầu 1 (`Sảnh A`)**: Đại sảnh thông tầng lát gạch kem 60×60 với **hoa văn ngôi sao 8 cánh khổng lồ** chính giữa, cột tròn trắng đế nâu, ghế đá VNPT, hòm thư góp ý; hiên trái bên ngoài treo bảng **`CÁC NGÀNH ĐÀO TẠO` (36 ngành)**. Là trung tâm hành chính: TT HTSV (`101`), TC–HC (`104–105`), **Phòng Đào tạo (`106–107`)**, **CTCT&HSSV (`108–110`)**, HTQT (`111`), KHCN (`112`), quầy thu học phí kiểu quầy ngân hàng.
  - **Lõi thang giữa:** Đứng từ cửa trước nhìn vào → **Cầu thang bộ bên TRÁI** (chiếu nghỉ cửa kính vòng cung nhìn ra bãi xe & Nhà C), **2 thang máy bên PHẢI** (ốp gỗ/đá màu **đỏ đô**, biển tầng vuông xanh `1, 2, 3`).
  - **Lầu 2–5:** Hành lang **mở hướng Bắc** (1 bên phòng); phòng học **không máy lạnh** (4 quạt trần + 1 quạt tường, ghế gấp đệm xanh dương, kính dán decal ô vuông xanh ngọc). L3: GDĐB/GDMN/GDTH; L4: Tâm lý/Nga/Trung/Pháp; L5: Phòng CNTT (`503`) & **Hội trường A (`A.509`)**. WC cải tạo sạch hiện đại (bồn tiểu cảm ứng tự động).

---

### Khu 2: Bãi xe, Sảnh B, Nhà B (7 tầng), Nhà C (10 tầng) & Căn tin Sư phạm
- **Trục đường Tây & Bãi giữ xe:**
  - Chạy thẳng từ Cổng 2 lên Bắc dọc tường dây leo + **mái tôn xanh dương** + hàng cây hoàng nam (ô tô đậu dọc). Bên phải là **công viên nhỏ** (ghế đá VNPT, bàn đá tròn, chòi gỗ, cổng xếp inox).
  - Rẽ phải vào **Trạm quẹt thẻ xe** (mái tôn xanh phủ kín mành dây leo cúc tần Ấn Độ, 2–3 làn rào vàng–đen — nút cổ chai kẹt xe!) → mở ra **Bãi xe máy trung tâm khổng lồ KHÔNG CÓ MÁI CHE** kẹp giữa Nhà A, B, C.
- **Tòa nhà B (`Trệt Sảnh B + Lầu 1–6`, lớn nhất trường `2.617 m²`):**
  - **Sảnh B (Trệt):** Nền nâng cao ~45cm (2–3 bậc + ram xe lăn), thoáng gió 4 mặt; kê dày đặc **bàn dài mặt đỏ đô liền ghế** có **ổ điện** & **bình nước uống miễn phí**; có **tường cây giả**, **tủ AED/Sơ cứu**, màn hình Grab xanh trên cột, **máy bán nước Pepsi** ngay bên trái cầu thang.
  - **Lõi thang giữa:** **3 thang máy** (granite xám + **sọc ngang đỏ đô** + 2 TV hiển thị) + cầu thang bộ + ban công hóng gió ngồi bệt. Cuối hành lang Đông có cầu thang phụ granite đen và **Cầu vượt trên cao nối thẳng sang Nhà C** (tầng 3–5).
  - **Hành lang kép cực hiếm:** Vừa có **hành lang giữa kín** (gạch kem có ô vuông 2×2 xám đậm dọc tim), vừa có **ban công thoáng ngoài trời** (con tiện trắng + lam chắn nắng xám); phòng học mở cửa ra cả hai bên!
  - **Các tầng nổi bật:** L1 (`B.111`) & L3 (`B.302`) máy lạnh âm trần; L2 (`B.206`) phòng học chủ động **bàn lục giác 6 người + bảng kính 4 tường**; L4 6 khoa XH–GD; L5 5 khoa Tự nhiên (`Sinh → Lý → máy photocopy giữa hành lang → Hóa`, Toán–Tin, CNTT) + **Hội trường B** (cửa gỗ gụ, thảm đỏ, rèm xanh hoàng gia, màn LED lớn); L6 TT Ngoại ngữ, Tiếng Anh, phòng **`B.606`** (*biển "không tập văn nghệ, tụ tập, nằm ngủ"*) và **Co-Office cuối hành lang nhìn thẳng tháp Bitexco**!
- **Tòa nhà C (`Trệt Căn tin + Lầu 1–10`):**
  - **Đầu Đông — Vòm kính bán nguyệt xanh lam:** 2 cột tròn màu cam đất gắn quạt treo tường, **3 thang máy** trên tường phẳng (đá cam–xám), **Nhà vệ sinh (WC) ở góc trên-phải**, Lầu 1 kê bàn gỗ dài làm khu chờ.
  - **Cầu thang vào từ bãi xe:** Thang đá granite đen mở lớn uốn quanh 1 cột tròn cam đất (chân thang có bồn cây tròn).
  - **Hành lang kín & Quy tắc phòng:** Đầu mỗi tầng có **cửa xếp sắt màu kem** (`cửa xếp`). Đứng từ sảnh thang máy đi vào: **PHÒNG LẺ BÊN TRÁI (`603, 701, 705, 707, 1001`) — PHÒNG CHẴN BÊN PHẢI (`702, 704, 706, 1002`)**.
  - **Tầng nổi bật:** L1 Sau ĐH & GDQP; L3 **Phòng máy tính IT** chia vách ngăn trắng đánh số `11–25+` có tai nghe; L4 bảng tương tác cảm ứng; L5 ghế bành đỏ mận; L6 **KOICA (`C.603`)** có **kệ giày gỗ nhiều tầng** ngoài hành lang; L7 (`701–707`) bàn ghế gỗ vecni cổ điển / ghế tựa đỏ; L8–9 thường khóa; L10 **CREFAP (TT Tiếng Pháp)** quầy gỗ cong & hội trường sang trọng.
  - **Căn tin Sư phạm (Trệt Nhà C & Sân Nhà C):** Gồm 4 cụm liền kề — (1) Xe **Bánh mì Thổ Nhĩ Kỳ (Kebab)** + tượng đầu bếp hoạt hình (bắt mua phiếu trước); (2) **Cửa hàng tiện lợi** máy lạnh (ngoài cửa có **tủ gửi đồ 12 ngăn**); (3) **Quầy ăn nóng đổi phiếu** (Hủ tiếu, Bún gạo, Cơm tấm, **Spaghetti đặc trưng**, Quầy Chè, Bún thịt nướng, Trà đào); (4) **Hành lang ăn uống có mái** (cột tròn cam, bàn gỗ 4 chỗ) thông ra **Sân dù đỏ ngoài trời** (hay gặp **mèo trường** ngủ cạnh bồn gạch!).

---

### Khu 3 & 4: Cổng phụ 221 Nguyễn Văn Cừ, Nhà thi đấu TDTT, Giảng đường D, Khối ĐH KHTN & Tháp Thư viện Nhà G (11 tầng)
- **Cổng phụ 221 Nguyễn Văn Cừ:** Hai trụ ốp gạch nâu có đèn đỉnh, biển xanh `221 NGUYỄN VĂN CỪ`, cửa sắt xanh đậm; kẹp giữa **Circle K / GS25** (Nam) và **Nhà thi đấu TDTT** (Bắc), mở thẳng vào đường nhựa ngang `Y = 108m`.
- **Nhà thi đấu TDTT & VP Khoa GDTC:** Mái dàn thép tôn xanh đậm, cửa sắt hoa văn khung vàng kem; **mặt sân tổng hợp màu đỏ nâu** (3–4 sân cầu lông/bóng chuyền/pickleball, trụ bóng rổ di động bên trái, dãy bàn bóng bàn xanh sau cùng, ảnh Bác Hồ treo cao, bảng `I ♥ HCMUE`); **khán đài bê tông 3 màu ghế nhựa (Xanh–Đỏ–Vàng)**; tầng 1 là hành lang trên & VP Khoa GDTC. Bên ngoài có biển **`CẤM ĐỖ XE`** gắn giai thoại mất xe 2015.
- **Giảng đường D (`43m × 12m`, 3 tầng):** Bê tông lam chắn nắng ngang, lưng giáp sát Căn tin ĐH KHTN (*"ngõ giao thương"* giữa hai trường).
- **Khối lõm ĐH KHTN (`#9` & `#10`) & Hẻm cây có độc:** Phải giữ đúng hàng rào ngăn không cho người chơi đi vào tòa 3 tầng vàng nhạt & Lab 2 tầng *Vật lý Hạt nhân* của ĐH KHTN; con hẻm nhỏ sát Lab sang Nhà G có kệ **`"Cây thí nghiệm CÓ ĐỘC"`**.
- **Cây Bao Báp (`Adansonia digitata L.`, 1993):** Đứng ngay cạnh ram dốc mặt Tây Nhà G + tháp bồn nước bê tông (còn có bồn hoa đỏ + lan can trắng / rào lưới bảo vệ).
- **Tháp Thư viện Nhà G (11 tầng — Cấu trúc hoàn hảo như 1 dungeon/tháp khám phá!):**
  - *Mặt đứng:* Khung trắng, lam chắn nắng ngang màu đen, hoa gió tròn/vuông trắng góc Tây Bắc, hoa gió cam đất lõi giữa. Sau cửa hậu Trệt là hẻm 1–3m + hàng rào tôn xanh giáp ĐH KHTN.
  - *Trệt:* Sảnh mở + **Trạm trả sách 24/7** sát kính + 2 cổng xoay + 2 cầu thang mở đối xứng lên L1 + **2 thang máy sau** (đi thẳng L8–10).
  - *Lầu 1:* Cửa trượt tự động + Bảng danh bạ 11 tầng + **2 tấm cổng từ kính xanh** + Góc check-in **`I ❤️ HCMUE Library`** + **Quầy hướng dẫn chữ L quét thẻ SV** + **Phòng gửi đồ vách kính (150+ tủ sắt xám)** + cây nước uống.
  - *Lầu 2:* Sách Tiếng Việt (chỉ đọc tại chỗ, tối đa 2 cuốn) + **dãy máy PC tra cứu OPAC** + quầy bar cửa sổ.
  - *Lầu 3:* Sách Tiếng Việt (đọc & mượn về) + **Máy mượn trả tự động `SELF CHECK` RFID**.
  - *Lầu 4:* Sách Ngoại văn, Luận văn/Luận án bìa cứng (đọc tại chỗ), kệ tạp chí gỗ nghiêng.
  - *Lầu 5:* Bảng đề *Không gian văn hóa các nước*, nhưng thực tế (06/2026) là **khu tự học mở bàn gỗ bán nguyệt + ổ cắm sàn** (chờ dựng các góc văn hóa).
  - *Lầu 6:* **~7–8 phòng học nhóm vách kính** (`6.5, 6.6, 6.7...`, bàn 8–10 ghế, luật ≥5 người & đặt lịch online).
  - *Lầu 7:* Văn phòng Thư viện (chỉ nhân viên). *Lầu 8:* Hội trường lớn. *Lầu 9–10:* Không gian làm việc Giáo sư.

---

### Khu 5 & 6: Tòa H, Sân M Xanh Dương, Dãy K & Trường Trung học Thực hành (Dãy cổ Pháp, Dãy J 5T, Dãy I 3T)
- **Tòa H (`#11`, 4 tầng trắng):** Đầu Tây chắn trục đường mái tôn xanh có chữ **`H`** vàng lớn + biển **Trung tâm Tin học** (`PHÒNG MÁY TÍNH 04`); Tầng 1 đặt **Tổ Giáo dục Nữ công (`H.103–105`)**; mặt Nam nhìn ra bãi ô tô Nhà G có chòi bảo vệ xanh + **cầu thang thoát hiểm sắt đen lộ thiên góc Đông**; góc Tây Nam vang **nhạc Aerobic remix** cả ngày từ khu dân cư lân cận.
- **Sân M (`35m × 52m`) & 2 Cánh Đông–Tây:**
  - Mặt sân **sơn xanh dương tươi (2025–2026)** kẻ vạch bóng rổ/cầu lông/pickleball, tách khỏi mặt Bắc Tòa H bằng **dải cỏ xanh + đá bước dạo ~3m**.
  - *Mép Đông:* **Nhà tôn xanh dương lắp ghép** dài sát chân **Dãy K (`#13`, 4–5 tầng trắng, phòng thí nghiệm)**.
  - *Mép Tây:* **Cánh Tây (`#12`, 2–3 tầng trắng)** áp sát tường **Hồ bơi & Nhà thi đấu Lam Sơn**.
- **Dãy cổ Pháp mái ngói đỏ (`#14`, 3 tầng vàng nghệ):**
  - *Mặt Nam (nhìn ra Sân M):* Gắn chữ nổi lớn **`TRƯỜNG THPT THỰC HÀNH`**, sảnh vòm đón cong mái đỏ + **cây cổ thụ xòe tán khổng lồ**.
  - *Mặt Bắc (nhìn ra Sân cờ THTH):* Mái hiên ngói đỏ 3 tầng chống kèo sắt chéo, cửa lá sách gỗ xanh rêu, tủ kính **`BẢNG DANH DỰ`** & hàng ghế đá trắng.
- **Sân cờ THTH (`48m × 13m`) & 2 Khối bao quanh:**
  - Nối với Sân M qua **hẻm mái che hẹp ~1,5–2m** ở góc Tây Nam (giữa Dãy J & Dãy cổ Pháp).
  - Có **Cột cờ** ở giữa và **2 bảng bóng rổ đối diện nhau** (1 bảng bắt thẳng lên ban công Lầu 1 Dãy I, 1 trụ rổ di động bên Dãy cổ Pháp).
  - **Dãy J (`#15`, Tây, 5 tầng hiện đại):** Lõi thang nhô giữa gắn chữ **`J`** đen lớn, cửa sổ gạch kính mắt mèo Lầu 4, 5 bậc tam cấp trắng, **bảng LED chạy chữ đỏ**, **trống trường gỗ đỏ** đặt ngay hốc phải sảnh vào; gồm VP THTH (`LỊCH CÔNG TÁC`), Phòng Truyền thống, Phòng Giáo viên (**có cây đàn guitar acoustic dựng góc!**), Lab Vật lý (**cột điện thả từ trần xuống bàn**), Phòng Tin học.
  - **Dãy I (`#16`, Bắc, 3 tầng kem/vàng nhạt, biển `I.101`):** Lan can ống thép đan chữ X, bồn hoa gạch đỏ, ghế băng gỗ khung sắt đen; kẹp giữa góc Tây Bắc Dãy I & Dãy J là **Căn tin mái ngói nhỏ có dù đỏ NESCAFÉ** & ghế nhựa xanh — góc cuối cùng cực Bắc sát tường THPT Chuyên Lê Hồng Phong!

---

## 4. Phần Còn Lại Nhỏ (Đã Thu Hẹp Còn <5%) & Bước Tiếp Theo Cho Dự Án Game

Sau khi bóc tách 10 video + OSM + K51, gần như toàn bộ khung **Macro + Micro** từ cổng vào mọi ngóc ngách đã hoàn chỉnh (>95%). Chỉ còn **2 chi tiết siêu nhỏ** không thấy biển trực tiếp trên video:
1. Số phòng chi tiết từng cánh trong **Dãy K (cánh Đông Sân M)** và **cánh Tây Sân M** (đều là lớp học/phòng thí nghiệm nên có thể áp quy tắc đánh số chuẩn `K.101, K.102...` hoặc tùy biến theo cốt truyện).
2. Vị trí chính xác từng cửa phòng học trên tầng 1–3 **Nhà A** & **Giảng đường D** (nếu sau này cốt truyện cần vào phòng học cụ thể nào ở 2 dãy này, chỉ cần áp template phòng học chuẩn đã bóc tách ở trên).

### Bước tiếp theo gợi ý cho `hcmue-tale`
Bây giờ bạn đã có trọn bộ bản thiết kế khuôn viên **từ cổng đến mọi ngóc ngách**. Khi bạn sẵn sàng, ta có thể chuyển sang bước kế tiếp:
1. **Chọn Engine & Quy chuẩn Tilemap** (ví dụ: Godot 4 / Phaser / RPG Maker / Tiled `.tmj`, kích thước tile `16×16` hay `32×32`, tỉ lệ nén `2m/tile`) — mình có thể **tự động sinh file bản đồ Tiled `.tmj` / lưới collision ban đầu trực tiếp từ `campus-micro-data.json`**!
2. Hoặc bắt đầu **khai thác cốt truyện, nhân vật & chuỗi nhiệm vụ** dựa trên chính các không gian và lore thật của HCMUE (gợi ý: dùng `/grill-me` hoặc `/plan` nếu bạn muốn chốt toàn bộ thiết kế game trước khi code).
