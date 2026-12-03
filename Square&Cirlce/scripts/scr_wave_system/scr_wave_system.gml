/// @desc Return true if _wave is a Judgment/Boss wave (every 5th wave)
function scr_wave_is_boss(_wave) {
    return (_wave >= 5 && (_wave mod 5 == 0));
}

/// @desc Apply scaled data-driven enemy stats, shape style, and boss modifiers onto an enemy instance
function scr_wave_apply_enemy_stats(_inst, _enemy_key, _hp_mult, _atk_mult, _is_boss = false) {
    if (!instance_exists(_inst)) return;

    var _ed = variable_struct_exists(global.enemy_db, _enemy_key) ? global.enemy_db[$ _enemy_key] : global.enemy_db.orc;

    with (_inst) {
        enemy_key = _enemy_key;
        use_shape_render = _ed.use_shape_render;
        shape_style = _ed.shape_style;
        proj_type = _ed.proj_type;
        boss_ability = _ed.boss_ability;

        wave_hp_mult = _hp_mult;
        wave_atk_mult = _atk_mult;

        max_hp = max(1, round(_ed.max_hp * _hp_mult));
        hp = max_hp;
        atk_damage = max(1, round(_ed.atk_damage * _atk_mult));
        defense = _ed.defense;
        atk_range = _ed.atk_range;
        atk_speed = _ed.atk_speed;
        move_speed = _ed.move_speed;
        dodge = _ed.dodge;
        unit_radius = _ed.unit_radius;
        base_xscale = _ed.base_xscale;
        base_yscale = _ed.base_yscale;

        if (use_shape_render) {
            spr_idle = noone;
            spr_run = noone;
            spr_attack = noone;
            sprite_index = -1;
        }

        if (_is_boss) {
            is_boss = true;
            boss_attack_count = 0;
            telegraph_timer = 0;
            telegraph_max = variable_global_exists("cfg") ? global.cfg.boss_telegraph_ticks : 45;
            telegraph_radius = _ed.boss_telegraph_radius;

            if (!use_shape_render) {
                base_xscale *= 1.6;
                base_yscale *= 1.6;
                unit_radius = round(unit_radius * 1.5);
                base_tint = make_color_rgb(255, 90, 90);
                image_blend = base_tint;
            }
        }

        image_xscale = -base_xscale;
        image_yscale = base_yscale;
    }
}

/// @desc Build ordered spawn queue for a given wave number
function scr_wave_build_queue(_wave) {
    var _hp_mult = 1 + (_wave - 1) * 0.18;
    var _atk_mult = 1 + (_wave - 1) * 0.12;
    var _delay = max(20, 55 - _wave * 2);

    var _orcs = max(3, 2 + floor(_wave * 0.7));
    var _snakes = (_wave >= 2) ? (1 + floor(_wave * 0.6)) : 0;
    var _archers = (_wave >= 3) ? (1 + floor((_wave - 2) * 0.5)) : 0;
    var _brutes = (_wave >= 4) ? (1 + floor((_wave - 4) / 2)) : 0;
    var _summoners = (_wave >= 3) ? (1 + floor((_wave - 3) / 3)) : 0;

    var _queue = [];
    var _max_count = max(_orcs, _snakes, _archers, _brutes, _summoners);

    // Interleave frontline & backline enemy types cleanly
    for (var i = 0; i < _max_count; i++) {
        if (i < _brutes) {
            array_push(_queue, {
                enemy_key: "brute",
                obj: global.enemy_db.brute.obj,
                is_boss: false,
                hp_mult: _hp_mult,
                atk_mult: _atk_mult,
                delay: _delay + 8
            });
        }
        if (i < _orcs) {
            array_push(_queue, {
                enemy_key: "orc",
                obj: global.enemy_db.orc.obj,
                is_boss: false,
                hp_mult: _hp_mult,
                atk_mult: _atk_mult,
                delay: _delay
            });
        }
        if (i < _snakes) {
            array_push(_queue, {
                enemy_key: "snake",
                obj: global.enemy_db.snake.obj,
                is_boss: false,
                hp_mult: _hp_mult,
                atk_mult: _atk_mult,
                delay: max(18, _delay - 10)
            });
        }
        if (i < _archers) {
            array_push(_queue, {
                enemy_key: "archer",
                obj: global.enemy_db.archer.obj,
                is_boss: false,
                hp_mult: _hp_mult,
                atk_mult: _atk_mult,
                delay: _delay
            });
        }
        if (i < _summoners) {
            array_push(_queue, {
                enemy_key: "summoner",
                obj: global.enemy_db.summoner.obj,
                is_boss: false,
                hp_mult: _hp_mult,
                atk_mult: _atk_mult,
                delay: _delay + 12
            });
        }
    }

    if (scr_wave_is_boss(_wave)) {
        var _boss_key = ((_wave mod 10) == 0) ? "boss_dread" : "boss_warlord";
        array_push(_queue, {
            enemy_key: _boss_key,
            obj: global.enemy_db[$ _boss_key].obj,
            is_boss: true,
            hp_mult: _hp_mult * 1.4,
            atk_mult: _atk_mult * 1.15,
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
    var _archer = 0;
    var _brute = 0;
    var _sm = 0;
    var _boss_name = "";

    for (var i = 0; i < array_length(_q); i++) {
        var _e = _q[i];
        if (_e.is_boss) {
            _boss_name = (_e.enemy_key == "boss_dread") ? "Overlord Boss" : "Warlord Boss";
        } else if (_e.enemy_key == "orc") {
            _orc++;
        } else if (_e.enemy_key == "snake") {
            _snake++;
        } else if (_e.enemy_key == "archer") {
            _archer++;
        } else if (_e.enemy_key == "brute") {
            _brute++;
        } else if (_e.enemy_key == "summoner") {
            _sm++;
        }
    }

    var _parts = [];
    if (_boss_name != "") array_push(_parts, _boss_name);
    if (_brute > 0) array_push(_parts, string(_brute) + (_brute == 1 ? " Brute" : " Brutes"));
    if (_orc > 0) array_push(_parts, string(_orc) + (_orc == 1 ? " Orc" : " Orcs"));
    if (_snake > 0) array_push(_parts, string(_snake) + (_snake == 1 ? " Snake" : " Snakes"));
    if (_archer > 0) array_push(_parts, string(_archer) + (_archer == 1 ? " Archer" : " Archers"));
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
    scr_wave_apply_enemy_stats(_inst, _entry.enemy_key, _entry.hp_mult, _entry.atk_mult, _entry.is_boss);
    return _inst;
}

/// @desc Count living deployed heroes
function scr_count_alive_heroes() {
    var _cnt = 0;
    with (obj_player_unit) {
        if (state != UNIT_STATE.DIE && hp > 0) {
            _cnt++;
        }
    }
    return _cnt;
}

/// @desc Count living wave enemies
function scr_count_alive_enemies() {
    var _cnt = 0;
    with (obj_enemy_unit) {
        if (state != UNIT_STATE.DIE && hp > 0) {
            _cnt++;
        }
    }
    return _cnt;
}
