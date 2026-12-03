/// @desc Deterministic bot-local PRNG (keeps gameplay RNG stream isolated in paired A/B tests)
function scr_bot_rng_reset(_seed) {
    var _s = abs(floor(_seed * 16807 + 12345)) mod 2147483647;
    if (_s <= 0) _s = 123456789;
    global.bot.rng_state = _s;
}

function scr_bot_irandom(_max_inclusive) {
    if (_max_inclusive <= 0) return 0;
    global.bot.rng_state = (global.bot.rng_state * 48271) mod 2147483647;
    return global.bot.rng_state mod (_max_inclusive + 1);
}

/// @desc Initialize bot configuration and parse CLI automation flags
function scr_bot_init_from_cli(_ctrl) {
    global.bot = {
        enabled: false,
        cli_mode: false,
        run_tests_only: false,
        dump_waves_only: false,
        dump_upgrades_only: false,
        mode: "priority",
        target_runs: 200,
        completed_runs: 0,
        seed_base: 1000,
        max_rolls_wave: 4,
        bot_speed: 30,
        stuck_ticks: 0,
        max_stuck_ticks: 3600,
        max_wave_ticks: 18000,
        last_sig: "",
        started: false,
        rng_state: 123456789
    };

    var _pc = parameter_count();
    for (var i = 1; i < _pc; i++) {
        var _arg = parameter_string(i);
        if (_arg == "--run-tests") {
            global.bot.cli_mode = true;
            global.bot.run_tests_only = true;
        } else if (_arg == "--dump-waves") {
            global.bot.cli_mode = true;
            global.bot.dump_waves_only = true;
        } else if (_arg == "--dump-upgrades") {
            global.bot.cli_mode = true;
            global.bot.dump_upgrades_only = true;
        } else if (string_pos("--bot-runs=", _arg) == 1) {
            global.bot.cli_mode = true;
            global.bot.enabled = true;
            global.bot.target_runs = max(1, real(string_delete(_arg, 1, 11)));
        } else if (string_pos("--bot-mode=", _arg) == 1) {
            global.bot.mode = string_delete(_arg, 1, 11);
        } else if (string_pos("--bot-seed-base=", _arg) == 1) {
            global.bot.seed_base = floor(real(string_delete(_arg, 1, 16)));
        } else if (string_pos("--bot-max-rolls=", _arg) == 1) {
            var _mr_str = string_lower(string_delete(_arg, 1, 16));
            if (_mr_str == "all" || _mr_str == "spend-all" || _mr_str == "0") {
                global.bot.max_rolls_wave = 999;
            } else {
                global.bot.max_rolls_wave = clamp(floor(real(_mr_str)), 1, 99);
            }
        } else if (string_pos("--bot-speed=", _arg) == 1) {
            global.bot.bot_speed = clamp(floor(real(string_delete(_arg, 1, 12))), 1, 300);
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
            scr_bot_rng_reset(global.bot.seed_base);
            scr_action_restart(_ctrl, "", global.bot.seed_base);
            global.bot.started = true;
        }
    }
}

/// @desc Execute one chaos-policy decision during PREP (random place/feed/swap/sell/roll)
function scr_bot_step_prep_chaos(_ctrl) {
    with (_ctrl) {
        if (is_rolling) {
            scr_action_finish_roll(id);
            return;
        }

        if (pending_hero != undefined) {
            var _opts = [];
            var _sq_len = array_length(squad);
            var _non_max = [];
            for (var nm = 0; nm < _sq_len; nm++) {
                if (squad[nm].lv < global.cfg.level_max) array_push(_non_max, nm);
            }
            if (_sq_len < get_squad_cap()) array_push(_opts, "place");
            if (array_length(_non_max) > 0) array_push(_opts, "feed");
            if (!pending_from_swap && _sq_len > 0) array_push(_opts, "swap");
            if (can_sell_pending_hero()) array_push(_opts, "sell");

            if (array_length(_opts) > 0) {
                var _pick_act = _opts[scr_bot_irandom(array_length(_opts) - 1)];
                if (_pick_act == "place") {
                    scr_action_place(id);
                    return;
                } else if (_pick_act == "feed") {
                    scr_action_feed_pending(id, _non_max[scr_bot_irandom(array_length(_non_max) - 1)]);
                    return;
                } else if (_pick_act == "swap") {
                    scr_action_swap(id, scr_bot_irandom(_sq_len - 1));
                    return;
                } else if (_pick_act == "sell") {
                    var _sr = scr_action_sell_pending(id);
                    if (_sr.ok) return;
                }
            }
            // Fallback if chosen action couldn't execute
            if (_sq_len < get_squad_cap()) {
                scr_action_place(id);
            } else if (array_length(_non_max) > 0) {
                scr_action_feed_pending(id, _non_max[0]);
            } else if (_sq_len > 0) {
                scr_action_swap(id, 0);
            }
            return;
        }

        // Must roll if squad is empty or rescue roll needed
        if (array_length(squad) == 0 || is_rescue_roll_available()) {
            var _r0 = scr_action_roll(id);
            if (_r0.ok) return;
        }

        // Otherwise randomly decide whether to roll again (50%) or begin wave
        if (gold >= get_roll_cost() && rolls_this_wave < global.bot.max_rolls_wave) {
            if (scr_bot_irandom(1) == 0) {
                var _r1 = scr_action_roll(id);
                if (_r1.ok) return;
            }
        }

        scr_action_begin_wave(id);
    }
}

/// @desc Execute one policy decision during PREP using only scr_actions.gml
function scr_bot_step_prep(_ctrl) {
    if (global.bot.mode == "chaos") {
        scr_bot_step_prep_chaos(_ctrl);
        return;
    }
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

            // 2. Feed into highest-rarity/highest-level non-max same-role hero on board
            var _best_same = -1;
            var _best_score = -1;
            for (var i = 0; i < array_length(squad); i++) {
                var _sh = squad[i];
                if (_sh.role == pending_hero.role && _sh.lv < global.cfg.level_max) {
                    var _sc = _sh.rarity * 100 + _sh.lv * 10 + _sh.exp;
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
                    var _wsc = _wh.rarity * 100 + _wh.lv * 10;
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

            // 4. Otherwise sell pending hero (or feed to first non-max hero if selling is blocked)
            var _sres = scr_action_sell_pending(id);
            if (!_sres.ok && array_length(squad) > 0) {
                for (var f = 0; f < array_length(squad); f++) {
                    if (squad[f].lv < global.cfg.level_max) {
                        scr_action_feed_pending(id, f);
                        return;
                    }
                }
                scr_action_swap(id, 0);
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

/// @desc Pick an Awakening upgrade according to bot mode ("priority" vs "random"/"chaos")
function scr_bot_step_upgrade(_ctrl) {
    with (_ctrl) {
        var _cnt = array_length(upgrade_choices);
        if (_cnt <= 0) {
            scr_flow_set_state(GAME_STATE.PREP);
            return;
        }
        var _pick = 0;
        if (global.bot.mode == "random" || global.bot.mode == "chaos") {
            _pick = scr_bot_irandom(_cnt - 1);
        } else {
            // Priority: Ascend > Role-specific > Generic ATK > SPD > HP > Mana > Vamp > DEF
            var _best_score = -999;
            for (var i = 0; i < _cnt; i++) {
                var _u = upgrade_choices[i];
                var _sc = 10;
                if (string_pos("ascend_", _u.special) == 1) _sc = 100;
                else if (_u.role != "generic") _sc = 80;
                else if (string_pos("_atk", _u.id) > 0) _sc = 60;
                else if (string_pos("_spd", _u.id) > 0) _sc = 55;
                else if (string_pos("_hp", _u.id) > 0) _sc = 50;
                else if (string_pos("_mana", _u.id) > 0) _sc = 45;
                else if (string_pos("_vamp", _u.id) > 0) _sc = 40;
                else if (string_pos("_def", _u.id) > 0) _sc = 35;
                if (_sc > _best_score) {
                    _best_score = _sc;
                    _pick = i;
                }
            }
        }
        scr_action_pick_upgrade(id, _pick);
    }
}

/// @desc Pick a Boss Relic according to bot mode ("priority" or "random")
function scr_bot_step_relic(_ctrl) {
    with (_ctrl) {
        var _cnt = array_length(relic_choices);
        if (_cnt <= 0) return;

        var _pick = 0;
        if (global.bot.mode == "random" || global.bot.mode == "chaos") {
            _pick = scr_bot_irandom(_cnt - 1);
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

    if (global.bot.dump_waves_only) {
        scr_debug_dump_waves(_ctrl);
        game_end();
        return true;
    }

    if (global.bot.dump_upgrades_only) {
        scr_debug_dump_upgrades(_ctrl);
        game_end();
        return true;
    }

    if (!global.bot.enabled) return false;

    if (!global.bot.started) {
        scr_bot_rng_reset(global.bot.seed_base);
        scr_action_restart(_ctrl, "", global.bot.seed_base);
        global.bot.started = true;
    }

    repeat (global.bot.bot_speed) {
        // Stuck detection across state/wave/units AND single-wave combat timeout (summoner stalemates)
        var _sig = "";
        var _wave_timeout = false;
        with (_ctrl) {
            _sig = string(global.game_state) + ":" + string(wave) + ":" + string(rolls_this_wave) + ":" +
                string(array_length(squad)) + ":" + string(scr_count_alive_heroes()) + ":" + string(scr_count_alive_enemies());
            if (global.game_state == GAME_STATE.COMBAT && (combat_ticks - telemetry.wave_start_tick) >= global.bot.max_wave_ticks) {
                _wave_timeout = true;
            }
        }
        if (_sig == global.bot.last_sig || _wave_timeout) {
            global.bot.stuck_ticks = _wave_timeout ? global.bot.max_stuck_ticks : (global.bot.stuck_ticks + 1);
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
                var _next_seed = global.bot.seed_base + global.bot.completed_runs;
                scr_bot_rng_reset(_next_seed);
                scr_action_restart(_ctrl, "stuck", _next_seed);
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

            case GAME_STATE.UPGRADE_CHOICE:
                scr_bot_step_upgrade(_ctrl);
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
                var _next_seed2 = global.bot.seed_base + global.bot.completed_runs;
                scr_bot_rng_reset(_next_seed2);
                scr_action_restart(_ctrl, "", _next_seed2);
                break;
        }
    }

    return true;
}
