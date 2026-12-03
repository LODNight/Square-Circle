/// @desc Spawn an animated geometric VFX instance in world space
function scr_spawn_vfx(_x, _y, _vfx_type, _col, _radius = 36, _facing = 1, _duration = 16) {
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

/// @desc Spawn a homing projectile from _owner toward _target
function scr_spawn_projectile(_owner, _target, _proj_type, _dmg_mult = 1.0, _allow_aoe = false, _armor_pierce = 0.0, _is_heal = false, _heal_amount = 0, _col = c_white) {
    if (!instance_exists(_owner) || !instance_exists(_target)) return noone;

    var _inst = instance_create_layer(_owner.x, _owner.y - 24, "Instances", obj_projectile);
    _inst.owner = _owner;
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
                scr_spawn_vfx(tx, ty, "heal", global.ui.heal_green, 30, 1, 16);
            } else if (instance_exists(owner)) {
                scr_deal_damage(owner, target, dmg_mult, allow_aoe, armor_pierce, force_crit, ignore_dodge);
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

/// @desc Compute and apply combat damage onto a target (Shield, Crit, Armor Pierce, Lifesteal, Reflect, Mana)
/// Tank TTK Targets (against single Orc):
/// - Wave 1  Common 1* Tank (240 HP, 18 Def, mit 84.7%) vs 24 Atk (~20 dmg/hit) -> ~12 hits
/// - Wave 10 Epic 2* Tank   (585 HP, 44 Def, mit 69.4%) vs 50 Atk (~35 dmg/hit) -> ~17 hits
/// - Wave 20 Mystic 3* Tank (1260 HP, 95 Def, mit 51.3%) vs 79 Atk (~41 dmg/hit) -> ~31 hits
function scr_deal_damage(_attacker, _target, _dmg_mult = 1.0, _allow_aoe = true, _armor_pierce = 0.0, _force_crit = false, _ignore_dodge = false, _allow_reflect = true) {
    if (!instance_exists(_target) || _target.hp <= 0) return 0;

    // 1. Dodge check with visual feedback
    if (!_ignore_dodge) {
        var _roll = irandom(99);
        if (_roll < _target.dodge) {
            var _dtxt = instance_create_layer(_target.x, _target.y, "Instances", obj_damage_text);
            _dtxt.custom_text = scr_loc("combat_dodge");
            _dtxt.text_color = global.ui.parchment_dark;
            return 0;
        }
    }

    // 2. Critical hit check
    var _is_crit = _force_crit;
    if (!_force_crit && instance_exists(_attacker) && variable_instance_exists(_attacker, "crit_chance") && _attacker.crit_chance > 0) {
        if (random(100) < _attacker.crit_chance) {
            _is_crit = true;
            _dmg_mult *= _attacker.crit_mult;
        }
    }

    // 3. Diminishing-returns armor mitigation with optional armor pierce
    var _k = variable_global_exists("cfg") ? global.cfg.defense_k : 100;
    var _eff_def = max(0, _target.defense * (1 - clamp(_armor_pierce, 0, 1)));
    var _mit = _k / (_k + _eff_def);
    var _base_dmg = (_attacker.atk_damage * _dmg_mult) * _mit;
    var _variance = random_range(0.9, 1.1);
    var _final_dmg = max(1, round(_base_dmg * _variance));

    // 4. Shield absorption before HP loss
    var _had_shield = (_target.shield > 0);
    var _hp_loss = _final_dmg;
    if (_target.shield > 0) {
        var _absorbed = min(_target.shield, _final_dmg);
        _target.shield -= _absorbed;
        _hp_loss -= _absorbed;
    }
    _target.hp = max(0, _target.hp - _hp_loss);

    var _txt = instance_create_layer(_target.x, _target.y, "Instances", obj_damage_text);
    _txt.damage = _final_dmg;
    _txt.prefix = "-";
    if (_is_crit) {
        _txt.custom_text = "-" + string(_final_dmg) + "!";
        _txt.text_color = global.ui.brass;
    } else if (_had_shield && _hp_loss == 0) {
        _txt.text_color = make_color_rgb(184, 212, 232);
    } else {
        _txt.text_color = (_dmg_mult < 1.0) ? make_color_rgb(138, 86, 178) : global.ui.ivory;
    }

    // 5. Hit feedback, melee slash VFX & hero mana gain on damage taken
    _target.image_blend = _target.is_boss ? global.ui.ivory : global.ui.crimson_hp;
    if (_allow_aoe && instance_exists(_attacker) && _attacker.atk_range <= 40) {
        var _facing = (_target.x >= _attacker.x) ? 1 : -1;
        scr_spawn_vfx(_target.x, _target.y - 22, "slash", _attacker.is_hero ? global.ui.ivory : global.ui.wax, 26, _facing, 11);
    }
    if (_target.is_hero && _target.hp > 0 && _target.max_mana > 0) {
        _target.mana = min(_target.max_mana, _target.mana + 8 * _target.mana_gain_mult);
    }

    // 6. Shield reflect (e.g., Heavy Armor Variant)
    if (_allow_reflect && _had_shield && _target.reflect_ratio > 0 && instance_exists(_attacker) && _attacker.hp > 0) {
        var _ref_dmg = max(1, round(_final_dmg * _target.reflect_ratio));
        if (_attacker.shield > 0) {
            var _ra = min(_attacker.shield, _ref_dmg);
            _attacker.shield -= _ra;
            _ref_dmg -= _ra;
        }
        _attacker.hp = max(0, _attacker.hp - _ref_dmg);
        var _rtxt = instance_create_layer(_attacker.x, _attacker.y, "Instances", obj_damage_text);
        _rtxt.damage = _ref_dmg;
        _rtxt.prefix = "-";
        _rtxt.text_color = make_color_rgb(184, 212, 232);
    }

    // 7. Lifesteal for attacker
    if (instance_exists(_attacker) && _attacker.hp > 0 && variable_instance_exists(_attacker, "lifesteal") && _attacker.lifesteal > 0 && _final_dmg > 0) {
        var _ls = max(1, round(_final_dmg * _attacker.lifesteal));
        _attacker.hp = min(_attacker.max_hp, _attacker.hp + _ls);
    }

    // 8. Optional AoE splash against attacker's target_type
    if (_allow_aoe && variable_instance_exists(_attacker, "aoe_radius") && _attacker.aoe_radius > 0) {
        var _tx = _target.x;
        var _ty = _target.y;
        var _rad = _attacker.aoe_radius;
        var _ratio = _attacker.aoe_ratio;
        var _target_obj = _attacker.target_type;
        scr_spawn_vfx(_tx, _ty - 20, "arcane", make_color_rgb(138, 86, 178), _rad, 1, 16);

        with (_target_obj) {
            if (id != _target.id && state != UNIT_STATE.DIE && hp > 0) {
                if (point_distance(x, y, _tx, _ty) <= _rad) {
                    scr_deal_damage(_attacker, id, _ratio, false, 0, false, false, false);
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
    _target.hp = min(_target.max_hp, _target.hp + _amt);

    var _txt = instance_create_layer(_target.x, _target.y, "Instances", obj_damage_text);
    _txt.damage = _amt;
    _txt.prefix = "+";
    _txt.text_color = global.ui.heal_green;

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
