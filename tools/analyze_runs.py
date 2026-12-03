#!/usr/bin/env python3
"""
Analyze Square & Circle Telemetry v2 JSONL runs and emit console summary
and/or a structured Markdown balance baseline report.

Usage:
    python tools/analyze_runs.py priority=path1.jsonl random=path2.jsonl --markdown BALANCE_BASELINE.md --strict
"""

from __future__ import annotations

import argparse
import json
import statistics
import sys
from collections import Counter, defaultdict
from datetime import datetime
from pathlib import Path
from typing import Any

ROLE_NAMES = ["Vanguard", "Ranger", "Arcanist", "Assassin", "Bastion", "Mystic"]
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


def compute_stats(runs: list[dict[str, Any]]) -> dict[str, Any]:
    n = len(runs)
    outcomes = Counter(r.get("outcome", "unknown") for r in runs)
    waves_reached = [int(r.get("wave_reached", 1)) for r in runs]
    total_rolls = [int(r.get("total_rolls", 0)) for r in runs]
    gold_spent_roll = [int(r.get("gold_spent_roll", 0)) for r in runs]
    pity_triggers = [int(r.get("pity_triggers", 0)) for r in runs]
    rescue_rolls = [int(r.get("rescue_rolls_used", 0)) for r in runs]

    rarity_totals = [0] * 6
    role_totals = [0] * 6
    action_totals = Counter()
    death_waves = Counter()
    synergy_counts = Counter()
    synergy_wins = Counter()
    relic_counts = Counter()
    relic_wins = Counter()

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

    return {
        "n": n,
        "outcomes": outcomes,
        "win_rate": pct(outcomes["victory"], n),
        "defeat_rate": pct(outcomes["defeat"], n),
        "stuck_count": outcomes["stuck"],
        "avg_wave": safe_mean(waves_reached),
        "median_wave": safe_median(waves_reached),
        "max_wave": max(waves_reached) if waves_reached else 0,
        "avg_rolls": safe_mean(total_rolls),
        "avg_gold_spent_roll": safe_mean(gold_spent_roll),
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
) -> str:
    lines: list[str] = []
    lines.append(f"# {title}")
    lines.append("")
    lines.append(f"- **Generated:** {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")
    lines.append(f"- **Schema:** Telemetry v2 (`schema_version == 2`)")
    total_runs = sum(d[2]["n"] for d in datasets)
    total_stuck = sum(d[2]["stuck_count"] for d in datasets)
    total_errors = sum(d[3] + d[4] for d in datasets)
    lines.append(f"- **Total Runs Analyzed:** `{total_runs}` | **Stuck Runs:** `{total_stuck}` | **Parse/Schema Errors:** `{total_errors}`")
    lines.append("")

    # 1. Mode comparison summary
    lines.append("## 1. Run Summary by Bot Mode")
    lines.append("")
    lines.append("| Mode | Runs | Victory (W20) | Defeat | Stuck | Avg Wave | Median Wave | Avg Rolls | Avg Roll Gold | Avg Pity | Avg Rescue | Retry Win% |")
    lines.append("|------|-----:|--------------:|-------:|------:|---------:|------------:|----------:|--------------:|---------:|-----------:|-----------:|")
    rows = [(lbl, st) for lbl, _, st, _, _ in datasets]
    if combined is not None and len(datasets) > 1:
        rows.append(("**Combined**", combined))
    for lbl, st in rows:
        v = st["outcomes"]["victory"]
        d = st["outcomes"]["defeat"]
        s = st["stuck_count"]
        lines.append(
            f"| {lbl} | {st['n']} | {v} ({st['win_rate']:.1f}%) | {d} ({st['defeat_rate']:.1f}%) | {s} | "
            f"{st['avg_wave']:.2f} | {st['median_wave']:.1f} | {st['avg_rolls']:.1f} | {st['avg_gold_spent_roll']:.1f} | "
            f"{st['avg_pity']:.2f} | {st['avg_rescue']:.2f} | {st['retry_win_rate']:.1f}% |"
        )
    lines.append("")

    primary = combined if (combined is not None and len(datasets) > 1) else datasets[0][2]
    primary_label = "Combined" if (combined is not None and len(datasets) > 1) else datasets[0][0]

    # 2. Death wave histogram
    lines.append(f"## 2. Death Wave Histogram ({primary_label})")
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

    # 3. Dice Roll Distribution (Rarity & Role)
    lines.append(f"## 3. Dice Roll Distribution ({primary_label})")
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

    # 4. Role Combat Contribution
    lines.append(f"## 4. Role Combat Contribution ({primary_label}, End-of-Run Squads)")
    lines.append("")
    tot_dmg = sum(primary["role_dmg"])
    tot_heal = sum(primary["role_heal"])
    lines.append("| Role | Squad Appearances | Total Damage | Damage Share | Total Healing | Heal Share | Kills | Skill Casts |")
    lines.append("|------|------------------:|-------------:|-------------:|--------------:|-----------:|------:|------------:|")
    for i, name in enumerate(ROLE_NAMES):
        lines.append(
            f"| {name} | {primary['role_instances'][i]} | {primary['role_dmg'][i]:,.0f} | "
            f"{pct(primary['role_dmg'][i], tot_dmg):.1f}% | {primary['role_heal'][i]:,.0f} | "
            f"{pct(primary['role_heal'][i], tot_heal):.1f}% | {primary['role_kills'][i]} | {primary['role_casts'][i]} |"
        )
    lines.append("")

    # 5. Final Synergy Activation & Relic Picks
    lines.append(f"## 5. Final Synergies & Boss Relics ({primary_label})")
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

    # 6. Wave-by-Wave Metrics
    lines.append(f"## 6. Wave-by-Wave Combat & Economy ({primary_label})")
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

    # 7. Action Economy
    lines.append(f"## 7. Action Economy per Run ({primary_label})")
    lines.append("")
    lines.append("| Action | Total | Avg per Run |")
    lines.append("|--------|------:|------------:|")
    for act in ("place", "feed", "sell", "swap"):
        tot = primary["action_totals"].get(act, 0)
        lines.append(f"| `{act}` | {tot} | {tot / primary['n'] if primary['n'] else 0.0:.2f} |")
    lines.append("")

    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description="Analyze Square & Circle Telemetry v2 JSONL logs.")
    parser.add_argument(
        "inputs",
        nargs="+",
        help="Input JSONL file(s), optionally prefixed with label=path (e.g. priority=runs.jsonl)",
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

    # Console summary
    for label, path, st, perr, serr in datasets:
        print(
            f"[{label}] runs={st['n']} win={st['outcomes']['victory']} ({st['win_rate']:.1f}%) "
            f"defeat={st['outcomes']['defeat']} stuck={st['stuck_count']} "
            f"avg_wave={st['avg_wave']:.2f} median_wave={st['median_wave']:.1f} "
            f"errors={perr + serr} ({path})"
        )
    if combined is not None:
        print(
            f"[COMBINED] runs={combined['n']} win={combined['outcomes']['victory']} ({combined['win_rate']:.1f}%) "
            f"defeat={combined['outcomes']['defeat']} stuck={combined['stuck_count']} "
            f"avg_wave={combined['avg_wave']:.2f} median_wave={combined['median_wave']:.1f}"
        )

    if args.markdown:
        md = render_markdown(args.title, datasets, combined)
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
