/// @desc Initialize global role, rarity, enemy databases, config, localization, and shared state
function scr_game_data_init() {
    scr_ui_palette();
    scr_loc_init("en");
    scr_tactics_init();

    global.debug = debug_mode;
    global.game_state = GAME_STATE.PREP;
    global.sim_speed = 1;
    global.next_hero_uid = 1;
    global.vfx_list = [];

    global.cfg = {
        start_gold: 50,
        max_lives: 3,
        base_roll_cost: 10,
        roll_cost_step: 5,
        squad_cap_base: 4,
        squad_cap_milestones: [3, 6, 10, 14],
        victory_wave: 20,
        boss_fail_mode: "gameover",
        comeback_gold: 10,
        rescue_rolls_max: 2,
        pity_epic_threshold: 10,
        defense_k: 100,
        sim_speed_levels: [1, 2, 3],
        mana_gain_attack: 22,
        mana_gain_hurt: 8,
        slow_move_mult: 0.6,
        slow_cd_mult: 0.7,
        haste_cd_mult: 1.3,
        burn_tick_interval: 30,
        arena_min_x: 48,
        arena_max_x: 1318,
        arena_min_y: 175,
        arena_max_y: 545,
        assassin_target_max_x: 1260,
        shadow_step_offset_x: 24,
        shadow_step_min_x: 64,
        shadow_step_max_x: 1300,
        boss_ability_every_n: 3,
        boss_telegraph_ticks: 45,
        shield_cap_ratio: 0.6,
        heavy_armor_shield_cap_ratio: 0.75,
        max_vfx: 80,
        max_damage_text: 60,
        max_projectiles: 120,
        max_ring_vfx: 40
    };

    global.role_keys = ["warrior", "tank", "assassin", "mage", "archer", "support"];
    global.rarity_keys = ["common", "uncommon", "rare", "epic", "legendary", "mystic"];

    global.role_db = [
        {
            id: HERO_ROLE.WARRIOR,
            name: "Warrior",
            short: "War",
            skill_id: "cleave",
            frontline: true,
            spr_idle: spr_h_common_warrior_idle,
            spr_run: spr_h_common_warrior_run,
            spr_attack: spr_h_common_warrior_attack,
            tint: c_white,
            unit_radius: 22,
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
            skill_id: "bastion",
            frontline: true,
            spr_idle: spr_h_common_tank_idle,
            spr_run: spr_h_common_tank_run,
            spr_attack: spr_h_common_tank_attack,
            tint: c_white,
            unit_radius: 24,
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
            skill_id: "shadow_strike",
            frontline: true,
            spr_idle: spr_h_common_assassin_idle,
            spr_run: spr_h_common_assassin_run,
            spr_attack: spr_h_common_assassin_attack,
            tint: c_white,
            unit_radius: 20,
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
            skill_id: "arcane_nova",
            frontline: false,
            spr_idle: spr_h_common_mage_idle,
            spr_run: spr_h_common_mage_run,
            spr_attack: spr_h_common_mage_attack,
            tint: c_white,
            unit_radius: 20,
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
            skill_id: "volley",
            frontline: false,
            spr_idle: spr_h_common_archer_idle,
            spr_run: spr_h_common_archer_run,
            spr_attack: spr_h_common_archer_attack,
            tint: c_white,
            unit_radius: 20,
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
            skill_id: "blessing",
            frontline: false,
            spr_idle: spr_h_common_support_idle,
            spr_run: spr_h_common_support_run,
            spr_attack: spr_h_common_support_attack,
            tint: c_white,
            unit_radius: 20,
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

    // Direct sprite asset map for all 42 heroes (keeps assets preserved by option_remove_unused_assets)
    global.hero_sprite_db = {
        common_warrior:        { spr_idle: spr_h_common_warrior_idle,        spr_run: spr_h_common_warrior_run,        spr_attack: spr_h_common_warrior_attack },
        common_tank:           { spr_idle: spr_h_common_tank_idle,           spr_run: spr_h_common_tank_run,           spr_attack: spr_h_common_tank_attack },
        common_assassin:       { spr_idle: spr_h_common_assassin_idle,       spr_run: spr_h_common_assassin_run,       spr_attack: spr_h_common_assassin_attack },
        common_mage:           { spr_idle: spr_h_common_mage_idle,           spr_run: spr_h_common_mage_run,           spr_attack: spr_h_common_mage_attack },
        common_archer:         { spr_idle: spr_h_common_archer_idle,         spr_run: spr_h_common_archer_run,         spr_attack: spr_h_common_archer_attack },
        common_support:        { spr_idle: spr_h_common_support_idle,        spr_run: spr_h_common_support_run,        spr_attack: spr_h_common_support_attack },

        uncommon_warrior:      { spr_idle: spr_h_uncommon_warrior_idle,      spr_run: spr_h_uncommon_warrior_run,      spr_attack: spr_h_uncommon_warrior_attack },
        uncommon_tank:         { spr_idle: spr_h_uncommon_tank_idle,         spr_run: spr_h_uncommon_tank_run,         spr_attack: spr_h_uncommon_tank_attack },
        uncommon_assassin:     { spr_idle: spr_h_uncommon_assassin_idle,     spr_run: spr_h_uncommon_assassin_run,     spr_attack: spr_h_uncommon_assassin_attack },
        uncommon_mage:         { spr_idle: spr_h_uncommon_mage_idle,         spr_run: spr_h_uncommon_mage_run,         spr_attack: spr_h_uncommon_mage_attack },
        uncommon_archer:       { spr_idle: spr_h_uncommon_archer_idle,       spr_run: spr_h_uncommon_archer_run,       spr_attack: spr_h_uncommon_archer_attack },
        uncommon_support:      { spr_idle: spr_h_uncommon_support_idle,      spr_run: spr_h_uncommon_support_run,      spr_attack: spr_h_uncommon_support_attack },

        rare_warrior:          { spr_idle: spr_h_rare_warrior_idle,          spr_run: spr_h_rare_warrior_run,          spr_attack: spr_h_rare_warrior_attack },
        rare_tank:             { spr_idle: spr_h_rare_tank_idle,             spr_run: spr_h_rare_tank_run,             spr_attack: spr_h_rare_tank_attack },
        rare_assassin:         { spr_idle: spr_h_rare_assassin_idle,         spr_run: spr_h_rare_assassin_run,         spr_attack: spr_h_rare_assassin_attack },
        rare_mage:             { spr_idle: spr_h_rare_mage_idle,             spr_run: spr_h_rare_mage_run,             spr_attack: spr_h_rare_mage_attack },
        rare_archer:           { spr_idle: spr_h_rare_archer_idle,           spr_run: spr_h_rare_archer_run,           spr_attack: spr_h_rare_archer_attack },
        rare_support:          { spr_idle: spr_h_rare_support_idle,          spr_run: spr_h_rare_support_run,          spr_attack: spr_h_rare_support_attack },

        epic_warrior:          { spr_idle: spr_h_epic_warrior_idle,          spr_run: spr_h_epic_warrior_run,          spr_attack: spr_h_epic_warrior_attack },
        epic_tank:             { spr_idle: spr_h_epic_tank_idle,             spr_run: spr_h_epic_tank_run,             spr_attack: spr_h_epic_tank_attack },
        epic_assassin:         { spr_idle: spr_h_epic_assassin_idle,         spr_run: spr_h_epic_assassin_run,         spr_attack: spr_h_epic_assassin_attack },
        epic_mage:             { spr_idle: spr_h_epic_mage_idle,             spr_run: spr_h_epic_mage_run,             spr_attack: spr_h_epic_mage_attack },
        epic_archer:           { spr_idle: spr_h_epic_archer_idle,           spr_run: spr_h_epic_archer_run,           spr_attack: spr_h_epic_archer_attack },
        epic_support:          { spr_idle: spr_h_epic_support_idle,          spr_run: spr_h_epic_support_run,          spr_attack: spr_h_epic_support_attack },

        legendary_warrior:     { spr_idle: spr_h_legendary_warrior_idle,     spr_run: spr_h_legendary_warrior_run,     spr_attack: spr_h_legendary_warrior_attack },
        legendary_tank:        { spr_idle: spr_h_legendary_tank_idle,        spr_run: spr_h_legendary_tank_run,        spr_attack: spr_h_legendary_tank_attack },
        legendary_assassin:    { spr_idle: spr_h_legendary_assassin_idle,    spr_run: spr_h_legendary_assassin_run,    spr_attack: spr_h_legendary_assassin_attack },
        legendary_mage:        { spr_idle: spr_h_legendary_mage_idle,        spr_run: spr_h_legendary_mage_run,        spr_attack: spr_h_legendary_mage_attack },
        legendary_archer:      { spr_idle: spr_h_legendary_archer_idle,      spr_run: spr_h_legendary_archer_run,      spr_attack: spr_h_legendary_archer_attack },
        legendary_support:     { spr_idle: spr_h_legendary_support_idle,     spr_run: spr_h_legendary_support_run,     spr_attack: spr_h_legendary_support_attack },

        mystic_warrior:        { spr_idle: spr_h_mystic_warrior_idle,        spr_run: spr_h_mystic_warrior_run,        spr_attack: spr_h_mystic_warrior_attack },
        mystic_tank:           { spr_idle: spr_h_mystic_tank_idle,           spr_run: spr_h_mystic_tank_run,           spr_attack: spr_h_mystic_tank_attack },
        mystic_assassin:       { spr_idle: spr_h_mystic_assassin_idle,       spr_run: spr_h_mystic_assassin_run,       spr_attack: spr_h_mystic_assassin_attack },
        mystic_mage:           { spr_idle: spr_h_mystic_mage_idle,           spr_run: spr_h_mystic_mage_run,           spr_attack: spr_h_mystic_mage_attack },
        mystic_archer:         { spr_idle: spr_h_mystic_archer_idle,         spr_run: spr_h_mystic_archer_run,         spr_attack: spr_h_mystic_archer_attack },
        mystic_support:        { spr_idle: spr_h_mystic_support_idle,        spr_run: spr_h_mystic_support_run,        spr_attack: spr_h_mystic_support_attack },

        epic_knight:           { spr_idle: spr_h_epic_knight_idle,           spr_run: spr_h_epic_knight_run,           spr_attack: spr_h_epic_knight_attack },
        legendary_knight:      { spr_idle: spr_h_legendary_knight_idle,      spr_run: spr_h_legendary_knight_run,      spr_attack: spr_h_legendary_knight_attack },
        epic_heavy_armor:      { spr_idle: spr_h_epic_heavy_armor_idle,      spr_run: spr_h_epic_heavy_armor_run,      spr_attack: spr_h_epic_heavy_armor_attack },
        legendary_heavy_armor: { spr_idle: spr_h_legendary_heavy_armor_idle, spr_run: spr_h_legendary_heavy_armor_run, spr_attack: spr_h_legendary_heavy_armor_attack },
        epic_mercenary:        { spr_idle: spr_h_epic_mercenary_idle,        spr_run: spr_h_epic_mercenary_run,        spr_attack: spr_h_epic_mercenary_attack },
        legendary_mercenary:   { spr_idle: spr_h_legendary_mercenary_idle,   spr_run: spr_h_legendary_mercenary_run,   spr_attack: spr_h_legendary_mercenary_attack }
    };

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

    global.enemy_db = {
        orc: {
            obj: obj_e_orc_sworld,
            name: "Orc",
            use_shape_render: false,
            shape_style: "",
            proj_type: "",
            boss_ability: "",
            summon_count: 0,
            boss_dmg_mult: 1.0,
            boss_telegraph_radius: 120,
            boss_summon_count: 0,
            max_hp: 110,
            atk_damage: 24,
            defense: 5,
            atk_range: 16,
            atk_speed: 110,
            move_speed: 5.0,
            dodge: 2,
            unit_radius: 22,
            base_xscale: 1.0,
            base_yscale: 1.0
        },
        snake: {
            obj: obj_e_dark_snake,
            name: "Snake",
            use_shape_render: false,
            shape_style: "",
            proj_type: "",
            boss_ability: "",
            summon_count: 0,
            boss_dmg_mult: 1.0,
            boss_telegraph_radius: 120,
            boss_summon_count: 0,
            max_hp: 35,
            atk_damage: 10,
            defense: 4,
            atk_range: 14,
            atk_speed: 90,
            move_speed: 7.0,
            dodge: 6,
            unit_radius: 14,
            base_xscale: 0.4,
            base_yscale: 0.4
        },
        summoner: {
            obj: obj_e_dark_sm,
            name: "Summoner",
            use_shape_render: false,
            shape_style: "",
            proj_type: "dark_bolt",
            boss_ability: "",
            summon_count: 2,
            boss_dmg_mult: 1.0,
            boss_telegraph_radius: 120,
            boss_summon_count: 0,
            max_hp: 180,
            atk_damage: 18,
            defense: 7,
            atk_range: 160,
            atk_speed: 240,
            move_speed: 4.5,
            dodge: 2,
            unit_radius: 22,
            base_xscale: 1.0,
            base_yscale: 1.0
        },
        archer: {
            obj: obj_enemy_unit,
            name: "Archer",
            use_shape_render: true,
            shape_style: "goblin_archer",
            proj_type: "arrow",
            boss_ability: "",
            summon_count: 0,
            boss_dmg_mult: 1.0,
            boss_telegraph_radius: 120,
            boss_summon_count: 0,
            max_hp: 65,
            atk_damage: 16,
            defense: 3,
            atk_range: 210,
            atk_speed: 105,
            move_speed: 4.8,
            dodge: 8,
            unit_radius: 18,
            base_xscale: 1.0,
            base_yscale: 1.0
        },
        brute: {
            obj: obj_enemy_unit,
            name: "Brute",
            use_shape_render: true,
            shape_style: "orc_brute",
            proj_type: "",
            boss_ability: "",
            summon_count: 0,
            boss_dmg_mult: 1.0,
            boss_telegraph_radius: 120,
            boss_summon_count: 0,
            max_hp: 210,
            atk_damage: 20,
            defense: 28,
            atk_range: 18,
            atk_speed: 135,
            move_speed: 3.4,
            dodge: 0,
            unit_radius: 26,
            base_xscale: 1.0,
            base_yscale: 1.0
        },
        boss_warlord: {
            obj: obj_enemy_unit,
            name: "Warlord",
            use_shape_render: true,
            shape_style: "boss_warlord",
            proj_type: "",
            boss_ability: "warlord_slam",
            summon_count: 0,
            boss_dmg_mult: 1.6,
            boss_telegraph_radius: 120,
            boss_summon_count: 0,
            max_hp: 420,
            atk_damage: 34,
            defense: 18,
            atk_range: 26,
            atk_speed: 115,
            move_speed: 3.8,
            dodge: 4,
            unit_radius: 34,
            base_xscale: 1.0,
            base_yscale: 1.0
        },
        boss_dread: {
            obj: obj_enemy_unit,
            name: "Overlord",
            use_shape_render: true,
            shape_style: "boss_dread",
            proj_type: "dark_bolt",
            boss_ability: "dread_nova",
            summon_count: 0,
            boss_dmg_mult: 1.45,
            boss_telegraph_radius: 145,
            boss_summon_count: 2,
            max_hp: 380,
            atk_damage: 30,
            defense: 12,
            atk_range: 190,
            atk_speed: 130,
            move_speed: 3.6,
            dodge: 6,
            unit_radius: 34,
            base_xscale: 1.0,
            base_yscale: 1.0
        }
    };
}

/// @desc Create a new hero data struct (expandable with variants/skills/buffs/debuffs)
function scr_hero_create(_role, _rarity) {
    var _hero = {
        uid: global.next_hero_uid++,
        role: _role,
        rarity: _rarity,
        variant: "",
        star: 1,
        exp: 0,
        exp_next: 3,
        home_x: 350,
        home_y: 360,
        inst: noone,
        stats: {},
        skills: [],
        buffs: [],
        debuffs: [],
        combat_stats: {
            dmg_dealt: 0,
            dmg_taken: 0,
            healing: 0,
            kills: 0,
            skill_casts: 0
        }
    };
    scr_hero_recalc_stats(_hero);
    return _hero;
}

/// @desc Recalculate scaled stats from role, rarity, star level, and ascended variant
function scr_hero_recalc_stats(_hero) {
    var _r = global.role_db[_hero.role];
    var _rar = global.rarity_db[_hero.rarity];
    var _star_mult = 1 + (_hero.star - 1) * 0.25;

    var _hp_m = 1.0;
    var _atk_m = 1.0;
    var _def_m = 1.0;
    var _dodge_b = 0;

    if (_hero.variant != "" && variable_global_exists("variant_db") && variable_struct_exists(global.variant_db, _hero.variant)) {
        var _vb = global.variant_db[$ _hero.variant];
        _hp_m = _vb.hp_mult;
        _atk_m = _vb.atk_mult;
        _def_m = _vb.def_mult;
        _dodge_b = _vb.dodge_bonus;
    }

    _hero.stats = {
        max_hp: round(_r.max_hp * _rar.mult * _star_mult * _hp_m),
        atk_damage: max(1, round(_r.atk_damage * _rar.mult * _star_mult * _atk_m)),
        defense: round(_r.defense * _rar.mult * _star_mult * _def_m),
        atk_range: _r.atk_range,
        atk_speed: _r.atk_speed,
        move_speed: _r.move_speed,
        dodge: _r.dodge + _dodge_b,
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

/// @desc Resolve sprite bundle { spr_idle, spr_run, spr_attack } for a hero by rarity, role, and variant
function scr_hero_get_sprites(_hero) {
    var _rar_key = global.rarity_keys[_hero.rarity];
    var _role_key = global.role_keys[_hero.role];

    if (_hero.variant != "") {
        var _vkey = _rar_key + "_" + _hero.variant;
        if (variable_struct_exists(global.hero_sprite_db, _vkey)) {
            return global.hero_sprite_db[$ _vkey];
        }
    }

    var _tkey = _rar_key + "_" + _role_key;
    if (variable_struct_exists(global.hero_sprite_db, _tkey)) {
        return global.hero_sprite_db[$ _tkey];
    }

    return global.role_db[_hero.role];
}

/// @desc Return display name (accounting for ascended fighter variants)
function scr_hero_get_display_name(_hero) {
    if (_hero.variant == "knight") return "Knight";
    if (_hero.variant == "heavy_armor") return "Heavy Armor";
    if (_hero.variant == "mercenary") return "Mercenary";
    return global.role_db[_hero.role].name;
}

/// @desc Ascend Epic/Legendary frontline heroes into their Variant form upon reaching 3*
function scr_hero_check_ascend(_hero) {
    if (_hero.star >= 3 && _hero.variant == "" && (_hero.rarity == HERO_RARITY.EPIC || _hero.rarity == HERO_RARITY.LEGENDARY)) {
        if (_hero.role == HERO_ROLE.WARRIOR) {
            _hero.variant = "knight";
            return true;
        }
        if (_hero.role == HERO_ROLE.TANK) {
            _hero.variant = "heavy_armor";
            return true;
        }
        if (_hero.role == HERO_ROLE.ASSASSIN) {
            _hero.variant = "mercenary";
            return true;
        }
    }
    return false;
}

/// @desc Compute EXP gained when feeding _food_hero into _target_hero (preserves invested stars)
function scr_hero_get_feed_exp(_target_hero, _food_hero) {
    var _base = global.rarity_db[_food_hero.rarity].absorb_val;
    var _gain = (_food_hero.star > 1) ? (_base * _food_hero.star + floor(_food_hero.exp * 0.5)) : _base;
    if (_target_hero.role == _food_hero.role) {
        _gain = ceil(_gain * 1.5);
    }
    return max(1, _gain);
}

/// @desc Feed a rolled or swapped hero into an existing squad hero to grant EXP / stars / variant ascend
function scr_hero_absorb(_target_hero, _food_hero) {
    var _gain = scr_hero_get_feed_exp(_target_hero, _food_hero);

    var _leveled_up = false;
    _target_hero.exp += _gain;
    while (_target_hero.exp >= _target_hero.exp_next) {
        _target_hero.exp -= _target_hero.exp_next;
        _target_hero.star += 1;
        _target_hero.exp_next = 2 + _target_hero.star * 2;
        _leveled_up = true;
    }

    var _ascended = scr_hero_check_ascend(_target_hero);

    scr_hero_recalc_stats(_target_hero);
    if (instance_exists(_target_hero.inst)) {
        scr_hero_apply_to_instance(_target_hero, _target_hero.inst);
        scr_vfx_add(_target_hero.inst.x, _target_hero.inst.y - 20, _ascended ? 64 : 48, global.ui.brass);
    }

    return {
        gained: _gain,
        leveled_up: _leveled_up,
        ascended: _ascended,
        new_star: _target_hero.star
    };
}

/// @desc Push hero struct attributes (and team Synergy/Relic modifiers) onto a live obj_player_unit instance
function scr_hero_apply_to_instance(_hero, _inst, _team_mods = undefined) {
    var _r = global.role_db[_hero.role];
    var _rar = global.rarity_db[_hero.rarity];
    var _sp = scr_hero_get_sprites(_hero);
    var _s = _hero.stats;
    var _sk = global.skill_db[$ _r.skill_id];

    with (_inst) {
        is_hero = true;
        hero_data = _hero;
        role = _hero.role;
        rarity = _hero.rarity;
        variant = _hero.variant;
        skill_id = _r.skill_id;
        star = _hero.star;
        rarity_color = _rar.color;
        role_short = _r.short;

        spr_idle = _sp.spr_idle;
        spr_run = _sp.spr_run;
        spr_attack = _sp.spr_attack;
        sprite_index = _sp.spr_idle;
        base_tint = c_white;
        image_blend = c_white;
        base_xscale = 1;
        base_yscale = 1;
        image_xscale = 1;
        image_yscale = 1;
        unit_radius = _r.unit_radius;

        max_hp = _s.max_hp;
        atk_damage = _s.atk_damage;
        defense = _s.defense;
        atk_range = _s.atk_range;
        atk_speed = _s.atk_speed;
        move_speed = _s.move_speed;
        dodge = _s.dodge;
        aoe_radius = _s.aoe_radius;
        aoe_ratio = _s.aoe_ratio;
        heal_ratio = _s.heal_ratio;

        max_mana = _sk.max_mana;
        mana = 0;
        mana_gain_mult = 1.0;
        shield = 0;
        var _sh_cap = variable_global_exists("cfg") ? global.cfg.shield_cap_ratio : 0.6;
        max_shield = round(max_hp * _sh_cap);
        reflect_ratio = (variant == "heavy_armor" && variable_global_exists("variant_db")) ? global.variant_db.heavy_armor.reflect_ratio : 0;
        lifesteal = 0;
        crit_chance = 0;
        crit_mult = 1.6;

        if (_team_mods != undefined) {
            max_hp = max(1, round(max_hp * _team_mods.team_hp_mult));
            var _w_mult = (role == HERO_ROLE.WARRIOR) ? _team_mods.warrior_atk_mult : 1.0;
            atk_damage = max(1, round(atk_damage * _team_mods.team_atk_mult * _w_mult));
            defense += _team_mods.team_def_flat;

            if (role == HERO_ROLE.MAGE) {
                aoe_radius = round(aoe_radius * _team_mods.mage_aoe_mult);
            }
            if (role == HERO_ROLE.ASSASSIN || role == HERO_ROLE.ARCHER) {
                atk_speed = max(16, round(atk_speed / _team_mods.swift_atk_spd_mult));
                crit_chance = _team_mods.swift_crit_chance;
            }

            lifesteal = _team_mods.team_lifesteal + ((role == HERO_ROLE.WARRIOR) ? _team_mods.warrior_lifesteal : 0);
            mana_gain_mult = _team_mods.mana_gain_mult;
            mana = round(max_mana * _team_mods.start_mana_pct);
            shield = round(max_hp * _team_mods.start_shield_pct);
            max_shield = max(shield, round(max_hp * _sh_cap));
        }

        hp = max_hp;

        // Reset runtime combat status flags cleanly
        state = UNIT_STATE.IDLE;
        target = noone;
        is_healing_target = false;
        attack_timer = 0;
        taunt_target = noone;
        taunt_timer = 0;
        slow_timer = 0;
        burn_timer = 0;
        burn_tick = 0;
        burn_dmg = 0;
        haste_timer = 0;
        image_alpha = 1;
    }
}

/// @desc Add an expanding ring VFX at world coordinates
function scr_vfx_add(_x, _y, _max_r, _col) {
    var _cap = variable_global_exists("cfg") ? global.cfg.max_ring_vfx : 40;
    if (array_length(global.vfx_list) >= _cap) {
        array_delete(global.vfx_list, 0, 1);
    }
    array_push(global.vfx_list, {
        x: _x,
        y: _y,
        r: 8,
        max_r: _max_r,
        col: _col,
        alpha: 0.9
    });
}
