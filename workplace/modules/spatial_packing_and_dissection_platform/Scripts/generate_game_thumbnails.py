#!/usr/bin/env python3
"""Generate unique per-game Comfy Cloud thumbnails matching Knotas/Udokus Game_<id> convention."""
from __future__ import annotations

import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from generate_spatial_assets import load_api_key, load_workflow, submit_comfy_job, write_asset, SOURCE_ROOT, ASSET_ROOT

GAME_ASSETS = [
    ("Game_tetromino_4x4", 4200101, "Crisp 45-degree isometric 4x4 grid tray tightly packed with four chunky beveled tetromino blocks (square, L, I) in anodized Prussian sapphire (#0F4C81), brushed solar gold (#D97706), and frosted glass on matte deep obsidian (#0B0E14), studio rim light, no text."),
    ("Game_pentomino_6x10", 4200102, "Crisp 45-degree isometric rectangular 6x10 puzzle tray filled with interlocking flat beveled pentomino tiles in Prussian sapphire (#0F4C81), warm solar gold (#D97706), teal slate, and frosted glass on matte deep obsidian (#0B0E14), studio lighting, no text."),
    ("Game_pentomino_8x8_dudeney", 4200103, "Crisp 45-degree isometric 8x8 dark slate checkerboard frame packed with beveled sapphire (#0F4C81) and gold (#D97706) pentomino tiles leaving an empty recessed 2x2 center square hole, matte deep obsidian (#0B0E14) background, no text."),
    ("Game_polyomino_orders_1_5", 4200104, "Crisp 45-degree isometric square mosaic tray combining tiny monomino, domino, tromino, tetromino, and pentomino tiles in sapphire blue (#0F4C81), brushed brass gold (#D97706), and frosted crystal with one empty corner well on deep obsidian (#0B0E14), no text."),
    ("Game_hexomino_6x6", 4200105, "Crisp 45-degree isometric symmetrical 6x6 polygon tray built from six interlocking 6-square beveled hexomino plates in anodized sapphire (#0F4C81), solar gold (#D97706), and smoked frosted glass on deep obsidian (#0B0E14), no text."),
    ("Game_slothouber_graatsma_3x3x3", 4200106, "Crisp 45-degree isometric 3x3x3 cube puzzle composed of six precision-machined 1x2x2 anodized Prussian sapphire (#0F4C81) slabs and three glowing brushed solar gold (#D97706) 1x1x1 unit cubes staggered on deep obsidian (#0B0E14), no text."),
    ("Game_conway_cube_4x4x4", 4200107, "Crisp 45-degree isometric 4x4x4 architectural cube puzzle made of long staggered perpendicular rectangular cuboid bars in brushed brass gold (#D97706), Prussian sapphire (#0F4C81), and translucent frosted glass on deep obsidian (#0B0E14), no text."),
    ("Game_tangram_4x4", 4200108, "Crisp 45-degree isometric classic seven-piece Tangram square puzzle crafted from flat beveled triangular, square, and parallelogram plates in brushed solar gold (#D97706), Prussian sapphire (#0F4C81), and ivory enamel on deep obsidian (#0B0E14), no text."),
    ("Game_stomachion_12x12", 4200109, "Crisp 45-degree isometric ancient Archimedes Stomachion fourteen-piece geometric square dissection in warm antique solar gold (#D97706), Prussian sapphire (#0F4C81), and frosted glass shards cleanly fitted inside a dark obsidian (#0B0E14) frame, no text."),
    ("Game_greek_cross_square_10x10", 4200110, "Crisp 45-degree isometric four-piece rotational pinwheel dissection transforming a symmetrical Greek cross into a solid square, four identical beveled quadrilateral plates in alternating Prussian sapphire (#0F4C81) and solar gold (#D97706) on deep obsidian (#0B0E14), no text."),
]


def main() -> None:
    api_key = load_api_key()
    if not api_key:
        raise RuntimeError("COMFY_API_KEY missing")
    base_workflow = load_workflow()
    entries = []
    for name, seed, prompt in GAME_ASSETS:
        out_file = ASSET_ROOT / f"{name}.imageset" / f"{name}.png"
        if out_file.is_file():
            print(f"Skipping existing {name}", flush=True)
            continue
        spec = {"name": name, "kind": "imageset", "size": (512, 512), "seed": seed, "prompt": prompt}
        img, job_id = submit_comfy_job(api_key, base_workflow, spec)
        entries.append(write_asset(spec, img, job_id))
        print(f"Wrote {name}", flush=True)

    manifest_path = SOURCE_ROOT / "generation_manifest.json"
    existing = json.loads(manifest_path.read_text()) if manifest_path.is_file() else []
    by_name = {e["asset"]: e for e in existing}
    for e in entries:
        by_name[e["asset"]] = e
    manifest_path.write_text(json.dumps(list(by_name.values()), indent=2) + "\n")
    print("Done generating per-game thumbnails.")


if __name__ == "__main__":
    main()
