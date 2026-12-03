#!/usr/bin/env python3
"""
Build the 14-effect Combat/Boss/Projectile/UI PixelFX bundle for Square & Circle
using the pixelfx + unified-2d-art-pipeline workflow:
  - Renders each effect via fx_pixelfx.py (--alpha binary --ramp ... --snap palette.hex)
  - Builds art/combat_fx/qa_contact_sheet.png for Visual QA inspection
  - Generates art/viewer/combat-fx-data.js and art/viewer/pixelfx-catalog-data.js
"""
from __future__ import annotations

import json
import os
import shutil
import subprocess
import sys
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
PIXELFX_REPO = Path(r"C:\Users\PREDATOR\.gemini\config\skills\pixelfx\repo")
FX_SCRIPT = Path(
    r"C:\Users\PREDATOR\.gemini\config\plugins\agent-sprite-forge\skills\generate2dsprite\scripts\fx_pixelfx.py"
)
PALETTE_HEX = ROOT / "art" / "common_heroes" / "palette.hex"
OUT_ROOT = ROOT / "art" / "combat_fx"
VIEWER_DIR = ROOT / "art" / "viewer"

COMBAT_BUNDLE = [
    {
        "id": "slash",
        "pixelfxId": "melee/sword-slash",
        "category": "vfx",
        "name": "Melee Sword Slash",
        "viName": "Vết Chém Kiếm Cận Chiến",
        "usedBy": "Warrior, Assassin, Orc Grunt",
        "gmTarget": 'scr_spawn_vfx(tx, ty, "slash", ...)',
        "ramp": "#384b5c,#546d82,#7691a8,#efece6,#f7efe0",
        "summary": "Vòng cung chém thép xanh nguội sắc nét chuyển sang lõi sáng Ivory của Tabletop."
    },
    {
        "id": "impact",
        "pixelfxId": "impacts/hit-spark",
        "category": "vfx",
        "name": "Hit Spark Impact",
        "viName": "Tia Lửa Va Chạm",
        "usedBy": "Tank, Orc Brute, Arrow/Orb Hit",
        "gmTarget": 'scr_spawn_vfx(tx, ty, "impact", ...)',
        "ramp": "#7c5230,#a8764c,#c9b693,#f2e6ce,#f7efe0",
        "summary": "Tia chớp va chạm hình thoi kèm chùm tia đồng thau ấm cho mọi đòn đánh trúng đích."
    },
    {
        "id": "crit_hit",
        "pixelfxId": "impacts/crit-hit",
        "category": "vfx",
        "name": "Critical Starburst",
        "viName": "Bùng Nổ Chí Mạng",
        "usedBy": "Assassin Crit, Mercenary Execute",
        "gmTarget": "Assassin Skill / Crit Hit",
        "ramp": "#852b28,#b8443e,#d45c54,#faad81,#f7efe0",
        "summary": "Sao nổ chí mạng sáp đỏ đậm với mảnh vỡ bật văng tạo lực đánh nặng tay."
    },
    {
        "id": "shield_block",
        "pixelfxId": "impacts/shield-block",
        "category": "vfx",
        "name": "Shield Wall Block",
        "viName": "Vòm Khiên Chắn Đòn",
        "usedBy": "Tank Taunt / Shield, Orc Brute",
        "gmTarget": "Tank Active Shield / Block",
        "ramp": "#384b5c,#546d82,#7691a8,#efece6,#f7efe0",
        "summary": "Bán cầu khiên thép xanh gợn sóng khi Tank kích hoạt khiên hoặc đỡ đòn."
    },
    {
        "id": "arcane_nova",
        "pixelfxId": "arcane/mana-burst",
        "category": "vfx",
        "name": "Arcane Mana Burst",
        "viName": "Bùng Nổ Ma Pháp",
        "usedBy": "Mage AoE Strike",
        "gmTarget": 'scr_spawn_vfx(tx, ty, "arcane", ...)',
        "ramp": "#5f4a78,#8f74ad,#c8a8f0,#efece6,#f7efe0",
        "summary": "Cổ ngữ ma pháp tím oải hương tỏa sáng xung quanh tâm nổ phép của Mage."
    },
    {
        "id": "heal_aoe",
        "pixelfxId": "holy/heal-aoe",
        "category": "vfx",
        "name": "Emerald Healing Ring",
        "viName": "Vòng Sóng Hồi Phục",
        "usedBy": "Support Healing Pulse",
        "gmTarget": 'scr_spawn_vfx(tx, ty, "heal", ...)',
        "ramp": "#3e7052,#4a7555,#63a378,#a8e6b8,#f7efe0",
        "summary": "Vòng sóng xanh ngọc sáng nổi bật trên nền nỉ bàn chơi kèm các dấu cộng hồi máu."
    },
    {
        "id": "boss_slam",
        "pixelfxId": "impacts/ground-slam",
        "category": "vfx",
        "name": "Warlord Ground Slam",
        "viName": "Địa Chấn Giáng Rìu Boss",
        "usedBy": "Iron Warlord Boss",
        "gmTarget": 'scr_spawn_vfx(tx, ty, "boss_slam", ...)',
        "ramp": "#4e311b,#7c5230,#b8443e,#faad81,#f7efe0",
        "summary": "Sóng chấn nứt đất đỏ đồng và bụi đá nâu ấm văng tung tóe khi Iron Warlord giáng rìu."
    },
    {
        "id": "boss_telegraph",
        "pixelfxId": "arcane/rune-circle",
        "category": "vfx",
        "name": "Boss Rune Telegraph",
        "viName": "Vòng Cổ Ngữ Cảnh Báo Boss",
        "usedBy": "Iron Warlord / Dread Overlord",
        "gmTarget": "Boss Ground Telegraph",
        "ramp": "#4e311b,#852b28,#b8443e,#d45c54,#f2e6ce",
        "summary": "Vòng cổ ngữ xoay báo hiệu vùng nguy hiểm trước khi Boss phát nổ chiêu AoE."
    },
    {
        "id": "dread_nova",
        "pixelfxId": "shadow/dark-explosion",
        "category": "vfx",
        "name": "Dread Dark Explosion",
        "viName": "Bùng Nổ Hắc Ám (Boss)",
        "usedBy": "Dread Overlord Boss",
        "gmTarget": "Dread Overlord DREAD NOVA!",
        "ramp": "#2a1d15,#5f4a78,#8f74ad,#c8a8f0,#f7efe0",
        "summary": "Vụ nổ hắc tinh cầu tím đen viền sáng bùng ra trong đòn DREAD NOVA!"
    },
    {
        "id": "proj_arrow",
        "pixelfxId": "projectiles/arrow",
        "category": "projectile",
        "name": "Broadhead Arrow",
        "viName": "Mũi Tên Thép Xuyên Gió",
        "usedBy": "Archer Hero, Goblin Archer",
        "gmTarget": 'scr_spawn_projectile(..., "arrow", ...)',
        "ramp": "#4e311b,#7c5230,#a8764c,#c9b693,#f7efe0",
        "summary": "Mũi tên thân gỗ đầu thép kèm luồng gió xoáy lướt ngang."
    },
    {
        "id": "proj_orb",
        "pixelfxId": "arcane/arcane-orb",
        "category": "projectile",
        "name": "Arcane Floating Orb",
        "viName": "Cầu Ma Pháp Lơ Lửng",
        "usedBy": "Mage Projectile / Spell Core",
        "gmTarget": 'scr_spawn_projectile(..., "orb", ...)',
        "ramp": "#384b5c,#546d82,#7691a8,#c8a8f0,#f7efe0",
        "summary": "Quả cầu năng lượng kép có hai vòng quỹ đạo xoay quanh lõi sáng."
    },
    {
        "id": "proj_dark_bolt",
        "pixelfxId": "shadow/void-orb",
        "category": "projectile",
        "name": "Covenant Void Orb",
        "viName": "Cầu Hư Không Hắc Ám",
        "usedBy": "Dark Summoner, Dread Overlord",
        "gmTarget": 'scr_spawn_projectile(..., "dark_bolt", ...)',
        "ramp": "#2a1d15,#5f4a78,#852b28,#d45c54,#f7efe0",
        "summary": "Lõi tối hút sáng viền tím đỏ cho đạn phép của phe Dark Covenant."
    },
    {
        "id": "summon_portal",
        "pixelfxId": "spawn/spawn-portal",
        "category": "spawn",
        "name": "Covenant Summon Rift",
        "viName": "Cổng Triệu Hồi Quái",
        "usedBy": "Dark Summoner, Dread Overlord",
        "gmTarget": "Summon Dark Snake / Wave Spawn",
        "ramp": "#2a1d15,#5f4a78,#8f74ad,#c8a8f0,#f7efe0",
        "summary": "Vết nứt không gian xoay tròn tung tia ma thuật trước khi Dark Snake trồi ra."
    },
    {
        "id": "ascend_levelup",
        "pixelfxId": "ui/level-up",
        "category": "ui",
        "name": "Ascend / Star-Up Burst",
        "viName": "Cột Sáng Thăng Sao / Ascend",
        "usedBy": "3★ Hero Ascend, Star Upgrade",
        "gmTarget": "Hero Star Up / Ascend Variant",
        "ramp": "#7c5230,#a8764c,#c9b693,#f2e6ce,#f7efe0",
        "summary": "Cột hào quang vàng đồng bùng lên khi ghép sao hoặc thức tỉnh Biến thể 3★."
    },
]


def run_cmd(cmd: list[str]) -> str:
    env = os.environ.copy()
    env["PYTHONUTF8"] = "1"
    done = subprocess.run(cmd, capture_output=True, text=True, encoding="utf-8", errors="replace", env=env)
    if done.returncode != 0:
        raise RuntimeError(f"Command failed ({done.returncode}): {' '.join(cmd)}\n{done.stderr}\n{done.stdout}")
    return done.stdout


def render_bundle(only_ids: set[str] | None = None) -> list[dict]:
    OUT_ROOT.mkdir(parents=True, exist_ok=True)
    results = []
    first_credits = None

    for item in COMBAT_BUNDLE:
        target_dir = OUT_ROOT / item["id"]
        if only_ids is None or item["id"] in only_ids:
            if target_dir.exists():
                shutil.rmtree(target_dir)

            cmd = [
                sys.executable,
                str(FX_SCRIPT),
                "render",
                "--pixelfx",
                str(PIXELFX_REPO),
                "--id",
                item["pixelfxId"],
                "--ramp",
                item["ramp"],
                "--snap",
                str(PALETTE_HEX),
                "--alpha",
                "binary",
                "--output-dir",
                str(target_dir),
            ]
            print(f"Rendering {item['id']} ({item['pixelfxId']})...")
            run_cmd(cmd)

        fx_meta = json.loads((target_dir / "fx.json").read_text(encoding="utf-8"))
        sheet_meta = json.loads((target_dir / "sheet.json").read_text(encoding="utf-8"))

        if first_credits is None and (target_dir / "CREDITS.txt").is_file():
            first_credits = (target_dir / "CREDITS.txt").read_text(encoding="utf-8")

        frames_dir = target_dir / "frames"
        frame_files = sorted(frames_dir.glob("*.png"))
        rel_frames = [f"../combat_fx/{item['id']}/frames/{p.name}" for p in frame_files]

        results.append(
            {
                "id": item["id"],
                "pixelfxId": item["pixelfxId"],
                "category": item["category"],
                "name": item["name"],
                "viName": item["viName"],
                "usedBy": item["usedBy"],
                "gmTarget": item["gmTarget"],
                "summary": item["summary"],
                "ramp": [c.strip() for c in item["ramp"].split(",")],
                "fps": fx_meta["effect"]["fps"],
                "loop": bool(fx_meta["effect"]["loop"]),
                "frameSize": fx_meta["effect"]["frameSize"],
                "pivot": fx_meta["effect"]["pivot"],
                "act": fx_meta["effect"].get("act"),
                "qaStatus": fx_meta["qa"]["status"],
                "qaChecks": fx_meta["qa"]["checks"],
                "frames": rel_frames,
                "sheet": f"../combat_fx/{item['id']}/sheet.png",
                "sheetJson": f"../combat_fx/{item['id']}/sheet.json",
                "gif": f"../combat_fx/{item['id']}/preview.gif",
                "credits": f"../combat_fx/{item['id']}/CREDITS.txt",
                "columns": sheet_meta["meta"]["pixelfx"].get("columns", 1),
            }
        )

    if first_credits:
        (OUT_ROOT / "CREDITS.txt").write_text(first_credits, encoding="utf-8", newline="\n")

    return results


def build_qa_contact_sheet(records: list[dict]) -> Path:
    cols = 5
    cell_w, cell_h = 148, 112
    label_w = 210
    pad_x, pad_y = 12, 10
    header_h = 46

    width = label_w + cols * (cell_w + pad_x) + pad_x
    height = header_h + len(records) * (cell_h + pad_y) + pad_y

    felt_bg = (46, 79, 62, 255)
    walnut_bg = (25, 16, 11, 255)
    border_col = (107, 71, 43, 255)
    brass_col = (224, 178, 91, 255)
    ivory_col = (247, 239, 224, 255)

    canvas = Image.new("RGBA", (width, height), walnut_bg)
    draw = ImageDraw.Draw(canvas)
    draw.text(
        (16, 14),
        "SQUARE & CIRCLE — COMBAT PIXELFX QA CONTACT SHEET (Binary Alpha · Master Palette Snap · Felt #2e4f3e)",
        fill=brass_col,
    )

    for row_idx, rec in enumerate(records):
        y0 = header_h + row_idx * (cell_h + pad_y)
        draw.rectangle([10, y0, label_w - 8, y0 + cell_h - 1], fill=(38, 24, 15, 255), outline=border_col)
        draw.text((18, y0 + 10), f"{rec['id']}", fill=brass_col)
        draw.text((18, y0 + 28), f"{rec['pixelfxId']}", fill=ivory_col)
        w, h = rec["frameSize"]
        draw.text((18, y0 + 46), f"{len(rec['frames'])}f @ {int(rec['fps'])}fps · {w}x{h}", fill=(220, 203, 171, 255))
        draw.text((18, y0 + 64), f"alpha: binary · snap: 41c", fill=(168, 230, 184, 255))
        # Draw palette ramp swatches
        for s_i, hex_c in enumerate(rec["ramp"]):
            sx = 18 + s_i * 22
            sy = y0 + 84
            draw.rectangle([sx, sy, sx + 18, sy + 14], fill=hex_c, outline=(0, 0, 0, 255))

        frame_paths = sorted((OUT_ROOT / rec["id"] / "frames").glob("*.png"))
        n = len(frame_paths)
        sample_indices = [min(n - 1, round(i * (n - 1) / max(1, cols - 1))) for i in range(cols)]
        # Skip nearly-empty frame 0 if frame 1 has content when picking hero samples
        for col_idx, f_idx in enumerate(sample_indices):
            x0 = label_w + col_idx * (cell_w + pad_x)
            draw.rectangle([x0, y0, x0 + cell_w - 1, y0 + cell_h - 1], fill=felt_bg, outline=border_col)
            im = Image.open(frame_paths[f_idx]).convert("RGBA")
            # Fit cleanly inside cell keeping nearest-neighbor crisp pixels
            scale = min((cell_w - 10) / max(1, im.width), (cell_h - 18) / max(1, im.height))
            if scale >= 1:
                scale = max(1, int(scale))
            new_w = max(1, int(round(im.width * scale)))
            new_h = max(1, int(round(im.height * scale)))
            resized = im.resize((new_w, new_h), Image.Resampling.NEAREST)
            px = x0 + (cell_w - new_w) // 2
            py = y0 + (cell_h - 14 - new_h) // 2
            canvas.alpha_composite(resized, (px, py))
            draw.text((x0 + 5, y0 + cell_h - 14), f"f{f_idx + 1}/{n}", fill=(242, 230, 206, 200))

    qa_path = OUT_ROOT / "qa_contact_sheet.png"
    canvas.save(qa_path)
    return qa_path


def export_catalog_js() -> int:
    stdout = run_cmd([sys.executable, str(FX_SCRIPT), "list", "--pixelfx", str(PIXELFX_REPO)])
    data = json.loads(stdout)
    effects = data["effects"]
    payload = {
        "count": len(effects),
        "repository": "https://github.com/patch-gg/pixelfx",
        "effects": effects,
    }
    js_txt = (
        "/**\n"
        " * Square & Circle - Full PixelFX 244-Effect Searchable Catalog\n"
        " * Generated by tools/build_combat_fx.py via fx_pixelfx.py list\n"
        " */\n"
        "(function () {\n"
        '  "use strict";\n'
        f"  window.SQUARE_CIRCLE_PIXELFX_CATALOG = {json.dumps(payload, ensure_ascii=False, indent=2)};\n"
        "})();\n"
    )
    (VIEWER_DIR / "pixelfx-catalog-data.js").write_text(js_txt, encoding="utf-8", newline="\n")
    return len(effects)


def export_combat_fx_js(records: list[dict]) -> None:
    # Strip verbose renderSummary before writing viewer data
    clean = []
    for r in records:
        c = dict(r)
        c.pop("renderSummary", None)
        clean.append(c)
    payload = {
        "paletteHexFile": "../common_heroes/palette.hex",
        "credits": "../combat_fx/CREDITS.txt",
        "effects": clean,
    }
    js_txt = (
        "/**\n"
        " * Square & Circle - Rendered Combat/Boss/Projectile/UI PixelFX Bundle (14 Effects)\n"
        " * Generated by tools/build_combat_fx.py via fx_pixelfx.py (MIT pixelfx)\n"
        " */\n"
        "(function () {\n"
        '  "use strict";\n'
        f"  window.SQUARE_CIRCLE_COMBAT_FX = {json.dumps(payload, ensure_ascii=False, indent=2)};\n"
        "})();\n"
    )
    (VIEWER_DIR / "combat-fx-data.js").write_text(js_txt, encoding="utf-8", newline="\n")


def main() -> int:
    only_ids = set(sys.argv[1:]) if len(sys.argv) > 1 else None
    records = render_bundle(only_ids)
    qa_path = build_qa_contact_sheet(records)
    export_combat_fx_js(records)
    cat_count = export_catalog_js()
    print(f"DONE: rendered {len(records)} combat FX, QA sheet={qa_path}, catalog={cat_count} effects")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
