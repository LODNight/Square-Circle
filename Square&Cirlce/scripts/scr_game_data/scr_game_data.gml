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
        max_ring_vfx: 40,
        level_max: 9,
        exp_to_next_base: 2,
        level_stat_step: 0.05,
        awaken_levels: [3, 6, 9],
        awaken_options: 3,
        awaken_tier_scale: [1.0, 1.5, 2.0],
        feed_refund_ratio: 0.5,
        feed_same_role_mult: 1.5,
        sell_level_step: 0.10,
        variant_rarities: [HERO_RARITY.EPIC, HERO_RARITY.LEGENDARY]
    };

    scr_upgrade_db_init();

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

/// @desc Build data-driven Awakening upgrade database (Generic x3 tiers, 18 Role, 3 Ascend, Fallback)
function scr_upgrade_db_init() {
    global.upgrade_db = {};
    global.upgrade_list = [];

    var _reg = function(_entry) {
        global.upgrade_db[$ _entry.id] = _entry;
        array_push(global.upgrade_list, _entry);
    };

    // 1. Generic upgrades (6 types x 3 tiers scaled by global.cfg.awaken_tier_scale)
    var _scales = global.cfg.awaken_tier_scale;
    var _gen_templates = [
        { slug: "atk",  name_base: "upgrade_gen_atk_name",  desc_base: "upgrade_gen_atk_desc",  key: "atk_pct",       val: 0.12 },
        { slug: "hp",   name_base: "upgrade_gen_hp_name",   desc_base: "upgrade_gen_hp_desc",   key: "hp_pct",        val: 0.15 },
        { slug: "spd",  name_base: "upgrade_gen_spd_name",  desc_base: "upgrade_gen_spd_desc",  key: "atk_speed_pct", val: 0.10 },
        { slug: "vamp", name_base: "upgrade_gen_vamp_name", desc_base: "upgrade_gen_vamp_desc", key: "lifesteal",     val: 0.08 },
        { slug: "mana", name_base: "upgrade_gen_mana_name", desc_base: "upgrade_gen_mana_desc", key: "mana_gain_pct", val: 0.15 },
        { slug: "def",  name_base: "upgrade_gen_def_name",  desc_base: "upgrade_gen_def_desc",  key: "def_pct",       val: 0.12 }
    ];

    for (var t = 1; t <= 3; t++) {
        var _sc = _scales[t - 1];
        for (var g = 0; g < array_length(_gen_templates); g++) {
            var _tpl = _gen_templates[g];
            var _mods = {};
            _mods[$ _tpl.key] = _tpl.val * _sc;
            _reg({
                id: "up_gen_t" + string(t) + "_" + _tpl.slug,
                role: "generic",
                tier: t,
                name_key: _tpl.name_base,
                desc_key: _tpl.desc_base,
                desc_val: round(_tpl.val * _sc * 1000) / 10,
                requires: "",
                mods: _mods,
                special: ""
            });
        }
    }

    // 2. Role-specific upgrades (6 roles x 3 tiers = 18)
    // Warrior
    _reg({ id: "up_warrior_t1_wide_arc", role: "warrior", tier: 1, name_key: "up_warrior_t1_wide_arc_name", desc_key: "up_warrior_t1_wide_arc_desc", desc_val: 0, requires: "", mods: { skill_radius_pct: 0.25 }, special: "" });
    _reg({ id: "up_warrior_t2_berserker", role: "warrior", tier: 2, name_key: "up_warrior_t2_berserker_name", desc_key: "up_warrior_t2_berserker_desc", desc_val: 0, requires: "", mods: { atk_pct: 0.25, hp_pct: -0.10 }, special: "" });
    _reg({ id: "up_warrior_t3_twin_cleave", role: "warrior", tier: 3, name_key: "up_warrior_t3_twin_cleave_name", desc_key: "up_warrior_t3_twin_cleave_desc", desc_val: 0, requires: "", mods: {}, special: "twin_cleave" });

    // Tank
    _reg({ id: "up_tank_t1_bulwark", role: "tank", tier: 1, name_key: "up_tank_t1_bulwark_name", desc_key: "up_tank_t1_bulwark_desc", desc_val: 0, requires: "", mods: { shield_pct: 0.10 }, special: "" });
    _reg({ id: "up_tank_t2_provoke", role: "tank", tier: 2, name_key: "up_tank_t2_provoke_name", desc_key: "up_tank_t2_provoke_desc", desc_val: 0, requires: "", mods: { taunt_dur_pct: 0.30, taunt_def_flat: 10 }, special: "" });
    _reg({ id: "up_tank_t3_retaliation", role: "tank", tier: 3, name_key: "up_tank_t3_retaliation_name", desc_key: "up_tank_t3_retaliation_desc", desc_val: 0, requires: "", mods: { reflect_pct: 0.15 }, special: "retaliation" });

    // Assassin
    _reg({ id: "up_assassin_t1_lethal_edge", role: "assassin", tier: 1, name_key: "up_assassin_t1_lethal_edge_name", desc_key: "up_assassin_t1_lethal_edge_desc", desc_val: 0, requires: "", mods: { crit: 0.15 }, special: "" });
    _reg({ id: "up_assassin_t2_afterimage", role: "assassin", tier: 2, name_key: "up_assassin_t2_afterimage_name", desc_key: "up_assassin_t2_afterimage_desc", desc_val: 0, requires: "", mods: { dodge: 10, mana_cost_flat: -10 }, special: "" });
    _reg({ id: "up_assassin_t3_reaper", role: "assassin", tier: 3, name_key: "up_assassin_t3_reaper_name", desc_key: "up_assassin_t3_reaper_desc", desc_val: 0, requires: "", mods: { mana_on_kill: 35, heal_on_kill_pct: 0.15 }, special: "" });

    // Mage
    _reg({ id: "up_mage_t1_wide_nova", role: "mage", tier: 1, name_key: "up_mage_t1_wide_nova_name", desc_key: "up_mage_t1_wide_nova_desc", desc_val: 0, requires: "", mods: { skill_radius_pct: 0.20 }, special: "" });
    _reg({ id: "up_mage_t2_searing", role: "mage", tier: 2, name_key: "up_mage_t2_searing_name", desc_key: "up_mage_t2_searing_desc", desc_val: 0, requires: "", mods: { burn_dmg_pct: 0.40, burn_dur_add: 60 }, special: "" });
    _reg({ id: "up_mage_t3_overload", role: "mage", tier: 3, name_key: "up_mage_t3_overload_name", desc_key: "up_mage_t3_overload_desc", desc_val: 0, requires: "", mods: { skill_dmg_pct: 0.25, max_mana_pct: 0.15 }, special: "" });

    // Archer
    _reg({ id: "up_archer_t1_piercing_tips", role: "archer", tier: 1, name_key: "up_archer_t1_piercing_tips_name", desc_key: "up_archer_t1_piercing_tips_desc", desc_val: 0, requires: "", mods: { armor_pierce: 0.15 }, special: "" });
    _reg({ id: "up_archer_t2_extra_arrows", role: "archer", tier: 2, name_key: "up_archer_t2_extra_arrows_name", desc_key: "up_archer_t2_extra_arrows_desc", desc_val: 0, requires: "", mods: { extra_targets: 2 }, special: "" });
    _reg({ id: "up_archer_t3_hunters_mark", role: "archer", tier: 3, name_key: "up_archer_t3_hunters_mark_name", desc_key: "up_archer_t3_hunters_mark_desc", desc_val: 0, requires: "", mods: {}, special: "hunters_mark" });

    // Support
    _reg({ id: "up_support_t1_gentle_light", role: "support", tier: 1, name_key: "up_support_t1_gentle_light_name", desc_key: "up_support_t1_gentle_light_desc", desc_val: 0, requires: "", mods: { heal_pct: 0.20 }, special: "" });
    _reg({ id: "up_support_t2_wide_hymn", role: "support", tier: 2, name_key: "up_support_t2_wide_hymn_name", desc_key: "up_support_t2_wide_hymn_desc", desc_val: 0, requires: "", mods: { extra_targets: 1, skill_radius_pct: 0.20 }, special: "" });
    _reg({ id: "up_support_t3_aegis_hymn", role: "support", tier: 3, name_key: "up_support_t3_aegis_hymn_name", desc_key: "up_support_t3_aegis_hymn_desc", desc_val: 0, requires: "", mods: { ally_shield_pct: 0.15 }, special: "" });

    // 3. Variant Ascend upgrades at Tier 2 (Epic/Legendary frontline only)
    _reg({ id: "up_warrior_t2_ascend_knight", role: "warrior", tier: 2, name_key: "up_warrior_t2_ascend_knight_name", desc_key: "up_warrior_t2_ascend_knight_desc", desc_val: 0, requires: "can_ascend", mods: {}, special: "ascend_knight" });
    _reg({ id: "up_tank_t2_ascend_heavy_armor", role: "tank", tier: 2, name_key: "up_tank_t2_ascend_heavy_armor_name", desc_key: "up_tank_t2_ascend_heavy_armor_desc", desc_val: 0, requires: "can_ascend", mods: {}, special: "ascend_heavy_armor" });
    _reg({ id: "up_assassin_t2_ascend_mercenary", role: "assassin", tier: 2, name_key: "up_assassin_t2_ascend_mercenary_name", desc_key: "up_assassin_t2_ascend_mercenary_desc", desc_val: 0, requires: "can_ascend", mods: {}, special: "ascend_mercenary" });

    // 4. Fallback upgrade if pool is exhausted
    global.upgrade_db[$ "up_fallback_atk"] = {
        id: "up_fallback_atk",
        role: "generic",
        tier: 0,
        name_key: "up_fallback_atk_name",
        desc_key: "up_fallback_atk_desc",
        desc_val: 10,
        requires: "",
        mods: { atk_pct: 0.10 },
        special: ""
    };
}

/// @desc EXP required to advance from _lv to _lv + 1 (0 if at level_max)
function scr_hero_exp_to_next(_lv) {
    if (_lv >= global.cfg.level_max) return 0;
    return global.cfg.exp_to_next_base + _lv;
}

/// @desc Build zeroed default modifier struct for hero Awakening picks
function scr_hero_default_mods() {
    return {
        atk_pct: 0,
        hp_pct: 0,
        def_pct: 0,
        atk_speed_pct: 0,
        lifesteal: 0,
        crit: 0,
        crit_mult: 0,
        dodge: 0,
        move_pct: 0,
        mana_gain_pct: 0,
        mana_on_kill: 0,
        heal_on_kill_pct: 0,
        mana_cost_flat: 0,
        max_mana_pct: 0,
        armor_pierce: 0,
        shield_pct: 0,
        ally_shield_pct: 0,
        skill_radius_pct: 0,
        skill_dmg_pct: 0,
        taunt_dur_pct: 0,
        taunt_def_flat: 0,
        heal_pct: 0,
        burn_dmg_pct: 0,
        burn_dur_add: 0,
        extra_targets: 0,
        survive_once_heal_pct: 0,
        low_hp_atk_pct: 0,
        reflect_pct: 0,
        twin_cleave: false,
        retaliation: false,
        hunters_mark: false
    };
}

/// @desc Rebuild cached hero.mods struct from hero.picks
function scr_hero_rebuild_mods(_hero) {
    var _m = scr_hero_default_mods();
    if (is_array(_hero.picks)) {
        for (var i = 0; i < array_length(_hero.picks); i++) {
            var _uid = _hero.picks[i];
            if (!variable_struct_exists(global.upgrade_db, _uid)) continue;
            var _u = global.upgrade_db[$ _uid];
            if (is_struct(_u.mods)) {
                var _keys = variable_struct_get_names(_u.mods);
                for (var k = 0; k < array_length(_keys); k++) {
                    var _kn = _keys[k];
                    if (variable_struct_exists(_m, _kn)) {
                        _m[$ _kn] += _u.mods[$ _kn];
                    }
                }
            }
            if (_u.special == "twin_cleave") _m.twin_cleave = true;
            else if (_u.special == "retaliation") _m.retaliation = true;
            else if (_u.special == "hunters_mark") _m.hunters_mark = true;
        }
    }
    _hero.mods = _m;
}

/// @desc Create a new hero data struct (Schema v2: Level 1..9 + Awakening)
function scr_hero_create(_role, _rarity) {
    var _hero = {
        schema_version: 2,
        uid: global.next_hero_uid++,
        role: _role,
        rarity: _rarity,
        variant: "",
        lv: 1,
        exp: 0,
        exp_next: scr_hero_exp_to_next(1),
        exp_total: 0,
        picks: [],
        pending_picks: 0,
        mods: scr_hero_default_mods(),
        home_x: 350,
        home_y: 360,
        inst: noone,
        stats: {},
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

/// @desc Recalculate scaled hero stats in canonical order (Section 5.4):
///   1. base_role * rarity.mult * level_mult (HP, ATK, DEF only)
///   2. * variant_mult (if ascended)
///   3. * (1 + sum_pct_from_picks)
///   4. + flat_from_picks (Relic & Synergy applied in scr_hero_apply_to_instance)
///   5. single round() at the end
function scr_hero_recalc_stats(_hero) {
    var _r = global.role_db[_hero.role];
    var _rar = global.rarity_db[_hero.rarity];
    var _lv_mult = 1 + (_hero.lv - 1) * global.cfg.level_stat_step;
    var _m = is_struct(_hero.mods) ? _hero.mods : scr_hero_default_mods();

    var _hp_v = 1.0;
    var _atk_v = 1.0;
    var _def_v = 1.0;
    var _dodge_v = 0;

    if (_hero.variant != "" && variable_global_exists("variant_db") && variable_struct_exists(global.variant_db, _hero.variant)) {
        var _vb = global.variant_db[$ _hero.variant];
        _hp_v = _vb.hp_mult;
        _atk_v = _vb.atk_mult;
        _def_v = _vb.def_mult;
        _dodge_v = _vb.dodge_bonus;
    }

    var _hp_final = max(1, round(_r.max_hp * _rar.mult * _lv_mult * _hp_v * (1 + _m.hp_pct)));
    var _atk_final = max(1, round(_r.atk_damage * _rar.mult * _lv_mult * _atk_v * (1 + _m.atk_pct)));
    var _def_final = max(0, round(_r.defense * _rar.mult * _lv_mult * _def_v * (1 + _m.def_pct)));
    var _cd_final = max(12, round(_r.atk_speed / max(0.25, 1 + _m.atk_speed_pct)));
    var _move_final = _r.move_speed * (1 + _m.move_pct);
    var _dodge_final = clamp(_r.dodge + _dodge_v + _m.dodge, 0, 75);

    _hero.stats = {
        max_hp: _hp_final,
        atk_damage: _atk_final,
        defense: _def_final,
        atk_range: _r.atk_range,
        atk_speed: _cd_final,
        move_speed: _move_final,
        dodge: _dodge_final,
        aoe_radius: _r.aoe_radius,
        aoe_ratio: _r.aoe_ratio,
        heal_ratio: _r.heal_ratio
    };
}

/// @desc Compute gold sell refund for a hero (Section 5.4)
function scr_hero_get_sell_value(_hero) {
    var _rar = global.rarity_db[_hero.rarity];
    return round(_rar.sell_gold * (1 + (_hero.lv - 1) * global.cfg.sell_level_step));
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

/// @desc Check whether a hero is eligible for a Variant Ascend branch (Epic/Legendary frontline, not yet ascended)
function scr_hero_can_ascend(_hero) {
    if (_hero.variant != "") return false;
    var _role_ok = (_hero.role == HERO_ROLE.WARRIOR || _hero.role == HERO_ROLE.TANK || _hero.role == HERO_ROLE.ASSASSIN);
    if (!_role_ok) return false;

    var _vr = global.cfg.variant_rarities;
    for (var i = 0; i < array_length(_vr); i++) {
        if (_hero.rarity == _vr[i]) return true;
    }
    return false;
}

/// @desc Compute EXP gained when feeding _food_hero into _target_hero (Section 5.4)
function scr_hero_get_feed_exp(_target_hero, _food_hero) {
    var _base = global.rarity_db[_food_hero.rarity].absorb_val;
    var _invested = variable_struct_exists(_food_hero, "exp_total") ? _food_hero.exp_total : 0;
    var _gain = _base + floor(_invested * global.cfg.feed_refund_ratio);
    if (_target_hero.role == _food_hero.role) {
        _gain = ceil(_gain * global.cfg.feed_same_role_mult);
    }
    return max(1, _gain);
}

/// @desc Add EXP to a hero, leveling up to level_max and queuing Awakening picks at awaken_levels
function scr_hero_add_exp(_hero, _amount) {
    var _max_lv = global.cfg.level_max;
    if (_hero.lv >= _max_lv || _amount <= 0) {
        return {
            gained: 0,
            leveled_up: false,
            levels_gained: 0,
            picks_gained: 0,
            new_lv: _hero.lv,
            overflow: max(0, _amount)
        };
    }

    var _start_lv = _hero.lv;
    var _picks_gained = 0;
    var _aw_lvs = global.cfg.awaken_levels;

    _hero.exp += _amount;
    _hero.exp_total += _amount;

    while (_hero.lv < _max_lv && _hero.exp >= _hero.exp_next) {
        _hero.exp -= _hero.exp_next;
        _hero.lv += 1;
        _hero.exp_next = scr_hero_exp_to_next(_hero.lv);
        for (var a = 0; a < array_length(_aw_lvs); a++) {
            if (_hero.lv == _aw_lvs[a]) {
                _hero.pending_picks += 1;
                _picks_gained += 1;
            }
        }
    }

    var _overflow = 0;
    if (_hero.lv >= _max_lv) {
        _overflow = _hero.exp;
        _hero.exp = 0;
        _hero.exp_next = 0;
    }

    scr_hero_recalc_stats(_hero);
    if (instance_exists(_hero.inst)) {
        scr_hero_apply_to_instance(_hero, _hero.inst);
        scr_vfx_add(_hero.inst.x, _hero.inst.y - 20, (_picks_gained > 0) ? 64 : 48, global.ui.brass);
    }

    return {
        gained: _amount,
        leveled_up: (_hero.lv > _start_lv),
        levels_gained: (_hero.lv - _start_lv),
        picks_gained: _picks_gained,
        new_lv: _hero.lv,
        overflow: _overflow
    };
}

/// @desc Feed a rolled or swapped hero into an existing squad hero to grant Level EXP
function scr_hero_absorb(_target_hero, _food_hero) {
    var _gain = scr_hero_get_feed_exp(_target_hero, _food_hero);
    return scr_hero_add_exp(_target_hero, _gain);
}

/// @desc Roll Awakening upgrade choices for _hero using seeded gameplay RNG (Section 5.5)
function scr_upgrade_roll_options(_hero, _tier_override = -1) {
    var _tier = _tier_override;
    if (_tier < 1) {
        var _picked_n = array_length(_hero.picks);
        _tier = clamp(_picked_n + 1, 1, array_length(global.cfg.awaken_levels));
    }

    var _role_key = global.role_keys[_hero.role];
    var _can_asc = scr_hero_can_ascend(_hero);

    var _has_pick = function(_arr, _id) {
        for (var i = 0; i < array_length(_arr); i++) {
            if (_arr[i] == _id) return true;
        }
        return false;
    };

    var _ascend_pool = [];
    var _role_pool = [];
    var _gen_pool = [];

    for (var i = 0; i < array_length(global.upgrade_list); i++) {
        var _u = global.upgrade_list[i];
        if (_u.tier != _tier) continue;
        if (_has_pick(_hero.picks, _u.id)) continue;

        if (_u.requires == "can_ascend") {
            if (_u.role == _role_key && _can_asc) {
                array_push(_ascend_pool, _u);
            }
            continue;
        }
        if (_u.requires != "" && !_has_pick(_hero.picks, _u.requires)) continue;

        if (_u.role == _role_key) {
            array_push(_role_pool, _u);
        } else if (_u.role == "generic") {
            array_push(_gen_pool, _u);
        }
    }

    var _shuffle = function(_arr) {
        for (var n = array_length(_arr) - 1; n > 0; n--) {
            var _p = irandom(n);
            var _tmp = _arr[n];
            _arr[n] = _arr[_p];
            _arr[_p] = _tmp;
        }
    };
    _shuffle(_role_pool);
    _shuffle(_gen_pool);

    var _choices = [];
    var _max_opt = global.cfg.awaken_options;

    // Step 2: Always include Ascend if eligible at Tier 2
    if (array_length(_ascend_pool) > 0 && array_length(_choices) < _max_opt) {
        array_push(_choices, _ascend_pool[0]);
    }
    // Step 3: Guarantee at least 1 Role-specific option if pool has one
    if (array_length(_role_pool) > 0 && array_length(_choices) < _max_opt) {
        array_push(_choices, _role_pool[0]);
    }
    // Step 4: Fill remaining slots from generic pool, then leftover role pool
    for (var g = 0; g < array_length(_gen_pool) && array_length(_choices) < _max_opt; g++) {
        array_push(_choices, _gen_pool[g]);
    }
    for (var r = 1; r < array_length(_role_pool) && array_length(_choices) < _max_opt; r++) {
        array_push(_choices, _role_pool[r]);
    }

    // Step 5: Fallback if pool completely exhausted
    if (array_length(_choices) == 0) {
        array_push(_choices, global.upgrade_db[$ "up_fallback_atk"]);
    }

    return _choices;
}

/// @desc Apply a chosen Awakening upgrade ID onto _hero, rebuild mods, recalc stats & apply Variant if Ascend
function scr_hero_pick_upgrade(_hero, _upgrade_id) {
    if (!variable_struct_exists(global.upgrade_db, _upgrade_id)) {
        return { ok: false, reason: "invalid_upgrade" };
    }
    var _u = global.upgrade_db[$ _upgrade_id];
    array_push(_hero.picks, _upgrade_id);
    if (_hero.pending_picks > 0) {
        _hero.pending_picks -= 1;
    }

    var _ascended = false;
    if (_u.special == "ascend_knight") {
        _hero.variant = "knight";
        _ascended = true;
    } else if (_u.special == "ascend_heavy_armor") {
        _hero.variant = "heavy_armor";
        _ascended = true;
    } else if (_u.special == "ascend_mercenary") {
        _hero.variant = "mercenary";
        _ascended = true;
    }

    scr_hero_rebuild_mods(_hero);
    scr_hero_recalc_stats(_hero);
    if (instance_exists(_hero.inst)) {
        scr_hero_apply_to_instance(_hero, _hero.inst);
        scr_vfx_add(_hero.inst.x, _hero.inst.y - 20, _ascended ? 68 : 52, global.ui.brass);
    }

    return { ok: true, reason: "ok", ascended: _ascended, upgrade: _u };
}

/// @desc Push hero struct attributes (and team Synergy/Relic modifiers) onto a live obj_player_unit instance
function scr_hero_apply_to_instance(_hero, _inst, _team_mods = undefined) {
    var _r = global.role_db[_hero.role];
    var _rar = global.rarity_db[_hero.rarity];
    var _sp = scr_hero_get_sprites(_hero);
    var _s = _hero.stats;
    var _sk = global.skill_db[$ _r.skill_id];
    var _m = is_struct(_hero.mods) ? _hero.mods : scr_hero_default_mods();

    with (_inst) {
        is_hero = true;
        hero_data = _hero;
        role = _hero.role;
        rarity = _hero.rarity;
        variant = _hero.variant;
        skill_id = _r.skill_id;
        lv = _hero.lv;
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

        max_mana = max(20, round((_sk.max_mana + _m.mana_cost_flat) * (1 + _m.max_mana_pct)));
        mana = 0;
        mana_gain_mult = 1.0 + _m.mana_gain_pct;
        shield = 0;
        var _sh_cap = variable_global_exists("cfg") ? global.cfg.shield_cap_ratio : 0.6;
        max_shield = round(max_hp * _sh_cap);
        var _var_ref = (variant == "heavy_armor" && variable_global_exists("variant_db")) ? global.variant_db.heavy_armor.reflect_ratio : 0;
        reflect_ratio = _var_ref + _m.reflect_pct;
        retaliation_always = _m.retaliation;
        lifesteal = _m.lifesteal;
        crit_chance = _m.crit;
        crit_mult = 1.6 + _m.crit_mult;
        armor_pierce_bonus = _m.armor_pierce;
        mana_on_kill_bonus = _m.mana_on_kill;
        heal_on_kill_bonus = _m.heal_on_kill_pct;
        taunt_def_bonus = _m.taunt_def_flat;
        twin_cleave_timer = 0;
        twin_cleave_rad = 0;
        twin_cleave_mult = 0;

        if (_team_mods != undefined) {
            max_hp = max(1, round(max_hp * _team_mods.team_hp_mult));
            var _w_mult = (role == HERO_ROLE.WARRIOR) ? _team_mods.warrior_atk_mult : 1.0;
            atk_damage = max(1, round(atk_damage * _team_mods.team_atk_mult * _w_mult));
            defense += _team_mods.team_def_flat;

            if (role == HERO_ROLE.MAGE) {
                aoe_radius = round(aoe_radius * _team_mods.mage_aoe_mult);
            }
            if (role == HERO_ROLE.ASSASSIN || role == HERO_ROLE.ARCHER) {
                atk_speed = max(12, round(atk_speed / _team_mods.swift_atk_spd_mult));
                crit_chance += _team_mods.swift_crit_chance;
            }

            lifesteal += _team_mods.team_lifesteal + ((role == HERO_ROLE.WARRIOR) ? _team_mods.warrior_lifesteal : 0);
            mana_gain_mult *= _team_mods.mana_gain_mult;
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
        mark_timer = 0;
        taunt_buff_timer = 0;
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
