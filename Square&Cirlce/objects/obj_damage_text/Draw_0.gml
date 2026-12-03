if (!variable_global_exists("ui")) scr_ui_palette();

draw_set_font(fnt_body);
draw_set_alpha(alpha);
draw_set_halign(fa_center);
draw_set_valign(fa_middle);

var _msg = (custom_text != "") ? custom_text : (prefix + string(damage));
draw_set_color(global.ui.walnut_dark);
draw_text(x + 1, y + 1, _msg);
draw_set_color(text_color);
draw_text(x, y, _msg);

draw_set_alpha(1);
draw_set_color(c_white);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_font(-1);
