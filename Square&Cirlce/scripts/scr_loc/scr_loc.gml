/// @desc Initialize localization string table for the active language
function scr_loc_init(_lang = "en") {
    global.loc_lang = _lang;

    global.loc = {
        // HUD & Phase labels
        wave_title: "Wave {0}",
        boss_wave_title: "Boss Wave {0}",
        lives_label: "Lives:",
        gold_label: "Gold: {0}g",
        squad_cap_label: "Squad: {0}/{1}",
        phase_prep: "Preparation",
        phase_combat: "In Battle",
        phase_relic: "Choose Relic",
        phase_victory: "Victory",
        phase_defeat: "Defeated",
        speed_btn: "Speed {0}x",
        restart_btn: "Restart",
        restart_confirm: "Confirm?",

        // Felt tray & Dice rolling
        tray_role_hdr: "Role (1d6)",
        tray_rarity_hdr: "Rarity (3d6 sum)",
        tray_role_ready: "Ready",
        roll_btn: "Roll Dice ({0}g)",
        roll_btn_rescue: "Rescue Roll (Free)",
        roll_btn_rolling: "Rolling...",
        roll_footer: "Rolls: {0} | Next: {1}g | Pity: {2}/{3} (R)",
        roll_footer_rescue: "Rescue {0}/{1} | Pity: {2}/{3} (R)",

        // Hero card & Ledger
        card_place: "Place on Board",
        card_board_full: "Board Full",
        card_swap_board: "Swap on Board",
        card_cancel_swap: "Cancel Swap",
        card_feed: "Feed to Hero",
        card_cancel_feed: "Cancel Feed",
        card_feed_short: "Feed",
        card_cancel_short: "Cancel",
        card_sell: "Sell +{0}g",
        card_stats_top: "HP {0}    Atk {1}",
        card_stats_bot: "Def {0}    Rng {1}",
        card_skill_label: "Skill: {0}",
        card_star_exp: "Star Exp: {0} / {1}",
        card_exp_short: "Exp: {0}/{1}",
        inspector_on_board: "On Board",
        inspector_swap: "Swap",
        inspector_feed_exp: "Feed +{0}",
        pending_swapped_tag: "Swapped Out",
        hud_synergies_none: "No Synergy (Hover)",
        hud_relics_count: "Relics: {0}",
        hud_synergy_tip_hdr: "Active Squad Synergies",
        hud_relic_tip_hdr: "Claimed Boss Relics",
        hud_relic_tip_none: "Defeat Boss Wave 5, 10, 15... to claim Relics.",
        relic_modal_title: "Boss Slain! Choose a Tabletop Relic",
        relic_modal_sub: "Click a card or press 1, 2, 3 to claim",
        relic_claim_btn: "Claim Relic",
        relic_claimed_banner: "Relic claimed: {0}",
        ledger_title: "3d6 Rarity Ledger",
        ledger_hint: "Click a hero to inspect, or drag on the mat to move.",

        // Primary CTA & Wave info
        cta_begin_wave: "Begin Wave {0}",
        cta_boss_wave: "Fight Boss Wave {0}",
        cta_sub_boss: "Warning: Defeat ends the run",
        cta_sub_ready: "Press Space to start",
        cta_sub_need_hero: "Summon a hero first",
        cta_in_battle: "Wave {0} in Battle",
        cta_enemies_left: "Enemies left: {0}",
        upcoming_wave: "Upcoming: {0}",
        standing_heroes: "Standing: {0} / {1} heroes",

        // Banners & Prompts
        absorb_prompt: "Click a hero on the mat to feed this roll (Esc to cancel)",
        swap_prompt: "Click a hero on the mat to swap with this roll (Esc to cancel)",
        feed_squad_prompt: "Click another hero on the mat to feed {0} into (Esc to cancel)",
        banner_wave1_intro: "Wave 1 - Roll dice to summon your first heroes",
        banner_resolve_pending: "Choose Place, Swap, Feed, or Sell for your current hero first",
        banner_resolve_before_battle: "Resolve your pending hero before starting battle",
        banner_need_hero: "Place at least 1 hero on the mat first",
        banner_need_gold: "Not enough gold - need {0}g",
        banner_board_full: "Squad full ({0}/{1}) - Swap, Feed, or Sell",
        banner_cannot_sell_last: "Cannot sell last hero with no gold or rescue rolls left",
        banner_cannot_sell_pending: "Cannot sell last hero with no gold or rescue rolls left",
        banner_need_hero_to_feed: "Place a hero on the mat first before feeding",
        banner_rescue_roll: "Rescue roll activated! Choose wisely",
        banner_auto_placed: "Summoned & Placed {0} {1} ({2}/{3})",
        banner_auto_placed_pity: "Pity Roll! Placed {0} {1} ({2}/{3})",
        banner_auto_placed_rescue: "Rescue Roll! Placed {0} {1}",
        banner_rolled: "Rolled {0} {1}",
        banner_rolled_pity: "Pity Roll! Summoned {0} {1}",
        banner_rolled_full: "Rolled {0} {1} - Board full: Swap, Feed, or Sell",
        banner_rolled_pity_full: "Pity Roll! {0} {1} - Board full: Swap, Feed, or Sell",
        banner_swapped: "Swapped {0} onto board ({1} moved to tray)",
        banner_star_up: "Star Up! {0} reached {1}*",
        banner_ascended: "Ascended! {0} evolved into {1} ({2}*)!",
        banner_fed_exp: "Fed +{0} Exp to {1}",
        banner_sold_hero: "Sold hero for +{0}g",
        banner_boss_warning: "Boss Wave {0} - Survive or the run ends",
        banner_wave_engaged: "Wave {0} engaged",
        banner_wave_failed: "Wave failed (-1 Life, +{0}g comeback) - Retry Wave {1}",
        banner_wave_cleared: "Wave cleared! +{0}g - Prepare for Wave {1}",
        banner_cap_unlocked: "Wave cleared! +{0}g - Squad Cap increased to {1}!",
        banner_victory: "Victory! Boss Wave {0} defeated!",
        banner_fallen_boss: "Fallen at Boss Wave {0}",
        banner_fallen_wave: "Fallen at Wave {0}",

        // Combat & Ground
        combat_dodge: "DODGE",
        combat_warlord_slam: "WARLORD SLAM!",
        combat_dread_nova: "DREAD NOVA!",
        boss_label: "Boss",
        circle_drag_hint: "Drag heroes inside the circle",

        // Victory & Game Over Modals
        victory_title: "Victory! Wave {0} Cleared",
        victory_summary: "Final Squad: {0}/{1} Heroes  |  Best Wave: {2}",
        victory_tip: "The realm holds! Continue into Endless Mode or start a fresh run.",
        btn_continue_endless: "Endless Mode",
        btn_continue_endless_sub: "Press Space",
        btn_new_run: "New Run",
        gameover_title: "Fallen on Wave {0}",
        gameover_summary: "Final Squad: {0}/{1} Heroes  |  Best Wave: {2}",
        gameover_tip: "Tip: Feed duplicate rolls into your carry to raise its Star tier.",
        btn_play_again: "Play Again",
        btn_play_again_sub: "Press R or Space"
    };
}

/// @desc Lookup localized string by key and substitute {0}, {1}, ... arguments
function scr_loc(_key, _args = undefined) {
    if (!variable_global_exists("loc")) {
        scr_loc_init("en");
    }

    var _str = variable_struct_exists(global.loc, _key) ? global.loc[$ _key] : _key;
    if (is_array(_args)) {
        for (var i = 0; i < array_length(_args); i++) {
            _str = string_replace_all(_str, "{" + string(i) + "}", string(_args[i]));
        }
    }
    return _str;
}
