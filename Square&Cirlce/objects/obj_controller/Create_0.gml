randomize();
scr_game_data_init();
depth = -900;

// Remove any legacy towers completely (no towers in pure wave elimination mode)
with (obj_tower_player) {
    instance_destroy();
}
with (obj_tower_enemy) {
    instance_destroy();
}

// Player deployment zone (centered summoning circle on battle mat)
zone_x1 = 90;
zone_y1 = 180;
zone_x2 = 640;
zone_y2 = 540;

// Economy, lives & wave progression
gold = 50;
wave = 1;
best_wave = 1;
max_lives = 3;
lives_left = 3;
base_roll_cost = 10;
roll_cost_step = 5;
rolls_this_wave = 0;

// Unlimited fixed squad across waves
squad = [];

// 2-step dice roll state (focal highlight)
is_rolling = false;
roll_anim_timer = 0;
roll_anim_max = 42;
anim_role_die = 1;
anim_rarity_dice = [1, 1, 1];
last_roll = undefined;
pending_hero = undefined;
card_reveal_flash = 0;

// Selection, drag-and-drop & absorb state
selected_hero_idx = -1;
absorb_mode = false;
press_hero_idx = -1;
press_start_x = 0;
press_start_y = 0;
is_dragging = false;
drag_offset_x = 0;
drag_offset_y = 0;

// Active wave spawn queue
wave_queue = [];
wave_queue_idx = 0;
wave_spawn_timer = 0;

// Quiet parchment toast banner
banner_text = "Wave 1 - Roll dice to summon your first heroes";
banner_timer = 180;
banner_color = global.ui.ink;

// --- Controller Helper Methods ---

get_roll_cost = function() {
    return base_roll_cost + rolls_this_wave * roll_cost_step;
};

show_banner = function(_txt, _col, _dur = 140) {
    banner_text = _txt;
    banner_color = _col;
    banner_timer = _dur;
};

respawn_squad = function() {
    with (obj_player_unit) {
        if (object_index != obj_tower_player) {
            instance_destroy();
        }
    }

    for (var i = 0; i < array_length(squad); i++) {
        var _h = squad[i];
        var _inst = instance_create_layer(_h.home_x, _h.home_y, "Instances", obj_player_unit);
        scr_hero_apply_to_instance(_h, _inst);
        _h.inst = _inst;
    }
};

find_deploy_pos = function(_role) {
    var _r = global.role_db[_role];
    var _xmin = _r.frontline ? 400 : 130;
    var _xmax = _r.frontline ? 600 : 355;
    var _ymin = 205;
    var _ymax = 515;

    var _best_x = irandom_range(_xmin, _xmax);
    var _best_y = irandom_range(_ymin, _ymax);
    var _best_min_dist = -1;

    for (var _try = 0; _try < 20; _try++) {
        var _cx = irandom_range(_xmin, _xmax);
        var _cy = irandom_range(_ymin, _ymax);
        var _min_d = 999999;

        for (var i = 0; i < array_length(squad); i++) {
            var _d = point_distance(_cx, _cy, squad[i].home_x, squad[i].home_y);
            if (_d < _min_d) _min_d = _d;
        }

        if (_min_d >= 52) {
            return { x: _cx, y: _cy };
        }
        if (_min_d > _best_min_dist) {
            _best_min_dist = _min_d;
            _best_x = _cx;
            _best_y = _cy;
        }
    }

    return { x: _best_x, y: _best_y };
};

deploy_pending_hero = function() {
    if (pending_hero == undefined) return;

    var _pos = find_deploy_pos(pending_hero.role);
    pending_hero.home_x = _pos.x;
    pending_hero.home_y = _pos.y;

    var _inst = instance_create_layer(_pos.x, _pos.y, "Instances", obj_player_unit);
    scr_hero_apply_to_instance(pending_hero, _inst);
    pending_hero.inst = _inst;

    array_push(squad, pending_hero);
    selected_hero_idx = array_length(squad) - 1;
    pending_hero = undefined;
    absorb_mode = false;

    scr_vfx_add(_pos.x, _pos.y - 20, 40, global.ui.brass);
};

start_roll = function() {
    if (global.game_state != GAME_STATE.PREP) return;
    if (is_rolling) return;
    if (pending_hero != undefined) {
        show_banner("Choose Place, Feed, or Sell for your current hero first", global.ui.wax, 110);
        return;
    }

    var _cost = get_roll_cost();
    if (gold < _cost) {
        show_banner("Not enough gold - need " + string(_cost) + "g", global.ui.wax, 110);
        return;
    }

    gold -= _cost;
    rolls_this_wave += 1;
    last_roll = scr_dice_roll_hero();

    is_rolling = true;
    roll_anim_timer = roll_anim_max;
    card_reveal_flash = 0;
    anim_role_die = irandom_range(1, 6);
    anim_rarity_dice = [irandom_range(1, 6), irandom_range(1, 6), irandom_range(1, 6)];
    selected_hero_idx = -1;
    absorb_mode = false;
};

finish_roll = function() {
    if (!is_rolling || last_roll == undefined) return;
    is_rolling = false;
    roll_anim_timer = 0;
    pending_hero = last_roll.hero;
    card_reveal_flash = 1.0;

    var _rname = global.role_db[pending_hero.role].name;
    var _rar = global.rarity_db[pending_hero.rarity];
    show_banner("Rolled " + _rar.name + " " + _rname, _rar.color, 110);
};

start_wave = function() {
    if (global.game_state != GAME_STATE.PREP) return;
    if (is_rolling) return;
    if (pending_hero != undefined) {
        show_banner("Place, feed, or sell your rolled hero before battle", global.ui.wax, 110);
        return;
    }
    if (array_length(squad) <= 0) {
        show_banner("Place at least 1 hero on the mat first", global.ui.wax, 110);
        return;
    }

    selected_hero_idx = -1;
    absorb_mode = false;
    press_hero_idx = -1;
    is_dragging = false;

    respawn_squad();

    global.game_state = GAME_STATE.COMBAT;
    wave_queue = scr_wave_build_queue(wave);
    wave_queue_idx = 0;
    wave_spawn_timer = 30;

    if (scr_wave_is_boss(wave)) {
        show_banner("Boss Wave " + string(wave) + " - Survive or the run ends", global.ui.wax_boss, 150);
    } else {
        show_banner("Wave " + string(wave) + " engaged", global.ui.ink, 90);
    }
};

restart_game = function() {
    with (obj_player_unit) {
        if (object_index != obj_tower_player) instance_destroy();
    }
    with (obj_enemy_unit) {
        if (object_index != obj_tower_enemy) instance_destroy();
    }
    with (obj_damage_text) {
        instance_destroy();
    }

    gold = 50;
    wave = 1;
    best_wave = 1;
    lives_left = max_lives;
    rolls_this_wave = 0;
    squad = [];
    is_rolling = false;
    roll_anim_timer = 0;
    card_reveal_flash = 0;
    last_roll = undefined;
    pending_hero = undefined;
    selected_hero_idx = -1;
    absorb_mode = false;
    press_hero_idx = -1;
    is_dragging = false;
    wave_queue = [];
    wave_queue_idx = 0;
    wave_spawn_timer = 0;
    global.vfx_list = [];
    global.game_state = GAME_STATE.PREP;

    show_banner("Wave 1 - Roll dice to summon your first heroes", global.ui.ink, 180);
};
