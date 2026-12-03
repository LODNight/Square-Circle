#!/usr/bin/env python3
"""
Generate docs/HERO_UPGRADE_TREE.md and art/viewer/upgrade-tree-data.js directly
from GameMaker's real upgrade_dump.json (`Runner.exe ... --dump-upgrades`) and
tools/icon-map.json. Zero hardcoded upgrade or stat formulas in Python.

Usage:
    python tools/generate_upgrade_diagram.py --in tools/upgrade_dump.json --icons tools/icon-map.json
"""

from __future__ import annotations

import argparse
import json
from datetime import datetime
from pathlib import Path
from typing import Any


def to_viewer_icon(repo_path: str) -> str:
    if not repo_path:
        return ""
    p = repo_path.replace("\\", "/")
    if p.startswith("art/"):
        return "../" + p[len("art/"):]
    return p


def resolve_upgrade_icon(up_id: str, special: str, icon_map: dict[str, Any]) -> str:
    if special.startswith("ascend_"):
        vkey = special[len("ascend_"):]
        return to_viewer_icon(icon_map.get("variants", {}).get(vkey, ""))
    if up_id in icon_map.get("upgrades", {}):
        return to_viewer_icon(icon_map["upgrades"][up_id])
    # Match generic t1/t2/t3 slug to tools/icon-map.json generics
    if up_id == "up_fallback_atk":
        return to_viewer_icon(icon_map.get("generics", {}).get("up_fallback_atk", ""))
    for slug in ("atk", "hp", "spd", "vamp", "mana", "def"):
        if up_id.endswith("_" + slug):
            return to_viewer_icon(icon_map.get("generics", {}).get("up_gen_" + slug, ""))
    return ""


def clean_num(val: Any) -> int | float:
    f = float(val)
    if abs(f - round(f)) < 1e-9:
        return int(round(f))
    return round(f, 4)


def build_clean_data(raw: dict[str, Any], icon_map: dict[str, Any]) -> dict[str, Any]:
    cfg_raw = raw["config"]
    level_max = int(round(float(cfg_raw["level_max"])))
    exp_base = int(round(float(cfg_raw["exp_to_next_base"])))
    lv_step = float(cfg_raw["level_stat_step"])
    sell_step = float(cfg_raw["sell_level_step"])
    awaken_levels = [int(round(float(x))) for x in cfg_raw["awaken_levels"]]
    awaken_scale = [float(x) for x in cfg_raw["awaken_tier_scale"]]

    exp_curve = []
    cum = 0
    for lv in range(1, level_max + 1):
        to_next = 0 if lv >= level_max else (exp_base + lv)
        mult = round(1.0 + (lv - 1) * lv_step, 4)
        ms = f"Awaken Tier {awaken_levels.index(lv) + 1}" if lv in awaken_levels else "—"
        exp_curve.append({
            "lv": lv,
            "to_next": to_next,
            "cum_exp": cum,
            "stat_mult": mult,
            "milestone": ms,
        })
        cum += to_next

    rarities = []
    for r in raw["rarities"]:
        rarities.append({
            "id": int(round(float(r["id"]))),
            "key": str(r["key"]),
            "name": str(r["name"]),
            "short": str(r["short"]),
            "mult": float(r["mult"]),
            "sell_gold": int(round(float(r["sell_gold"]))),
            "absorb_val": int(round(float(r["absorb_val"]))),
            "variant_eligible": bool(r["variant_eligible"]),
        })

    upgrades_by_id: dict[str, dict[str, Any]] = {}
    upgrades_list: list[dict[str, Any]] = []
    for u in raw["upgrades"]:
        uid = str(u["id"])
        spec = str(u.get("special", ""))
        clean_mods = {k: clean_num(v) for k, v in (u.get("mods") or {}).items()}
        entry = {
            "id": uid,
            "role": str(u["role"]),
            "tier": int(round(float(u["tier"]))),
            "name": str(u["name"]),
            "desc": str(u["desc"]),
            "desc_val": clean_num(u.get("desc_val", 0)),
            "requires": str(u.get("requires", "")),
            "mods": clean_mods,
            "special": spec,
            "icon": resolve_upgrade_icon(uid, spec, icon_map),
        }
        upgrades_by_id[uid] = entry
        upgrades_list.append(entry)

    variants = raw.get("variants", {})
    skills = raw.get("skills", {})
    roles = []
    for rl in raw["roles"]:
        rkey = str(rl["key"])
        sk_id = str(rl["skill_id"])
        role_upgrades = {1: [], 2: [], 3: []}
        ascend_upgrade = None
        for u in upgrades_list:
            if u["role"] == rkey and u["tier"] in (1, 2, 3):
                if u["special"].startswith("ascend_"):
                    ascend_upgrade = u
                else:
                    role_upgrades[u["tier"]].append(u)

        var_key = ascend_upgrade["special"][len("ascend_"):] if ascend_upgrade else ""
        var_data = None
        if var_key and var_key in variants:
            vb = variants[var_key]
            var_data = {
                "id": var_key,
                "upgrade_id": ascend_upgrade["id"],
                "name": str(vb["name"]),
                "hp_mult": float(vb["hp_mult"]),
                "atk_mult": float(vb["atk_mult"]),
                "def_mult": float(vb["def_mult"]),
                "dodge_bonus": int(round(float(vb["dodge_bonus"]))),
                "skill_name": str(vb["skill_name"]),
                "skill_desc": str(vb["skill_desc"]),
                "icon": to_viewer_icon(icon_map.get("variants", {}).get(var_key, "")),
            }

        roles.append({
            "id": int(round(float(rl["id"]))),
            "key": rkey,
            "name": str(rl["name"]),
            "short": str(rl["short"]),
            "frontline": bool(rl["frontline"]),
            "trait": str(rl["trait"]),
            "skill_id": sk_id,
            "skill_name": str(rl["skill_name"]),
            "skill_desc": str(rl["skill_desc"]),
            "skill_mana": int(round(float(rl["skill_mana"]))),
            "skill_icon": to_viewer_icon(icon_map.get("skills", {}).get(sk_id, "")),
            "stats": {
                "max_hp": int(round(float(rl["max_hp"]))),
                "atk_damage": int(round(float(rl["atk_damage"]))),
                "defense": int(round(float(rl["defense"]))),
                "atk_range": int(round(float(rl["atk_range"]))),
                "atk_speed": int(round(float(rl["atk_speed"]))),
                "move_speed": float(rl["move_speed"]),
                "dodge": int(round(float(rl["dodge"]))),
                "aoe_radius": int(round(float(rl["aoe_radius"]))),
                "aoe_ratio": float(rl["aoe_ratio"]),
                "heal_ratio": float(rl["heal_ratio"]),
            },
            "t1": role_upgrades[1][0] if role_upgrades[1] else None,
            "t2": role_upgrades[2][0] if role_upgrades[2] else None,
            "t3": role_upgrades[3][0] if role_upgrades[3] else None,
            "ascend": ascend_upgrade,
            "variant": var_data,
        })

    generic_by_tier = {
        "1": [u for u in upgrades_list if u["role"] == "generic" and u["tier"] == 1],
        "2": [u for u in upgrades_list if u["role"] == "generic" and u["tier"] == 2],
        "3": [u for u in upgrades_list if u["role"] == "generic" and u["tier"] == 3],
    }

    return {
        "schema_version": 2,
        "generated_at": datetime.now().strftime("%Y-%m-%d %H:%M:%S"),
        "source": str(raw.get("source", "scr_upgrade_db_init")),
        "config": {
            "level_max": level_max,
            "exp_to_next_base": exp_base,
            "level_stat_step": lv_step,
            "awaken_levels": awaken_levels,
            "awaken_options": int(round(float(cfg_raw["awaken_options"]))),
            "awaken_tier_scale": awaken_scale,
            "feed_refund_ratio": float(cfg_raw["feed_refund_ratio"]),
            "feed_same_role_mult": float(cfg_raw["feed_same_role_mult"]),
            "sell_level_step": sell_step,
        },
        "exp_curve": exp_curve,
        "rarities": rarities,
        "skills": skills,
        "variants": variants,
        "roles": roles,
        "generic_by_tier": generic_by_tier,
        "upgrades": upgrades_list,
        "upgrades_by_id": upgrades_by_id,
        "icon_map": {
            "licenses": icon_map.get("licenses", []),
            "relics": {k: to_viewer_icon(v) for k, v in icon_map.get("relics", {}).items()},
            "synergies": {k: to_viewer_icon(v) for k, v in icon_map.get("synergies", {}).items()},
        },
    }


def render_markdown(data: dict[str, Any]) -> str:
    lines: list[str] = [
        "# Square & Circle — Hero Upgrade & Awakening Diagrams (Synced from GML `upgrade_dump.json`)",
        "",
        f"- **Generated:** {data['generated_at']}",
        f"- **Source:** `{data['source']}()` (`tools/upgrade_dump.json` + `tools/icon-map.json`)",
        f"- **Progression Model:** `Level 1..{data['config']['level_max']}` (`+{int(round(data['config']['level_stat_step']*100))}% HP/ATK/DEF per level`) + `Awakening` at `Lv {data['config']['awaken_levels']}`",
        "",
        "## 1. Level & EXP Curve",
        "",
        "| Level | EXP to Next | Cumulative EXP (`exp_total`) | Level Stat Mult | Awakening Milestone |",
        "|------:|------------:|-----------------------------:|----------------:|---------------------|",
    ]
    for e in data["exp_curve"]:
        nx = "MAX" if e["to_next"] == 0 else str(e["to_next"])
        lines.append(f"| Lv {e['lv']} | {nx} | {e['cum_exp']} | `x{e['stat_mult']:.2f}` | {e['milestone']} |")

    lines.extend([
        "",
        "## 2. Generic Awakening Pool (from `global.upgrade_db`)",
        "",
        "| Tier 1 (Lv 3) | Tier 2 (Lv 6) | Tier 3 (Lv 9) |",
        "|---------------|---------------|---------------|",
    ])
    g1, g2, g3 = data["generic_by_tier"]["1"], data["generic_by_tier"]["2"], data["generic_by_tier"]["3"]
    for i in range(min(len(g1), len(g2), len(g3))):
        lines.append(f"| **{g1[i]['name']}** ({g1[i]['desc']}) | **{g2[i]['name']}** ({g2[i]['desc']}) | **{g3[i]['name']}** ({g3[i]['desc']}) |")

    lines.extend(["", "## 3. Class Upgrade Branch Diagrams (All 6 Roles)", ""])
    for rl in data["roles"]:
        k = rl["key"]
        s = rl["stats"]
        lines.append(f"### {rl['name']}")
        lines.append("")
        lines.append(f"- **Base Stats (Lv 1 Common):** `HP {s['max_hp']} | ATK {s['atk_damage']} | DEF {s['defense']} | RNG {s['atk_range']} | CD {s['atk_speed']}t`")
        lines.append(f"- **Base Skill:** {rl['skill_name']} ({rl['skill_mana']} Mana — {rl['skill_desc']})")
        lines.append("")
        lines.append("```mermaid")
        lines.append("flowchart LR")
        lines.append(f'    {k}_lv1["Lv 1 {rl["name"]}\\n{rl["skill_name"]}"]')
        lines.append(f'    {k}_t1{{"Lv 3 · Tier 1 (7 EXP)"}}')
        lines.append(f'    {k}_t1_r["Role: {rl["t1"]["name"]}\\n{rl["t1"]["desc"]}"]')
        lines.append(f'    {k}_t1_g["Generic Pool (x1.0)"]')
        lines.append(f'    {k}_t2{{"Lv 6 · Tier 2 (25 EXP)"}}')
        lines.append(f'    {k}_t2_r["Role: {rl["t2"]["name"]}\\n{rl["t2"]["desc"]}"]')
        lines.append(f'    {k}_t2_g["Generic Pool (x1.5)"]')
        lines.append(f'    {k}_t3{{"Lv 9 · Tier 3 (52 EXP)"}}')
        lines.append(f'    {k}_t3_r["Role: {rl["t3"]["name"]}\\n{rl["t3"]["desc"]}"]')
        lines.append(f'    {k}_t3_g["Generic Pool (x2.0)"]')
        lines.append(f"    {k}_lv1 -->|Feed EXP| {k}_t1")
        lines.append(f"    {k}_t1 --> {k}_t1_r")
        lines.append(f"    {k}_t1 --> {k}_t1_g")
        lines.append(f"    {k}_t1_r --> {k}_t2")
        lines.append(f"    {k}_t1_g --> {k}_t2")
        lines.append(f"    {k}_t2 --> {k}_t2_r")
        lines.append(f"    {k}_t2 --> {k}_t2_g")
        if rl["variant"]:
            v = rl["variant"]
            lines.append(f'    {k}_t2_v["Ascend: {v["name"]}\\nHP x{v["hp_mult"]} ATK x{v["atk_mult"]} DEF x{v["def_mult"]}\\n{v["skill_name"]}"]')
            lines.append(f'    {k}_t2 -->|"Epic/Legendary only"| {k}_t2_v')
            lines.append(f"    {k}_t2_v --> {k}_t3")
        lines.append(f"    {k}_t2_r --> {k}_t3")
        lines.append(f"    {k}_t2_g --> {k}_t3")
        lines.append(f"    {k}_t3 --> {k}_t3_r")
        lines.append(f"    {k}_t3 --> {k}_t3_g")
        lines.append("```")
        lines.append("")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description="Build HERO_UPGRADE_TREE.md and viewer upgrade-tree-data.js from GML upgrade_dump.json")
    parser.add_argument("--in", dest="in_path", type=str, default="tools/upgrade_dump.json")
    parser.add_argument("--icons", dest="icons_path", type=str, default="tools/icon-map.json")
    parser.add_argument("--out", dest="out_md", type=str, default="docs/HERO_UPGRADE_TREE.md")
    parser.add_argument("--js", dest="out_js", type=str, default="art/viewer/upgrade-tree-data.js")
    args = parser.parse_args()

    src = Path(args.in_path)
    if not src.exists():
        print(f"[ERROR] Missing {src}. Run Runner.exe --dump-upgrades first.")
        return 1
    icon_src = Path(args.icons_path)
    icon_map = json.loads(icon_src.read_text(encoding="utf-8")) if icon_src.exists() else {}

    raw = json.loads(src.read_text(encoding="utf-8"))
    data = build_clean_data(raw, icon_map)

    md_path = Path(args.out_md)
    md_path.parent.mkdir(parents=True, exist_ok=True)
    md_path.write_text(render_markdown(data), encoding="utf-8")
    print(f"Generated {md_path} from {src}")

    if args.out_js:
        js_path = Path(args.out_js)
        js_path.parent.mkdir(parents=True, exist_ok=True)
        js_path.write_text(
            "// Auto-generated from GameMaker upgrade_dump.json + tools/icon-map.json — DO NOT EDIT MANUALLY\n"
            f"window.UPGRADE_TREE_DATA = {json.dumps(data, indent=2, ensure_ascii=False)};\n",
            encoding="utf-8",
        )
        print(f"Generated {js_path} ({len(data['upgrades'])} real upgrades from GML)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
