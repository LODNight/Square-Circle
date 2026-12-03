#!/usr/bin/env python3
"""
Import all 42 Chibi Hero characters (36 tier heroes + 6 fighter branch variants)
from art/ into the GameMaker Studio 2 project Square&Cirlce.

Generates 126 sprites (idle, run, attack) with 128x128 frames, origin (64, 88),
FPS 6/12/12, assigns tg_heroes_low / tg_heroes_high Texture Groups, and
registers folders, texture groups, and resources inside Square&Cirlce.yyp.
"""

import json
import os
import re
import shutil
import struct
import uuid

try:
    from PIL import Image
except ImportError:
    Image = None

NAMESPACE = uuid.UUID("7f3b9c40-5e1a-4b88-9e22-6a4d1100c301")

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ART_DIR = os.path.join(ROOT, "art")
GM_DIR = os.path.join(ROOT, "Square&Cirlce")
YYP_PATH = os.path.join(GM_DIR, "Square&Cirlce.yyp")

ROLES = ["warrior", "tank", "assassin", "mage", "archer", "support"]
TIERS = ["common", "uncommon", "rare", "epic", "legendary", "mystic"]
VARIANTS = [
    "epic_knight",
    "legendary_knight",
    "epic_heavy_armor",
    "legendary_heavy_armor",
    "epic_mercenary",
    "legendary_mercenary",
]

ANIMS = [
    ("idle", 4, 6.0),
    ("run", 6, 12.0),
    ("attack", 6, 12.0),
]


def det_uuid(key: str) -> str:
    return str(uuid.uuid5(NAMESPACE, key))


def strip_trailing_commas(text: str) -> str:
    out = []
    in_str = False
    esc = False
    i = 0
    n = len(text)
    while i < n:
        ch = text[i]
        if in_str:
            out.append(ch)
            if esc:
                esc = False
            elif ch == "\\":
                esc = True
            elif ch == '"':
                in_str = False
            i += 1
        else:
            if ch == '"':
                in_str = True
                out.append(ch)
                i += 1
            elif ch == ",":
                j = i + 1
                while j < n and text[j] in " \t\r\n":
                    j += 1
                if j < n and text[j] in "}]":
                    i += 1
                    continue
                out.append(ch)
                i += 1
            else:
                out.append(ch)
                i += 1
    return "".join(out)


def load_gm_json(path: str) -> dict:
    with open(path, "r", encoding="utf-8") as f:
        return json.loads(strip_trailing_commas(f.read()))


def read_png_size(path: str) -> tuple[int, int]:
    with open(path, "rb") as f:
        hdr = f.read(24)
    if hdr[:8] != b"\x89PNG\r\n\x1a\n":
        raise ValueError(f"Not a PNG file: {path}")
    return struct.unpack(">II", hdr[16:24])


def compute_alpha_bbox(png_paths: list[str]) -> tuple[int, int, int, int]:
    if Image is None:
        return (32, 95, 28, 88)
    left, top, right, bottom = 128, 128, -1, -1
    for p in png_paths:
        with Image.open(p) as im:
            rgba = im.convert("RGBA")
            bbox = rgba.getbbox()
            if bbox is not None:
                l, t, r, b = bbox
                left = min(left, l)
                top = min(top, t)
                right = max(right, r - 1)
                bottom = max(bottom, b - 1)
    if right < left or bottom < top:
        return (32, 95, 28, 88)
    return (left, right, top, bottom)


def build_hero_sources() -> list[dict]:
    entries = []
    # Common heroes
    for role in ROLES:
        key = f"common_{role}"
        entries.append({
            "key": key,
            "frames_dir": os.path.join(ART_DIR, "common_heroes", "heroes", key, "2x_gm", "frames"),
            "parent_name": "Common",
            "parent_path": "folders/Sprites/Heroes/Common.yy",
            "tg": "tg_heroes_low",
        })
    # Tier heroes (uncommon..mystic)
    for tier in TIERS[1:]:
        tg = "tg_heroes_low" if tier in ("uncommon", "rare") else "tg_heroes_high"
        cap_tier = tier.capitalize()
        for role in ROLES:
            key = f"{tier}_{role}"
            entries.append({
                "key": key,
                "frames_dir": os.path.join(ART_DIR, "tiers", tier, "heroes", key, "2x_gm", "frames"),
                "parent_name": cap_tier,
                "parent_path": f"folders/Sprites/Heroes/{cap_tier}.yy",
                "tg": tg,
            })
    # Fighter branch variants
    for key in VARIANTS:
        entries.append({
            "key": key,
            "frames_dir": os.path.join(ART_DIR, "variants", "heroes", key, "2x_gm", "frames"),
            "parent_name": "Variants",
            "parent_path": "folders/Sprites/Heroes/Variants.yy",
            "tg": "tg_heroes_high",
        })
    return entries


def create_gm_sprite(hero_entry: dict, anim_name: str, frame_count: int, fps: float) -> str:
    spr_name = f"spr_h_{hero_entry['key']}_{anim_name}"
    spr_dir = os.path.join(GM_DIR, "sprites", spr_name)
    layers_dir = os.path.join(spr_dir, "layers")
    os.makedirs(layers_dir, exist_ok=True)

    src_frames = []
    for idx in range(frame_count):
        fp = os.path.join(hero_entry["frames_dir"], f"{anim_name}_{idx:02d}.png")
        if not os.path.isfile(fp):
            raise FileNotFoundError(f"Missing frame: {fp}")
        w, h = read_png_size(fp)
        if (w, h) != (128, 128):
            raise ValueError(f"Unexpected dimensions {w}x{h} in {fp}, expected 128x128")
        src_frames.append(fp)

    bbox_left, bbox_right, bbox_top, bbox_bottom = compute_alpha_bbox(src_frames)
    layer_uuid = det_uuid(f"{spr_name}:layer:default")

    frames_json = []
    keyframes_json = []
    for idx, src_png in enumerate(src_frames):
        frame_uuid = det_uuid(f"{spr_name}:frame:{idx}")
        keyframe_uuid = det_uuid(f"{spr_name}:keyframe:{idx}")

        dst_png = os.path.join(spr_dir, f"{frame_uuid}.png")
        dst_layer_dir = os.path.join(layers_dir, frame_uuid)
        os.makedirs(dst_layer_dir, exist_ok=True)
        dst_layer_png = os.path.join(dst_layer_dir, f"{layer_uuid}.png")

        shutil.copyfile(src_png, dst_png)
        shutil.copyfile(src_png, dst_layer_png)

        frames_json.append(
            '    {"$GMSpriteFrame":"v1","%Name":"' + frame_uuid + '","name":"' + frame_uuid + '","resourceType":"GMSpriteFrame","resourceVersion":"2.0",},'
        )
        keyframes_json.append(
            '            {"$Keyframe<SpriteFrameKeyframe>":"","Channels":{\n'
            '                "0":{"$SpriteFrameKeyframe":"","Id":{"name":"' + frame_uuid + '","path":"sprites/' + spr_name + '/' + spr_name + '.yy",},"resourceType":"SpriteFrameKeyframe","resourceVersion":"2.0",},\n'
            '              },"Disabled":false,"id":"' + keyframe_uuid + '","IsCreationKey":false,"Key":' + f"{float(idx):.1f}" + ',"Length":1.0,"resourceType":"Keyframe<SpriteFrameKeyframe>","resourceVersion":"2.0","Stretch":false,},'
        )

    tg = hero_entry["tg"]
    yy_content = (
        '{\n'
        '  "$GMSprite":"v2",\n'
        f'  "%Name":"{spr_name}",\n'
        '  "bboxMode":0,\n'
        f'  "bbox_bottom":{bbox_bottom},\n'
        f'  "bbox_left":{bbox_left},\n'
        f'  "bbox_right":{bbox_right},\n'
        f'  "bbox_top":{bbox_top},\n'
        '  "collisionKind":1,\n'
        '  "collisionTolerance":0,\n'
        '  "DynamicTexturePage":false,\n'
        '  "edgeFiltering":false,\n'
        '  "For3D":false,\n'
        '  "frames":[\n'
        + "\n".join(frames_json) + "\n"
        '  ],\n'
        '  "gridX":0,\n'
        '  "gridY":0,\n'
        '  "height":128,\n'
        '  "HTile":false,\n'
        '  "layers":[\n'
        f'    {{"$GMImageLayer":"","%Name":"{layer_uuid}","blendMode":0,"displayName":"default","isLocked":false,"name":"{layer_uuid}","opacity":100.0,"resourceType":"GMImageLayer","resourceVersion":"2.0","visible":true,}},\n'
        '  ],\n'
        f'  "name":"{spr_name}",\n'
        '  "nineSlice":null,\n'
        '  "origin":9,\n'
        '  "parent":{\n'
        f'    "name":"{hero_entry["parent_name"]}",\n'
        f'    "path":"{hero_entry["parent_path"]}",\n'
        '  },\n'
        '  "preMultiplyAlpha":false,\n'
        '  "resourceType":"GMSprite",\n'
        '  "resourceVersion":"2.0",\n'
        '  "sequence":{\n'
        '    "$GMSequence":"v1",\n'
        f'    "%Name":"{spr_name}",\n'
        '    "autoRecord":true,\n'
        '    "backdropHeight":768,\n'
        '    "backdropImageOpacity":0.5,\n'
        '    "backdropImagePath":"",\n'
        '    "backdropWidth":1366,\n'
        '    "backdropXOffset":0.0,\n'
        '    "backdropYOffset":0.0,\n'
        '    "events":{\n'
        '      "$KeyframeStore<MessageEventKeyframe>":"",\n'
        '      "Keyframes":[],\n'
        '      "resourceType":"KeyframeStore<MessageEventKeyframe>",\n'
        '      "resourceVersion":"2.0",\n'
        '    },\n'
        '    "eventStubScript":null,\n'
        '    "eventToFunction":{},\n'
        f'    "length":{float(frame_count):.1f},\n'
        '    "lockOrigin":false,\n'
        '    "moments":{\n'
        '      "$KeyframeStore<MomentsEventKeyframe>":"",\n'
        '      "Keyframes":[],\n'
        '      "resourceType":"KeyframeStore<MomentsEventKeyframe>",\n'
        '      "resourceVersion":"2.0",\n'
        '    },\n'
        f'    "name":"{spr_name}",\n'
        '    "playback":1,\n'
        f'    "playbackSpeed":{fps:.1f},\n'
        '    "playbackSpeedType":0,\n'
        '    "resourceType":"GMSequence",\n'
        '    "resourceVersion":"2.0",\n'
        '    "showBackdrop":true,\n'
        '    "showBackdropImage":false,\n'
        '    "timeUnits":1,\n'
        '    "tracks":[\n'
        '      {"$GMSpriteFramesTrack":"","builtinName":0,"events":[],"inheritsTrackColour":true,"interpolation":1,"isCreationTrack":false,"keyframes":{"$KeyframeStore<SpriteFrameKeyframe>":"","Keyframes":[\n'
        + "\n".join(keyframes_json) + "\n"
        '          ],"resourceType":"KeyframeStore<SpriteFrameKeyframe>","resourceVersion":"2.0",},"modifiers":[],"name":"frames","resourceType":"GMSpriteFramesTrack","resourceVersion":"2.0","spriteId":null,"trackColour":0,"tracks":[],"traits":0,},\n'
        '    ],\n'
        '    "visibleRange":null,\n'
        '    "volume":1.0,\n'
        '    "xorigin":64,\n'
        '    "yorigin":88,\n'
        '  },\n'
        '  "swatchColours":null,\n'
        '  "swfPrecision":0.5,\n'
        '  "textureGroupId":{\n'
        f'    "name":"{tg}",\n'
        f'    "path":"texturegroups/{tg}",\n'
        '  },\n'
        '  "type":0,\n'
        '  "VTile":false,\n'
        '  "width":128,\n'
        '}\n'
    )

    yy_path = os.path.join(spr_dir, f"{spr_name}.yy")
    with open(yy_path, "w", encoding="utf-8", newline="\n") as f:
        f.write(yy_content)
    return spr_name


def update_yyp(created_sprites: list[str]) -> None:
    yyp = load_gm_json(YYP_PATH)

    desired_folders = [
        ("Heroes", "folders/Sprites/Heroes.yy"),
        ("Common", "folders/Sprites/Heroes/Common.yy"),
        ("Uncommon", "folders/Sprites/Heroes/Uncommon.yy"),
        ("Rare", "folders/Sprites/Heroes/Rare.yy"),
        ("Epic", "folders/Sprites/Heroes/Epic.yy"),
        ("Legendary", "folders/Sprites/Heroes/Legendary.yy"),
        ("Mystic", "folders/Sprites/Heroes/Mystic.yy"),
        ("Variants", "folders/Sprites/Heroes/Variants.yy"),
    ]
    existing_folders = {f["folderPath"] for f in yyp.get("Folders", [])}
    for fname, fpath in desired_folders:
        if fpath not in existing_folders:
            yyp["Folders"].append({
                "$GMFolder": "",
                "%Name": fname,
                "folderPath": fpath,
                "name": fname,
                "resourceType": "GMFolder",
                "resourceVersion": "2.0",
            })
            existing_folders.add(fpath)

    existing_tgs = {tg["name"] for tg in yyp.get("TextureGroups", [])}
    for tg_name in ("tg_heroes_low", "tg_heroes_high"):
        if tg_name not in existing_tgs:
            yyp["TextureGroups"].append({
                "$GMTextureGroup": "",
                "%Name": tg_name,
                "autocrop": True,
                "border": 2,
                "compressFormat": "bz2",
                "customOptions": "",
                "directory": "",
                "groupParent": None,
                "isScaled": True,
                "loadType": "default",
                "mipsToGenerate": 0,
                "name": tg_name,
                "resourceType": "GMTextureGroup",
                "resourceVersion": "2.0",
                "targets": -1,
            })
            existing_tgs.add(tg_name)

    existing_res = {r["id"]["name"] for r in yyp.get("resources", [])}
    for spr_name in created_sprites:
        if spr_name not in existing_res:
            yyp["resources"].append({
                "id": {
                    "name": spr_name,
                    "path": f"sprites/{spr_name}/{spr_name}.yy",
                }
            })
            existing_res.add(spr_name)

    yyp["resources"].sort(key=lambda r: (r["id"]["path"].split("/")[0], r["id"]["name"]))

    with open(YYP_PATH, "w", encoding="utf-8", newline="\n") as f:
        json.dump(yyp, f, indent=2)
        f.write("\n")


def main() -> None:
    heroes = build_hero_sources()
    assert len(heroes) == 42, f"Expected 42 heroes, found {len(heroes)}"

    created = []
    for h in heroes:
        for anim_name, frame_count, fps in ANIMS:
            spr_name = create_gm_sprite(h, anim_name, frame_count, fps)
            created.append(spr_name)

    update_yyp(created)
    print(f"Imported {len(heroes)} heroes -> {len(created)} sprites registered in {os.path.basename(YYP_PATH)}.")


if __name__ == "__main__":
    main()
