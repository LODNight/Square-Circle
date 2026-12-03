if (!variable_global_exists("ui")) scr_ui_palette();

// =========================================================
// 1. FAR SKY (Warm Parchment Horizon Gradient, y: 0..152)
// =========================================================
var _sky_top = make_color_rgb(229, 215, 188); // #E5D7BC
var _sky_bot = make_color_rgb(211, 188, 150); // #D3BC96
draw_rectangle_color(0, 0, 1366, 152, _sky_top, _sky_top, _sky_bot, _sky_bot, false);

// =========================================================
// 2. DISTANT HILLS & NEAR TREELINE HILLS (Parallax Layers)
// =========================================================
// Far olive-taupe ridge (#B5A486)
var _far_hill = make_color_rgb(181, 164, 134);
draw_set_color(_far_hill);
draw_ellipse(-80, 96, 360, 200, false);
draw_ellipse(240, 88, 720, 210, false);
draw_ellipse(610, 98, 1080, 205, false);
draw_ellipse(960, 86, 1440, 205, false);
draw_rectangle(0, 128, 1366, 152, false);

// Near meadow treeline hills (#7F946E)
var _near_hill = make_color_rgb(127, 148, 110);
draw_set_color(_near_hill);
draw_ellipse(-40, 114, 240, 190, false);
draw_ellipse(180, 120, 500, 195, false);
draw_ellipse(440, 112, 820, 195, false);
draw_ellipse(760, 118, 1120, 195, false);
draw_ellipse(1040, 110, 1410, 195, false);
draw_rectangle(0, 138, 1366, 152, false);

// =========================================================
// 3. CARVED WALNUT TOP BOARD RAIL (y: 148..162)
// =========================================================
draw_set_color(global.ui.walnut);
draw_rectangle(0, 148, 1366, 162, false);
draw_set_color(global.ui.oak_light);
draw_line(0, 149, 1366, 149);
draw_set_color(global.ui.brass_dark);
draw_line(0, 151, 1366, 151);
draw_set_color(global.ui.walnut_dark);
draw_line_width(0, 162, 1366, 162, 2);

// Cast rail shadow onto battle mat
draw_set_alpha(0.24);
draw_set_color(global.ui.walnut_dark);
draw_rectangle(0, 163, 1366, 171, false);
draw_set_alpha(1);

// =========================================================
// 4. TEXTURED SAGE-FELT BATTLE MAT (y: 162..596)
// =========================================================
var _mat_top = make_color_rgb(124, 156, 114); // #7C9C72
var _mat_bot = make_color_rgb(99, 130, 91);   // #63825B
draw_rectangle_color(0, 162, 1366, 596, _mat_top, _mat_top, _mat_bot, _mat_bot, false);

// Woven linen grid lines (48px subtle crosshatch)
for (var _gx = 48; _gx < 1366; _gx += 48) {
    draw_set_alpha(0.04);
    draw_set_color(((_gx mod 96) == 0) ? global.ui.ivory : global.ui.felt_dark);
    draw_line(_gx, 163, _gx, 594);
}
for (var _gy = 200; _gy < 594; _gy += 48) {
    draw_set_alpha(0.04);
    draw_set_color(((_gy mod 96) == 0) ? global.ui.ivory : global.ui.felt_dark);
    draw_line(0, _gy, 1366, _gy);
}

// Deterministic grass tufts / subtle mat texture dots
for (var _tx = 44; _tx < 1330; _tx += 68) {
    for (var _ty = 186; _ty < 576; _ty += 54) {
        var _ox = ((_tx * 17 + _ty * 31) mod 23) - 11;
        var _oy = ((_tx * 13 + _ty * 19) mod 17) - 8;
        var _px = _tx + _ox;
        var _py = _ty + _oy;
        draw_set_alpha(0.14);
        draw_set_color(global.ui.felt_dark);
        draw_line(_px, _py, _px - 3, _py - 4);
        draw_line(_px, _py, _px + 2, _py - 5);
    }
}

// Stitched parchment inner mat border
draw_set_alpha(0.45);
draw_set_color(global.ui.parchment);
draw_rectangle(16, 172, 1350, 584, true);
draw_set_alpha(0.28);
draw_set_color(global.ui.walnut_dark);
draw_rectangle(18, 174, 1348, 582, true);
draw_set_alpha(1);

// =========================================================
// 5. INSCRIBED SUMMONING CIRCLE DEPLOY ZONE
// =========================================================
if (instance_exists(obj_controller) && variable_global_exists("game_state")) {
    scr_ui_draw_magic_circle(
        obj_controller.zone_x1,
        obj_controller.zone_y1,
        obj_controller.zone_x2,
        obj_controller.zone_y2,
        global.game_state == GAME_STATE.PREP,
        obj_controller.prep_mode != PREP_MODE.NORMAL
    );
}

draw_set_alpha(1);
draw_set_color(c_white);
