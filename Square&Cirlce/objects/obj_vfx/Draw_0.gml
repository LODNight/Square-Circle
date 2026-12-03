if (!variable_global_exists("ui")) scr_ui_palette();

var _t = clamp(timer / max(1, duration), 0, 1);
var _a = 1 - _t;
var _r = lerp(6, radius, power(_t, 0.55));

switch (vfx_type) {
    case "slash":
        var _base_ang = (facing >= 0) ? 0 : 180;
        var _arc_r = radius * (0.65 + 0.35 * _t);
        draw_set_alpha(_a * 0.9);
        draw_set_color(col);
        draw_primitive_begin(pr_linestrip);
        for (var s = -4; s <= 4; s++) {
            var _ang = _base_ang + s * 16;
            draw_vertex(x + lengthdir_x(_arc_r, _ang), y + lengthdir_y(_arc_r * 0.72, _ang));
        }
        draw_primitive_end();

        draw_set_color(global.ui.ivory);
        draw_primitive_begin(pr_linestrip);
        for (var s2 = -3; s2 <= 3; s2++) {
            var _ang2 = _base_ang + s2 * 16;
            draw_vertex(x + lengthdir_x(_arc_r * 0.86, _ang2), y + lengthdir_y(_arc_r * 0.62, _ang2));
        }
        draw_primitive_end();
        break;

    case "impact":
        draw_set_alpha(_a * 0.85);
        draw_set_color(col);
        draw_circle(x, y, _r, true);
        for (var k = 0; k < 6; k++) {
            var _ka = k * 60 + _t * 25;
            draw_line_width(
                x + lengthdir_x(_r * 0.35, _ka), y + lengthdir_y(_r * 0.35, _ka),
                x + lengthdir_x(_r * 1.1, _ka), y + lengthdir_y(_r * 1.1, _ka),
                2
            );
        }
        break;

    case "arcane":
        draw_set_alpha(_a * 0.25);
        draw_set_color(col);
        draw_circle(x, y, _r * 0.85, false);
        draw_set_alpha(_a * 0.9);
        draw_circle(x, y, _r, true);
        var _rot = _t * 90;
        draw_primitive_begin(pr_linestrip);
        for (var d = 0; d <= 4; d++) {
            var _da = _rot + d * 90;
            draw_vertex(x + lengthdir_x(_r * 0.78, _da), y + lengthdir_y(_r * 0.78, _da));
        }
        draw_primitive_end();
        break;

    case "heal":
        var _hy = y - _t * 14;
        draw_set_alpha(_a * 0.85);
        draw_set_color(col);
        draw_circle(x, y, _r * 0.8, true);
        draw_set_color(global.ui.ivory);
        draw_line_width(x - 6, _hy, x + 6, _hy, 2);
        draw_line_width(x, _hy - 6, x, _hy + 6, 2);
        break;

    case "boss_slam":
        draw_set_alpha(_a * 0.24);
        draw_set_color(col);
        draw_circle(x, y, _r, false);
        draw_set_alpha(_a * 0.95);
        draw_circle(x, y, _r, true);
        draw_circle(x, y, max(2, _r - 3), true);
        draw_set_color(global.ui.brass);
        for (var b = 0; b < 8; b++) {
            var _ba = b * 45;
            draw_line_width(
                x + lengthdir_x(_r * 0.5, _ba), y + lengthdir_y(_r * 0.5, _ba),
                x + lengthdir_x(_r * 1.08, _ba), y + lengthdir_y(_r * 1.08, _ba),
                2
            );
        }
        break;

    default:
        draw_set_alpha(_a * 0.85);
        draw_set_color(col);
        draw_circle(x, y, _r, true);
        draw_circle(x, y, max(1, _r - 1), true);
        break;
}

draw_set_alpha(1);
draw_set_color(c_white);
