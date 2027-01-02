#!/usr/bin/env python3
"""Generate cohesive tactile beveled tile textures via Comfy Cloud for Spatial Form."""
from __future__ import annotations

import json
import sys
from pathlib import Path

from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
from generate_spatial_assets import load_api_key, load_workflow, submit_comfy_job, write_asset, SOURCE_ROOT, ASSET_ROOT

TILE_SPECS = [
    (
        "TileTex_Sapphire",
        4300101,
        "Exact straight-down flat top view of a single square luxury anodized Prussian sapphire blue (#0F4C81) machined metal game tile, subtle brushed metallic micro-grain, soft satin inner bevel frame catching cool sky-blue rim light along top and left edges, rich depth, zero perspective, fills entire square canvas edge-to-edge, no text, no symbols.",
    ),
    (
        "TileTex_Gold",
        4300102,
        "Exact straight-down flat top view of a single square luxury brushed solar gold brass (#D97706) machined game tile, fine satin directional brush grain, crisp chamfered gold bevel highlight along top and left edges, warm metallic sheen, zero perspective, fills entire square canvas edge-to-edge, no text, no symbols.",
    ),
    (
        "TileTex_Jade",
        4300103,
        "Exact straight-down flat top view of a single square luxury carved emerald teal jade (#0E9082) translucent stone game tile, ultra-subtle mineral veining, polished beveled rim with bright specular top highlight, zero perspective, fills entire square canvas edge-to-edge, no text, no symbols.",
    ),
    (
        "TileTex_Ruby",
        4300104,
        "Exact straight-down flat top view of a single square luxury deep crimson ruby enamel (#BE2E4C) lacquer game tile, subtle ceramic gloss, crisp beveled edge highlight along top and left edges, rich jewel depth, zero perspective, fills entire square canvas edge-to-edge, no text, no symbols.",
    ),
    (
        "TileTex_Indigo",
        4300105,
        "Exact straight-down flat top view of a single square luxury frosted royal indigo glass (#4F46CA) game tile, delicate satin sandblasted surface, luminous beveled glass edge catching soft white specular light, zero perspective, fills entire square canvas edge-to-edge, no text, no symbols.",
    ),
    (
        "TileTex_Bronze",
        4300106,
        "Exact straight-down flat top view of a single square luxury burnished antique copper bronze (#AD5810) game tile, subtle hammered satin metal texture, warm beveled edge highlights along top and left edges, zero perspective, fills entire square canvas edge-to-edge, no text, no symbols.",
    ),
    (
        "TileTex_Recessed",
        4300107,
        "Exact straight-down flat top view of a single square recessed dark obsidian slate (#161B26) board socket cavity, fine matte stone micro-texture, subtle inner dark shadow along top and left edges giving pressed-in depth, zero perspective, fills entire square canvas edge-to-edge, no text, no symbols.",
    ),
]


def crop_center_square(img: Image.Image, size: int = 256) -> Image.Image:
    rgb = img.convert("RGB")
    w, h = rgb.size
    side = min(w, h)
    # Trim slight outer padding if present
    margin = round(side * 0.04)
    left = (w - side) // 2 + margin
    top = (h - side) // 2 + margin
    cropped = rgb.crop((left, top, left + side - 2 * margin, top + side - 2 * margin))
    return cropped.resize((size, size), Image.Resampling.LANCZOS)


def main() -> None:
    api_key = load_api_key()
    if not api_key:
        raise RuntimeError("COMFY_API_KEY missing")
    base_workflow = load_workflow()
    entries = []
    for name, seed, prompt in TILE_SPECS:
        out_file = ASSET_ROOT / f"{name}.imageset" / f"{name}.png"
        if out_file.is_file():
            print(f"Skipping existing {name}", flush=True)
            continue
        spec = {"name": name, "kind": "imageset", "size": (256, 256), "seed": seed, "prompt": prompt}
        img, job_id = submit_comfy_job(api_key, base_workflow, spec)
        # Re-crop directly without radial obsidian fade so tile edges stay crisp & luminous!
        clean_tile = crop_center_square(img, 256)
        entries.append(write_asset(spec, clean_tile, job_id))
        print(f"Wrote {name} (256x256)", flush=True)

    manifest_path = SOURCE_ROOT / "generation_manifest.json"
    existing = json.loads(manifest_path.read_text()) if manifest_path.is_file() else []
    by_name = {e["asset"]: e for e in existing}
    for e in entries:
        by_name[e["asset"]] = e
    manifest_path.write_text(json.dumps(list(by_name.values()), indent=2) + "\n")
    print("Done generating tile textures.")


if __name__ == "__main__":
    main()
