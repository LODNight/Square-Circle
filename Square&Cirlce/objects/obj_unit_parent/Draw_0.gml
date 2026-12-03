if (!variable_global_exists("ui")) scr_ui_palette();

// Ground aura / selection ring (tabletop brass & pigment)
if (is_hero) {
    draw_set_alpha(0.42);
    draw_set_color(rarity_color);
    draw_ellipse(x - 18, y - 6, x + 18, y + 6, false);

    if (instance_exists(obj_controller) && variable_global_exists("game_state") && global.game_state == GAME_STATE.PREP) {
        var _is_sel = false;
        var _is_feed_src = false;
        if (obj_controller.selected_hero_idx >= 0 && obj_controller.selected_hero_idx < array_length(obj_controller.squad)) {
            if (obj_controller.squad[obj_controller.selected_hero_idx].inst == id) {
                _is_sel = true;
            }
        }
        if (obj_controller.prep_mode == PREP_MODE.FEED_SQUAD && obj_controller.feed_source_idx >= 0 && obj_controller.feed_source_idx < array_length(obj_controller.squad)) {
            if (obj_controller.squad[obj_controller.feed_source_idx].inst == id) {
                _is_feed_src = true;
            }
        }

        var _pm = obj_controller.prep_mode;
        if (_is_sel || _pm != PREP_MODE.NORMAL) {
            var _pulse = 2 + sin(current_time * 0.008) * 1.5;
            var _pcol = global.ui.brass;
            if (_pm == PREP_MODE.FEED) {
                _pcol = global.ui.ivory;
            } else if (_pm == PREP_MODE.SWAP) {
                _pcol = global.ui.brass;
            } else if (_pm == PREP_MODE.FEED_SQUAD) {
                _pcol = _is_feed_src ? global.ui.wax : global.ui.emerald;
            }
            draw_set_alpha(0.95);
            draw_set_color(_pcol);
            draw_ellipse(x - 22 - _pulse, y - 9 - _pulse * 0.4, x + 22 + _pulse, y + 9 + _pulse * 0.4, true);
        }
    }
    draw_set_alpha(1);
} else if (is_boss) {
    draw_set_alpha(0.55);
    draw_set_color(global.ui.wax_boss);
    draw_ellipse(x - 28, y - 8, x + 28, y + 8, false);
    draw_set_alpha(1);
}

// Boss ability ground telegraph warning ring
if (telegraph_timer > 0 && telegraph_max > 0) {
    var _tp = 1 - clamp(telegraph_timer / telegraph_max, 0, 1);
    draw_set_alpha(0.18 + _tp * 0.22);
    draw_set_color(global.ui.wax_boss);
    draw_circle(x, y, telegraph_radius * _tp, false);
    draw_set_alpha(0.85);
    draw_set_color(global.ui.wax);
    draw_circle(x, y, telegraph_radius, true);
    draw_set_alpha(1);
}

if (use_shape_render) {
    scr_draw_unit_shape(id);
} else {
    draw_self();
}

// Custom tabletop HP bar, Shield bar, Mana bar & unit label
var _hp_percent = (max_hp > 0) ? clamp((hp / max_hp) * 100, 0, 100) : 0;
var _bar_y = is_boss ? (y - 88) : (y - 60);
var _bar_w = is_boss ? 32 : 21;
scr_ui_draw_hp_bar(x - _bar_w, _bar_y, x + _bar_w, _bar_y + 6, _hp_percent, is_hero);

// Steel-ivory Shield overlay bar
if (shield > 0 && max_hp > 0) {
    var _sh_pct = clamp(shield / max_hp, 0, 1);
    var _sh_w = (_bar_w * 2 - 2) * _sh_pct;
    if (_sh_w > 0.5) {
        draw_set_color(make_color_rgb(184, 212, 232));
        draw_rectangle(x - _bar_w + 1, _bar_y + 1, x - _bar_w + 1 + _sh_w, _bar_y + 3, false);
    }
}

// Compact Mana bar directly below HP bar for Heroes
if (is_hero && max_mana > 0) {
    var _mana_pct = clamp(mana / max_mana, 0, 1);
    var _mw = (_bar_w * 2 - 2) * _mana_pct;
    draw_set_color(global.ui.walnut_dark);
    draw_rectangle(x - _bar_w, _bar_y + 7, x + _bar_w, _bar_y + 10, false);
    if (_mw > 0.5) {
        draw_set_color((mana >= max_mana) ? global.ui.brass : make_color_rgb(78, 137, 174));
        draw_rectangle(x - _bar_w + 1, _bar_y + 8, x - _bar_w + 1 + _mw, _bar_y + 9, false);
    }
}

// Subtle status indicator dots above bar
var _dot_x = x - _bar_w + 3;
var _dot_y = _bar_y - 16;
if (haste_timer > 0) {
    draw_set_color(global.ui.brass);
    draw_circle(_dot_x, _dot_y, 2.5, false);
    _dot_x += 7;
}
if (slow_timer > 0) {
    draw_set_color(make_color_rgb(108, 166, 224));
    draw_circle(_dot_x, _dot_y, 2.5, false);
    _dot_x += 7;
}
if (burn_timer > 0) {
    draw_set_color(make_color_rgb(235, 118, 52));
    draw_circle(_dot_x, _dot_y, 2.5, false);
    _dot_x += 7;
}
if (taunt_timer > 0) {
    draw_set_font(fnt_caption);
    draw_set_halign(fa_center);
    draw_set_valign(fa_bottom);
    draw_set_color(global.ui.wax);
    draw_text(x, _bar_y - 12, "!");
}

if (is_hero) {
    var _tag = role_short + " " + string_repeat("*", star);
    draw_set_font(fnt_caption);
    draw_set_halign(fa_center);
    draw_set_valign(fa_bottom);
    draw_set_color(global.ui.walnut_dark);
    draw_text(x + 1, _bar_y - 1, _tag);
    draw_set_color((variant != "") ? global.ui.brass : global.ui.ivory);
    draw_text(x, _bar_y - 2, _tag);
} else if (is_boss) {
    draw_set_font(fnt_body);
    draw_set_halign(fa_center);
    draw_set_valign(fa_bottom);
    draw_set_color(global.ui.walnut_dark);
    draw_text(x + 1, _bar_y - 1, scr_loc("boss_label"));
    draw_set_color(global.ui.brass);
    draw_text(x, _bar_y - 2, scr_loc("boss_label"));
}

draw_set_font(-1);
draw_set_color(c_white);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_alpha(1);
