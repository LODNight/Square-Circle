# Square & Circle — Báo Cáo Tổng Hợp Dự Án (Project Report)

> **Tài liệu hợp nhất toàn bộ dự án Square & Circle** (GameMaker Studio 2): từ tổng quan hệ thống, chuyển đổi kiến trúc, thiết kế gameplay/combat/chiến thuật, UI/UX tabletop, art pipeline & công cụ tự động hóa, đến tiến độ Alpha (Phase 0–5), sổ đăng ký rủi ro (`P0`/`P1`/`P2`) và kế hoạch hành động tiếp theo.  
> **Cập nhật theo hiện trạng mã nguồn:** Mốc baseline Git `eda5d70` (`alpha-start`) và các thay đổi Phase 1–3 trong working tree hiện tại.

---

## 1. Tổng quan Dự án & Lịch sử Chuyển đổi (Executive Summary)

### 1.1. Thông tin chung

| Hạng mục | Giá trị / Trạng thái hiện tại |
| :--- | :--- |
| **Tên dự án** | **Square & Circle** (thư mục `.yyp`: `Square&Cirlce`) |
| **Engine** | GameMaker Studio 2 (`resourceVersion: 2.0`) |
| **Thể loại** | **Tabletop Dice-Roll Auto-Battler / Wave Survival** |
| **Độ phân giải gốc** | `1366x768` (hỗ trợ resize cửa sổ & fullscreen `F11` / `Alt+Enter`, tự scale `1280x720` trên màn hình nhỏ) |
| **Ngôn ngữ hiển thị** | Tiếng Anh (`EN`) làm ngôn ngữ gốc qua bảng `global.loc` |
| **Trạng thái hiện tại** | **Hoàn thành code Phase 0–3** (chờ playtest **Gate A** & **Gate B**; còn **Phase 4–5**) |

### 1.2. Quá trình chuyển đổi từ Prototype sang Tabletop Auto-Battler

Dự án đã trải qua bước chuyển mình lớn về định hướng thiết kế và kiến trúc:

1. **Giai đoạn Prototype ban đầu ([`PROJECT.md`](PROJECT.md), 28/04/2026):** Là một mini-game **Tower Defense / Combat Simulation 2D** điều khiển bằng phím tắt (`1–4`, `Q`) qua `obj_spawner` và `src_spawner_manager.gml` để sinh lính tấn công nhà (`obj_tower_player`, `obj_tower_enemy`).
2. **Giai đoạn Chuyển hướng Tabletop Dice-Roll Auto-Battler (commit `eda5d70` / `alpha-start` & Phase 1–3):**
   - Loại bỏ cơ chế Tower Defense thủ công (`obj_spawner`, `src_spawner_manager`, `obj_tower_player`, `obj_tower_enemy`, `obj_a_h_*`), chuyển hoàn toàn sang phòng đấu `rm_lv1` với chủ đề bàn chơi gỗ walnut, khay nỉ xanh, thẻ giấy da và con dấu sáp đỏ.
   - Bổ sung hệ thống **tung xúc xắc 2 bước (`1d6` Role + `3d6` Rarity)**, cơ chế **Place / Swap / Feed (Star Up) / Sell**, **6 Role**, **6 Rarity**, **3 nhánh Variant**, **5 Synergy**, **Boss Relic**, **5 loại Enemy + 2 Boss**, **Pixel Art 42 Hero** và **Telemetry JSONL**.

### 1.3. Bốn quyết định thiết kế đã chốt (Phase 0)

| Hạng mục | Quyết định đã chốt | Ý nghĩa & Ghi chú triển khai |
| :--- | :--- | :--- |
| **Squad Cap (Giới hạn đội hình)** | Khởi đầu **4 slot**, tự mở thêm `+1` slot tại các mốc **Wave 3, 6, 10, 14** (tối đa **8 slot** tự nhiên) + Relic `Extra Seat` / `Warlord's Banner` | Ép người chơi cân nhắc giữa **Place** (đặt thêm quân) và **Feed** (ghép sao), tránh spam số lượng tướng vô hạn gây tụt FPS và gãy cân bằng. |
| **Mở khóa Variant (`Knight`, `Heavy Armor`, `Mercenary`)** | Tự động **Ascend (Thăng hạng)** khi Hero tuyến đầu (`Warrior`, `Tank`, `Assassin`) bậc **Epic** hoặc **Legendary** đạt mốc **3★** | Tái sử dụng trực tiếp hệ thống Star Up thành cột mốc tiến hóa rõ rệt cả về ngoại hình lẫn kỹ năng. |
| **Win Condition & Độ dài run** | Thắng tại **Boss Wave 20**, mở màn hình Victory kèm tùy chọn tiếp tục **Endless Mode**; độ dài 1 run mục tiêu **20–30 phút** | Tạo điểm kết thúc rõ ràng để kiểm thử và cân bằng đường cong sức mạnh trước khi bước vào vòng lặp Endless. |
| **Ngôn ngữ gốc** | **Tiếng Anh (`EN`)** làm ngôn ngữ gốc, toàn bộ UI text đi qua bảng `global.loc` ngay từ Phase 1 | Giữ bộ `fnt_*` ASCII (`32..127`) gọn nhẹ cho bản Alpha; sẵn sàng mở rộng Tiếng Việt sau Gate B. |

### 1.4. Kiểm kê tài nguyên trong [`Square&Cirlce.yyp`](Square&Cirlce/Square&Cirlce.yyp)

| Nhóm tài nguyên | Số lượng | Chi tiết đã xác minh |
| :--- | :---: | :--- |
| **Tổng tài nguyên (Resources)** | **164** | Đăng ký trong `Square&Cirlce.yyp` (sau S1 dọn dead code + S2 công cụ đo đạc) |
| **Sprites** | **133** | Gồm **126 sprite Hero** (`42` Hero × `3` anim: `idle`, `run`, `attack`) + `6` sprite Enemy cũ + `spr_ground` |
| **Objects** | **11** | `obj_controller`, hệ `obj_unit_parent`, projectile, vfx, damage text, ground (đã xóa `obj_press`) |
| **Scripts** | **16** | Kiến trúc module hóa hoàn toàn (đã bổ sung `scr_flow`, `scr_actions`, `scr_cosmetic_rand`, `scr_debug`, `scr_bot`) |
| **Fonts** | **3** | `fnt_title`, `fnt_body`, `fnt_caption` (ASCII `32..127`, đã xóa `fnd_text_small`) |
| **Rooms** | **1** | `rm_lv1` (`rm_menu` đã được gỡ tạm ở working tree để dựng lại ở Phase 4) |
| **Sounds** | **0** | Thư mục âm thanh chưa có tài nguyên (thuộc Phase 4) |
| **Texture Groups** | **3** | `Default` (UI/enemies), `tg_heroes_low` (Common/Uncommon/Rare), `tg_heroes_high` (Epic/Legendary/Mystic/Variant) |

---

## 2. Kiến trúc Hệ thống & Bản đồ Mã nguồn (System Architecture & Codebase Map)

### 2.1. Luồng trạng thái & dữ liệu chính (Runtime Architecture)

```mermaid
flowchart TD
    PREP["GAME_STATE.PREP\nChuẩn bị đội hình"] -->|Nhấn Roll / Phím R| DICE["scr_dice_roll_hero\n1d6 Role + 3d6 Rarity + Pity"]
    DICE -->|Squad nhỏ hơn Cap| AUTO["Auto-Place vào vòng tròn triệu hồi"]
    DICE -->|Squad đã đầy Cap| TRAY["Pending Hero Tray\nSwap / Feed / Sell"]
    AUTO --> PREP
    TRAY --> PREP
    PREP -->|Nhấn Begin Wave / Space| COMBAT["GAME_STATE.COMBAT\nVòng lặp repeat sim_speed"]
    COMBAT --> SPAWN["scr_wave_spawn_enemy\nSpawn quái theo queue"]
    COMBAT --> UNIT["scr_unit_control_states\nIDLE / MOVE / ATTACK / DIE (kèm cast Skill)"]
    UNIT --> LOGIC["scr_deal_damage & scr_tactics_cast_skill\nProjectile / VFX / Damage Text"]
    LOGIC -->|Hết Hero tại Wave thường & Còn mạng| RETRY["Mất 1 Life +10g Comeback\nQuay lại PREP"]
    RETRY --> PREP
    LOGIC -->|Hết Hero tại Boss Wave hoặc Hết mạng| OVER["GAME_STATE.GAME_OVER\nscr_telemetry_flush_run"]
    LOGIC -->|Dọn hết Enemy ở Wave 20| VIC["GAME_STATE.VICTORY\nEndless Mode hoặc New Run"]
    LOGIC -->|Dọn hết Enemy ở Boss Wave khác| RELIC["GAME_STATE.RELIC_CHOICE\nChọn 1 trong 3 Boss Relic"]
    RELIC --> PREP
    VIC -->|Chọn Endless Mode| RELIC
    VIC -->|New Run| PREP
    OVER -->|Play Again| PREP
```

### 2.2. Cấu trúc thư mục Workspace

```text
Square_Circle_all/
├── Square&Cirlce/              # Project GameMaker Studio 2 chính
│   ├── Square&Cirlce.yyp       # Manifest tài nguyên (161 resources, 3 Texture Groups)
│   ├── objects/                # 11 GM Objects
│   ├── scripts/                # 13 GML Scripts module hóa
│   ├── sprites/                # 133 GM Sprites (gồm 126 sprite 42 Hero)
│   ├── rooms/                  # rm_lv1 (1366x768)
│   ├── fonts/                  # fnt_title, fnt_body, fnt_caption
│   └── options/windows/        # options_windows.yy (sharp pixel, resizable, fullscreen)
├── art/                        # Kho asset thô, bộ export 2x & web catalog
│   ├── common_heroes/          # 6 Common Hero + style_contract.json + palette.hex
│   ├── tiers/                  # 30 Tier Hero (Uncommon -> Mystic)
│   ├── variants/               # 6 Fighter Branch Variants + manifest.json
│   ├── combat_fx/              # 14 PixelFX (combat/boss/projectile/ui) + QA contact sheet
│   └── viewer/                 # Web Art Catalog Viewer (index.html & *-data.js)
├── tools/                      # Công cụ Python tự động hóa pipeline
│   ├── import_hero_sprites.py  # Sinh .yy + cập nhật .yyp cho 42 Hero (126 sprites)
│   └── build_combat_fx.py      # Render 14 hiệu ứng PixelFX & sinh dữ liệu web viewer
├── backups/                    # Backup cục bộ (bỏ qua trong .gitignore)
├── version/                    # File gói .yyz cũ (1_0_0, 1_0_1)
├── PROJECT.md                  # Phân tích kiến trúc prototype cũ (28/04/2026)
├── ROADMAP_AND_RISKS.md        # Phân tích rủi ro đầy đủ & lộ trình 6 giai đoạn thương mại
├── ROADMAP_ALPHA.md            # Lộ trình rút gọn cho bản build nội bộ Alpha (Phase 0-5)
└── PROJECT_REPORT.md           # Tài liệu báo cáo tổng hợp này
```

### 2.3. Danh sách 13 GML Scripts

| Script | Vai trò chính | Các hàm / dữ liệu trọng tâm |
| :--- | :--- | :--- |
| [`global_.gml`](Square&Cirlce/scripts/global_/global_.gml) | Khai báo toàn bộ Enum cốt lõi | `UNIT_STATE`, `GAME_STATE`, `PREP_MODE`, `HERO_ROLE`, `HERO_RARITY` |
| [`scr_actions.gml`](Square&Cirlce/scripts/scr_actions/scr_actions.gml) | Bộ hành động người chơi & bot (`{ok, reason}`) | `scr_action_roll()`, `scr_action_finish_roll()`, `scr_action_place()`, `scr_action_check_auto_deploy_pending()`, `scr_action_swap()`, `scr_action_feed_pending()`, `scr_action_feed_squad()`, `scr_action_sell_squad()`, `scr_action_sell_pending()`, `scr_action_begin_wave()`, `scr_action_pick_relic()`, `scr_action_continue_endless()`, `scr_action_restart()`, `scr_action_cycle_speed()` |
| [`scr_flow.gml`](Square&Cirlce/scripts/scr_flow/scr_flow.gml) | Điều phối trạng thái & kiểm tra thắng/thua wave | `scr_flow_can_transition()`, `scr_flow_set_state()`, `scr_flow_cleanup_battlefield()`, `scr_flow_check_wave_end()` |
| [`scr_game_data.gml`](Square&Cirlce/scripts/scr_game_data/scr_game_data.gml) | Cơ sở dữ liệu cân bằng & Hero factory | `scr_game_data_init()`, `global.cfg`, `global.role_db`, `global.hero_sprite_db`, `global.rarity_db`, `global.enemy_db`, `scr_hero_create()`, `scr_hero_recalc_stats()`, `scr_hero_check_ascend()`, `scr_hero_absorb()`, `scr_hero_apply_to_instance()` |
| [`scr_dice_system.gml`](Square&Cirlce/scripts/scr_dice_system/scr_dice_system.gml) | Logic tung xúc xắc & render xúc xắc 3D | `scr_dice_get_rarity_odds()`, `scr_dice_sum_to_rarity()`, `scr_dice_roll_hero()`, `scr_dice_bounce_state()`, `scr_draw_die_3d()` |
| [`scr_wave_system.gml`](Square&Cirlce/scripts/scr_wave_system/scr_wave_system.gml) | Xây dựng wave, scale quái & Boss | `scr_wave_is_boss()`, `scr_wave_apply_enemy_stats()`, `scr_wave_build_queue()`, `scr_wave_get_preview_text()`, `scr_wave_spawn_enemy()`, `scr_count_alive_heroes()`, `scr_count_alive_enemies()` |
| [`scr_tactics.gml`](Square&Cirlce/scripts/scr_tactics/scr_tactics.gml) | Skill, Variant, Synergy & Boss Relic | `scr_tactics_init()`, `scr_tactics_calc_team_mods()`, `scr_tactics_build_relic_choices()`, `scr_tactics_cast_skill()` |
| [`src_combat_logic.gml`](Square&Cirlce/scripts/src_combat_logic/src_combat_logic.gml) | Sát thương, giáp, né, khiên, đạn & VFX | `scr_spawn_damage_text()`, `scr_spawn_vfx()`, `scr_spawn_projectile()`, `scr_deal_damage()`, `scr_heal_target()`, `scr_damage_text_step()` |
| [`unit_function.gml`](Square&Cirlce/scripts/unit_function/unit_function.gml) | AI tìm mục tiêu & State Machine đơn vị | `scr_unit_find_target()`, `scr_unit_control_states()`, `scr_unit_state_move()`, `scr_unit_state_attack()`, `scr_unit_state_die()` |
| [`scr_ui_tabletop.gml`](Square&Cirlce/scripts/scr_ui_tabletop/scr_ui_tabletop.gml) | Bảng màu Tabletop & vẽ UI/Shape | `scr_ui_palette()`, `scr_ui_draw_wood_panel()`, `scr_ui_draw_felt_tray()`, `scr_ui_draw_hp_bar()`, `scr_draw_unit_shape()` |
| [`scr_display.gml`](Square&Cirlce/scripts/scr_display/scr_display.gml) | Đồng bộ độ phân giải, resize & fullscreen | `scr_display_init()`, `scr_display_sync_gui()`, `scr_display_update()` |
| [`scr_loc.gml`](Square&Cirlce/scripts/scr_loc/scr_loc.gml) | Quản lý chuỗi ngôn ngữ UI | `scr_loc_init("en")`, `scr_loc(_key, _args)` |
| [`scr_telemetry.gml`](Square&Cirlce/scripts/scr_telemetry/scr_telemetry.gml) | Ghi log playtest JSONL tự động | `scr_telemetry_new_run()`, `scr_telemetry_record_roll()`, `scr_telemetry_record_relic()`, `scr_telemetry_record_wave()`, `scr_telemetry_flush_run()` |

### 2.4. Danh sách 11 GM Objects & Tài sản Legacy đã dọn

| Object | Vai trò trong kiến trúc hiện tại |
| :--- | :--- |
| `obj_controller` | Bộ não trung tâm (`depth = -900`): quản lý kinh tế, `squad`, roll xúc xắc, drag-drop, tiến trình wave, tốc độ `sim_speed`, HUD tabletop, Relic/Victory/Game Over modal và telemetry (gồm `Other_3.gml` flush khi đóng app). |
| `obj_unit_parent` | Lớp cha của toàn bộ unit trên sân: giữ state machine, chỉ số combat, thanh HP/Shield/Mana, status dots và boss telegraph ring. |
| `obj_player_unit` | Kế thừa `obj_unit_parent`, đại diện cho Hero phe người chơi (`is_hero = true`, `side = 1`). |
| `obj_enemy_unit` | Kế thừa `obj_unit_parent`, lớp cha của quái và cũng là object trực tiếp cho các quái vẽ hình học mới (`Goblin Archer`, `Orc Brute`, `Iron Warlord`, `Dread Overlord`). |
| `obj_e_orc_sworld` | Enemy Orc cận chiến (kế thừa `obj_enemy_unit`, dùng sprite cũ). |
| `obj_e_dark_sm` | Enemy Dark Summoner tầm xa (kế thừa `obj_enemy_unit`, bắn `dark_bolt` và gọi 2 `obj_e_dark_snake`). |
| `obj_e_dark_snake` | Enemy Snake tốc độ cao (kế thừa `obj_enemy_unit`, được scale chuẩn hóa qua `scr_wave_apply_enemy_stats()`). |
| `obj_projectile` | Đạn định hướng (`arrow`, `orb`, `heal`, `dark_bolt`), mang `atk_snap` để xử lý sát thương ngay cả khi chủ thể đã chết giữa đường bay. |
| `obj_vfx` | Hiệu ứng hình học trong bản Alpha (`slash`, `impact`, `arcane`, `heal`, `boss_slam`, `ring`). |
| `obj_damage_text` | Chữ nổi sát thương, chí mạng (`-X!`), hồi máu (`+X`), `"DODGE"` và tên skill/boss ability. |
| `obj_ground` | Vẽ bàn chiến đấu Tabletop, thảm nỉ và vòng tròn triệu hồi (`Draw_0.gml`). |

> [!NOTE]
> **Dọn dẹp Legacy đã thực hiện:** Đã gỡ `obj_spawner`, `src_spawner_manager`, `obj_tower_player`, `obj_tower_enemy`, `obj_a_h_*`, `obj_press`, `fnd_text_small` và toàn bộ 13 sprite legacy (`spr_a_h_*`, `spr_tower_*`, `spr_main_content`). `rm_menu` hiện đã được gỡ tạm khỏi `Square&Cirlce.yyp` để xây dựng lại bài bản ở Phase 4.

### 2.5. Enums & Cấu hình Toàn cục (`global.cfg`)

- **Enums ([`global_.gml`](Square&Cirlce/scripts/global_/global_.gml)):**
  - `UNIT_STATE`: `IDLE`, `MOVE`, `ATTACK`, `DIE`
  - `GAME_STATE`: `PREP`, `COMBAT`, `RELIC_CHOICE`, `VICTORY`, `GAME_OVER`
  - `PREP_MODE`: `NORMAL`, `FEED`, `FEED_SQUAD`, `SWAP`
  - `HERO_ROLE`: `WARRIOR`, `TANK`, `ASSASSIN`, `MAGE`, `ARCHER`, `SUPPORT`
  - `HERO_RARITY`: `COMMON`, `UNCOMMON`, `RARE`, `EPIC`, `LEGENDARY`, `MYSTIC`
- **Hằng số cân bằng & hệ thống `global.cfg` ([`scr_game_data.gml`](Square&Cirlce/scripts/scr_game_data/scr_game_data.gml#L13-L48)):**
  - Kinh tế & vòng lặp: `start_gold`: `50` | `max_lives`: `3` | `base_roll_cost`: `10` | `roll_cost_step`: `5` | `squad_cap_base`: `4` | `squad_cap_milestones`: `[3, 6, 10, 14]` | `victory_wave`: `20` | `boss_fail_mode`: `"gameover"` | `comeback_gold`: `10` | `rescue_rolls_max`: `2` | `pity_epic_threshold`: `10` | `defense_k`: `100` | `sim_speed_levels`: `[1, 2, 3]`.
  - Hằng số combat, status, arena & trần instance (bổ sung ở S1): `mana_gain_attack`: `22` | `mana_gain_hurt`: `8` | `slow_move_mult`: `0.6` | `slow_cd_mult`: `0.7` | `haste_cd_mult`: `1.3` | `burn_tick_interval`: `30` | `arena_min_x/max_x/min_y/max_y`: `48 / 1318 / 175 / 545` | `assassin_target_max_x`: `1260` | `shadow_step_offset_x/min_x/max_x`: `24 / 64 / 1300` | `boss_ability_every_n`: `3` | `boss_telegraph_ticks`: `45` | `shield_cap_ratio`: `0.6` | `heavy_armor_shield_cap_ratio`: `0.75` | `max_vfx`: `80` | `max_damage_text`: `60` | `max_projectiles`: `120` | `max_ring_vfx`: `40`.

---

## 3. Thiết kế Gameplay, Xúc xắc & Kinh tế (Core Loop, Dice & Economy)

### 3.1. Hệ thống Tung Xúc Xắc 2 Bước (`1d6` + `3d6`)

Mỗi lượt Roll tung đồng thời **1 viên xúc xắc Role (`1d6`)** quyết định vai trò (6 class xác suất đều `1/6`) và **3 viên xúc xắc Rarity (`3d6`)** lấy tổng từ `3..18` (216 tổ hợp) để phân định độ hiếm:

| Rarity | Tổng `3d6` | Số tổ hợp (/216) | Xác suất | Hệ số Stat (`mult`) | Giá bán gốc (`sell_gold`) | EXP hiến tế (`absorb_val`) |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **Common** | `3–8` | 56 | **25.9%** | `1.0x` | `5g` | `1` |
| **Uncommon** | `9–11` | 79 | **36.6%** | `1.25x` | `8g` | `2` |
| **Rare** | `12–13` | 46 | **21.3%** | `1.55x` | `12g` | `3` |
| **Epic** | `14–15` | 25 | **11.6%** | `1.95x` | `18g` | `5` |
| **Legendary** | `16–17` | 9 | **4.2%** | `2.5x` | `28g` | `8` |
| **Mystic** | `18` | 1 | **0.46%** | `3.5x` | `50g` | `12` |

- **Bảo hiểm xui (Pity):** Sau `10` lần roll liên tiếp không ra Epic+, lần roll kế tiếp bắt buộc ra **Epic trở lên (`sum >= 14`)**.
- **Bonus Relic:** Relic `Loaded Die` cộng `+1` vào tổng `3d6` (kẹp trần `18`).
- **Hiệu ứng 3D Tabletop:** `scr_dice_bounce_state` tạo quỹ đạo nảy 3 nhịp lệch pha (`stagger`), trượt ngang và squash-stretch kèm ánh đèn đồng thau trên khay nỉ xanh.

### 3.2. Kinh tế, Squad Cap & Cơ chế Chống Soft-lock

- **Chi phí Roll:** Giá roll khởi đầu mỗi wave là `10g` và tăng thêm `+5g` sau mỗi lần roll trong cùng wave; sang wave mới được reset về mức gốc. Khi có Relic `Merchant's Ledger`, giá gốc giảm `2g` (tối thiểu `5g`) và bước tăng giảm `1g` (tối thiểu `2g`).
- **Auto-Place & Pending Tray:**
  - Nếu `array_length(squad) < get_squad_cap()`, tướng roll ra được **tự động đặt lên bàn** ở vị trí tối ưu (frontline `x: 400..600`, backline `x: 130..355`, `y: 205..515`, tránh chồng chéo `>= 52px`).
  - Nếu đội hình đã đầy `squad_cap`, tướng nằm ở **Pending Hero Tray** để người chơi chọn **Swap** (đổi chỗ với 1 tướng trên bàn), **Feed** (hiến tế tăng EXP/Star cho tướng trên bàn), hoặc **Sell** (thu hồi vàng).
- **Chống Soft-lock toàn diện:**
  - `can_sell_squad_hero()` và `can_sell_pending_hero()` **chặn bán tướng cuối cùng** nếu tổng vàng sau khi bán không đủ roll và không còn lượt Rescue Roll.
  - **Rescue Roll:** Tối đa **2 lần/run** roll miễn phí khi `squad == 0`, `pending_hero == undefined` và vàng `< get_roll_cost()`.
  - **Thưởng Wave & Comeback:**
    - Thắng wave: thưởng `25 + wave * 5` vàng (thêm `+25g` nếu là Boss Wave).
    - Thua wave thường: mất `1` mạng (`lives_left--`), nhận `+10g` vàng comeback và được thử lại wave đó ở `PREP`.
    - Thua Boss Wave (mỗi 5 wave): kết thúc run ngay lập tức (`GAME_OVER`).
  - **Surrender / Restart nhanh:** Nút `Restart` góc trên phải yêu cầu **bấm 2 lần xác nhận** trong 3 giây (180 frames) để tránh bấm nhầm.

### 3.3. Tiến hóa Star Up, Feed & Hoàn trả Vàng

- **Công thức nhân chỉ số theo Sao:**
  $$\text{star\_mult} = 1 + (\text{star} - 1) \times 0.25$$
- **Ngưỡng EXP lên Sao (`exp_next`):** Khởi đầu ở `1★` cần `3` EXP; sau mỗi lần lên sao, ngưỡng mới là `2 + star * 2` (`2★ -> 3★` cần `6` EXP, `3★ -> 4★` cần `8` EXP).
- **Công thức Feed (`scr_hero_get_feed_exp`):**
  - Giá trị gốc là `absorb_val` theo Rarity; nếu tướng làm nguyên liệu đã `star > 1`, EXP được bảo toàn theo công thức `absorb_val * star + floor(exp * 0.5)`.
  - Nếu **cùng Role**, tổng EXP nhận được nhân **1.5x** (`ceil`).
- **Giá bán lại (`scr_hero_get_sell_value`):**
  $$\text{sell\_value} = \text{round}\left(\text{sell\_gold} \times (1 + (\text{star} - 1) \times 0.5)\right)$$

---

## 4. Hệ thống Chiến đấu, AI & Chiều sâu Chiến thuật (Combat, AI & Tactics)

### 4.1. Công thức Sát thương, Giáp & Hiệu ứng Combat

Để khắc phục lỗi Tank bậc cao bất tử khi dùng giáp trừ thẳng (Flat Defense) trước đây, Phase 1 đã chuẩn hóa công thức **giảm sát thương tiệm cận (Diminishing Returns)** trong [`src_combat_logic.gml`](Square&Cirlce/scripts/src_combat_logic/src_combat_logic.gml#L112-L119):

$$\text{eff\_def} = \max\left(0,\ \text{def} \times (1 - \text{armor\_pierce})\right)$$
$$\text{dmg} = \max\left(1,\ \text{round}\left(\text{atk} \times \text{mult} \times \frac{100}{100 + \text{eff\_def}} \times \text{rand}(0.9..1.1)\right)\right)$$

- **Mục tiêu Time-To-Kill (TTK) cho Tank** (so với 1 Orc):
  - Wave 1 Common `1★` Tank (`240 HP`, `18 Def`, giảm còn `84.7%` dmg) vs `24 Atk` (~20 dmg/hit) $\rightarrow$ **~12 đòn**.
  - Wave 10 Epic `2★` Tank (`585 HP`, `44 Def`, giảm còn `69.4%` dmg) vs `50 Atk` (~35 dmg/hit) $\rightarrow$ **~17 đòn**.
  - Wave 20 Mystic `3★` Tank (`1260 HP`, `95 Def`, giảm còn `51.3%` dmg) vs `79 Atk` (~41 dmg/hit) $\rightarrow$ **~31 đòn**.
- **Luồng xử lý đòn đánh (`scr_deal_damage`):**
  1. **Dodge:** Roll `0..99 < target.dodge` $\rightarrow$ né hoàn toàn và hiện floating text `"DODGE"`.
  2. **Crit:** Khi kích hoạt chí mạng (từ skill hoặc Synergy `Swift Hunt`), sát thương nhân `crit_mult` (`1.6x` mặc định) và hiện chữ vàng đồng `-X!`.
  3. **Shield:** Lớp khiên hấp thụ sát thương trước khi trừ vào `hp` (tối đa bằng `60% max_hp`, hoặc `75%` với Heavy Armor `Iron Bastion`).
  4. **Reflect:** Biến thể `Heavy Armor` phản lại `25%` sát thương khi đang có khiên.
  5. **Lifesteal:** Hút máu theo tỷ lệ `lifesteal` của kẻ tấn công.
  6. **AoE Splash:** Gây sát thương lan theo `aoe_ratio` trong `aoe_radius` lên đúng `attacker.target_type`.
- **Cơ chế Mana & Status Effects:**
  - Hero nhận `+22 * mana_gain_mult` Mana mỗi đòn đánh thường và `+8 * mana_gain_mult` Mana khi chịu sát thương (nếu còn sống). Đủ `max_mana` ở đòn kế tiếp sẽ tự tung Active Skill.
  - 4 trạng thái chiến đấu: **Taunt** (ép mục tiêu đánh Tank), **Slow** (`-40%` tốc chạy, `-30%` tốc đánh), **Haste** (`+30%` tốc đánh), **Burn DoT** (gây sát thương lửa mỗi `30` ticks).

### 4.2. Bảng 6 Hero Roles & Kỹ năng Chủ động (`Active Skills`)

| Role | Vị trí | Base HP / Atk / Def | Rng / Spd / Move / Dodge | Kỹ năng (`Max Mana`) | Hiệu ứng Kỹ năng |
| :--- | :---: | :---: | :---: | :--- | :--- |
| **Warrior** | Frontline | `130 / 18 / 8` | `20 / 45 / 4.5 / 5%` | **Whirlwind Cleave** (`80`) | Chém lan bán kính `85px` gây `145%` ATK. |
| **Tank** | Frontline | `240 / 10 / 18` | `18 / 75 / 3.5 / 2%` | **Iron Bastion** (`80`) | Tạo khiên `35%` Max HP, xung kích `95px` (`90%` ATK) và Taunt `180px` trong `180` ticks. |
| **Assassin** | Frontline | `95 / 26 / 4` | `20 / 35 / 6.5 / 20%` | **Shadow Step** (`70`) | Lướt ra tuyến sau kẻ địch (`x <= 1260`), đánh đòn Crit chắc chắn `220%` ATK (không thể né). |
| **Mage** | Backline | `90 / 20 / 4` | `190 / 70 / 4.0 / 4%` | **Arcane Frost Nova** (`90`) | Nổ AoE `135%` ATK (bán kính `×1.35`), gây Slow & Burn (`25%` ATK/tick) trong `180` ticks. |
| **Archer** | Backline | `85 / 22 / 3` | `260 / 55 / 4.2 / 8%` | **Piercing Volley** (`80`) | Bắn `3` mũi tên tới tối đa `3` mục tiêu, `125%` ATK và xuyên `35%` giáp. |
| **Support** | Backline | `110 / 16 / 6` | `220 / 65 / 4.0 / 5%` | **Sanctuary Hymn** (`80`) | Hồi máu `2` đồng minh yếu nhất (`160%` ATK) và buff Haste (`+30%` tốc đánh) bán kính `220px`. |

### 4.3. Ba nhánh Tiến hóa Variant (`3★` Epic / Legendary Frontline)

| Variant | Nhánh gốc | Hệ số Stat (`HP / ATK / DEF / Dodge`) | Kỹ năng Nâng cấp | Hiệu ứng Đặc biệt |
| :--- | :--- | :---: | :--- | :--- |
| **Knight** | Warrior (`3★` Epic/Leg) | `1.15x / 1.20x / 1.15x / +0` | **Royal Judgment** | Chém lan `175%` ATK bán kính `110px` + tạo khiên `20%` Max HP. |
| **Heavy Armor** | Tank (`3★` Epic/Leg) | `1.25x / 1.05x / 1.30x / +0` | **Juggernaut Aegis** | Tạo khiên `50%` Max HP, Taunt rộng `240px` (`240` ticks) + **Phản `25%` sát thương** khi còn khiên. |
| **Mercenary** | Assassin (`3★` Epic/Leg) | `1.10x / 1.25x / 1.05x / +8%` | **Executioner's Mark** | Crit `260%` ATK, hồi máu bằng `30%` sát thương gây ra & nhận lại `35` Mana nếu kết liễu mục tiêu. |

### 4.4. Năm Đội hình Synergy (`scr_tactics_calc_team_mods`)

| Synergy | Điều kiện kích hoạt | Hiệu ứng đội hình |
| :--- | :--- | :--- |
| **Iron Wall** | `2+ Tanks` | `+15` Def cho toàn đội & `10%` Max HP khiên đầu trận. |
| **Blade Fury** | `2+ Warriors` | Các Warrior nhận `+15%` ATK & `+15%` Lifesteal. |
| **Arcane Surge** | `2+ Mages` | Mage tăng `+25%` bán kính AoE; toàn đội tăng `+25%` tốc độ hồi Mana. |
| **Swift Hunt** | `2+ Assassins` hoặc `2+ Archers` | Assassin & Archer nhận `+20%` tỷ lệ Crit & `+15%` tốc độ đánh. |
| **Vanguard Unity** | `4+ Role khác nhau` | Toàn đội nhận `+15%` ATK & `+12%` Max HP. |

### 4.5. Boss Relics (6 Relic Độc nhất + 3 Relic Endless)

Sau khi vượt qua các Boss Wave (`5, 10, 15, ...`), người chơi chọn `1 trong 3` Relic trong trạng thái `GAME_STATE.RELIC_CHOICE`:

- **6 Relic Độc nhất (`global.relic_db`):**
  1. `Extra Seat`: `+1` Squad Cap ngay lập tức.
  2. `Loaded Die`: `+1` vào tổng tung xúc xắc `3d6` (tối đa `18`).
  3. `Merchant's Ledger`: Giảm `2g` giá roll cơ bản & giảm `1g` bước tăng giá mỗi wave.
  4. `Vampiric Seal`: Toàn bộ Hero nhận `+12%` Lifesteal.
  5. `Arcane Hourglass`: Bắt đầu combat với `50%` Mana & `+20%` tốc độ hồi Mana.
  6. `Commander's Seal`: Toàn đội nhận `+18%` ATK & `+15%` Max HP.
- **3 Relic Dự phòng / Endless lặp lại (`global.relic_fallback_db`):** `Royal Treasury` (`+60g`), `Warlord's Banner` (`+1` Squad Cap), `Veteran's Drill` (`+10%` ATK vĩnh viễn toàn đội).

### 4.6. Hệ thống Quái vật, Boss & Wave Scaling

- **Công thức Scale Wave (`scr_wave_build_queue`):**
  - $\text{hp\_mult} = 1 + (\text{wave} - 1) \times 0.18$ | $\text{atk\_mult} = 1 + (\text{wave} - 1) \times 0.12$
  - Boss nhận thêm hệ số `1.4x HP` và `1.15x ATK`; xuất hiện mỗi 5 wave (`Boss Wave 5, 15, ...` là `Iron Warlord`; `Boss Wave 10, 20, ...` là `Dread Overlord`).
- **Tất cả phép đo tầm đánh** đã được chuẩn hóa bằng `point_distance(x, y, target.x, target.y) - (unit_radius + target.unit_radius)` để không bị lệch bởi kích thước collision mask.

| Key | Tên | Render | Max HP / Atk / Def | Rng / Spd / Move / Dodge | Vai trò & Đặc tính |
| :--- | :--- | :--- | :---: | :---: | :--- |
| `orc` | Orc | Sprite cũ | `110 / 24 / 5` | `16 / 110 / 5.0 / 2%` | Cận chiến chuẩn từ Wave 1. |
| `snake` | Snake | Sprite cũ (`0.4x`) | `35 / 10 / 4` | `14 / 90 / 7.0 / 6%` | Nhanh, swarm từ Wave 2 hoặc do Summoner/Boss gọi. |
| `archer` | Archer | Shape (`goblin_archer`) | `65 / 16 / 3` | `210 / 105 / 4.8 / 8%` | Đánh xa tuyến sau từ Wave 3 (bắn `arrow`), tạo đất diễn cho Assassin. |
| `summoner` | Summoner | Sprite cũ | `180 / 18 / 7` | `160 / 240 / 4.5 / 2%` | Tuyến sau từ Wave 3, bắn `dark_bolt` và gọi 2 Snake đã scale theo wave. |
| `brute` | Brute | Shape (`orc_brute`) | `210 / 20 / 28` | `18 / 135 / 3.4 / 0%` | Khiên/giáp dày từ Wave 4, khắc chế sát thương nhỏ, yếu trước Mage/xuyên giáp. |
| `boss_warlord` | Warlord | Shape (`boss_warlord`) | `420 / 34 / 18` | `26 / 115 / 3.8 / 4%` | Boss Wave lẻ (5, 15...): cứ 3 đòn lại gồng telegraph 45 ticks rồi giáng `WARLORD SLAM!` (`160%` ATK AoE `120px`). |
| `boss_dread` | Overlord | Shape (`boss_dread`) | `380 / 30 / 12` | `190 / 130 / 3.6 / 6%` | Boss Wave chẵn (10, 20...): bắn `dark_bolt`; cứ 3 đòn lại tung `DREAD NOVA!` (`145%` ATK AoE `145px`) + gọi 2 Snake. |

---

## 5. UI/UX Tabletop, Display, Localization & Telemetry

### 5.1. Ngôn ngữ hình ảnh Tabletop & Điều khiển

- **Bảng màu đồng bộ (`scr_ui_palette`):** Gỗ Walnut (`#3B2618`, `#26180F`), gỗ Oak (`#6B472B`, `#8A603C`), thảm nỉ xanh Felt (`#2E4F3E`), giấy da Parchment (`#F2E6CE`, `#DCCBAB`), ngà Ivory (`#F7EFE0`), mực Espresso (`#2A1D15`), sáp đỏ Wax (`#9B2C2C`, `#7A1820`), đồng thau Brass (`#C9963B`) và xanh ngọc Emerald (`#3E8052`).
- **HUD `Draw_64.gml` (chuẩn `1366x768`):**
  - Dải góc trái trên: Hiển thị tối đa 2 pill **Synergy** đang kích hoạt + badge **Relics** kèm hover tooltip chi tiết.
  - Dải ruy-băng giữa trên: Wave / Boss Wave, Lives (con dấu sáp), Gold, `Squad: X/Y` và trạng thái Phase.
  - Góc phải trên: Nút tốc độ `Speed 1x/2x/3x` và nút `Restart` (xác nhận 2 lần).
  - Khu vực dưới: Khay nỉ tung xúc xắc `1d6`+`3d6`, thẻ Hero nổi (hiển thị chỉ số, Skill, EXP sao, nút `Place`/`Swap`/`Feed`/`Sell`), nút CTA `Begin Wave` / `Fight Boss Wave` và bảng tỉ lệ `3d6 Rarity Ledger` + gợi ý wave sắp tới.
- **Thanh trạng thái trên Unit (`obj_unit_parent/Draw_0.gml`):** Vòng chọn dưới chân theo màu Rarity, thanh HP, lớp phủ Shield xanh thép, thanh Mana dưới HP bar, chấm trạng thái (`Haste`, `Slow`, `Burn`, `! Taunt`) và vòng tròn cảnh báo đỏ (Boss Telegraph).
- **Phím tắt & Thao tác:** `R` (Roll / Play Again), `Space` (Begin Wave / Endless / Play Again), `F` (đổi tốc độ `1x/2x/3x`), `Esc` (hủy chế độ Feed/Swap hoặc bỏ chọn Hero), `1`/`2`/`3` (chọn Relic), `F11` hoặc `Alt+Enter` (bật/tắt Fullscreen), và kéo-thả trực tiếp Hero trong vòng tròn triệu hồi ở `PREP`.

### 5.2. Display Scaling ([`scr_display.gml`](Square&Cirlce/scripts/scr_display/scr_display.gml))

- Thiết lập chuẩn `1366x768`. Nếu màn hình người dùng có kích thước `<= 1366x768` ở chế độ cửa sổ (ví dụ laptop 1366x768 có taskbar), `scr_display_init()` tự đặt cửa sổ về `1280x720` và căn giữa.
- `scr_display_sync_gui()` dùng `application_get_position()` kết hợp `display_set_gui_maximize(...)` để đảm bảo tọa độ chuột World (`mouse_x/y`) và GUI (`device_mouse_x/y_to_gui`) khớp tuyệt đối khi resize hoặc bật Fullscreen.

### 5.3. Localization ([`scr_loc.gml`](Square&Cirlce/scripts/scr_loc/scr_loc.gml))

- Toàn bộ chuỗi UI trong `obj_controller`, `unit_function`, `src_combat_logic`, `obj_ground` đều đi qua `scr_loc(key, args)` với cơ chế thay thế tham số `{0}`, `{1}`, ...
- Hiện tại `scr_loc_init("en")` nạp hơn **90 key** Tiếng Anh; kiến trúc cho phép bổ sung bảng `"vi"` sau Gate B mà không cần sửa logic UI.

### 5.4. Telemetry Playtest ([`scr_telemetry.gml`](Square&Cirlce/scripts/scr_telemetry/scr_telemetry.gml))

- Mỗi run tự động thu thập số liệu và ghi 1 dòng JSON vào `working_directory + "telemetry/runs.jsonl"` khi kết thúc (`victory`, `defeat`, hoặc `surrender`), bao gồm: `run_id`, `outcome`, `wave_reached`, `endless`, `lives_left`, `gold_end`, `duration_sec`, `total_rolls`, `rescue_rolls_used`, `pity_triggers`, `rarity_counts`, `role_counts`, `relics_picked`, `final_synergies`, `squad` và `waves` (chi tiết từng wave).

---

## 6. Art Pipeline, VFX & Công cụ Tự động hóa (Art & Tooling)

### 6.1. Style Contract & Quy chuẩn Pixel Art

Theo [`art/common_heroes/style_contract.json`](art/common_heroes/style_contract.json):
- **Kích thước logic:** `64x64`, anchor `[32, 44]` $\rightarrow$ **Export GM2 (scale 2x):** `128x128`, origin `[64, 88]`.
- **Sampling & Alpha:** `nearest` (`option_windows_interpolate_pixels: false` trong [`options_windows.yy`](Square&Cirlce/options/windows/options_windows.yy#L20)), `alpha_mode: "binary"`, hướng nhìn `facing: "right"`, viền outline `#2a1d15`.
- **Chuẩn Animation:** `idle` (`4` frames, `6` FPS), `run` (`6` frames, `12` FPS), `attack` (`6` frames, `12` FPS) = **16 frames / Hero**.

### 6.2. Nhập tự động 42 Hero vào GameMaker ([`tools/import_hero_sprites.py`](tools/import_hero_sprites.py))

Script Python đã thực thi thành công việc đồng bộ kho `art/` vào `Square&Cirlce`:
- **Tổng số Hero đã import:** **42 Hero** = `6` Common (`art/common_heroes`) + `30` Tier Uncommon→Mystic (`art/tiers`) + `6` Fighter Branch Variants (`art/variants`: `epic/legendary` × `knight/heavy_armor/mercenary`).
- **Tổng tài nguyên sinh ra:** **126 sprite GM** (`spr_h_<tier>_<role>_<anim>`), **672 frames** (`42 × 16`), gắn Texture Group `tg_heroes_low` và `tg_heroes_high`.
- Được ánh xạ trực tiếp trong `global.hero_sprite_db` ở [`scr_game_data.gml`](Square&Cirlce/scripts/scr_game_data/scr_game_data.gml#L172-L221) để giữ asset an toàn trước tính năng dọn tài nguyên thừa khi build.

### 6.3. Bộ Combat PixelFX ([`tools/build_combat_fx.py`](tools/build_combat_fx.py)) & Web Art Viewer

- Script [`build_combat_fx.py`](tools/build_combat_fx.py) kết xuất **14 hiệu ứng PixelFX** trong `art/combat_fx/` (đồng bộ bảng màu `palette.hex`, binary alpha), bao gồm: `slash`, `impact`, `crit_hit`, `shield_block`, `arcane_nova`, `heal_aoe`, `boss_slam`, `boss_telegraph`, `dread_nova`, `proj_arrow`, `proj_orb`, `proj_dark_bolt`, `summon_portal`, `ascend_levelup`. Ngoài ra kho `art/` còn lưu trữ sẵn **42 bộ VFX** theo từng Hero.
- **Lưu ý thực tế trong bản Alpha:** 14 Combat PixelFX và 42 Hero VFX đã hoàn thành ngoài engine (`art/`) và hiển thị trên Web Viewer, nhưng **chưa import vào GM2**; trong runtime GM2 hiện tại, `obj_vfx` và `obj_projectile` dùng **hình học sạch** vẽ trực tiếp bằng GML để ưu tiên kiểm thử gameplay nhanh.
- **Web Art Catalog Viewer ([`art/viewer/index.html`](art/viewer/index.html)):** Công cụ xem trước toàn bộ 42 Hero (`roster-data.js`), 14 Combat FX (`combat-fx-data.js`), thông tin Enemy (`enemy-data.js`) và catalog PixelFX (`pixelfx-catalog-data.js`).

---

## 7. Tiến độ Thực hiện theo Lộ trình Alpha (Phase 0 – Phase 5)

```mermaid
flowchart LR
    P0["Phase 0\nNền tảng & Chốt 4 quyết định\n(Hoàn thành)"] --> P1["Phase 1\nỔn định lõi & Display/Telemetry\n(Xong Code - Chờ Gate A)"]
    P1 --> GA{{"Gate A\nPlaytest Core Loop"}}
    GA --> P2["Phase 2\nSkill, Synergy, Relic, Variant\n(Xong Code - Chờ Gate B)"]
    P2 --> GB{{"Gate B\nPlaytest Build Depth"}}
    GB --> P3["Phase 3\n42 Hero Sprites & Shape Enemy/Boss\n(Xong Code & Hero Art)"]
    P3 --> P4["Phase 4\nMenu, Pause, Save/Load & Audio\n(Chưa làm)"]
    P4 --> P5["Phase 5\nBalance Telemetry, Profile & QA\n(Chưa làm)"]
```

| Giai đoạn | Mục tiêu chính | Trạng thái | Chi tiết thực hiện & Khoảng trống còn lại |
| :--- | :--- | :---: | :--- |
| **Phase 0** | Nền tảng sạch & Chốt 4 quyết định | **Hoàn thành** | Có `.gitignore`, backup `art/`, commit tag `alpha-start` (`eda5d70`), tắt `interpolate_pixels`, chốt 4 quyết định thiết kế. |
| **Phase 1** | Ổn định lõi, sửa bug combat & công cụ đo | **Xong Code** *(Chờ Gate A)* | Đã làm: Squad Cap, chống soft-lock bán tướng cuối, Rescue Roll, Comeback gold, Victory Wave 20 + Endless, Display resize/fullscreen, giáp diminishing returns, sửa toàn bộ bug AI (run sprite, Support recheck, Assassin `<= 1260`, Snake scale, tầm đánh thống nhất, `"DODGE"` text), `sim_speed` (`1x/2x/3x`), `global.loc`, `scr_telemetry`, dọn legacy. |
| **Phase 2** | Chiều sâu chiến thuật (Auto-battler build) | **Xong Code** *(Chờ Gate B)* | Đã làm: 6 Active Skills + Mana/Shield/Status (`Taunt`/`Slow`/`Burn`/`Haste`), 5 Synergies + HUD tooltip, 6 Boss Relics + 3 Endless Relics (`RELIC_CHOICE`), 3 nhánh Variant 3★ (`Knight`/`Heavy Armor`/`Mercenary`). |
| **Phase 3** | Art pipeline & Mở rộng Enemy/Boss | **Xong Code & Hero Art** | Đã làm: Import **42 Hero** (`126` sprites, `tg_heroes_low/high`), tạo `obj_vfx` & `obj_projectile` hình học, mở rộng 5 Enemy + 2 Boss (`Archer`, `Brute`, `Warlord`, `Overlord` dùng `scr_draw_unit_shape` + telegraph). **Chưa làm:** Import Enemy/Boss pixel art đồng bộ và 14/42 PixelFX sprites vào GM2. |
| **Phase 4** | Vỏ sản phẩm tối thiểu (Menu, Save, Audio) | **Chưa bắt đầu** | Cần dựng lại `rm_menu` (`New Run`, `Continue`, `Settings`, `Quit`, `Best Wave`), Pause Menu (`Esc`), Save/Load JSON (`save_meta.json`, `save_run.json` có `save_version` chỉ lưu ở `PREP`), và `scr_audio.gml` + SFX/BGM (có rate-limit). |
| **Phase 5** | Cân bằng bằng dữ liệu, Tối ưu & QA | **Chưa bắt đầu** | Cần phân tích `telemetry/runs.jsonl` để tune vàng/sao/giáp/Boss Wave 20, profile FPS/VRAM ở Wave 15–20 tốc độ `3x`, test đa độ phân giải (`1280x720`, `1920x1080`, `2560x1440`), `Alt+Tab`, spam click. |
| **Thương mại** | Ra mắt công chúng (Steam, Demo, Full Art) | **Hoãn sau Gate B** | Hoãn Compendium trong game, đa ngôn ngữ Tiếng Việt hoàn chỉnh, Steamworks, Demo, Marketing theo nguyên tắc của [`ROADMAP_ALPHA.md`](ROADMAP_ALPHA.md). |

> [!NOTE]
> **Trạng thái Git hiện tại:** Đã chốt mốc Phase 3 tại tag `alpha-phase3-code-complete` (`b9d19da` trên `main`), hoàn thành audit tĩnh **S0** (`s0-audit`) và dọn nợ / sửa `Fix-now` **S1** (`s1-cleanup`: `1aabb56`, `a99ecc0`, `6591f3c`). Sẵn sàng bước vào **S2 (Công cụ đo & Bot)**.

---

## 8. Phân tích Rủi ro & Trạng thái Khắc phục (Risk Register `P0` / `P1` / `P2`)

Bảng dưới đây đối chiếu trực tiếp **11 hạng mục rủi ro** đã nhận diện trong [`ROADMAP_AND_RISKS.md`](ROADMAP_AND_RISKS.md) với trạng thái thực tế trong code hiện tại:

| ID | Mức độ | Rủi ro gốc (`ROADMAP_AND_RISKS.md`) | Trạng thái | Bằng chứng / Việc còn lại |
| :---: | :---: | :--- | :---: | :--- |
| **R1** | 🔴 `P0` | Soft-lock bán tướng cuối, không có Squad Cap & thiếu comeback gold | **Đã khắc phục** | Có Squad Cap (`4->8`), `can_sell_squad_hero()`, Rescue Roll (`max 2`), `+10g` comeback, `Restart` 2 lần bấm. |
| **R2** | 🔴 `P0` | Đứt gãy Art Pipeline (0/42 Hero, pixel bị blur, thiếu Enemy/Boss đồng bộ) | **Khắc phục một phần** | Đã tắt `interpolate_pixels` & import **42/42 Hero**. **Còn tồn đọng:** Enemy/Boss vẫn dùng sprite cũ hoặc hình khối; PixelFX chưa import vào GM2. |
| **R3** | 🔴 `P0` | Công thức giáp Flat Defense làm Tank bậc cao bất tử | **Đã khắc phục** | Đổi sang diminishing returns `100 / (100 + eff_def)` kèm bảng TTK mục tiêu trong `src_combat_logic.gml`. |
| **R4** | 🔴 `P0` | 0% Âm thanh (SFX xúc xắc, chốt rarity, combat & BGM) | **Còn tồn đọng** | Thư mục `sounds/` vẫn trống; nằm trong kế hoạch **Phase 4** (`scr_audio.gml`). |
| **R5** | 🟠 `P1` | 7 lỗi AI & Combat (chưa chạy `spr_run`, Support kẹt, Assassin chạy xuyên map, Snake méo/yếu, sai tầm đánh, thiếu Dodge text, AoE hardcode) | **Đã khắc phục** | Đã xử lý triệt để cả 7 lỗi trong `unit_function.gml`, `src_combat_logic.gml` & `scr_wave_system.gml`. |
| **R6** | 🟠 `P1` | Thiếu chiều sâu chiến thuật (Skill, Variant, Synergy, Relic) | **Đã khắc phục (Code)** | Đã cài đặt đầy đủ qua `scr_tactics.gml` & `scr_game_data.gml`; cần playtest **Gate B** kiểm chứng độ đa dạng build. |
| **R7** | 🟠 `P1` | Thiếu Product Shell & QoL (`rm_menu`, Save/Load `best_wave`, Pause, `1x/2x/3x`) | **Khắc phục một phần** | Đã có `1x/2x/3x` (`sim_speed`) và nút `Restart` (`best_wave` có giữ giữa các run trong cùng phiên qua `Create_0.gml:610`). **Còn tồn đọng:** `rm_menu` đã xóa tạm, chưa có Pause (`Esc`), Settings, Save/Load JSON (mất `best_wave` khi thoát game). |
| **R8** | 🟡 `P2` | Khóa cứng `1366x768`, không hỗ trợ Fullscreen/Resize | **Đã khắc phục** | Đã bật `resize_window` & `allow_fullscreen_switching`; `scr_display.gml` đồng bộ `display_set_gui_maximize`. |
| **R9** | 🟡 `P2` | Phình VRAM / Texture Page khi nạp 42 Hero + 42 VFX | **Khắc phục một phần** | Đã tách `tg_heroes_low` và `tg_heroes_high` cho 42 Hero. Cần theo dõi thêm khi import PixelFX & Enemy art. |
| **R10** | 🟡 `P2` | Separation $O(N^2)$ & Phụ thuộc Frame-rate | **Khắc phục một phần** | Đã tách `repeat(sim_speed)` cho combat; Separation $O(N^2)$ và Object Pooling giữ nguyên để profile ở **Phase 5** trước khi tối ưu. |
| **R11** | 🟡 `P2` | Nợ kỹ thuật (Dead code legacy, chính tả `Square&Cirlce`, font ASCII, Git bẩn) | **Đã dọn ở S1** | Đã xóa `obj_press`, `fnd_text_small`, `scr_draw_die`, 13 sprite thừa, 3 khóa loc, `can_attack`/`spawn_time`/`cost` (commit `1aabb56`) và chốt baseline S0/S1. Còn tên thư mục `Square&Cirlce` / `orc_sworld` (`Defer`) và font ASCII (`32..127`). |
| **R12** | 🟠 `P1` | Ít quyền kiểm soát build khi roll xúc xắc hoàn toàn ngẫu nhiên | **Mới bổ sung (Kế hoạch)** | Xem xét cơ chế giữ hoặc tung lại xúc xắc ở vòng sau nếu dữ liệu bot / Gate A cho thấy người chơi thiếu kiểm soát. |
| **R13** | 🟠 `P1` | Thua Boss Wave là Game Over ngay bất kể số mạng (`lives_left`) còn lại | **Đã chuẩn bị cờ (S1)** | Đã thêm `global.cfg.boss_fail_mode` (`"gameover"` mặc định) để dễ chuyển sang trừ mạng ở S6 nếu số liệu yêu cầu. |
| **R14** | 🟡 `P2` | Scale theo Act chồng lên scale wave làm DPS quái tăng ~25% ở Act 3 | **Mới bổ sung (Kế hoạch)** | Đánh giá đường cong thực tế qua bot S4 và tinh chỉnh ở S6 để tránh tăng độ khó đột ngột. |
| **R15** | 🟡 `P2` | Ngân sách EXP của hệ thống Level 1–9 (~150–200 EXP/run, Lv 9 tốn 52 EXP) | **Mới bổ sung (Kế hoạch)** | Cần kiểm chứng tốc độ lên cấp và tần suất chạm Lv 6 / Lv 9 bằng bot mô phỏng ở S3 & S6. |

---

## 9. Kế hoạch Hành động Tiếp theo & Tiêu chí Nghiệm thu (Next Steps & Acceptance Criteria)

### 9.1. Lộ trình hành động ưu tiên

1. **Chốt mốc Git & Kiểm tra Build GM2 ngay lập tức:**
   - Mở `Square&Cirlce.yyp` trong GameMaker Studio 2 để xác nhận compile sạch (lưu ý `rm_lv1` là room duy nhất hiện tại sau khi gỡ `rm_menu`).
   - Commit toàn bộ thay đổi Phase 1–3 vào Git với thông điệp rõ ràng để bảo toàn tiến độ.
2. **Thực hiện Playtest Gate A & Gate B + Thu thập Telemetry:**
   - Cho 3–5 người chơi thử không hướng dẫn qua `rm_lv1`, đọc `telemetry/runs.jsonl` để xác minh:
     - **Gate A:** Vòng lặp *Roll → Place/Feed → Combat* có cuốn hút, không soft-lock?
     - **Gate B:** Có ít nhất **3 hướng build** khác nhau (dựa trên Synergy, Relic, Variant) được người chơi chủ động lựa chọn?
3. **Triển khai Phase 4 — Vỏ sản phẩm tối thiểu (2–3 ngày):**
   - Dựng lại `rm_menu` theo chủ đề Tabletop (`New Run`, `Continue`, `Settings`, `Quit`, hiển thị `best_wave`).
   - Thêm Pause Menu (`Esc`), màn hình Settings (Master/BGM/SFX, Fullscreen) và hệ thống **Save/Load JSON** (`save_meta.json`, `save_run.json` có `save_version`, chỉ lưu ở `PREP`).
   - Tích hợp `scr_audio.gml` với rate-limit SFX và bộ âm thanh xúc xắc, chốt rarity, combat, Boss và 1–2 track BGM.
4. **Triển khai Phase 5 — Cân bằng, Profile & QA (2–3 ngày):**
   - Dùng dữ liệu `runs.jsonl` để tinh chỉnh đường cong vàng, tốc độ lên 3★/Ascend, sức mạnh Boss Wave 20 và kịch bản xui.
   - Đo FPS/VRAM ở Wave 15–20 tốc độ `3x`; chỉ thay Separation $O(N^2)$ hoặc thêm Object Pooling nếu profiler chỉ ra nghẽn cổ chai.
   - Kiểm thử ổn định đa độ phân giải (`1280x720`, `1920x1080`, `2560x1440`), `Alt+Tab`, mất focus, spam click.
5. **Nâng cấp Art Enemy/Boss & Import PixelFX (Khi mở khóa sau Gate B):**
   - Import 14 hiệu ứng trong `art/combat_fx/` vào `obj_vfx`/`obj_projectile` thay cho hình khối tạm, đồng thời sản xuất bộ sprite Chibi cho Enemy & Boss đồng bộ với `style_contract.json`.

### 9.2. Tiêu chí Nghiệm thu Bản Alpha Nội bộ

- [ ] Chơi liên tục 10–20 wave không soft-lock, không crash (đạt Victory Wave 20 và chuyển tiếp Endless Mode mượt mà).
- [ ] Có ít nhất **3 hướng build** rõ rệt mà người chơi thực sự chọn khác nhau giữa các run.
- [ ] 3–5 người ngoài chơi thử và muốn chơi thêm lượt nữa (Gate A & Gate B đạt).
- [ ] Thêm Hero, Enemy hoặc Skill mới chỉ cần chỉnh sửa cấu trúc dữ liệu (`scr_game_data.gml`, `scr_tactics.gml`).
- [ ] Có `rm_menu`, Pause, âm thanh cơ bản và Save/Load (`save_version`) không bị hỏng khi cập nhật.

---

## 10. Phụ lục Tham chiếu (Reference Index)

| Tài liệu / Công cụ | Đường dẫn | Nội dung chính |
| :--- | :--- | :--- |
| **Phân tích Prototype cũ** | [`PROJECT.md`](PROJECT.md) | Tài liệu phân tích kiến trúc Tower Defense ban đầu (28/04/2026) |
| **Rủi ro & Lộ trình Thương mại** | [`ROADMAP_AND_RISKS.md`](ROADMAP_AND_RISKS.md) | Phân tích chi tiết 11 rủi ro (`P0`/`P1`/`P2`) và lộ trình 6 giai đoạn |
| **Lộ trình Alpha Nội bộ** | [`ROADMAP_ALPHA.md`](ROADMAP_ALPHA.md) | Lộ trình rút gọn 5 Phase tập trung Vertical Slice & Gate A/B |
| **Style Contract Art** | [`art/common_heroes/style_contract.json`](art/common_heroes/style_contract.json) | Thông số chuẩn `64x64 -> 128x128`, origin `[64, 88]`, FPS `6/12/12`, `#2a1d15` |
| **Manifest Biến thể** | [`art/variants/manifest.json`](art/variants/manifest.json) | Danh mục 6 Fighter Branch Variants (`knight`, `heavy_armor`, `mercenary`) |
| **Script Import 42 Hero** | [`tools/import_hero_sprites.py`](tools/import_hero_sprites.py) | Tự động tạo 126 sprite `.yy`, phân Texture Group & cập nhật `.yyp` |
| **Script Render 14 Combat FX** | [`tools/build_combat_fx.py`](tools/build_combat_fx.py) | Kết xuất 14 hiệu ứng PixelFX & sinh dữ liệu catalog web |
| **Web Art Catalog Viewer** | [`art/viewer/index.html`](art/viewer/index.html) | Trình xem trực quan 42 Hero, 14 Combat FX, Enemy & catalog PixelFX |
| **Project Manifest GM2** | [`Square&Cirlce/Square&Cirlce.yyp`](Square&Cirlce/Square&Cirlce.yyp) | Danh sách 174 tài nguyên & 3 Texture Groups của dự án |
| **Báo cáo Audit Tĩnh (S0)** | [`AUDIT_REPORT.md`](AUDIT_REPORT.md) | Kiểm kê tĩnh toàn bộ tài nguyên/hàm và rà soát 27 mục A1–E7 |
| **Nhật ký Sai lệch Kế hoạch** | [`PLAN_DEVIATIONS.md`](PLAN_DEVIATIONS.md) | Ghi nhận sai lệch môi trường/quyết định mặc định qua các bước S0–S6 |
| **Báo cáo Kiểm thử** | [`TEST_REPORT.md`](TEST_REPORT.md) | Kết quả biên dịch Igor, test golden, soak bot và kịch bản thủ công |
