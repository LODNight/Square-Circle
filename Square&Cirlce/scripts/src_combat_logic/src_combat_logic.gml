/// @desc Spawn floating combat text with global instance cap
function scr_spawn_damage_text(_x, _y, _damage, _prefix, _col, _custom_text = "") {
    var _cap = variable_global_exists("cfg") ? global.cfg.max_damage_text : 60;
    if (instance_number(obj_damage_text) >= _cap) {
        var _old = instance_find(obj_damage_text, 0);
        if (instance_exists(_old)) {
            instance_destroy(_old);
        }
    }
    var _inst = instance_create_layer(_x, _y, "Instances", obj_damage_text);
    _inst.damage = _damage;
    _inst.prefix = _prefix;
    _inst.text_color = _col;
    _inst.custom_text = _custom_text;
    return _inst;
}

/// @desc Spawn an animated geometric VFX instance in world space (with instance cap)
function scr_spawn_vfx(_x, _y, _vfx_type, _col, _radius = 36, _facing = 1, _duration = 16) {
    var _cap = variable_global_exists("cfg") ? global.cfg.max_vfx : 80;
    if (instance_number(obj_vfx) >= _cap) {
        var _old = instance_find(obj_vfx, 0);
        if (instance_exists(_old)) {
            instance_destroy(_old);
        }
    }
    var _inst = instance_create_layer(_x, _y, "Instances", obj_vfx);
    _inst.vfx_type = _vfx_type;
    _inst.col = _col;
    _inst.radius = _radius;
    _inst.facing = (_facing >= 0) ? 1 : -1;
    _inst.duration = max(4, _duration);
    _inst.timer = 0;
    return _inst;
}

/// @desc Advance one simulation tick for an obj_vfx instance
function scr_vfx_step() {
    timer += 1;
    if (timer >= duration) {
        instance_destroy();
    }
}

/// @desc Spawn a homing projectile from _owner toward _target (with attacker stat snapshot & instance cap)
function scr_spawn_projectile(_owner, _target, _proj_type, _dmg_mult = 1.0, _allow_aoe = false, _armor_pierce = 0.0, _is_heal = false, _heal_amount = 0, _col = c_white) {
    if (!instance_exists(_owner) || !instance_exists(_target)) return noone;

    var _cap = variable_global_exists("cfg") ? global.cfg.max_projectiles : 120;
    if (instance_number(obj_projectile) >= _cap) {
        var _old = instance_find(obj_projectile, 0);
        if (instance_exists(_old)) {
            instance_destroy(_old);
        }
    }

    var _inst = instance_create_layer(_owner.x, _owner.y - 24, "Instances", obj_projectile);
    _inst.owner = _owner;
    _inst.atk_snap = {
        atk_damage: _owner.atk_damage,
        crit_chance: variable_instance_exists(_owner, "crit_chance") ? _owner.crit_chance : 0,
        crit_mult: variable_instance_exists(_owner, "crit_mult") ? _owner.crit_mult : 1.6,
        aoe_radius: variable_instance_exists(_owner, "aoe_radius") ? _owner.aoe_radius : 0,
        aoe_ratio: variable_instance_exists(_owner, "aoe_ratio") ? _owner.aoe_ratio : 0,
        target_type: _owner.target_type,
        is_hero: _owner.is_hero,
        atk_range: _owner.atk_range,
        hero_data: variable_instance_exists(_owner, "hero_data") ? _owner.hero_data : undefined
    };
    _inst.target = _target;
    _inst.tx = _target.x;
    _inst.ty = _target.y - 20;
    _inst.prev_x = _inst.x;
    _inst.prev_y = _inst.y;
    _inst.proj_type = _proj_type;
    _inst.proj_col = _col;
    _inst.dmg_mult = _dmg_mult;
    _inst.allow_aoe = _allow_aoe;
    _inst.armor_pierce = _armor_pierce;
    _inst.is_heal = _is_heal;
    _inst.heal_amount = _heal_amount;

    switch (_proj_type) {
        case "arrow":     _inst.spd = 14; break;
        case "heal":      _inst.spd = 11; break;
        case "orb":       _inst.spd = 10; break;
        case "dark_bolt": _inst.spd = 9;  break;
        default:          _inst.spd = 11; break;
    }

    return _inst;
}

/// @desc Advance one simulation tick for an obj_projectile instance
function scr_projectile_step() {
    prev_x = x;
    prev_y = y;

    if (instance_exists(target) && target.hp > 0 && target.state != UNIT_STATE.DIE) {
        tx = target.x;
        ty = target.y - 20;
    }

    var _dist = point_distance(x, y, tx, ty);
    life -= 1;

    if (_dist <= spd + 6 || life <= 0) {
        if (instance_exists(target) && target.hp > 0 && target.state != UNIT_STATE.DIE) {
            if (is_heal) {
                scr_heal_target(owner, target, heal_amount);
                if (variable_instance_exists(id, "ally_shield_pct") && ally_shield_pct > 0) {
                    var _ash = round(target.max_hp * ally_shield_pct);
                    target.max_shield = max(target.max_shield, _ash);
                    target.shield = min(target.max_shield, target.shield + _ash);
                }
                scr_spawn_vfx(tx, ty, "heal", global.ui.heal_green, 30, 1, 16);
            } else if (instance_exists(owner) || is_struct(atk_snap)) {
                scr_deal_damage(owner, target, dmg_mult, allow_aoe, armor_pierce, force_crit, ignore_dodge, true, atk_snap);
                if (variable_instance_exists(id, "apply_mark") && apply_mark && instance_exists(target) && target.hp > 0) {
                    target.mark_timer = max(target.mark_timer, 180);
                }
                var _fx_type = (proj_type == "orb") ? "arcane" : "impact";
                scr_spawn_vfx(tx, ty, _fx_type, proj_col, 28, 1, 14);
            }
        }
        instance_destroy();
        exit;
    }

    var _dir = point_direction(x, y, tx, ty);
    x += lengthdir_x(spd, _dir);
    y += lengthdir_y(spd, _dir);
}

/// @desc Compute and apply combat damage onto a target.
/// Resolution order:
/// 1. Dodge roll
/// 2. Critical hit roll (skipped on AoE splash if _force_crit is false? No: uses attacker crit_chance)
/// 3. Diminishing-returns armor mitigation: k / (k + def * (1 - armor_pierce))
/// 4. Shield absorption before HP loss
/// 5. Hit feedback, melee slash VFX, and hero mana gain on damage taken
/// 6. Shield reflect (direct HP/Shield deduction, never triggers recursive reflect/lifesteal/AoE)
/// 7. Lifesteal for living attacker
/// 8. Optional AoE splash against target_type (_allow_aoe=false, _allow_reflect=false to avoid recursion)
/// Tank TTK Targets (against single Orc):
/// - Wave 1  Common 1* Tank (240 HP, 18 Def, mit 84.7%) vs 24 Atk (~20 dmg/hit) -> ~12 hits
/// - Wave 10 Epic 2* Tank   (585 HP, 44 Def, mit 69.4%) vs 50 Atk (~35 dmg/hit) -> ~17 hits
/// - Wave 20 Mystic 3* Tank (1260 HP, 95 Def, mit 51.3%) vs 79 Atk (~41 dmg/hit) -> ~31 hits
function scr_deal_damage(_attacker, _target, _dmg_mult = 1.0, _allow_aoe = true, _armor_pierce = 0.0, _force_crit = false, _ignore_dodge = false, _allow_reflect = true, _atk_snap = undefined) {
    if (!instance_exists(_target) || _target.hp <= 0) return 0;

    var _has_live = instance_exists(_attacker);
    if (!_has_live && !is_struct(_atk_snap)) return 0;

    var _atk_val = _has_live ? _attacker.atk_damage : _atk_snap.atk_damage;
    var _crit_ch = _has_live ? (variable_instance_exists(_attacker, "crit_chance") ? _attacker.crit_chance : 0) : _atk_snap.crit_chance;
    var _crit_ml = _has_live ? (variable_instance_exists(_attacker, "crit_mult") ? _attacker.crit_mult : 1.6) : _atk_snap.crit_mult;
    var _aoe_rad = _has_live ? (variable_instance_exists(_attacker, "aoe_radius") ? _attacker.aoe_radius : 0) : _atk_snap.aoe_radius;
    var _aoe_rat = _has_live ? (variable_instance_exists(_attacker, "aoe_ratio") ? _attacker.aoe_ratio : 0) : _atk_snap.aoe_ratio;
    var _tgt_obj = _has_live ? _attacker.target_type : _atk_snap.target_type;
    var _atk_is_hero = _has_live ? _attacker.is_hero : _atk_snap.is_hero;
    var _atk_rng = _has_live ? _attacker.atk_range : _atk_snap.atk_range;
    var _atk_hdata = _has_live
        ? (variable_instance_exists(_attacker, "hero_data") ? _attacker.hero_data : undefined)
        : (variable_struct_exists(_atk_snap, "hero_data") ? _atk_snap.hero_data : undefined);

    // 1. Dodge check with visual feedback
    if (!_ignore_dodge) {
        var _roll = irandom(99);
        if (_roll < _target.dodge) {
            scr_spawn_damage_text(_target.x, _target.y, 0, "", global.ui.parchment_dark, scr_loc("combat_dodge"));
            return 0;
        }
    }

    // 2. Critical hit check
    var _is_crit = _force_crit;
    if (!_force_crit && _crit_ch > 0) {
        if (random(100) < _crit_ch) {
            _is_crit = true;
            _dmg_mult *= _crit_ml;
        }
    }

    // 3. Diminishing-returns armor mitigation with optional armor pierce & Provoke DEF bonus
    var _k = variable_global_exists("cfg") ? global.cfg.defense_k : 100;
    var _ap_bonus = (_has_live && variable_instance_exists(_attacker, "armor_pierce_bonus")) ? _attacker.armor_pierce_bonus : 0;
    var _tot_pierce = clamp(_armor_pierce + _ap_bonus, 0, 1);
    var _t_def = _target.defense;
    if (variable_instance_exists(_target, "taunt_buff_timer") && _target.taunt_buff_timer > 0 && variable_instance_exists(_target, "taunt_def_bonus")) {
        _t_def += _target.taunt_def_bonus;
    }
    var _eff_def = max(0, _t_def * (1 - _tot_pierce));
    var _mit = _k / (_k + _eff_def);
    var _base_dmg = (_atk_val * _dmg_mult) * _mit;
    if (variable_instance_exists(_target, "mark_timer") && _target.mark_timer > 0) {
        _base_dmg *= 1.20;
    }
    var _variance = random_range(0.9, 1.1);
    var _final_dmg = max(1, round(_base_dmg * _variance));

    // 4. Shield absorption before HP loss
    var _was_alive = (_target.hp > 0);
    var _had_shield = (_target.shield > 0);
    var _hp_loss = _final_dmg;
    if (_target.shield > 0) {
        var _absorbed = min(_target.shield, _final_dmg);
        _target.shield -= _absorbed;
        _hp_loss -= _absorbed;
    }
    _target.hp = max(0, _target.hp - _hp_loss);

    // Track per-hero combat telemetry stats
    if (_atk_is_hero && is_struct(_atk_hdata) && variable_struct_exists(_atk_hdata, "combat_stats")) {
        _atk_hdata.combat_stats.dmg_dealt += _final_dmg;
        if (_was_alive && _target.hp <= 0) {
            _atk_hdata.combat_stats.kills += 1;
        }
    }
    if (_target.is_hero && is_struct(_target.hero_data) && variable_struct_exists(_target.hero_data, "combat_stats")) {
        _target.hero_data.combat_stats.dmg_taken += _final_dmg;
    }

    if (_is_crit) {
        scr_spawn_damage_text(_target.x, _target.y, _final_dmg, "-", global.ui.brass, "-" + string(_final_dmg) + "!");
    } else if (_had_shield && _hp_loss == 0) {
        scr_spawn_damage_text(_target.x, _target.y, _final_dmg, "-", make_color_rgb(184, 212, 232));
    } else {
        var _dcol = (_dmg_mult < 1.0) ? make_color_rgb(138, 86, 178) : global.ui.ivory;
        scr_spawn_damage_text(_target.x, _target.y, _final_dmg, "-", _dcol);
    }

    // 5. Hit feedback, melee slash VFX & hero mana gain on damage taken
    _target.image_blend = _target.is_boss ? global.ui.ivory : global.ui.crimson_hp;
    if (_allow_aoe && _has_live && _atk_rng <= 40) {
        var _facing = (_target.x >= _attacker.x) ? 1 : -1;
        scr_spawn_vfx(_target.x, _target.y - 22, "slash", _atk_is_hero ? global.ui.ivory : global.ui.wax, 26, _facing, 11);
    }
    if (_target.is_hero && _target.hp > 0 && _target.max_mana > 0) {
        var _mana_hurt = variable_global_exists("cfg") ? global.cfg.mana_gain_hurt : 8;
        _target.mana = min(_target.max_mana, _target.mana + _mana_hurt * _target.mana_gain_mult);
    }

    // 6. Shield / Retaliation reflect (Heavy Armor Variant or Retaliation Awakening)
    var _can_reflect = _had_shield || (variable_instance_exists(_target, "retaliation_always") && _target.retaliation_always);
    if (_allow_reflect && _can_reflect && _target.reflect_ratio > 0 && _has_live && _attacker.hp > 0) {
        var _ref_dmg = max(1, round(_final_dmg * _target.reflect_ratio));
        if (_attacker.shield > 0) {
            var _ra = min(_attacker.shield, _ref_dmg);
            _attacker.shield -= _ra;
            _ref_dmg -= _ra;
        }
        _attacker.hp = max(0, _attacker.hp - _ref_dmg);
        scr_spawn_damage_text(_attacker.x, _attacker.y, _ref_dmg, "-", make_color_rgb(184, 212, 232));
    }

    // 7. Lifesteal & On-Kill Awakening effects (e.g., Reaper) for living attacker
    if (_has_live && _attacker.hp > 0) {
        if (variable_instance_exists(_attacker, "lifesteal") && _attacker.lifesteal > 0 && _final_dmg > 0) {
            var _ls = max(1, round(_final_dmg * _attacker.lifesteal));
            _attacker.hp = min(_attacker.max_hp, _attacker.hp + _ls);
        }
        if (_was_alive && _target.hp <= 0) {
            if (variable_instance_exists(_attacker, "mana_on_kill_bonus") && _attacker.mana_on_kill_bonus > 0) {
                _attacker.mana = min(_attacker.max_mana, _attacker.mana + _attacker.mana_on_kill_bonus);
            }
            if (variable_instance_exists(_attacker, "heal_on_kill_bonus") && _attacker.heal_on_kill_bonus > 0) {
                scr_heal_target(_attacker, _attacker, _attacker.max_hp * _attacker.heal_on_kill_bonus);
            }
        }
    }

    // 8. Optional AoE splash against attacker's target_type
    if (_allow_aoe && _aoe_rad > 0) {
        var _tx = _target.x;
        var _ty = _target.y;
        scr_spawn_vfx(_tx, _ty - 20, "arcane", make_color_rgb(138, 86, 178), _aoe_rad, 1, 16);

        var _snap_copy = is_struct(_atk_snap) ? _atk_snap : {
            atk_damage: _atk_val,
            crit_chance: _crit_ch,
            crit_mult: _crit_ml,
            aoe_radius: 0,
            aoe_ratio: 0,
            target_type: _tgt_obj,
            is_hero: _atk_is_hero,
            atk_range: _atk_rng,
            hero_data: _atk_hdata
        };

        with (_tgt_obj) {
            if (id != _target.id && state != UNIT_STATE.DIE && hp > 0) {
                if (point_distance(x, y, _tx, _ty) <= _aoe_rad) {
                    scr_deal_damage(_attacker, id, _aoe_rat, false, 0, false, false, false, _snap_copy);
                }
            }
        }
    }

    return _final_dmg;
}

/// @desc Heal an allied target and spawn floating green heal text
function scr_heal_target(_healer, _target, _amount) {
    if (!instance_exists(_target) || _target.hp <= 0) return;

    var _amt = max(1, round(_amount));
    var _before = _target.hp;
    _target.hp = min(_target.max_hp, _target.hp + _amt);
    var _actual = max(0, _target.hp - _before);
    if (instance_exists(_healer) && _healer.is_hero && is_struct(_healer.hero_data) && variable_struct_exists(_healer.hero_data, "combat_stats")) {
        _healer.hero_data.combat_stats.healing += _actual;
    }

    scr_spawn_damage_text(_target.x, _target.y, _amt, "+", global.ui.heal_green);
    scr_vfx_add(_target.x, _target.y - 20, 32, global.ui.heal_green);
}

/// @desc Advance one floating combat text simulation tick
function scr_damage_text_step() {
    y += vy;
    alpha -= 0.02;
    if (alpha <= 0) {
        instance_destroy();
    }
}
