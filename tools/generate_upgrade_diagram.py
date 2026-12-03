#!/usr/bin/env python3
"""
Generate Mermaid upgrade-branch diagrams and reference tables for all 6 hero
classes in Square & Circle (S3: Level 1-9 + Awakening at Lv 3, 6, 9).

Usage:
    python tools/generate_upgrade_diagram.py --out docs/HERO_UPGRADE_TREE.md
"""

from __future__ import annotations

import argparse
import json
from datetime import datetime
from pathlib import Path
from typing import Any

AWAKEN_LEVELS = [3, 6, 9]
EXP_TO_NEXT_BASE = 2
LEVEL_STAT_STEP = 0.05
SELL_LEVEL_STEP = 0.10
FEED_REFUND_RATIO = 0.5
FEED_SAME_ROLE_MULT = 1.5
AWAKEN_TIER_SCALE = [1.0, 1.5, 2.0]

RARITIES = [
    {"id": "common", "name": "Common", "mult": 1.0, "sell_gold": 5, "absorb_val": 1, "variant_eligible": False, "color": "#7a7268"},
    {"id": "uncommon", "name": "Uncommon", "mult": 1.25, "sell_gold": 8, "absorb_val": 2, "variant_eligible": False, "color": "#3b7a52"},
    {"id": "rare", "name": "Rare", "mult": 1.55, "sell_gold": 12, "absorb_val": 3, "variant_eligible": False, "color": "#2e5f94"},
    {"id": "epic", "name": "Epic", "mult": 1.95, "sell_gold": 18, "absorb_val": 5, "variant_eligible": True, "color": "#6e3f8a"},
    {"id": "legendary", "name": "Legendary", "mult": 2.5, "sell_gold": 28, "absorb_val": 8, "variant_eligible": True, "color": "#b87d1c"},
    {"id": "mystic", "name": "Mystic", "mult": 3.5, "sell_gold": 50, "absorb_val": 12, "variant_eligible": False, "color": "#9b2335"},
]

GENERIC_UPGRADES = [
    {"id": "up_gen_atk", "name": "Sharpened", "stat": "+12% ATK", "t1": "+12% ATK", "t2": "+18% ATK", "t3": "+24% ATK"},
    {"id": "up_gen_hp", "name": "Fortified", "stat": "+15% HP", "t1": "+15% HP", "t2": "+22.5% HP", "t3": "+30% HP"},
    {"id": "up_gen_spd", "name": "Quick Hands", "stat": "+10% Attack Speed", "t1": "+10% ASPD", "t2": "+15% ASPD", "t3": "+20% ASPD"},
    {"id": "up_gen_vamp", "name": "Vampiric", "stat": "+8% Lifesteal", "t1": "+8% Lifesteal", "t2": "+12% Lifesteal", "t3": "+16% Lifesteal"},
    {"id": "up_gen_mana", "name": "Focus", "stat": "+15% Mana Gain", "t1": "+15% Mana", "t2": "+22.5% Mana", "t3": "+30% Mana"},
    {"id": "up_gen_def", "name": "Hardened", "stat": "+12% DEF", "t1": "+12% DEF", "t2": "+18% DEF", "t3": "+24% DEF"},
]

CLASS_TREES: list[dict[str, Any]] = [
    {
        "role": "Warrior",
        "key": "warrior",
        "base_stats": "HP 130 | ATK 18 | DEF 8 | RNG 20 | CD 45t",
        "stats": {"hp": 130, "atk": 18, "def": 8, "rng": 20, "cd": 45, "dodge": 5},
        "base_skill": "Whirlwind Cleave (80 Mana, 145% ATK AoE r=85)",
        "t1": {"id": "up_warrior_t1_wide_arc", "name": "Wide Arc", "desc": "Whirlwind +25% radius"},
        "t2": {"id": "up_warrior_t2_berserker", "name": "Berserker", "desc": "+25% ATK, -10% HP"},
        "t3": {"id": "up_warrior_t3_twin_cleave", "name": "Twin Cleave", "desc": "2nd Whirlwind after 20t (60% dmg)"},
        "variant": {
            "id": "knight",
            "name": "Ascend: Knight",
            "cond": "Epic / Legendary only (Mystic skips Ascend)",
            "mults": "HP x1.15 | ATK x1.20 | DEF x1.15",
            "hp_mult": 1.15,
            "atk_mult": 1.20,
            "def_mult": 1.15,
            "dodge_bonus": 0,
            "skill": "Royal Judgment (175% wider Cleave r=110 + 20% HP Shield)",
        },
    },
    {
        "role": "Tank",
        "key": "tank",
        "base_stats": "HP 240 | ATK 10 | DEF 18 | RNG 18 | CD 75t",
        "stats": {"hp": 240, "atk": 10, "def": 18, "rng": 18, "cd": 75, "dodge": 2},
        "base_skill": "Iron Bastion (80 Mana, 35% HP Shield + Taunt r=180)",
        "t1": {"id": "up_tank_t1_bulwark", "name": "Bulwark", "desc": "Iron Bastion shield +10% Max HP"},
        "t2": {"id": "up_tank_t2_provoke", "name": "Provoke", "desc": "Taunt +30% dur, +10 DEF while Taunting"},
        "t3": {"id": "up_tank_t3_retaliation", "name": "Retaliation", "desc": "Always reflect 15% dmg (no shield needed)"},
        "variant": {
            "id": "heavy_armor",
            "name": "Ascend: Heavy Armor",
            "cond": "Epic / Legendary only (Mystic skips Ascend)",
            "mults": "HP x1.25 | ATK x1.05 | DEF x1.30",
            "hp_mult": 1.25,
            "atk_mult": 1.05,
            "def_mult": 1.30,
            "dodge_bonus": 0,
            "skill": "Juggernaut Aegis (50% HP Shield, Taunt r=240, 25% Reflect)",
        },
    },
    {
        "role": "Assassin",
        "key": "assassin",
        "base_stats": "HP 95 | ATK 26 | DEF 4 | RNG 20 | CD 35t | Dodge 20%",
        "stats": {"hp": 95, "atk": 26, "def": 4, "rng": 20, "cd": 35, "dodge": 20},
        "base_skill": "Shadow Step (70 Mana, Blink backline 220% Crit)",
        "t1": {"id": "up_assassin_t1_lethal_edge", "name": "Lethal Edge", "desc": "+15% Crit chance"},
        "t2": {"id": "up_assassin_t2_afterimage", "name": "Afterimage", "desc": "+10% Dodge, Shadow Step -10 Mana"},
        "t3": {"id": "up_assassin_t3_reaper", "name": "Reaper", "desc": "On kill: +35 Mana & heal 15% Max HP"},
        "variant": {
            "id": "mercenary",
            "name": "Ascend: Mercenary",
            "cond": "Epic / Legendary only (Mystic skips Ascend)",
            "mults": "HP x1.10 | ATK x1.25 | DEF x1.05 | Dodge +8",
            "hp_mult": 1.10,
            "atk_mult": 1.25,
            "def_mult": 1.05,
            "dodge_bonus": 8,
            "skill": "Executioner's Mark (260% Crit, 30% heal & 35 Mana on kill)",
        },
    },
    {
        "role": "Mage",
        "key": "mage",
        "base_stats": "HP 85 | ATK 22 | DEF 3 | RNG 180 | CD 60t",
        "stats": {"hp": 85, "atk": 22, "def": 3, "rng": 180, "cd": 60, "dodge": 5},
        "base_skill": "Arcane Frost Nova (90 Mana, 135% ATK AoE + Slow + Burn)",
        "t1": {"id": "up_mage_t1_wide_nova", "name": "Wide Nova", "desc": "Nova +20% radius"},
        "t2": {"id": "up_mage_t2_searing", "name": "Searing", "desc": "Burn +40% dmg, +60 ticks"},
        "t3": {"id": "up_mage_t3_overload", "name": "Overload", "desc": "Nova +25% dmg, Max Mana +15%"},
        "variant": None,
    },
    {
        "role": "Archer",
        "key": "archer",
        "base_stats": "HP 95 | ATK 19 | DEF 4 | RNG 240 | CD 50t",
        "stats": {"hp": 95, "atk": 19, "def": 4, "rng": 240, "cd": 50, "dodge": 8},
        "base_skill": "Piercing Volley (80 Mana, 3 arrows 125% ATK, 35% pierce)",
        "t1": {"id": "up_archer_t1_piercing_tips", "name": "Piercing Tips", "desc": "+15% Armor Pierce"},
        "t2": {"id": "up_archer_t2_extra_arrows", "name": "Extra Arrows", "desc": "Volley +2 arrows"},
        "t3": {"id": "up_archer_t3_hunters_mark", "name": "Hunter's Mark", "desc": "Hit targets take +20% dmg from all sources (180t)"},
        "variant": None,
    },
    {
        "role": "Support",
        "key": "support",
        "base_stats": "HP 110 | ATK 12 | DEF 6 | RNG 170 | CD 65t",
        "stats": {"hp": 110, "atk": 12, "def": 6, "rng": 170, "cd": 65, "dodge": 5},
        "base_skill": "Sanctuary Hymn (80 Mana, Heal 2 allies 160% +30% ASPD Haste)",
        "t1": {"id": "up_support_t1_gentle_light", "name": "Gentle Light", "desc": "+20% Healing"},
        "t2": {"id": "up_support_t2_wide_hymn", "name": "Wide Hymn", "desc": "Sanctuary targets 3 allies, +20% radius"},
        "t3": {"id": "up_support_t3_aegis_hymn", "name": "Aegis Hymn", "desc": "Sanctuary grants Shield = 15% target Max HP"},
        "variant": None,
    },
]


def build_exp_table() -> list[tuple[int, int, int, float, str]]:
    rows = []
    cum = 0
    for lv in range(1, 10):
        to_next = 0 if lv == 9 else (EXP_TO_NEXT_BASE + lv)
        stat_mult = 1.0 + (lv - 1) * LEVEL_STAT_STEP
        milestone = f"Awaken Tier {AWAKEN_LEVELS.index(lv) + 1}" if lv in AWAKEN_LEVELS else "—"
        rows.append((lv, to_next, cum, stat_mult, milestone))
        cum += to_next
    return rows


def render_class_mermaid(cls: dict[str, Any]) -> list[str]:
    k = cls["key"]
    role = cls["role"]
    t1 = cls["t1"]
    t2 = cls["t2"]
    t3 = cls["t3"]
    var = cls["variant"]

    lines = [
        f"### {role}",
        "",
        f"- **Base Stats (Lv 1 Common):** `{cls['base_stats']}`",
        f"- **Base Skill:** {cls['base_skill']}",
        "",
        "```mermaid",
        "flowchart LR",
        f'    {k}_lv1["Lv 1 {role}\\nBase Skill"]',
        f'    {k}_t1{{"Lv 3 · Tier 1 (7 EXP)\\nPick 1 of 3"}}',
        f'    {k}_t1_r["Role: {t1["name"]}\\n{t1["desc"]}"]',
        f'    {k}_t1_g["Generic Pool (x1.0)\\nATK/HP/DEF/ASPD/Lifesteal/Mana"]',
        f'    {k}_t2{{"Lv 6 · Tier 2 (25 EXP)\\nPick 1 of 3"}}',
        f'    {k}_t2_r["Role: {t2["name"]}\\n{t2["desc"]}"]',
        f'    {k}_t2_g["Generic Pool (x1.5)\\nScaled +50%"]',
        f'    {k}_t3{{"Lv 9 · Tier 3 (52 EXP)\\nPick 1 of 3"}}',
        f'    {k}_t3_r["Role: {t3["name"]}\\n{t3["desc"]}"]',
        f'    {k}_t3_g["Generic Pool (x2.0)\\nScaled +100%"]',
        f'    {k}_lv1 -->|Feed EXP| {k}_t1',
        f'    {k}_t1 -->|Guaranteed 1 slot| {k}_t1_r',
        f'    {k}_t1 -->|Fill remaining| {k}_t1_g',
        f'    {k}_t1_r -->|Feed EXP| {k}_t2',
        f'    {k}_t1_g -->|Feed EXP| {k}_t2',
        f'    {k}_t2 -->|Guaranteed 1 slot| {k}_t2_r',
        f'    {k}_t2 -->|Fill remaining| {k}_t2_g',
    ]

    if var is not None:
        lines.extend([
            f'    {k}_t2_v["{var["name"]}\\n{var["mults"]}\\n{var["skill"]}"]',
            f'    {k}_t2 -->|"Epic/Legendary only"| {k}_t2_v',
            f'    {k}_t2_v -->|Feed EXP| {k}_t3',
        ])

    lines.extend([
        f'    {k}_t2_r -->|Feed EXP| {k}_t3',
        f'    {k}_t2_g -->|Feed EXP| {k}_t3',
        f'    {k}_t3 -->|Guaranteed 1 slot| {k}_t3_r',
        f'    {k}_t3 -->|Fill remaining| {k}_t3_g',
        "```",
        "",
    ])
    return lines


def generate_markdown() -> str:
    lines: list[str] = [
        "# Square & Circle — Hero Upgrade & Awakening Diagrams (S3 Spec)",
        "",
        f"- **Generated:** {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}",
        "- **Progression Model:** `Level 1..9` (`+5% HP/ATK/DEF per level`) + `Awakening` at `Lv 3, 6, 9` (3 choices per milestone)",
        "- **Variant Rule:** Only `Warrior`, `Tank`, `Assassin` at `Epic` or `Legendary` receive a guaranteed **Ascend** branch at **Tier 2 (Lv 6)**. `Mystic` and `Common..Rare` stay on base art and choose from Role + Generic options.",
        "",
        "## 1. Awakening Flow Overview",
        "",
        "```mermaid",
        "flowchart LR",
        '    ROLL["Roll / Place Hero\\nLv 1 (0 EXP)"] --> FEED["Feed Material in PREP\\n+absorb_val + 50% exp_total\\n(x1.5 if Same Role)"]',
        '    FEED -->|"Lv hits 3, 6, or 9"| QUEUE["pending_picks += 1\\n(Begin Wave Locked)"]',
        '    QUEUE --> MODAL["UPGRADE_CHOICE Modal\\n3 Options: Ascend (if eligible) + Role + Generic"]',
        '    MODAL --> APPLY["Add to hero.picks\\nRebuild hero.mods & Recalc Stats"]',
        '    APPLY -->|"pending_picks > 0"| MODAL',
        '    APPLY -->|"pending_picks == 0"| READY["Ready for COMBAT"]',
        "```",
        "",
        "## 2. Level & EXP Curve (`Lv 1..9`)",
        "",
        "| Level | EXP to Next | Cumulative EXP (`exp_total`) | Level Stat Mult (HP/ATK/DEF) | Awakening Milestone |",
        "|------:|------------:|-----------------------------:|-----------------------------:|---------------------|",
    ]

    for lv, to_next, cum, mult, ms in build_exp_table():
        next_str = "MAX" if to_next == 0 else str(to_next)
        lines.append(f"| Lv {lv} | {next_str} | {cum} | `x{mult:.2f}` | {ms} |")

    lines.extend([
        "",
        "## 3. Generic Awakening Pool (`awaken_tier_scale = [1.0, 1.5, 2.0]`)",
        "",
        "| ID | Name | Tier 1 (Lv 3) | Tier 2 (Lv 6) | Tier 3 (Lv 9) |",
        "|----|------|---------------|---------------|---------------|",
    ])
    for g in GENERIC_UPGRADES:
        lines.append(f"| `{g['id']}` | **{g['name']}** | {g['t1']} | {g['t2']} | {g['t3']} |")
    lines.append("| `up_fallback_atk` | **Fallback** | +10% ATK *(auto-granted only if pool is exhausted)* | +10% ATK | +10% ATK |")
    lines.append("")
    lines.append("## 4. Class Upgrade Branch Diagrams (All 6 Roles)")
    lines.append("")

    for cls in CLASS_TREES:
        lines.extend(render_class_mermaid(cls))

    return "\n".join(lines)


def generate_viewer_js() -> str:
    payload = {
        "generated_at": datetime.now().strftime("%Y-%m-%d %H:%M:%S"),
        "config": {
            "level_max": 9,
            "exp_to_next_base": EXP_TO_NEXT_BASE,
            "level_stat_step": LEVEL_STAT_STEP,
            "sell_level_step": SELL_LEVEL_STEP,
            "feed_refund_ratio": FEED_REFUND_RATIO,
            "feed_same_role_mult": FEED_SAME_ROLE_MULT,
            "awaken_levels": AWAKEN_LEVELS,
            "awaken_tier_scale": AWAKEN_TIER_SCALE,
        },
        "exp_curve": [
            {
                "lv": lv,
                "to_next": to_next,
                "cum_exp": cum,
                "stat_mult": round(mult, 4),
                "milestone": ms,
            }
            for lv, to_next, cum, mult, ms in build_exp_table()
        ],
        "rarities": RARITIES,
        "generic_pool": GENERIC_UPGRADES,
        "classes": CLASS_TREES,
    }
    return (
        "// Auto-generated by tools/generate_upgrade_diagram.py — DO NOT EDIT MANUALLY\n"
        f"window.UPGRADE_TREE_DATA = {json.dumps(payload, indent=2, ensure_ascii=False)};\n"
    )


def main() -> int:
    parser = argparse.ArgumentParser(description="Generate Hero Upgrade & Awakening Mermaid diagrams and viewer JS data.")
    parser.add_argument(
        "--out",
        type=str,
        default="docs/HERO_UPGRADE_TREE.md",
        help="Output Markdown file path (default: docs/HERO_UPGRADE_TREE.md)",
    )
    parser.add_argument(
        "--js",
        type=str,
        default="art/viewer/upgrade-tree-data.js",
        help="Output viewer JS data file path (default: art/viewer/upgrade-tree-data.js)",
    )
    args = parser.parse_args()

    out_path = Path(args.out)
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(generate_markdown(), encoding="utf-8")
    print(f"Generated upgrade tree diagrams ({len(CLASS_TREES)} classes): {out_path}")

    if args.js:
        js_path = Path(args.js)
        js_path.parent.mkdir(parents=True, exist_ok=True)
        js_path.write_text(generate_viewer_js(), encoding="utf-8")
        print(f"Generated viewer upgrade data: {js_path}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
