/// @desc Compute and apply combat damage onto a target
/// @param _attacker  Attacker instance ID
/// @param _target    Target instance ID
/// @param _dmg_mult  Optional damage multiplier (default 1.0)
/// @param _allow_aoe Optional AoE splash flag (default true)
function scr_deal_damage(_attacker, _target, _dmg_mult = 1.0, _allow_aoe = true) {
    if (!instance_exists(_target) || _target.hp <= 0) return;

    // 1. Dodge check
    var _roll = irandom(99);
    if (_roll < _target.dodge) {
        return;
    }

    // 2. Base damage (Atk * mult - Def) with 90%-110% variance
    var _base_dmg = (_attacker.atk_damage * _dmg_mult) - _target.defense;
    var _variance = random_range(0.9, 1.1);
    var _final_dmg = max(1, round(_base_dmg * _variance));

    // 3. Apply HP loss
    _target.hp = max(0, _target.hp - _final_dmg);

    var _txt = instance_create_layer(_target.x, _target.y, "Instances", obj_damage_text);
    _txt.damage = _final_dmg;
    _txt.prefix = "-";
    _txt.text_color = (_dmg_mult < 1.0) ? make_color_rgb(138, 86, 178) : global.ui.ivory;

    // 4. Hit feedback
    if (_target.object_index == obj_tower_player || _target.object_index == obj_tower_enemy) {
        _target.shake_amount = 4;
        _target.shake_timer = 15;
    } else {
        _target.image_blend = _target.is_boss ? global.ui.ivory : global.ui.crimson_hp;
    }

    // 5. Optional Mage AoE splash
    if (_allow_aoe && variable_instance_exists(_attacker, "aoe_radius") && _attacker.aoe_radius > 0) {
        var _tx = _target.x;
        var _ty = _target.y;
        var _rad = _attacker.aoe_radius;
        var _ratio = _attacker.aoe_ratio;
        scr_vfx_add(_tx, _ty - 20, _rad, make_color_rgb(138, 86, 178));

        with (obj_enemy_unit) {
            if (id != _target.id && object_index != obj_tower_enemy && state != UNIT_STATE.DIE && hp > 0) {
                if (point_distance(x, y, _tx, _ty) <= _rad) {
                    scr_deal_damage(_attacker, id, _ratio, false);
                }
            }
        }
    }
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
