/// @description: Find best target based on taunt, unit role & side
function scr_unit_find_target() {
    is_healing_target = false;

    // Taunt override (e.g., Tank Iron Bastion)
    if (taunt_timer > 0 && instance_exists(taunt_target) && taunt_target.hp > 0 && taunt_target.state != UNIT_STATE.DIE) {
        return taunt_target;
    }

    // Support: prioritize injured ally hero with lowest HP ratio
    if (is_hero && role == HERO_ROLE.SUPPORT) {
        var _best_ally = noone;
        var _best_ratio = 1.0;
        with (obj_player_unit) {
            if (state != UNIT_STATE.DIE && hp > 0 && hp < max_hp) {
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

    // Assassin: hunt enemy backline already inside arena (x <= assassin_target_max_x), prioritizing Summoners & Archers
    if (is_hero && role == HERO_ROLE.ASSASSIN) {
        var _asn_max_x = variable_global_exists("cfg") ? global.cfg.assassin_target_max_x : 1260;
        var _best_back = noone;
        var _best_is_ranged = false;
        var _max_x = -99999;
        with (obj_enemy_unit) {
            if (state != UNIT_STATE.DIE && hp > 0 && x <= _asn_max_x) {
                var _is_ranged = (object_index == obj_e_dark_sm || enemy_key == "archer");
                if (_is_ranged && !_best_is_ranged) {
                    _best_is_ranged = true;
                    _max_x = x;
                    _best_back = id;
                } else if (_is_ranged == _best_is_ranged && x > _max_x) {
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

    with (target_type) {
        if (state != UNIT_STATE.DIE && hp > 0) {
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

    // 3. Hold position during PREP / RELIC_CHOICE / VICTORY / GAME_OVER
    if (variable_global_exists("game_state") && global.game_state != GAME_STATE.COMBAT) {
        state = UNIT_STATE.IDLE;
        if (!use_shape_render && sprite_exists(spr_idle) && sprite_index != spr_idle) {
            sprite_index = spr_idle;
        }
        image_speed = 1;
        image_xscale = side * base_xscale;
        image_yscale = base_yscale;
        exit;
    }

    // 4. Tick status effects (Taunt, Slow, Haste, Burn DoT)
    if (taunt_timer > 0) {
        taunt_timer--;
        if (taunt_timer <= 0 || !instance_exists(taunt_target) || taunt_target.hp <= 0 || taunt_target.state == UNIT_STATE.DIE) {
            taunt_target = noone;
            taunt_timer = 0;
            target = noone;
        }
    }
    if (slow_timer > 0) slow_timer--;
    if (haste_timer > 0) haste_timer--;
    if (mark_timer > 0) mark_timer--;
    if (taunt_buff_timer > 0) taunt_buff_timer--;
    if (twin_cleave_timer > 0) {
        twin_cleave_timer--;
        if (twin_cleave_timer == 0 && hp > 0 && state != UNIT_STATE.DIE) {
            var _tcx = x;
            var _tcy = y;
            var _tcrad = twin_cleave_rad;
            var _tcmult = twin_cleave_mult;
            scr_spawn_vfx(_tcx, _tcy - 20, "slash", global.ui.wax, _tcrad, 1, 14);
            with (target_type) {
                if (state != UNIT_STATE.DIE && hp > 0 && point_distance(x, y, _tcx, _tcy) <= _tcrad) {
                    scr_deal_damage(other.id, id, _tcmult, false);
                }
            }
        }
    }
    if (burn_timer > 0) {
        burn_timer--;
        burn_tick--;
        if (burn_tick <= 0) {
            burn_tick = variable_global_exists("cfg") ? global.cfg.burn_tick_interval : 30;
            var _bd = max(1, burn_dmg);
            if (shield > 0) {
                var _ba = min(shield, _bd);
                shield -= _ba;
                _bd -= _ba;
            }
            hp = max(0, hp - _bd);
            scr_spawn_damage_text(x, y, max(1, burn_dmg), "-", make_color_rgb(235, 118, 52));
            if (hp <= 0) {
                state = UNIT_STATE.DIE;
                scr_unit_state_die();
                exit;
            }
        }
    }

    // 4B. Boss Telegraphed Ability Windup & Release
    if (is_boss && boss_ability != "" && telegraph_timer > 0) {
        telegraph_timer--;
        if (telegraph_timer <= 0) {
            var _bx = x;
            var _by = y;
            var _ed = (variable_global_exists("enemy_db") && variable_struct_exists(global.enemy_db, enemy_key)) ? global.enemy_db[$ enemy_key] : undefined;
            var _boss_mult = is_struct(_ed) ? _ed.boss_dmg_mult : ((boss_ability == "dread_nova") ? 1.45 : 1.6);
            if (boss_ability == "warlord_slam") {
                scr_spawn_damage_text(_bx, _by - 28, 0, "", global.ui.wax_boss, scr_loc("combat_warlord_slam"));
                scr_spawn_vfx(_bx, _by - 16, "boss_slam", global.ui.wax_boss, telegraph_radius, 1, 20);
                with (obj_player_unit) {
                    if (state != UNIT_STATE.DIE && hp > 0 && point_distance(x, y, _bx, _by) <= other.telegraph_radius) {
                        scr_deal_damage(other.id, id, _boss_mult, false);
                    }
                }
            } else if (boss_ability == "dread_nova") {
                scr_spawn_damage_text(_bx, _by - 28, 0, "", make_color_rgb(168, 68, 184), scr_loc("combat_dread_nova"));
                scr_spawn_vfx(_bx, _by - 16, "boss_slam", make_color_rgb(168, 68, 184), telegraph_radius, 1, 20);
                with (obj_player_unit) {
                    if (state != UNIT_STATE.DIE && hp > 0 && point_distance(x, y, _bx, _by) <= other.telegraph_radius) {
                        scr_deal_damage(other.id, id, _boss_mult, false);
                    }
                }
                var _bsum_cnt = is_struct(_ed) ? _ed.boss_summon_count : 2;
                var _ar_min_y = variable_global_exists("cfg") ? global.cfg.arena_min_y : 175;
                var _ar_max_y = variable_global_exists("cfg") ? global.cfg.arena_max_y : 545;
                for (var _si = 0; _si < _bsum_cnt; _si++) {
                    var _sx = clamp(_bx + irandom_range(-36, 36), 120, 1300);
                    var _sy = clamp(_by + irandom_range(-36, 36), _ar_min_y, _ar_max_y);
                    var _snk = instance_create_depth(_sx, _sy, depth, obj_e_dark_snake);
                    scr_wave_apply_enemy_stats(_snk, "snake", wave_hp_mult, wave_atk_mult, false);
                }
            }
            attack_timer = atk_speed;
        }
        exit;
    }

    if (state == UNIT_STATE.IDLE) {
        state = UNIT_STATE.MOVE;
    }

    var _sim_spd = variable_global_exists("sim_speed") ? global.sim_speed : 1;

    // 5. Target acquisition & validation (Support also rechecks for wounded allies while attacking enemies)
    var _need_retarget = false;
    if (!instance_exists(target) || target.hp <= 0 || target.state == UNIT_STATE.DIE) {
        _need_retarget = true;
    } else if (taunt_timer > 0 && instance_exists(taunt_target) && target != taunt_target) {
        _need_retarget = true;
    } else if (is_healing_target && target.hp >= target.max_hp) {
        _need_retarget = true;
    } else if (state == UNIT_STATE.MOVE || (is_hero && role == HERO_ROLE.SUPPORT && !is_healing_target)) {
        target_recheck_timer--;
        if (target_recheck_timer <= 0) {
            _need_retarget = true;
            target_recheck_timer = 10;
        }
    }

    if (_need_retarget) {
        var _prev_target = target;
        target = scr_unit_find_target();
        if (state == UNIT_STATE.ATTACK && (!instance_exists(target) || target != _prev_target)) {
            state = UNIT_STATE.MOVE;
        }
    }

    // 6. Unified center-minus-radius distance check -> MOVE or ATTACK
    if (instance_exists(target)) {
        var _dist = max(0, point_distance(x, y, target.x, target.y) - (unit_radius + target.unit_radius));

        if (_dist <= atk_range) {
            if (state != UNIT_STATE.ATTACK) {
                state = UNIT_STATE.ATTACK;

                var _v_dur = min(24, atk_speed);
                if (!use_shape_render && sprite_exists(spr_attack)) {
                    var _frames = sprite_get_number(spr_attack);
                    var _spr_fps = sprite_get_speed(spr_attack);
                    var _spd_type = sprite_get_speed_type(spr_attack);

                    _v_dur = 30;
                    if (_spr_fps > 0) {
                        if (_spd_type == spritespeed_framespersecond) {
                            _v_dur = (_frames / _spr_fps) * game_get_speed(gamespeed_fps);
                        } else {
                            _v_dur = _frames / _spr_fps;
                        }
                    }
                    if (_v_dur > atk_speed) _v_dur = atk_speed;
                }

                attack_timer = _v_dur;
            }
        } else if (state == UNIT_STATE.ATTACK) {
            state = UNIT_STATE.MOVE;
        }
    }

    // 7. Execute state behavior
    if (state == UNIT_STATE.MOVE) scr_unit_state_move(_sim_spd);
    else if (state == UNIT_STATE.ATTACK) scr_unit_state_attack(_sim_spd);
}

/// @description: UNIT MOVE
function scr_unit_state_move(_sim_spd = 1) {
    var _vx = 0, _vy = 0;
    var _slow_m = variable_global_exists("cfg") ? global.cfg.slow_move_mult : 0.6;
    var _eff_spd = (slow_timer > 0) ? (move_speed * _slow_m) : move_speed;

    if (instance_exists(target)) {
        var _dir = point_direction(x, y, target.x, target.y);
        _vx = lengthdir_x(_eff_spd, _dir);
        _vy = lengthdir_y(_eff_spd, _dir);
    } else {
        _vx = _eff_spd * side;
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

    var _sep_limit = max(1.5, _eff_spd);
    var _sep_len = point_distance(0, 0, _sep_x, _sep_y);
    if (_sep_len > _sep_limit) {
        _sep_x = (_sep_x / _sep_len) * _sep_limit;
        _sep_y = (_sep_y / _sep_len) * _sep_limit;
    }

    var _ar_min_x = variable_global_exists("cfg") ? global.cfg.arena_min_x : 48;
    var _ar_max_x = variable_global_exists("cfg") ? global.cfg.arena_max_x : 1318;
    var _ar_min_y = variable_global_exists("cfg") ? global.cfg.arena_min_y : 175;
    var _ar_max_y = variable_global_exists("cfg") ? global.cfg.arena_max_y : 545;
    x = clamp(x + _vx + _sep_x, _ar_min_x, _ar_max_x);
    y = clamp(y + _vy + _sep_y, _ar_min_y, _ar_max_y);

    image_xscale = ((_vx != 0) ? sign(_vx) : side) * base_xscale;
    image_yscale = base_yscale;

    if (!use_shape_render) {
        var _move_spr = sprite_exists(spr_run) ? spr_run : spr_idle;
        if (sprite_exists(_move_spr) && sprite_index != _move_spr) {
            sprite_index = _move_spr;
        }
        image_speed = _sim_spd;
    }
}

/// @description: UNIT ATTACK, PROJECTILES & SKILL TRIGGER
function scr_unit_state_attack(_sim_spd = 1) {
    if (!instance_exists(target) || target.hp <= 0 || target.state == UNIT_STATE.DIE) {
        state = UNIT_STATE.MOVE;
        return;
    }

    image_xscale = ((target.x >= x) ? 1 : -1) * base_xscale;
    image_yscale = base_yscale;

    if (attack_timer > 0) {
        var _cd_step = 1.0;
        var _haste_cd = variable_global_exists("cfg") ? global.cfg.haste_cd_mult : 1.3;
        var _slow_cd = variable_global_exists("cfg") ? global.cfg.slow_cd_mult : 0.7;
        if (haste_timer > 0) _cd_step *= _haste_cd;
        if (slow_timer > 0) _cd_step *= _slow_cd;
        attack_timer = max(0, attack_timer - _cd_step);

        if (!use_shape_render && sprite_exists(spr_attack)) {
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
                if (sprite_exists(spr_idle) && sprite_index != spr_idle) {
                    sprite_index = spr_idle;
                }
                image_speed = _sim_spd;
            }
        }
    } else {
        // Cast active skill at full Mana, otherwise basic attack/heal/projectile + Mana gain
        if (is_hero && skill_id != "" && mana >= max_mana) {
            mana = 0;
            scr_tactics_cast_skill(id);
        } else {
            if (is_healing_target) {
                scr_spawn_projectile(id, target, "heal", 0, false, 0, true, atk_damage * heal_ratio, global.ui.heal_green);
                if (target.hp >= target.max_hp) {
                    target = noone;
                }
            } else if (is_hero && role == HERO_ROLE.ARCHER) {
                scr_spawn_projectile(id, target, "arrow", 1.0, false, 0, false, 0, global.ui.ivory);
            } else if (is_hero && role == HERO_ROLE.MAGE) {
                scr_spawn_projectile(id, target, "orb", 1.0, true, 0, false, 0, make_color_rgb(168, 120, 224));
            } else if (is_hero && role == HERO_ROLE.SUPPORT) {
                scr_spawn_projectile(id, target, "orb", 1.0, false, 0, false, 0, global.ui.heal_green);
            } else if (!is_hero && proj_type != "") {
                var _ecol = (proj_type == "arrow") ? global.ui.wax : make_color_rgb(180, 72, 132);
                scr_spawn_projectile(id, target, proj_type, 1.0, false, 0, false, 0, _ecol);
            } else {
                scr_deal_damage(id, target);
            }

            if (is_hero && max_mana > 0) {
                var _mana_atk = variable_global_exists("cfg") ? global.cfg.mana_gain_attack : 22;
                mana = min(max_mana, mana + _mana_atk * mana_gain_mult);
            }
        }

        attack_timer = atk_speed;

        // Boss telegraphed ability every Nth attack
        if (is_boss && boss_ability != "") {
            var _every_n = variable_global_exists("cfg") ? global.cfg.boss_ability_every_n : 3;
            boss_attack_count += 1;
            if (boss_attack_count >= _every_n) {
                boss_attack_count = 0;
                telegraph_timer = telegraph_max;
            }
        }

        // Dark Summoner spawns wave-scaled dark snakes on attack
        if (object_index == obj_e_dark_sm) {
            var _sum_cnt = (variable_global_exists("enemy_db") && variable_struct_exists(global.enemy_db, enemy_key)) ? global.enemy_db[$ enemy_key].summon_count : 2;
            var _ar_min_y = variable_global_exists("cfg") ? global.cfg.arena_min_y : 175;
            var _ar_max_y = variable_global_exists("cfg") ? global.cfg.arena_max_y : 545;
            for (var i = 0; i < _sum_cnt; i++) {
                var _dist = random(32);
                var _dir = random(360);
                var _spawn_x = clamp(x + lengthdir_x(_dist, _dir), 120, 1300);
                var _spawn_y = clamp(y + lengthdir_y(_dist, _dir), _ar_min_y, _ar_max_y);
                var _snk = instance_create_depth(_spawn_x, _spawn_y, depth, obj_e_dark_snake);
                scr_wave_apply_enemy_stats(_snk, "snake", wave_hp_mult, wave_atk_mult, false);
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
