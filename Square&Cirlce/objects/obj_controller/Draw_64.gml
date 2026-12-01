if (!variable_global_exists("ui")) scr_ui_palette();

var _mx = device_mouse_x_to_gui(0);
var _my = device_mouse_y_to_gui(0);
var _is_prep = (global.game_state == GAME_STATE.PREP);
var _is_boss_wave = scr_wave_is_boss(wave);

// =========================================================
// 1. TOP COMPACT PARCHMENT STATUS RIBBON (x: 370..996)
// =========================================================
draw_set_alpha(0.30);
draw_set_color(global.ui.walnut_dark);
draw_rectangle(372, 15, 998, 57, false);
draw_set_alpha(1);

draw_set_color(global.ui.parchment);
draw_rectangle(370, 12, 996, 54, false);
draw_set_color(global.ui.walnut_dark);
draw_rectangle(370, 12, 996, 54, true);
draw_set_color(_is_boss_wave ? global.ui.wax : global.ui.brass_dark);
draw_rectangle(373, 15, 993, 51, true);

draw_set_valign(fa_middle);
draw_set_halign(fa_left);

draw_set_font(fnt_title);
draw_set_color(_is_boss_wave ? global.ui.wax_boss : global.ui.ink);
draw_text(388, 33, _is_boss_wave ? ("Boss Wave " + string(wave)) : ("Wave " + string(wave)));

draw_set_font(fnt_body);
draw_set_color(global.ui.ink);
draw_text(534, 33, "Lives:");
for (var _li = 0; _li < max_lives; _li++) {
    var _lx = 588 + _li * 16;
    var _ly = 33;
    if (_li < lives_left) {
        draw_set_color(global.ui.wax);
        draw_circle(_lx, _ly, 5, false);
        draw_set_color(global.ui.brass);
        draw_circle(_lx, _ly, 5, true);
    } else {
        draw_set_color(global.ui.parchment_dark);
        draw_circle(_lx, _ly, 5, false);
        draw_set_color(global.ui.ink_muted);
        draw_circle(_lx, _ly, 5, true);
    }
}

draw_set_color(global.ui.brass_dark);
draw_text(650, 33, "Gold: " + string(gold) + "g");

draw_set_color(global.ui.ink);
draw_text(754, 33, "Squad: " + string(array_length(squad)));

draw_set_font(fnt_caption);
draw_set_halign(fa_right);
draw_set_color(_is_prep ? global.ui.emerald : global.ui.wax);
var _phase_str = _is_prep ? "Preparation" : ((global.game_state == GAME_STATE.COMBAT) ? "In Battle" : "Defeated");
draw_text(978, 33, _phase_str);

// =========================================================
// 2. QUIET PARCHMENT BANNER / ABSORB PROMPT
// =========================================================
var _show_txt = "";
var _show_col = global.ui.ink;
if (absorb_mode && pending_hero != undefined) {
    _show_txt = "Click a hero on the mat to feed this roll (Esc to cancel)";
    _show_col = global.ui.wax;
} else if (banner_timer > 0 && banner_text != "") {
    _show_txt = banner_text;
    _show_col = banner_color;
}

if (_show_txt != "") {
    draw_set_alpha(0.94);
    draw_set_color(global.ui.parchment);
    draw_rectangle(398, 62, 968, 90, false);
    draw_set_alpha(1);
    draw_set_color(global.ui.walnut_dark);
    draw_rectangle(398, 62, 968, 90, true);
    draw_set_color(_show_col);
    draw_rectangle(400, 64, 966, 88, true);

    draw_set_font(fnt_body);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_color(_show_col);
    draw_text(683, 76, _show_txt);
}

// =========================================================
// 3. BOTTOM CARVED WALNUT TABLETOP (y: 594..768)
// =========================================================
scr_ui_draw_wood_panel(0, 594, 1366, 768, false);

// =========================================================
// 4. LEFT-CENTER BAIZE FELT DICE TRAY (24..548, y: 604..756)
// =========================================================
var _tray_spotlight = is_rolling ? 1.0 : card_reveal_flash;
scr_ui_draw_felt_tray(24, 604, 548, 756, _tray_spotlight);

var _roll_t = is_rolling ? (1 - (roll_anim_timer / max(1, roll_anim_max))) : 1.0;
var _b_role = is_rolling ? scr_dice_bounce_state(_roll_t, 0.0) : { z: 0, dx: 0, dy: 0, sq_x: 1, sq_y: 1, rolling: false };
var _b_d1   = is_rolling ? scr_dice_bounce_state(_roll_t, 0.08) : { z: 0, dx: 0, dy: 0, sq_x: 1, sq_y: 1, rolling: false };
var _b_d2   = is_rolling ? scr_dice_bounce_state(_roll_t, 0.16) : { z: 0, dx: 0, dy: 0, sq_x: 1, sq_y: 1, rolling: false };
var _b_d3   = is_rolling ? scr_dice_bounce_state(_roll_t, 0.24) : { z: 0, dx: 0, dy: 0, sq_x: 1, sq_y: 1, rolling: false };

var _d_role_val = is_rolling ? anim_role_die : ((last_roll != undefined) ? last_roll.role_die : 0);
var _d_rar_vals = is_rolling ? anim_rarity_dice : ((last_roll != undefined) ? last_roll.rarity_dice : [0, 0, 0]);
var _d_sum = is_rolling ? (_d_rar_vals[0] + _d_rar_vals[1] + _d_rar_vals[2]) : ((last_roll != undefined) ? last_roll.rarity_sum : 0);

var _role_label = "Ready";
if (is_rolling && _d_role_val > 0) {
    _role_label = global.role_db[_d_role_val - 1].name;
} else if (last_roll != undefined) {
    _role_label = global.role_db[last_roll.role].name;
}

var _rar_col = global.ui.parchment_dark;
var _rar_label = "";
if (is_rolling) {
    var _tmp_rar = global.rarity_db[scr_dice_sum_to_rarity(_d_sum)];
    _rar_col = _tmp_rar.color;
    _rar_label = string(_d_sum) + " " + _tmp_rar.short;
} else if (last_roll != undefined) {
    var _real_rar = global.rarity_db[last_roll.rarity];
    _rar_col = _real_rar.color;
    _rar_label = string(_d_sum) + " " + _real_rar.name;
}

// Section headers inside felt tray
draw_set_font(fnt_caption);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_color(global.ui.parchment);
draw_text(44, 608, "Role (1d6)");
draw_text(242, 608, "Rarity (3d6 sum)");

// Vertical felt divider between Roll 1 & Roll 2
draw_set_alpha(0.35);
draw_set_color(global.ui.felt_dark);
draw_line(226, 612, 226, 694);
draw_set_alpha(1);

// Roll 1 big 60px die
if (_d_role_val > 0) {
    scr_draw_die_3d(76 + _b_role.dx, 658 + _b_role.dy, 56, _d_role_val, global.ui.brass, _b_role.z, _b_role.sq_x, _b_role.sq_y, _tray_spotlight);
} else {
    draw_set_alpha(0.45);
    draw_set_color(global.ui.felt_dark);
    draw_rectangle(48, 630, 104, 686, false);
    draw_set_alpha(0.65);
    draw_set_color(global.ui.brass_dark);
    draw_rectangle(48, 630, 104, 686, true);
    draw_set_alpha(1);
}

draw_set_font(fnt_title);
draw_set_halign(fa_left);
draw_set_valign(fa_middle);
draw_set_color(global.ui.ivory);
draw_text(118, 658, _role_label);

// Roll 2 three 50px dice
var _bounce_arr = [_b_d1, _b_d2, _b_d3];
for (var d = 0; d < 3; d++) {
    var _dcx = 266 + d * 58;
    var _dcy = 658;
    if (_d_rar_vals[d] > 0) {
        var _db = _bounce_arr[d];
        scr_draw_die_3d(_dcx + _db.dx, _dcy + _db.dy, 48, _d_rar_vals[d], _rar_col, _db.z, _db.sq_x, _db.sq_y, _tray_spotlight);
    } else {
        draw_set_alpha(0.45);
        draw_set_color(global.ui.felt_dark);
        draw_rectangle(_dcx - 24, _dcy - 24, _dcx + 24, _dcy + 24, false);
        draw_set_alpha(0.65);
        draw_set_color(global.ui.brass_dark);
        draw_rectangle(_dcx - 24, _dcy - 24, _dcx + 24, _dcy + 24, true);
        draw_set_alpha(1);
    }
}

if (_rar_label != "") {
    draw_set_font(fnt_title);
    draw_set_color(global.ui.ivory);
    draw_text(422, 658, _rar_label);
}

// Integrated Roll Dice button in lower tray lip
var _roll_cost = get_roll_cost();
var _can_roll = (_is_prep && !is_rolling && pending_hero == undefined && gold >= _roll_cost);
var _roll_hover = (_can_roll && point_in_rectangle(_mx, _my, 38, 706, 238, 746));
var _roll_lbl = is_rolling ? "Rolling..." : ("Roll Dice (" + string(_roll_cost) + "g)");
scr_ui_draw_wood_button(38, 706, 238, 746, _roll_lbl, _can_roll, _roll_hover, global.ui.brass);

draw_set_font(fnt_caption);
draw_set_halign(fa_left);
draw_set_valign(fa_middle);
draw_set_color(global.ui.parchment_dark);
draw_text(256, 726, "Rolls: " + string(rolls_this_wave) + "  |  Next: " + string(_roll_cost + roll_cost_step) + "g  (Key R)");

// =========================================================
// 5. CENTER-RIGHT ELEVATED PARCHMENT HERO CARD (576..964)
// =========================================================
if (pending_hero != undefined) {
    var _pr = global.role_db[pending_hero.role];
    var _prar = global.rarity_db[pending_hero.rarity];
    var _ps = pending_hero.stats;
    var _sell_v = scr_hero_get_sell_value(pending_hero);

    scr_ui_draw_parchment_card(576, 546, 964, 756, _prar.color, 38);

    // Subtle reveal glow right when dice land
    if (card_reveal_flash > 0.02) {
        draw_set_alpha(card_reveal_flash * 0.25);
        draw_set_color(global.ui.brass);
        draw_rectangle(579, 549, 961, 753, false);
        draw_set_alpha(1);
    }

    draw_set_font(fnt_title);
    draw_set_halign(fa_left);
    draw_set_valign(fa_middle);
    draw_set_color(global.ui.ink);
    draw_text(594, 566, _pr.name);
    draw_set_halign(fa_right);
    draw_set_color(_prar.color);
    draw_text(946, 566, _prar.name);

    // Cream portrait medallion
    draw_set_color(global.ui.ivory);
    draw_circle(630, 642, 34, false);
    draw_set_color(_prar.color);
    draw_circle(630, 642, 34, true);
    draw_sprite_ext(_pr.spr_idle, 0, 630, 666, 0.95, 0.95, 0, _pr.tint, 1);

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_font(fnt_body);
    draw_set_color(global.ui.ink);
    draw_text(680, 606, "HP " + string(_ps.max_hp) + "    Atk " + string(_ps.atk_damage));
    draw_text(680, 630, "Def " + string(_ps.defense) + "    Rng " + string(_ps.atk_range));

    draw_set_font(fnt_caption);
    draw_set_color(global.ui.ink_muted);
    draw_text(680, 658, _pr.trait);

    // Action buttons on card
    var _h_dep = point_in_rectangle(_mx, _my, 590, 704, 728, 742);
    var _can_abs = (array_length(squad) > 0);
    var _h_abs = (_can_abs && point_in_rectangle(_mx, _my, 736, 704, 854, 742));
    var _h_sel = point_in_rectangle(_mx, _my, 862, 704, 950, 742);

    scr_ui_draw_wood_button(590, 704, 728, 742, "Place on Board", true, _h_dep, global.ui.emerald);
    scr_ui_draw_wood_button(736, 704, 854, 742, absorb_mode ? "Cancel Feed" : "Feed to Hero", _can_abs, _h_abs, global.ui.brass);
    scr_ui_draw_wood_button(862, 704, 950, 742, "Sell +" + string(_sell_v) + "g", true, _h_sel, global.ui.wax);
} else if (selected_hero_idx >= 0 && selected_hero_idx < array_length(squad)) {
    var _sh = squad[selected_hero_idx];
    var _sr = global.role_db[_sh.role];
    var _srar = global.rarity_db[_sh.rarity];
    var _ss = _sh.stats;
    var _s_sell = scr_hero_get_sell_value(_sh);

    scr_ui_draw_parchment_card(576, 546, 964, 756, _srar.color, 38);

    draw_set_font(fnt_title);
    draw_set_halign(fa_left);
    draw_set_valign(fa_middle);
    draw_set_color(global.ui.ink);
    draw_text(594, 566, _sr.name + " " + string_repeat("*", _sh.star));
    draw_set_halign(fa_right);
    draw_set_color(_srar.color);
    draw_text(946, 566, _srar.name);

    draw_set_color(global.ui.ivory);
    draw_circle(630, 642, 34, false);
    draw_set_color(_srar.color);
    draw_circle(630, 642, 34, true);
    draw_sprite_ext(_sr.spr_idle, 0, 630, 666, 0.95, 0.95, 0, _sr.tint, 1);

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_font(fnt_body);
    draw_set_color(global.ui.ink);
    draw_text(680, 606, "HP " + string(_ss.max_hp) + "    Atk " + string(_ss.atk_damage));
    draw_text(680, 630, "Def " + string(_ss.defense) + "    Rng " + string(_ss.atk_range));

    draw_set_font(fnt_caption);
    draw_set_color(global.ui.ink_muted);
    draw_text(680, 658, _sr.trait);

    // Star EXP bar on parchment
    var _exp_pct = (_sh.exp_next > 0) ? clamp((_sh.exp / _sh.exp_next) * 100, 0, 100) : 0;
    draw_set_color(global.ui.parchment_dark);
    draw_rectangle(590, 710, 816, 736, false);
    if (_exp_pct > 0) {
        draw_set_color(global.ui.brass);
        draw_rectangle(592, 712, 592 + (222 * _exp_pct * 0.01), 734, false);
    }
    draw_set_color(global.ui.walnut_dark);
    draw_rectangle(590, 710, 816, 736, true);

    draw_set_font(fnt_body);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_color(global.ui.ink);
    draw_text(703, 723, "Star Exp: " + string(_sh.exp) + " / " + string(_sh.exp_next));

    if (_is_prep) {
        var _h_ssel = point_in_rectangle(_mx, _my, 828, 704, 950, 742);
        scr_ui_draw_wood_button(828, 704, 950, 742, "Sell +" + string(_s_sell) + "g", true, _h_ssel, global.ui.wax);
    }
} else {
    // Quiet idle Parchment Ledger flush on the wooden table
    scr_ui_draw_parchment_card(576, 604, 964, 756, global.ui.brass_dark, 0);

    draw_set_font(fnt_body);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(global.ui.ink);
    draw_text(596, 616, "3d6 Rarity Ledger");

    draw_set_font(fnt_caption);
    draw_set_color(global.rarity_db[HERO_RARITY.COMMON].color);
    draw_text(596, 642, "3-8    Common (x1.0)");
    draw_set_color(global.rarity_db[HERO_RARITY.UNCOMMON].color);
    draw_text(780, 642, "9-11   Uncommon (x1.25)");
    draw_set_color(global.rarity_db[HERO_RARITY.RARE].color);
    draw_text(596, 664, "12-13  Rare (x1.55)");
    draw_set_color(global.rarity_db[HERO_RARITY.EPIC].color);
    draw_text(780, 664, "14-15  Epic (x1.95)");
    draw_set_color(global.rarity_db[HERO_RARITY.LEGENDARY].color);
    draw_text(596, 686, "16-17  Legendary (x2.5)");
    draw_set_color(global.rarity_db[HERO_RARITY.MYSTIC].color);
    draw_text(780, 686, "18     Mystic (x3.5)");

    draw_set_color(global.ui.ink_muted);
    draw_text(596, 720, "Click a hero to inspect, or drag on the mat to move.");
}

// =========================================================
// 6. RIGHT DOMINANT PRIMARY ACTION (996..1342)
// =========================================================
var _can_start = (_is_prep && !is_rolling && pending_hero == undefined && array_length(squad) > 0);
var _start_hover = (_can_start && point_in_rectangle(_mx, _my, 996, 608, 1342, 700));

if (_is_prep) {
    var _cta_title = _is_boss_wave ? ("Fight Boss Wave " + string(wave)) : ("Begin Wave " + string(wave));
    var _cta_sub = _is_boss_wave ? "Warning: Defeat ends the run" : (_can_start ? "Press Space to start battle" : "Summon a hero first");
    scr_ui_draw_wax_button(996, 608, 1342, 700, _cta_title, _cta_sub, _can_start, _start_hover, _is_boss_wave);
} else {
    var _rem_q = max(0, array_length(wave_queue) - wave_queue_idx);
    var _alive_e = scr_count_alive_enemies();
    scr_ui_draw_wax_button(996, 608, 1342, 700, "Wave " + string(wave) + " in Battle", "Enemies left: " + string(_alive_e + _rem_q), false, false, _is_boss_wave);
}

draw_set_font(fnt_caption);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_color(global.ui.parchment);
draw_text(998, 710, "Upcoming: " + scr_wave_get_preview_text(wave));
draw_set_color(global.ui.parchment_dark);
draw_text(998, 730, "Standing: " + string(scr_count_alive_heroes()) + " / " + string(array_length(squad)) + " heroes");

// =========================================================
// 7. GAME OVER PARCHMENT DECREE MODAL
// =========================================================
if (global.game_state == GAME_STATE.GAME_OVER) {
    draw_set_alpha(0.68);
    draw_set_color(global.ui.walnut_dark);
    draw_rectangle(0, 0, 1366, 768, false);
    draw_set_alpha(1);

    scr_ui_draw_parchment_card(433, 210, 933, 515, global.ui.wax_boss, 58);

    draw_set_font(fnt_title);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_color(global.ui.wax_boss);
    draw_text(683, 240, "Fallen on Wave " + string(wave));

    draw_set_font(fnt_body);
    draw_set_color(global.ui.ink);
    draw_text(683, 315, "Final Squad Size: " + string(array_length(squad)) + " Heroes");
    draw_set_font(fnt_caption);
    draw_set_color(global.ui.ink_muted);
    draw_text(683, 355, "Tip: Feed duplicate rolls into your carry to raise its Star tier.");

    var _r_hover = point_in_rectangle(_mx, _my, 553, 426, 813, 482);
    scr_ui_draw_wax_button(553, 426, 813, 482, "Play Again", "Press R or Space", true, _r_hover, false);
}

// Always restore clean draw state
draw_set_font(-1);
draw_set_alpha(1);
draw_set_color(c_white);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
