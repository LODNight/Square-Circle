/// @desc Initialize bot configuration and parse CLI automation flags
function scr_bot_init_from_cli(_ctrl) {
    global.bot = {
        enabled: false,
        cli_mode: false,
        run_tests_only: false,
        mode: "priority",
        target_runs: 200,
        completed_runs: 0,
        seed_base: 1000,
        max_rolls_wave: 4,
        bot_speed: 30,
        stuck_ticks: 0,
        max_stuck_ticks: 3600,
        last_sig: "",
        started: false
    };

    var _pc = parameter_count();
    for (var i = 1; i < _pc; i++) {
        var _arg = parameter_string(i);
        if (_arg == "--run-tests") {
            global.bot.cli_mode = true;
            global.bot.run_tests_only = true;
        } else if (string_pos("--bot-runs=", _arg) == 1) {
            global.bot.cli_mode = true;
            global.bot.enabled = true;
            global.bot.target_runs = max(1, real(string_delete(_arg, 1, 11)));
        } else if (string_pos("--bot-mode=", _arg) == 1) {
            global.bot.mode = string_delete(_arg, 1, 11);
        } else if (string_pos("--bot-seed-base=", _arg) == 1) {
            global.bot.seed_base = floor(real(string_delete(_arg, 1, 16)));
        } else if (string_pos("--bot-max-rolls=", _arg) == 1) {
            global.bot.max_rolls_wave = clamp(floor(real(string_delete(_arg, 1, 16))), 1, 12);
        } else if (string_pos("--bot-speed=", _arg) == 1) {
            global.bot.bot_speed = clamp(floor(real(string_delete(_arg, 1, 12))), 1, 200);
        } else if (string_pos("--bot-out=", _arg) == 1) {
            global.telemetry_filename = string_delete(_arg, 1, 10);
        }
    }

    if (global.bot.cli_mode) {
        draw_enable_drawevent(false);
        show_debug_message("GAME_SAVE_ID=" + game_save_id);
        if (global.bot.enabled) {
            var _out_path = game_save_id + global.telemetry_filename;
            if (file_exists(_out_path)) {
                file_delete(_out_path);
            }
            scr_action_restart(_ctrl, "", global.bot.seed_base);
            global.bot.started = true;
        }
    }
}

/// @desc Execute one policy decision during PREP using only scr_actions.gml
function scr_bot_step_prep(_ctrl) {
    with (_ctrl) {
        if (is_rolling) {
            scr_action_finish_roll(id);
            return;
        }

        if (pending_hero != undefined) {
            // 1. Place immediately if slot available
            if (array_length(squad) < get_squad_cap()) {
                scr_action_place(id);
                return;
            }

            // 2. Feed into highest-rarity/highest-star same-role hero on board
            var _best_same = -1;
            var _best_score = -1;
            for (var i = 0; i < array_length(squad); i++) {
                var _sh = squad[i];
                if (_sh.role == pending_hero.role) {
                    var _sc = _sh.rarity * 100 + _sh.star * 10 + _sh.exp;
                    if (_sc > _best_score) {
                        _best_score = _sc;
                        _best_same = i;
                    }
                }
            }
            if (_best_same >= 0) {
                scr_action_feed_pending(id, _best_same);
                return;
            }

            // 3. Swap if pending hero has higher rarity than weakest on board (and wasn't just swapped out)
            if (!pending_from_swap && array_length(squad) > 0) {
                var _weak_idx = 0;
                var _weak_score = 999999;
                for (var j = 0; j < array_length(squad); j++) {
                    var _wh = squad[j];
                    var _wsc = _wh.rarity * 100 + _wh.star * 10;
                    if (_wsc < _weak_score) {
                        _weak_score = _wsc;
                        _weak_idx = j;
                    }
                }
                if (pending_hero.rarity > squad[_weak_idx].rarity) {
                    scr_action_swap(id, _weak_idx);
                    return;
                }
            }

            // 4. Otherwise sell pending hero (or feed to squad[0] if selling is blocked)
            var _sres = scr_action_sell_pending(id);
            if (!_sres.ok && array_length(squad) > 0) {
                scr_action_feed_pending(id, 0);
            }
            return;
        }

        // 5. Roll while rescue available or gold >= cost and below wave roll budget
        var _should_roll = is_rescue_roll_available()
            || (gold >= get_roll_cost() && rolls_this_wave < global.bot.max_rolls_wave);
        if (_should_roll) {
            var _rres = scr_action_roll(id);
            if (_rres.ok) return;
        }

        // 6. Begin Wave once actions are complete
        scr_action_begin_wave(id);
    }
}

/// @desc Pick a Boss Relic according to bot mode ("priority" or "random")
function scr_bot_step_relic(_ctrl) {
    with (_ctrl) {
        var _cnt = array_length(relic_choices);
        if (_cnt <= 0) return;

        var _pick = 0;
        if (global.bot.mode == "random") {
            _pick = irandom(_cnt - 1);
        } else {
            var _prio = ["extra_seat", "endless_seat", "war_banner", "mana_crystal", "vampiric_seal", "loaded_die", "merchants_ledger", "battle_drill", "golden_tribute"];
            var _best_rank = 999;
            for (var i = 0; i < _cnt; i++) {
                var _rid = relic_choices[i].id;
                for (var r = 0; r < array_length(_prio); r++) {
                    if (_prio[r] == _rid && r < _best_rank) {
                        _best_rank = r;
                        _pick = i;
                        break;
                    }
                }
            }
        }
        scr_action_pick_relic(id, _pick);
    }
}

/// @desc Advance automated bot loop (tests-only or multi-run simulation)
function scr_bot_step(_ctrl) {
    if (!variable_global_exists("bot")) return false;

    if (global.bot.run_tests_only) {
        scr_debug_run_tests(_ctrl);
        game_end();
        return true;
    }

    if (!global.bot.enabled) return false;

    if (!global.bot.started) {
        scr_action_restart(_ctrl, "", global.bot.seed_base);
        global.bot.started = true;
    }

    repeat (global.bot.bot_speed) {
        // Stuck detection across state/wave/units
        var _sig = "";
        with (_ctrl) {
            _sig = string(global.game_state) + ":" + string(wave) + ":" + string(rolls_this_wave) + ":" +
                string(array_length(squad)) + ":" + string(scr_count_alive_heroes()) + ":" + string(scr_count_alive_enemies());
        }
        if (_sig == global.bot.last_sig) {
            global.bot.stuck_ticks += 1;
            if (global.bot.stuck_ticks >= global.bot.max_stuck_ticks) {
                global.bot.completed_runs += 1;
                global.bot.stuck_ticks = 0;
                global.bot.last_sig = "";
                if (global.bot.completed_runs >= global.bot.target_runs) {
                    with (_ctrl) {
                        scr_telemetry_flush_run(telemetry, "stuck", wave, endless_mode, lives_left, gold, squad, team_mods.active_synergies);
                    }
                    show_debug_message("BOT_DONE runs=" + string(global.bot.completed_runs));
                    if (global.bot.cli_mode) game_end();
                    else global.bot.enabled = false;
                    return true;
                }
                scr_action_restart(_ctrl, "stuck", global.bot.seed_base + global.bot.completed_runs);
                continue;
            }
        } else {
            global.bot.last_sig = _sig;
            global.bot.stuck_ticks = 0;
        }

        switch (global.game_state) {
            case GAME_STATE.PREP:
                scr_bot_step_prep(_ctrl);
                break;

            case GAME_STATE.COMBAT:
                with (_ctrl) {
                    step_combat_tick();
                }
                break;

            case GAME_STATE.RELIC_CHOICE:
                scr_bot_step_relic(_ctrl);
                break;

            case GAME_STATE.VICTORY:
            case GAME_STATE.GAME_OVER:
                global.bot.completed_runs += 1;
                global.bot.stuck_ticks = 0;
                global.bot.last_sig = "";
                if (global.bot.completed_runs >= global.bot.target_runs) {
                    show_debug_message("BOT_DONE runs=" + string(global.bot.completed_runs) + " file=" + game_save_id + global.telemetry_filename);
                    if (global.bot.cli_mode) {
                        game_end();
                    } else {
                        global.bot.enabled = false;
                    }
                    return true;
                }
                scr_action_restart(_ctrl, "", global.bot.seed_base + global.bot.completed_runs);
                break;
        }
    }

    return true;
}
