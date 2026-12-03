#!/usr/bin/env python3
"""
One-command sync for Square & Circle Asset Studio (art/viewer/):
1. Validates tools/icon-map.json paths exist on disk.
2. Converts tools/wave_dump.json -> art/viewer/wave-data.js (from real GML output).
3. Regenerates docs/HERO_UPGRADE_TREE.md and art/viewer/upgrade-tree-data.js.
4. Optionally re-imports Duelyst icons (--with-icons).

Usage:
    python tools/sync_viewer.py
    python tools/sync_viewer.py --with-icons
"""

from __future__ import annotations

import argparse
import json
import subprocess
import sys
from pathlib import Path


def run_step(cmd: list[str]) -> int:
    print(f"[sync] {' '.join(cmd)}")
    proc = subprocess.run(cmd)
    return proc.returncode


def validate_icon_map(map_path: Path) -> int:
    if not map_path.exists():
        print(f"[ERROR] Missing {map_path}", file=sys.stderr)
        return 1
    data = json.loads(map_path.read_text(encoding="utf-8"))
    missing: list[str] = []
    checked = 0
    for section in ("skills", "variants", "generics", "upgrades", "relics", "synergies"):
        mapping = data.get(section, {})
        for key, rel_path in mapping.items():
            checked += 1
            if not Path(rel_path).exists():
                missing.append(f"{section}.{key} -> {rel_path}")
    if missing:
        print(f"[ERROR] Missing {len(missing)} mapped icons:", file=sys.stderr)
        for m in missing:
            print(f"  - {m}", file=sys.stderr)
        return 1
    print(f"[sync] Validated {checked} icon mappings in {map_path} (0 missing)")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description="Sync all data files for art/viewer/index.html")
    parser.add_argument("--with-icons", action="store_true", help="Re-run tools/import_icons.py before syncing")
    args = parser.parse_args()

    py = sys.executable
    if args.with_icons or not Path("art/viewer/icon-data.js").exists():
        rc = run_step([py, "tools/import_icons.py"])
        if rc != 0:
            return rc

    rc = validate_icon_map(Path("tools/icon-map.json"))
    if rc != 0:
        return rc

    rc = run_step([py, "tools/generate_wave_data.py"])
    if rc != 0:
        return rc

    rc = run_step([py, "tools/generate_upgrade_diagram.py"])
    if rc != 0:
        return rc

    if Path("tools/test_hero_sim_golden.js").exists():
        rc = run_step(["node", "tools/test_hero_sim_golden.js"])
        if rc != 0:
            return rc

    print("[sync] Studio data sync complete.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
