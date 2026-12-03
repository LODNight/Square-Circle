randomize();
scr_game_data_init();
scr_display_init();
depth = -900;

// Player deployment zone (centered summoning circle on battle mat)
zone_x1 = 90;
zone_y1 = 180;
zone_x2 = 640;
zone_y2 = 540;

// Economy, lives, squad cap & wave progression
gold = global.cfg.start_gold;
wave = 1;
best_wave = 1;
max_lives = global.cfg.max_lives;
lives_left = max_lives;
base_roll_cost = global.cfg.base_roll_cost;
roll_cost_step = global.cfg.roll_cost_step;
rolls_this_wave = 0;

bonus_squad_cap = 0;
bonus_team_atk_pct = 0;
rescue_rolls_used = 0;
pity_no_epic_count = 0;
endless_mode = false;
combat_ticks = 0;
restart_confirm_timer = 0;
telemetry = scr_telemetry_new_run();

// Squad, Synergies & Boss Relics
squad = [];
owned_relics = [];
relic_choices = [];
team_mods = scr_tactics_calc_team_mods(squad, owned_relics, bonus_team_atk_pct);

// 2-step dice roll state (focal highlight)
is_rolling = false;
roll_anim_timer = 0;
roll_anim_max = 42;
anim_role_die = 1;
anim_rarity_dice = [1, 1, 1];
last_roll = undefined;
pending_hero = undefined;
pending_from_swap = false;
card_reveal_flash = 0;

// Selection, drag-and-drop, swap & feed state
selected_hero_idx = -1;
prep_mode = PREP_MODE.NORMAL;
feed_source_idx = -1;
press_hero_idx = -1;
press_start_x = 0;
press_start_y = 0;
is_dragging = false;
drag_offset_x = 0;
drag_offset_y = 0;

// Active wave spawn queue
wave_queue = [];
wave_queue_idx = 0;
wave_spawn_timer = 0;

// Quiet parchment toast banner
banner_text = scr_loc("banner_wave1_intro");
banner_timer = 180;
banner_color = global.ui.ink;

// --- Controller Helper Methods ---

recalc_team_mods = function() {
    team_mods = scr_tactics_calc_team_mods(squad, owned_relics, bonus_team_atk_pct);
};

get_roll_cost = function() {
    var _eff_base = max(5, base_roll_cost - team_mods.roll_base_discount);
    var _eff_step = max(2, roll_cost_step - team_mods.roll_step_discount);
    return _eff_base + rolls_this_wave * _eff_step;
};

get_squad_cap = function() {
    var _cap = global.cfg.squad_cap_base + bonus_squad_cap;
    var _ms = global.cfg.squad_cap_milestones;
    for (var i = 0; i < array_length(_ms); i++) {
        if (wave >= _ms[i]) _cap += 1;
    }
    return _cap;
};

is_rescue_roll_available = function() {
    return (
        array_length(squad) == 0 &&
        pending_hero == undefined &&
        gold < get_roll_cost() &&
        rescue_rolls_used < global.cfg.rescue_rolls_max
    );
};

can_sell_squad_hero = function(_idx) {
    if (_idx < 0 || _idx >= array_length(squad)) return false;
    if (array_length(squad) > 1 || pending_hero != undefined) return true;

    var _refund = scr_hero_get_sell_value(squad[_idx]);
    if ((gold + _refund) >= get_roll_cost()) return true;
    if (rescue_rolls_used < global.cfg.rescue_rolls_max) return true;
    return false;
};

can_sell_pending_hero = function() {
    if (pending_hero == undefined) return false;
    if (array_length(squad) > 0) return true;

    var _refund = scr_hero_get_sell_value(pending_hero);
    if ((gold + _refund) >= get_roll_cost()) return true;
    if (rescue_rolls_used < global.cfg.rescue_rolls_max) return true;
    return false;
};

cycle_sim_speed = function() {
    var _levels = global.cfg.sim_speed_levels;
    var _idx = 0;
    for (var i = 0; i < array_length(_levels); i++) {
        if (_levels[i] == global.sim_speed) {
            _idx = (i + 1) mod array_length(_levels);
            break;
        }
    }
    global.sim_speed = _levels[_idx];
};

show_banner = function(_txt, _col, _dur = 140) {
    banner_text = _txt;
    banner_color = _col;
    banner_timer = _dur;
};

show_absorb_banner = function(_target_h, _res) {
    if (_res.ascended) {
        show_banner(scr_loc("banner_ascended", [global.role_db[_target_h.role].name, scr_hero_get_display_name(_target_h), _res.new_star]), global.ui.brass_dark, 180);
    } else if (_res.leveled_up) {
        show_banner(scr_loc("banner_star_up", [scr_hero_get_display_name(_target_h), _res.new_star]), global.ui.brass_dark, 140);
    } else {
        show_banner(scr_loc("banner_fed_exp", [_res.gained, scr_hero_get_display_name(_target_h)]), global.ui.emerald, 100);
    }
};

step_vfx_and_text = function() {
    for (var i = array_length(global.vfx_list) - 1; i >= 0; i--) {
        var _v = global.vfx_list[i];
        _v.r = lerp(_v.r, _v.max_r, 0.22);
        _v.alpha -= 0.055;
        if (_v.alpha <= 0) {
            array_delete(global.vfx_list, i, 1);
        }
    }
    with (obj_projectile) {
        scr_projectile_step();
    }
    with (obj_vfx) {
        scr_vfx_step();
    }
    with (obj_damage_text) {
        scr_damage_text_step();
    }
};

respawn_squad = function() {
    recalc_team_mods();

    with (obj_player_unit) {
        instance_destroy();
    }

    for (var i = 0; i < array_length(squad); i++) {
        var _h = squad[i];
        var _inst = instance_create_layer(_h.home_x, _h.home_y, "Instances", obj_player_unit);
        scr_hero_apply_to_instance(_h, _inst, team_mods);
        _h.inst = _inst;
    }
};

find_deploy_pos = function(_role) {
    var _r = global.role_db[_role];
    var _xmin = _r.frontline ? 400 : 130;
    var _xmax = _r.frontline ? 600 : 355;
    var _ymin = 205;
    var _ymax = 515;

    var _best_x = irandom_range(_xmin, _xmax);
    var _best_y = irandom_range(_ymin, _ymax);
    var _best_min_dist = -1;

    for (var _try = 0; _try < 20; _try++) {
        var _cx = irandom_range(_xmin, _xmax);
        var _cy = irandom_range(_ymin, _ymax);
        var _min_d = 999999;

        for (var i = 0; i < array_length(squad); i++) {
            var _d = point_distance(_cx, _cy, squad[i].home_x, squad[i].home_y);
            if (_d < _min_d) _min_d = _d;
        }

        if (_min_d >= 52) {
            return { x: _cx, y: _cy };
        }
        if (_min_d > _best_min_dist) {
            _best_min_dist = _min_d;
            _best_x = _cx;
            _best_y = _cy;
        }
    }

    return { x: _best_x, y: _best_y };
};

deploy_pending_hero = function() {
    if (pending_hero == undefined) return;
    var _cap = get_squad_cap();
    if (array_length(squad) >= _cap) {
        show_banner(scr_loc("banner_board_full", [array_length(squad), _cap]), global.ui.wax, 110);
        return;
    }

    var _pos = find_deploy_pos(pending_hero.role);
    pending_hero.home_x = _pos.x;
    pending_hero.home_y = _pos.y;

    array_push(squad, pending_hero);
    selected_hero_idx = array_length(squad) - 1;
    pending_hero = undefined;
    pending_from_swap = false;
    prep_mode = PREP_MODE.NORMAL;
    feed_source_idx = -1;

    respawn_squad();
    scr_vfx_add(_pos.x, _pos.y - 20, 40, global.ui.brass);
};

swap_pending_with_squad = function(_idx) {
    if (pending_hero == undefined) return false;
    if (_idx < 0 || _idx >= array_length(squad)) return false;

    var _old_h = squad[_idx];
    var _new_h = pending_hero;

    _new_h.home_x = _old_h.home_x;
    _new_h.home_y = _old_h.home_y;
    _old_h.inst = noone;

    squad[_idx] = _new_h;
    pending_hero = _old_h;
    pending_from_swap = true;
    selected_hero_idx = _idx;
    prep_mode = PREP_MODE.NORMAL;
    feed_source_idx = -1;

    respawn_squad();
    scr_vfx_add(_new_h.home_x, _new_h.home_y - 20, 48, global.ui.brass);
    show_banner(scr_loc("banner_swapped", [scr_hero_get_display_name(_new_h), scr_hero_get_display_name(_old_h)]), global.ui.brass_dark, 130);
    return true;
};

feed_pending_to_squad = function(_idx) {
    if (pending_hero == undefined) return false;
    if (_idx < 0 || _idx >= array_length(squad)) return false;

    var _target_h = squad[_idx];
    var _res = scr_hero_absorb(_target_h, pending_hero);

    pending_hero = undefined;
    pending_from_swap = false;
    prep_mode = PREP_MODE.NORMAL;
    feed_source_idx = -1;
    selected_hero_idx = _idx;

    respawn_squad();
    show_absorb_banner(_target_h, _res);
    return true;
};

feed_squad_to_squad = function(_src_idx, _dst_idx) {
    if (_src_idx == _dst_idx) return false;
    if (_src_idx < 0 || _src_idx >= array_length(squad)) return false;
    if (_dst_idx < 0 || _dst_idx >= array_length(squad)) return false;

    var _food_h = squad[_src_idx];
    var _target_h = squad[_dst_idx];
    var _res = scr_hero_absorb(_target_h, _food_h);

    if (instance_exists(_food_h.inst)) {
        instance_destroy(_food_h.inst);
    }
    array_delete(squad, _src_idx, 1);

    selected_hero_idx = (_dst_idx > _src_idx) ? (_dst_idx - 1) : _dst_idx;
    prep_mode = PREP_MODE.NORMAL;
    feed_source_idx = -1;

    respawn_squad();
    show_absorb_banner(_target_h, _res);
    return true;
};

sell_squad_hero = function(_idx) {
    if (_idx < 0 || _idx >= array_length(squad)) return false;
    if (!can_sell_squad_hero(_idx)) {
        show_banner(scr_loc("banner_cannot_sell_last"), global.ui.wax, 120);
        return false;
    }

    var _sel_h = squad[_idx];
    var _refund = scr_hero_get_sell_value(_sel_h);
    gold += _refund;
    if (instance_exists(_sel_h.inst)) {
        instance_destroy(_sel_h.inst);
    }
    array_delete(squad, _idx, 1);

    selected_hero_idx = -1;
    prep_mode = PREP_MODE.NORMAL;
    feed_source_idx = -1;

    respawn_squad();
    show_banner(scr_loc("banner_sold_hero", [_refund]), global.ui.brass_dark, 90);
    return true;
};

open_relic_choice = function() {
    relic_choices = scr_tactics_build_relic_choices(owned_relics);
    global.game_state = GAME_STATE.RELIC_CHOICE;
};

claim_relic = function(_choice_idx) {
    if (_choice_idx < 0 || _choice_idx >= array_length(relic_choices)) return;

    var _rel = relic_choices[_choice_idx];
    switch (_rel.id) {
        case "extra_seat":
        case "endless_seat":
            bonus_squad_cap += 1;
            break;
        case "golden_tribute":
            gold += 60;
            break;
        case "battle_drill":
            bonus_team_atk_pct += 0.10;
            break;
    }

    if (!_rel.repeatable) {
        array_push(owned_relics, _rel);
    }

    scr_telemetry_record_relic(telemetry, _rel.id);
    relic_choices = [];
    global.game_state = GAME_STATE.PREP;
    respawn_squad();
    show_banner(scr_loc("relic_claimed_banner", [_rel.name]), global.ui.brass_dark, 180);
};

start_roll = function() {
    if (global.game_state != GAME_STATE.PREP) return;
    if (is_rolling) return;
    if (pending_hero != undefined) {
        show_banner(scr_loc("banner_resolve_pending"), global.ui.wax, 110);
        return;
    }

    var _rescue = is_rescue_roll_available();
    var _cost = get_roll_cost();
    if (!_rescue && gold < _cost) {
        show_banner(scr_loc("banner_need_gold", [_cost]), global.ui.wax, 110);
        return;
    }

    if (_rescue) {
        rescue_rolls_used += 1;
    } else {
        gold -= _cost;
        rolls_this_wave += 1;
    }

    last_roll = scr_dice_roll_hero(pity_no_epic_count, team_mods.dice_sum_bonus);
    last_roll.was_rescue = _rescue;

    if (last_roll.rarity >= HERO_RARITY.EPIC) {
        pity_no_epic_count = 0;
    } else {
        pity_no_epic_count += 1;
    }

    scr_telemetry_record_roll(telemetry, last_roll, _rescue);

    is_rolling = true;
    roll_anim_timer = roll_anim_max;
    card_reveal_flash = 0;
    anim_role_die = irandom_range(1, 6);
    anim_rarity_dice = [irandom_range(1, 6), irandom_range(1, 6), irandom_range(1, 6)];
    selected_hero_idx = -1;
    prep_mode = PREP_MODE.NORMAL;
    feed_source_idx = -1;
};

finish_roll = function() {
    if (!is_rolling || last_roll == undefined) return;
    is_rolling = false;
    roll_anim_timer = 0;
    card_reveal_flash = 1.0;

    var _rolled = last_roll.hero;
    var _rname = global.role_db[_rolled.role].name;
    var _rar = global.rarity_db[_rolled.rarity];
    var _cap = get_squad_cap();

    if (array_length(squad) < _cap) {
        // Auto-place onto an empty board slot
        var _pos = find_deploy_pos(_rolled.role);
        _rolled.home_x = _pos.x;
        _rolled.home_y = _pos.y;

        array_push(squad, _rolled);
        selected_hero_idx = array_length(squad) - 1;
        pending_hero = undefined;
        pending_from_swap = false;
        prep_mode = PREP_MODE.NORMAL;
        feed_source_idx = -1;

        respawn_squad();
        scr_vfx_add(_pos.x, _pos.y - 20, 44, _rar.color);

        if (last_roll.was_rescue) {
            show_banner(scr_loc("banner_auto_placed_rescue", [_rar.name, _rname]), _rar.color, 130);
        } else if (last_roll.pity_triggered) {
            show_banner(scr_loc("banner_auto_placed_pity", [_rar.name, _rname, array_length(squad), _cap]), _rar.color, 130);
        } else {
            show_banner(scr_loc("banner_auto_placed", [_rar.name, _rname, array_length(squad), _cap]), _rar.color, 110);
        }
    } else {
        // Board full -> hold in pending tray for Swap / Feed / Sell while keeping board editable
        pending_hero = _rolled;
        pending_from_swap = false;
        prep_mode = PREP_MODE.NORMAL;
        feed_source_idx = -1;

        if (last_roll.was_rescue) {
            show_banner(scr_loc("banner_rescue_roll"), _rar.color, 120);
        } else if (last_roll.pity_triggered) {
            show_banner(scr_loc("banner_rolled_pity_full", [_rar.name, _rname]), _rar.color, 140);
        } else {
            show_banner(scr_loc("banner_rolled_full", [_rar.name, _rname]), _rar.color, 120);
        }
    }
};

start_wave = function() {
    if (global.game_state != GAME_STATE.PREP) return;
    if (is_rolling) return;
    if (pending_hero != undefined) {
        show_banner(scr_loc("banner_resolve_before_battle"), global.ui.wax, 110);
        return;
    }
    if (array_length(squad) <= 0) {
        show_banner(scr_loc("banner_need_hero"), global.ui.wax, 110);
        return;
    }

    selected_hero_idx = -1;
    prep_mode = PREP_MODE.NORMAL;
    feed_source_idx = -1;
    press_hero_idx = -1;
    is_dragging = false;
    restart_confirm_timer = 0;

    respawn_squad();

    global.game_state = GAME_STATE.COMBAT;
    wave_queue = scr_wave_build_queue(wave);
    wave_queue_idx = 0;
    wave_spawn_timer = 30;
    telemetry.wave_start_tick = combat_ticks;

    if (scr_wave_is_boss(wave)) {
        show_banner(scr_loc("banner_boss_warning", [wave]), global.ui.wax_boss, 150);
    } else {
        show_banner(scr_loc("banner_wave_engaged", [wave]), global.ui.ink, 90);
    }
};

step_combat_tick = function() {
    combat_ticks += 1;

    if (wave_queue_idx < array_length(wave_queue)) {
        wave_spawn_timer--;
        if (wave_spawn_timer <= 0) {
            var _entry = wave_queue[wave_queue_idx];
            scr_wave_spawn_enemy(_entry, 195, 525);
            wave_queue_idx++;
            if (wave_queue_idx < array_length(wave_queue)) {
                wave_spawn_timer = wave_queue[wave_queue_idx].delay;
            }
        }
    }

    with (obj_unit_parent) {
        scr_unit_control_states();
    }
    step_vfx_and_text();

    var _wave_ticks = max(1, combat_ticks - telemetry.wave_start_tick);

    // Wave ends when either side is completely eliminated
    if (scr_count_alive_heroes() == 0) {
        with (obj_enemy_unit) {
            instance_destroy();
        }
        with (obj_projectile) {
            instance_destroy();
        }
        with (obj_vfx) {
            instance_destroy();
        }
        with (obj_damage_text) {
            instance_destroy();
        }

        if (scr_wave_is_boss(wave)) {
            scr_telemetry_record_wave(telemetry, wave, "boss_defeat", _wave_ticks, 0, array_length(squad), gold);
            scr_telemetry_flush_run(telemetry, "defeat", wave, endless_mode, lives_left, gold, squad, team_mods.active_synergies);
            global.game_state = GAME_STATE.GAME_OVER;
            show_banner(scr_loc("banner_fallen_boss", [wave]), global.ui.wax_boss, 9999);
        } else {
            lives_left = max(0, lives_left - 1);
            if (lives_left <= 0) {
                scr_telemetry_record_wave(telemetry, wave, "defeat", _wave_ticks, 0, array_length(squad), gold);
                scr_telemetry_flush_run(telemetry, "defeat", wave, endless_mode, lives_left, gold, squad, team_mods.active_synergies);
                global.game_state = GAME_STATE.GAME_OVER;
                show_banner(scr_loc("banner_fallen_wave", [wave]), global.ui.wax_boss, 9999);
            } else {
                gold += global.cfg.comeback_gold;
                scr_telemetry_record_wave(telemetry, wave, "retry", _wave_ticks, 0, array_length(squad), gold);
                global.game_state = GAME_STATE.PREP;
                rolls_this_wave = 0;
                respawn_squad();
                show_banner(scr_loc("banner_wave_failed", [global.cfg.comeback_gold, wave]), global.ui.wax, 180);
            }
        }
    } else if (wave_queue_idx >= array_length(wave_queue) && scr_count_alive_enemies() == 0) {
        var _alive_h = scr_count_alive_heroes();
        var _reward = 25 + wave * 5 + (scr_wave_is_boss(wave) ? 25 : 0);
        var _prev_cap = get_squad_cap();
        gold += _reward;
        scr_telemetry_record_wave(telemetry, wave, "win", _wave_ticks, _alive_h, array_length(squad), gold);

        with (obj_projectile) {
            instance_destroy();
        }
        with (obj_vfx) {
            instance_destroy();
        }
        with (obj_damage_text) {
            instance_destroy();
        }

        var _cleared_wave = wave;
        var _was_boss = scr_wave_is_boss(_cleared_wave);
        wave += 1;
        best_wave = max(best_wave, wave);
        rolls_this_wave = 0;

        if (_cleared_wave == global.cfg.victory_wave && !endless_mode) {
            scr_telemetry_flush_run(telemetry, "victory", _cleared_wave, false, lives_left, gold, squad, team_mods.active_synergies);
            global.game_state = GAME_STATE.VICTORY;
            show_banner(scr_loc("banner_victory", [_cleared_wave]), global.ui.brass_dark, 9999);
        } else if (_was_boss) {
            open_relic_choice();
        } else {
            var _new_cap = get_squad_cap();
            global.game_state = GAME_STATE.PREP;
            respawn_squad();
            if (_new_cap > _prev_cap) {
                show_banner(scr_loc("banner_cap_unlocked", [_reward, _new_cap]), global.ui.brass_dark, 200);
            } else {
                show_banner(scr_loc("banner_wave_cleared", [_reward, wave]), global.ui.emerald, 180);
            }
        }
    }
};

restart_game = function(_outcome = "") {
    if (_outcome != "" && (telemetry.total_rolls > 0 || wave > 1)) {
        scr_telemetry_flush_run(telemetry, _outcome, wave, endless_mode, lives_left, gold, squad, team_mods.active_synergies);
    }

    with (obj_player_unit) {
        instance_destroy();
    }
    with (obj_enemy_unit) {
        instance_destroy();
    }
    with (obj_projectile) {
        instance_destroy();
    }
    with (obj_vfx) {
        instance_destroy();
    }
    with (obj_damage_text) {
        instance_destroy();
    }

    best_wave = max(best_wave, wave);
    gold = global.cfg.start_gold;
    wave = 1;
    lives_left = max_lives;
    rolls_this_wave = 0;
    bonus_squad_cap = 0;
    bonus_team_atk_pct = 0;
    rescue_rolls_used = 0;
    pity_no_epic_count = 0;
    endless_mode = false;
    combat_ticks = 0;
    restart_confirm_timer = 0;
    telemetry = scr_telemetry_new_run();

    squad = [];
    owned_relics = [];
    relic_choices = [];
    recalc_team_mods();

    is_rolling = false;
    roll_anim_timer = 0;
    card_reveal_flash = 0;
    last_roll = undefined;
    pending_hero = undefined;
    pending_from_swap = false;
    selected_hero_idx = -1;
    prep_mode = PREP_MODE.NORMAL;
    feed_source_idx = -1;
    press_hero_idx = -1;
    is_dragging = false;
    wave_queue = [];
    wave_queue_idx = 0;
    wave_spawn_timer = 0;
    global.vfx_list = [];
    global.game_state = GAME_STATE.PREP;

    show_banner(scr_loc("banner_wave1_intro"), global.ui.ink, 180);
};
