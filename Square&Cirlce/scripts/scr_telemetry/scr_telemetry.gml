/// @desc Create a new run telemetry tracker
function scr_telemetry_new_run() {
    return {
        run_id: string(date_current_datetime()) + "_" + string(irandom_range(1000, 9999)),
        start_time_ms: current_time,
        total_rolls: 0,
        rescue_rolls_used: 0,
        pity_triggers: 0,
        rarity_counts: [0, 0, 0, 0, 0, 0],
        role_counts: [0, 0, 0, 0, 0, 0],
        relics_picked: [],
        wave_history: [],
        wave_start_tick: 0,
        logged: false
    };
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

/// @desc Record the outcome of one completed or failed wave
function scr_telemetry_record_wave(_tel, _wave, _result, _duration_ticks, _alive_heroes, _squad_size, _gold_after) {
    if (!is_struct(_tel)) return;

    array_push(_tel.wave_history, {
        wave: _wave,
        result: _result,
        duration_ticks: _duration_ticks,
        alive_heroes: _alive_heroes,
        squad_size: _squad_size,
        gold_after: _gold_after
    });
}

/// @desc Append completed run telemetry as a JSON line to telemetry/runs.jsonl
function scr_telemetry_flush_run(_tel, _outcome, _wave_reached, _endless, _lives_left, _gold_end, _squad, _active_synergies = undefined) {
    if (!is_struct(_tel) || _tel.logged) return;
    _tel.logged = true;

    var _squad_snap = [];
    if (is_array(_squad)) {
        for (var i = 0; i < array_length(_squad); i++) {
            var _h = _squad[i];
            array_push(_squad_snap, {
                role: _h.role,
                rarity: _h.rarity,
                star: _h.star,
                variant: variable_struct_exists(_h, "variant") ? _h.variant : ""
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
        run_id: _tel.run_id,
        outcome: _outcome,
        wave_reached: _wave_reached,
        endless: _endless,
        lives_left: _lives_left,
        gold_end: _gold_end,
        duration_sec: max(0, round((current_time - _tel.start_time_ms) / 1000)),
        total_rolls: _tel.total_rolls,
        rescue_rolls_used: _tel.rescue_rolls_used,
        pity_triggers: _tel.pity_triggers,
        rarity_counts: _tel.rarity_counts,
        role_counts: _tel.role_counts,
        relics_picked: _tel.relics_picked,
        final_synergies: _syn_ids,
        squad: _squad_snap,
        waves: _tel.wave_history
    };

    try {
        var _dir = working_directory + "telemetry";
        if (!directory_exists(_dir)) {
            directory_create(_dir);
        }
        var _path = _dir + "/runs.jsonl";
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
