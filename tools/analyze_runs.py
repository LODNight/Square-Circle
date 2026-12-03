#!/usr/bin/env python3
"""
Analyze Square & Circle Telemetry v2 JSONL runs and emit console summary
and/or a structured Markdown balance baseline report with 95% Wilson CIs,
paired-seed A/B comparisons, and per-hero normalized role metrics.

Usage:
    python tools/analyze_runs.py priority_r4=p4.jsonl random_r4=r4.jsonl --pair priority_r4:random_r4 --markdown BALANCE_BASELINE.md --strict
"""

from __future__ import annotations

import argparse
import json
import math
import statistics
import sys
from collections import Counter, defaultdict
from datetime import datetime
from pathlib import Path
from typing import Any

# Canonical order from global.role_keys / global.role_db in scr_game_data.gml
ROLE_NAMES = ["Warrior", "Tank", "Assassin", "Mage", "Archer", "Support"]
RARITY_NAMES = ["Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic"]
THEORETICAL_3D6_PCT = [25.93, 36.57, 21.30, 11.57, 4.17, 0.46]
BOSS_WAVES = {5, 10, 15, 20}


def parse_input_spec(spec: str) -> tuple[str, Path]:
    if "=" in spec:
        label, raw_path = spec.split("=", 1)
        return label.strip(), Path(raw_path.strip())
    p = Path(spec.strip())
    return p.stem, p


def load_jsonl(path: Path) -> tuple[list[dict[str, Any]], int, int]:
    runs: list[dict[str, Any]] = []
    parse_errors = 0
    schema_errors = 0
    with path.open("r", encoding="utf-8") as fh:
        for line_no, raw in enumerate(fh, start=1):
            line = raw.strip()
            if not line:
                continue
            try:
                obj = json.loads(line)
            except json.JSONDecodeError as exc:
                parse_errors += 1
                print(f"[ERROR] {path}:{line_no} JSON parse error: {exc}", file=sys.stderr)
                continue
            if not isinstance(obj, dict) or obj.get("schema_version") != 2:
                schema_errors += 1
                print(
                    f"[ERROR] {path}:{line_no} invalid schema_version={obj.get('schema_version') if isinstance(obj, dict) else type(obj)}",
                    file=sys.stderr,
                )
                continue
            runs.append(obj)
    return runs, parse_errors, schema_errors


def pct(num: float, den: float) -> float:
    return (100.0 * num / den) if den > 0 else 0.0


def safe_mean(values: list[float]) -> float:
    return statistics.fmean(values) if values else 0.0


def safe_median(values: list[float]) -> float:
    return statistics.median(values) if values else 0.0


def wilson_ci_95(wins: int, n: int) -> tuple[float, float, float]:
    """Return (lower_pct, upper_pct, half_width_pp) for 95% Wilson score interval."""
    if n <= 0:
        return (0.0, 0.0, 0.0)
    z = 1.959963984540054
    p = wins / n
    z2 = z * z
    denom = 1.0 + z2 / n
    center = (p + z2 / (2.0 * n)) / denom
    margin = (z * math.sqrt((p * (1.0 - p) + z2 / (4.0 * n)) / n)) / denom
    lo = max(0.0, center - margin) * 100.0
    hi = min(1.0, center + margin) * 100.0
    return (lo, hi, (hi - lo) / 2.0)


def exact_mcnemar_p(a_only: int, b_only: int) -> float:
    """Two-sided exact binomial McNemar p-value for discordant pairs."""
    k = a_only + b_only
    if k == 0:
        return 1.0
    m = min(a_only, b_only)
    tail = sum(math.comb(k, i) for i in range(m + 1)) / (2 ** k)
    return min(1.0, 2.0 * tail)


def compute_stats(runs: list[dict[str, Any]]) -> dict[str, Any]:
    n = len(runs)
    outcomes = Counter(r.get("outcome", "unknown") for r in runs)
    waves_reached = [int(r.get("wave_reached", 1)) for r in runs]
    total_rolls = [int(r.get("total_rolls", 0)) for r in runs]
    gold_spent_roll = [int(r.get("gold_spent_roll", 0)) for r in runs]
    gold_end = [int(r.get("gold_end", 0)) for r in runs]
    pity_triggers = [int(r.get("pity_triggers", 0)) for r in runs]
    rescue_rolls = [int(r.get("rescue_rolls_used", 0)) for r in runs]
    seeds = [int(r.get("seed", 0)) for r in runs]
    seed_outcomes = {int(r.get("seed", 0)): r.get("outcome", "unknown") for r in runs}

    rarity_totals = [0] * 6
    role_totals = [0] * 6
    action_totals = Counter()
    death_waves = Counter()
    synergy_counts = Counter()
    synergy_wins = Counter()
    relic_counts = Counter()
    relic_wins = Counter()
    awaken_offered = Counter()
    awaken_picked = Counter()
    awaken_wins = Counter()
    variant_counts = Counter()
    squad_levels: list[int] = []

    role_dmg = [0.0] * 6
    role_taken = [0.0] * 6
    role_heal = [0.0] * 6
    role_kills = [0] * 6
    role_casts = [0] * 6
    role_instances = [0] * 6

    wave_buckets: dict[int, dict[str, Any]] = defaultdict(
        lambda: {
            "entries": 0,
            "clears": 0,
            "retries": 0,
            "defeats": 0,
            "combat_sec": [],
            "prep_sec": [],
            "gold_in": [],
            "gold_out": [],
            "gold_after": [],
            "squad_size": [],
            "heroes_dead": [],
            "retry_followed_by_clear": 0,
        }
    )

    total_retries = 0
    retry_recoveries = 0

    for r in runs:
        outcome = r.get("outcome", "unknown")
        is_win = outcome == "victory"
        if outcome == "defeat":
            death_waves[int(r.get("wave_reached", 1))] += 1

        rc = r.get("rarity_counts", [])
        for i in range(min(6, len(rc))):
            rarity_totals[i] += int(rc[i])

        rlc = r.get("role_counts", [])
        for i in range(min(6, len(rlc))):
            role_totals[i] += int(rlc[i])

        acts = r.get("actions", {})
        if isinstance(acts, dict):
            for k, v in acts.items():
                action_totals[k] += int(v)

        for syn in set(r.get("synergies_final", []) or []):
            synergy_counts[syn] += 1
            if is_win:
                synergy_wins[syn] += 1

        for rel in set(r.get("relics_picked", []) or []):
            relic_counts[rel] += 1
            if is_win:
                relic_wins[rel] += 1

        for off in r.get("awaken_offered", []) or []:
            if isinstance(off, str) and off:
                awaken_offered[off] += 1

        picked_in_run = set()
        for pk in r.get("awaken_picked", []) or []:
            if isinstance(pk, str) and pk:
                awaken_picked[pk] += 1
                picked_in_run.add(pk)
        if is_win:
            for pk in picked_in_run:
                awaken_wins[pk] += 1

        for sq in r.get("squad", []) or []:
            if isinstance(sq, dict):
                if "lv" in sq:
                    squad_levels.append(int(sq.get("lv", 1)))
                v = sq.get("variant", "")
                if v:
                    variant_counts[v] += 1

        for hs in r.get("hero_stats", []) or []:
            role_idx = int(hs.get("role", -1))
            if 0 <= role_idx < 6:
                role_instances[role_idx] += 1
                role_dmg[role_idx] += float(hs.get("dmg_dealt", 0))
                role_taken[role_idx] += float(hs.get("dmg_taken", 0))
                role_heal[role_idx] += float(hs.get("healing", 0))
                role_kills[role_idx] += int(hs.get("kills", 0))
                role_casts[role_idx] += int(hs.get("skill_casts", 0))

        w_list = r.get("waves", []) or []
        prev_retry_wave = None
        for w in w_list:
            wnum = int(w.get("wave", 0))
            if wnum <= 0:
                continue
            b = wave_buckets[wnum]
            b["entries"] += 1
            res = w.get("result", "")
            if res in ("win", "clear", "victory"):
                b["clears"] += 1
                if prev_retry_wave == wnum:
                    retry_recoveries += 1
                    b["retry_followed_by_clear"] += 1
                    prev_retry_wave = None
            elif res == "retry":
                b["retries"] += 1
                total_retries += 1
                prev_retry_wave = wnum
            elif res in ("defeat", "boss_defeat"):
                b["defeats"] += 1
                prev_retry_wave = None

            b["combat_sec"].append(float(w.get("combat_sec", 0.0)))
            b["prep_sec"].append(float(w.get("prep_sec", 0.0)))
            b["gold_in"].append(float(w.get("gold_in", 0.0)))
            b["gold_out"].append(float(w.get("gold_out", 0.0)))
            b["gold_after"].append(float(w.get("gold_after", 0.0)))
            b["squad_size"].append(float(w.get("squad_size", 0.0)))
            b["heroes_dead"].append(float(w.get("heroes_dead", 0.0)))

    ci_lo, ci_hi, ci_hw = wilson_ci_95(outcomes["victory"], n)

    return {
        "n": n,
        "seeds": seeds,
        "seed_range": f"{min(seeds)}..{max(seeds)}" if seeds else "n/a",
        "seed_outcomes": seed_outcomes,
        "outcomes": outcomes,
        "win_rate": pct(outcomes["victory"], n),
        "win_ci_lo": ci_lo,
        "win_ci_hi": ci_hi,
        "win_ci_hw": ci_hw,
        "defeat_rate": pct(outcomes["defeat"], n),
        "stuck_count": outcomes["stuck"],
        "avg_wave": safe_mean(waves_reached),
        "median_wave": safe_median(waves_reached),
        "max_wave": max(waves_reached) if waves_reached else 0,
        "avg_rolls": safe_mean(total_rolls),
        "avg_gold_spent_roll": safe_mean(gold_spent_roll),
        "avg_gold_end": safe_mean(gold_end),
        "avg_pity": safe_mean(pity_triggers),
        "avg_rescue": safe_mean(rescue_rolls),
        "rarity_totals": rarity_totals,
        "role_totals": role_totals,
        "action_totals": action_totals,
        "death_waves": death_waves,
        "synergy_counts": synergy_counts,
        "synergy_wins": synergy_wins,
        "relic_counts": relic_counts,
        "relic_wins": relic_wins,
        "awaken_offered": awaken_offered,
        "awaken_picked": awaken_picked,
        "awaken_wins": awaken_wins,
        "variant_counts": variant_counts,
        "avg_hero_lv": safe_mean(squad_levels),
        "max_hero_lv": max(squad_levels) if squad_levels else 1,
        "role_dmg": role_dmg,
        "role_taken": role_taken,
        "role_heal": role_heal,
        "role_kills": role_kills,
        "role_casts": role_casts,
        "role_instances": role_instances,
        "wave_buckets": wave_buckets,
        "total_retries": total_retries,
        "retry_recoveries": retry_recoveries,
        "retry_win_rate": pct(retry_recoveries, total_retries),
    }


def render_markdown(
    title: str,
    datasets: list[tuple[str, Path, dict[str, Any], int, int]],
    combined: dict[str, Any] | None,
    pairs: list[tuple[str, str]],
    detail_label: str = "",
) -> str:
    lines: list[str] = []
    lines.append(f"# {title}")
    lines.append("")
    lines.append(f"- **Generated:** {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")
    lines.append(f"- **Schema:** Telemetry v2 (`schema_version == 2`)")
    lines.append("- **Canonical Roles (`global.role_db`):** `0: Warrior`, `1: Tank`, `2: Assassin`, `3: Mage`, `4: Archer`, `5: Support` *(note: `vanguard_unity` is a Synergy ID, not a Role name)*")
    total_runs = sum(d[2]["n"] for d in datasets)
    total_stuck = sum(d[2]["stuck_count"] for d in datasets)
    total_errors = sum(d[3] + d[4] for d in datasets)
    lines.append(f"- **Total Runs Analyzed:** `{total_runs}` | **Stuck Runs:** `{total_stuck}` | **Parse/Schema Errors:** `{total_errors}`")
    lines.append("")

    # 1. Mode comparison summary with 95% Wilson CI & Avg End Gold
    lines.append("## 1. Run Summary by Bot Mode (with 95% Wilson CI)")
    lines.append("")
    lines.append("| Mode | Seeds | Runs | Victory (W20) | 95% Wilson CI | Defeat | Stuck | Avg Wave | Avg Rolls | Avg Roll Gold | Avg End Gold | Retry Win% |")
    lines.append("|------|-------|-----:|--------------:|---------------|-------:|------:|---------:|----------:|--------------:|-------------:|-----------:|")
    for lbl, _, st, _, _ in datasets:
        v = st["outcomes"]["victory"]
        d = st["outcomes"]["defeat"]
        s = st["stuck_count"]
        ci_str = f"[{st['win_ci_lo']:.1f}%, {st['win_ci_hi']:.1f}%] (±{st['win_ci_hw']:.1f}pp)"
        lines.append(
            f"| `{lbl}` | `{st['seed_range']}` | {st['n']} | {v} ({st['win_rate']:.1f}%) | {ci_str} | {d} ({st['defeat_rate']:.1f}%) | {s} | "
            f"{st['avg_wave']:.2f} | {st['avg_rolls']:.1f} | {st['avg_gold_spent_roll']:.1f} | {st['avg_gold_end']:.1f} | {st['retry_win_rate']:.1f}% |"
        )
    if combined is not None and len(datasets) > 1:
        v = combined["outcomes"]["victory"]
        d = combined["outcomes"]["defeat"]
        s = combined["stuck_count"]
        ci_str = f"[{combined['win_ci_lo']:.1f}%, {combined['win_ci_hi']:.1f}%] (±{combined['win_ci_hw']:.1f}pp)"
        lines.append(
            f"| **All Modes Combined** | — | {combined['n']} | {v} ({combined['win_rate']:.1f}%) | {ci_str} | {d} ({combined['defeat_rate']:.1f}%) | {s} | "
            f"{combined['avg_wave']:.2f} | {combined['avg_rolls']:.1f} | {combined['avg_gold_spent_roll']:.1f} | {combined['avg_gold_end']:.1f} | {combined['retry_win_rate']:.1f}% |"
        )
    lines.append("")

    # 1B. Paired-seed A/B Comparisons
    by_label = {lbl: st for lbl, _, st, _, _ in datasets}
    if pairs:
        lines.append("## 2. Paired-Seed A/B Comparisons (Identical Seeds)")
        lines.append("")
        lines.append("| Comparison (A vs B) | Shared Seeds | A Win% | B Win% | Delta (A−B) | A-only Wins | B-only Wins | Both Win | Both Lose | Exact McNemar p |")
        lines.append("|---------------------|-------------:|-------:|-------:|------------:|------------:|------------:|---------:|----------:|----------------:|")
        for a_lbl, b_lbl in pairs:
            if a_lbl not in by_label or b_lbl not in by_label:
                continue
            sa = by_label[a_lbl]["seed_outcomes"]
            sb = by_label[b_lbl]["seed_outcomes"]
            shared = sorted(set(sa.keys()) & set(sb.keys()))
            if not shared:
                continue
            a_only = b_only = both_w = both_l = 0
            for sd in shared:
                wa = sa[sd] == "victory"
                wb = sb[sd] == "victory"
                if wa and wb:
                    both_w += 1
                elif wa and not wb:
                    a_only += 1
                elif not wa and wb:
                    b_only += 1
                else:
                    both_l += 1
            n_sh = len(shared)
            pa = pct(both_w + a_only, n_sh)
            pb = pct(both_w + b_only, n_sh)
            pval = exact_mcnemar_p(a_only, b_only)
            lines.append(
                f"| `{a_lbl}` vs `{b_lbl}` | {n_sh} | {pa:.1f}% | {pb:.1f}% | {pa - pb:+.1f}pp | {a_only} | {b_only} | {both_w} | {both_l} | {pval:.4f} |"
            )
        lines.append("")

    if detail_label and detail_label in by_label:
        primary = by_label[detail_label]
        primary_label = detail_label
    elif combined is not None and len(datasets) > 1:
        primary = combined
        primary_label = "All Modes Combined"
    else:
        primary = datasets[0][2]
        primary_label = datasets[0][0]

    sec_offset = 3 if pairs else 2

    # Death wave histogram
    lines.append(f"## {sec_offset}. Death Wave Histogram ({primary_label})")
    lines.append("")
    total_defeats = primary["outcomes"]["defeat"]
    if total_defeats == 0:
        lines.append("No defeats recorded.")
    else:
        lines.append("| Wave | Type | Defeats | Share of Defeats | Bar |")
        lines.append("|-----:|------|--------:|-----------------:|-----|")
        for w in range(1, 21):
            cnt = primary["death_waves"].get(w, 0)
            if cnt == 0:
                continue
            share = pct(cnt, total_defeats)
            wtype = "BOSS" if w in BOSS_WAVES else "Normal"
            bar = "#" * max(1, int(round(share / 2.5)))
            lines.append(f"| W{w} | {wtype} | {cnt} | {share:.1f}% | `{bar}` |")
    lines.append("")

    # Dice Roll Distribution (Rarity & Role)
    lines.append(f"## {sec_offset + 1}. Dice Roll Distribution ({primary_label})")
    lines.append("")
    tot_rar = sum(primary["rarity_totals"])
    lines.append("### Rarity Distribution (3d6 + Pity)")
    lines.append("")
    lines.append("| Rarity | Rolls | Observed % | Theoretical 3d6 % | Delta |")
    lines.append("|--------|------:|-----------:|------------------:|------:|")
    for i, name in enumerate(RARITY_NAMES):
        obs = pct(primary["rarity_totals"][i], tot_rar)
        theo = THEORETICAL_3D6_PCT[i]
        lines.append(f"| {name} | {primary['rarity_totals'][i]} | {obs:.2f}% | {theo:.2f}% | {obs - theo:+.2f}% |")
    lines.append("")

    tot_rol = sum(primary["role_totals"])
    lines.append("### Role Distribution (1d6)")
    lines.append("")
    lines.append("| Role | Rolls | Observed % | Expected % | Delta |")
    lines.append("|------|------:|-----------:|-----------:|------:|")
    for i, name in enumerate(ROLE_NAMES):
        obs = pct(primary["role_totals"][i], tot_rol)
        lines.append(f"| {name} | {primary['role_totals'][i]} | {obs:.2f}% | 16.67% | {obs - 16.67:+.2f}% |")
    lines.append("")

    # Role Combat Contribution (Normalized per hero on board + Totals)
    lines.append(f"## {sec_offset + 2}. Role Combat Contribution — Normalized per Hero ({primary_label})")
    lines.append("")
    tot_dmg = sum(primary["role_dmg"])
    avg_dmg_per_hero = [
        (primary["role_dmg"][i] / primary["role_instances"][i]) if primary["role_instances"][i] > 0 else 0.0
        for i in range(6)
    ]
    sum_avg_dmg = sum(avg_dmg_per_hero)
    lines.append("| Role | Hero Appearances | Avg Dmg / Hero | Normalized Dmg Share | Raw Total Dmg Share | Avg Heal / Hero | Avg Kills / Hero | Avg Casts / Hero |")
    lines.append("|------|-----------------:|---------------:|---------------------:|--------------------:|----------------:|-----------------:|-----------------:|")
    for i, name in enumerate(ROLE_NAMES):
        cnt = primary["role_instances"][i]
        avg_h = (primary["role_heal"][i] / cnt) if cnt > 0 else 0.0
        avg_k = (primary["role_kills"][i] / cnt) if cnt > 0 else 0.0
        avg_c = (primary["role_casts"][i] / cnt) if cnt > 0 else 0.0
        lines.append(
            f"| {name} | {cnt} | {avg_dmg_per_hero[i]:,.1f} | {pct(avg_dmg_per_hero[i], sum_avg_dmg):.1f}% | "
            f"{pct(primary['role_dmg'][i], tot_dmg):.1f}% | {avg_h:,.1f} | {avg_k:.1f} | {avg_c:.1f} |"
        )
    lines.append("")

    # Final Synergy Activation & Relic Picks
    lines.append(f"## {sec_offset + 3}. Final Synergies & Boss Relics ({primary_label})")
    lines.append("")
    lines.append("### Synergies Active at Run End")
    lines.append("")
    lines.append("| Synergy ID | Active Runs | Activation Rate | Win Rate when Active |")
    lines.append("|------------|------------:|----------------:|---------------------:|")
    if primary["synergy_counts"]:
        for syn, cnt in primary["synergy_counts"].most_common():
            wr = pct(primary["synergy_wins"][syn], cnt)
            lines.append(f"| `{syn}` | {cnt} | {pct(cnt, primary['n']):.1f}% | {wr:.1f}% |")
    else:
        lines.append("| *(none)* | 0 | 0.0% | 0.0% |")
    lines.append("")

    lines.append("### Boss Relics Picked")
    lines.append("")
    lines.append("| Relic ID | Times Picked | Pick Rate (Runs) | Win Rate when Picked |")
    lines.append("|----------|-------------:|-----------------:|---------------------:|")
    if primary["relic_counts"]:
        for rel, cnt in primary["relic_counts"].most_common():
            wr = pct(primary["relic_wins"][rel], cnt)
            lines.append(f"| `{rel}` | {cnt} | {pct(cnt, primary['n']):.1f}% | {wr:.1f}% |")
    else:
        lines.append("| *(none)* | 0 | 0.0% | 0.0% |")
    lines.append("")

    if primary["awaken_picked"] or primary["awaken_offered"] or primary["variant_counts"]:
        lines.append(f"### Awakenings & Variants (Avg End Hero Lv: {primary['avg_hero_lv']:.2f}, Max: Lv {primary['max_hero_lv']})")
        lines.append("")
        if primary["variant_counts"]:
            lines.append("| Variant | End-of-Run Count |")
            lines.append("|---------|-----------------:|")
            for var, cnt in primary["variant_counts"].most_common():
                lines.append(f"| `{var}` | {cnt} |")
            lines.append("")
        if primary["awaken_picked"]:
            lines.append("| Upgrade ID | Offered | Picked | Pick/Offer % | Win Rate when Picked |")
            lines.append("|------------|--------:|-------:|-------------:|---------------------:|")
            for uid, pcnt in primary["awaken_picked"].most_common():
                ocnt = primary["awaken_offered"].get(uid, pcnt)
                wr = pct(primary["awaken_wins"][uid], pcnt)
                lines.append(f"| `{uid}` | {ocnt} | {pcnt} | {pct(pcnt, ocnt):.1f}% | {wr:.1f}% |")
            lines.append("")

    # Wave-by-Wave Metrics
    lines.append(f"## {sec_offset + 4}. Wave-by-Wave Combat & Economy ({primary_label})")
    lines.append("")
    lines.append("| Wave | Attempts | Clear % | Retries | Defeats | Avg Combat (s) | Avg Squad | Avg Heroes Dead | Avg Gold In | Avg Gold Out | Avg Gold After |")
    lines.append("|-----:|---------:|--------:|--------:|--------:|---------------:|----------:|----------------:|------------:|-------------:|---------------:|")
    for w in range(1, 21):
        b = primary["wave_buckets"].get(w)
        if not b or b["entries"] == 0:
            continue
        label = f"W{w}*" if w in BOSS_WAVES else f"W{w}"
        lines.append(
            f"| {label} | {b['entries']} | {pct(b['clears'], b['entries']):.1f}% | {b['retries']} | {b['defeats']} | "
            f"{safe_mean(b['combat_sec']):.2f} | {safe_mean(b['squad_size']):.2f} | {safe_mean(b['heroes_dead']):.2f} | "
            f"{safe_mean(b['gold_in']):.1f} | {safe_mean(b['gold_out']):.1f} | {safe_mean(b['gold_after']):.1f} |"
        )
    lines.append("")

    # Action Economy
    lines.append(f"## {sec_offset + 5}. Action Economy per Run (All Modes)")
    lines.append("")
    lines.append("| Mode | Place / Run | Feed / Run | Sell / Run | Swap / Run |")
    lines.append("|------|------------:|-----------:|-----------:|-----------:|")
    for lbl, _, st, _, _ in datasets:
        n_m = st["n"] or 1
        at = st["action_totals"]
        lines.append(
            f"| `{lbl}` | {at.get('place', 0) / n_m:.2f} | {at.get('feed', 0) / n_m:.2f} | "
            f"{at.get('sell', 0) / n_m:.2f} | {at.get('swap', 0) / n_m:.2f} |"
        )
    lines.append("")

    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description="Analyze Square & Circle Telemetry v2 JSONL logs.")
    parser.add_argument(
        "inputs",
        nargs="+",
        help="Input JSONL file(s), optionally prefixed with label=path (e.g. priority_r4=runs.jsonl)",
    )
    parser.add_argument(
        "--pair",
        action="append",
        default=[],
        help="Paired-seed A/B comparison spec labelA:labelB (repeatable)",
    )
    parser.add_argument(
        "--detail",
        type=str,
        default="",
        help="Dataset label to use for detailed breakdown tables (defaults to combined)",
    )
    parser.add_argument("--markdown", type=str, default="", help="Write Markdown report to this path")
    parser.add_argument(
        "--title",
        type=str,
        default="Square & Circle — Balance Baseline (S2)",
        help="Title for Markdown report",
    )
    parser.add_argument(
        "--strict",
        action="store_true",
        help="Exit non-zero if any parse error, schema mismatch, or stuck run is detected",
    )
    args = parser.parse_args()

    datasets: list[tuple[str, Path, dict[str, Any], int, int]] = []
    all_runs: list[dict[str, Any]] = []
    total_parse_err = 0
    total_schema_err = 0

    for spec in args.inputs:
        label, path = parse_input_spec(spec)
        if not path.exists():
            print(f"[ERROR] File not found: {path}", file=sys.stderr)
            return 2
        runs, perr, serr = load_jsonl(path)
        total_parse_err += perr
        total_schema_err += serr
        stats = compute_stats(runs)
        datasets.append((label, path, stats, perr, serr))
        all_runs.extend(runs)

    combined = compute_stats(all_runs) if len(datasets) > 1 else None
    pairs: list[tuple[str, str]] = []
    for pspec in args.pair:
        if ":" in pspec:
            a, b = pspec.split(":", 1)
            pairs.append((a.strip(), b.strip()))

    for label, path, st, perr, serr in datasets:
        print(
            f"[{label}] seeds={st['seed_range']} runs={st['n']} win={st['outcomes']['victory']} "
            f"({st['win_rate']:.1f}%, 95%CI [{st['win_ci_lo']:.1f}%, {st['win_ci_hi']:.1f}%]) "
            f"defeat={st['outcomes']['defeat']} stuck={st['stuck_count']} "
            f"avg_wave={st['avg_wave']:.2f} avg_end_gold={st['avg_gold_end']:.1f} errors={perr + serr}"
        )

    if args.markdown:
        md = render_markdown(args.title, datasets, combined, pairs, detail_label=args.detail)
        out_path = Path(args.markdown)
        out_path.write_text(md, encoding="utf-8")
        print(f"Wrote Markdown report: {out_path}")

    total_stuck = sum(d[2]["stuck_count"] for d in datasets)
    if args.strict and (total_parse_err > 0 or total_schema_err > 0 or total_stuck > 0):
        print(
            f"[STRICT FAIL] parse_errors={total_parse_err} schema_errors={total_schema_err} stuck={total_stuck}",
            file=sys.stderr,
        )
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
