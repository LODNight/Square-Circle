// 1. Update toast banner, card reveal flash, & ring VFX
if (banner_timer > 0) banner_timer--;
if (card_reveal_flash > 0) card_reveal_flash = max(0, card_reveal_flash - 0.045);

for (var i = array_length(global.vfx_list) - 1; i >= 0; i--) {
    var _v = global.vfx_list[i];
    _v.r = lerp(_v.r, _v.max_r, 0.22);
    _v.alpha -= 0.055;
    if (_v.alpha <= 0) {
        array_delete(global.vfx_list, i, 1);
    }
}

var _mx = device_mouse_x_to_gui(0);
var _my = device_mouse_y_to_gui(0);
var _has_elevated_card = (pending_hero != undefined) || (selected_hero_idx >= 0 && selected_hero_idx < array_length(squad));
var _in_card = (_has_elevated_card && point_in_rectangle(_mx, _my, 576, 546, 964, 756));
var _in_hud = (_my >= 594) || _in_card;
var _lmb_pressed = mouse_check_button_pressed(mb_left);

// 2. GAME OVER State
if (global.game_state == GAME_STATE.GAME_OVER) {
    var _restart_click = (_lmb_pressed && point_in_rectangle(_mx, _my, 553, 426, 813, 482));
    if (_restart_click || keyboard_check_pressed(ord("R")) || keyboard_check_pressed(vk_space)) {
        restart_game();
    }
    exit;
}

// 3. PREP State
if (global.game_state == GAME_STATE.PREP) {
    // Dice rolling bounce animation
    if (is_rolling) {
        roll_anim_timer--;
        var _t = 1 - (roll_anim_timer / max(1, roll_anim_max));
        if ((roll_anim_timer mod 3) == 0) {
            var _b0 = scr_dice_bounce_state(_t, 0.0);
            var _b1 = scr_dice_bounce_state(_t, 0.08);
            var _b2 = scr_dice_bounce_state(_t, 0.16);
            var _b3 = scr_dice_bounce_state(_t, 0.24);
            anim_role_die = _b0.rolling ? irandom_range(1, 6) : last_roll.role_die;
            anim_rarity_dice[0] = _b1.rolling ? irandom_range(1, 6) : last_roll.rarity_dice[0];
            anim_rarity_dice[1] = _b2.rolling ? irandom_range(1, 6) : last_roll.rarity_dice[1];
            anim_rarity_dice[2] = _b3.rolling ? irandom_range(1, 6) : last_roll.rarity_dice[2];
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
        absorb_mode = false;
        selected_hero_idx = -1;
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
                deploy_pending_hero();
            } else if (point_in_rectangle(_mx, _my, 736, 704, 854, 742)) {
                if (array_length(squad) > 0) {
                    absorb_mode = !absorb_mode;
                } else {
                    show_banner("Place a hero on the mat first before feeding", global.ui.wax, 110);
                }
            } else if (point_in_rectangle(_mx, _my, 862, 704, 950, 742)) {
                var _sell_g = scr_hero_get_sell_value(pending_hero);
                gold += _sell_g;
                pending_hero = undefined;
                absorb_mode = false;
                show_banner("Sold hero for +" + string(_sell_g) + "g", global.ui.brass_dark, 90);
            }
        }
        // Selected Hero Card Sell button
        else if (selected_hero_idx >= 0 && selected_hero_idx < array_length(squad)) {
            if (point_in_rectangle(_mx, _my, 828, 704, 950, 742)) {
                var _sel_h = squad[selected_hero_idx];
                var _refund = scr_hero_get_sell_value(_sel_h);
                gold += _refund;
                if (instance_exists(_sel_h.inst)) {
                    instance_destroy(_sel_h.inst);
                }
                array_delete(squad, selected_hero_idx, 1);
                selected_hero_idx = -1;
                show_banner("Sold hero for +" + string(_refund) + "g", global.ui.brass_dark, 90);
            }
        }
    }

    // Battlefield hero click / absorb / drag-and-drop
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
            if (absorb_mode && pending_hero != undefined) {
                var _target_h = squad[_hit_idx];
                var _res = scr_hero_absorb(_target_h, pending_hero);
                if (_res.leveled_up) {
                    show_banner("Star Up! " + global.role_db[_target_h.role].name + " reached " + string(_res.new_star) + "*", global.ui.brass_dark, 140);
                } else {
                    show_banner("Fed +" + string(_res.gained) + " Exp to " + global.role_db[_target_h.role].name, global.ui.emerald, 100);
                }
                pending_hero = undefined;
                absorb_mode = false;
                selected_hero_idx = _hit_idx;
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
            absorb_mode = false;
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

// 4. COMBAT State
if (global.game_state == GAME_STATE.COMBAT) {
    if (wave_queue_idx < array_length(wave_queue)) {
        wave_spawn_timer--;
        if (wave_spawn_timer <= 0) {
            var _entry = wave_queue[wave_queue_idx];
            scr_wave_spawn_enemy(_entry, 195, 525);
            wave_queue_idx++;
            if (wave_queue_idx < array_length(wave_queue)) {
                wave_spawn_timer = wave_queue[wave_queue_idx].delay;
            }
        }
    }

    // Wave ends when either side is completely eliminated
    if (scr_count_alive_heroes() == 0) {
        with (obj_enemy_unit) {
            if (object_index != obj_tower_enemy) instance_destroy();
        }
        with (obj_damage_text) {
            instance_destroy();
        }

        if (scr_wave_is_boss(wave)) {
            global.game_state = GAME_STATE.GAME_OVER;
            show_banner("Fallen at Boss Wave " + string(wave), global.ui.wax_boss, 9999);
        } else {
            lives_left = max(0, lives_left - 1);
            if (lives_left <= 0) {
                global.game_state = GAME_STATE.GAME_OVER;
                show_banner("Fallen at Wave " + string(wave), global.ui.wax_boss, 9999);
            } else {
                global.game_state = GAME_STATE.PREP;
                rolls_this_wave = 0;
                respawn_squad();
                show_banner("Wave failed (-1 Life) - Retry Wave " + string(wave), global.ui.wax, 180);
            }
        }
    } else if (wave_queue_idx >= array_length(wave_queue) && scr_count_alive_enemies() == 0) {
        var _reward = 25 + wave * 5 + (scr_wave_is_boss(wave) ? 25 : 0);
        gold += _reward;
        wave += 1;
        best_wave = max(best_wave, wave);
        rolls_this_wave = 0;

        with (obj_damage_text) {
            instance_destroy();
        }

        global.game_state = GAME_STATE.PREP;
        respawn_squad();
        show_banner("Wave cleared! +" + string(_reward) + "g - Prepare for Wave " + string(wave), global.ui.emerald, 180);
    }
}
