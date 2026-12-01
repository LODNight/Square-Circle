/// @desc Initialize global role, rarity databases, tabletop palette, and shared state
function scr_game_data_init() {
    scr_ui_palette();
    global.game_state = GAME_STATE.PREP;
    global.next_hero_uid = 1;
    global.vfx_list = [];

    global.role_db = [
        {
            id: HERO_ROLE.WARRIOR,
            name: "Warrior",
            short: "War",
            frontline: true,
            spr_idle: spr_a_h_sword_i,
            spr_attack: spr_a_h_sword_atk,
            tint: c_white,
            max_hp: 130,
            atk_damage: 18,
            defense: 8,
            atk_range: 20,
            atk_speed: 45,
            move_speed: 4.5,
            dodge: 5,
            aoe_radius: 0,
            aoe_ratio: 0,
            heal_ratio: 0,
            trait: "Balanced frontline fighter"
        },
        {
            id: HERO_ROLE.TANK,
            name: "Tank",
            short: "Tnk",
            frontline: true,
            spr_idle: spr_a_h_shield_i,
            spr_attack: spr_a_h_shield_atk,
            tint: c_white,
            max_hp: 240,
            atk_damage: 10,
            defense: 18,
            atk_range: 18,
            atk_speed: 75,
            move_speed: 3.5,
            dodge: 2,
            aoe_radius: 0,
            aoe_ratio: 0,
            heal_ratio: 0,
            trait: "Sturdy shield wall"
        },
        {
            id: HERO_ROLE.ASSASSIN,
            name: "Assassin",
            short: "Asn",
            frontline: true,
            spr_idle: spr_a_h_axe_i,
            spr_attack: spr_a_h_axe_atk,
            tint: make_color_rgb(245, 198, 168),
            max_hp: 95,
            atk_damage: 26,
            defense: 4,
            atk_range: 20,
            atk_speed: 35,
            move_speed: 6.5,
            dodge: 20,
            aoe_radius: 0,
            aoe_ratio: 0,
            heal_ratio: 0,
            trait: "Hunts enemy backline"
        },
        {
            id: HERO_ROLE.MAGE,
            name: "Mage",
            short: "Mag",
            frontline: false,
            spr_idle: spr_a_h_spear_i,
            spr_attack: spr_a_h_spear_atk,
            tint: make_color_rgb(198, 165, 232),
            max_hp: 90,
            atk_damage: 20,
            defense: 4,
            atk_range: 190,
            atk_speed: 70,
            move_speed: 4.0,
            dodge: 4,
            aoe_radius: 90,
            aoe_ratio: 0.6,
            heal_ratio: 0,
            trait: "Arcane splash strikes"
        },
        {
            id: HERO_ROLE.ARCHER,
            name: "Archer",
            short: "Arc",
            frontline: false,
            spr_idle: spr_a_h_archer_i,
            spr_attack: spr_a_h_archer_atk,
            tint: c_white,
            max_hp: 85,
            atk_damage: 22,
            defense: 3,
            atk_range: 260,
            atk_speed: 55,
            move_speed: 4.2,
            dodge: 8,
            aoe_radius: 0,
            aoe_ratio: 0,
            heal_ratio: 0,
            trait: "Long-range precision"
        },
        {
            id: HERO_ROLE.SUPPORT,
            name: "Support",
            short: "Sup",
            frontline: false,
            spr_idle: spr_a_h_shield_i,
            spr_attack: spr_a_h_shield_atk,
            tint: make_color_rgb(165, 224, 185),
            max_hp: 110,
            atk_damage: 16,
            defense: 6,
            atk_range: 220,
            atk_speed: 65,
            move_speed: 4.0,
            dodge: 5,
            aoe_radius: 0,
            aoe_ratio: 0,
            heal_ratio: 1.0,
            trait: "Mends wounded allies"
        }
    ];

    global.rarity_db = [
        {
            id: HERO_RARITY.COMMON,
            name: "Common",
            short: "Com",
            min_sum: 3,
            max_sum: 8,
            mult: 1.0,
            sell_gold: 5,
            absorb_val: 1,
            color: make_color_rgb(122, 114, 104)   // #7A7268
        },
        {
            id: HERO_RARITY.UNCOMMON,
            name: "Uncommon",
            short: "Unc",
            min_sum: 9,
            max_sum: 11,
            mult: 1.25,
            sell_gold: 8,
            absorb_val: 2,
            color: make_color_rgb(59, 122, 82)     // #3B7A52
        },
        {
            id: HERO_RARITY.RARE,
            name: "Rare",
            short: "Rar",
            min_sum: 12,
            max_sum: 13,
            mult: 1.55,
            sell_gold: 12,
            absorb_val: 3,
            color: make_color_rgb(46, 95, 148)     // #2E5F94
        },
        {
            id: HERO_RARITY.EPIC,
            name: "Epic",
            short: "Epi",
            min_sum: 14,
            max_sum: 15,
            mult: 1.95,
            sell_gold: 18,
            absorb_val: 5,
            color: make_color_rgb(110, 63, 138)    // #6E3F8A
        },
        {
            id: HERO_RARITY.LEGENDARY,
            name: "Legendary",
            short: "Leg",
            min_sum: 16,
            max_sum: 17,
            mult: 2.5,
            sell_gold: 28,
            absorb_val: 8,
            color: make_color_rgb(184, 125, 28)    // #B87D1C
        },
        {
            id: HERO_RARITY.MYSTIC,
            name: "Mystic",
            short: "Mys",
            min_sum: 18,
            max_sum: 18,
            mult: 3.5,
            sell_gold: 50,
            absorb_val: 12,
            color: make_color_rgb(166, 44, 77)     // #A62C4D
        }
    ];
}

/// @desc Create a new hero data struct (expandable with skills/buffs/debuffs)
function scr_hero_create(_role, _rarity) {
    var _hero = {
        uid: global.next_hero_uid++,
        role: _role,
        rarity: _rarity,
        star: 1,
        exp: 0,
        exp_next: 3,
        home_x: 350,
        home_y: 360,
        inst: noone,
        stats: {},
        skills: [],
        buffs: [],
        debuffs: []
    };
    scr_hero_recalc_stats(_hero);
    return _hero;
}

/// @desc Recalculate scaled stats from role, rarity, and star level
function scr_hero_recalc_stats(_hero) {
    var _r = global.role_db[_hero.role];
    var _rar = global.rarity_db[_hero.rarity];
    var _star_mult = 1 + (_hero.star - 1) * 0.25;

    _hero.stats = {
        max_hp: round(_r.max_hp * _rar.mult * _star_mult),
        atk_damage: max(1, round(_r.atk_damage * _rar.mult * _star_mult)),
        defense: round(_r.defense * _rar.mult * _star_mult),
        atk_range: _r.atk_range,
        atk_speed: _r.atk_speed,
        move_speed: _r.move_speed,
        dodge: _r.dodge,
        aoe_radius: _r.aoe_radius,
        aoe_ratio: _r.aoe_ratio,
        heal_ratio: _r.heal_ratio
    };
}

/// @desc Compute gold sell refund for a hero
function scr_hero_get_sell_value(_hero) {
    var _rar = global.rarity_db[_hero.rarity];
    return round(_rar.sell_gold * (1 + (_hero.star - 1) * 0.5));
}

/// @desc Feed a rolled hero into an existing squad hero to grant EXP / stars
function scr_hero_absorb(_target_hero, _food_hero) {
    var _gain = global.rarity_db[_food_hero.rarity].absorb_val;
    if (_target_hero.role == _food_hero.role) {
        _gain = ceil(_gain * 1.5);
    }

    var _leveled_up = false;
    _target_hero.exp += _gain;
    while (_target_hero.exp >= _target_hero.exp_next) {
        _target_hero.exp -= _target_hero.exp_next;
        _target_hero.star += 1;
        _target_hero.exp_next = 2 + _target_hero.star * 2;
        _leveled_up = true;
    }

    scr_hero_recalc_stats(_target_hero);
    if (instance_exists(_target_hero.inst)) {
        scr_hero_apply_to_instance(_target_hero, _target_hero.inst);
        scr_vfx_add(_target_hero.inst.x, _target_hero.inst.y - 20, 48, global.ui.brass);
    }

    return {
        gained: _gain,
        leveled_up: _leveled_up,
        new_star: _target_hero.star
    };
}

/// @desc Push hero struct attributes onto a live obj_player_unit instance
function scr_hero_apply_to_instance(_hero, _inst) {
    var _r = global.role_db[_hero.role];
    var _rar = global.rarity_db[_hero.rarity];
    var _s = _hero.stats;

    with (_inst) {
        is_hero = true;
        hero_data = _hero;
        role = _hero.role;
        rarity = _hero.rarity;
        star = _hero.star;
        rarity_color = _rar.color;
        role_short = _r.short;

        spr_idle = _r.spr_idle;
        spr_attack = _r.spr_attack;
        sprite_index = _r.spr_idle;
        base_tint = _r.tint;
        image_blend = _r.tint;
        base_xscale = 1;
        image_xscale = 1;
        image_yscale = 1;

        max_hp = _s.max_hp;
        hp = _s.max_hp;
        atk_damage = _s.atk_damage;
        defense = _s.defense;
        atk_range = _s.atk_range;
        atk_speed = _s.atk_speed;
        move_speed = _s.move_speed;
        dodge = _s.dodge;
        aoe_radius = _s.aoe_radius;
        aoe_ratio = _s.aoe_ratio;
        heal_ratio = _s.heal_ratio;

        state = UNIT_STATE.IDLE;
        target = noone;
        is_healing_target = false;
        attack_timer = 0;
        image_alpha = 1;
    }
}

/// @desc Add an expanding ring VFX at world coordinates
function scr_vfx_add(_x, _y, _max_r, _col) {
    array_push(global.vfx_list, {
        x: _x,
        y: _y,
        r: 8,
        max_r: _max_r,
        col: _col,
        alpha: 0.9
    });
}
