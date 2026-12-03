/// @desc Validate state transition in GAME_STATE flow table
function scr_flow_can_transition(_from, _to) {
    switch (_from) {
        case GAME_STATE.PREP:
            return (_to == GAME_STATE.PREP || _to == GAME_STATE.COMBAT || _to == GAME_STATE.UPGRADE_CHOICE);
        case GAME_STATE.UPGRADE_CHOICE:
            return (_to == GAME_STATE.PREP || _to == GAME_STATE.UPGRADE_CHOICE);
        case GAME_STATE.COMBAT:
            return (_to == GAME_STATE.PREP || _to == GAME_STATE.RELIC_CHOICE || _to == GAME_STATE.VICTORY || _to == GAME_STATE.GAME_OVER);
        case GAME_STATE.RELIC_CHOICE:
            return (_to == GAME_STATE.PREP);
        case GAME_STATE.VICTORY:
            return (_to == GAME_STATE.RELIC_CHOICE || _to == GAME_STATE.PREP);
        case GAME_STATE.GAME_OVER:
            return (_to == GAME_STATE.PREP);
    }
    return false;
}

/// @desc Transition global.game_state through validated flow table
function scr_flow_set_state(_new_state) {
    if (!scr_flow_can_transition(global.game_state, _new_state)) {
        if (variable_global_exists("debug") && global.debug) {
            show_debug_message("INVALID STATE TRANSITION: " + string(global.game_state) + " -> " + string(_new_state));
        }
    }
    global.game_state = _new_state;
}

/// @desc Destroy transient battlefield entities and clear world-space ring VFX
function scr_flow_cleanup_battlefield() {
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
    global.vfx_list = [];
}

/// @desc Evaluate end-of-wave victory/defeat (win takes priority if both sides fall on the same tick)
function scr_flow_check_wave_end(_ctrl) {
    with (_ctrl) {
        var _wave_ticks = max(1, combat_ticks - telemetry.wave_start_tick);

        // 1. Check WIN first so simultaneous elimination on the same tick counts as victory
        if (wave_queue_idx >= array_length(wave_queue) && scr_count_alive_enemies() == 0) {
            var _alive_h = scr_count_alive_heroes();
            var _reward = 25 + wave * 5 + (scr_wave_is_boss(wave) ? 25 : 0);
            var _prev_cap = get_squad_cap();
            gold += _reward;
            scr_telemetry_record_gold_in(telemetry, _reward);
            scr_telemetry_record_wave(telemetry, wave, "win", _wave_ticks, _alive_h, squad, gold);

            scr_flow_cleanup_battlefield();

            var _cleared_wave = wave;
            var _was_boss = scr_wave_is_boss(_cleared_wave);
            wave += 1;
            best_wave = max(best_wave, wave);
            rolls_this_wave = 0;

            if (_cleared_wave == global.cfg.victory_wave && !endless_mode) {
                scr_telemetry_flush_run(telemetry, "victory", _cleared_wave, false, lives_left, gold, squad, team_mods.active_synergies);
                scr_flow_set_state(GAME_STATE.VICTORY);
                show_banner(scr_loc("banner_victory", [_cleared_wave]), global.ui.brass_dark, 9999);
            } else if (_was_boss) {
                open_relic_choice();
            } else {
                var _new_cap = get_squad_cap();
                scr_flow_set_state(GAME_STATE.PREP);
                if (_new_cap > _prev_cap) {
                    scr_action_check_auto_deploy_pending(id);
                }
                respawn_squad();
                if (_new_cap > _prev_cap) {
                    show_banner(scr_loc("banner_cap_unlocked", [_reward, _new_cap]), global.ui.brass_dark, 200);
                } else {
                    show_banner(scr_loc("banner_wave_cleared", [_reward, wave]), global.ui.emerald, 180);
                }
            }
            return true;
        }

        // 2. Check LOSS
        if (scr_count_alive_heroes() == 0) {
            scr_flow_cleanup_battlefield();

            if (scr_wave_is_boss(wave) && global.cfg.boss_fail_mode == "gameover") {
                scr_telemetry_record_wave(telemetry, wave, "boss_defeat", _wave_ticks, 0, squad, gold);
                scr_telemetry_flush_run(telemetry, "defeat", wave, endless_mode, lives_left, gold, squad, team_mods.active_synergies);
                scr_flow_set_state(GAME_STATE.GAME_OVER);
                show_banner(scr_loc("banner_fallen_boss", [wave]), global.ui.wax_boss, 9999);
            } else {
                lives_left = max(0, lives_left - 1);
                if (lives_left <= 0) {
                    scr_telemetry_record_wave(telemetry, wave, "defeat", _wave_ticks, 0, squad, gold);
                    scr_telemetry_flush_run(telemetry, "defeat", wave, endless_mode, lives_left, gold, squad, team_mods.active_synergies);
                    scr_flow_set_state(GAME_STATE.GAME_OVER);
                    show_banner(scr_loc("banner_fallen_wave", [wave]), global.ui.wax_boss, 9999);
                } else {
                    gold += global.cfg.comeback_gold;
                    scr_telemetry_record_gold_in(telemetry, global.cfg.comeback_gold);
                    scr_telemetry_record_wave(telemetry, wave, "retry", _wave_ticks, 0, squad, gold);
                    scr_flow_set_state(GAME_STATE.PREP);
                    rolls_this_wave = 0;
                    respawn_squad();
                    show_banner(scr_loc("banner_wave_failed", [global.cfg.comeback_gold, wave]), global.ui.wax, 180);
                }
            }
            return true;
        }
    }
    return false;
}
