/// @desc Initialize data-driven Skills, Variants, Synergies, and Boss Relics
function scr_tactics_init() {
    global.skill_db = {
        cleave: {
            id: "cleave",
            name: "Whirlwind Cleave",
            max_mana: 80,
            dmg_mult: 1.45,
            radius: 85,
            desc: "Cleaves nearby enemies for 145% ATK."
        },
        bastion: {
            id: "bastion",
            name: "Iron Bastion",
            max_mana: 80,
            shield_pct: 0.35,
            dmg_mult: 0.9,
            shock_rad: 95,
            taunt_rad: 180,
            taunt_dur: 180,
            desc: "Gains 35% HP shield & taunts nearby foes."
        },
        shadow_strike: {
            id: "shadow_strike",
            name: "Shadow Step",
            max_mana: 70,
            dmg_mult: 2.2,
            desc: "Blinks to enemy backline for a 220% Crit."
        },
        arcane_nova: {
            id: "arcane_nova",
            name: "Arcane Frost Nova",
            max_mana: 90,
            dmg_mult: 1.35,
            rad_mult: 1.35,
            min_radius: 90,
            slow_dur: 180,
            burn_dur: 180,
            burn_ratio: 0.25,
            desc: "Blasts AoE for 135% ATK, Slows & Burns."
        },
        volley: {
            id: "volley",
            name: "Piercing Volley",
            max_mana: 80,
            arrows: 3,
            dmg_mult: 1.25,
            armor_pierce: 0.35,
            desc: "Fires 3 piercing arrows (35% armor pierce)."
        },
        blessing: {
            id: "blessing",
            name: "Sanctuary Hymn",
            max_mana: 80,
            heal_mult: 1.6,
            targets: 2,
            haste_rad: 220,
            haste_dur: 240,
            desc: "Heals 2 allies & grants +30% Attack Speed."
        }
    };

    global.variant_db = {
        knight: {
            id: "knight",
            name: "Knight",
            hp_mult: 1.15,
            atk_mult: 1.20,
            def_mult: 1.15,
            dodge_bonus: 0,
            cleave_radius: 110,
            cleave_mult: 1.75,
            cleave_shield_pct: 0.20,
            skill_name: "Royal Judgment",
            skill_desc: "175% wider Cleave + 20% HP Shield."
        },
        heavy_armor: {
            id: "heavy_armor",
            name: "Heavy Armor",
            hp_mult: 1.25,
            atk_mult: 1.05,
            def_mult: 1.30,
            dodge_bonus: 0,
            shield_pct: 0.50,
            taunt_rad: 240,
            taunt_dur: 240,
            reflect_ratio: 0.25,
            skill_name: "Juggernaut Aegis",
            skill_desc: "50% HP Shield, wider Taunt & 25% Reflect."
        },
        mercenary: {
            id: "mercenary",
            name: "Mercenary",
            hp_mult: 1.10,
            atk_mult: 1.25,
            def_mult: 1.05,
            dodge_bonus: 8,
            dmg_mult: 2.6,
            kill_heal_ratio: 0.30,
            kill_mana_gain: 35,
            skill_name: "Executioner's Mark",
            skill_desc: "260% Crit, 30% heal & 35 Mana on kill."
        }
    };

    global.synergy_db = [
        {
            id: "iron_wall",
            name: "Iron Wall",
            req: "2+ Tanks",
            desc: "+15 Def to all allies & 10% HP start shield."
        },
        {
            id: "blade_fury",
            name: "Blade Fury",
            req: "2+ Warriors",
            desc: "Warriors gain +15% ATK & +15% Lifesteal."
        },
        {
            id: "arcane_surge",
            name: "Arcane Surge",
            req: "2+ Mages",
            desc: "Mages +25% AoE radius; all allies +25% Mana."
        },
        {
            id: "swift_hunt",
            name: "Swift Hunt",
            req: "2+ Asn or Arc",
            desc: "Asn & Arc gain +20% Crit & +15% Atk Spd."
        },
        {
            id: "vanguard_unity",
            name: "Vanguard Unity",
            req: "4+ Distinct Roles",
            desc: "Entire squad gains +15% ATK & +12% Max HP."
        }
    ];

    global.relic_db = [
        {
            id: "extra_seat",
            name: "Extra Seat",
            desc: "+1 Squad Cap immediately.",
            repeatable: false
        },
        {
            id: "loaded_die",
            name: "Loaded Die",
            desc: "+1 bonus to every 3d6 rarity roll sum (max 18).",
            repeatable: false
        },
        {
            id: "merchants_ledger",
            name: "Merchant's Ledger",
            desc: "-2g base roll cost & -1g roll step cost.",
            repeatable: false
        },
        {
            id: "vampiric_seal",
            name: "Vampiric Seal",
            desc: "All heroes gain +12% Lifesteal on damage.",
            repeatable: false
        },
        {
            id: "mana_crystal",
            name: "Arcane Hourglass",
            desc: "Start combat at 50% Mana & +20% Mana charge.",
            repeatable: false
        },
        {
            id: "war_banner",
            name: "Commander's Seal",
            desc: "Entire squad gains +18% ATK & +15% Max HP.",
            repeatable: false
        }
    ];

    global.relic_fallback_db = [
        {
            id: "golden_tribute",
            name: "Royal Treasury",
            desc: "Gain +60g immediately.",
            repeatable: true
        },
        {
            id: "endless_seat",
            name: "Warlord's Banner",
            desc: "+1 Squad Cap immediately.",
            repeatable: true
        },
        {
            id: "battle_drill",
            name: "Veteran's Drill",
            desc: "All heroes gain +10% permanent ATK.",
            repeatable: true
        }
    ];
}

/// @desc Aggregate active Role Synergies and owned Relics into a team modifier struct
function scr_tactics_calc_team_mods(_squad, _owned_relics, _bonus_atk_pct = 0) {
    var _role_counts = [0, 0, 0, 0, 0, 0];
    if (is_array(_squad)) {
        for (var i = 0; i < array_length(_squad); i++) {
            var _r = _squad[i].role;
            if (_r >= 0 && _r < 6) {
                _role_counts[_r] += 1;
            }
        }
    }

    var _distinct = 0;
    for (var j = 0; j < 6; j++) {
        if (_role_counts[j] > 0) _distinct += 1;
    }

    var _mods = {
        active_synergies: [],
        team_hp_mult: 1.0,
        team_atk_mult: 1.0 + _bonus_atk_pct,
        team_def_flat: 0,
        start_shield_pct: 0,
        mana_gain_mult: 1.0,
        start_mana_pct: 0,
        team_lifesteal: 0,
        warrior_atk_mult: 1.0,
        warrior_lifesteal: 0,
        mage_aoe_mult: 1.0,
        swift_crit_chance: 0,
        swift_atk_spd_mult: 1.0,
        dice_sum_bonus: 0,
        roll_base_discount: 0,
        roll_step_discount: 0
    };

    // 1. Synergies
    if (_role_counts[HERO_ROLE.TANK] >= 2) {
        array_push(_mods.active_synergies, global.synergy_db[0]);
        _mods.team_def_flat += 15;
        _mods.start_shield_pct += 0.10;
    }
    if (_role_counts[HERO_ROLE.WARRIOR] >= 2) {
        array_push(_mods.active_synergies, global.synergy_db[1]);
        _mods.warrior_atk_mult += 0.15;
        _mods.warrior_lifesteal += 0.15;
    }
    if (_role_counts[HERO_ROLE.MAGE] >= 2) {
        array_push(_mods.active_synergies, global.synergy_db[2]);
        _mods.mage_aoe_mult += 0.25;
        _mods.mana_gain_mult += 0.25;
    }
    if (_role_counts[HERO_ROLE.ASSASSIN] >= 2 || _role_counts[HERO_ROLE.ARCHER] >= 2) {
        array_push(_mods.active_synergies, global.synergy_db[3]);
        _mods.swift_crit_chance += 20;
        _mods.swift_atk_spd_mult += 0.15;
    }
    if (_distinct >= 4) {
        array_push(_mods.active_synergies, global.synergy_db[4]);
        _mods.team_atk_mult += 0.15;
        _mods.team_hp_mult += 0.12;
    }

    // 2. Relics
    if (is_array(_owned_relics)) {
        for (var k = 0; k < array_length(_owned_relics); k++) {
            var _rid = _owned_relics[k].id;
            switch (_rid) {
                case "loaded_die":
                    _mods.dice_sum_bonus += 1;
                    break;
                case "merchants_ledger":
                    _mods.roll_base_discount += 2;
                    _mods.roll_step_discount += 1;
                    break;
                case "vampiric_seal":
                    _mods.team_lifesteal += 0.12;
                    break;
                case "mana_crystal":
                    _mods.start_mana_pct = max(_mods.start_mana_pct, 0.50);
                    _mods.mana_gain_mult += 0.20;
                    break;
                case "war_banner":
                    _mods.team_atk_mult += 0.18;
                    _mods.team_hp_mult += 0.15;
                    break;
            }
        }
    }

    return _mods;
}

/// @desc Build 3 Relic choices after defeating a Boss Wave
function scr_tactics_build_relic_choices(_owned_relics) {
    var _pool = [];
    for (var i = 0; i < array_length(global.relic_db); i++) {
        var _cand = global.relic_db[i];
        var _has = false;
        if (is_array(_owned_relics)) {
            for (var j = 0; j < array_length(_owned_relics); j++) {
                if (_owned_relics[j].id == _cand.id) {
                    _has = true;
                    break;
                }
            }
        }
        if (!_has) array_push(_pool, _cand);
    }

    // Fisher-Yates shuffle on available unique relics
    for (var n = array_length(_pool) - 1; n > 0; n--) {
        var _pick = irandom(n);
        var _tmp = _pool[n];
        _pool[n] = _pool[_pick];
        _pool[_pick] = _tmp;
    }

    var _choices = [];
    for (var c = 0; c < min(3, array_length(_pool)); c++) {
        array_push(_choices, _pool[c]);
    }

    var _fb_idx = 0;
    while (array_length(_choices) < 3 && _fb_idx < array_length(global.relic_fallback_db)) {
        array_push(_choices, global.relic_fallback_db[_fb_idx]);
        _fb_idx++;
    }

    return _choices;
}

/// @desc Execute a hero's active skill (including 3* Variant upgrades)
function scr_tactics_cast_skill(_caster) {
    if (!instance_exists(_caster) || _caster.hp <= 0) return;

    if (_caster.is_hero && is_struct(_caster.hero_data) && variable_struct_exists(_caster.hero_data, "combat_stats")) {
        _caster.hero_data.combat_stats.skill_casts += 1;
    }

    var _sk = global.skill_db[$ _caster.skill_id];
    var _var_id = _caster.variant;
    var _has_var = (_var_id != "" && variable_struct_exists(global.variant_db, _var_id));
    var _sk_title = _has_var ? global.variant_db[$ _var_id].skill_name : _sk.name;
    var _sh_cap_ratio = variable_global_exists("cfg") ? global.cfg.shield_cap_ratio : 0.6;
    var _ha_cap_ratio = variable_global_exists("cfg") ? global.cfg.heavy_armor_shield_cap_ratio : 0.75;
    var _asn_max_x = variable_global_exists("cfg") ? global.cfg.assassin_target_max_x : 1260;
    var _ss_off_x = variable_global_exists("cfg") ? global.cfg.shadow_step_offset_x : 24;
    var _ss_min_x = variable_global_exists("cfg") ? global.cfg.shadow_step_min_x : 64;
    var _ss_max_x = variable_global_exists("cfg") ? global.cfg.shadow_step_max_x : 1300;
    var _ar_min_y = variable_global_exists("cfg") ? global.cfg.arena_min_y : 175;
    var _ar_max_y = variable_global_exists("cfg") ? global.cfg.arena_max_y : 545;
    var _burn_iv = variable_global_exists("cfg") ? global.cfg.burn_tick_interval : 30;

    scr_spawn_damage_text(_caster.x, _caster.y - 16, 0, "", global.ui.brass, _sk_title);

    var _cx = _caster.x;
    var _cy = _caster.y;
    var _target_obj = _caster.target_type;

    switch (_caster.skill_id) {
        case "cleave":
            var _is_knight = (_var_id == "knight");
            var _kv = global.variant_db.knight;
            var _rad = _is_knight ? _kv.cleave_radius : _sk.radius;
            var _mult = _is_knight ? _kv.cleave_mult : _sk.dmg_mult;
            var _cfacing = instance_exists(_caster.target) ? ((_caster.target.x >= _cx) ? 1 : -1) : 1;
            scr_spawn_vfx(_cx, _cy - 20, "slash", global.ui.wax, _rad, _cfacing, 16);

            with (_target_obj) {
                if (state != UNIT_STATE.DIE && hp > 0 && point_distance(x, y, _cx, _cy) <= _rad) {
                    scr_deal_damage(_caster, id, _mult, false);
                }
            }
            if (_is_knight) {
                var _ksh = round(_caster.max_hp * _kv.cleave_shield_pct);
                _caster.max_shield = max(_caster.max_shield, round(_caster.max_hp * _sh_cap_ratio));
                _caster.shield = min(_caster.max_shield, _caster.shield + _ksh);
            }
            break;

        case "bastion":
            var _is_ha = (_var_id == "heavy_armor");
            var _hv = global.variant_db.heavy_armor;
            var _spct = _is_ha ? _hv.shield_pct : _sk.shield_pct;
            var _trad = _is_ha ? _hv.taunt_rad : _sk.taunt_rad;
            var _tdur = _is_ha ? _hv.taunt_dur : _sk.taunt_dur;
            var _add_sh = round(_caster.max_hp * _spct);
            _caster.max_shield = max(_caster.max_shield, round(_caster.max_hp * _ha_cap_ratio));
            _caster.shield = min(_caster.max_shield, _caster.shield + _add_sh);
            if (_is_ha) _caster.reflect_ratio = _hv.reflect_ratio;

            scr_spawn_vfx(_cx, _cy - 20, "impact", make_color_rgb(140, 184, 214), _sk.shock_rad, 1, 18);
            with (_target_obj) {
                if (state != UNIT_STATE.DIE && hp > 0) {
                    var _d = point_distance(x, y, _cx, _cy);
                    if (_d <= _sk.shock_rad) {
                        scr_deal_damage(_caster, id, _sk.dmg_mult, false);
                    }
                    if (_d <= _trad && hp > 0) {
                        taunt_target = _caster;
                        taunt_timer = max(taunt_timer, _tdur);
                    }
                }
            }
            break;

        case "shadow_strike":
            var _is_merc = (_var_id == "mercenary");
            var _mv = global.variant_db.mercenary;
            var _bmult = _is_merc ? _mv.dmg_mult : _sk.dmg_mult;
            var _pick = noone;
            var _pick_is_ranged = false;
            var _max_x = -99999;

            with (_target_obj) {
                if (state != UNIT_STATE.DIE && hp > 0 && x <= _asn_max_x) {
                    var _is_ranged = (object_index == obj_e_dark_sm || enemy_key == "archer");
                    if (_is_ranged && !_pick_is_ranged) {
                        _pick_is_ranged = true;
                        _max_x = x;
                        _pick = id;
                    } else if (_is_ranged == _pick_is_ranged && x > _max_x) {
                        _max_x = x;
                        _pick = id;
                    }
                }
            }
            if (!instance_exists(_pick)) _pick = _caster.target;

            if (instance_exists(_pick) && _pick.hp > 0) {
                scr_spawn_vfx(_cx, _cy - 20, "arcane", make_color_rgb(156, 108, 196), 34, 1, 14);
                _caster.x = clamp(_pick.x - _ss_off_x, _ss_min_x, _ss_max_x);
                _caster.y = clamp(_pick.y, _ar_min_y, _ar_max_y);
                _caster.target = _pick;
                scr_spawn_vfx(_caster.x, _caster.y - 20, "slash", global.ui.wax, 44, 1, 14);

                var _dealt = scr_deal_damage(_caster, _pick, _bmult, false, 0.0, true, true);
                if (_is_merc && _dealt > 0) {
                    scr_heal_target(_caster, _caster, _dealt * _mv.kill_heal_ratio);
                    if (!instance_exists(_pick) || _pick.hp <= 0) {
                        _caster.mana = min(_caster.max_mana, _caster.mana + _mv.kill_mana_gain);
                    }
                }
            }
            break;

        case "arcane_nova":
            var _center_t = instance_exists(_caster.target) ? _caster.target : _caster;
            var _nx = _center_t.x;
            var _ny = _center_t.y;
            var _nrad = max(_sk.min_radius, round(_caster.aoe_radius * _sk.rad_mult));
            var _bdmg = max(1, round(_caster.atk_damage * _sk.burn_ratio));
            scr_spawn_vfx(_nx, _ny - 20, "arcane", make_color_rgb(122, 168, 224), _nrad, 1, 20);

            with (_target_obj) {
                if (state != UNIT_STATE.DIE && hp > 0 && point_distance(x, y, _nx, _ny) <= _nrad) {
                    scr_deal_damage(_caster, id, _sk.dmg_mult, false);
                    if (hp > 0) {
                        slow_timer = max(slow_timer, _sk.slow_dur);
                        burn_timer = max(burn_timer, _sk.burn_dur);
                        burn_dmg = max(burn_dmg, _bdmg);
                        if (burn_tick <= 0) burn_tick = _burn_iv;
                    }
                }
            }
            break;

        case "volley":
            var _cands = [];
            with (_target_obj) {
                if (state != UNIT_STATE.DIE && hp > 0) {
                    var _d = point_distance(_cx, _cy, x, y);
                    if (id == _caster.target) _d = -1;
                    array_push(_cands, { inst: id, dist: _d });
                }
            }
            array_sort(_cands, function(_a, _b) { return _a.dist - _b.dist; });
            var _shots = min(_sk.arrows, array_length(_cands));
            for (var s = 0; s < _shots; s++) {
                var _vt = _cands[s].inst;
                if (instance_exists(_vt) && _vt.hp > 0) {
                    scr_spawn_projectile(_caster, _vt, "arrow", _sk.dmg_mult, false, _sk.armor_pierce, false, 0, global.ui.brass);
                }
            }
            break;

        case "blessing":
            var _allies = [];
            with (obj_player_unit) {
                if (state != UNIT_STATE.DIE && hp > 0) {
                    array_push(_allies, { inst: id, ratio: hp / max(1, max_hp) });
                }
            }
            array_sort(_allies, function(_a, _b) { return _a.ratio - _b.ratio; });

            var _heals = min(_sk.targets, array_length(_allies));
            for (var h = 0; h < _heals; h++) {
                scr_spawn_projectile(_caster, _allies[h].inst, "heal", 0, false, 0, true, _caster.atk_damage * _sk.heal_mult, global.ui.heal_green);
            }

            scr_spawn_vfx(_cx, _cy - 20, "heal", global.ui.heal_green, _sk.haste_rad * 0.45, 1, 18);
            with (obj_player_unit) {
                if (state != UNIT_STATE.DIE && hp > 0 && point_distance(x, y, _cx, _cy) <= _sk.haste_rad) {
                    haste_timer = max(haste_timer, _sk.haste_dur);
                }
            }
            break;
    }
}
