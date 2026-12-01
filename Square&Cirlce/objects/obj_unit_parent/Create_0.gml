// Unit state & identity defaults
hp = max_hp;

state = UNIT_STATE.MOVE;      // IDLE, MOVE, ATTACK, DIE
target = noone;
can_attack = true;

base_xscale = 1;
base_tint = c_white;

is_hero = false;
is_boss = false;
hero_data = undefined;
role = -1;
rarity = -1;
star = 1;
rarity_color = c_white;
role_short = "";

aoe_radius = 0;
aoe_ratio = 0;
heal_ratio = 0;
is_healing_target = false;
target_recheck_timer = 0;
