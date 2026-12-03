# Square & Circle — Báo cáo Kiểm thử (Test Report)

> Tổng hợp kết quả biên dịch, test golden (`scr_debug_run_tests`), soak test bot và kịch bản kiểm thử thủ công qua từng bước **S0–S6**.

---

## 1. Step S0 — Baseline & Static Audit (`s0-audit`, tag `alpha-phase3-code-complete`)

### 1.1. Biên dịch GameMaker (`Igor.exe`)

- **Lệnh kiểm thử:** `Igor.exe -j=8 -t=15 --wt=2 --project="Square&Cirlce\Square&Cirlce.yyp" --rp="...\runtime-2024.14.4.268" --runtime=VM --config=Default ... windows Run`
- **Kết quả biên dịch:** **PASS** — `0 errors`, `0 warnings`, `0 CC empty`, `0 empty events`.
- **Thời gian Asset Compiler:** `3037.2191 ms`
- **Thống kê đầu ra (`Square&Cirlce.win`):**
  - `sp=146, au=0, bk=0, pt=0, sc=218, sh=0, fo=4, tl=0, ob=12, ro=1, da=0, ex=0, ma=6`
  - Texture Groups sinh ra: `Default` (`default_0.yytex`), `tg_heroes_low` (`tg_heroes_low_0.yytex`), `tg_heroes_high` (`tg_heroes_high_0.yytex`), và fallback texture.

### 1.2. Quét tĩnh mã nguồn & tài nguyên (Python Static Scan)

- **Kết quả:** **PASS** — Đã kiểm kê toàn bộ `34` file `.gml`, `59` function, `23` biến `global.*`, `5` enum (`25` thành viên), `12` khóa `global.cfg`, `108` khóa `scr_loc`, `146` sprite (`126/126` hero sprite khớp `global.hero_sprite_db`), `12` object, `4` font, `1` room (`rm_lv1`), `0` dynamic string refs.
- Chi tiết toàn bộ phát hiện **A1–E7** được ghi tại [`AUDIT_REPORT.md`](AUDIT_REPORT.md).

### 1.3. Chạy thử Runtime (`Runner.exe`)

- **Kết quả:** **BLOCKED trong sandbox** — `Igor.exe` biên dịch xong `Square&Cirlce.win`, nhưng khi khởi chạy `Runner.exe` trong sandbox gặp lỗi hệ thống Windows `System.ComponentModel.Win32Exception (623): Illegal System DLL Relocation`.
- **Hướng xử lý:** Đã ghi nhận vào [`PLAN_DEVIATIONS.md`](PLAN_DEVIATIONS.md) (`D-S0-2`); việc chạy thử `Runner.exe` ngoài sandbox và test tự động 1 run Wave 1–20 + Endless sẽ được kích hoạt cùng hạ tầng bot/test từ bước S2.

---

## 2. Step S1 — Dọn code thừa, Sửa P0/P1 & Tách `scr_flow` / `scr_actions` (`s1-cleanup`)

### 2.1. Biên dịch GameMaker (`Igor.exe`) sau từng commit

| Commit | Mô tả | Thời gian Compile | Tài nguyên đầu ra (`Stats : GMA`) | Kết quả |
| :--- | :--- | :---: | :--- | :---: |
| `1aabb56` | `S1: chore: remove dead code` | `871.3 ms` | `sp=133, sc=217, fo=3, ob=11, ro=1` | **PASS** (0 lỗi, 0 warning) |
| `a99ecc0` | `S1: fix P0/P1 audit findings, add scr_flow, extract combat constants` | `740.4 ms` | `sp=133, sc=225, fo=3, ob=11, ro=1` | **PASS** (0 lỗi, 0 warning) |
| `6591f3c` | `S1: extract scr_actions.gml for unified player and bot actions` | `812.7 ms` | `sp=133, sc=300, fo=3, ob=11, ro=1` | **PASS** (0 lỗi, 0 warning) |

### 2.2. Quét tĩnh sau S1 (Python Static Scan)

- **Kết quả:** **PASS**
  - Tổng tài nguyên `.yyp`: **161** (`133` sprites, `11` objects, `13` scripts, `3` fonts, `1` room `rm_lv1`).
  - `36` file GML, `77` hàm (`0` hàm thừa), `105` khóa `scr_loc` (`0` khóa thừa), `0` non-hero sprite thừa, `0` object thừa, `0` font thừa, `126/126` hero sprite hợp lệ.
- **Lưu ý runtime:** Tương tự S0, chạy `Runner.exe` trong sandbox vẫn bị lỗi Windows `Win32Exception (623)`; hồi quy 3 seed cố định được xếp lịch tại S2 (`D-S1-2`).

---

## 3. Các bước tiếp theo (Chờ thực hiện)

- [x] **S1 (Build & Static Audit):** 3/3 commit biên dịch sạch 0 lỗi/0 warning, quét tĩnh đạt 0 tài nguyên/hàm thừa *(hồi quy 3 seed chuyển sang S2 theo `D-S1-2`)*.
- [ ] **S2:** Test tính xác định cùng seed, hồi quy 3 seed, parse 100% `runs.jsonl`, soak bot 200+ run không `STUCK`, xuất `BALANCE_BASELINE.md`.
- [ ] **S3:** Toàn bộ test golden mục 5.9 (`scr_debug_run_tests()`), grep `star` = `0`, soak bot 300 run.
- [ ] **S4:** Bảng stat quái wave `1, 5, 6, 10, 11, 16, 20` khớp công thức mục 6.4, soak bot 300 run.
- [ ] **S5:** Ma trận ảnh chụp `docs/ui_matrix/` đa độ phân giải (`1280x720` đến `3440x1440`), test click tự động vùng đăng ký `ui_register`.
- [ ] **S6:** Regression cuối (`scr_debug_run_tests()`, soak 300 run, kịch bản thủ công 15 bước), `BALANCE_AFTER.md`, tag `alpha-v2`.
