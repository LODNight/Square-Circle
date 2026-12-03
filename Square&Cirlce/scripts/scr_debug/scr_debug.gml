/// @desc Initialize cached debug overlay and test state
function scr_debug_init() {
    global.debug_cache_str = "";
    global.debug_cache_timer = 0;
    global.debug_test_summary = "";
}

/// @desc Handle debug hotkeys (F3 overlay, F4 tests, F5 replay seed, F6 toggle bot) and refresh cached overlay text
function scr_debug_update(_ctrl) {
    if (keyboard_check_pressed(vk_f3)) {
        global.debug = !global.debug;
        global.debug_cache_timer = 0;
    }
    if (keyboard_check_pressed(vk_f4)) {
        scr_debug_run_tests(_ctrl);
        global.debug_cache_timer = 0;
    }
    if (global.debug && keyboard_check_pressed(vk_f5)) {
        scr_action_restart(_ctrl, "", global.run_seed);
        global.debug_cache_timer = 0;
    }
    if (global.debug && keyboard_check_pressed(vk_f6) && variable_global_exists("bot")) {
        global.bot.enabled = !global.bot.enabled;
        global.debug_cache_timer = 0;
    }

    if (!global.debug) return;

    global.debug_cache_timer--;
    if (global.debug_cache_timer <= 0) {
        global.debug_cache_timer = 10;
        var _st_names = ["PREP", "COMBAT", "RELIC", "VICTORY", "GAME_OVER"];
        var _st = (global.game_state >= 0 && global.game_state < array_length(_st_names)) ? _st_names[global.game_state] : string(global.game_state);
        var _w = instance_exists(_ctrl) ? _ctrl.wave : 1;
        var _act = floor(max(0, _w - 1) / 5);
        var _bot_str = (variable_global_exists("bot") && global.bot.enabled)
            ? ("ON (" + global.bot.mode + " " + string(global.bot.completed_runs) + "/" + string(global.bot.target_runs) + ")")
            : "OFF";

        global.debug_cache_str =
            "FPS: " + string(fps) + " (real " + string(round(fps_real)) + ") | Speed: " + string(global.sim_speed) + "x\n" +
            "State: " + _st + " | Wave: " + string(_w) + " | Act: " + string(_act) + " | Seed: " + string(global.run_seed) + "\n" +
            "Inst: Hero=" + string(instance_number(obj_player_unit)) +
            " Enemy=" + string(instance_number(obj_enemy_unit)) +
            " Proj=" + string(instance_number(obj_projectile)) +
            " VFX=" + string(instance_number(obj_vfx)) +
            " Txt=" + string(instance_number(obj_damage_text)) + "\n" +
            "Bot [F6]: " + _bot_str + " | Replay Seed [F5] | Run Tests [F4]" +
            ((global.debug_test_summary != "") ? ("\nTests: " + global.debug_test_summary) : "");
    }
}

/// @desc Draw cached debug overlay panel when global.debug is enabled
function scr_debug_draw_overlay(_ctrl) {
    if (!global.debug || global.debug_cache_str == "") return;

    draw_set_alpha(0.78);
    draw_set_color(c_black);
    draw_rectangle(16, 62, 540, 166, false);
    draw_set_alpha(1);
    draw_set_color(global.ui.brass);
    draw_rectangle(16, 62, 540, 166, true);

    draw_set_font(fnt_caption);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(global.ui.ivory);
    draw_text(24, 68, global.debug_cache_str);

    draw_set_font(-1);
    draw_set_color(c_white);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_alpha(1);
}

/// @desc Run automated golden & invariant test suite (F4 or --run-tests)
function scr_debug_run_tests(_ctrl) {
    var _lines = [];
    var _pass = 0;
    var _fail = 0;

    var _record = function(_lines_arr, _name, _ok, _detail) {
        var _tag = _ok ? "PASS" : "FAIL";
        var _msg = "[" + _tag + "] " + _name + " - " + _detail;
        array_push(_lines_arr, _msg);
        show_debug_message(_msg);
        return _ok;
    };

    // 1. Monte Carlo 3d6 distribution (100,000 rolls)
    random_set_seed(777777);
    var _counts = [0, 0, 0, 0, 0, 0];
    var _n = 100000;
    for (var i = 0; i < _n; i++) {
        var _d = irandom_range(1, 6) + irandom_range(1, 6) + irandom_range(1, 6);
        _counts[scr_dice_sum_to_rarity(_d)] += 1;
    }
    var _expected = [25.9, 36.6, 21.3, 11.6, 4.2, 0.46];
    var _tols = [0.5, 0.5, 0.5, 0.5, 0.5, 0.15];
    var _mc_ok = true;
    var _mc_det = "";
    for (var r = 0; r < 6; r++) {
        var _pct = (_counts[r] / _n) * 100.0;
        var _diff = abs(_pct - _expected[r]);
        if (_diff > _tols[r]) _mc_ok = false;
        _mc_det += string_format(_pct, 1, 2) + "% ";
    }
    if (_record(_lines, "3d6_monte_carlo_100k", _mc_ok, _mc_det)) _pass++; else _fail++;

    // 2. Pity guarantee, Loaded Die clamp & Rescue Roll exclusion (B2)
    random_set_seed(12345);
    var _pity_ok = true;
    for (var p = 0; p < 50; p++) {
        var _pr = scr_dice_roll_hero(global.cfg.pity_epic_threshold, 0);
        if (_pr.rarity < HERO_RARITY.EPIC || _pr.rarity_sum < 14) _pity_ok = false;
        var _ld = scr_dice_roll_hero(0, 5);
        if (_ld.rarity_sum > 18) _pity_ok = false;
    }
    scr_action_restart(_ctrl, "", 9001);
    with (_ctrl) {
        gold = 0;
        squad = [];
        pending_hero = undefined;
        rescue_rolls_used = 0;
        pity_no_epic_count = 3;
        var _rr = scr_action_roll(id);
        if (!_rr.ok || pity_no_epic_count != 3) _pity_ok = false;
        scr_action_finish_roll(id);
    }
    if (_record(_lines, "pity_loaded_die_rescue_B2", _pity_ok, "pity>=14, sum<=18, rescue preserves pity")) _pass++; else _fail++;

    // 3. Roll cost scaling, Merchant's Ledger clamp & wave reset (B1)
    scr_action_restart(_ctrl, "", 9002);
    var _cost_ok = true;
    with (_ctrl) {
        if (get_roll_cost() != 10) _cost_ok = false;
        rolls_this_wave = 2;
        if (get_roll_cost() != 20) _cost_ok = false;
        owned_relics = [{ id: "merchants_ledger", name: "Merchant's Ledger", desc: "", repeatable: false }];
        recalc_team_mods();
        rolls_this_wave = 0;
        if (get_roll_cost() != 8) _cost_ok = false;
        rolls_this_wave = 1;
        if (get_roll_cost() != 12) _cost_ok = false;
        // Extreme discount clamp check (>=5 base, >=2 step)
        team_mods.roll_base_discount = 99;
        team_mods.roll_step_discount = 99;
        rolls_this_wave = 0;
        if (get_roll_cost() != 5) _cost_ok = false;
        rolls_this_wave = 1;
        if (get_roll_cost() != 7) _cost_ok = false;
    }
    if (_record(_lines, "roll_cost_and_ledger_B1", _cost_ok, "base=10 step=5 ledger clamp min 5/2")) _pass++; else _fail++;

    // 4. Soft-lock matrix (B3)
    var _sl_ok = true;
    scr_action_restart(_ctrl, "", 9003);
    with (_ctrl) {
        // Case A: squad=1, gold=0, rescue=2 (exhausted), pending=undefined -> cannot sell last hero
        var _h1 = scr_hero_create(HERO_ROLE.WARRIOR, HERO_RARITY.COMMON);
        squad = [_h1];
        pending_hero = undefined;
        gold = 0;
        rescue_rolls_used = global.cfg.rescue_rolls_max;
        if (can_sell_squad_hero(0)) _sl_ok = false;
        if (scr_action_sell_squad(id, 0).ok) _sl_ok = false;

        // Case B: squad=1, gold=0, rescue=0 -> CAN sell last hero, then Rescue Roll becomes available
        rescue_rolls_used = 0;
        if (!can_sell_squad_hero(0)) _sl_ok = false;
        if (!scr_action_sell_squad(id, 0).ok) _sl_ok = false;
        if (!is_rescue_roll_available()) _sl_ok = false;

        // Case C: squad=0, pending=1, gold=0, rescue=2 -> cannot sell pending, CAN place
        squad = [];
        pending_hero = scr_hero_create(HERO_ROLE.TANK, HERO_RARITY.COMMON);
        gold = 0;
        rescue_rolls_used = global.cfg.rescue_rolls_max;
        if (can_sell_pending_hero()) _sl_ok = false;
        if (scr_action_sell_pending(id).ok) _sl_ok = false;
        if (!scr_action_place(id).ok || array_length(squad) != 1) _sl_ok = false;
    }
    if (_record(_lines, "softlock_matrix_B3", _sl_ok, "last-hero sell guard, rescue fallback, pending place")) _pass++; else _fail++;

    // 5. State transition table (A1)
    var _st_ok = true;
    if (!scr_flow_can_transition(GAME_STATE.PREP, GAME_STATE.COMBAT)) _st_ok = false;
    if (scr_flow_can_transition(GAME_STATE.PREP, GAME_STATE.VICTORY)) _st_ok = false;
    if (!scr_flow_can_transition(GAME_STATE.COMBAT, GAME_STATE.RELIC_CHOICE)) _st_ok = false;
    if (!scr_flow_can_transition(GAME_STATE.VICTORY, GAME_STATE.RELIC_CHOICE)) _st_ok = false;
    if (scr_flow_can_transition(GAME_STATE.GAME_OVER, GAME_STATE.COMBAT)) _st_ok = false;
    if (!scr_flow_can_transition(GAME_STATE.GAME_OVER, GAME_STATE.PREP)) _st_ok = false;
    if (_record(_lines, "state_transition_table_A1", _st_ok, "valid & invalid transitions verified")) _pass++; else _fail++;

    // 6. Deterministic seed reproducibility (S2)
    var _det_run = function(_c, _s) {
        scr_action_restart(_c, "", _s);
        scr_action_roll(_c); scr_action_finish_roll(_c);
        scr_action_roll(_c); scr_action_finish_roll(_c);
        var _sig = "";
        for (var k = 0; k < array_length(_c.squad); k++) {
            var _h = _c.squad[k];
            _sig += string(_h.role) + ":" + string(_h.rarity) + ":" + string(_h.home_x) + "," + string(_h.home_y) + "|";
        }
        scr_action_begin_wave(_c);
        var _ticks = 0;
        while (global.game_state == GAME_STATE.COMBAT && _ticks < 3000) {
            with (_c) { step_combat_tick(); }
            _ticks++;
        }
        _sig += "W" + string(_c.wave) + "G" + string(_c.gold) + "L" + string(_c.lives_left) + "T" + string(_ticks);
        return _sig;
    };
    var _sig1 = _det_run(_ctrl, 424242);
    var _sig2 = _det_run(_ctrl, 424242);
    var _det_ok = (_sig1 == _sig2);
    if (_record(_lines, "deterministic_seed_424242", _det_ok, _sig1)) _pass++; else _fail++;

    // 7. Dead-owner projectile snapshot (C3 P0)
    scr_action_restart(_ctrl, "", 9007);
    var _proj_ok = false;
    var _atk_inst = instance_create_layer(300, 350, "Instances", obj_player_unit);
    var _tgt_inst = instance_create_layer(420, 350, "Instances", obj_enemy_unit);
    _atk_inst.atk_damage = 50;
    _atk_inst.crit_chance = 0;
    _tgt_inst.max_hp = 200;
    _tgt_inst.hp = 200;
    _tgt_inst.defense = 0;
    _tgt_inst.dodge = 0;
    var _proj = scr_spawn_projectile(_atk_inst, _tgt_inst, "arrow", 1.0, false, 0, false, 0, c_white);
    instance_destroy(_atk_inst);
    var _steps = 0;
    while (instance_exists(_proj) && _steps < 60) {
        with (_proj) { scr_projectile_step(); }
        _steps++;
    }
    if (instance_exists(_tgt_inst) && _tgt_inst.hp < 200) _proj_ok = true;
    if (instance_exists(_tgt_inst)) instance_destroy(_tgt_inst);
    if (_record(_lines, "dead_owner_projectile_C3", _proj_ok, "projectile deals damage after owner death")) _pass++; else _fail++;

    // 8. Simultaneous win & loss on same tick -> WIN priority (A2 P0)
    scr_action_restart(_ctrl, "", 9008);
    var _win_ok = false;
    with (_ctrl) {
        scr_flow_set_state(GAME_STATE.COMBAT);
        wave = 1;
        wave_queue = [];
        wave_queue_idx = 0;
        with (obj_player_unit) { instance_destroy(); }
        with (obj_enemy_unit) { instance_destroy(); }
        scr_flow_check_wave_end(id);
        _win_ok = (wave == 2 && global.game_state == GAME_STATE.PREP);
    }
    if (_record(_lines, "simultaneous_win_loss_A2", _win_ok, "win checked before loss")) _pass++; else _fail++;

    // --- S3 GOLDEN TESTS (Section 5.9: 15 cases) ---

    // 9. Cumulative EXP Lv 2..9 == [3, 7, 12, 18, 25, 33, 42, 52]
    var _exp_expected = [3, 7, 12, 18, 25, 33, 42, 52];
    var _exp_cum = 0;
    var _exp_ok = true;
    for (var _elv = 1; _elv <= 8; _elv++) {
        _exp_cum += scr_hero_exp_to_next(_elv);
        if (_exp_cum != _exp_expected[_elv - 1]) _exp_ok = false;
    }
    if (scr_hero_exp_to_next(9) != 0) _exp_ok = false;
    if (_record(_lines, "s3_exp_curve_lv2_to_lv9", _exp_ok, "3,7,12,18,25,33,42,52 & Lv9=0")) _pass++; else _fail++;

    // 10. Common Warrior Lv 1 (130/18/8) & Lv 9 no picks (182/25/11)
    var _cw = scr_hero_create(HERO_ROLE.WARRIOR, HERO_RARITY.COMMON);
    var _cw1_ok = (_cw.stats.max_hp == 130 && _cw.stats.atk_damage == 18 && _cw.stats.defense == 8);
    scr_hero_add_exp(_cw, 52);
    var _cw9_ok = (_cw.lv == 9 && _cw.stats.max_hp == 182 && _cw.stats.atk_damage == 25 && _cw.stats.defense == 11);
    if (_record(_lines, "s3_common_warrior_lv1_and_lv9", _cw1_ok && _cw9_ok, "Lv1=130/18/8 Lv9=182/25/11")) _pass++; else _fail++;

    // 11. Epic Tank Lv 6 no picks (x2.4375 -> HP 585, DEF 44)
    var _et = scr_hero_create(HERO_ROLE.TANK, HERO_RARITY.EPIC);
    scr_hero_add_exp(_et, 25);
    var _et_ok = (_et.lv == 6 && _et.stats.max_hp == 585 && _et.stats.defense == 44);
    if (_record(_lines, "s3_epic_tank_lv6_stats", _et_ok, "HP=" + string(_et.stats.max_hp) + " DEF=" + string(_et.stats.defense))) _pass++; else _fail++;

    // 12. Feed Common (absorb 1): +1 diff role, +2 same role; Feed Rare Lv 3 (exp_total 7): 3 + floor(7*0.5) = 6
    var _f_target_w = scr_hero_create(HERO_ROLE.WARRIOR, HERO_RARITY.COMMON);
    var _f_target_m = scr_hero_create(HERO_ROLE.MAGE, HERO_RARITY.COMMON);
    var _f_food_c = scr_hero_create(HERO_ROLE.WARRIOR, HERO_RARITY.COMMON);
    var _f_food_r = scr_hero_create(HERO_ROLE.ARCHER, HERO_RARITY.RARE);
    scr_hero_add_exp(_f_food_r, 7);
    var _fg_diff = scr_hero_get_feed_exp(_f_target_m, _f_food_c);
    var _fg_same = scr_hero_get_feed_exp(_f_target_w, _f_food_c);
    var _fg_rare = scr_hero_get_feed_exp(_f_target_w, _f_food_r);
    var _feed_ok = (_fg_diff == 1 && _fg_same == 2 && _fg_rare == 6);
    if (_record(_lines, "s3_feed_exp_formulas", _feed_ok, "diff=" + string(_fg_diff) + " same=" + string(_fg_same) + " rareLv3=" + string(_fg_rare))) _pass++; else _fail++;

    // 13. Hero Lv 1 receives 12 EXP -> Lv 4, exp == 0, pending_picks == 1
    var _h12 = scr_hero_create(HERO_ROLE.WARRIOR, HERO_RARITY.COMMON);
    scr_hero_add_exp(_h12, 12);
    var _h12_ok = (_h12.lv == 4 && _h12.exp == 0 && _h12.pending_picks == 1);
    if (_record(_lines, "s3_lv1_plus_12_exp", _h12_ok, "lv=" + string(_h12.lv) + " exp=" + string(_h12.exp) + " picks=" + string(_h12.pending_picks))) _pass++; else _fail++;

    // 14. Hero Lv 9 rejects Feed (max_level) & Sell prices: Common Lv9=9g, Rare Lv6=18g
    scr_action_restart(_ctrl, "", 9014);
    var _lv9_feed_blocked = false;
    with (_ctrl) {
        var _hm = scr_hero_create(HERO_ROLE.WARRIOR, HERO_RARITY.COMMON);
        scr_hero_add_exp(_hm, 52);
        _hm.pending_picks = 0;
        array_push(squad, _hm);
        pending_hero = scr_hero_create(HERO_ROLE.WARRIOR, HERO_RARITY.COMMON);
        var _fres = scr_action_feed_pending(id, 0);
        _lv9_feed_blocked = (!_fres.ok && _fres.reason == "max_level");
    }
    var _sc9 = scr_hero_get_sell_value(_cw);
    var _sr6_h = scr_hero_create(HERO_ROLE.ARCHER, HERO_RARITY.RARE);
    scr_hero_add_exp(_sr6_h, 25);
    var _sr6 = scr_hero_get_sell_value(_sr6_h);
    var _sell_ok = (_lv9_feed_blocked && _sc9 == 9 && _sr6 == 18);
    if (_record(_lines, "s3_max_lv_feed_and_sell_values", _sell_ok, "blocked=" + string(_lv9_feed_blocked) + " com9=" + string(_sc9) + " rar6=" + string(_sr6))) _pass++; else _fail++;

    // 15. Epic Warrior Tier 2 ALWAYS includes Ascend; Mystic Warrior Tier 2 NEVER includes Ascend
    var _ew = scr_hero_create(HERO_ROLE.WARRIOR, HERO_RARITY.EPIC);
    var _mw = scr_hero_create(HERO_ROLE.WARRIOR, HERO_RARITY.MYSTIC);
    random_set_seed(7777);
    var _ew_opts = scr_upgrade_roll_options(_ew, 2);
    var _mw_opts = scr_upgrade_roll_options(_mw, 2);
    var _ew_has_asc = false;
    var _mw_has_asc = false;
    for (var _ei = 0; _ei < array_length(_ew_opts); _ei++) {
        if (_ew_opts[_ei].id == "up_warrior_t2_ascend_knight") _ew_has_asc = true;
    }
    for (var _mi = 0; _mi < array_length(_mw_opts); _mi++) {
        if (string_pos("ascend_", _mw_opts[_mi].special) == 1) _mw_has_asc = true;
    }
    if (_record(_lines, "s3_variant_epic_vs_mystic_t2", _ew_has_asc && !_mw_has_asc, "epic_asc=" + string(_ew_has_asc) + " mystic_asc=" + string(_mw_has_asc))) _pass++; else _fail++;

    // 16. Pending Awakening blocks Begin Wave
    scr_action_restart(_ctrl, "", 9016);
    var _bw_blocked = false;
    with (_ctrl) {
        var _hw = scr_hero_create(HERO_ROLE.WARRIOR, HERO_RARITY.COMMON);
        scr_hero_add_exp(_hw, 7);
        array_push(squad, _hw);
        var _bres = scr_action_begin_wave(id);
        _bw_blocked = (!_bres.ok && _bres.reason == "pending_awaken");
    }
    if (_record(_lines, "s3_pending_awaken_blocks_wave", _bw_blocked, "begin_wave blocked with pending_awaken")) _pass++; else _fail++;

    // 17. Same seed produces identical 3 Awakening options; exhausted pool returns up_fallback_atk
    var _dh1 = scr_hero_create(HERO_ROLE.MAGE, HERO_RARITY.RARE);
    random_set_seed(55555);
    var _o1 = scr_upgrade_roll_options(_dh1, 1);
    random_set_seed(55555);
    var _o2 = scr_upgrade_roll_options(_dh1, 1);
    var _same_opts = (array_length(_o1) == 3 && array_length(_o2) == 3 && _o1[0].id == _o2[0].id && _o1[1].id == _o2[1].id && _o1[2].id == _o2[2].id);
    // Exhaust all tier 1 options for Mage
    _dh1.picks = ["up_mage_t1_wide_nova", "up_gen_t1_atk", "up_gen_t1_hp", "up_gen_t1_spd", "up_gen_t1_vamp", "up_gen_t1_mana", "up_gen_t1_def"];
    var _ofb = scr_upgrade_roll_options(_dh1, 1);
    var _fb_ok = (array_length(_ofb) == 1 && _ofb[0].id == "up_fallback_atk");
    if (_record(_lines, "s3_awaken_determinism_and_fallback", _same_opts && _fb_ok, "same_opts=" + string(_same_opts) + " fallback=" + string(_fb_ok))) _pass++; else _fail++;

    // 18. Mage Wide Nova increases Nova radius by exact +20%
    var _mg = scr_hero_create(HERO_ROLE.MAGE, HERO_RARITY.COMMON);
    var _rad_before = scr_tactics_get_nova_radius(_mg);
    scr_hero_pick_upgrade(_mg, "up_mage_t1_wide_nova");
    var _rad_after = scr_tactics_get_nova_radius(_mg);
    var _nova_ok = (_rad_after == round(_rad_before * 1.20) && _rad_after > _rad_before);
    if (_record(_lines, "s3_mage_wide_nova_radius", _nova_ok, "before=" + string(_rad_before) + " after=" + string(_rad_after))) _pass++; else _fail++;

    // Restore clean run state
    scr_action_restart(_ctrl, "", -1);

    global.debug_test_summary = string(_pass) + "/" + string(_pass + _fail) + " PASS";
    show_debug_message("TEST_SUMMARY=" + global.debug_test_summary);

    try {
        var _dir = game_save_id + "telemetry";
        if (!directory_exists(_dir)) directory_create(_dir);
        var _tpath = _dir + "/test_results.txt";
        var _fh = file_text_open_write(_tpath);
        if (_fh >= 0) {
            for (var l = 0; l < array_length(_lines); l++) {
                file_text_write_string(_fh, _lines[l]);
                file_text_writeln(_fh);
            }
            file_text_write_string(_fh, "SUMMARY: " + global.debug_test_summary);
            file_text_writeln(_fh);
            file_text_close(_fh);
        }
        show_debug_message("TEST_RESULTS_PATH=" + _tpath);
    } catch (_e) {
        // Ignore file write errors in test summary
    }

    return (_fail == 0);
}

/// @desc Export real wave composition & scaling from scr_wave_build_queue() to telemetry/wave_dump.json
function scr_debug_dump_waves(_ctrl) {
    var _wave_nums = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 25, 30];
    var _waves = [];
    var _ms = global.cfg.squad_cap_milestones;

    for (var wi = 0; wi < array_length(_wave_nums); wi++) {
        var _w = _wave_nums[wi];
        var _q = scr_wave_build_queue(_w);
        var _is_boss = scr_wave_is_boss(_w);
        var _act = floor(max(0, _w - 1) / 5);
        var _gold_reward = 25 + _w * 5 + (_is_boss ? 25 : 0);

        var _cap = global.cfg.squad_cap_base;
        var _cap_unlock = false;
        for (var m = 0; m < array_length(_ms); m++) {
            if (_w >= _ms[m]) _cap += 1;
            if (_w == _ms[m]) _cap_unlock = true;
        }

        var _counts = {};
        var _order = [];
        var _boss_key = "";
        var _hp_mult = 1.0;
        var _atk_mult = 1.0;

        for (var i = 0; i < array_length(_q); i++) {
            var _e = _q[i];
            if (i == 0) {
                _hp_mult = _e.hp_mult;
                _atk_mult = _e.atk_mult;
            }
            if (_e.is_boss) {
                _boss_key = _e.enemy_key;
            }
            if (!variable_struct_exists(_counts, _e.enemy_key)) {
                _counts[$ _e.enemy_key] = 0;
                array_push(_order, _e.enemy_key);
            }
            _counts[$ _e.enemy_key] += 1;
        }

        var _roster = [];
        for (var k = 0; k < array_length(_order); k++) {
            var _ek = _order[k];
            var _edb = global.enemy_db[$ _ek];
            array_push(_roster, {
                enemy_key: _ek,
                name: _edb.name,
                count: _counts[$ _ek],
                is_boss: (_ek == _boss_key)
            });
        }

        array_push(_waves, {
            wave: _w,
            act: _act,
            is_endless: (_w > global.cfg.victory_wave),
            is_boss: _is_boss,
            boss_key: _boss_key,
            total_enemies: array_length(_q),
            hp_mult: round(_hp_mult * 1000) / 1000,
            atk_mult: round(_atk_mult * 1000) / 1000,
            gold_reward: _gold_reward,
            squad_cap: _cap,
            squad_cap_unlock: _cap_unlock,
            preview_text: scr_wave_get_preview_text(_w),
            enemies: _roster
        });
    }

    var _payload = {
        schema_version: 1,
        source: "scr_wave_build_queue",
        victory_wave: global.cfg.victory_wave,
        squad_cap_base: global.cfg.squad_cap_base,
        squad_cap_milestones: global.cfg.squad_cap_milestones,
        waves: _waves
    };

    var _dir = game_save_id + "telemetry";
    if (!directory_exists(_dir)) directory_create(_dir);
    var _path = _dir + "/wave_dump.json";
    var _fh = file_text_open_write(_path);
    if (_fh >= 0) {
        file_text_write_string(_fh, json_stringify(_payload));
        file_text_writeln(_fh);
        file_text_close(_fh);
    }
    show_debug_message("WAVE_DUMP_PATH=" + _path);
}

/// @desc Export real S3 upgrade_db, role_db, rarity_db, variant_db, skill_db, and cfg to telemetry/upgrade_dump.json
function scr_debug_dump_upgrades(_ctrl) {
    var _roles = [];
    for (var i = 0; i < array_length(global.role_db); i++) {
        var _r = global.role_db[i];
        var _sk = global.skill_db[$ _r.skill_id];
        array_push(_roles, {
            id: _r.id,
            key: global.role_keys[i],
            name: _r.name,
            short: _r.short,
            frontline: _r.frontline,
            skill_id: _r.skill_id,
            skill_name: _sk.name,
            skill_desc: _sk.desc,
            skill_mana: _sk.max_mana,
            max_hp: _r.max_hp,
            atk_damage: _r.atk_damage,
            defense: _r.defense,
            atk_range: _r.atk_range,
            atk_speed: _r.atk_speed,
            move_speed: _r.move_speed,
            dodge: _r.dodge,
            aoe_radius: _r.aoe_radius,
            aoe_ratio: _r.aoe_ratio,
            heal_ratio: _r.heal_ratio,
            trait: _r.trait
        });
    }

    var _rarities = [];
    for (var j = 0; j < array_length(global.rarity_db); j++) {
        var _rar = global.rarity_db[j];
        var _ve = false;
        for (var v = 0; v < array_length(global.cfg.variant_rarities); v++) {
            if (_rar.id == global.cfg.variant_rarities[v]) _ve = true;
        }
        array_push(_rarities, {
            id: _rar.id,
            key: global.rarity_keys[j],
            name: _rar.name,
            short: _rar.short,
            mult: _rar.mult,
            sell_gold: _rar.sell_gold,
            absorb_val: _rar.absorb_val,
            variant_eligible: _ve
        });
    }

    var _upgrades = [];
    for (var u = 0; u < array_length(global.upgrade_list); u++) {
        var _up = global.upgrade_list[u];
        var _uname = scr_loc(_up.name_key);
        var _udesc = (_up.desc_val > 0) ? scr_loc(_up.desc_key, [_up.desc_val]) : scr_loc(_up.desc_key);
        array_push(_upgrades, {
            id: _up.id,
            role: _up.role,
            tier: _up.tier,
            name: _uname,
            desc: _udesc,
            desc_val: _up.desc_val,
            requires: _up.requires,
            mods: _up.mods,
            special: _up.special
        });
    }
    var _fb = global.upgrade_db[$ "up_fallback_atk"];
    array_push(_upgrades, {
        id: _fb.id,
        role: _fb.role,
        tier: _fb.tier,
        name: scr_loc(_fb.name_key),
        desc: scr_loc(_fb.desc_key, [_fb.desc_val]),
        desc_val: _fb.desc_val,
        requires: _fb.requires,
        mods: _fb.mods,
        special: _fb.special
    });

    var _payload = {
        schema_version: 2,
        source: "scr_upgrade_db_init",
        config: {
            level_max: global.cfg.level_max,
            exp_to_next_base: global.cfg.exp_to_next_base,
            level_stat_step: global.cfg.level_stat_step,
            awaken_levels: global.cfg.awaken_levels,
            awaken_options: global.cfg.awaken_options,
            awaken_tier_scale: global.cfg.awaken_tier_scale,
            feed_refund_ratio: global.cfg.feed_refund_ratio,
            feed_same_role_mult: global.cfg.feed_same_role_mult,
            sell_level_step: global.cfg.sell_level_step
        },
        roles: _roles,
        rarities: _rarities,
        variants: global.variant_db,
        skills: global.skill_db,
        upgrades: _upgrades
    };

    var _dir = game_save_id + "telemetry";
    if (!directory_exists(_dir)) directory_create(_dir);
    var _path = _dir + "/upgrade_dump.json";
    var _fh = file_text_open_write(_path);
    if (_fh >= 0) {
        file_text_write_string(_fh, json_stringify(_payload));
        file_text_writeln(_fh);
        file_text_close(_fh);
    }
    show_debug_message("UPGRADE_DUMP_PATH=" + _path);
}
