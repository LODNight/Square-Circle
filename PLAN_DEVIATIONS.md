# Square & Circle — Nhật ký Sai lệch Kế hoạch (Plan Deviations)

> Tài liệu ghi nhận mọi sai khác, quyết định mặc định và giới hạn môi trường phát sinh trong quá trình thực hiện [`Square & Circle — Kế hoạch điều chỉnh cho Agent.md`](Square%20&%20Circle%20—%20Kế%20hoạch%20điều%20chỉnh%20cho%20Agent.md).

---

## 1. Các sai lệch đã ghi nhận

| Mã | Bước | Mơ hồ / Giới hạn gặp phải | Phương án đã chọn | Lý do |
| :--- | :---: | :--- | :--- | :--- |
| **D-S0-1** | **S0** | Working tree Phase 1–3 đã được commit và push sẵn lên `main` tại commit `b9d19da` trước khi bắt đầu S0 (không còn thay đổi chưa commit của code game). | Gắn tag `alpha-phase3-code-complete` trực tiếp tại commit `b9d19da`, sau đó tách nhánh `s0-audit` cho công việc cập nhật `.gitignore` và bộ tài liệu audit S0. | Bảo toàn đúng mốc Phase 3 trong lịch sử Git mà không tạo commit rỗng dư thừa; giữ sạch ranh giới giữa baseline code và nhánh `s0-audit`. |
| **D-S0-2** | **S0** | Biên dịch GameMaker bằng `Igor.exe` (`runtime-2024.14.4.268`) thành công 100% (`Square&Cirlce.win`, 0 lỗi, 0 warning), nhưng chạy `Runner.exe` bên trong sandbox bị hệ điều hành chặn với lỗi `Win32Exception (623) Illegal System DLL Relocation`, đồng thời chưa có bot hay harness test tự động chạy full 1 run Wave 1–20 + Endless ở S0. | Ghi nhận kết quả biên dịch sạch + kiểm kê tĩnh đầy đủ vào [`TEST_REPORT.md`](TEST_REPORT.md); đánh dấu test runtime Wave 1–20 + Endless đầy đủ sẽ chạy qua `Runner.exe` ngoài sandbox ngay khi có test harness ở S2 (hoặc kiểm tra thủ công bởi chủ dự án). | An toàn và trung thực với kết quả tool quan sát được; không tự giả lập hay bịa kết quả runtime khi `Runner.exe` chưa chạy thực tế. |
| **D-S0-3** | **S0** | Tệp đặc tả `Square & Circle — Kế hoạch điều chỉnh cho Agent.md` đang tồn tại dạng untracked trong thư mục gốc workspace. | Giữ nguyên tệp đặc tả ở trạng thái untracked trong thư mục gốc, không tự ý sửa hoặc đưa vào commit `s0-audit` nếu chưa được yêu cầu. | Tôn trọng nguyên tắc chỉ commit các đầu ra bắt buộc của bước S0 (`AUDIT_REPORT.md`, `PLAN_DEVIATIONS.md`, `TEST_REPORT.md`, `PROJECT_REPORT.md`, `.gitignore`). |
| **D-S1-1** | **S1** | Đổi tên thư mục dự án `Square&Cirlce` → `SquareCircle` là tùy chọn có nguy cơ phá liên kết đường dẫn mở project trong GameMaker IDE và nhiều liên kết tài liệu. | Hoãn đổi tên thư mục (`Defer`), giữ nguyên `Square&Cirlce` vì `Igor.exe` biên dịch bình thường với ký tự `&` khi bọc ngoặc kép. | Tránh phá vỡ cấu hình IDE / đường dẫn làm việc của chủ dự án khi không mang lại lợi ích kỹ thuật trực tiếp lúc này. |
| **D-S1-2** | **S1** | DoD S1 yêu cầu so sánh hành vi trên 3 seed cố định với S0, nhưng cơ chế gieo `global.run_seed` và bot tự động nằm ở **S2**, đồng thời `Runner.exe` bị chặn DLL relocation trong sandbox. | Thực hiện đối chiếu hồi quy 3 seed cố định ngay tại **S2** sau khi có `global.run_seed`, `scr_cosmetic_rand`, `scr_bot` và chạy `Runner.exe` ngoài sandbox. | Tách đúng thứ tự phụ thuộc của kế hoạch (S2 cung cấp công cụ gieo seed và chạy tự động). |
| **D-S2-1** | **S2** | `Igor.exe ... windows PackageZip` thất bại (`Reason Code - 0000002A` do giới hạn bản quyền GM Free), và `Runner.exe` không chạy được trong sandbox (Win32Exception 623). | Biên dịch bằng `Igor.exe ... windows Run` (tạo `.win` hợp lệ trong sandbox) rồi chạy `Runner.exe -game "...\Square&Cirlce.win" ...` ngoài sandbox để chạy `--run-tests` (8/8 PASS) và 400 lượt bot (0 STUCK). | Cho phép chạy kiểm thử tự động & soak test đầy đủ 100% mà không cần đóng gói Zip thương mại. |

---

## 2. Bảng quyết định mặc định áp dụng (Mục 9 — chờ chủ dự án duyệt ở S6)

| # | Vấn đề | Mặc định áp dụng | Ghi chú |
| :-: | :--- | :--- | :--- |
| 1 | Thua Boss là Game Over ngay | Giữ nguyên, thêm cờ `cfg.boss_fail_mode` (`"gameover"`) | Dễ đổi sang `"life"` ở S6 nếu số liệu bot yêu cầu |
| 2 | Variant cho rarity nào | Chỉ `EPIC` và `LEGENDARY` (`variant_rarities`) | Khớp 6 bộ sprite Variant hiện có trong kho art |
| 3 | Số level và số mốc Awakening | `level_max = 9`, `awaken_levels = [3, 6, 9]` | Triển khai ở S3 |
| 4 | Scale theo Act cộng thêm hay thay scale wave | **Cộng thêm** lên trên scale wave hiện có | Cần chủ dự án xác nhận lại ở S6 qua số liệu bot |
| 5 | EXP thừa khi Feed vượt Lv max | Cho phép, phần thừa mất và có cảnh báo xem trước | Nút Feed vô hiệu khi đã `Lv 9` |
| 6 | Hết quái và hết hero cùng tick | Tính là **thắng** | Áp dụng trong `scr_flow_check_wave_end()` ở S1 |
| 7 | Squad cap tăng khi đang có hero chờ | Tự đặt hero chờ vào ô mới, có banner thông báo | Áp dụng ở S1 trong `scr_actions.gml` |
| 8 | Mốc Squad Cap (`3, 6, 10, 14`) lệch mốc Act (`6, 11, 16`) | Giữ nguyên, xem lại ở S6 | Đánh giá bằng đường cong tử vong theo wave |
| 9 | Đổi tên thư mục `Square&Cirlce` | Tùy chọn cuối S1, commit riêng; hoàn tác nếu IDE lỗi | Nếu đổi sẽ cập nhật cả `tools/*.py` |
| 10 | Restart | Chuyển vào menu Pause | Triển khai ở S5 |
| 11 | Bot mô phỏng | Có làm (`scr_bot.gml`) | Triển khai ở S2 |
