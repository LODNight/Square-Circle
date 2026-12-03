#!/usr/bin/env python3
"""
Convert GameMaker's real wave_dump.json (exported via `Runner.exe ... --dump-waves`
from scr_wave_build_queue) into art/viewer/wave-data.js for offline viewer use.

Does NOT reimplement any wave logic in Python.

Usage:
    python tools/generate_wave_data.py --in tools/wave_dump.json --out art/viewer/wave-data.js
"""

from __future__ import annotations

import argparse
import json
from datetime import datetime
from pathlib import Path
from typing import Any


def clean_wave_payload(raw: dict[str, Any]) -> dict[str, Any]:
    waves_out: list[dict[str, Any]] = []
    seen_enemies: set[str] = set()

    for w in raw.get("waves", []):
        enemies_out: list[dict[str, Any]] = []
        new_unlocks: list[str] = []
        for e in w.get("enemies", []):
            ek = str(e.get("enemy_key", ""))
            if ek and ek not in seen_enemies:
                seen_enemies.add(ek)
                new_unlocks.append(ek)
            enemies_out.append(
                {
                    "enemy_key": ek,
                    "name": str(e.get("name", ek)),
                    "count": int(round(float(e.get("count", 0)))),
                    "is_boss": bool(e.get("is_boss", False)),
                }
            )

        waves_out.append(
            {
                "wave": int(round(float(w.get("wave", 1)))),
                "act": int(round(float(w.get("act", 0)))),
                "is_endless": bool(w.get("is_endless", False)),
                "is_boss": bool(w.get("is_boss", False)),
                "boss_key": str(w.get("boss_key", "")),
                "total_enemies": int(round(float(w.get("total_enemies", 0)))),
                "hp_mult": round(float(w.get("hp_mult", 1.0)), 3),
                "atk_mult": round(float(w.get("atk_mult", 1.0)), 3),
                "gold_reward": int(round(float(w.get("gold_reward", 0)))),
                "squad_cap": int(round(float(w.get("squad_cap", 4)))),
                "squad_cap_unlock": bool(w.get("squad_cap_unlock", False)),
                "new_enemy_unlocks": new_unlocks,
                "preview_text": str(w.get("preview_text", "")),
                "enemies": enemies_out,
            }
        )

    return {
        "schema_version": int(round(float(raw.get("schema_version", 1)))),
        "generated_at": datetime.now().strftime("%Y-%m-%d %H:%M:%S"),
        "source": str(raw.get("source", "scr_wave_build_queue")),
        "victory_wave": int(round(float(raw.get("victory_wave", 20)))),
        "squad_cap_base": int(round(float(raw.get("squad_cap_base", 4)))),
        "squad_cap_milestones": [int(round(float(x))) for x in raw.get("squad_cap_milestones", [])],
        "waves": waves_out,
    }


def main() -> int:
    parser = argparse.ArgumentParser(description="Convert GML wave_dump.json into art/viewer/wave-data.js")
    parser.add_argument("--in", dest="in_path", type=str, default="tools/wave_dump.json", help="Input wave_dump.json")
    parser.add_argument("--out", dest="out_path", type=str, default="art/viewer/wave-data.js", help="Output JS file")
    args = parser.parse_args()

    src = Path(args.in_path)
    if not src.exists():
        print(f"[ERROR] wave_dump.json not found: {src}. Run Runner.exe --dump-waves first.")
        return 1

    raw = json.loads(src.read_text(encoding="utf-8"))
    cleaned = clean_wave_payload(raw)

    dst = Path(args.out_path)
    dst.parent.mkdir(parents=True, exist_ok=True)
    dst.write_text(
        "// Auto-generated from GameMaker wave_dump.json by tools/generate_wave_data.py — DO NOT EDIT MANUALLY\n"
        f"window.SQUARE_CIRCLE_WAVES = {json.dumps(cleaned, indent=2, ensure_ascii=False)};\n",
        encoding="utf-8",
    )
    print(f"Converted {len(cleaned['waves'])} waves from {src} -> {dst}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
