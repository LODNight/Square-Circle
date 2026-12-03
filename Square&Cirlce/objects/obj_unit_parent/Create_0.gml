// Unit state & identity defaults
hp = max_hp;

state = UNIT_STATE.MOVE;      // IDLE, MOVE, ATTACK, DIE
target = noone;

base_xscale = 1;
base_yscale = 1;
base_tint = c_white;
unit_radius = 22;

spr_run = noone;
enemy_key = "";
use_shape_render = false;
shape_style = "";
proj_type = "";
boss_ability = "";
boss_attack_count = 0;
telegraph_timer = 0;
telegraph_max = 45;
telegraph_radius = 120;
wave_hp_mult = 1.0;
wave_atk_mult = 1.0;

is_hero = false;
is_boss = false;
hero_data = undefined;
role = -1;
rarity = -1;
variant = "";
skill_id = "";
lv = 1;
rarity_color = c_white;
role_short = "";

mana = 0;
max_mana = 100;
mana_gain_mult = 1.0;
shield = 0;
max_shield = 0;
reflect_ratio = 0;
retaliation_always = false;
lifesteal = 0;
crit_chance = 0;
crit_mult = 1.6;
armor_pierce_bonus = 0;
mana_on_kill_bonus = 0;
heal_on_kill_bonus = 0;
taunt_def_bonus = 0;
taunt_buff_timer = 0;
mark_timer = 0;
twin_cleave_timer = 0;
twin_cleave_rad = 0;
twin_cleave_mult = 0;

taunt_target = noone;
taunt_timer = 0;
slow_timer = 0;
burn_timer = 0;
burn_tick = 0;
burn_dmg = 0;
haste_timer = 0;

aoe_radius = 0;
aoe_ratio = 0;
heal_ratio = 0;
is_healing_target = false;
target_recheck_timer = 0;
