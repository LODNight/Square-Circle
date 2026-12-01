if (!variable_global_exists("ui")) scr_ui_palette();

// Ground aura / selection ring (tabletop brass & pigment)
if (is_hero) {
    draw_set_alpha(0.42);
    draw_set_color(rarity_color);
    draw_ellipse(x - 18, y - 6, x + 18, y + 6, false);

    if (instance_exists(obj_controller) && variable_global_exists("game_state") && global.game_state == GAME_STATE.PREP) {
        var _is_sel = false;
        if (obj_controller.selected_hero_idx >= 0 && obj_controller.selected_hero_idx < array_length(obj_controller.squad)) {
            if (obj_controller.squad[obj_controller.selected_hero_idx].inst == id) {
                _is_sel = true;
            }
        }
        if (_is_sel || obj_controller.absorb_mode) {
            var _pulse = 2 + sin(current_time * 0.008) * 1.5;
            draw_set_alpha(0.95);
            draw_set_color(obj_controller.absorb_mode ? global.ui.ivory : global.ui.brass);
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

draw_self();

// Custom tabletop HP bar & unit label
var _hp_percent = (max_hp > 0) ? clamp((hp / max_hp) * 100, 0, 100) : 0;
var _bar_y = is_boss ? (y - 88) : (y - 60);
var _bar_w = is_boss ? 32 : 21;
scr_ui_draw_hp_bar(x - _bar_w, _bar_y, x + _bar_w, _bar_y + 6, _hp_percent, is_hero);

if (is_hero) {
    var _tag = role_short + " " + string_repeat("*", star);
    draw_set_font(fnt_caption);
    draw_set_halign(fa_center);
    draw_set_valign(fa_bottom);
    draw_set_color(global.ui.walnut_dark);
    draw_text(x + 1, _bar_y - 1, _tag);
    draw_set_color(global.ui.ivory);
    draw_text(x, _bar_y - 2, _tag);
} else if (is_boss) {
    draw_set_font(fnt_body);
    draw_set_halign(fa_center);
    draw_set_valign(fa_bottom);
    draw_set_color(global.ui.walnut_dark);
    draw_text(x + 1, _bar_y - 1, "Boss");
    draw_set_color(global.ui.brass);
    draw_text(x, _bar_y - 2, "Boss");
}

draw_set_font(-1);
draw_set_color(c_white);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_alpha(1);
