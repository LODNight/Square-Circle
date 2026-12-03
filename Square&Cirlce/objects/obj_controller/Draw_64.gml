if (!variable_global_exists("ui")) scr_ui_palette();

var _mx = device_mouse_x_to_gui(0);
var _my = device_mouse_y_to_gui(0);
var _is_prep = (global.game_state == GAME_STATE.PREP);
var _is_combat = (global.game_state == GAME_STATE.COMBAT);
var _is_boss_wave = scr_wave_is_boss(wave);
var _squad_cap = get_squad_cap();
var _squad_full = (array_length(squad) >= _squad_cap);

// =========================================================
// 0. TOP-LEFT SYNERGY & RELIC BADGES (x: 16..356, y: 12..54)
// =========================================================
var _syns = team_mods.active_synergies;
var _syn_hover = point_in_rectangle(_mx, _my, 16, 12, 268, 54);
var _rel_hover = point_in_rectangle(_mx, _my, 272, 12, 356, 54);

draw_set_alpha(0.30);
draw_set_color(global.ui.walnut_dark);
draw_rectangle(18, 15, 358, 57, false);
draw_set_alpha(1);

draw_set_color(global.ui.parchment);
draw_rectangle(16, 12, 356, 54, false);
draw_set_color(global.ui.walnut_dark);
draw_rectangle(16, 12, 356, 54, true);
draw_set_color((array_length(_syns) > 0) ? global.ui.emerald : global.ui.brass_dark);
draw_rectangle(18, 14, 354, 52, true);

draw_set_font(fnt_caption);
draw_set_valign(fa_middle);
if (array_length(_syns) > 0) {
    var _px = 24;
    var _show_cnt = min(2, array_length(_syns));
    for (var _si = 0; _si < _show_cnt; _si++) {
        var _sname = _syns[_si].name;
        var _pw = min(114, string_width(_sname) + 14);
        draw_set_color(global.ui.emerald);
        draw_rectangle(_px, 20, _px + _pw, 46, false);
        draw_set_color(global.ui.walnut_dark);
        draw_rectangle(_px, 20, _px + _pw, 46, true);
        draw_set_halign(fa_center);
        draw_set_color(global.ui.ivory);
        draw_text(_px + _pw * 0.5, 33, _sname);
        _px += _pw + 5;
    }
    if (array_length(_syns) > 2) {
        draw_set_halign(fa_left);
        draw_set_color(global.ui.emerald);
        draw_text(_px, 33, "+" + string(array_length(_syns) - 2));
    }
} else {
    draw_set_halign(fa_left);
    draw_set_color(global.ui.ink_muted);
    draw_text(24, 33, scr_loc("hud_synergies_none"));
}

// Relics badge on right side of top-left strip
draw_set_color((array_length(owned_relics) > 0) ? global.ui.brass : global.ui.parchment_dark);
draw_rectangle(274, 19, 348, 47, false);
draw_set_color(global.ui.walnut_dark);
draw_rectangle(274, 19, 348, 47, true);
draw_set_halign(fa_center);
draw_set_color(global.ui.ink);
draw_text(311, 33, scr_loc("hud_relics_count", [array_length(owned_relics)]));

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
draw_text(388, 33, _is_boss_wave ? scr_loc("boss_wave_title", [wave]) : scr_loc("wave_title", [wave]));

draw_set_font(fnt_body);
draw_set_color(global.ui.ink);
draw_text(530, 33, scr_loc("lives_label"));
for (var _li = 0; _li < max_lives; _li++) {
    var _lx = 582 + _li * 16;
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
draw_text(642, 33, scr_loc("gold_label", [gold]));

draw_set_color(_squad_full ? global.ui.wax : global.ui.ink);
draw_text(746, 33, scr_loc("squad_cap_label", [array_length(squad), _squad_cap]));

draw_set_font(fnt_caption);
draw_set_halign(fa_right);
var _phase_str = scr_loc("phase_defeat");
var _phase_col = global.ui.wax;
if (_is_prep) {
    _phase_str = scr_loc("phase_prep");
    _phase_col = global.ui.emerald;
} else if (_is_combat) {
    _phase_str = scr_loc("phase_combat");
    _phase_col = global.ui.wax;
} else if (global.game_state == GAME_STATE.RELIC_CHOICE) {
    _phase_str = scr_loc("phase_relic");
    _phase_col = global.ui.brass_dark;
} else if (global.game_state == GAME_STATE.VICTORY) {
    _phase_str = scr_loc("phase_victory");
    _phase_col = global.ui.brass_dark;
}
draw_set_color(_phase_col);
draw_text(978, 33, _phase_str);

// Top-right utility buttons: Speed 1x/2x/3x & Restart/Confirm
if (_is_prep || _is_combat) {
    var _spd_hover = point_in_rectangle(_mx, _my, 1094, 14, 1198, 52);
    var _spd_accent = (global.sim_speed > 1) ? global.ui.brass : global.ui.parchment_dark;
    scr_ui_draw_wood_button(1094, 14, 1198, 52, scr_loc("speed_btn", [global.sim_speed]), true, _spd_hover, _spd_accent);

    var _rst_armed = (restart_confirm_timer > 0);
    var _rst_hover = point_in_rectangle(_mx, _my, 1210, 14, 1346, 52);
    var _rst_lbl = _rst_armed ? scr_loc("restart_confirm") : scr_loc("restart_btn");
    scr_ui_draw_wood_button(1210, 14, 1346, 52, _rst_lbl, true, _rst_hover, _rst_armed ? global.ui.wax : global.ui.brass_dark);
}

// =========================================================
// 2. QUIET PARCHMENT BANNER / MODE PROMPT
// =========================================================
var _show_txt = "";
var _show_col = global.ui.ink;
if (prep_mode == PREP_MODE.FEED && pending_hero != undefined) {
    _show_txt = scr_loc("absorb_prompt");
    _show_col = global.ui.wax;
} else if (prep_mode == PREP_MODE.SWAP && pending_hero != undefined) {
    _show_txt = scr_loc("swap_prompt");
    _show_col = global.ui.brass_dark;
} else if (prep_mode == PREP_MODE.FEED_SQUAD && feed_source_idx >= 0 && feed_source_idx < array_length(squad)) {
    _show_txt = scr_loc("feed_squad_prompt", [scr_hero_get_display_name(squad[feed_source_idx])]);
    _show_col = global.ui.emerald;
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

var _role_label = scr_loc("tray_role_ready");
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

draw_set_font(fnt_caption);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_color(global.ui.parchment);
draw_text(44, 608, scr_loc("tray_role_hdr"));
var _rar_hdr = scr_loc("tray_rarity_hdr") + ((team_mods.dice_sum_bonus > 0) ? (" (+" + string(team_mods.dice_sum_bonus) + ")") : "");
draw_text(242, 608, _rar_hdr);

draw_set_alpha(0.35);
draw_set_color(global.ui.felt_dark);
draw_line(226, 612, 226, 694);
draw_set_alpha(1);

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

var _roll_cost = get_roll_cost();
var _rescue_ready = is_rescue_roll_available();
var _can_roll = (_is_prep && !is_rolling && pending_hero == undefined && (_rescue_ready || gold >= _roll_cost));
var _roll_hover = (_can_roll && point_in_rectangle(_mx, _my, 38, 706, 238, 746));
var _roll_lbl = scr_loc("roll_btn", [_roll_cost]);
if (is_rolling) {
    _roll_lbl = scr_loc("roll_btn_rolling");
} else if (_rescue_ready) {
    _roll_lbl = scr_loc("roll_btn_rescue");
}
scr_ui_draw_wood_button(38, 706, 238, 746, _roll_lbl, _can_roll, _roll_hover, _rescue_ready ? global.ui.emerald : global.ui.brass);

draw_set_font(fnt_caption);
draw_set_halign(fa_left);
draw_set_valign(fa_middle);
draw_set_color(_rescue_ready ? global.ui.ivory : global.ui.parchment_dark);
var _pity_max = global.cfg.pity_epic_threshold;
var _next_step = max(2, roll_cost_step - team_mods.roll_step_discount);
var _footer_txt = _rescue_ready
    ? scr_loc("roll_footer_rescue", [rescue_rolls_used, global.cfg.rescue_rolls_max, pity_no_epic_count, _pity_max])
    : scr_loc("roll_footer", [rolls_this_wave, _roll_cost + _next_step, pity_no_epic_count, _pity_max]);
draw_text(250, 726, _footer_txt);

// =========================================================
// 5. CENTER-RIGHT ELEVATED PARCHMENT HERO CARD (576..964)
// =========================================================
if (pending_hero != undefined) {
    var _pr = global.role_db[pending_hero.role];
    var _prar = global.rarity_db[pending_hero.rarity];
    var _psp = scr_hero_get_sprites(pending_hero);
    var _psk = global.skill_db[$ _pr.skill_id];
    var _psk_n = (pending_hero.variant != "" && variable_struct_exists(global.variant_db, pending_hero.variant)) ? global.variant_db[$ pending_hero.variant].skill_name : _psk.name;
    var _psk_d = (pending_hero.variant != "" && variable_struct_exists(global.variant_db, pending_hero.variant)) ? global.variant_db[$ pending_hero.variant].skill_desc : _psk.desc;
    var _ps = pending_hero.stats;
    var _sell_v = scr_hero_get_sell_value(pending_hero);

    scr_ui_draw_parchment_card(576, 546, 964, 756, _prar.color, 38);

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
    var _p_star_str = (pending_hero.star > 1) ? (" " + string_repeat("*", pending_hero.star)) : "";
    draw_text(594, 566, scr_hero_get_display_name(pending_hero) + _p_star_str);
    draw_set_halign(fa_right);
    draw_set_color(_prar.color);
    draw_text(946, 566, _prar.name);

    draw_set_color(global.ui.ivory);
    draw_circle(630, 642, 34, false);
    draw_set_color(_prar.color);
    draw_circle(630, 642, 34, true);
    draw_sprite_ext(_psp.spr_idle, 0, 630, 666, 0.95, 0.95, 0, c_white, 1);

    if (pending_from_swap) {
        draw_set_font(fnt_caption);
        draw_set_halign(fa_center);
        draw_set_valign(fa_top);
        draw_set_color(global.ui.brass_dark);
        draw_text(630, 680, scr_loc("pending_swapped_tag"));
    }

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_font(fnt_body);
    draw_set_color(global.ui.ink);
    draw_text(680, 598, scr_loc("card_stats_top", [_ps.max_hp, _ps.atk_damage]));
    draw_text(680, 620, scr_loc("card_stats_bot", [_ps.defense, _ps.atk_range]));

    draw_set_font(fnt_caption);
    draw_set_color(global.ui.brass_dark);
    draw_text(680, 646, scr_loc("card_skill_label", [_psk_n]));
    draw_set_color(global.ui.ink_muted);
    draw_text(680, 664, _psk_d);

    var _h_dep = point_in_rectangle(_mx, _my, 590, 704, 728, 742);
    var _can_abs = (array_length(squad) > 0);
    var _h_abs = (_can_abs && point_in_rectangle(_mx, _my, 736, 704, 854, 742));
    var _can_psel = can_sell_pending_hero();
    var _h_sel = (_can_psel && point_in_rectangle(_mx, _my, 862, 704, 950, 742));

    var _dep_lbl = _squad_full
        ? ((prep_mode == PREP_MODE.SWAP) ? scr_loc("card_cancel_swap") : scr_loc("card_swap_board"))
        : scr_loc("card_place");
    var _dep_col = _squad_full ? global.ui.brass : global.ui.emerald;

    scr_ui_draw_wood_button(590, 704, 728, 742, _dep_lbl, true, _h_dep, _dep_col);
    scr_ui_draw_wood_button(736, 704, 854, 742, (prep_mode == PREP_MODE.FEED) ? scr_loc("card_cancel_feed") : scr_loc("card_feed"), _can_abs, _h_abs, global.ui.brass);
    scr_ui_draw_wood_button(862, 704, 950, 742, scr_loc("card_sell", [_sell_v]), _can_psel, _h_sel, global.ui.wax);
} else if (selected_hero_idx >= 0 && selected_hero_idx < array_length(squad)) {
    var _sh = squad[selected_hero_idx];
    var _sr = global.role_db[_sh.role];
    var _srar = global.rarity_db[_sh.rarity];
    var _ssp = scr_hero_get_sprites(_sh);
    var _ssk = global.skill_db[$ _sr.skill_id];
    var _sk_n = (_sh.variant != "" && variable_struct_exists(global.variant_db, _sh.variant)) ? global.variant_db[$ _sh.variant].skill_name : _ssk.name;
    var _sk_d = (_sh.variant != "" && variable_struct_exists(global.variant_db, _sh.variant)) ? global.variant_db[$ _sh.variant].skill_desc : _ssk.desc;
    var _ss = _sh.stats;
    var _s_sell = scr_hero_get_sell_value(_sh);

    scr_ui_draw_parchment_card(576, 546, 964, 756, _srar.color, 38);

    draw_set_font(fnt_title);
    draw_set_halign(fa_left);
    draw_set_valign(fa_middle);
    draw_set_color(global.ui.ink);
    draw_text(594, 566, scr_hero_get_display_name(_sh) + " " + string_repeat("*", _sh.star));
    draw_set_halign(fa_right);
    draw_set_color(_srar.color);
    draw_text(946, 566, _srar.name);

    draw_set_color(global.ui.ivory);
    draw_circle(630, 642, 34, false);
    draw_set_color(_srar.color);
    draw_circle(630, 642, 34, true);
    draw_sprite_ext(_ssp.spr_idle, 0, 630, 666, 0.95, 0.95, 0, c_white, 1);

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_font(fnt_body);
    draw_set_color(global.ui.ink);
    draw_text(680, 598, scr_loc("card_stats_top", [_ss.max_hp, _ss.atk_damage]));
    draw_text(680, 620, scr_loc("card_stats_bot", [_ss.defense, _ss.atk_range]));

    draw_set_font(fnt_caption);
    draw_set_color(global.ui.brass_dark);
    draw_text(680, 646, scr_loc("card_skill_label", [_sk_n]));
    draw_set_color(global.ui.ink_muted);
    draw_text(680, 664, _sk_d);

    var _exp_pct = (_sh.exp_next > 0) ? clamp((_sh.exp / _sh.exp_next) * 100, 0, 100) : 0;
    draw_set_color(global.ui.parchment_dark);
    draw_rectangle(590, 710, 736, 736, false);
    if (_exp_pct > 0) {
        draw_set_color(global.ui.brass);
        draw_rectangle(592, 712, 592 + (142 * _exp_pct * 0.01), 734, false);
    }
    draw_set_color(global.ui.walnut_dark);
    draw_rectangle(590, 710, 736, 736, true);

    draw_set_font(fnt_caption);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_color(global.ui.ink);
    draw_text(663, 723, scr_loc("card_exp_short", [_sh.exp, _sh.exp_next]));

    if (_is_prep) {
        var _can_sfeed = (array_length(squad) >= 2);
        var _is_sfeed_active = (prep_mode == PREP_MODE.FEED_SQUAD && feed_source_idx == selected_hero_idx);
        var _h_sfeed = (_can_sfeed && point_in_rectangle(_mx, _my, 744, 704, 842, 742));
        scr_ui_draw_wood_button(744, 704, 842, 742, _is_sfeed_active ? scr_loc("card_cancel_short") : scr_loc("card_feed_short"), _can_sfeed, _h_sfeed, global.ui.emerald);

        var _can_ssel = can_sell_squad_hero(selected_hero_idx);
        var _h_ssel = (_can_ssel && point_in_rectangle(_mx, _my, 850, 704, 950, 742));
        scr_ui_draw_wood_button(850, 704, 950, 742, scr_loc("card_sell", [_s_sell]), _can_ssel, _h_ssel, global.ui.wax);
    }
} else {
    scr_ui_draw_parchment_card(576, 604, 964, 756, global.ui.brass_dark, 0);

    draw_set_font(fnt_body);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(global.ui.ink);
    draw_text(596, 616, scr_loc("ledger_title"));

    draw_set_font(fnt_caption);
    var _odds = rarity_odds_cache;
    for (var _oi = 0; _oi < array_length(_odds); _oi++) {
        var _od = _odds[_oi];
        var _rdb = global.rarity_db[_od.rarity];
        var _ox = ((_oi mod 2) == 0) ? 596 : 780;
        var _oy = 642 + floor(_oi / 2) * 22;
        var _rng_str = (_od.min_sum == _od.max_sum) ? string(_od.min_sum) : (string(_od.min_sum) + "-" + string(_od.max_sum));
        draw_set_color(_rdb.color);
        draw_text(_ox, _oy, _rng_str + "  " + _rdb.name + " (" + string(_od.pct) + "%)");
    }

    draw_set_color(global.ui.ink_muted);
    draw_text(596, 720, scr_loc("ledger_hint"));
}

// =========================================================
// 5B. SIDE INSPECTOR CARD ON MAT (When pending_hero & board hero selected)
// =========================================================
if (_is_prep && pending_hero != undefined && selected_hero_idx >= 0 && selected_hero_idx < array_length(squad)) {
    var _bh = squad[selected_hero_idx];
    var _br = global.role_db[_bh.role];
    var _brar = global.rarity_db[_bh.rarity];
    var _bsp = scr_hero_get_sprites(_bh);
    var _bsk = global.skill_db[$ _br.skill_id];
    var _bsk_n = (_bh.variant != "" && variable_struct_exists(global.variant_db, _bh.variant)) ? global.variant_db[$ _bh.variant].skill_name : _bsk.name;
    var _bsk_d = (_bh.variant != "" && variable_struct_exists(global.variant_db, _bh.variant)) ? global.variant_db[$ _bh.variant].skill_desc : _bsk.desc;
    var _bs = _bh.stats;
    var _b_sell = scr_hero_get_sell_value(_bh);
    var _feed_gain = scr_hero_get_feed_exp(_bh, pending_hero);

    scr_ui_draw_parchment_card(966, 210, 1342, 462, _brar.color, 36);

    draw_set_font(fnt_body);
    draw_set_halign(fa_left);
    draw_set_valign(fa_middle);
    draw_set_color(global.ui.ink);
    draw_text(982, 228, scr_loc("inspector_on_board") + ": " + scr_hero_get_display_name(_bh) + " " + string_repeat("*", _bh.star));
    draw_set_font(fnt_caption);
    draw_set_halign(fa_right);
    draw_set_color(_brar.color);
    draw_text(1306, 228, _brar.name);

    // Close [X] button
    var _hx_close = point_in_rectangle(_mx, _my, 1314, 216, 1336, 238);
    scr_ui_draw_wood_button(1314, 216, 1336, 238, "X", true, _hx_close, global.ui.wax);

    // Portrait medallion
    draw_set_color(global.ui.ivory);
    draw_circle(1018, 304, 32, false);
    draw_set_color(_brar.color);
    draw_circle(1018, 304, 32, true);
    draw_sprite_ext(_bsp.spr_idle, 0, 1018, 326, 0.90, 0.90, 0, c_white, 1);

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_font(fnt_body);
    draw_set_color(global.ui.ink);
    draw_text(1064, 260, scr_loc("card_stats_top", [_bs.max_hp, _bs.atk_damage]));
    draw_text(1064, 282, scr_loc("card_stats_bot", [_bs.defense, _bs.atk_range]));

    draw_set_font(fnt_caption);
    draw_set_color(global.ui.brass_dark);
    draw_text(1064, 308, scr_loc("card_skill_label", [_bsk_n]));
    draw_set_color(global.ui.ink_muted);
    draw_text_ext(1064, 326, _bsk_d, 15, 264);

    // Star EXP bar
    var _b_exp_pct = (_bh.exp_next > 0) ? clamp((_bh.exp / _bh.exp_next) * 100, 0, 100) : 0;
    draw_set_color(global.ui.parchment_dark);
    draw_rectangle(980, 380, 1328, 402, false);
    if (_b_exp_pct > 0) {
        draw_set_color(global.ui.brass);
        draw_rectangle(982, 382, 982 + (344 * _b_exp_pct * 0.01), 400, false);
    }
    draw_set_color(global.ui.walnut_dark);
    draw_rectangle(980, 380, 1328, 402, true);

    draw_set_font(fnt_caption);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_color(global.ui.ink);
    draw_text(1154, 391, scr_loc("card_star_exp", [_bh.exp, _bh.exp_next]));

    // 3 direct actions: Swap | Feed +X | Sell +Xg
    var _h_iswap = point_in_rectangle(_mx, _my, 980, 412, 1084, 448);
    var _h_ifeed = point_in_rectangle(_mx, _my, 1092, 412, 1214, 448);
    var _can_isell = can_sell_squad_hero(selected_hero_idx);
    var _h_isell = (_can_isell && point_in_rectangle(_mx, _my, 1222, 412, 1328, 448));

    scr_ui_draw_wood_button(980, 412, 1084, 448, scr_loc("inspector_swap"), true, _h_iswap, global.ui.brass);
    scr_ui_draw_wood_button(1092, 412, 1214, 448, scr_loc("inspector_feed_exp", [_feed_gain]), true, _h_ifeed, global.ui.emerald);
    scr_ui_draw_wood_button(1222, 412, 1328, 448, scr_loc("card_sell", [_b_sell]), _can_isell, _h_isell, global.ui.wax);
}

// =========================================================
// 6. RIGHT DOMINANT PRIMARY ACTION (996..1342)
// =========================================================
var _can_start = (_is_prep && !is_rolling && pending_hero == undefined && array_length(squad) > 0);
var _start_hover = (_can_start && point_in_rectangle(_mx, _my, 996, 608, 1342, 700));

if (_is_prep) {
    var _cta_title = _is_boss_wave ? scr_loc("cta_boss_wave", [wave]) : scr_loc("cta_begin_wave", [wave]);
    var _cta_sub = _is_boss_wave ? scr_loc("cta_sub_boss") : (_can_start ? scr_loc("cta_sub_ready") : scr_loc("cta_sub_need_hero"));
    scr_ui_draw_wax_button(996, 608, 1342, 700, _cta_title, _cta_sub, _can_start, _start_hover, _is_boss_wave);
} else {
    var _rem_q = max(0, array_length(wave_queue) - wave_queue_idx);
    var _alive_e = scr_count_alive_enemies();
    scr_ui_draw_wax_button(996, 608, 1342, 700, scr_loc("cta_in_battle", [wave]), scr_loc("cta_enemies_left", [_alive_e + _rem_q]), false, false, _is_boss_wave);
}

if (cached_preview_wave != wave) {
    cached_preview_wave = wave;
    cached_preview_text = scr_wave_get_preview_text(wave);
}
draw_set_font(fnt_caption);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_color(global.ui.parchment);
draw_text(998, 710, scr_loc("upcoming_wave", [cached_preview_text]));
draw_set_color(global.ui.parchment_dark);
draw_text(998, 730, scr_loc("standing_heroes", [scr_count_alive_heroes(), array_length(squad)]));

// =========================================================
// 7. TOP-LEFT SYNERGY / RELIC HOVER TOOLTIP OVERLAY
// =========================================================
if (_syn_hover) {
    var _rows = array_length(global.synergy_db);
    var _ty2 = 64 + 34 + _rows * 24;
    scr_ui_draw_parchment_card(16, 60, 412, _ty2, global.ui.emerald, 28);

    draw_set_font(fnt_body);
    draw_set_halign(fa_left);
    draw_set_valign(fa_middle);
    draw_set_color(global.ui.ink);
    draw_text(28, 74, scr_loc("hud_synergy_tip_hdr"));

    draw_set_font(fnt_caption);
    draw_set_valign(fa_top);
    for (var _ti = 0; _ti < _rows; _ti++) {
        var _sd = global.synergy_db[_ti];
        var _is_on = false;
        for (var _ai = 0; _ai < array_length(_syns); _ai++) {
            if (_syns[_ai].id == _sd.id) { _is_on = true; break; }
        }
        draw_set_color(_is_on ? global.ui.emerald : global.ui.ink_muted);
        draw_text(28, 96 + _ti * 24, (_is_on ? "[ON] " : "[ ] ") + _sd.name + " (" + _sd.req + "): " + _sd.desc);
    }
} else if (_rel_hover) {
    var _rcnt = array_length(owned_relics);
    var _ry2 = 64 + 34 + max(1, _rcnt) * 24;
    scr_ui_draw_parchment_card(16, 60, 412, _ry2, global.ui.brass_dark, 28);

    draw_set_font(fnt_body);
    draw_set_halign(fa_left);
    draw_set_valign(fa_middle);
    draw_set_color(global.ui.ink);
    draw_text(28, 74, scr_loc("hud_relic_tip_hdr"));

    draw_set_font(fnt_caption);
    draw_set_valign(fa_top);
    if (_rcnt == 0) {
        draw_set_color(global.ui.ink_muted);
        draw_text(28, 96, scr_loc("hud_relic_tip_none"));
    } else {
        for (var _ri = 0; _ri < _rcnt; _ri++) {
            var _or = owned_relics[_ri];
            draw_set_color(global.ui.brass_dark);
            draw_text(28, 96 + _ri * 24, "* " + _or.name + ": " + _or.desc);
        }
    }
}

// =========================================================
// 8. RELIC CHOICE, VICTORY & GAME OVER MODALS
// =========================================================
if (global.game_state == GAME_STATE.RELIC_CHOICE) {
    draw_set_alpha(0.70);
    draw_set_color(global.ui.walnut_dark);
    draw_rectangle(0, 0, 1366, 768, false);
    draw_set_alpha(1);

    scr_ui_draw_parchment_card(370, 128, 996, 206, global.ui.brass, 0);
    draw_set_font(fnt_title);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_color(global.ui.wax_boss);
    draw_text(683, 154, scr_loc("relic_modal_title"));
    draw_set_font(fnt_caption);
    draw_set_color(global.ui.ink_muted);
    draw_text(683, 184, scr_loc("relic_modal_sub"));

    var _card_x1 = [208, 533, 858];
    for (var _ci = 0; _ci < min(3, array_length(relic_choices)); _ci++) {
        var _rc = relic_choices[_ci];
        var _rx1 = _card_x1[_ci];
        var _rx2 = _rx1 + 300;
        var _chov = point_in_rectangle(_mx, _my, _rx1, 230, _rx2, 500);

        scr_ui_draw_parchment_card(_rx1, 230, _rx2, 500, _chov ? global.ui.brass : global.ui.brass_dark, 54);

        draw_set_font(fnt_title);
        draw_set_halign(fa_center);
        draw_set_valign(fa_middle);
        draw_set_color(global.ui.ink);
        draw_text((_rx1 + _rx2) * 0.5, 257, _rc.name);

        draw_set_font(fnt_caption);
        draw_set_color(global.ui.brass_dark);
        draw_text(_rx2 - 20, 257, "[" + string(_ci + 1) + "]");

        draw_set_font(fnt_body);
        draw_set_halign(fa_center);
        draw_set_valign(fa_top);
        draw_set_color(global.ui.ink);
        draw_text_ext((_rx1 + _rx2) * 0.5, 322, _rc.desc, 22, 252);

        scr_ui_draw_wood_button(_rx1 + 30, 440, _rx2 - 30, 482, scr_loc("relic_claim_btn"), true, _chov, global.ui.brass);
    }
} else if (global.game_state == GAME_STATE.VICTORY) {
    draw_set_alpha(0.68);
    draw_set_color(global.ui.walnut_dark);
    draw_rectangle(0, 0, 1366, 768, false);
    draw_set_alpha(1);

    scr_ui_draw_parchment_card(433, 210, 933, 515, global.ui.brass, 58);

    draw_set_font(fnt_title);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_color(global.ui.emerald);
    draw_text(683, 240, scr_loc("victory_title", [wave - 1]));

    draw_set_font(fnt_body);
    draw_set_color(global.ui.ink);
    draw_text(683, 315, scr_loc("victory_summary", [array_length(squad), _squad_cap, best_wave]));
    draw_set_font(fnt_caption);
    draw_set_color(global.ui.ink_muted);
    draw_text(683, 355, scr_loc("victory_tip"));

    var _end_hover = point_in_rectangle(_mx, _my, 463, 426, 673, 482);
    var _nr_hover = point_in_rectangle(_mx, _my, 693, 426, 903, 482);
    scr_ui_draw_wax_button(463, 426, 673, 482, scr_loc("btn_continue_endless"), scr_loc("btn_continue_endless_sub"), true, _end_hover, false);
    scr_ui_draw_wood_button(693, 426, 903, 482, scr_loc("btn_new_run"), true, _nr_hover, global.ui.brass);
} else if (global.game_state == GAME_STATE.GAME_OVER) {
    draw_set_alpha(0.68);
    draw_set_color(global.ui.walnut_dark);
    draw_rectangle(0, 0, 1366, 768, false);
    draw_set_alpha(1);

    scr_ui_draw_parchment_card(433, 210, 933, 515, global.ui.wax_boss, 58);

    draw_set_font(fnt_title);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_color(global.ui.wax_boss);
    draw_text(683, 240, scr_loc("gameover_title", [wave]));

    draw_set_font(fnt_body);
    draw_set_color(global.ui.ink);
    draw_text(683, 315, scr_loc("gameover_summary", [array_length(squad), _squad_cap, best_wave]));
    draw_set_font(fnt_caption);
    draw_set_color(global.ui.ink_muted);
    draw_text(683, 355, scr_loc("gameover_tip"));

    var _r_hover = point_in_rectangle(_mx, _my, 553, 426, 813, 482);
    scr_ui_draw_wax_button(553, 426, 813, 482, scr_loc("btn_play_again"), scr_loc("btn_play_again_sub"), true, _r_hover, false);
}

// Debug overlay (F3)
scr_debug_draw_overlay(id);

// Always restore clean draw state
draw_set_font(-1);
draw_set_alpha(1);
draw_set_color(c_white);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
