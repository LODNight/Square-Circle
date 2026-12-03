/// @desc Create a new run telemetry v2 tracker
function scr_telemetry_new_run(_seed = 0) {
    return {
        schema_version: 2,
        build: "alpha-s3",
        seed: _seed,
        run_id: string(date_current_datetime()) + "_" + string(scr_cosmetic_irandom_range(1000, 9999)),
        start_time_ms: current_time,
        prep_start_ms: current_time,
        gold_spent_roll: 0,
        wave_gold_in: 0,
        wave_gold_out: 0,
        wave_enemies_spawned: 0,
        wave_retry_count: 0,
        total_rolls: 0,
        rescue_rolls_used: 0,
        pity_triggers: 0,
        rarity_counts: [0, 0, 0, 0, 0, 0],
        role_counts: [0, 0, 0, 0, 0, 0],
        actions: {
            place: 0,
            feed: 0,
            sell: 0,
            swap: 0
        },
        relics_picked: [],
        awaken_offered: [],
        awaken_picked: [],
        wave_history: [],
        wave_start_tick: 0,
        logged: false
    };
}

/// @desc Record a player/bot action counter (place, feed, sell, swap)
function scr_telemetry_record_action(_tel, _action_name) {
    if (!is_struct(_tel) || !variable_struct_exists(_tel.actions, _action_name)) return;
    _tel.actions[$ _action_name] += 1;
}

/// @desc Record gold spent during current wave PREP
function scr_telemetry_record_gold_out(_tel, _amount, _is_roll = false) {
    if (!is_struct(_tel) || _amount <= 0) return;
    _tel.wave_gold_out += _amount;
    if (_is_roll) _tel.gold_spent_roll += _amount;
}

/// @desc Record gold gained during current wave (sell, wave reward, comeback, relic)
function scr_telemetry_record_gold_in(_tel, _amount) {
    if (!is_struct(_tel) || _amount <= 0) return;
    _tel.wave_gold_in += _amount;
}

/// @desc Mark the start of combat for a wave (records prep duration & expected enemy count)
function scr_telemetry_begin_wave(_tel, _combat_ticks, _enemies_spawned) {
    if (!is_struct(_tel)) return;
    _tel.wave_start_tick = _combat_ticks;
    _tel.wave_enemies_spawned = _enemies_spawned;
}

/// @desc Record a single dice roll outcome into run telemetry
function scr_telemetry_record_roll(_tel, _roll_res, _is_rescue = false) {
    if (!is_struct(_tel) || !is_struct(_roll_res)) return;

    _tel.total_rolls += 1;
    if (_is_rescue) _tel.rescue_rolls_used += 1;
    if (_roll_res.pity_triggered) _tel.pity_triggers += 1;

    if (_roll_res.rarity >= 0 && _roll_res.rarity < array_length(_tel.rarity_counts)) {
        _tel.rarity_counts[_roll_res.rarity] += 1;
    }
    if (_roll_res.role >= 0 && _roll_res.role < array_length(_tel.role_counts)) {
        _tel.role_counts[_roll_res.role] += 1;
    }
}

/// @desc Record a claimed Boss Relic ID
function scr_telemetry_record_relic(_tel, _relic_id) {
    if (!is_struct(_tel)) return;
    array_push(_tel.relics_picked, _relic_id);
}

/// @desc Record Awakening upgrade IDs offered in a modal
function scr_telemetry_record_awaken_offered(_tel, _ids) {
    if (!is_struct(_tel) || !is_array(_ids)) return;
    for (var i = 0; i < array_length(_ids); i++) {
        array_push(_tel.awaken_offered, _ids[i]);
    }
}

/// @desc Record Awakening upgrade ID picked by player or bot
function scr_telemetry_record_awaken_picked(_tel, _upgrade_id) {
    if (!is_struct(_tel)) return;
    array_push(_tel.awaken_picked, _upgrade_id);
}

/// @desc Build a compact snapshot array of the current squad for telemetry v2
function scr_telemetry_snapshot_squad(_squad) {
    var _snap = [];
    if (is_array(_squad)) {
        for (var i = 0; i < array_length(_squad); i++) {
            var _h = _squad[i];
            array_push(_snap, {
                uid: _h.uid,
                role: _h.role,
                rarity: _h.rarity,
                lv: variable_struct_exists(_h, "lv") ? _h.lv : 1,
                picks: variable_struct_exists(_h, "picks") ? _h.picks : [],
                variant: variable_struct_exists(_h, "variant") ? _h.variant : ""
            });
        }
    }
    return _snap;
}

/// @desc Record the outcome of one completed or failed wave (Schema v2)
function scr_telemetry_record_wave(_tel, _wave, _result, _duration_ticks, _alive_heroes, _squad, _gold_after) {
    if (!is_struct(_tel)) return;

    var _sq_size = is_array(_squad) ? array_length(_squad) : 0;
    var _act = floor(max(0, _wave - 1) / 5);
    var _prep_sec = max(0, round((current_time - _tel.prep_start_ms) / 1000));
    var _combat_sec = round((_duration_ticks / 60.0) * 100) / 100;

    array_push(_tel.wave_history, {
        wave: _wave,
        act: _act,
        result: _result,
        retry: _tel.wave_retry_count,
        prep_sec: _prep_sec,
        combat_sec: _combat_sec,
        gold_in: _tel.wave_gold_in,
        gold_out: _tel.wave_gold_out,
        enemies_spawned: _tel.wave_enemies_spawned,
        heroes_dead: max(0, _sq_size - _alive_heroes),
        alive_heroes: _alive_heroes,
        squad_size: _sq_size,
        gold_after: _gold_after,
        squad: scr_telemetry_snapshot_squad(_squad)
    });

    if (_result == "retry") {
        _tel.wave_retry_count += 1;
    } else {
        _tel.wave_retry_count = 0;
    }
    _tel.wave_gold_in = 0;
    _tel.wave_gold_out = 0;
    _tel.wave_enemies_spawned = 0;
    _tel.prep_start_ms = current_time;
}

/// @desc Append completed run telemetry (Schema v2) as a JSON line to telemetry file
function scr_telemetry_flush_run(_tel, _outcome, _wave_reached, _endless, _lives_left, _gold_end, _squad, _active_synergies = undefined) {
    if (!is_struct(_tel) || _tel.logged) return;
    _tel.logged = true;

    var _squad_snap = scr_telemetry_snapshot_squad(_squad);
    var _hero_stats = [];
    if (is_array(_squad)) {
        for (var i = 0; i < array_length(_squad); i++) {
            var _h = _squad[i];
            var _cs = variable_struct_exists(_h, "combat_stats") ? _h.combat_stats : { dmg_dealt: 0, dmg_taken: 0, healing: 0, kills: 0, skill_casts: 0 };
            array_push(_hero_stats, {
                uid: _h.uid,
                role: _h.role,
                rarity: _h.rarity,
                variant: variable_struct_exists(_h, "variant") ? _h.variant : "",
                dmg_dealt: _cs.dmg_dealt,
                dmg_taken: _cs.dmg_taken,
                healing: _cs.healing,
                kills: _cs.kills,
                skill_casts: _cs.skill_casts
            });
        }
    }

    var _syn_ids = [];
    if (is_array(_active_synergies)) {
        for (var s = 0; s < array_length(_active_synergies); s++) {
            array_push(_syn_ids, _active_synergies[s].id);
        }
    }

    var _payload = {
        schema_version: _tel.schema_version,
        build: _tel.build,
        seed: _tel.seed,
        run_id: _tel.run_id,
        outcome: _outcome,
        wave_reached: _wave_reached,
        act_reached: floor(max(0, _wave_reached - 1) / 5),
        endless: _endless,
        lives_left: _lives_left,
        duration_sec: max(0, round((current_time - _tel.start_time_ms) / 1000)),
        gold_end: _gold_end,
        gold_spent_roll: _tel.gold_spent_roll,
        total_rolls: _tel.total_rolls,
        rescue_rolls_used: _tel.rescue_rolls_used,
        pity_triggers: _tel.pity_triggers,
        rarity_counts: _tel.rarity_counts,
        role_counts: _tel.role_counts,
        actions: _tel.actions,
        relics_picked: _tel.relics_picked,
        synergies_final: _syn_ids,
        awaken_offered: _tel.awaken_offered,
        awaken_picked: _tel.awaken_picked,
        squad: _squad_snap,
        hero_stats: _hero_stats,
        waves: _tel.wave_history
    };

    try {
        var _rel = (variable_global_exists("telemetry_filename") && global.telemetry_filename != "") ? global.telemetry_filename : "telemetry/runs.jsonl";
        var _base = game_save_id;
        var _dir = _base + "telemetry";
        if (!directory_exists(_dir)) {
            directory_create(_dir);
        }
        var _path = _base + _rel;
        var _fh = file_text_open_append(_path);
        if (_fh >= 0) {
            file_text_write_string(_fh, json_stringify(_payload));
            file_text_writeln(_fh);
            file_text_close(_fh);
        }
    } catch (_e) {
        // Telemetry write failure must never interrupt gameplay
    }
}
