if (!variable_global_exists("ui")) scr_ui_palette();

var _ang = point_direction(prev_x, prev_y, tx, ty);
if (point_distance(x, y, tx, ty) > 2) {
    _ang = point_direction(x, y, tx, ty);
}

switch (proj_type) {
    case "arrow":
        var _bx = x - lengthdir_x(12, _ang);
        var _by = y - lengthdir_y(12, _ang);
        var _fx = x + lengthdir_x(8, _ang);
        var _fy = y + lengthdir_y(8, _ang);

        // Motion trail
        draw_set_alpha(0.35);
        draw_set_color(proj_col);
        draw_line_width(_bx - lengthdir_x(10, _ang), _by - lengthdir_y(10, _ang), _bx, _by, 2);

        // Wooden shaft
        draw_set_alpha(1);
        draw_set_color(global.ui.walnut_dark);
        draw_line_width(_bx, _by, _fx, _fy, 3);
        draw_set_color(proj_col);
        draw_line_width(_bx, _by, _fx, _fy, 1.5);

        // Arrowhead triangle
        var _w1x = _fx - lengthdir_x(6, _ang - 32);
        var _w1y = _fy - lengthdir_y(6, _ang - 32);
        var _w2x = _fx - lengthdir_x(6, _ang + 32);
        var _w2y = _fy - lengthdir_y(6, _ang + 32);
        draw_triangle(_fx + lengthdir_x(3, _ang), _fy + lengthdir_y(3, _ang), _w1x, _w1y, _w2x, _w2y, false);
        break;

    case "orb":
        draw_set_alpha(0.35);
        draw_set_color(proj_col);
        draw_line_width(x - lengthdir_x(14, _ang), y - lengthdir_y(14, _ang), x, y, 4);
        draw_circle(x, y, 8, false);
        draw_set_alpha(0.9);
        draw_circle(x, y, 5, false);
        draw_set_color(global.ui.ivory);
        draw_circle(x, y, 2.5, false);
        break;

    case "heal":
        draw_set_alpha(0.35);
        draw_set_color(proj_col);
        draw_circle(x, y, 8, false);
        draw_set_alpha(0.95);
        draw_circle(x, y, 4.5, false);
        draw_set_color(global.ui.ivory);
        draw_line_width(x - 4, y, x + 4, y, 1.5);
        draw_line_width(x, y - 4, x, y + 4, 1.5);
        break;

    case "dark_bolt":
        var _dx1 = x + lengthdir_x(9, _ang);
        var _dy1 = y + lengthdir_y(9, _ang);
        var _dx2 = x + lengthdir_x(5, _ang + 90);
        var _dy2 = y + lengthdir_y(5, _ang + 90);
        var _dx3 = x - lengthdir_x(10, _ang);
        var _dy3 = y - lengthdir_y(10, _ang);
        var _dx4 = x + lengthdir_x(5, _ang - 90);
        var _dy4 = y + lengthdir_y(5, _ang - 90);

        draw_set_alpha(0.35);
        draw_set_color(proj_col);
        draw_line_width(_dx3 - lengthdir_x(10, _ang), _dy3 - lengthdir_y(10, _ang), _dx3, _dy3, 3);
        draw_set_alpha(0.95);
        draw_triangle(_dx1, _dy1, _dx2, _dy2, _dx3, _dy3, false);
        draw_triangle(_dx1, _dy1, _dx3, _dy3, _dx4, _dy4, false);
        draw_set_color(global.ui.wax);
        draw_circle(x, y, 2.5, false);
        break;
}

draw_set_alpha(1);
draw_set_color(c_white);
