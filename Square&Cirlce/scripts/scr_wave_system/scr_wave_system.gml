/// @desc Return true if _wave is a Judgment/Boss wave (every 5th wave)
function scr_wave_is_boss(_wave) {
    return (_wave >= 5 && (_wave mod 5 == 0));
}

/// @desc Build ordered spawn queue for a given wave number
function scr_wave_build_queue(_wave) {
    var _hp_mult = 1 + (_wave - 1) * 0.18;
    var _atk_mult = 1 + (_wave - 1) * 0.12;
    var _delay = max(20, 55 - _wave * 2);

    var _orcs = max(3, 2 + floor(_wave * 0.8));
    var _snakes = (_wave >= 2) ? (1 + floor(_wave * 0.7)) : 0;
    var _summoners = (_wave >= 3) ? (1 + floor((_wave - 3) / 3)) : 0;

    var _queue = [];
    var _max_count = max(_orcs, _snakes, _summoners);

    // Interleave enemy types cleanly
    for (var i = 0; i < _max_count; i++) {
        if (i < _orcs) {
            array_push(_queue, {
                obj: obj_e_orc_sworld,
                is_boss: false,
                hp_mult: _hp_mult,
                atk_mult: _atk_mult,
                delay: _delay
            });
        }
        if (i < _snakes) {
            array_push(_queue, {
                obj: obj_e_dark_snake,
                is_boss: false,
                hp_mult: _hp_mult,
                atk_mult: _atk_mult,
                delay: max(18, _delay - 10)
            });
        }
        if (i < _summoners) {
            array_push(_queue, {
                obj: obj_e_dark_sm,
                is_boss: false,
                hp_mult: _hp_mult,
                atk_mult: _atk_mult,
                delay: _delay + 12
            });
        }
    }

    if (scr_wave_is_boss(_wave)) {
        var _boss_obj = ((_wave mod 10) == 0) ? obj_e_dark_sm : obj_e_orc_sworld;
        array_push(_queue, {
            obj: _boss_obj,
            is_boss: true,
            hp_mult: _hp_mult * 3.5,
            atk_mult: _atk_mult * 1.5,
            delay: 60
        });
    }

    return _queue;
}

/// @desc Build short ASCII preview text for upcoming wave enemies
function scr_wave_get_preview_text(_wave) {
    var _q = scr_wave_build_queue(_wave);
    var _orc = 0;
    var _snake = 0;
    var _sm = 0;
    var _has_boss = false;

    for (var i = 0; i < array_length(_q); i++) {
        var _e = _q[i];
        if (_e.is_boss) {
            _has_boss = true;
        } else if (_e.obj == obj_e_orc_sworld) {
            _orc++;
        } else if (_e.obj == obj_e_dark_snake) {
            _snake++;
        } else if (_e.obj == obj_e_dark_sm) {
            _sm++;
        }
    }

    var _parts = [];
    if (_has_boss) array_push(_parts, "Boss");
    if (_orc > 0) array_push(_parts, string(_orc) + (_orc == 1 ? " Orc" : " Orcs"));
    if (_snake > 0) array_push(_parts, string(_snake) + (_snake == 1 ? " Snake" : " Snakes"));
    if (_sm > 0) array_push(_parts, string(_sm) + (_sm == 1 ? " Summoner" : " Summoners"));

    var _out = "";
    for (var j = 0; j < array_length(_parts); j++) {
        if (j > 0) _out += ", ";
        _out += _parts[j];
    }
    return _out;
}

/// @desc Spawn and scale one wave enemy at the right edge
function scr_wave_spawn_enemy(_entry, _min_y, _max_y) {
    var _inst = instance_create_layer(1290, irandom_range(_min_y, _max_y), "Instances", _entry.obj);

    with (_inst) {
        if (object_index == obj_e_orc_sworld) {
            max_hp = round(110 * _entry.hp_mult);
            atk_damage = max(1, round(24 * _entry.atk_mult));
            atk_speed = 110;
        } else if (object_index == obj_e_dark_sm) {
            max_hp = round(180 * _entry.hp_mult);
            atk_damage = max(1, round(18 * _entry.atk_mult));
            atk_speed = 240;
        } else if (object_index == obj_e_dark_snake) {
            max_hp = round(35 * _entry.hp_mult);
            atk_damage = max(1, round(10 * _entry.atk_mult));
            atk_speed = 90;
        } else {
            max_hp = max(1, round(max_hp * _entry.hp_mult));
            atk_damage = max(1, round(atk_damage * _entry.atk_mult));
        }

        hp = max_hp;

        if (_entry.is_boss) {
            is_boss = true;
            base_xscale = 1.6;
            image_xscale = -1.6;
            image_yscale = 1.6;
            base_tint = make_color_rgb(255, 90, 90);
            image_blend = base_tint;
        }
    }

    return _inst;
}

/// @desc Count living deployed heroes (excluding player tower)
function scr_count_alive_heroes() {
    var _cnt = 0;
    with (obj_player_unit) {
        if (object_index != obj_tower_player && state != UNIT_STATE.DIE && hp > 0) {
            _cnt++;
        }
    }
    return _cnt;
}

/// @desc Count living wave enemies (excluding enemy tower)
function scr_count_alive_enemies() {
    var _cnt = 0;
    with (obj_enemy_unit) {
        if (object_index != obj_tower_enemy && state != UNIT_STATE.DIE && hp > 0) {
            _cnt++;
        }
    }
    return _cnt;
}
