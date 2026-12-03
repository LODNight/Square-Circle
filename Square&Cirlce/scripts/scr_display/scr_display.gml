/// @desc Initialize base viewport dimensions and sync GUI scaling for current display
function scr_display_init() {
    global.base_w = 1366;
    global.base_h = 768;
    global.display_last_w = -1;
    global.display_last_h = -1;

    if (!window_get_fullscreen() && (display_get_width() <= 1366 || display_get_height() <= 768)) {
        window_set_size(1280, 720);
        window_center();
    }

    scr_display_sync_gui();
}

/// @desc Align GUI layer scale and offset directly to application surface bounds
function scr_display_sync_gui() {
    if (!variable_global_exists("base_w")) {
        global.base_w = 1366;
        global.base_h = 768;
    }

    var _pos = application_get_position();
    var _aw = _pos[2] - _pos[0];
    var _ah = _pos[3] - _pos[1];

    if (_aw > 0 && _ah > 0) {
        display_set_gui_maximize(_aw / global.base_w, _ah / global.base_h, _pos[0], _pos[1]);
    } else {
        display_set_gui_size(global.base_w, global.base_h);
    }
}

/// @desc Handle F11 / Alt+Enter fullscreen toggle and window resize GUI resync
function scr_display_update() {
    if (!variable_global_exists("base_w")) {
        scr_display_init();
    }

    if (keyboard_check_pressed(vk_f11) || (keyboard_check(vk_alt) && keyboard_check_pressed(vk_enter))) {
        window_set_fullscreen(!window_get_fullscreen());
        global.display_last_w = -1;
        global.display_last_h = -1;
    }

    var _ww = window_get_width();
    var _wh = window_get_height();
    if (_ww > 0 && _wh > 0 && (_ww != global.display_last_w || _wh != global.display_last_h)) {
        global.display_last_w = _ww;
        global.display_last_h = _wh;
        scr_display_sync_gui();
    }
}
