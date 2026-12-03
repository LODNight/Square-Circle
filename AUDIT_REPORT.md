# Square & Circle — Báo cáo Audit Tĩnh (Step S0)

> **Mốc kiểm tra:** Commit `b9d19da` (Tag `alpha-phase3-code-complete`) trên nhánh `s0-audit`  
> **Phạm vi:** Kiểm kê tĩnh toàn dự án `Square&Cirlce` và rà soát 27 hạng mục **A1–E7** theo [`Square & Circle — Kế hoạch điều chỉnh cho Agent.md`](Square%20&%20Circle%20—%20Kế%20hoạch%20điều%20chỉnh%20cho%20Agent.md) — **không thay đổi hành vi runtime trong S0**.

---

## 1. Thông tin Audit & Kiểm kê Tĩnh (Static Inventory)

### 1.1. Môi trường & Trạng thái Biên dịch

| Hạng mục | Kết quả kiểm tra |
| :--- | :--- |
| **Runtime GameMaker** | `runtime-2024.14.4.268` (`Igor.exe`, cấu hình `Default`, target `Windows` VM) |
| **Biên dịch tài nguyên & GML** | **Thành công (0 lỗi, 0 warning)** — xuất `Square&Cirlce.win` (`Elapsed=3037.2ms`) |
| **Thống kê Asset Compiler** | `sp=146, au=0, bk=0, pt=0, sc=218, sh=0, fo=4, tl=0, ob=12, ro=1, da=0, ex=0, ma=6` |
| **Texture Groups** | `Default` (`default_0.yytex`), `tg_heroes_low` (`tg_heroes_low_0.yytex`), `tg_heroes_high` (`tg_heroes_high_0.yytex`) + fallback |
| **Chạy `Runner.exe` trong sandbox** | Bị chặn bởi `Win32Exception (623) Illegal System DLL Relocation` trong sandbox (xem [`PLAN_DEVIATIONS.md`](PLAN_DEVIATIONS.md) `D-S0-2`) |

### 1.2. Thống kê Thành phần Mã nguồn & Tài nguyên

| Nhóm | Tổng số | Chi tiết kiểm kê (Quét tĩnh + Grep) |
| :--- | :---: | :--- |
| **File GML** | **34** | `11` scripts + `23` object events |
| **Hàm (`function ...`)** | **59** | **1 hàm chưa dùng (`0` call site):** `scr_draw_die` (`scr_dice_system.gml:200`) |
| **Biến toàn cục (`global.*`)** | **23** | `base_h` (4), `base_w` (4), `cfg` (19), `display_last_h` (4), `display_last_w` (4), `enemy_db` (10), `game_state` (33), `hero_sprite_db` (5), `loc` (3), `loc_lang` (1 — gán 1 lần chưa đọc), `next_hero_uid` (2), `rarity_db` (12), `rarity_keys` (2), `relic_db` (3), `relic_fallback_db` (3), `role_db` (13), `role_keys` (2), `sim_speed` (8), `skill_db` (6), `synergy_db` (8), `ui` (305), `variant_db` (17), `vfx_list` (8) |
| **Enum & Thành viên** | **5 / 25** | `UNIT_STATE` (4), `GAME_STATE` (5), `PREP_MODE` (4), `HERO_ROLE` (6), `HERO_RARITY` (6) — **tất cả 25 thành viên đều có tham chiếu** |
| **Khóa `global.cfg`** | **12** | `start_gold`, `max_lives`, `base_roll_cost`, `roll_cost_step`, `squad_cap_base`, `squad_cap_milestones`, `victory_wave`, `comeback_gold`, `rescue_rolls_max`, `pity_epic_threshold`, `defense_k`, `sim_speed_levels` (**0 khóa thừa**) |
| **Khóa `scr_loc`** | **108** | **3 khóa chưa dùng:** `card_board_full`, `banner_rolled`, `banner_rolled_pity` |
| **Sprites** | **146** | **126** `spr_h_*` (0 thiếu trong `hero_sprite_db`) + **20** non-hero (**12 không tham chiếu trực tiếp:** 10 `spr_a_h_*`, `spr_tower_enemy`, `spr_tower_player`; thêm `spr_main_content` chỉ gắn trên `obj_press` chưa dùng; **0** tham chiếu `spr_a_h_*` trong GML) |
| **Objects** | **12** | **1 object chưa dùng:** `obj_press` (0 tham chiếu trong room/GML sau khi gỡ `rm_menu`) |
| **Fonts** | **4** | `fnt_title`, `fnt_body`, `fnt_caption`, **`fnd_text_small` (0 tham chiếu GML)** + file rác `fnd_text_small.old.*` |
| **Rooms / Sounds** | **1 / 0** | `rm_lv1` / `0` sounds |
| **Tham chiếu chuỗi động** | **0** | Không có `asset_get_index`, `variable_struct_get`, `variable_instance_get`, hay `script_execute` |
| **Thuộc tính/Trường legacy** | **4** | `spawn_time` (`obj_unit_parent.yy`, 0 ref GML), `cost` (`obj_unit_parent.yy`, 0 ref property), `can_attack` (`obj_unit_parent/Create_0.gml:6`, gán 1 lần chưa đọc), `skills/buffs/debuffs` (mảng rỗng trong `scr_hero_create`, S3 sẽ thay thế) |

---

## 2. Bảng chuyển trạng thái thực tế (Code-verified State Transitions)

### 2.1. `GAME_STATE`

| Từ trạng thái | Điều kiện / Hành động | Sang trạng thái | Vị trí trong code |
| :--- | :--- | :--- | :--- |
| *(Khởi tạo)* | `scr_game_data_init()` / `restart_game()` | `PREP` | `scr_game_data.gml:7`, `obj_controller/Create_0.gml:644` |
| `PREP` | `start_wave()` (`!is_rolling && pending_hero == undefined && array_length(squad) > 0`) | `COMBAT` | `obj_controller/Create_0.gml:455-476` |
| `COMBAT` | Hết hero tại wave thường (`!is_boss`) và `lives_left - 1 > 0` | `PREP` | `obj_controller/Create_0.gml:539-541` |
| `COMBAT` | Hết hero tại Boss Wave **hoặc** hết hero tại wave thường khi `lives_left - 1 <= 0` | `GAME_OVER` | `obj_controller/Create_0.gml:529, 536` |
| `COMBAT` | Hết queue & hết enemy ở `wave == 20 && !endless_mode` | `VICTORY` | `obj_controller/Create_0.gml:570-572` |
| `COMBAT` | Hết queue & hết enemy ở Boss Wave khác (hoặc Boss Endless) → `open_relic_choice()` | `RELIC_CHOICE` | `obj_controller/Create_0.gml:328-331, 574-575` |
| `COMBAT` | Hết queue & hết enemy ở wave thường | `PREP` | `obj_controller/Create_0.gml:577-578` |
| `COMBAT` | Bấm nút `Restart` 2 lần ở top-right | `PREP` | `obj_controller/Step_0.gml:30-35`, `Create_0.gml:589-644` |
| `RELIC_CHOICE` | Chọn 1 trong 3 Relic (`claim_relic`) | `PREP` | `obj_controller/Create_0.gml:333-356` |
| `VICTORY` | Chọn `Endless Mode` (`endless_mode = true; open_relic_choice()`) | `RELIC_CHOICE` | `obj_controller/Step_0.gml:63-65` |
| `VICTORY` | Chọn `New Run` (`restart_game()`) | `PREP` | `obj_controller/Step_0.gml:66-68` |
| `GAME_OVER` | Chọn `Play Again` (`restart_game()`) | `PREP` | `obj_controller/Step_0.gml:75-77` |

### 2.2. `UNIT_STATE`

- Enum thật trong [`global_.gml`](Square&Cirlce/scripts/global_/global_.gml#L1-L6): `IDLE`, `MOVE`, `ATTACK`, `DIE`.
- **Không có trạng thái `UNIT_STATE.SKILL`**: kỹ năng chủ động (`scr_tactics_cast_skill`) được kích hoạt trực tiếp bên trong nhánh `scr_unit_state_attack` (`unit_function.gml:334-336`) khi `mana >= max_mana` và `attack_timer <= 0`.

---

## 3. Bảng Audit Chi tiết (A1–E7)

| ID | File:Dòng | Mức | Bằng chứng | Cách sửa | Hành động |
| :--- | :--- | :---: | :--- | :--- | :--- |
| **A1** | `global_.gml:1-14`, `obj_controller/Create_0.gml`, `Step_0.gml`, `PROJECT_REPORT.md` | P1 | Chưa có hàm `scr_flow_set_state()` kiểm soát chuyển trạng thái; `PROJECT_REPORT.md` ghi nhầm `SKILL` như một `UNIT_STATE`. | Tạo `scr_flow.gml` với bảng chuyển trạng thái hợp lệ + assert debug; sửa sơ đồ `PROJECT_REPORT.md` (S0). | `Fix-now` (S1) |
| **A2** | `obj_controller/Create_0.gml:512-547` | **P0** | `if (scr_count_alive_heroes() == 0)` kiểm tra **trước** `else if (wave_queue_idx >= array_length(wave_queue) && scr_count_alive_enemies() == 0)` → hero cuối & quái cuối chết cùng 1 tick bị xử thua. | Tách sang `scr_flow_check_wave_end()`, kiểm tra hết quái (`wave_queue_idx >= len && alive_enemies == 0`) **trước** để tính thắng cùng tick. | `Fix-now` (S1) |
| **A3** | `obj_controller/Create_0.gml:513-563` | P1 | Khi thua thử lại hoặc thắng wave, đã xóa `obj_enemy_unit`, `obj_projectile`, `obj_vfx`, `obj_damage_text`, nhưng **`global.vfx_list` không được làm rỗng** (chỉ clear ở `restart_game()`). Các vòng sáng cũ còn sót sang wave sau. Mạng & `+10g` chỉ cộng đúng 1 lần. | Đặt `global.vfx_list = []` trong `scr_flow_check_wave_end()` mỗi khi kết thúc wave. | `Fix-now` (S1) |
| **A4** | `obj_controller/Create_0.gml:526-530` | P2 | Thua ở Boss Wave lập tức vào `GAME_OVER`; chưa có cờ cấu hình `cfg.boss_fail_mode`. | Thêm `boss_fail_mode: "gameover"` vào `global.cfg` (giữ nguyên hành vi hiện tại). | `Fix-now` (S1) |
| **A5** | `obj_controller/Create_0.gml:167-180`, `scr_game_data.gml:642-656` | — | `respawn_squad()` tạo lại toàn bộ hero từ `squad` với `hp = max_hp`, xóa toàn bộ `taunt/slow/burn/haste`, reset mana (hoặc áp `Arcane Hourglass` + `Iron Wall`); hero chết không bị xóa khỏi `squad`. | Đạt yêu cầu. Giữ nguyên và phủ test tự động ở S2. | `OK` |
| **B1** | `obj_controller/Create_0.gml:75-79`, `542, 568`, `Draw_64.gml:277-297` | — | `rolls_this_wave = 0` sau mỗi wave; `Merchant's Ledger` kẹp tối thiểu `5g` base và `2g` step; không âm; số hiển thị và số trừ cùng gọi `get_roll_cost()`. | Đạt yêu cầu. | `OK` |
| **B2** | `obj_controller/Create_0.gml:383-390`, `scr_dice_system.gml:24-41` | P1 | Rescue Roll (`_rescue == true`) vẫn chạy qua nhánh `if (last_roll.rarity >= HERO_RARITY.EPIC) ... else pity_no_epic_count += 1` (làm tăng bộ đếm pity bằng roll cứu hộ). `Loaded Die` đã kẹp `clamp(..., 3, 18)`. | Chỉ cập nhật `pity_no_epic_count` khi `!_rescue`. | `Fix-now` (S1) |
| **B3** | `obj_controller/Create_0.gml:90-117`, `Step_0.gml:168` | P2 | Chống bán hero cuối & giới hạn 2 Rescue Roll đã có, nhưng chưa có ma trận test tự động kiểm tra mọi tổ hợp biên (`squad=0 + pending=1`, `gold < roll_cost`, vừa bán vừa roll). | Viết ma trận test soft-lock tự động trong `scr_debug_run_tests()` ở S2. | `Fix-in-S2` |
| **B4** | `obj_controller/Create_0.gml:549-551` | — | Thưởng `25 + wave * 5 + (scr_wave_is_boss(wave) ? 25 : 0)` cộng đúng 1 lần khi thắng wave, kể cả trong Endless Mode. | Đạt yêu cầu. | `OK` |
| **B5** | `obj_controller/Create_0.gml:81-88, 338-341, 566-581` | P2 | Hiện tại `pending_hero` bị ép giải quyết trước khi vào Combat nên khi cap tăng sau wave/relic thì `pending_hero == undefined`; chưa có helper tự đặt `pending_hero` vào ô mới nếu cap tăng trong PREP. | Bổ sung kiểm tra tự động deploy `pending_hero` + banner khi cap tăng trong `scr_actions.gml` (theo mặc định #7). | `Fix-now` (S1) |
| **C1** | `src_combat_logic.gml:89-192`, `unit_function.gml:110-132` | P1 | Reflect & Burn trừ HP trực tiếp nên không gây đệ quy vô hạn; AoE truyền `_allow_aoe=false, _allow_reflect=false` nên không lặp AoE hay phản đòn, nhưng **dòng 116 đọc `_attacker.atk_damage` không kiểm `instance_exists(_attacker)`** (nguy cơ crash nếu attacker vừa bị hủy), và AoE phụ vẫn kích hoạt Crit/Lifesteal. | Kiểm tra `instance_exists(_attacker)` ở đầu tính sát thương (fallback hoặc thoát an toàn); chuẩn hóa và ghi chú rõ thứ tự Dodge → Crit → Giáp → Shield → Reflect → Lifesteal → AoE. | `Fix-now` (S1) |
| **C2** | `unit_function.gml:2-69, 100-107, 178-200`, `scr_tactics.gml:383-420` | P2 | Kiểm tra hết hạn Taunt (`unit_function.gml:102`) thiếu điều kiện `taunt_target.state == UNIT_STATE.DIE` (mới kiểm `hp <= 0`). Assassin & Shadow Step lọc `x <= 1260` ổn. | Thêm `\|\| taunt_target.state == UNIT_STATE.DIE` vào dòng 102 và `scr_unit_find_target`. | `Fix-now` (S1) |
| **C3** | `src_combat_logic.gml:52-82` | **P0** | Ở dòng 69: `else if (instance_exists(owner))` — nếu xạ thủ/pháp sư/quái tầm xa **chết khi đạn đang bay**, đạn chạm đích sẽ không gây sát thương và không nổ VFX (`0` tác dụng). Chưa có trần số lượng `obj_projectile`. | Snapshot sẵn chỉ số cần thiết của `owner` (`atk_damage`, `crit_chance`, `crit_mult`, `lifesteal`, `aoe_radius`, `aoe_ratio`, `target_type`) lên `obj_projectile` khi bắn và thêm trần instance. | `Fix-now` (S1) |
| **C4** | `src_combat_logic.gml:2-11, 130`, `obj_controller/Create_0.gml:513-563` | P1 | Chưa có trần số lượng cho `obj_damage_text`, `obj_vfx`, `obj_projectile`, `global.vfx_list`; dễ gây giật ở wave cao tốc độ `3x`. | Thêm trần cấu hình trong `global.cfg` ở S1 (`max_vfx`, `max_damage_text`, `max_projectiles`); S5 bổ sung gộp chữ sát thương trong 6 tick (trần 40). | `Fix-now` (S1) |
| **C5** | `scr_tactics.gml:341-428`, `unit_function.gml:147, 157, 160, 242, 299-300, 357, 366`, `src_combat_logic.gml:149` | P1 | Nhiều hằng số hard-code trong code combat/skill/boss/status: Knight (`110`, `1.75`, `0.20`), Heavy Armor (`0.50`, `240`, `0.75`, `0.25`), Mercenary (`2.6`, `0.30`, `35`), Shadow Step clamp (`64, 1300, 175, 545, -24`), Boss (`1.6`, `1.45`, `2` rắn, mỗi `3` đòn), Mana (`+22` đánh, `+8` nhận đòn), Slow (`0.6`, `0.7`), Haste (`1.3`). | Đưa hằng số combat/boss/status/arena bounds vào `global.cfg`, `skill_db`, `variant_db`, `enemy_db` ở S1; S3 đọc toàn bộ modifier skill từ `hero.mods`. | `Fix-now` (S1) |
| **C6** | `scr_tactics.gml:338-381`, `obj_controller/Draw_64.gml:303-542` | P2 | Nhánh vẽ thẻ Hero trong `Draw_64.gml` lặp lại 3 lần (Pending, Selected, Side Inspector); các đòn AoE trong `scr_tactics.gml` lặp mẫu duyệt `_target_obj`. | Tách component vẽ thẻ Hero ở S5; giữ gọn logic skill trong S3 khi chuyển sang `hero.mods`. | `Fix-in-S5` / `Defer` |
| **C7** | `obj_controller/Step_0.gml:274-279`, `unit_function.gml:283, 329` | — | Mọi logic combat chạy trong `repeat(global.sim_speed)`; Step của unit/projectile/vfx/text đều kiểm `!instance_exists(obj_controller)`; đổi `sim_speed` giữa trận an toàn. | Đạt yêu cầu. | `OK` |
| **D1** | `scr_game_data.gml:431, 549` | P1 | `exp_next` khởi tạo `3` ở 1★ nhưng công thức lên sao dùng `2 + star * 2` (lẽ ra `4` ở 1★); không có giới hạn `star` tối đa. | Ghi nhận để xóa và thay hoàn toàn bằng hệ thống **Level 1–9 + Awakening** ở S3. | `Fix-in-S3` |
| **D2** | `scr_game_data.gml:531-538`, `obj_controller/Create_0.gml:263-302` | P1 | `scr_hero_get_feed_exp` chỉ cộng EXP đã đầu tư nếu `_food_hero.star > 1` (làm mất toàn bộ EXP đã nạp cho nguyên liệu `1★`). Self-feed đã được chặn (`_src_idx == _dst_idx`). | Thay bằng công thức `feed_exp` hoàn `50%` `exp_total` ở S3. | `Fix-in-S3` |
| **D3** | `scr_game_data.gml:512-528` | — | Tự động Ascend ở `3★` cho Epic/Legendary tuyến đầu; Mystic không có art Variant. | Thay bằng lựa chọn Ascend trong Awakening Tier 2 (`scr_hero_can_ascend`) ở S3. | `Fix-in-S3` |
| **D4** | `scr_game_data.gml:172-221` | — | Toàn bộ 126 sprite trong `global.hero_sprite_db` tồn tại trong `.yyp`; `0` tham chiếu `spr_a_h_*` trong GML. | Đạt yêu cầu. | `OK` |
| **D5** | `scr_game_data.gml:445-475, 557, 570-642` | P1 | Làm tròn kép: `scr_hero_recalc_stats` gọi `round()`, sau đó `scr_hero_apply_to_instance` nhân `team_mods` và `round()` lần 2. `scr_hero_absorb` gọi `apply_to_instance` thiếu `_team_mods` trước khi `respawn_squad()` gọi lại. | Hợp nhất toàn bộ pipeline tính stat vào một hàm `scr_hero_recalc_stats` với duy nhất 1 lần `round()` ở S3. | `Fix-in-S3` |
| **E1** | `scr_telemetry.gml:55-113`, `obj_controller/obj_controller.yy` | P1 | Đã có `directory_create`, `try/catch`, `json_stringify` và `surrender`, nhưng **`obj_controller` thiếu sự kiện Game End (`Other_3`)** → đóng cửa sổ ngang giữa run làm mất log. | Thêm sự kiện **Game End** cho `obj_controller` để gọi `scr_telemetry_flush_run` (S1/S2). | `Fix-now` (S1) |
| **E2** | `scr_display.gml:17-53`, `obj_controller/Step_0.gml:206-254` | P2 | `scr_display_update()` chỉ gọi `scr_display_sync_gui()` khi `window_get_width/height` đổi; chưa kiểm `application_get_position()` thay đổi sau Alt+Tab, chưa tô nền gỗ cho viền siêu rộng. | S5 thay bằng layout tỷ lệ đồng nhất `scr_ui_layout.gml` + kiểm tra `application_get_position()` mỗi frame nhẹ. | `Fix-in-S5` |
| **E3** | Mọi file `Draw_0.gml` & `Draw_64.gml` | — | Tất cả các event Draw đều reset `alpha`, `color` (và `font`, `halign`, `valign` ở nơi có thay đổi). | Đạt yêu cầu. | `OK` |
| **E4** | `obj_controller/Draw_64.gml:450, 556, 564, 566` | P1 | `Draw_64.gml:564` gọi `scr_wave_get_preview_text(wave)` (tạo lại cả mảng `scr_wave_build_queue(wave)`) **mỗi frame (60 FPS)**. Ngoài ra còn gọi `scr_count_alive_enemies/heroes()`, `scr_dice_get_rarity_odds()` và nhiều `scr_loc()` mỗi frame. | S1 cache chuỗi preview theo `wave`; S5 chuẩn hóa cache chuỗi HUD và số đếm theo tick/sự kiện. | `Fix-now` (S1) |
| **E5** | `obj_controller/Create_0.gml:2, 610`, `scr_game_data.gml:2-5` | — | Thứ tự khởi tạo (`scr_game_data_init` → `scr_ui_palette`, `scr_loc_init`, `scr_tactics_init`) rõ ràng; **`restart_game()` có giữ `best_wave`** (`Create_0.gml:610`), khác với mô tả cũ trong `PROJECT_REPORT.md`. | Đạt yêu cầu. Cập nhật lại mô tả trong `PROJECT_REPORT.md` ở S0. | `OK` |
| **E6** | `obj_press`, `fnd_text_small`, `spr_a_h_*`, `spr_tower_*`, `spr_main_content`, `scr_draw_die`, 3 loc keys, `spawn_time`, `can_attack` | P2 | Đã xác minh có **0** tham chiếu hoạt động trong `rm_lv1` và GML (trừ `spr_main_content` gắn trên `obj_press` đã mồ côi). | S1 xóa trong commit riêng `chore: remove dead code` (riêng `version/*.yyz` giữ lưu trữ hoặc hỏi chủ dự án). | `Fix-now` (S1) |
| **E7** | `Square&Cirlce`, `obj_e_orc_sworld`, `fnd_text_small`, `src_combat_logic`, `obj_e_dark_sm`, `unit_function`, `global_`, `Allaince` | P2 | Sai chính tả tên thư mục/tài nguyên và không đồng nhất prefix (`&` dễ gây lỗi shell/CI). | Tùy chọn đổi `Square&Cirlce` → `SquareCircle` ở commit riêng cuối S1; `fnd_text_small` xóa ở E6; các tên resource giữ nguyên nếu rủi ro `.yy` cao (`Defer`). | `Defer` |

---

## 4. Danh sách Dead Code đề xuất xóa ở S1 (`chore: remove dead code`)

Tất cả các mục dưới đây đã được kiểm tra bằng quét tĩnh với **0 tham chiếu đang sử dụng** và không nằm trong kế hoạch giữ cho Phase 4:

- **Hàm GML (1):** `scr_draw_die` trong [`scr_dice_system.gml`](Square&Cirlce/scripts/scr_dice_system/scr_dice_system.gml#L200-L202).
- **Khóa Localization (3):** `card_board_full`, `banner_rolled`, `banner_rolled_pity` trong [`scr_loc.gml`](Square&Cirlce/scripts/scr_loc/scr_loc.gml).
- **Biến / Property thừa (2):** `can_attack` (`obj_unit_parent/Create_0.gml:6`), `spawn_time` (`obj_unit_parent.yy:39`, `cost` ở dòng 38).
- **Object (1):** `obj_press` (mồ côi sau khi gỡ `rm_menu`, Phase 4 sẽ dựng Title Screen Tabletop mới).
- **Sprites (13):** `spr_a_h_archer_atk`, `spr_a_h_archer_i`, `spr_a_h_axe_atk`, `spr_a_h_axe_i`, `spr_a_h_shield_atk`, `spr_a_h_shield_i`, `spr_a_h_spear_atk`, `spr_a_h_spear_i`, `spr_a_h_sword_atk`, `spr_a_h_sword_i`, `spr_tower_enemy`, `spr_tower_player`, `spr_main_content`.
- **Fonts (1 + file rác):** `fnd_text_small` (và xóa khỏi repo 2 file thừa `fnd_text_small.old.png`, `fnd_text_small.old.yy`).

---

## 5. Sai lệch giữa `PROJECT_REPORT.md` và Code thật (Đã đồng bộ ở S0)

1. **`UNIT_STATE.SKILL` không tồn tại:** Sơ đồ mục 2.1 trong `PROJECT_REPORT.md` từng liệt kê `SKILL` như một trạng thái trong `scr_unit_control_states`, nhưng [`global_.gml`](Square&Cirlce/scripts/global_/global_.gml#L1-L6) chỉ có `IDLE`, `MOVE`, `ATTACK`, `DIE`; kỹ năng được thi triển bên trong `scr_unit_state_attack`.
2. **`best_wave` trong `restart_game()`:** Rủi ro `R7` trong `PROJECT_REPORT.md` từng ghi `best_wave` bị reset về `1` trong `restart_game()`, nhưng code thực tế tại [`obj_controller/Create_0.gml`](Square&Cirlce/objects/obj_controller/Create_0.gml#L610) có dòng `best_wave = max(best_wave, wave);` — tức **có lưu qua các run trong cùng phiên mở app** (chỉ mất khi tắt game vì chưa có Save/Load).
3. **`3d6 Rarity Ledger` trên HUD:** Bảng tỉ lệ Rarity trong [`Draw_64.gml`](Square&Cirlce/objects/obj_controller/Draw_64.gml#L440-L463) chỉ hiện khi **không có `pending_hero` và không chọn hero trên sân**, không phải hiện thường trực mọi lúc (tuy nhiên khi không chọn hero thì vẫn chiếm cột giữa của thanh dock dưới).

---

## 6. Kiểm tra sơ bộ 7 nghi vấn UI (Mục 7.1 — đối chiếu mã nguồn)

| # | Nghi vấn trong kế hoạch | Kết quả đối chiếu `Draw_64.gml` | Trạng thái |
| :-: | :--- | :--- | :---: |
| **1** | Vùng dưới dồn quá nhiều thứ | Đúng: vùng `y: 594..768` gánh Dice Tray (`24..548`), Hero Card/Ledger (`576..964`, nâng lên `y: 546`), và Begin Wave + Upcoming/Standing (`996..1342`), gây chật chội. | **Đúng** |
| **2** | Chỉ hiện tối đa 2 pill Synergy | Đúng (`Draw_64.gml:34`): `_show_cnt = min(2, array_length(_syns))`, ẩn các Synergy còn thiếu tiến độ nếu không hover. | **Đúng** |
| **3** | `Restart` nằm sát `Speed` | Đúng (`Draw_64.gml:136-144`): `Speed` ở `1094..1198` và `Restart` ở `1210..1346` (chỉ cách `12px`). | **Đúng** |
| **4** | Bảng tỉ lệ Rarity luôn hiện | **Đúng một phần:** Ẩn khi có `pending_hero` hoặc `selected_hero_idx >= 0`, nhưng luôn chiếm cột giữa ở trạng thái mặc định. | **Một phần** |
| **5** | Chưa có Pause; `Esc` chỉ hủy Feed/Swap | Đúng (`Step_0.gml:115-122`): `Esc` chỉ hủy `prep_mode` hoặc bỏ chọn hero; không hoạt động trong `COMBAT`. | **Đúng** |
| **6** | Nút vô hiệu không nói lý do | Đúng (`Draw_64.gml:287, 370-372, 434-438`): Nút chỉ đổi màu xám, không có tooltip giải thích tại sao bị khóa (ngoại trừ `Begin Wave` có subtext ngắn khi trống squad). | **Đúng** |
| **7** | Trận đông đơn vị khó đọc | Đúng về mặt cơ chế (`obj_damage_text` không có trần và không gộp số; không có Squad strip theo dõi hero sống/chết khi đứng chồng nhau). Sẽ chụp ảnh xác minh ở S5 bước 7.0. | **Đúng (chờ ảnh)** |

---

## 7. Trạng thái Khắc phục sau Step S1 (`s1-cleanup`)

Sau 3 commit mã nguồn trên nhánh `s1-cleanup` (`1aabb56`, `a99ecc0`, `6591f3c`), toàn bộ hạng mục `Fix-now` đã được xử lý:

| Nhóm mục Audit | Trạng thái sau S1 | Bằng chứng / Ghi chú |
| :--- | :---: | :--- |
| **A1, A2 (`P0`), A3, A4** | **Đã xử lý** | Tạo [`scr_flow.gml`](Square&Cirlce/scripts/scr_flow/scr_flow.gml) (`scr_flow_set_state`, `scr_flow_cleanup_battlefield`, `scr_flow_check_wave_end` kiểm thắng trước thua, làm rỗng `global.vfx_list` và thêm `cfg.boss_fail_mode: "gameover"`). |
| **B2, B5** | **Đã xử lý** | `scr_action_roll` bỏ qua cập nhật `pity_no_epic_count` khi là Rescue Roll; thêm `scr_action_check_auto_deploy_pending` khi tăng `squad_cap`. |
| **C1, C2, C3 (`P0`), C4, C5** | **Đã xử lý** | `scr_spawn_projectile` snapshot `atk_snap` giúp đạn tiếp tục gây sát thương & VFX khi chủ thể chết; `scr_deal_damage` có guard `_has_live/_atk_snap` và ghi rõ thứ tự xử lý; `taunt_target.state == UNIT_STATE.DIE` được kiểm tra; thêm trần `max_vfx`, `max_damage_text`, `max_projectiles`, `max_ring_vfx` và đưa hằng số skill/boss/status vào `global.cfg` / `*_db`. |
| **E1, E4** | **Đã xử lý** | Thêm [`Other_3.gml`](Square&Cirlce/objects/obj_controller/Other_3.gml) (`Game End` flush telemetry `"exit"`); cache `rarity_odds_cache` & `cached_preview_text` theo `wave` trong `obj_controller`. |
| **E6 (Dead code)** | **Đã xóa** (`1aabb56`) | Xóa `scr_draw_die`, 3 khóa `scr_loc`, `can_attack`, `spawn_time`/`cost` legacy (kèm `overriddenProperties` trên `obj_e_dark_sm`/`obj_e_dark_snake`), `obj_press`, `fnd_text_small`, và 13 sprite thừa. Quét tĩnh sau S1 xác nhận **0** hàm, khóa loc, object, font hoặc sprite thừa. |
| **Tách hành động (`scr_actions`)** | **Đã xử lý** (`6591f3c`) | Tạo [`scr_actions.gml`](Square&Cirlce/scripts/scr_actions/scr_actions.gml) trả `{ok, reason}` cho mọi thao tác người chơi & bot S2. |
| **Còn lại cho S3–S5** | **Theo lộ trình** | `D1/D2/D3/D5` (Level + Awakening ở S3), `C6/E2` (UI layout & component ở S5), `E7` (tên thư mục giữ nguyên để tránh vỡ đường dẫn IDE — xem `D-S1-1`). |

---

## 8. Trạng thái Khắc phục sau Step S2 (`s2-tools`)

- **`B3` (Ma trận chống soft-lock):** **Đã xử lý & xác minh tự động** trong `scr_debug_run_tests()` (`softlock_matrix_B3` — **PASS**) cùng 7 bộ test golden khác (`8/8 PASS`).
- **Tính xác định & Soak test:** `scr_cosmetic_rand.gml` tách hoàn toàn RNG hình ảnh khỏi `global.run_seed`; `deterministic_seed_424242` khớp 100% giữa 2 lần chạy; `400/400` lượt chạy bot tự động (`200 priority` + `200 random`) đạt **`0 STUCK`** và **`0` lỗi schema Telemetry v2** (chi tiết tại [`BALANCE_BASELINE.md`](BALANCE_BASELINE.md)).

---

## 9. Trạng thái Khắc phục sau Step S3 (`s3-level-awaken`)

- **`D1, D2, D3, D5` (Star → Level 1..9 + Awakening 3/6/9):** **Đã xử lý hoàn toàn.**
  - `grep` các từ khóa `\bstar\b | star_ | ★ | \bStar\b` trên toàn bộ `Square&Cirlce` = **`0` kết quả**.
  - `scr_hero_recalc_stats()` là hàm duy nhất tính chỉ số theo đúng 5 bước mục 5.4; `scr_hero_rebuild_mods()` tổng hợp `hero.mods` từ `picks`; `scr_tactics_cast_skill()` đọc toàn bộ modifier từ `hero.mods`.
  - **18/18 Golden Tests PASS** (bao gồm đủ 15 ca mục 5.9).
- **Còn lại cho S4–S6:** `C6/E2` (UI layout & component ở S5), `R-S2-1` (Combat Overtime / Enrage chống bế tắc Summoner ở S4/S6).
