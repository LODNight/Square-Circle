#!/usr/bin/env python3
"""
Import Duelyst 32x32 skill icons into art/icons/ (organized by pack) and
generate art/viewer/icon-data.js for browsing and mapping icons in the
Asset & FX Studio viewer.

Usage:
    python tools/import_icons.py --src "D:\\Pictures\\Character\\Charater\\Duelyst\\Icon"
"""

from __future__ import annotations

import argparse
import json
import re
import shutil
from datetime import datetime
from pathlib import Path
from typing import Any

from PIL import Image

PACK_META: dict[str, dict[str, Any]] = {
    "swordsman-skills": {"label": "Swordsman", "roles": ["Warrior"], "category": "Class"},
    "barbarian-skills": {"label": "Barbarian", "roles": ["Warrior"], "category": "Class"},
    "blacksmith-skill": {"label": "Blacksmith", "roles": ["Warrior", "Tank", "Generic"], "category": "Craft/Buff"},
    "paladin-skills": {"label": "Paladin", "roles": ["Tank", "Warrior"], "category": "Class"},
    "earthbender-skills": {"label": "Earthbender", "roles": ["Tank", "Mage"], "category": "Class"},
    "thief-skills": {"label": "Thief", "roles": ["Assassin"], "category": "Class"},
    "demon-skill": {"label": "Demon I", "roles": ["Assassin", "Mage"], "category": "Class"},
    "demon-skills": {"label": "Demon II", "roles": ["Assassin", "Mage"], "category": "Class"},
    "pyromancer-skills": {"label": "Pyromancer", "roles": ["Mage"], "category": "Class"},
    "cryomancer-skill": {"label": "Cryomancer", "roles": ["Mage"], "category": "Class"},
    "lightning-mage": {"label": "Lightning Mage", "roles": ["Mage"], "category": "Class"},
    "warlock-skills": {"label": "Warlock", "roles": ["Mage"], "category": "Class"},
    "necromancer-skill": {"label": "Necromancer", "roles": ["Mage"], "category": "Class"},
    "archer-skills": {"label": "Archer", "roles": ["Archer"], "category": "Class"},
    "priest-skills": {"label": "Priest", "roles": ["Support"], "category": "Class"},
    "druid-skills": {"label": "Druid", "roles": ["Support", "Mage"], "category": "Class"},
    "fairy-skill": {"label": "Fairy", "roles": ["Support"], "category": "Class"},
    "summoner-skills": {"label": "Summoner", "roles": ["Support", "Mage"], "category": "Class"},
    "buff-skill": {"label": "Buffs", "roles": ["Generic", "Tank", "Support"], "category": "Buff"},
    "debuff-skill": {"label": "Debuffs", "roles": ["Generic", "Assassin", "Mage"], "category": "Debuff"},
    "undead-skill": {"label": "Undead", "roles": ["Enemy"], "category": "Enemy"},
}


def natural_sort_key(text: str) -> list[Any]:
    return [int(tok) if tok.isdigit() else tok.lower() for tok in re.split(r"(\d+)", text)]


def normalize_icon_to_32(src: Path, dst: Path) -> tuple[int, int]:
    dst.parent.mkdir(parents=True, exist_ok=True)
    with Image.open(src) as img:
        w, h = img.size
        if (w, h) == (32, 32):
            shutil.copy2(src, dst)
            return (32, 32)
        rgba = img.convert("RGBA")
        # Crop or pad to 32x32 centered
        canvas = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
        crop_w = min(w, 32)
        crop_h = min(h, 32)
        left = (w - crop_w) // 2
        top = (h - crop_h) // 2
        cropped = rgba.crop((left, top, left + crop_w, top + crop_h))
        paste_x = (32 - crop_w) // 2
        paste_y = (32 - crop_h) // 2
        canvas.paste(cropped, (paste_x, paste_y))
        canvas.save(dst, "PNG")
        return (32, 32)


def import_icons(src_root: Path, dst_root: Path, js_out: Path) -> tuple[int, int]:
    packs_payload: list[dict[str, Any]] = []
    icons_payload: list[dict[str, Any]] = []
    total_copied = 0

    for pack_dir in sorted(src_root.iterdir(), key=lambda p: p.name.lower()):
        if not pack_dir.is_dir():
            continue
        pack_id = pack_dir.name
        meta = PACK_META.get(pack_id, {"label": pack_id, "roles": ["Generic"], "category": "Other"})
        pngs = [
            p
            for p in pack_dir.rglob("*.png")
            if p.name.lower() != "coupon.png"
        ]
        # Filter to icon-sized sprites (<= 64x64)
        icon_files: list[Path] = []
        for p in pngs:
            with Image.open(p) as im:
                if im.size[0] <= 64 and im.size[1] <= 64:
                    icon_files.append(p)

        icon_files.sort(key=lambda p: natural_sort_key(p.stem))
        if not icon_files:
            continue

        pack_out_dir = dst_root / pack_id
        pack_count = 0
        for idx, src_file in enumerate(icon_files, start=1):
            clean_stem = re.sub(r"[^a-zA-Z0-9_-]+", "_", src_file.stem).strip("_").lower()
            out_name = f"{clean_stem}.png"
            dst_file = pack_out_dir / out_name
            # Handle rare duplicate stem within same pack
            if dst_file.exists() and src_file != dst_file:
                out_name = f"{clean_stem}_{idx}.png"
                dst_file = pack_out_dir / out_name
            normalize_icon_to_32(src_file, dst_file)
            rel_from_viewer = f"../icons/{pack_id}/{out_name}"
            rel_from_repo = f"art/icons/{pack_id}/{out_name}"
            icons_payload.append(
                {
                    "id": f"{pack_id}/{clean_stem}",
                    "pack": pack_id,
                    "pack_label": meta["label"],
                    "roles": meta["roles"],
                    "category": meta["category"],
                    "name": src_file.stem,
                    "viewer_src": rel_from_viewer,
                    "repo_path": rel_from_repo,
                }
            )
            pack_count += 1
            total_copied += 1

        packs_payload.append(
            {
                "id": pack_id,
                "label": meta["label"],
                "roles": meta["roles"],
                "category": meta["category"],
                "count": pack_count,
            }
        )

    payload = {
        "generated_at": datetime.now().strftime("%Y-%m-%d %H:%M:%S"),
        "source": str(src_root),
        "total_icons": total_copied,
        "packs": packs_payload,
        "icons": icons_payload,
    }
    js_out.parent.mkdir(parents=True, exist_ok=True)
    js_out.write_text(
        "// Auto-generated by tools/import_icons.py — DO NOT EDIT MANUALLY\n"
        f"window.ICON_CATALOG_DATA = {json.dumps(payload, indent=2, ensure_ascii=False)};\n",
        encoding="utf-8",
    )
    return len(packs_payload), total_copied


def main() -> int:
    parser = argparse.ArgumentParser(description="Import Duelyst 32x32 icons into art/icons and viewer JS.")
    parser.add_argument(
        "--src",
        type=str,
        default=r"D:\Pictures\Character\Charater\Duelyst\Icon",
        help="Source icon root folder",
    )
    parser.add_argument(
        "--dst",
        type=str,
        default="art/icons",
        help="Destination folder inside project art/",
    )
    parser.add_argument(
        "--js",
        type=str,
        default="art/viewer/icon-data.js",
        help="Output viewer JS catalog path",
    )
    args = parser.parse_args()

    src_root = Path(args.src)
    if not src_root.exists():
        print(f"[ERROR] Source folder not found: {src_root}")
        return 1

    packs_n, icons_n = import_icons(src_root, Path(args.dst), Path(args.js))
    print(f"Imported {icons_n} icons across {packs_n} packs into {args.dst} and wrote {args.js}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
