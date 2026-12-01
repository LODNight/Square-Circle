// World-space combat & upgrade ring VFX (deploy circle is drawn on the mat by obj_ground)
for (var i = 0; i < array_length(global.vfx_list); i++) {
    var _v = global.vfx_list[i];
    draw_set_alpha(clamp(_v.alpha, 0, 1));
    draw_set_color(_v.col);
    draw_circle(_v.x, _v.y, _v.r, true);
    draw_circle(_v.x, _v.y, max(1, _v.r - 1), true);
}

draw_set_alpha(1);
draw_set_color(c_white);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
