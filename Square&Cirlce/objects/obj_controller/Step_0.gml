// 0. Automated bot / CLI test runner takes priority when active
if (scr_bot_step(id)) {
    exit;
}

// 0B. Keep display / fullscreen / GUI scaling synced & debug hotkeys active
scr_display_update();
scr_debug_update(id);

// 1. Update toast banner, card reveal flash & confirm timer (real-time frame rate)
if (banner_timer > 0) banner_timer--;
if (card_reveal_flash > 0) card_reveal_flash = max(0, card_reveal_flash - 0.045);
if (restart_confirm_timer > 0) restart_confirm_timer--;

var _mx = device_mouse_x_to_gui(0);
var _my = device_mouse_y_to_gui(0);
var _is_prep = (global.game_state == GAME_STATE.PREP);
var _has_elevated_card = (pending_hero != undefined) || (selected_hero_idx >= 0 && selected_hero_idx < array_length(squad));
var _in_card = (_has_elevated_card && point_in_rectangle(_mx, _my, 576, 546, 964, 756));
var _has_side_inspector = (_is_prep && pending_hero != undefined && selected_hero_idx >= 0 && selected_hero_idx < array_length(squad));
var _in_side_inspector = (_has_side_inspector && point_in_rectangle(_mx, _my, 966, 210, 1342, 462));
var _in_top_controls = point_in_rectangle(_mx, _my, 1094, 14, 1346, 52);
var _in_hud = (_my >= 594) || _in_card || _in_top_controls || _in_side_inspector;
var _lmb_pressed = mouse_check_button_pressed(mb_left);

// Global speed shortcut during PREP or COMBAT
if ((global.game_state == GAME_STATE.PREP || global.game_state == GAME_STATE.COMBAT) && keyboard_check_pressed(ord("F"))) {
    cycle_sim_speed();
}

// Top-right Speed & Surrender/Restart buttons (active during PREP and COMBAT)
if ((global.game_state == GAME_STATE.PREP || global.game_state == GAME_STATE.COMBAT) && _lmb_pressed && _in_top_controls) {
    if (point_in_rectangle(_mx, _my, 1094, 14, 1198, 52)) {
        cycle_sim_speed();
        exit;
    } else if (point_in_rectangle(_mx, _my, 1210, 14, 1346, 52)) {
        if (restart_confirm_timer > 0) {
            restart_game("surrender");
        } else {
            restart_confirm_timer = 180;
        }
        exit;
    }
}

// 2B. UPGRADE CHOICE State (Awakening Modal)
if (global.game_state == GAME_STATE.UPGRADE_CHOICE) {
    if (keyboard_check_pressed(ord("1"))) { scr_action_pick_upgrade(id, 0); exit; }
    if (keyboard_check_pressed(ord("2"))) { scr_action_pick_upgrade(id, 1); exit; }
    if (keyboard_check_pressed(ord("3"))) { scr_action_pick_upgrade(id, 2); exit; }

    if (_lmb_pressed) {
        var _ucard_x1 = [208, 533, 858];
        for (var _uci = 0; _uci < min(3, array_length(upgrade_choices)); _uci++) {
            var _ux1 = _ucard_x1[_uci];
            if (point_in_rectangle(_mx, _my, _ux1, 230, _ux1 + 300, 500)) {
                scr_action_pick_upgrade(id, _uci);
                exit;
            }
        }
    }
    exit;
}

// 2. RELIC CHOICE State (Boss Wave Reward)
if (global.game_state == GAME_STATE.RELIC_CHOICE) {
    if (keyboard_check_pressed(ord("1"))) { claim_relic(0); exit; }
    if (keyboard_check_pressed(ord("2"))) { claim_relic(1); exit; }
    if (keyboard_check_pressed(ord("3"))) { claim_relic(2); exit; }

    if (_lmb_pressed) {
        var _card_x1 = [208, 533, 858];
        for (var _ci = 0; _ci < min(3, array_length(relic_choices)); _ci++) {
            var _rx1 = _card_x1[_ci];
            if (point_in_rectangle(_mx, _my, _rx1, 230, _rx1 + 300, 500)) {
                claim_relic(_ci);
                exit;
            }
        }
    }
    exit;
}

// 3. VICTORY State (Wave 20 Boss Cleared)
if (global.game_state == GAME_STATE.VICTORY) {
    var _endless_click = (_lmb_pressed && point_in_rectangle(_mx, _my, 463, 426, 673, 482));
    var _newrun_click = (_lmb_pressed && point_in_rectangle(_mx, _my, 693, 426, 903, 482));
    if (_endless_click || keyboard_check_pressed(vk_space)) {
        scr_action_continue_endless(id);
    } else if (_newrun_click || keyboard_check_pressed(ord("R"))) {
        scr_action_restart(id);
    }
    exit;
}

// 4. GAME OVER State
if (global.game_state == GAME_STATE.GAME_OVER) {
    var _restart_click = (_lmb_pressed && point_in_rectangle(_mx, _my, 553, 426, 813, 482));
    if (_restart_click || keyboard_check_pressed(ord("R")) || keyboard_check_pressed(vk_space)) {
        restart_game();
    }
    exit;
}

// 5. PREP State
if (global.game_state == GAME_STATE.PREP) {
    with (obj_unit_parent) {
        scr_unit_control_states();
    }
    step_vfx_and_text();

    // Dice rolling bounce animation
    if (is_rolling) {
        roll_anim_timer--;
        var _t = 1 - (roll_anim_timer / max(1, roll_anim_max));
        if ((roll_anim_timer mod 3) == 0) {
            var _b0 = scr_dice_bounce_state(_t, 0.0);
            var _b1 = scr_dice_bounce_state(_t, 0.08);
            var _b2 = scr_dice_bounce_state(_t, 0.16);
            var _b3 = scr_dice_bounce_state(_t, 0.24);
            anim_role_die = _b0.rolling ? scr_cosmetic_irandom_range(1, 6) : last_roll.role_die;
            anim_rarity_dice[0] = _b1.rolling ? scr_cosmetic_irandom_range(1, 6) : last_roll.rarity_dice[0];
            anim_rarity_dice[1] = _b2.rolling ? scr_cosmetic_irandom_range(1, 6) : last_roll.rarity_dice[1];
            anim_rarity_dice[2] = _b3.rolling ? scr_cosmetic_irandom_range(1, 6) : last_roll.rarity_dice[2];
        }
        if (roll_anim_timer <= 0 || (_lmb_pressed && _in_hud) || keyboard_check_pressed(ord("R"))) {
            finish_roll();
        }
        exit;
    }

    // Keyboard shortcuts
    if (keyboard_check_pressed(ord("R"))) {
        start_roll();
    }
    if (keyboard_check_pressed(vk_space)) {
        start_wave();
    }
    if (keyboard_check_pressed(vk_escape)) {
        if (prep_mode != PREP_MODE.NORMAL) {
            prep_mode = PREP_MODE.NORMAL;
            feed_source_idx = -1;
        } else {
            selected_hero_idx = -1;
            restart_confirm_timer = 0;
        }
    }

    // Side Inspector Card clicks (when pending_hero & selected_hero_idx are both active)
    if (_lmb_pressed && _in_side_inspector) {
        if (point_in_rectangle(_mx, _my, 1314, 216, 1336, 238)) {
            selected_hero_idx = -1;
            prep_mode = PREP_MODE.NORMAL;
            feed_source_idx = -1;
        } else if (point_in_rectangle(_mx, _my, 980, 412, 1084, 448)) {
            swap_pending_with_squad(selected_hero_idx);
        } else if (point_in_rectangle(_mx, _my, 1092, 412, 1214, 448)) {
            feed_pending_to_squad(selected_hero_idx);
        } else if (point_in_rectangle(_mx, _my, 1222, 412, 1328, 448)) {
            sell_squad_hero(selected_hero_idx);
        }
        exit;
    }

    // Bottom tabletop & elevated card button clicks
    if (_lmb_pressed && _in_hud) {
        // Roll Dice button inside felt tray
        if (point_in_rectangle(_mx, _my, 38, 706, 238, 746)) {
            start_roll();
        }
        // Primary Begin Wave wax button
        else if (point_in_rectangle(_mx, _my, 996, 608, 1342, 700)) {
            start_wave();
        }
        // Pending Hero Card buttons
        else if (pending_hero != undefined) {
            if (point_in_rectangle(_mx, _my, 590, 704, 728, 742)) {
                if (array_length(squad) < get_squad_cap()) {
                    deploy_pending_hero();
                } else {
                    prep_mode = (prep_mode == PREP_MODE.SWAP) ? PREP_MODE.NORMAL : PREP_MODE.SWAP;
                    feed_source_idx = -1;
                }
            } else if (point_in_rectangle(_mx, _my, 736, 704, 854, 742)) {
                if (array_length(squad) > 0) {
                    prep_mode = (prep_mode == PREP_MODE.FEED) ? PREP_MODE.NORMAL : PREP_MODE.FEED;
                    feed_source_idx = -1;
                } else {
                    show_banner(scr_loc("banner_need_hero_to_feed"), global.ui.wax, 110);
                }
            } else if (point_in_rectangle(_mx, _my, 862, 704, 950, 742)) {
                scr_action_sell_pending(id);
            }
        }
        // Bottom Selected Hero Card buttons (Feed to another hero / Sell)
        else if (selected_hero_idx >= 0 && selected_hero_idx < array_length(squad)) {
            if (point_in_rectangle(_mx, _my, 744, 704, 842, 742)) {
                if (array_length(squad) >= 2) {
                    if (prep_mode == PREP_MODE.FEED_SQUAD && feed_source_idx == selected_hero_idx) {
                        prep_mode = PREP_MODE.NORMAL;
                        feed_source_idx = -1;
                    } else {
                        prep_mode = PREP_MODE.FEED_SQUAD;
                        feed_source_idx = selected_hero_idx;
                    }
                }
            } else if (point_in_rectangle(_mx, _my, 850, 704, 950, 742)) {
                sell_squad_hero(selected_hero_idx);
            }
        }
    }

    // Battlefield hero click / swap / feed / drag-and-drop (always active even while holding pending_hero!)
    if (_lmb_pressed && !_in_hud) {
        var _hit_idx = -1;
        var _best_dist = 38;
        for (var i = 0; i < array_length(squad); i++) {
            var _inst = squad[i].inst;
            if (instance_exists(_inst)) {
                var _d = point_distance(mouse_x, mouse_y, _inst.x, _inst.y - 24);
                if (_d <= _best_dist) {
                    _best_dist = _d;
                    _hit_idx = i;
                }
            }
        }

        if (_hit_idx >= 0) {
            if (prep_mode == PREP_MODE.SWAP && pending_hero != undefined) {
                swap_pending_with_squad(_hit_idx);
            } else if (prep_mode == PREP_MODE.FEED && pending_hero != undefined) {
                feed_pending_to_squad(_hit_idx);
            } else if (prep_mode == PREP_MODE.FEED_SQUAD && feed_source_idx >= 0) {
                if (_hit_idx == feed_source_idx) {
                    prep_mode = PREP_MODE.NORMAL;
                    feed_source_idx = -1;
                } else {
                    feed_squad_to_squad(feed_source_idx, _hit_idx);
                }
            } else {
                press_hero_idx = _hit_idx;
                press_start_x = mouse_x;
                press_start_y = mouse_y;
                is_dragging = false;
                drag_offset_x = squad[_hit_idx].inst.x - mouse_x;
                drag_offset_y = squad[_hit_idx].inst.y - mouse_y;
            }
        } else {
            selected_hero_idx = -1;
            prep_mode = PREP_MODE.NORMAL;
            feed_source_idx = -1;
        }
    }

    if (mouse_check_button(mb_left) && press_hero_idx >= 0 && press_hero_idx < array_length(squad)) {
        var _drag_inst = squad[press_hero_idx].inst;
        if (instance_exists(_drag_inst)) {
            if (!is_dragging && point_distance(mouse_x, mouse_y, press_start_x, press_start_y) > 6) {
                is_dragging = true;
                selected_hero_idx = press_hero_idx;
            }
            if (is_dragging) {
                _drag_inst.x = clamp(mouse_x + drag_offset_x, zone_x1, zone_x2);
                _drag_inst.y = clamp(mouse_y + drag_offset_y, zone_y1, zone_y2);
                _drag_inst.depth = -_drag_inst.y;
            }
        }
    }

    if (mouse_check_button_released(mb_left) && press_hero_idx >= 0) {
        if (press_hero_idx < array_length(squad)) {
            var _rel_h = squad[press_hero_idx];
            if (is_dragging && instance_exists(_rel_h.inst)) {
                _rel_h.home_x = _rel_h.inst.x;
                _rel_h.home_y = _rel_h.inst.y;
            } else {
                selected_hero_idx = press_hero_idx;
            }
        }
        press_hero_idx = -1;
        is_dragging = false;
    }

    exit;
}

// 6. COMBAT State (driven by global.sim_speed: 1x / 2x / 3x)
if (global.game_state == GAME_STATE.COMBAT) {
    repeat (global.sim_speed) {
        step_combat_tick();
        if (global.game_state != GAME_STATE.COMBAT) break;
    }
}
