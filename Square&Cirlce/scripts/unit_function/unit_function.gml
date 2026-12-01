/// @description: Find best target based on unit role & side
function scr_unit_find_target() {
    is_healing_target = false;

    // Support: prioritize injured ally hero with lowest HP ratio
    if (is_hero && role == HERO_ROLE.SUPPORT) {
        var _best_ally = noone;
        var _best_ratio = 1.0;
        with (obj_player_unit) {
            if (object_index != obj_tower_player && state != UNIT_STATE.DIE && hp > 0 && hp < max_hp) {
                var _r = hp / max_hp;
                if (_r < _best_ratio) {
                    _best_ratio = _r;
                    _best_ally = id;
                }
            }
        }
        if (instance_exists(_best_ally)) {
            is_healing_target = true;
            return _best_ally;
        }
    }

    // Assassin: prioritize farthest enemy backline unit (highest X)
    if (is_hero && role == HERO_ROLE.ASSASSIN) {
        var _best_back = noone;
        var _max_x = -99999;
        with (obj_enemy_unit) {
            if (object_index != obj_tower_enemy && state != UNIT_STATE.DIE && hp > 0) {
                if (x > _max_x) {
                    _max_x = x;
                    _best_back = id;
                }
            }
        }
        if (instance_exists(_best_back)) {
            return _best_back;
        }
    }

    // Standard nearest living opponent
    var _best = noone;
    var _best_dist = 999999;
    var _my_x = x;
    var _my_y = y;
    var _is_player = (side == 1);

    with (target_type) {
        if (state != UNIT_STATE.DIE && hp > 0) {
            if (_is_player && object_index == obj_tower_enemy) continue;
            var _d = point_distance(_my_x, _my_y, x, y);
            if (_d < _best_dist) {
                _best_dist = _d;
                _best = id;
            }
        }
    }

    return _best;
}

/// @description: UNIT CONTROL STATES
function scr_unit_control_states() {
    depth = -y;

    // 1. Death check & tint recovery
    if (hp <= 0) state = UNIT_STATE.DIE;
    if (image_blend != base_tint) {
        image_blend = merge_color(image_blend, base_tint, 0.15);
    }

    // 2. Early exit when dying
    if (state == UNIT_STATE.DIE) {
        scr_unit_state_die();
        exit;
    }

    // 3. Hold position during PREP / GAME_OVER
    if (variable_global_exists("game_state") && global.game_state != GAME_STATE.COMBAT) {
        state = UNIT_STATE.IDLE;
        if (sprite_index != spr_idle) {
            sprite_index = spr_idle;
            image_speed = 1;
        }
        image_xscale = side * base_xscale;
        exit;
    }

    if (state == UNIT_STATE.IDLE) {
        state = UNIT_STATE.MOVE;
    }

    // 4. Target acquisition & validation
    var _need_retarget = false;
    if (!instance_exists(target) || target.hp <= 0 || target.state == UNIT_STATE.DIE) {
        _need_retarget = true;
    } else if (is_healing_target && target.hp >= target.max_hp) {
        _need_retarget = true;
    } else if (state == UNIT_STATE.MOVE) {
        target_recheck_timer--;
        if (target_recheck_timer <= 0) {
            _need_retarget = true;
            target_recheck_timer = 10;
        }
    }

    if (_need_retarget) {
        target = scr_unit_find_target();
        if (state == UNIT_STATE.ATTACK && !instance_exists(target)) {
            state = UNIT_STATE.MOVE;
        }
    }

    // 5. Distance check -> MOVE or ATTACK
    if (instance_exists(target)) {
        var _dist = distance_to_object(target);

        if (_dist <= atk_range) {
            if (state != UNIT_STATE.ATTACK) {
                state = UNIT_STATE.ATTACK;

                var _frames = sprite_get_number(spr_attack);
                var _spr_fps = sprite_get_speed(spr_attack);
                var _spd_type = sprite_get_speed_type(spr_attack);

                var _v_dur = 30;
                if (_spr_fps > 0) {
                    if (_spd_type == spritespeed_framespersecond) {
                        _v_dur = (_frames / _spr_fps) * game_get_speed(gamespeed_fps);
                    } else {
                        _v_dur = _frames / _spr_fps;
                    }
                }
                if (_v_dur > atk_speed) _v_dur = atk_speed;

                attack_timer = _v_dur;
            }
        } else if (state == UNIT_STATE.ATTACK) {
            state = UNIT_STATE.MOVE;
        }
    }

    // 6. Execute state behavior
    if (state == UNIT_STATE.MOVE) scr_unit_state_move();
    else if (state == UNIT_STATE.ATTACK) scr_unit_state_attack();
}

/// @description: UNIT MOVE
function scr_unit_state_move() {
    var _vx = 0, _vy = 0;

    if (instance_exists(target)) {
        var _dir = point_direction(x, y, target.x, target.y);
        _vx = lengthdir_x(move_speed, _dir);
        _vy = lengthdir_y(move_speed, _dir);
    } else {
        _vx = move_speed * side;
    }

    // Separation force among allies
    var _sep_x = 0, _sep_y = 0;
    with (obj_unit_parent) {
        if (id != other.id && side == other.side && state != UNIT_STATE.DIE) {
            var _dist = point_distance(x, y, other.x, other.y);
            if (_dist < 40 && _dist > 0) {
                var _pdir = point_direction(x, y, other.x, other.y);
                _sep_x -= lengthdir_x(0.5, _pdir);
                _sep_y -= lengthdir_y(0.5, _pdir);
            }
        }
    }

    var _sep_limit = max(1.5, move_speed);
    var _sep_len = point_distance(0, 0, _sep_x, _sep_y);
    if (_sep_len > _sep_limit) {
        _sep_x = (_sep_x / _sep_len) * _sep_limit;
        _sep_y = (_sep_y / _sep_len) * _sep_limit;
    }

    x = clamp(x + _vx + _sep_x, 48, 1318);
    y = clamp(y + _vy + _sep_y, 175, 545);

    image_xscale = ((_vx != 0) ? sign(_vx) : side) * base_xscale;
    if (sprite_index != spr_idle) {
        sprite_index = spr_idle;
        image_speed = 1;
    }
}

/// @description: UNIT ATTACK
function scr_unit_state_attack() {
    if (!instance_exists(target) || target.hp <= 0 || target.state == UNIT_STATE.DIE) {
        state = UNIT_STATE.MOVE;
        return;
    }

    image_xscale = ((target.x >= x) ? 1 : -1) * base_xscale;

    if (attack_timer > 0) {
        attack_timer--;

        var _frames = sprite_get_number(spr_attack);
        var _spr_fps = sprite_get_speed(spr_attack);
        var _spd_type = sprite_get_speed_type(spr_attack);

        var _v_dur = 30;
        if (_spr_fps > 0) {
            if (_spd_type == spritespeed_framespersecond) {
                _v_dur = (_frames / _spr_fps) * game_get_speed(gamespeed_fps);
            } else {
                _v_dur = _frames / _spr_fps;
            }
        }

        if (_v_dur > atk_speed) _v_dur = atk_speed;

        if (attack_timer < _v_dur) {
            if (sprite_index != spr_attack) {
                sprite_index = spr_attack;
                image_speed = 0;
            }
            image_index = ((_v_dur - attack_timer) / _v_dur) * (_frames - 1);
        } else {
            if (sprite_index != spr_idle) {
                sprite_index = spr_idle;
                image_speed = 1;
            }
        }
    } else {
        if (is_healing_target) {
            scr_heal_target(id, target, atk_damage * heal_ratio);
            if (target.hp >= target.max_hp) {
                target = noone;
            }
        } else {
            scr_deal_damage(id, target);
        }

        attack_timer = atk_speed;

        // Dark Summoner spawns 2 dark snakes on attack
        if (object_index == obj_e_dark_sm) {
            for (var i = 0; i < 2; i++) {
                var _dist = random(32);
                var _dir = random(360);
                var _spawn_x = clamp(x + lengthdir_x(_dist, _dir), 120, 1300);
                var _spawn_y = clamp(y + lengthdir_y(_dist, _dir), 180, 540);
                var _snk = instance_create_depth(_spawn_x, _spawn_y, depth, obj_e_dark_snake);
                _snk.base_xscale = 0.4;
            }
        }

        if (instance_exists(target) && target.hp <= 0) {
            target = noone;
        }
    }
}

function scr_unit_state_die() {
    image_alpha -= 0.05;
    move_speed = 0;
    if (image_alpha <= 0) {
        instance_destroy();
    }
}
