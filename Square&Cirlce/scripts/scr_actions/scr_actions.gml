/// @desc Cycle combat simulation speed (1x / 2x / 3x)
function scr_action_cycle_speed(_ctrl) {
    with (_ctrl) {
        if (global.game_state != GAME_STATE.PREP && global.game_state != GAME_STATE.COMBAT) {
            return { ok: false, reason: "invalid_state" };
        }
        var _levels = global.cfg.sim_speed_levels;
        var _idx = 0;
        for (var i = 0; i < array_length(_levels); i++) {
            if (_levels[i] == global.sim_speed) {
                _idx = (i + 1) mod array_length(_levels);
                break;
            }
        }
        global.sim_speed = _levels[_idx];
        return { ok: true, reason: "ok" };
    }
    return { ok: false, reason: "no_controller" };
}

/// @desc Start a 2-step dice roll (or free Rescue Roll) during PREP
function scr_action_roll(_ctrl) {
    with (_ctrl) {
        if (global.game_state != GAME_STATE.PREP) {
            return { ok: false, reason: "not_in_prep" };
        }
        if (is_rolling) {
            return { ok: false, reason: "already_rolling" };
        }
        if (pending_hero != undefined) {
            show_banner(scr_loc("banner_resolve_pending"), global.ui.wax, 110);
            return { ok: false, reason: "pending_hero_active" };
        }

        var _rescue = is_rescue_roll_available();
        var _cost = get_roll_cost();
        if (!_rescue && gold < _cost) {
            show_banner(scr_loc("banner_need_gold", [_cost]), global.ui.wax, 110);
            return { ok: false, reason: "insufficient_gold" };
        }

        if (_rescue) {
            rescue_rolls_used += 1;
        } else {
            gold -= _cost;
            rolls_this_wave += 1;
            scr_telemetry_record_gold_out(telemetry, _cost, true);
        }

        last_roll = scr_dice_roll_hero(pity_no_epic_count, team_mods.dice_sum_bonus);
        last_roll.was_rescue = _rescue;

        if (!_rescue) {
            if (last_roll.rarity >= HERO_RARITY.EPIC) {
                pity_no_epic_count = 0;
            } else {
                pity_no_epic_count += 1;
            }
        }

        scr_telemetry_record_roll(telemetry, last_roll, _rescue);

        is_rolling = true;
        roll_anim_timer = roll_anim_max;
        card_reveal_flash = 0;
        anim_role_die = scr_cosmetic_irandom_range(1, 6);
        anim_rarity_dice = [scr_cosmetic_irandom_range(1, 6), scr_cosmetic_irandom_range(1, 6), scr_cosmetic_irandom_range(1, 6)];
        selected_hero_idx = -1;
        prep_mode = PREP_MODE.NORMAL;
        feed_source_idx = -1;
        return { ok: true, reason: _rescue ? "rescue_roll" : "ok" };
    }
    return { ok: false, reason: "no_controller" };
}

/// @desc Resolve an active dice roll into auto-place or pending tray
function scr_action_finish_roll(_ctrl) {
    with (_ctrl) {
        if (!is_rolling || last_roll == undefined) {
            return { ok: false, reason: "not_rolling" };
        }
        is_rolling = false;
        roll_anim_timer = 0;
        card_reveal_flash = 1.0;

        var _rolled = last_roll.hero;
        var _rname = global.role_db[_rolled.role].name;
        var _rar = global.rarity_db[_rolled.rarity];
        var _cap = get_squad_cap();

        if (array_length(squad) < _cap) {
            var _pos = find_deploy_pos(_rolled.role);
            _rolled.home_x = _pos.x;
            _rolled.home_y = _pos.y;

            array_push(squad, _rolled);
            scr_telemetry_record_action(telemetry, "place");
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
            return { ok: true, reason: "auto_placed" };
        } else {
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
            return { ok: true, reason: "pending_tray" };
        }
    }
    return { ok: false, reason: "no_controller" };
}

/// @desc Place the pending hero onto the board if squad capacity permits
function scr_action_place(_ctrl) {
    with (_ctrl) {
        if (global.game_state != GAME_STATE.PREP) {
            return { ok: false, reason: "not_in_prep" };
        }
        if (pending_hero == undefined) {
            return { ok: false, reason: "no_pending_hero" };
        }
        var _cap = get_squad_cap();
        if (array_length(squad) >= _cap) {
            show_banner(scr_loc("banner_board_full", [array_length(squad), _cap]), global.ui.wax, 110);
            return { ok: false, reason: "squad_full" };
        }

        var _pos = find_deploy_pos(pending_hero.role);
        pending_hero.home_x = _pos.x;
        pending_hero.home_y = _pos.y;

        array_push(squad, pending_hero);
        scr_telemetry_record_action(telemetry, "place");
        selected_hero_idx = array_length(squad) - 1;
        pending_hero = undefined;
        pending_from_swap = false;
        prep_mode = PREP_MODE.NORMAL;
        feed_source_idx = -1;

        respawn_squad();
        scr_vfx_add(_pos.x, _pos.y - 20, 40, global.ui.brass);
        return { ok: true, reason: "ok" };
    }
    return { ok: false, reason: "no_controller" };
}

/// @desc Auto-place pending_hero if squad cap increased while a pending hero was waiting
function scr_action_check_auto_deploy_pending(_ctrl) {
    with (_ctrl) {
        if (pending_hero != undefined && array_length(squad) < get_squad_cap()) {
            var _pname = scr_hero_get_display_name(pending_hero);
            var _res = scr_action_place(id);
            if (_res.ok) {
                show_banner(scr_loc("banner_auto_placed", [global.rarity_db[squad[selected_hero_idx].rarity].name, _pname, array_length(squad), get_squad_cap()]), global.ui.brass_dark, 140);
            }
            return _res;
        }
        return { ok: false, reason: "nothing_to_deploy" };
    }
    return { ok: false, reason: "no_controller" };
}

/// @desc Swap pending hero onto board slot _idx and move previous board hero to pending tray
function scr_action_swap(_ctrl, _idx) {
    with (_ctrl) {
        if (global.game_state != GAME_STATE.PREP) {
            return { ok: false, reason: "not_in_prep" };
        }
        if (pending_hero == undefined) {
            return { ok: false, reason: "no_pending_hero" };
        }
        if (_idx < 0 || _idx >= array_length(squad)) {
            return { ok: false, reason: "invalid_index" };
        }

        var _old_h = squad[_idx];
        var _new_h = pending_hero;

        _new_h.home_x = _old_h.home_x;
        _new_h.home_y = _old_h.home_y;
        _old_h.inst = noone;

        squad[_idx] = _new_h;
        pending_hero = _old_h;
        pending_from_swap = true;
        scr_telemetry_record_action(telemetry, "swap");
        selected_hero_idx = _idx;
        prep_mode = PREP_MODE.NORMAL;
        feed_source_idx = -1;

        respawn_squad();
        scr_vfx_add(_new_h.home_x, _new_h.home_y - 20, 48, global.ui.brass);
        show_banner(scr_loc("banner_swapped", [scr_hero_get_display_name(_new_h), scr_hero_get_display_name(_old_h)]), global.ui.brass_dark, 130);
        return { ok: true, reason: "ok" };
    }
    return { ok: false, reason: "no_controller" };
}

/// @desc Feed pending hero into squad hero at _idx
function scr_action_feed_pending(_ctrl, _idx) {
    with (_ctrl) {
        if (global.game_state != GAME_STATE.PREP) {
            return { ok: false, reason: "not_in_prep" };
        }
        if (pending_hero == undefined) {
            return { ok: false, reason: "no_pending_hero" };
        }
        if (_idx < 0 || _idx >= array_length(squad)) {
            return { ok: false, reason: "invalid_index" };
        }

        var _target_h = squad[_idx];
        if (_target_h.lv >= global.cfg.level_max) {
            show_banner(scr_loc("banner_max_level"), global.ui.wax, 110);
            return { ok: false, reason: "max_level" };
        }
        var _res = scr_hero_absorb(_target_h, pending_hero);
        scr_telemetry_record_action(telemetry, "feed");

        pending_hero = undefined;
        pending_from_swap = false;
        prep_mode = PREP_MODE.NORMAL;
        feed_source_idx = -1;
        selected_hero_idx = _idx;

        respawn_squad();
        show_absorb_banner(_target_h, _res);
        if (_target_h.pending_picks > 0) {
            scr_action_open_upgrade_modal(id, _idx);
        }
        return { ok: true, reason: "ok" };
    }
    return { ok: false, reason: "no_controller" };
}

/// @desc Feed squad hero at _src_idx into squad hero at _dst_idx
function scr_action_feed_squad(_ctrl, _src_idx, _dst_idx) {
    with (_ctrl) {
        if (global.game_state != GAME_STATE.PREP) {
            return { ok: false, reason: "not_in_prep" };
        }
        if (_src_idx == _dst_idx) {
            return { ok: false, reason: "self_feed" };
        }
        if (_src_idx < 0 || _src_idx >= array_length(squad) || _dst_idx < 0 || _dst_idx >= array_length(squad)) {
            return { ok: false, reason: "invalid_index" };
        }

        var _food_h = squad[_src_idx];
        var _target_h = squad[_dst_idx];
        if (_target_h.lv >= global.cfg.level_max) {
            show_banner(scr_loc("banner_max_level"), global.ui.wax, 110);
            return { ok: false, reason: "max_level" };
        }
        var _res = scr_hero_absorb(_target_h, _food_h);
        scr_telemetry_record_action(telemetry, "feed");

        if (instance_exists(_food_h.inst)) {
            instance_destroy(_food_h.inst);
        }
        array_delete(squad, _src_idx, 1);

        var _new_dst = (_dst_idx > _src_idx) ? (_dst_idx - 1) : _dst_idx;
        selected_hero_idx = _new_dst;
        prep_mode = PREP_MODE.NORMAL;
        feed_source_idx = -1;

        respawn_squad();
        show_absorb_banner(_target_h, _res);
        if (_target_h.pending_picks > 0) {
            scr_action_open_upgrade_modal(id, _new_dst);
        }
        return { ok: true, reason: "ok" };
    }
    return { ok: false, reason: "no_controller" };
}

/// @desc Sell squad hero at _idx (guarded against last-hero soft-lock)
function scr_action_sell_squad(_ctrl, _idx) {
    with (_ctrl) {
        if (global.game_state != GAME_STATE.PREP) {
            return { ok: false, reason: "not_in_prep" };
        }
        if (_idx < 0 || _idx >= array_length(squad)) {
            return { ok: false, reason: "invalid_index" };
        }
        if (!can_sell_squad_hero(_idx)) {
            show_banner(scr_loc("banner_cannot_sell_last"), global.ui.wax, 120);
            return { ok: false, reason: "cannot_sell_last" };
        }

        var _sel_h = squad[_idx];
        var _refund = scr_hero_get_sell_value(_sel_h);
        gold += _refund;
        scr_telemetry_record_gold_in(telemetry, _refund);
        scr_telemetry_record_action(telemetry, "sell");
        if (instance_exists(_sel_h.inst)) {
            instance_destroy(_sel_h.inst);
        }
        array_delete(squad, _idx, 1);

        selected_hero_idx = -1;
        prep_mode = PREP_MODE.NORMAL;
        feed_source_idx = -1;

        respawn_squad();
        show_banner(scr_loc("banner_sold_hero", [_refund]), global.ui.brass_dark, 90);
        return { ok: true, reason: "ok" };
    }
    return { ok: false, reason: "no_controller" };
}

/// @desc Sell pending hero (guarded against soft-lock when squad is empty)
function scr_action_sell_pending(_ctrl) {
    with (_ctrl) {
        if (global.game_state != GAME_STATE.PREP) {
            return { ok: false, reason: "not_in_prep" };
        }
        if (pending_hero == undefined) {
            return { ok: false, reason: "no_pending_hero" };
        }
        if (!can_sell_pending_hero()) {
            show_banner(scr_loc("banner_cannot_sell_pending"), global.ui.wax, 120);
            return { ok: false, reason: "cannot_sell_last" };
        }

        var _sell_g = scr_hero_get_sell_value(pending_hero);
        gold += _sell_g;
        scr_telemetry_record_gold_in(telemetry, _sell_g);
        scr_telemetry_record_action(telemetry, "sell");
        pending_hero = undefined;
        pending_from_swap = false;
        prep_mode = PREP_MODE.NORMAL;
        feed_source_idx = -1;
        show_banner(scr_loc("banner_sold_hero", [_sell_g]), global.ui.brass_dark, 90);
        return { ok: true, reason: "ok" };
    }
    return { ok: false, reason: "no_controller" };
}

/// @desc Return index of first squad hero with pending Awakening picks, or -1
function scr_action_has_pending_awaken(_ctrl) {
    with (_ctrl) {
        for (var i = 0; i < array_length(squad); i++) {
            if (squad[i].pending_picks > 0) return i;
        }
    }
    return -1;
}

/// @desc Open UPGRADE_CHOICE modal for squad[_hero_idx]
function scr_action_open_upgrade_modal(_ctrl, _hero_idx) {
    with (_ctrl) {
        if (_hero_idx < 0 || _hero_idx >= array_length(squad)) {
            return { ok: false, reason: "invalid_index" };
        }
        var _h = squad[_hero_idx];
        if (_h.pending_picks <= 0) {
            return { ok: false, reason: "no_pending_picks" };
        }
        upgrade_hero_idx = _hero_idx;
        upgrade_choices = scr_upgrade_roll_options(_h);
        var _ids = [];
        for (var i = 0; i < array_length(upgrade_choices); i++) {
            array_push(_ids, upgrade_choices[i].id);
        }
        scr_telemetry_record_awaken_offered(telemetry, _ids);
        scr_flow_set_state(GAME_STATE.UPGRADE_CHOICE);
        return { ok: true, reason: "ok" };
    }
    return { ok: false, reason: "no_controller" };
}

/// @desc Pick Awakening upgrade at _choice_idx for current upgrade_hero_idx
function scr_action_pick_upgrade(_ctrl, _choice_idx) {
    with (_ctrl) {
        if (global.game_state != GAME_STATE.UPGRADE_CHOICE) {
            return { ok: false, reason: "not_in_upgrade_choice" };
        }
        if (upgrade_hero_idx < 0 || upgrade_hero_idx >= array_length(squad)) {
            upgrade_choices = [];
            scr_flow_set_state(GAME_STATE.PREP);
            return { ok: false, reason: "invalid_hero" };
        }
        if (_choice_idx < 0 || _choice_idx >= array_length(upgrade_choices)) {
            return { ok: false, reason: "invalid_choice" };
        }

        var _h = squad[upgrade_hero_idx];
        var _u = upgrade_choices[_choice_idx];
        var _res = scr_hero_pick_upgrade(_h, _u.id);
        if (!_res.ok) return _res;

        scr_telemetry_record_awaken_picked(telemetry, _u.id);
        upgrade_choices = [];
        respawn_squad();

        var _uname = scr_loc(_u.name_key);
        if (_res.ascended) {
            show_banner(scr_loc("banner_ascended", [global.role_db[_h.role].name, scr_hero_get_display_name(_h), _h.lv]), global.ui.brass_dark, 180);
        } else {
            show_banner(scr_loc("upgrade_claimed_banner", [scr_hero_get_display_name(_h), _uname]), global.ui.brass_dark, 150);
        }

        // If hero or another hero still has queued Awakening picks, open next immediately
        var _next_idx = scr_action_has_pending_awaken(id);
        if (_next_idx >= 0) {
            scr_action_open_upgrade_modal(id, _next_idx);
        } else {
            upgrade_hero_idx = -1;
            scr_flow_set_state(GAME_STATE.PREP);
        }
        return { ok: true, reason: "ok" };
    }
    return { ok: false, reason: "no_controller" };
}

/// @desc Lock preparation and launch COMBAT for the current wave
function scr_action_begin_wave(_ctrl) {
    with (_ctrl) {
        if (global.game_state != GAME_STATE.PREP) {
            return { ok: false, reason: "not_in_prep" };
        }
        if (is_rolling) {
            return { ok: false, reason: "is_rolling" };
        }
        if (pending_hero != undefined) {
            show_banner(scr_loc("banner_resolve_before_battle"), global.ui.wax, 110);
            return { ok: false, reason: "pending_hero_active" };
        }
        if (scr_action_has_pending_awaken(id) >= 0) {
            show_banner(scr_loc("banner_awaken_pending"), global.ui.wax, 120);
            return { ok: false, reason: "pending_awaken" };
        }
        if (array_length(squad) <= 0) {
            show_banner(scr_loc("banner_need_hero"), global.ui.wax, 110);
            return { ok: false, reason: "empty_squad" };
        }

        selected_hero_idx = -1;
        prep_mode = PREP_MODE.NORMAL;
        feed_source_idx = -1;
        press_hero_idx = -1;
        is_dragging = false;
        restart_confirm_timer = 0;

        respawn_squad();

        scr_flow_set_state(GAME_STATE.COMBAT);
        wave_queue = scr_wave_build_queue(wave);
        wave_queue_idx = 0;
        wave_spawn_timer = 30;
        scr_telemetry_begin_wave(telemetry, combat_ticks, array_length(wave_queue));

        if (scr_wave_is_boss(wave)) {
            show_banner(scr_loc("banner_boss_warning", [wave]), global.ui.wax_boss, 150);
        } else {
            show_banner(scr_loc("banner_wave_engaged", [wave]), global.ui.ink, 90);
        }
        return { ok: true, reason: "ok" };
    }
    return { ok: false, reason: "no_controller" };
}

/// @desc Claim Boss Relic choice at _choice_idx and transition to PREP
function scr_action_pick_relic(_ctrl, _choice_idx) {
    with (_ctrl) {
        if (global.game_state != GAME_STATE.RELIC_CHOICE) {
            return { ok: false, reason: "not_in_relic_choice" };
        }
        if (_choice_idx < 0 || _choice_idx >= array_length(relic_choices)) {
            return { ok: false, reason: "invalid_choice" };
        }

        var _rel = relic_choices[_choice_idx];
        switch (_rel.id) {
            case "extra_seat":
            case "endless_seat":
                bonus_squad_cap += 1;
                break;
            case "golden_tribute":
                gold += 60;
                scr_telemetry_record_gold_in(telemetry, 60);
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
        scr_flow_set_state(GAME_STATE.PREP);
        scr_action_check_auto_deploy_pending(id);
        respawn_squad();
        show_banner(scr_loc("relic_claimed_banner", [_rel.name]), global.ui.brass_dark, 180);
        return { ok: true, reason: "ok" };
    }
    return { ok: false, reason: "no_controller" };
}

/// @desc Enter Endless Mode from VICTORY modal and open Boss Relic selection
function scr_action_continue_endless(_ctrl) {
    with (_ctrl) {
        if (global.game_state != GAME_STATE.VICTORY) {
            return { ok: false, reason: "not_in_victory" };
        }
        endless_mode = true;
        open_relic_choice();
        return { ok: true, reason: "ok" };
    }
    return { ok: false, reason: "no_controller" };
}

/// @desc Reset run state back to Wave 1 PREP with optional deterministic _seed
function scr_action_restart(_ctrl, _outcome = "", _seed = -1) {
    with (_ctrl) {
        if (_outcome != "" && (telemetry.total_rolls > 0 || wave > 1)) {
            scr_telemetry_flush_run(telemetry, _outcome, wave, endless_mode, lives_left, gold, squad, team_mods.active_synergies);
        }

        with (obj_player_unit) {
            instance_destroy();
        }
        scr_flow_cleanup_battlefield();

        if (_seed >= 0) {
            global.run_seed = _seed;
        } else {
            global.run_seed = scr_cosmetic_irandom_range(1, 2147483000);
        }
        random_set_seed(global.run_seed);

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
        cached_preview_wave = -1;
        cached_preview_text = "";
        telemetry = scr_telemetry_new_run(global.run_seed);

        squad = [];
        owned_relics = [];
        relic_choices = [];
        upgrade_hero_idx = -1;
        upgrade_choices = [];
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
        scr_flow_set_state(GAME_STATE.PREP);

        show_banner(scr_loc("banner_wave1_intro"), global.ui.ink, 180);
        return { ok: true, reason: "ok" };
    }
    return { ok: false, reason: "no_controller" };
}
