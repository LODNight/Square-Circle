if (!variable_global_exists("ui")) scr_ui_palette();

// Compact Walnut & Parchment Keep Health Crest (top-left)
var _x1 = 22;
var _y1 = 12;
var _x2 = 294;
var _y2 = 54;

var _cur_hp = max(0, hp);
var _hp_pct = (max_hp > 0) ? clamp((_cur_hp / max_hp) * 100, 0, 100) : 0;

// Drop shadow & wood frame
draw_set_alpha(0.32);
draw_set_color(global.ui.walnut_dark);
draw_rectangle(_x1 + 2, _y1 + 3, _x2 + 2, _y2 + 3, false);
draw_set_alpha(1);

draw_set_color(global.ui.walnut);
draw_rectangle(_x1, _y1, _x2, _y2, false);
draw_set_color(global.ui.parchment);
draw_rectangle(_x1 + 3, _y1 + 3, _x2 - 3, _y2 - 3, false);
draw_set_color(global.ui.walnut_dark);
draw_rectangle(_x1, _y1, _x2, _y2, true);
draw_set_color(global.ui.brass_dark);
draw_rectangle(_x1 + 3, _y1 + 3, _x2 - 3, _y2 - 3, true);

draw_set_font(fnt_body);
draw_set_color(global.ui.ink);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_text(_x1 + 12, _y1 + 6, "Keep");

draw_set_halign(fa_right);
draw_text(_x2 - 12, _y1 + 6, string(_cur_hp) + " / " + string(max_hp));

scr_ui_draw_hp_bar(_x1 + 12, _y1 + 28, _x2 - 12, _y2 - 7, _hp_pct, true);

draw_set_font(-1);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_color(c_white);
