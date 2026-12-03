scr_cosmetic_rand_init(current_time + floor(get_timer() mod 1000000));
if (!variable_global_exists("run_seed") || global.run_seed <= 0) {
    global.run_seed = scr_cosmetic_irandom_range(1, 2147483000);
}
random_set_seed(global.run_seed);
if (!variable_global_exists("telemetry_filename")) {
    global.telemetry_filename = "telemetry/runs.jsonl";
}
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
telemetry = scr_telemetry_new_run(global.run_seed);
cached_preview_wave = -1;
cached_preview_text = "";
rarity_odds_cache = scr_dice_get_rarity_odds();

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
    return scr_action_cycle_speed(id);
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
    return scr_action_place(id);
};

swap_pending_with_squad = function(_idx) {
    return scr_action_swap(id, _idx).ok;
};

feed_pending_to_squad = function(_idx) {
    return scr_action_feed_pending(id, _idx).ok;
};

feed_squad_to_squad = function(_src_idx, _dst_idx) {
    return scr_action_feed_squad(id, _src_idx, _dst_idx).ok;
};

sell_squad_hero = function(_idx) {
    return scr_action_sell_squad(id, _idx).ok;
};

open_relic_choice = function() {
    relic_choices = scr_tactics_build_relic_choices(owned_relics);
    scr_flow_set_state(GAME_STATE.RELIC_CHOICE);
};

claim_relic = function(_choice_idx) {
    return scr_action_pick_relic(id, _choice_idx);
};

start_roll = function() {
    return scr_action_roll(id);
};

finish_roll = function() {
    return scr_action_finish_roll(id);
};

start_wave = function() {
    return scr_action_begin_wave(id);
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

    // Wave ends when either side is completely eliminated (win checked first)
    scr_flow_check_wave_end(id);
};

restart_game = function(_outcome = "", _seed = -1) {
    return scr_action_restart(id, _outcome, _seed);
};

scr_debug_init();
scr_bot_init_from_cli(id);
