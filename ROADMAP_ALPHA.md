# Square & Circle — Lộ trình Bản Build Nội bộ (Alpha / Vertical Slice)

> Phiên bản rút gọn của [`ROADMAP_AND_RISKS.md`](ROADMAP_AND_RISKS.md) cho giai đoạn chưa đưa ra thị trường.  
> **Mục tiêu:** Một bản build nội bộ chơi được, vui, ổn định và dễ mở rộng. Các hạng mục thương mại (Steam, demo, marketing) và phần art đồ sộ được hoãn lại cho tới khi game chứng minh được độ vui.

---

## 1. Nguyên tắc phạm vi

| Mức độ | Hạng mục |
| :--- | :--- |
| **Giữ (bắt buộc)** | Sửa soft-lock, công thức giáp, bug AI/combat; Squad Cap; Display resize/fullscreen chuẩn tọa độ; `sim_speed`; dữ liệu hero/enemy/skill/loc định nghĩa bằng data; telemetry; playtest nội bộ |
| **Giữ ở mức tối thiểu** | Menu đơn giản, Pause, tốc độ `1x/2x/3x`, save `best_wave`, âm thanh tạm, art một phần |
| **Hoãn** | Import đủ 42 hero + 42 VFX, 5–6 enemy + 3 boss, Compendium đầy đủ, đa ngôn ngữ hoàn chỉnh, onboarding, juice nặng, tối ưu sâu |
| **Bỏ (tạm thời)** | Trang Steam, wishlist, demo, marketing, Steamworks, achievement, kế hoạch hậu ra mắt, khai báo nền tảng |

> [!NOTE]
> **Quy tắc:** Chỉ làm sớm những thứ **rẻ nếu làm bây giờ, đắt nếu sửa sau** (kiến trúc dữ liệu, `sim_speed`, bảng `global.loc`, `save_version`).

---

## 2. Tổng quan lộ trình

```mermaid
flowchart LR
    P0["Phase 0\nNền tảng & Chốt quyết định\n(0,5–1 ngày)"] --> P1["Phase 1\nỔn định lõi\n(2–3 ngày)"]
    P1 --> GA{{"Gate A\nCore loop có vui?"}}
    GA --> P2["Phase 2\nSkill, Synergy, Relic, Variant\n(3–5 ngày)"]
    P2 --> GB{{"Gate B\nCó 3+ hướng build?"}}
    GB --> P3["Phase 3\nArt một phần\n(2–4 ngày)"]
    P3 --> P4["Phase 4\nVỏ sản phẩm tối thiểu\n(2–3 ngày)"]
    P4 --> P5["Phase 5\nCân bằng & Ổn định\n(2–3 ngày)"]
```

> [!NOTE]
> Tổng khoảng **10–15 ngày làm việc** nếu làm một mình. **Phase 2–3** dễ trượt nhất; nên cộng thêm **20–30% đệm**.

---

## 3. Quyết định thiết kế đã chốt (Phase 0)

| Hạng mục | Quyết định đã chốt | Ghi chú triển khai |
| :--- | :--- | :--- |
| **Squad Cap** | Khởi đầu **4 slot**, tự mở thêm `+1` slot ở các mốc **Wave 3, 6, 10, 14** (tối đa 8 slot tự nhiên) + Relic **Extra Seat** | Ép người chơi cân nhắc giữa **Place** và **Feed (Star Up)**, tránh spam vô hạn |
| **Mở khóa Variant (`Knight`, `Heavy Armor`, `Mercenary`)** | **Thăng hạng (Ascend)** khi Hero bậc **Epic / Legendary** đạt mốc **3★** | Tái sử dụng hệ thống Star Up hiện có thành mốc tiến hóa rõ rệt |
| **Win Condition & Độ dài run** | Thắng ở **Boss Wave 20**, sau đó mở tiếp **Endless Mode**; độ dài 1 run mục tiêu **20–30 phút** | Có điểm kết thúc rõ ràng để test & cân bằng đường cong sức mạnh |
| **Ngôn ngữ** | **Tiếng Anh (EN)** làm ngôn ngữ gốc, bọc toàn bộ UI text qua bảng `global.loc` ngay từ Phase 1 | Giữ `fnt_*` ASCII gọn nhẹ ở Alpha, sẵn sàng thêm Tiếng Việt sau Gate B |

---

## 4. Chi tiết từng Phase

### Phase 0: Nền tảng & Chốt quyết định (0,5–1 ngày) — Đã hoàn thành
**Mục tiêu:** Có điểm khởi đầu sạch và chốt các quyết định ảnh hưởng kiến trúc.

- [x] **Git & backup:**
  - [x] Thêm [`.gitignore`](.gitignore) (bỏ qua `art/`, `backups/`, file tạm GM2/OS), commit mốc sạch, tag `alpha-start`.
  - [x] Backup `art/` cục bộ tại `backups/art_alpha_start.zip` (vì kho art có hơn 3.600 file nhị phân).
- [x] **Quick win:** Đặt `"option_windows_interpolate_pixels": false` trong [`options_windows.yy`](Square&Cirlce/options/windows/options_windows.yy) để pixel art sắc nét.
- [x] **Chốt quyết định thiết kế:**
  - [x] Squad Cap: 4 slot đầu game, +1 tại Wave 3/6/10/14 + Relic *Extra Seat*.
  - [x] Cách mở khóa Variant (`Knight`, `Heavy Armor`, `Mercenary`): Ascend khi Hero Epic/Legendary đạt 3★.
  - [x] Win condition: Thắng tại Boss Wave 20 → mở Endless Mode; độ dài run mục tiêu 20–30 phút.
  - [x] Ngôn ngữ: Tiếng Anh (EN) gốc, toàn bộ UI text đi qua bảng `global.loc` ngay từ Phase 1.

> [!TIP]
> **Tiêu chí xong Phase 0:** Repo sạch, có tag mốc `alpha-start`, 4 quyết định được ghi lại thành văn bản.

---

### Phase 1: Ổn định lõi (2–3 ngày) — Đã xong phần code (Chờ playtest Gate A)
**Mục tiêu:** Không còn soft-lock, combat/AI đúng, hiển thị/click chuẩn cho người chơi thử, có công cụ đo để cân bằng.

- [x] **Chống soft-lock & kinh tế:**
  - [x] Thêm **Squad Cap** theo quyết định Phase 0 (4 slot khởi đầu, tự mở ở Wave 3/6/10/14).
  - [x] Nút **Surrender / Restart** trong `PREP` và `COMBAT` (bấm 2 lần xác nhận).
  - [x] Chặn bán hero cuối cùng khi không đủ vàng roll, và cấp free **Rescue Roll** tối đa 2 lần mỗi run khi `squad == 0` và thiếu vàng.
  - [x] Vàng *"comeback"* (`+10g`) khi mất 1 mạng ở wave thường, và mốc **Victory** tại Boss Wave 20 kèm nút chuyển sang **Endless Mode**.
- [x] **Display cho Gate A (kéo sớm từ Phase 4):**
  - [x] Bật `option_windows_allow_fullscreen_switching = true` và `option_windows_resize_window = true` trong [`options_windows.yy`](Square&Cirlce/options/windows/options_windows.yy).
  - [x] Thiết lập `scr_display_init()` / `scr_display_sync_gui()` (`display_set_gui_maximize` bám theo `application_get_position()`) để người test trên màn 1366x768 (có taskbar) hoặc 2K/4K không bị che HUD hay lệch chuột World/GUI (`F11` / `Alt+Enter`).
- [x] **Sửa combat & AI (chi tiết trong [`ROADMAP_AND_RISKS.md`](ROADMAP_AND_RISKS.md)):**
  - [x] Công thức giáp diminishing returns:
    $$\text{dmg} = \max\left(1,\ \text{round}\left(\text{atk} \cdot \text{mult} \cdot \frac{100}{100 + \text{def}} \cdot \text{rand}(0.9..1.1)\right)\right)$$
    Ghi chú bảng mục tiêu TTK cho Tank theo wave ngay trong [`src_combat_logic.gml`](Square&Cirlce/scripts/src_combat_logic/src_combat_logic.gml).
  - [x] Cập nhật [`unit_function.gml`](Square&Cirlce/scripts/unit_function/unit_function.gml): dùng `spr_run` khi `UNIT_STATE.MOVE`; Support recheck đồng minh khi đang `ATTACK`; giới hạn mục tiêu Assassin (`x <= 1260`, ưu tiên Summoner); thống nhất phép đo tầm đánh (`point_distance` trừ bán kính); scale rắn do `obj_e_dark_sm` gọi theo wave và sửa `image_yscale = 0.4`.
  - [x] Cập nhật [`src_combat_logic.gml`](Square&Cirlce/scripts/src_combat_logic/src_combat_logic.gml): floating text `"DODGE"`; AoE đọc `target_type` thay vì hardcode `obj_enemy_unit`.
- [x] **`sim_speed` & `global.loc` (làm ngay, không để cuối):**
  - [x] Tách timer/movement khỏi frame-rate cứng, hỗ trợ `repeat(sim_speed)` (`1x / 2x / 3x`, nút HUD + phím `F`) cho logic combat.
  - [x] Tạo bảng `global.loc` trong [`scr_loc.gml`](Square&Cirlce/scripts/scr_loc/scr_loc.gml) cho toàn bộ chuỗi UI EN trong `obj_controller` / `obj_unit_parent` / `scr_ui_tabletop` / `src_combat_logic`.
- [x] **Xác suất `3d6` & telemetry:**
  - [x] Bảng xác suất thực tế hiện tại trong [`scr_dice_system.gml`](Square&Cirlce/scripts/scr_dice_system/scr_dice_system.gml) (tổng 216 tổ hợp):

| Rarity | Tổng `3d6` | Số tổ hợp (/216) | Xác suất |
| :--- | :---: | :---: | :---: |
| Common | 3–8 | 56 | **25.9%** |
| Uncommon | 9–11 | 79 | **36.6%** |
| Rare | 12–13 | 46 | **21.3%** |
| Epic | 14–15 | 25 | **11.6%** |
| Legendary | 16–17 | 9 | **4.2%** |
| Mystic | 18 | 1 | **0.46%** |

  - [x] Cơ chế bảo hiểm xui (pity): đảm bảo Epic+ sau 10 lần roll liên tiếp chưa ra Epic+.
  - [x] Ghi log mỗi run ra file `working_directory + "telemetry/runs.jsonl"` qua [`scr_telemetry.gml`](Square&Cirlce/scripts/scr_telemetry/scr_telemetry.gml): wave đạt được, vàng, số roll, rarity ra, đội hình.
- [x] **Dọn legacy (đúng thứ tự tránh lỗi compile):**
  - [x] Gỡ `obj_spawner` khỏi `rm_lv1`, xóa `src_spawner_manager`.
  - [x] Gỡ toàn bộ tham chiếu `obj_tower_player` / `obj_tower_enemy` trong `scr_wave_system.gml`, `unit_function.gml`, `src_combat_logic.gml`, `obj_controller/Create_0.gml` trước khi xóa objects `obj_tower_*`.
  - [x] Chỉ xóa *objects* `obj_a_h_*`; **giữ lại sprites `spr_a_h_*`** để làm placeholder cho Phase 1–2.
  - [x] Sửa `option_windows_display_name` thành `"Square & Circle"`.

> [!TIP]
> **Tiêu chí xong Phase 1:** Chơi 10 wave liên tiếp không soft-lock, Tank cao bậc không bất tử, Support heal đúng khi đang đánh, resize/fullscreen click chuột chuẩn, log run được ghi đầy đủ.

> [!IMPORTANT]
> **Gate A — Kiểm tra Core Loop:** Cho 3–5 người chơi thử (không hướng dẫn).  
> **Câu hỏi:** Vòng lặp *Roll → Place/Feed → Combat* có vui không, và quyết định *Place vs Feed* có thật sự tạo lựa chọn khó không? Nếu chưa, sửa tại đây trước khi làm tiếp.

---

### Phase 2: Chiều sâu chiến thuật (3–5 ngày) — Đã xong phần code (Chờ playtest Gate B)
**Mục tiêu:** Biến game từ "đua stat" thành auto-battler có build.

- [x] **Hệ thống Skill tối thiểu & Mana/Shield/Status:** Mỗi role 1 kỹ năng chủ động trong [`scr_tactics.gml`](Square&Cirlce/scripts/scr_tactics/scr_tactics.gml) (kèm thanh Mana và lớp Khiên/Status trên unit):
  - *Warrior*: Whirlwind Cleave (chém lan).
  - *Tank*: Iron Bastion (khiên %HP + khiêu khích Taunt).
  - *Assassin*: Shadow Step (lướt tới tuyến sau + Crit).
  - *Mage*: Arcane Frost Nova (AoE kèm Slow + Burn).
  - *Archer*: Piercing Volley (bắn 3 mục tiêu xuyên 35% giáp).
  - *Support*: Sanctuary Hymn (hồi máu 2 đồng minh + Haste +30% tốc đánh).
- [x] **Synergy & Relic:**
  - [x] 5 Synergy đội hình (`Iron Wall`, `Blade Fury`, `Arcane Surge`, `Swift Hunt`, `Vanguard Unity`) hiển thị kèm hover tooltip trên góc trái HUD.
  - [x] 6 Relic độc nhất + 3 Relic Endless sau Boss Wave (`Extra Seat`, `Loaded Die`, `Merchant's Ledger`, `Vampiric Seal`, `Arcane Hourglass`, `Commander's Seal`, ...) qua màn chọn 1/3 (`RELIC_CHOICE`).
- [x] **Variant:** Kết nối đầy đủ 3 nhánh (`Knight`, `Heavy Armor`, `Mercenary`) khi Hero Epic/Legendary đạt 3★ (cộng thêm chỉ số & nâng cấp kỹ năng riêng: *Royal Judgment*, *Juggernaut Aegis*, *Executioner's Mark*).
- [x] **Data-driven:** Hero, enemy, skill, variant, synergy, relic định nghĩa trong [`scr_game_data.gml`](Square&Cirlce/scripts/scr_game_data/scr_game_data.gml) và [`scr_tactics.gml`](Square&Cirlce/scripts/scr_tactics/scr_tactics.gml).

> [!TIP]
> **Tiêu chí xong Phase 2:** Có ít nhất 3 hướng build rõ rệt và người chơi chọn khác nhau.

> [!IMPORTANT]
> **Gate B — Kiểm tra Chiều sâu Build:** Nếu chưa có 3 hướng build rõ rệt, chỉnh thiết kế ở đây thay vì làm thêm art.

---

### Phase 3: Art một phần (2–4 ngày) — Đã xong phần code & placeholder hình khối
**Mục tiêu:** Kiểm chứng pipeline import và hiệu năng, chưa cần hoàn thiện toàn bộ roster.

- [x] **Script import tự động:** Sinh sprite `.yy` + cập nhật `.yyp` (`128x128`, origin `[64, 88]`, FPS `6/12/12`) qua [`tools/import_hero_sprites.py`](tools/import_hero_sprites.py) cho **toàn bộ 42 Hero** (6 Common + 30 Tier + 6 Variant = 126 sprites / 672 frames); phần VFX dùng hình học sạch qua `obj_vfx` cho bản Alpha.
- [x] **Chia Texture Groups:** Đã tách `tg_heroes_low` và `tg_heroes_high` cho 42 hero (`Default` cho UI/enemies).
- [x] **Bảng tra cứu sprite:** `(role, rarity, variant) -> { spr_idle, spr_run, spr_attack }` trong `scr_game_data.gml` kèm cơ chế Ascend Variant ở 3★.
- [x] **VFX & Projectile:** Tạo `obj_vfx` (`slash`, `impact`, `arcane`, `heal`, `boss_slam`, `ring`) + `obj_projectile` (`arrow`, `orb`, `heal`, `dark_bolt`) cho Archer, Mage, Support, Goblin Archer, Dark Summoner & Dread Overlord.
- [x] **Enemy & Boss:** Mở rộng lên 5 loại quái + 2 Boss (`Goblin Archer`, `Orc Brute`, `Iron Warlord`, `Dread Overlord` dùng phác họa hình khối `scr_draw_unit_shape` + đòn đánh telegraph; giữ `orc`, `snake`, `summoner` hiện có).

> [!TIP]
> **Tiêu chí xong Phase 3:** Hero thuộc lát cắt hiển thị đúng `idle/run/attack` + VFX; quân ta và quân địch cùng phong cách; FPS ổn định ở wave cao.

---

### Phase 4: Vỏ sản phẩm tối thiểu (2–3 ngày)
**Mục tiêu:** Mở game, chơi, thoát và chơi lại mà không vướng.

- [ ] **Title screen đơn giản (`rm_menu`):** `New Run`, `Continue`, `Settings`, `Quit`; hiển thị `best_wave`.
- [ ] **Điều khiển & QoL trong trận:** Pause (`Esc`), Settings (âm lượng, fullscreen), nút tốc độ `1x / 2x / 3x` (tận dụng `sim_speed` đã làm ở Phase 1).
- [ ] **Kiểm tra lại Display:** Xác nhận `rm_menu` và mọi modal đều khớp `display_set_gui_size(1366, 768)` khi fullscreen/resize.
- [ ] **Save/Load:** Lưu `best_wave` và tiến độ meta; lưu run chỉ ở thời điểm `PREP`, gắn `save_version` để không hỏng khi đổi cấu trúc dữ liệu.
- [ ] **Âm thanh tạm:** Tiếng xúc xắc, chốt rarity, đặt quân, combat cơ bản, 1 track BGM; `scr_audio` có rate-limit SFX để tránh rè khi giao tranh đông.

> [!TIP]
> **Tiêu chí xong Phase 4:** Đóng game giữa `PREP` và mở lại vẫn giữ `best_wave` và `Continue` được; fullscreen/windowed click chuột chuẩn.

---

### Phase 5: Cân bằng & Ổn định (2–3 ngày)
**Mục tiêu:** Bản build chạy ổn từ Wave 1 đến Wave 20 (Victory + mở Endless Mode).

- [ ] **Cân bằng bằng dữ liệu:** Dùng log run (và auto-sim nếu có) để chỉnh đường cong vàng, tốc độ lên sao, Tank/giáp, Boss Wave 20, kịch bản xui toàn Common/Uncommon.
- [ ] **Profile trước, tối ưu sau:** Đo FPS/VRAM ở Wave 15–20 tốc độ `3x`; chỉ tối ưu Separation $O(N^2)$ hoặc pooling khi số liệu cho thấy vấn đề.
- [ ] **Test ổn định:** Kiểm tra các độ phân giải (`1280x720`, `1920x1080`, `2560x1440`), `Alt+Tab`, mất focus, spam click, run dài.

> [!TIP]
> **Tiêu chí xong Phase 5:** Chạy ổn Wave 1–20, không crash, đường cong khó hợp lý theo log.

---

## 5. Tiêu chí hoàn thành bản nội bộ

- [ ] Chơi liên tục 10–15 wave không soft-lock, không crash.
- [ ] Có ít nhất 3 hướng build khác nhau mà người chơi thật sự chọn khác nhau.
- [ ] 3–5 người ngoài chơi thử và có người muốn chơi thêm lượt nữa.
- [ ] Thêm hero, enemy hoặc skill mới chỉ cần sửa dữ liệu.
- [ ] Save không hỏng sau khi cập nhật bản sau.

---

## 6. Khi nào mở lại phần "ra thị trường"

Chỉ khi **Gate B** đạt (game thật sự vui) và bạn muốn đưa ra công chúng. Lúc đó quay lại các hạng mục đã hoãn ở [`ROADMAP_AND_RISKS.md`](ROADMAP_AND_RISKS.md):

- [ ] Import đủ 42 hero + 42 VFX, 5–6 enemy + 2–3 boss.
- [ ] Compendium, onboarding, đa ngôn ngữ (kích hoạt Tiếng Việt qua `global.loc`), juice nặng.
- [ ] Trang Steam, wishlist, demo, Steamworks (achievement, cloud save, leaderboard), marketing, kiểm tra pháp lý/giấy phép asset và khai báo nền tảng.
- [ ] Kế hoạch hậu ra mắt: vá lỗi tuần đầu, cập nhật balance, nội dung kế tiếp.
