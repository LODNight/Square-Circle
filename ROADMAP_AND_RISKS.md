# Square & Circle — Lộ trình Hoàn thiện Sản phẩm & Phân tích Rủi ro

> Tài liệu tổng hợp hiện trạng kỹ thuật/asset, các rủi ro & điểm chưa ổn (phân loại theo mức độ ưu tiên `P0` / `P1` / `P2`), cùng lộ trình 6 giai đoạn để đưa **Square & Circle** từ bản prototype đang chạy thành sản phẩm hoàn chỉnh sẵn sàng phát hành.

---

## 1. Đánh giá hiện trạng (Current Snapshot)

Dự án đã chuyển hướng thành công từ prototype Tower Defense gõ phím (mô tả cũ trong [`PROJECT.md`](PROJECT.md)) sang **Tabletop Dice-Roll Auto-Battler / Wave Survival**:

| Hạng mục | Trạng thái hiện tại | Tham chiếu chính |
| :--- | :--- | :--- |
| **Core Loop (`rm_lv1`, `1366x768`)** | Đã chạy được vòng lặp `PREP -> COMBAT -> GAME_OVER`: tung xúc xắc 2 bước (`1d6` Role + `3d6` Rarity), Place / Feed (nâng Star) / Sell, kéo-thả trong vòng tròn triệu hồi, auto-combat 6 role, wave + Boss mỗi 5 wave. | [`scr_dice_system.gml`](Square&Cirlce/scripts/scr_dice_system/scr_dice_system.gml), [`obj_controller/Step_0.gml`](Square&Cirlce/objects/obj_controller/Step_0.gml), [`scr_wave_system.gml`](Square&Cirlce/scripts/scr_wave_system/scr_wave_system.gml) |
| **Tabletop UI Procedural** | Bàn gỗ walnut, khay nỉ xanh, thẻ giấy da, sáp đỏ niêm phong, HP bar và vòng tròn triệu hồi vẽ bằng GML. | [`scr_ui_tabletop.gml`](Square&Cirlce/scripts/scr_ui_tabletop/scr_ui_tabletop.gml), [`obj_controller/Draw_64.gml`](Square&Cirlce/objects/obj_controller/Draw_64.gml), [`obj_ground/Draw_0.gml`](Square&Cirlce/objects/obj_ground/Draw_0.gml) |
| **Kho Hero & VFX ngoài Engine (`art/`)** | Đã sản xuất **42 bộ Hero sprite** (6 Common + 30 Tier Uncommon→Mystic + 6 Fighter Branch Variants) và **42 bộ VFX** (`128x128` 2x GM, đủ `idle`/`run`/`attack`), kèm catalog web viewer. | [`art/common_heroes/style_contract.json`](art/common_heroes/style_contract.json), [`art/variants/manifest.json`](art/variants/manifest.json), [`art/viewer/roster-data.js`](art/viewer/roster-data.js) |
| **Khoảng cách tới bản phát hành** | **0/42** Hero & VFX mới được import vào GM2; **0%** Enemy/Boss art đồng bộ; **0%** âm thanh (SFX/BGM); hệ thống Skill/Buff/Variant mới là khung rỗng; còn bug combat/balance và nguy cơ soft-lock. | [`Square&Cirlce.yyp`](Square&Cirlce/Square&Cirlce.yyp), [`scr_game_data.gml`](Square&Cirlce/scripts/scr_game_data/scr_game_data.gml) |

---

## 2. Phân tích Rủi ro & Các phần chưa ổn

### 🔴 P0 — Nghiêm trọng (Chặn chất lượng sản phẩm / Dễ làm hỏng trải nghiệm)

1. **Nguy cơ kẹt game (Soft-lock) & Kinh tế dễ gãy**
   - **Vị trí**: [`obj_controller/Create_0.gml`](Square&Cirlce/objects/obj_controller/Create_0.gml#L20-L31), [`obj_controller/Step_0.gml`](Square&Cirlce/objects/obj_controller/Step_0.gml#L93-L105), [`obj_controller/Step_0.gml`](Square&Cirlce/objects/obj_controller/Step_0.gml#L181-L218)
   - **Chi tiết**:
     - Người chơi có thể bán hết hero cuối cùng trong `squad` khi còn `< 10g` → không bấm được `Begin Wave` (yêu cầu `array_length(squad) > 0`), không đủ vàng `Roll Dice`, và không có nút Restart/Surrender trong `PREP` → **treo cứng run**.
     - **Không giới hạn số lượng Squad** trong khi giá roll lại reset về `10g` mỗi wave: chiến thuật tối ưu bị lệch về spam số lượng tướng vô hạn thay vì quyết định **Place vs Feed (nâng Star)**; về late-game vừa phá balance vừa gây tụt FPS.
     - Khi thua wave thường (`lives_left--`), người chơi không được bù vàng hay roll hỗ trợ → nếu đã cạn tiền và đội hình thua sát nút, 2 mạng còn lại dễ rơi vào vòng lặp thua vô nghĩa.

2. **Đứt gãy Art Pipeline & Lệch phong cách nghiêm trọng**
   - **Vị trí**: [`Square&Cirlce.yyp`](Square&Cirlce/Square&Cirlce.yyp#L83-L103), [`scr_game_data.gml`](Square&Cirlce/scripts/scr_game_data/scr_game_data.gml#L14-L116), [`scr_wave_system.gml`](Square&Cirlce/scripts/scr_wave_system/scr_wave_system.gml#L123-L130), [`options_windows.yy`](Square&Cirlce/options/windows/options_windows.yy)
   - **Chi tiết**:
     - Trong GM2 hiện vẫn dùng 5 bộ sprite placeholder cũ (`spr_a_h_*`) + tô `image_blend` cho Assassin/Mage/Support; **0/42 hero mới và 0/42 VFX mới** được đưa vào project.
     - **Thiếu hoàn toàn Enemy & Boss art đồng bộ**: `art/` chưa có sprite nào cho quái; game chỉ có 3 quái cũ (Orc, Snake, Dark Summoner) và Boss chỉ là phóng to `1.6x` + tô đỏ. Khi lắp 42 hero Chibi mới vào, quân ta và quân địch sẽ lệch style rõ rệt.
     - **Bật làm mờ pixel**: `options_windows.yy` đang đặt `"option_windows_interpolate_pixels": true`, trái ngược với `"sampling": "nearest"` trong [`style_contract.json`](art/common_heroes/style_contract.json#L11) → sprite `128x128` sẽ bị nhòe.

3. **Công thức giáp trừ thẳng (Flat Defense) bị gãy ở bậc cao**
   - **Vị trí**: [`src_combat_logic.gml`](Square&Cirlce/scripts/src_combat_logic/src_combat_logic.gml#L16-L18), [`scr_game_data.gml`](Square&Cirlce/scripts/scr_game_data/scr_game_data.gml#L223-L240)
   - **Chi tiết**: Sát thương hiện tính theo `max(1, round((atk * mult - def) * random_range(0.9, 1.1)))`. Vì `defense` nhân theo `rarity.mult * star_mult` (Tank Legendary/Mystic 3★ đạt ~68–95 giáp) trong khi quái đầu/giữa game đánh `10–40` sát thương, Tank bậc cao gần như **bất tử (chỉ nhận 1 dmg/đòn)**; ngược lại nếu scale giáp quái, các unit đánh nhanh sát thương nhỏ sẽ thành vô dụng.

4. **0% Âm thanh (SFX & BGM)**
   - **Vị trí**: Thư mục `Square&Cirlce/sounds/` đang trống hoàn toàn.
   - **Chi tiết**: Với thể loại **xúc xắc + gacha tabletop**, thiếu tiếng lắc/nảy xúc xắc trên mặt nỉ, tiếng chốt rarity (đặc biệt Epic/Legendary/Mystic), tiếng combat và nhạc nền làm mất đi gần một nửa cảm giác "đã tay".

---

### 🟠 P1 — Cao (Bug combat thực tế & Thiếu chiều sâu / QoL cốt lõi)

5. **Các lỗi AI & Combat hiện hữu trong code**
   - **Chưa chạy animation `run`**: [`unit_function.gml`](Square&Cirlce/scripts/unit_function/unit_function.gml#L184-L187) gán `spr_idle` cả khi unit ở `UNIT_STATE.MOVE`.
   - **Support bỏ mặc đồng minh khi đang tấn công**: `target_recheck_timer` chỉ chạy trong nhánh `UNIT_STATE.MOVE` ([`unit_function.gml`](Square&Cirlce/scripts/unit_function/unit_function.gml#L99-L105)). Nếu Support đang bắn 1 con quái (`ATTACK`), nó sẽ không chuyển sang heal đồng minh hấp hối cho tới khi quái đó chết.
   - **Assassin lao xuyên cả bàn vô lý**: luôn chọn enemy có `x` lớn nhất ([`unit_function.gml`](Square&Cirlce/scripts/unit_function/unit_function.gml#L25-L39)) kể cả quái vừa mới spawn ở `x = 1290`, khiến nó liên tục đổi mục tiêu mỗi 10 frames và kẹt giữa đám đông thay vì có cơ chế nhảy/lướt áp sát backline thật sự.
   - **Rắn do Dark Summoner gọi không scale & méo hình**: [`unit_function.gml`](Square&Cirlce/scripts/unit_function/unit_function.gml#L242-L250) tạo `obj_e_dark_snake` trực tiếp nên rắn giữ nguyên stat gốc (`20 HP`, `atk_speed = 210`) không scale theo wave; đồng thời [`obj_e_dark_snake/Create_0.gml`](Square&Cirlce/objects/obj_e_dark_snake/Create_0.gml#L2-L4) đặt `xscale = 0.4, yscale = 0.6` gây méo sprite.
   - **Lệch phép đo tầm đánh**: `scr_unit_find_target` đo tâm-tâm (`point_distance`), còn kiểm tra tầm đánh ([`unit_function.gml`](Square&Cirlce/scripts/unit_function/unit_function.gml#L116)) dùng `distance_to_object` (theo bounding box). Khi đổi sang sprite mới `128x128` hoặc Boss `1.6x`, collision mask khác nhau sẽ làm sai tầm đánh melee (`18–20px`).
   - **Không có phản hồi khi Dodge & Thiếu Projectile / Sprite VFX**: [`src_combat_logic.gml`](Square&Cirlce/scripts/src_combat_logic/src_combat_logic.gml#L10-L13) `return` im lặng khi né thành công; Archer/Mage/Support đánh xa chưa có đạn bay, mới vẽ vòng tròn đơn sắc ở [`obj_controller/Draw_0.gml`](Square&Cirlce/objects/obj_controller/Draw_0.gml).
   - **Mage AoE hardcode `obj_enemy_unit`**: [`src_combat_logic.gml`](Square&Cirlce/scripts/src_combat_logic/src_combat_logic.gml#L44) sẽ lỗi logic nếu sau này thêm Enemy đánh lan.

6. **Thiếu chiều sâu chiến thuật (Skills, Synergies, Variants)**
   - [`scr_game_data.gml`](Square&Cirlce/scripts/scr_game_data/scr_game_data.gml#L214-L216) mới khai báo khung rỗng `skills: [], buffs: [], debuffs: []`.
   - Hero bậc cao mới chỉ nhân stat, chưa có kỹ năng chủ động/bị động, chưa tận dụng 6 nhánh Variant (`knight`, `heavy_armor`, `mercenary`) đã vẽ sẵn, và chưa có Role Synergy hay phần thưởng Relic sau Boss Wave.

7. **Thiếu vòng đời sản phẩm (Product Shell & QoL)**
   - **Menu quá sơ sài**: `rm_menu` hiện chỉ là nền đen + [`obj_press/Step_0.gml`](Square&Cirlce/objects/obj_press/Step_0.gml) lắc lên xuống.
   - **Không có Save/Load & Meta**: `best_wave` bị reset về `1` trong `restart_game()` ([`obj_controller/Create_0.gml`](Square&Cirlce/objects/obj_controller/Create_0.gml#L225)); chưa lưu kỷ lục hoặc bộ sưu tập 42 hero đã mở khóa.
   - **Thiếu QoL bắt buộc của Auto-Battler**: chưa có nút tốc độ combat `1x / 2x / 3x`, chưa có Pause menu, chưa có bảng thống kê DPS/Healing, chưa có nút Surrender/Restart nhanh.

---

### 🟡 P2 — Trung bình (Kỹ thuật, Hiệu năng & Bảo trì)

8. **Khóa cứng độ phân giải `1366x768` & Không hỗ trợ Fullscreen/Resize**
   - Mọi tọa độ UI trong [`Draw_64.gml`](Square&Cirlce/objects/obj_controller/Draw_64.gml), [`Step_0.gml`](Square&Cirlce/objects/obj_controller/Step_0.gml) và [`obj_ground/Draw_0.gml`](Square&Cirlce/objects/obj_ground/Draw_0.gml) đều hardcode theo `1366x768`; [`options_windows.yy`](Square&Cirlce/options/windows/options_windows.yy) tắt cả `resize_window` lẫn `allow_fullscreen_switching`. Khi bật Fullscreen mà không set `display_set_gui_size(1366, 768)` + aspect-fit viewport, tọa độ chuột World (`mouse_x`) và GUI (`device_mouse_x_to_gui`) sẽ lệch nhau.

9. **Rủi ro VRAM / Texture Page khi import 42 Hero + 42 VFX**
   - 42 Hero × 16 frames (`128x128`) = **672 frames**, cộng thêm 42 bộ VFX (~20–28 frames/bộ) ≈ **1,600+ frames**.
   - [`Square&Cirlce.yyp`](Square&Cirlce/Square&Cirlce.yyp#L111-L113) hiện chỉ có duy nhất 1 Texture Group (`Default`). Import hàng loạt mà không tách Texture Groups (`UI`, `Heroes`, `Enemies`, `VFX`) sẽ làm phình Texture Page và gây texture swap.

10. **Hiệu năng & Phụ thuộc Frame-rate**
    - Vòng lặp Separation trong [`unit_function.gml`](Square&Cirlce/scripts/unit_function/unit_function.gml#L162-L171) có độ phức tạp $O(N^2)$ mỗi step.
    - Toàn bộ timer/movement đang đếm cứng theo step 60 FPS, chưa có hệ số `sim_speed` tách biệt cho tính năng tua nhanh `2x`/`3x`.

11. **Nợ kỹ thuật, Font & Quản lý Git**
    - **Legacy dead code**: `obj_spawner` (vẫn gắn trong [`rm_lv1.yy`](Square&Cirlce/rooms/rm_lv1/rm_lv1.yy#L16)), `src_spawner_manager.gml`, `obj_tower_player/enemy`, `obj_a_h_*`, `fnd_text_small`, và `PROJECT.md` đã lỗi thời.
    - **Chính tả tên tài nguyên**: `Square&Cirlce`, `obj_a_h_sworld`, `obj_e_orc_sworld`, thư mục `Allaince`, prefix `src_` lẫn `scr_`.
    - **Font chỉ có ASCII (`32..127`)**: `fnt_title`, `fnt_body`, `fnt_caption` chưa hỗ trợ tiếng Việt nếu muốn đồng bộ nội dung Việt hóa như trong `roster-data.js`.
    - **Trạng thái Git chưa sạch**: hiện có 16 file modified cùng toàn bộ `art/` chưa commit/phân loại `.gitignore`.

---

## 3. Lộ trình 6 Giai đoạn Hoàn thiện Sản phẩm

```mermaid
flowchart LR
    P1["Phase 1\nỔn định nền & Sửa bug lõi\n(1–2 ngày)"] --> P2["Phase 2\nImport 42 Hero/VFX & Enemy Art\n(3–4 ngày)"]
    P2 --> P3["Phase 3\nSkills, Variants, Synergy & Relic\n(3–5 ngày)"]
    P3 --> P4["Phase 4\nAudio & Game Feel / Juice\n(2–3 ngày)"]
    P4 --> P5["Phase 5\nMenu, Save/Load, Compendium & QoL\n(3–4 ngày)"]
    P5 --> P6["Phase 6\nBalance, Tối ưu, QA & Build\n(2–3 ngày)"]
```

### Phase 1: Ổn định nền tảng, sửa bug lõi & dọn nợ kỹ thuật (1–2 ngày)
**Mục tiêu:** Chấm dứt mọi soft-lock, sửa lỗi AI/combat nền tảng, làm sạch project và chốt mốc Git trước khi đổ asset lớn vào.

- [ ] **Chống Soft-lock & Chốt quy tắc Squad / Economy**:
  - [ ] Thêm **Squad Cap** (ví dụ khởi đầu 4 slot, mở dần ở các mốc Wave 3/6/10 hoặc mua slot bằng vàng) để ép quyết định chiến thuật giữa **Place** và **Feed (Star Up)**, đồng thời chặn lag late-game.
  - [ ] Ngăn người chơi bán hero cuối cùng khi không đủ vàng roll, hoặc cung cấp cơ chế cứu hộ (ví dụ 1 roll miễn phí khi `squad == 0 && gold < get_roll_cost()`).
  - [ ] Thưởng lượng vàng "comeback" nhỏ (hoặc free roll) khi mất 1 mạng ở wave thường.
- [ ] **Sửa Combat & Balance nền**:
  - [ ] Đổi công thức giáp sang giảm sát thương theo tỷ lệ (diminishing returns):
    $$\text{dmg} = \max\left(1,\ \text{round}\left(\text{atk} \cdot \text{mult} \cdot \frac{100}{100 + \text{def}} \cdot \text{rand}(0.9..1.1)\right)\right)$$
  - [ ] Cập nhật [`unit_function.gml`](Square&Cirlce/scripts/unit_function/unit_function.gml): chạy `spr_run` khi ở `UNIT_STATE.MOVE`; cho Support recheck đồng minh bị thương định kỳ cả khi đang `ATTACK`; giới hạn Assassin chỉ chọn mục tiêu đã vào sân (`x <= 1260`); thống nhất đo tầm đánh bằng `point_distance` trừ bán kính unit; scale rắn do `obj_e_dark_sm` gọi theo wave và sửa `image_yscale = 0.4`.
  - [ ] Cập nhật [`src_combat_logic.gml`](Square&Cirlce/scripts/src_combat_logic/src_combat_logic.gml): hiển thị floating text `"DODGE"` khi né đòn; cho AoE đọc `target_type` thay vì hardcode `obj_enemy_unit`.
- [ ] **Display & Dọn Legacy**:
  - [ ] Tắt `option_windows_interpolate_pixels = false`; bật `allow_fullscreen_switching = true` & `resize_window = true`; thiết lập `display_set_gui_size(1366, 768)` + giữ tỷ lệ khung hình chuẩn.
  - [ ] Gỡ `obj_spawner` khỏi `rm_lv1`, dọn legacy objects/scripts không còn dùng (`obj_tower_*`, `obj_a_h_*`, `src_spawner_manager`), sửa `display_name` thành `"Square & Circle"`, thêm `.gitignore` và commit mốc sạch.

> [!TIP]
> **Tiêu chí xong Phase 1:** Chơi thử 10 wave liên tiếp không soft-lock, không lỗi bất tử giáp, Support heal chuẩn khi đang đánh, pixel art sắc nét, chuyển fullscreen/windowed click chuột chuẩn 100%.

---

### Phase 2: Tích hợp toàn bộ Hero Art, VFX & Đồng bộ Enemy/Boss Art (3–4 ngày)
**Mục tiêu:** Đưa 42 Hero + VFX từ `art/` vào GM2 chạy mượt và nâng cấp Enemy/Boss để cùng một ngôn ngữ hình ảnh.

- [ ] **Tự động hóa Import 42 Hero + VFX vào GM2**:
  - [ ] Viết script Python sinh/cập nhật sprite `.yy` + `Square&Cirlce.yyp` từ `art/common_heroes`, `art/tiers`, `art/variants` (dùng `2x_gm/frames` `128x128`, origin `[64, 88]`, đúng FPS `6/12/12`).
  - [ ] Chia **Texture Groups** rõ ràng (`tg_ui`, `tg_heroes_low`, `tg_heroes_high`, `tg_enemies`, `tg_vfx`) để kiểm soát VRAM.
- [ ] **Bảng tra cứu Sprite & VFX trong `scr_game_data.gml`**:
  - [ ] Map sprite theo `(role, rarity, variant)` → `{ spr_idle, spr_run, spr_attack, spr_vfx }`.
  - [ ] Hiển thị đúng sprite theo Tier/Variant cả trên sân đấu và trong chân dung (portrait medallion) trên thẻ Hero.
- [ ] **Hệ thống Projectile & Sprite VFX thật (`obj_projectile`, `obj_vfx`)**:
  - [ ] Tạo `obj_vfx` phát sprite animation từ bộ `pixelfx` tại điểm va chạm (thay cho vòng tròn `draw_circle`), kèm micro hit-stop 2–3 frames cho đòn nặng/crit.
  - [ ] Tạo `obj_projectile` cho Archer (mũi tên), Mage (cầu phép nổ AoE khi chạm đích), Support (tia/hạt hồi máu), Dark Summoner (tia triệu hồi).
- [ ] **Sản xuất & Tích hợp Enemy + Boss Art đồng bộ**:
  - [ ] Mở rộng lên **5–6 loại Enemy** cùng chuẩn Chibi `64x64 -> 128x128` + outline `#2a1d15`:
    1. *Orc Grunt* (cận chiến chuẩn)
    2. *Dark Snake / Shadow Imp* (nhanh, swarm)
    3. *Goblin/Skeleton Archer* (tầm xa — tạo đất diễn cho Assassin & Tank)
    4. *Orc Brute / Shieldbearer* (giáp dày — tạo đất diễn cho Mage)
    5. *Dark Summoner* (gọi đệ tuyến sau)
    6. **2–3 Boss riêng biệt** cho Wave 5, 10, 15+ (có sprite riêng và đòn cảnh báo/telegraph).

> [!TIP]
> **Tiêu chí xong Phase 2:** Quay ra bất kỳ bậc nào từ Common → Mystic đều hiển thị đúng `idle`/`run`/`attack` + VFX riêng + đạn bay; Enemy & Boss đồng bộ phong cách Chibi pixel art với Hero.

---

### Phase 3: Chiều sâu chiến thuật — Skills, Variants, Synergy & Relic (3–5 ngày)
**Mục tiêu:** Biến game từ "đua stat thuần" thành auto-battler có build, combo và giá trị chơi lại cao.

- [ ] **Kích hoạt hệ thống Skill & Thanh Mana/Cooldown (`hero.skills`, `buffs`, `debuffs`)**:
  - [ ] Thêm thanh Mana/Cooldown cho Hero để tung Active Skill gắn liền với VFX đã có:
    - *Warrior*: Chém xoay (Cleave) / Tăng công khi thấp máu.
    - *Tank*: Khiêu khích (Taunt) + Tạo lá chắn (Shield).
    - *Assassin*: Nhảy chớp tới tuyến sau + Đòn chí mạng (Crit).
    - *Mage*: Làm chậm / Thiêu đốt (Slow/Burn) trong vùng AoE.
    - *Archer*: Bắn xuyên (Piercing) hoặc liên xạ 3 mũi tên.
    - *Support*: Hồi máu kèm buff tốc đánh / giải hiệu ứng.
- [ ] **Cơ chế mở khóa 6 nhánh Variant (`Knight`, `Heavy Armor`, `Mercenary`)**:
  - [ ] Kết nối 6 bộ art Variant trong `art/variants` vào gameplay (thăng hạng khi đạt mốc Star hoặc khi tung xúc xắc ra tổ hợp đặc biệt) với ngoại hình và kỹ năng riêng.
- [ ] **Role Synergy & Phần thưởng sau Boss Wave (Judgment Reward)**:
  - [ ] Thêm mốc **Synergy** theo đội hình (ví dụ: 2 Tank → +15% giáp; 2 Mage → +20% bán kính AoE; 3+ Role khác nhau → +10% sát thương) và hiển thị gọn trên HUD.
  - [ ] Sau khi vượt Boss Wave (5, 10, 15...): mở bảng chọn **1 trong 3 Tabletop Relics / Dice Blessings** (ví dụ: *Loaded Die*, *Merchant's Ledger*, *Vampiric Seal*, *Extra Seat*).

> [!TIP]
> **Tiêu chí xong Phase 3:** Người chơi có ít nhất 3–4 hướng build rõ rệt và cảm nhận khác biệt chiến thuật rõ ràng khi quay ra Epic/Legendary/Mystic hoặc nâng Variant.

---

### Phase 4: Âm thanh (Audio) & Game Feel / Juice (2–3 ngày)
**Mục tiêu:** Đẩy cảm giác xúc xắc tabletop và độ "sướng tay" lên mức sản phẩm thương mại.

- [ ] **Audio Manager (`scr_audio.gml`)**:
  - [ ] Điều chỉnh âm lượng riêng cho **Master / BGM / SFX** và giới hạn tần suất phát SFX combat (rate-limit) để không bị rè khi giao tranh đông.
- [ ] **Bộ SFX cốt lõi**:
  - [ ] *Tabletop & Dice*: tiếng lắc cốc xúc xắc, 4 tiếng nảy lệch nhịp khớp `scr_dice_bounce_state`, tiếng chốt Rarity tăng cấp độ hoành tráng từ Common → Mystic.
  - [ ] *UI & Quản lý*: lật thẻ giấy da, đặt quân lên bàn, Star Up, xu vàng, đóng dấu sáp đỏ khi bắt đầu wave.
  - [ ] *Combat*: kiếm/rìu, cung bắn, phép nổ, heal, dodge, unit gục, còi/trống Boss Wave, Victory / Defeat.
- [ ] **BGM (2–3 track)**:
  - [ ] Nhạc Tavern/Tabletop ấm áp ở Menu & PREP; nhạc chiến đấu dồn dập hơn ở COMBAT & Boss Wave (crossfade mượt).
- [ ] **Polish Visual Juice**:
  - [ ] Micro screen-shake khi Crit / Boss đánh / nổ Mystic; hiệu ứng đồng xu bay về Gold khi thắng wave hoặc bán hero.

> [!TIP]
> **Tiêu chí xong Phase 4:** Mọi thao tác bấm/roll/đặt/đánh đều có phản hồi âm thanh + hình ảnh tức thì, không vỡ tiếng khi 20+ unit giao tranh.

---

### Phase 5: Hoàn thiện Vòng đời Sản phẩm — Menu, Compendium, Save/Load & QoL (3–4 ngày)
**Mục tiêu:** Đóng gói thành game hoàn chỉnh từ lúc mở app tới khi chơi lại nhiều lần.

- [ ] **Title Screen (`rm_menu`) theo chủ đề Tabletop**:
  - [ ] Thay nền đen + `obj_press` bằng bàn gỗ/giấy da có logo **Square & Circle**, hiển thị `Best Wave`, các nút **New Run**, **Continue**, **Compendium**, **Settings**, **Quit**.
- [ ] **QoL trong trận (`rm_lv1`)**:
  - [ ] Nút tốc độ trận đấu **`1x` / `2x` / `3x`** (với vòng lặp `repeat(sim_speed)` cho logic combat).
  - [ ] **Pause Menu (`Esc`)**: Resume, Settings (BGM/SFX/Fullscreen), Restart Run, Return to Menu.
  - [ ] **Wave Preview & Combat Meter**: hiển thị icon quái + cảnh báo Boss; bảng DPS / Healing nhỏ sau wave.
  - [ ] **Onboarding 30 giây đầu**: gợi ý trực quan ở Wave 1 (Roll → Place → Drag → Begin Wave → Feed lên Star).
- [ ] **Save/Load & Hero Compendium**:
  - [ ] Lưu JSON (`save_meta.json`, `save_run.json`): giữ `best_wave`, lịch sử run và tiến độ mở khóa 42 hero.
  - [ ] Màn hình **Compendium (Sổ tay tướng)** trong game, tận dụng cấu trúc dữ liệu từ `art/viewer/roster-data.js`.
- [ ] **Hỗ trợ đa ngôn ngữ / Tiếng Việt (nếu chọn)**:
  - [ ] Tái cấu trúc text UI sang bảng `global.loc` và cập nhật font range hỗ trợ tiếng Việt có dấu.

> [!TIP]
> **Tiêu chí xong Phase 5:** Đóng game giữa trận mở lại giữ nguyên `best_wave` và có thể Continue; đầy đủ Pause, `1x/2x/3x`, Settings và Compendium.

---

### Phase 6: Cân bằng, Tối ưu hóa, QA & Đóng gói phát hành (2–3 ngày)
**Mục tiêu:** Đảm bảo game mượt, cân bằng từ Wave 1 đến Wave 20+, không crash trên máy người dùng cuối.

- [ ] **Tối ưu hiệu năng**:
  - [ ] Thay Separation $O(N^2)$ bằng spatial grid nhỏ (`64x64`) hoặc cập nhật 2 frame/lần.
  - [ ] Object pooling (hoặc cap số lượng) cho `obj_damage_text`, `obj_projectile`, `obj_vfx`.
  - [ ] Profile VRAM, FPS và texture swaps bằng GM2 Debugger ở Wave 15–20 (tốc độ `3x`).
- [ ] **Playtest & Tuning Balance**:
  - [ ] Test các mốc Wave 1, 5, 10, 15, 20: kiểm tra đường cong vàng, tốc độ lên sao, độ đa dạng đội hình và kịch bản "xui toàn Common/Uncommon".
  - [ ] Bổ sung mốc **Victory** (nếu chọn) trước khi mở **Endless Mode**.
- [ ] **Build & Release Checklist**:
  - [ ] Build Windows executable (`VM` & `YYC`), test trên các độ phân giải `1280x720`, `1920x1080`, `2560x1440`, kiểm tra Alt+Tab, resize, spam click và đóng gói phát hành.

---

## 4. 4 Quyết định thiết kế cần chốt trước khi bắt đầu

> [!IMPORTANT]
> Hãy chốt 4 lựa chọn dưới đây trước khi triển khai Phase 1–3 để tránh phải sửa lại kiến trúc giữa chừng:

1. **Giới hạn đội hình (Squad Cap)**: Chọn giới hạn slot theo tiến trình (ví dụ 4 slot đầu game, mở lên 8–10 slot qua wave hoặc mua bằng vàng) hay giữ không giới hạn nhưng tăng mạnh chi phí roll?
2. **Cách mở khóa 6 nhánh Variant (`Knight`, `Heavy Armor`, `Mercenary`)**: Kích hoạt khi **quay ra bộ ba / đôi trên `3d6`**, khi **nâng Star lên mốc (vd 3★)**, hay đưa thẳng vào pool roll Epic/Legendary với xác suất riêng?
3. **Ngôn ngữ hiển thị trong game**: Giữ **Tiếng Anh** (như UI hiện tại), chuyển sang **Tiếng Việt** (như `roster-data.js`), hay làm **song ngữ EN/VI** ngay từ Phase 1?
4. **Mục tiêu trận đấu (Win Condition)**: Chơi **Endless thuần** (chỉ có Game Over + săn Best Wave) hay có **mốc Victory (ví dụ vượt Boss Wave 15 hoặc 20)** rồi mở Endless Mode?
