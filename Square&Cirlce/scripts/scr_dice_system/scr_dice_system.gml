/// @desc Return exact 3d6 rarity probability distribution (216 total combinations)
function scr_dice_get_rarity_odds() {
    return [
        { rarity: HERO_RARITY.COMMON,    min_sum: 3,  max_sum: 8,  ways: 56, pct: 25.9 },
        { rarity: HERO_RARITY.UNCOMMON,  min_sum: 9,  max_sum: 11, ways: 79, pct: 36.6 },
        { rarity: HERO_RARITY.RARE,      min_sum: 12, max_sum: 13, ways: 46, pct: 21.3 },
        { rarity: HERO_RARITY.EPIC,      min_sum: 14, max_sum: 15, ways: 25, pct: 11.6 },
        { rarity: HERO_RARITY.LEGENDARY, min_sum: 16, max_sum: 17, ways: 9,  pct: 4.2  },
        { rarity: HERO_RARITY.MYSTIC,    min_sum: 18, max_sum: 18, ways: 1,  pct: 0.46 }
    ];
}

/// @desc Map 3d6 sum (3..18) to HERO_RARITY
function scr_dice_sum_to_rarity(_sum) {
    if (_sum <= 8) return HERO_RARITY.COMMON;
    if (_sum <= 11) return HERO_RARITY.UNCOMMON;
    if (_sum <= 13) return HERO_RARITY.RARE;
    if (_sum <= 15) return HERO_RARITY.EPIC;
    if (_sum <= 17) return HERO_RARITY.LEGENDARY;
    return HERO_RARITY.MYSTIC;
}

/// @desc Perform 2-step dice roll: Roll 1 (1d6 role) + Roll 2 (3d6 rarity) with Epic+ pity & Relic sum bonus
function scr_dice_roll_hero(_pity_counter = 0, _sum_bonus = 0) {
    var _role_die = irandom_range(1, 6);
    var _d1 = irandom_range(1, 6);
    var _d2 = irandom_range(1, 6);
    var _d3 = irandom_range(1, 6);
    var _sum = clamp(_d1 + _d2 + _d3 + _sum_bonus, 3, 18);
    var _pity_triggered = false;

    var _pity_limit = variable_global_exists("cfg") ? global.cfg.pity_epic_threshold : 10;
    if (_pity_counter >= _pity_limit && _sum < 14) {
        _pity_triggered = true;
        while (_sum < 14) {
            _d1 = irandom_range(1, 6);
            _d2 = irandom_range(1, 6);
            _d3 = irandom_range(1, 6);
            _sum = clamp(_d1 + _d2 + _d3 + _sum_bonus, 3, 18);
        }
    }

    var _role = _role_die - 1;
    var _rarity = scr_dice_sum_to_rarity(_sum);
    var _hero = scr_hero_create(_role, _rarity);

    return {
        role_die: _role_die,
        rarity_dice: [_d1, _d2, _d3],
        rarity_sum: _sum,
        sum_bonus: _sum_bonus,
        role: _role,
        rarity: _rarity,
        pity_triggered: _pity_triggered,
        hero: _hero
    };
}

/// @desc Compute staggered bounce arc, slide, and squash-stretch for rolling dice
function scr_dice_bounce_state(_t, _stagger) {
    var _u = clamp((_t - _stagger) / max(0.01, 1 - _stagger), 0, 1);

    var _z = 0;
    if (_u < 0.48) {
        _z = sin((_u / 0.48) * pi) * 44;
    } else if (_u < 0.78) {
        _z = sin(((_u - 0.48) / 0.30) * pi) * 18;
    } else if (_u < 0.94) {
        _z = sin(((_u - 0.78) / 0.16) * pi) * 6;
    }

    var _dx = (1 - power(_u, 0.55)) * -36;
    var _dy = sin(_u * pi * 3) * (1 - _u) * 5;

    var _sq_x = 1.0;
    var _sq_y = 1.0;
    if (abs(_u - 0.48) < 0.06 || abs(_u - 0.78) < 0.05) {
        _sq_x = 1.10;
        _sq_y = 0.90;
    } else if (_z > 22) {
        _sq_x = 0.95;
        _sq_y = 1.06;
    }

    return {
        z: _z,
        dx: _dx,
        dy: _dy,
        sq_x: _sq_x,
        sq_y: _sq_y,
        rolling: (_u < 0.88)
    };
}

/// @desc Draw a 3D ivory tabletop die centered at (_cx, _cy) with elevation _z
function scr_draw_die_3d(_cx, _cy, _size, _val, _accent_col, _z, _sq_x, _sq_y, _glow_alpha) {
    var _w = _size * _sq_x;
    var _h = _size * _sq_y;
    var _hw = _w * 0.5;
    var _hh = _h * 0.5;

    // 1. Soft elliptical cast shadow on felt tray
    var _s_scale = clamp(1 - _z * 0.011, 0.45, 1.0);
    var _sx = _cx + 3 + _z * 0.14;
    var _sy = _cy + _size * 0.48;
    draw_set_alpha(0.42 * _s_scale);
    draw_set_color(global.ui.felt_dark);
    draw_ellipse(_sx - _hw * _s_scale, _sy - 5 * _s_scale, _sx + _hw * _s_scale, _sy + 6 * _s_scale, false);
    draw_set_alpha(1);

    // Elevated die center
    var _bx = _cx;
    var _by = _cy - _z;
    var _x1 = _bx - _hw;
    var _y1 = _by - _hh;
    var _x2 = _bx + _hw;
    var _y2 = _by + _hh;

    // 2. Warm brass lantern glow during roll spotlight
    if (_glow_alpha > 0.02) {
        draw_set_alpha(_glow_alpha * 0.35);
        draw_set_color(global.ui.brass);
        draw_rectangle(_x1 - 3, _y1 - 3, _x2 + 3, _y2 + 9, false);
        draw_set_alpha(1);
    }

    // 3. 3D lower bone/wood extrusion edge
    var _depth_px = 6;
    draw_set_color(global.ui.ivory_edge);
    draw_rectangle(_x1, _y2 - 1, _x2, _y2 + _depth_px, false);
    draw_set_color(global.ui.walnut_dark);
    draw_rectangle(_x1, _y2 - 1, _x2, _y2 + _depth_px, true);

    // 4. Ivory top face + cream highlight + accent border
    draw_set_color(global.ui.ivory);
    draw_rectangle(_x1, _y1, _x2, _y2, false);

    draw_set_alpha(0.75);
    draw_set_color(make_color_rgb(255, 251, 242));
    draw_line_width(_x1 + 2, _y1 + 2, _x2 - 2, _y1 + 2, 2);
    draw_set_alpha(1);

    draw_set_color(global.ui.walnut_dark);
    draw_rectangle(_x1, _y1, _x2, _y2, true);
    draw_set_color(_accent_col);
    draw_rectangle(_x1 + 2, _y1 + 2, _x2 - 2, _y2 - 2, true);

    // 5. Classic pips in Espresso Ink (Crimson Wax for Ace/1)
    var _l = _x1 + _w * 0.27;
    var _c = _bx;
    var _r = _x1 + _w * 0.73;
    var _t = _y1 + _h * 0.27;
    var _m = _by;
    var _b = _y1 + _h * 0.73;
    var _pr = max(2.2, _size * 0.085);

    draw_set_color(global.ui.ink);
    switch (_val) {
        case 1:
            draw_set_color(global.ui.wax);
            draw_circle(_c, _m, _pr * 1.30, false);
            break;
        case 2:
            draw_circle(_l, _t, _pr, false);
            draw_circle(_r, _b, _pr, false);
            break;
        case 3:
            draw_circle(_l, _t, _pr, false);
            draw_circle(_c, _m, _pr, false);
            draw_circle(_r, _b, _pr, false);
            break;
        case 4:
            draw_circle(_l, _t, _pr, false);
            draw_circle(_r, _t, _pr, false);
            draw_circle(_l, _b, _pr, false);
            draw_circle(_r, _b, _pr, false);
            break;
        case 5:
            draw_circle(_l, _t, _pr, false);
            draw_circle(_r, _t, _pr, false);
            draw_circle(_c, _m, _pr, false);
            draw_circle(_l, _b, _pr, false);
            draw_circle(_r, _b, _pr, false);
            break;
        case 6:
            draw_circle(_l, _t, _pr, false);
            draw_circle(_r, _t, _pr, false);
            draw_circle(_l, _m, _pr, false);
            draw_circle(_r, _m, _pr, false);
            draw_circle(_l, _b, _pr, false);
            draw_circle(_r, _b, _pr, false);
            break;
    }

    draw_set_color(c_white);
    draw_set_alpha(1);
}

/// @desc Flat wrapper kept for compatibility
function scr_draw_die(_x, _y, _size, _val, _border_col) {
    scr_draw_die_3d(_x + _size * 0.5, _y + _size * 0.5, _size, _val, _border_col, 0, 1, 1, 0);
}
