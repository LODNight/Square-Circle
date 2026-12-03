/// @desc Initialize shared Tabletop Wood & Parchment color palette
function scr_ui_palette() {
    global.ui = {
        walnut: make_color_rgb(59, 38, 24),         // #3B2618
        walnut_dark: make_color_rgb(38, 24, 15),    // #26180F
        oak: make_color_rgb(107, 71, 43),           // #6B472B
        oak_light: make_color_rgb(138, 96, 60),     // #8A603C
        wood_disabled: make_color_rgb(87, 65, 49),  // #574131

        felt: make_color_rgb(46, 79, 62),           // #2E4F3E
        felt_dark: make_color_rgb(31, 56, 44),      // #1F382C
        felt_light: make_color_rgb(62, 104, 82),    // #3E6852

        parchment: make_color_rgb(242, 230, 206),      // #F2E6CE
        parchment_dark: make_color_rgb(220, 203, 171), // #DCCBAB
        ivory: make_color_rgb(247, 239, 224),          // #F7EFE0
        ivory_edge: make_color_rgb(201, 182, 147),     // #C9B693

        ink: make_color_rgb(42, 29, 21),            // #2A1D15
        ink_muted: make_color_rgb(106, 86, 68),     // #6A5644

        wax: make_color_rgb(155, 44, 44),           // #9B2C2C
        wax_hover: make_color_rgb(182, 54, 52),     // #B63634
        wax_boss: make_color_rgb(122, 24, 32),      // #7A1820
        wax_disabled: make_color_rgb(140, 119, 101),// #8C7765

        brass: make_color_rgb(201, 150, 59),        // #C9963B
        brass_dark: make_color_rgb(138, 99, 38),    // #8A6326

        emerald: make_color_rgb(62, 128, 82),       // #3E8052
        heal_green: make_color_rgb(62, 148, 88),    // #3E9458
        crimson_hp: make_color_rgb(168, 56, 52)     // #A83834
    };
}

/// @desc Draw carved walnut wood panel with subtle grain & beveled edge
function scr_ui_draw_wood_panel(_x1, _y1, _x2, _y2, _draw_rivets = false) {
    draw_set_color(global.ui.walnut);
    draw_rectangle(_x1, _y1, _x2, _y2, false);

    // Deterministic horizontal wood grain lines
    var _row = 0;
    for (var _gy = _y1 + 10; _gy < _y2 - 6; _gy += 14) {
        draw_set_alpha(0.18);
        draw_set_color(((_row mod 2) == 0) ? global.ui.oak : global.ui.walnut_dark);
        draw_line(_x1 + 6, _gy, _x2 - 6, _gy);
        _row++;
    }

    // Beveled edge & brass hairline
    draw_set_alpha(1);
    draw_set_color(global.ui.oak_light);
    draw_line_width(_x1, _y1 + 1, _x2, _y1 + 1, 2);

    draw_set_color(global.ui.walnut_dark);
    draw_rectangle(_x1, _y1, _x2, _y2, true);
    draw_line(_x1, _y2 - 1, _x2, _y2 - 1);

    draw_set_color(global.ui.brass_dark);
    draw_rectangle(_x1 + 4, _y1 + 4, _x2 - 4, _y2 - 4, true);

    if (_draw_rivets) {
        var _off = 12;
        var _pts = [
            [_x1 + _off, _y1 + _off],
            [_x2 - _off, _y1 + _off],
            [_x1 + _off, _y2 - _off],
            [_x2 - _off, _y2 - _off]
        ];
        for (var i = 0; i < 4; i++) {
            draw_set_color(global.ui.walnut_dark);
            draw_circle(_pts[i][0] + 1, _pts[i][1] + 1, 4, false);
            draw_set_color(global.ui.brass);
            draw_circle(_pts[i][0], _pts[i][1], 4, false);
            draw_set_color(global.ui.ivory);
            draw_point(_pts[i][0] - 1, _pts[i][1] - 1);
        }
    }

    draw_set_alpha(1);
    draw_set_color(c_white);
}

/// @desc Draw recessed baize felt dice tray with optional lantern roll spotlight
function scr_ui_draw_felt_tray(_x1, _y1, _x2, _y2, _spotlight_alpha) {
    // Carved outer oak lip
    draw_set_color(global.ui.walnut_dark);
    draw_rectangle(_x1 - 2, _y1 - 2, _x2 + 2, _y2 + 2, false);
    draw_set_color(global.ui.oak);
    draw_rectangle(_x1 - 2, _y1 - 2, _x2 + 2, _y2 + 2, true);

    // Felt pit interior
    draw_set_color(global.ui.felt);
    draw_rectangle(_x1, _y1, _x2, _y2, false);

    // Inner recessed lip shadow (top & left)
    draw_set_alpha(0.45);
    draw_set_color(global.ui.felt_dark);
    draw_rectangle(_x1, _y1, _x2, _y1 + 6, false);
    draw_rectangle(_x1, _y1, _x1 + 6, _y2, false);

    // Subtle felt weave / stipple texture
    draw_set_alpha(0.14);
    draw_set_color(global.ui.felt_light);
    for (var _fx = _x1 + 12; _fx < _x2 - 10; _fx += 22) {
        for (var _fy = _y1 + 12; _fy < _y2 - 10; _fy += 18) {
            var _jx = ((_fx * 13 + _fy * 7) mod 7) - 3;
            draw_point(_fx + _jx, _fy);
        }
    }

    // Warm brass lantern spotlight when rolling dice
    if (_spotlight_alpha > 0.01) {
        var _cx = (_x1 + _x2) * 0.5;
        var _cy = _y1 + (_y2 - _y1) * 0.40;
        draw_set_color(global.ui.brass);
        draw_set_alpha(_spotlight_alpha * 0.14);
        draw_ellipse(_cx - 210, _cy - 48, _cx + 210, _cy + 48, false);
        draw_set_alpha(_spotlight_alpha * 0.18);
        draw_ellipse(_cx - 140, _cy - 34, _cx + 140, _cy + 34, false);
        draw_set_alpha(_spotlight_alpha * 0.65);
        draw_rectangle(_x1 + 1, _y1 + 1, _x2 - 1, _y2 - 1, true);
    }

    draw_set_alpha(1);
    draw_set_color(global.ui.brass_dark);
    draw_rectangle(_x1, _y1, _x2, _y2, true);
    draw_set_color(c_white);
}

/// @desc Draw elevated aged parchment hero card with rarity frame & header band
function scr_ui_draw_parchment_card(_x1, _y1, _x2, _y2, _rarity_col, _header_h) {
    // Paper drop shadow on wooden table
    draw_set_alpha(0.38);
    draw_set_color(global.ui.walnut_dark);
    draw_rectangle(_x1 + 4, _y1 + 6, _x2 + 4, _y2 + 6, false);

    // Main aged parchment sheet
    draw_set_alpha(1);
    draw_set_color(global.ui.parchment);
    draw_rectangle(_x1, _y1, _x2, _y2, false);

    // Subtle cream highlight at top & aged bottom edge
    draw_set_color(global.ui.ivory);
    draw_rectangle(_x1 + 2, _y1 + 2, _x2 - 2, _y1 + 10, false);
    draw_set_color(global.ui.parchment_dark);
    draw_rectangle(_x1 + 2, _y2 - 5, _x2 - 2, _y2 - 2, false);

    // Rarity header tint band
    if (_header_h > 0) {
        draw_set_alpha(0.22);
        draw_set_color(_rarity_col);
        draw_rectangle(_x1 + 3, _y1 + 3, _x2 - 3, _y1 + _header_h, false);
        draw_set_alpha(0.75);
        draw_line_width(_x1 + 8, _y1 + _header_h, _x2 - 8, _y1 + _header_h, 1);
    }

    // Double frame (outer walnut, inner rarity pigment)
    draw_set_alpha(1);
    draw_set_color(global.ui.walnut_dark);
    draw_rectangle(_x1, _y1, _x2, _y2, true);
    draw_set_color(_rarity_col);
    draw_rectangle(_x1 + 3, _y1 + 3, _x2 - 3, _y2 - 3, true);

    // Stepped rarity corner brackets
    var _c = 9;
    draw_line_width(_x1 + 3, _y1 + 3, _x1 + 3 + _c, _y1 + 3, 2);
    draw_line_width(_x1 + 3, _y1 + 3, _x1 + 3, _y1 + 3 + _c, 2);
    draw_line_width(_x2 - 3 - _c, _y1 + 3, _x2 - 3, _y1 + 3, 2);
    draw_line_width(_x2 - 3, _y1 + 3, _x2 - 3, _y1 + 3 + _c, 2);
    draw_line_width(_x1 + 3, _y2 - 3, _x1 + 3 + _c, _y2 - 3, 2);
    draw_line_width(_x1 + 3, _y2 - 3 - _c, _x1 + 3, _y2 - 3, 2);
    draw_line_width(_x2 - 3 - _c, _y2 - 3, _x2 - 3, _y2 - 3, 2);
    draw_line_width(_x2 - 3, _y2 - 3 - _c, _x2 - 3, _y2 - 3, 2);

    draw_set_color(c_white);
}

/// @desc Draw dominant Crimson Wax & Burnished Brass primary action button
function scr_ui_draw_wax_button(_x1, _y1, _x2, _y2, _title, _sub, _enabled, _hovered, _is_boss) {
    // Ground shadow
    draw_set_alpha(0.40);
    draw_set_color(global.ui.walnut_dark);
    draw_rectangle(_x1 + 3, _y1 + 4, _x2 + 3, _y2 + 4, false);
    draw_set_alpha(1);

    var _fill = global.ui.wax_disabled;
    if (_enabled) {
        if (_is_boss) {
            _fill = _hovered ? global.ui.wax_hover : global.ui.wax_boss;
        } else {
            _fill = _hovered ? global.ui.wax_hover : global.ui.wax;
        }
    }

    draw_set_color(_fill);
    draw_rectangle(_x1, _y1, _x2, _y2, false);

    // Top warm highlight & bottom bevel
    if (_enabled) {
        draw_set_alpha(0.28);
        draw_set_color(global.ui.parchment);
        draw_rectangle(_x1 + 3, _y1 + 3, _x2 - 3, _y1 + 8, false);
        draw_set_alpha(0.32);
        draw_set_color(global.ui.walnut_dark);
        draw_rectangle(_x1 + 3, _y2 - 8, _x2 - 3, _y2 - 3, false);
    }

    // Double brass border
    draw_set_alpha(1);
    draw_set_color(global.ui.walnut_dark);
    draw_rectangle(_x1, _y1, _x2, _y2, true);
    draw_set_color(_enabled ? global.ui.brass : global.ui.brass_dark);
    draw_rectangle(_x1 + 2, _y1 + 2, _x2 - 2, _y2 - 2, true);
    draw_rectangle(_x1 + 4, _y1 + 4, _x2 - 4, _y2 - 4, true);

    var _cx = (_x1 + _x2) * 0.5;
    var _cy = (_y1 + _y2) * 0.5;

    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);

    draw_set_font(fnt_title);
    draw_set_color(global.ui.walnut_dark);
    draw_text(_cx + 1, _cy - 10 + 1, _title);
    draw_set_color(_enabled ? global.ui.ivory : global.ui.parchment_dark);
    draw_text(_cx, _cy - 10, _title);

    if (_sub != "") {
        draw_set_font(fnt_caption);
        draw_set_color(_enabled ? global.ui.parchment : global.ui.parchment_dark);
        draw_text(_cx, _cy + 16, _sub);
    }

    draw_set_font(-1);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(c_white);
}

/// @desc Draw secondary oak wood button with brass/pigment highlight
function scr_ui_draw_wood_button(_x1, _y1, _x2, _y2, _label, _enabled, _hovered, _accent_col) {
    draw_set_alpha(0.30);
    draw_set_color(global.ui.walnut_dark);
    draw_rectangle(_x1 + 2, _y1 + 2, _x2 + 2, _y2 + 2, false);
    draw_set_alpha(1);

    var _fill = _enabled ? (_hovered ? global.ui.oak_light : global.ui.oak) : global.ui.wood_disabled;
    draw_set_color(_fill);
    draw_rectangle(_x1, _y1, _x2, _y2, false);

    if (_enabled) {
        draw_set_alpha(0.22);
        draw_set_color(global.ui.parchment);
        draw_line(_x1 + 2, _y1 + 2, _x2 - 2, _y1 + 2);
    }

    draw_set_alpha(1);
    draw_set_color(global.ui.walnut_dark);
    draw_rectangle(_x1, _y1, _x2, _y2, true);
    draw_set_color(_enabled ? _accent_col : global.ui.brass_dark);
    draw_rectangle(_x1 + 1, _y1 + 1, _x2 - 1, _y2 - 1, true);

    draw_set_font(fnt_body);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_color(_enabled ? global.ui.ivory : global.ui.parchment_dark);
    draw_text((_x1 + _x2) * 0.5, (_y1 + _y2) * 0.5, _label);

    draw_set_font(-1);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(c_white);
}

/// @desc Custom tabletop HP bar (muted emerald/crimson with walnut & brass frame)
function scr_ui_draw_hp_bar(_x1, _y1, _x2, _y2, _pct, _is_ally) {
    var _p = clamp(_pct, 0, 100) * 0.01;
    var _fw = (_x2 - _x1 - 2) * _p;

    draw_set_color(global.ui.walnut_dark);
    draw_rectangle(_x1, _y1, _x2, _y2, false);

    if (_fw > 0.5) {
        var _col = _is_ally ? ((_p < 0.3) ? global.ui.crimson_hp : global.ui.emerald) : global.ui.crimson_hp;
        draw_set_color(_col);
        draw_rectangle(_x1 + 1, _y1 + 1, _x1 + 1 + _fw, _y2 - 1, false);

        draw_set_alpha(0.25);
        draw_set_color(global.ui.ivory);
        draw_line(_x1 + 1, _y1 + 1, _x1 + 1 + _fw, _y1 + 1);
        draw_set_alpha(1);
    }

    draw_set_color(global.ui.brass_dark);
    draw_rectangle(_x1, _y1, _x2, _y2, true);
    draw_set_color(c_white);
}

/// @desc Draw inscribed tactical summoning circle on battle mat
function scr_ui_draw_magic_circle(_x1, _y1, _x2, _y2, _is_prep, _absorb_mode) {
    var _cx = (_x1 + _x2) * 0.5;
    var _cy = (_y1 + _y2) * 0.5;
    var _rx = (_x2 - _x1) * 0.48;
    var _ry = (_y2 - _y1) * 0.46;

    var _alpha = _is_prep ? (_absorb_mode ? 0.72 : 0.44) : 0.14;
    var _col = _absorb_mode ? global.ui.ivory : global.ui.parchment;

    // Subtle warm chalk aura inside circle during prep
    if (_is_prep) {
        draw_set_alpha(0.06);
        draw_set_color(global.ui.parchment);
        draw_ellipse(_cx - _rx, _cy - _ry, _cx + _rx, _cy + _ry, false);
    }

    // Outer & inner concentric chalk-gold rings
    draw_set_alpha(_alpha);
    draw_set_color(_col);
    draw_primitive_begin(pr_linestrip);
    for (var s = 0; s <= 48; s++) {
        var _ang = (s / 48) * pi * 2;
        draw_vertex(_cx + cos(_ang) * _rx, _cy + sin(_ang) * _ry);
    }
    draw_primitive_end();

    draw_set_alpha(_alpha * 0.7);
    draw_set_color(global.ui.brass);
    draw_primitive_begin(pr_linestrip);
    for (var s2 = 0; s2 <= 48; s2++) {
        var _ang2 = (s2 / 48) * pi * 2;
        draw_vertex(_cx + cos(_ang2) * (_rx * 0.86), _cy + sin(_ang2) * (_ry * 0.86));
    }
    draw_primitive_end();

    // 12 radial rune tick marks
    draw_set_alpha(_alpha * 0.85);
    draw_set_color(_col);
    for (var k = 0; k < 12; k++) {
        var _a = (k / 12) * pi * 2;
        var _ox = _cx + cos(_a) * _rx;
        var _oy = _cy + sin(_a) * _ry;
        var _ix = _cx + cos(_a) * (_rx * 0.91);
        var _iy = _cy + sin(_a) * (_ry * 0.91);
        draw_line(_ox, _oy, _ix, _iy);
    }

    // 4 cardinal diamond markers (N/S/E/W)
    var _card = [
        [_cx, _cy - _ry],
        [_cx + _rx, _cy],
        [_cx, _cy + _ry],
        [_cx - _rx, _cy]
    ];
    draw_set_color(global.ui.brass);
    for (var c = 0; c < 4; c++) {
        var _px = _card[c][0];
        var _py = _card[c][1];
        draw_primitive_begin(pr_linestrip);
        draw_vertex(_px, _py - 5);
        draw_vertex(_px + 5, _py);
        draw_vertex(_px, _py + 5);
        draw_vertex(_px - 5, _py);
        draw_vertex(_px, _py - 5);
        draw_primitive_end();
    }

    if (_is_prep) {
        draw_set_font(fnt_caption);
        draw_set_halign(fa_center);
        draw_set_valign(fa_bottom);
        draw_set_alpha(0.75);
        draw_set_color(global.ui.walnut_dark);
        draw_text(_cx + 1, _y2 + 1, scr_loc("circle_drag_hint"));
        draw_set_color(global.ui.parchment);
        draw_text(_cx, _y2, scr_loc("circle_drag_hint"));
    }

    draw_set_font(-1);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_alpha(1);
    draw_set_color(c_white);
}

/// @desc Procedural geometric tabletop pawn renderer for units without sprites yet
function scr_draw_unit_shape(_inst) {
    with (_inst) {
        var _dir = (image_xscale >= 0) ? 1 : -1;
        var _flash = (image_blend != base_tint);
        var _bob = 0;
        var _lunge = 0;

        if (state == UNIT_STATE.MOVE) {
            _bob = abs(sin(current_time * 0.015 + real(id) * 0.7)) * 3;
        } else if (state == UNIT_STATE.ATTACK && atk_speed > 0 && attack_timer < 24) {
            var _ap = 1 - clamp(attack_timer / 24, 0, 1);
            _lunge = sin(_ap * pi) * 7 * _dir;
        } else {
            _bob = sin(current_time * 0.005 + real(id) * 0.5) * 1.2;
        }

        var _cx = x + _lunge;
        var _cy = y - _bob;
        var _outline = global.ui.walnut_dark;

        draw_set_alpha(image_alpha * 0.35);
        draw_set_color(global.ui.walnut_dark);
        var _sr = is_boss ? 24 : 15;
        draw_ellipse(x - _sr, y - 5, x + _sr, y + 6, false);
        draw_set_alpha(image_alpha);

        switch (shape_style) {
            case "goblin_archer":
                var _body_c = _flash ? global.ui.ivory : make_color_rgb(92, 128, 66);
                var _hood_c = _flash ? global.ui.ivory : make_color_rgb(66, 94, 48);
                // Body tunic
                draw_set_color(_body_c);
                draw_rectangle(_cx - 9, _cy - 26, _cx + 9, _cy - 4, false);
                draw_set_color(_outline);
                draw_rectangle(_cx - 9, _cy - 26, _cx + 9, _cy - 4, true);
                // Head circle + pointed hood triangle
                draw_set_color(_body_c);
                draw_circle(_cx, _cy - 34, 8, false);
                draw_set_color(_outline);
                draw_circle(_cx, _cy - 34, 8, true);
                draw_set_color(_hood_c);
                draw_triangle(_cx - 10, _cy - 34, _cx + 10, _cy - 34, _cx - 4 * _dir, _cy - 49, false);
                draw_set_color(_outline);
                draw_triangle(_cx - 10, _cy - 34, _cx + 10, _cy - 34, _cx - 4 * _dir, _cy - 49, true);
                // Wooden bow arc
                draw_set_color(global.ui.brass);
                draw_line_width(_cx + 8 * _dir, _cy - 28, _cx + 14 * _dir, _cy - 17, 2);
                draw_line_width(_cx + 14 * _dir, _cy - 17, _cx + 8 * _dir, _cy - 6, 2);
                break;

            case "orc_brute":
                var _skin_c = _flash ? global.ui.ivory : make_color_rgb(82, 108, 68);
                var _armor_c = _flash ? global.ui.ivory : make_color_rgb(98, 104, 114);
                // Heavy armored square torso
                draw_set_color(_armor_c);
                draw_rectangle(_cx - 16, _cy - 34, _cx + 16, _cy - 2, false);
                draw_set_color(_outline);
                draw_rectangle(_cx - 16, _cy - 34, _cx + 16, _cy - 2, true);
                // Head
                draw_set_color(_skin_c);
                draw_rectangle(_cx - 10, _cy - 48, _cx + 10, _cy - 32, false);
                draw_set_color(_outline);
                draw_rectangle(_cx - 10, _cy - 48, _cx + 10, _cy - 32, true);
                // Front riveted tower shield
                var _sx1 = _cx + ((_dir > 0) ? 8 : -20);
                var _sx2 = _sx1 + 12;
                draw_set_color(global.ui.brass_dark);
                draw_rectangle(_sx1, _cy - 36, _sx2, _cy, false);
                draw_set_color(global.ui.brass);
                draw_rectangle(_sx1 + 2, _cy - 34, _sx2 - 2, _cy - 2, true);
                draw_set_color(_outline);
                draw_rectangle(_sx1, _cy - 36, _sx2, _cy, true);
                break;

            case "boss_warlord":
                var _w_body = _flash ? global.ui.ivory : global.ui.wax_boss;
                var _w_iron = _flash ? global.ui.ivory : make_color_rgb(76, 68, 72);
                // Massive armored torso
                draw_set_color(_w_iron);
                draw_rectangle(_cx - 24, _cy - 52, _cx + 24, _cy - 2, false);
                draw_set_color(_w_body);
                draw_rectangle(_cx - 18, _cy - 46, _cx + 18, _cy - 8, false);
                draw_set_color(_outline);
                draw_rectangle(_cx - 24, _cy - 52, _cx + 24, _cy - 2, true);
                // Head & horned brass crown
                draw_set_color(_w_iron);
                draw_rectangle(_cx - 13, _cy - 70, _cx + 13, _cy - 48, false);
                draw_set_color(_outline);
                draw_rectangle(_cx - 13, _cy - 70, _cx + 13, _cy - 48, true);
                draw_set_color(global.ui.brass);
                draw_triangle(_cx - 13, _cy - 68, _cx - 5, _cy - 68, _cx - 19, _cy - 83, false);
                draw_triangle(_cx + 5, _cy - 68, _cx + 13, _cy - 68, _cx + 19, _cy - 83, false);
                // Heavy war-axe
                draw_set_color(global.ui.oak);
                draw_line_width(_cx + 22 * _dir, _cy - 6, _cx + 26 * _dir, _cy - 58, 4);
                draw_set_color(global.ui.ivory_edge);
                draw_rectangle(_cx + 18 * _dir, _cy - 62, _cx + 34 * _dir, _cy - 42, false);
                draw_set_color(_outline);
                draw_rectangle(_cx + 18 * _dir, _cy - 62, _cx + 34 * _dir, _cy - 42, true);
                break;

            case "boss_dread":
                var _d_robe = _flash ? global.ui.ivory : make_color_rgb(72, 42, 98);
                var _d_core = _flash ? global.ui.ivory : global.ui.wax;
                // Tall diamond/triangle robe silhouette
                draw_set_color(_d_robe);
                draw_triangle(_cx - 22, _cy - 2, _cx + 22, _cy - 2, _cx, _cy - 68, false);
                draw_set_color(_outline);
                draw_triangle(_cx - 22, _cy - 2, _cx + 22, _cy - 2, _cx, _cy - 68, true);
                // Floating brass halo & crimson core
                draw_set_color(global.ui.brass);
                draw_circle(_cx, _cy - 58, 12, true);
                draw_set_color(_d_core);
                draw_circle(_cx, _cy - 34, 8, false);
                draw_set_color(global.ui.ivory);
                draw_circle(_cx, _cy - 34, 3, false);
                // Arcane staff
                draw_set_color(global.ui.walnut_dark);
                draw_line_width(_cx + 18 * _dir, _cy - 2, _cx + 22 * _dir, _cy - 64, 3);
                draw_set_color(make_color_rgb(180, 72, 132));
                draw_circle(_cx + 22 * _dir, _cy - 66, 6, false);
                break;

            default:
                draw_set_color(_flash ? global.ui.ivory : global.ui.wax);
                draw_rectangle(_cx - 12, _cy - 30, _cx + 12, _cy - 2, false);
                draw_circle(_cx, _cy - 38, 9, false);
                draw_set_color(_outline);
                draw_rectangle(_cx - 12, _cy - 30, _cx + 12, _cy - 2, true);
                draw_circle(_cx, _cy - 38, 9, true);
                break;
        }

        draw_set_alpha(1);
        draw_set_color(c_white);
    }
}
