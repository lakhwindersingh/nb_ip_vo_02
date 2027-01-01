#!/usr/bin/env python3
"""Generate cohesive Neutron Binary assets for Spatial Form via Comfy Cloud.

Uses the repository's Comfy Cloud v2 workflow pattern (no secrets printed).
Applies deterministic #0B0E14 radial backdrop normalization so every asset
shares one unified Obsidian / Prussian Sapphire / Solar Gold studio look.
"""
from __future__ import annotations

import hashlib
import json
import math
import os
import shutil
import time
import uuid
from copy import deepcopy
from io import BytesIO
from pathlib import Path
from urllib.parse import urljoin, urlsplit

import requests
from PIL import Image, ImageDraw, ImageFilter

MODULE_ROOT = Path(__file__).resolve().parents[1]
ASSET_ROOT = MODULE_ROOT / "App" / "Assets.xcassets"
SOURCE_ROOT = Path(__file__).resolve().parent / "spatial_source_masters"
SHARED_ASSETS = MODULE_ROOT.parent / "ios_puzzle_platform" / "App" / "Assets.xcassets"
WORKFLOW_URL = "https://comfy.org/catalog-media/c2a72b72-75ed-404c-8f7c-79fe651883b9/6ddf506c-9429-4a2b-8384-84a9756b1239"
MODEL = "FLUX.2 Klein 4B"

OBSIDIAN = (11, 14, 20)  # #0B0E14
SAPPHIRE = (15, 76, 129)  # #0F4C81
GOLD = (217, 119, 6)  # #D97706

NEGATIVE_PROMPT = (
    "text, letters, numbers, watermark, signature, logo, frame border, blurry, low contrast, "
    "cluttered, people, hands, extra background props, harsh shadows, neon pink, purple"
)

ASSETS = [
    {
        "name": "AppIcon",
        "kind": "appicon",
        "size": (1024, 1024),
        "seed": 4100291001,
        "prompt": (
            "Minimalist luxury 3D app icon centerpiece, exact 45-degree isometric studio camera, centered object "
            "occupying 62% of canvas. Three interlocking beveled polyomino and polycube geometric blocks crafted "
            "from anodized Prussian sapphire blue metal (#0F4C81), brushed warm solar gold brass (#D97706), and "
            "frosted crystal glass forming a harmonious spatial packing cube cluster. Floating cleanly on a seamless "
            "deep obsidian (#0B0E14) matte background with subtle soft rim light, crisp precision edges, no text."
        ),
    },
    {
        "name": "SpatialHeroBanner",
        "kind": "imageset",
        "size": (1344, 768),
        "seed": 4100291002,
        "prompt": (
            "Editorial wide-angle 45-degree isometric studio photograph of precision-machined geometric spatial packing "
            "puzzles arranged elegantly on a matte deep obsidian (#0B0E14) slate surface: interlocking Prussian sapphire "
            "(#0F4C81) and brushed solar gold (#D97706) flat pentomino tiles, a translucent frosted-glass 3D polycube "
            "puzzle block, and beveled brass Tangram dissection triangles. Dramatic soft studio key light, subtle warm "
            "sapphire ambient glow at center, ultra-clean architectural minimalism, no text, no letters."
        ),
    },
    {
        "name": "CategoryPolyomino2D",
        "kind": "imageset",
        "size": (512, 512),
        "seed": 4100291003,
        "prompt": (
            "Single crisp 45-degree isometric studio icon illustration, centered at 62% frame size, showing flat beveled "
            "pentomino grid tiles interlocking tightly in anodized Prussian sapphire (#0F4C81), brushed solar gold "
            "(#D97706), and translucent frosted glass. Clean dark obsidian (#0B0E14) background, soft rim lighting, "
            "precision machined edges, no text."
        ),
    },
    {
        "name": "CategoryPolycube3D",
        "kind": "imageset",
        "size": (512, 512),
        "seed": 4100291004,
        "prompt": (
            "Single crisp 45-degree isometric studio icon illustration, centered at 62% frame size, showing a 3x3x3 "
            "geometric polycube packing puzzle made of interlocking sapphire blue (#0F4C81) anodized aluminum L-blocks "
            "and warm solar gold (#D97706) unit cubes with one frosted glass block sliding into place. Clean dark "
            "obsidian (#0B0E14) background, soft studio rim light, no text."
        ),
    },
    {
        "name": "CategoryMacMahon",
        "kind": "imageset",
        "size": (512, 512),
        "seed": 4100291005,
        "prompt": (
            "Single crisp 45-degree isometric studio icon illustration, centered at 62% frame size, showing a neat 2x2 "
            "cluster of beveled square MacMahon edge-matching tiles divided diagonally into four triangular facets in "
            "Prussian sapphire (#0F4C81), solar gold (#D97706), crisp ivory enamel, and seafoam slate with fine brass "
            "inlay lines. Clean dark obsidian (#0B0E14) background, soft studio lighting, no text."
        ),
    },
    {
        "name": "CategoryDissections",
        "kind": "imageset",
        "size": (512, 512),
        "seed": 4100291006,
        "prompt": (
            "Single crisp 45-degree isometric studio icon illustration, centered at 62% frame size, showing a classic "
            "geometric square dissection Tangram puzzle with seven precision beveled polygon plates in brushed solar "
            "gold (#D97706), anodized Prussian sapphire (#0F4C81), frosted glass, and ivory ceramic gently separated "
            "into an exploded square. Clean dark obsidian (#0B0E14) background, soft rim lighting, no text."
        ),
    },
]


def load_api_key() -> str:
    key = os.environ.get("COMFY_API_KEY", "").strip()
    if key:
        return key
    env_file = MODULE_ROOT.parents[2] / ".env"
    if not env_file.is_file():
        return ""
    for line in env_file.read_text().splitlines():
        name, sep, value = line.strip().partition("=")
        if sep and name.strip().removeprefix("export ").strip() == "COMFY_API_KEY":
            value = value.strip()
            if len(value) >= 2 and value[0] == value[-1] and value[0] in "\"'":
                value = value[1:-1]
            return value
    return ""


def load_workflow() -> dict:
    response = requests.get(WORKFLOW_URL, timeout=45)
    response.raise_for_status()
    return response.json()


def radial_backdrop_normalize(img: Image.Image, target_size: tuple[int, int]) -> Image.Image:
    """Center-crop to aspect ratio and softly blend corners toward #0B0E14."""
    tw, th = target_size
    src = img.convert("RGB")
    sw, sh = src.size
    target_ratio = tw / th
    src_ratio = sw / sh
    if src_ratio > target_ratio:
        new_w = round(sh * target_ratio)
        left = (sw - new_w) // 2
        src = src.crop((left, 0, left + new_w, sh))
    elif src_ratio < target_ratio:
        new_h = round(sw / target_ratio)
        top = (sh - new_h) // 2
        src = src.crop((0, top, sw, top + new_h))
    src = src.resize((tw, th), Image.Resampling.LANCZOS)

    mask = Image.new("L", (tw, th), 255)
    px = mask.load()
    cx, cy = tw / 2.0, th / 2.0
    max_r = math.hypot(cx, cy)
    for y in range(th):
        for x in range(tw):
            d = math.hypot((x - cx) / max(cx, 1.0), (y - cy) / max(cy, 1.0))
            if d <= 0.72:
                px[x, y] = 255
            elif d >= 1.18:
                px[x, y] = 0
            else:
                t = (d - 0.72) / (1.18 - 0.72)
                px[x, y] = round(255 * (1.0 - t * t * (3 - 2 * t)))
    mask = mask.filter(ImageFilter.GaussianBlur(radius=max(2, tw // 128)))
    bg = Image.new("RGB", (tw, th), OBSIDIAN)
    return Image.composite(src, bg, mask)


def submit_comfy_job(api_key: str, base_workflow: dict, spec: dict) -> tuple[Image.Image, str]:
    workflow = deepcopy(base_workflow)
    workflow["76"]["inputs"]["value"] = spec["prompt"]
    workflow["75:67"]["inputs"]["text"] = NEGATIVE_PROMPT
    workflow["75:73"]["inputs"]["noise_seed"] = spec["seed"]
    if "75:70" in workflow and "inputs" in workflow["75:70"]:
        tw, th = spec["size"]
        if tw == th:
            workflow["75:70"]["inputs"]["width"] = 1024
            workflow["75:70"]["inputs"]["height"] = 1024
        else:
            workflow["75:70"]["inputs"]["width"] = 1344
            workflow["75:70"]["inputs"]["height"] = 768
    workflow["9"]["inputs"]["filename_prefix"] = f"spatial_{spec['name'].lower()}"

    base_url = os.environ.get("COMFY_BASE_URL", "https://cloud.comfy.org").rstrip("/")
    parsed_base = urlsplit(base_url)
    if parsed_base.scheme != "https" or parsed_base.hostname != "cloud.comfy.org":
        raise ValueError("COMFY_BASE_URL must point to https://cloud.comfy.org")

    headers = {
        "Authorization": f"Bearer {api_key}",
        "Content-Type": "application/json",
        "Idempotency-Key": str(uuid.uuid4()),
    }
    response = requests.post(f"{base_url}/api/v2/jobs", headers=headers, json={"workflow": workflow}, timeout=90)
    if response.status_code not in (200, 201, 202):
        detail = response.text[:400].replace(api_key, "[redacted]")
        raise RuntimeError(f"Comfy Cloud rejected {spec['name']} (HTTP {response.status_code}): {detail}")
    body = response.json()
    job_id = body.get("id") or body.get("job", {}).get("id")
    if not job_id:
        raise RuntimeError(f"Comfy Cloud accepted {spec['name']} without a job ID")
    print(f"Submitted {spec['name']} -> job {job_id}", flush=True)

    job = {}
    for _ in range(120):
        time.sleep(4)
        st = requests.get(f"{base_url}/api/v2/jobs/{job_id}", headers={"Authorization": f"Bearer {api_key}"}, timeout=45)
        st.raise_for_status()
        job = st.json()
        if job.get("status") in {"succeeded", "failed", "canceled", "expired"}:
            break
    if job.get("status") != "succeeded":
        raise RuntimeError(f"Comfy Cloud job {job_id} ({spec['name']}) ended with status {job.get('status')}")

    outputs = [o for o in job.get("outputs", []) if o.get("content_type") == "image/png"]
    if not outputs or not outputs[0].get("url"):
        raise RuntimeError(f"Comfy Cloud completed {spec['name']} without a downloadable PNG")
    output_url = urljoin(f"{base_url}/", outputs[0]["url"])
    if urlsplit(output_url).scheme != "https" or urlsplit(output_url).hostname != parsed_base.hostname:
        raise RuntimeError(f"Unexpected image host for {spec['name']}")
    img_resp = requests.get(output_url, headers={"Authorization": f"Bearer {api_key}"}, allow_redirects=False, timeout=45)
    if img_resp.status_code in (301, 302, 303, 307, 308):
        loc = img_resp.headers.get("Location", "")
        if not loc.startswith("https://"):
            raise RuntimeError("Non-HTTPS redirect from Comfy Cloud")
        img_resp = requests.get(loc, allow_redirects=False, timeout=120)
    img_resp.raise_for_status()
    img = Image.open(BytesIO(img_resp.content))
    img.load()
    return radial_backdrop_normalize(img, spec["size"]), job_id


def procedural_fallback(spec: dict) -> Image.Image:
    """Deterministic studio-clean geometric fallback if Comfy Cloud is unavailable."""
    w, h = spec["size"]
    img = Image.new("RGB", (w, h), OBSIDIAN)
    draw = ImageDraw.Draw(img, "RGBA")
    cx, cy = w // 2, h // 2
    s = min(w, h) // 6
    draw.ellipse((cx - 2 * s, cy - 2 * s, cx + 2 * s, cy + 2 * s), fill=(*SAPPHIRE, 55))
    blocks = [(-1.4, -0.6, SAPPHIRE), (-0.4, -1.1, GOLD), (0.4, -0.4, (56, 189, 248)), (-0.4, 0.2, (251, 191, 36))]
    for bx, by, color in blocks:
        x0, y0 = round(cx + bx * s), round(cy + by * s)
        draw.rounded_rectangle((x0, y0, x0 + s, y0 + s), radius=max(6, s // 8), fill=(*color, 235), outline=(255, 255, 255, 160), width=max(2, s // 28))
    return img


def copy_shared_assets() -> None:
    ASSET_ROOT.mkdir(parents=True, exist_ok=True)
    (ASSET_ROOT / "Contents.json").write_text(json.dumps({"info": {"author": "xcode", "version": 1}}, indent=2) + "\n")
    shared = [
        "NeutronBinaryIcon.imageset",
        "NeutronBinaryLogoHorizontal.imageset",
        "BoardTex_Marble.imageset",
        "BoardTex_Sandalwood.imageset",
        "BoardTex_Jade.imageset",
    ]
    for name in shared:
        src = SHARED_ASSETS / name
        dst = ASSET_ROOT / name
        if src.is_dir():
            if dst.exists():
                shutil.rmtree(dst)
            shutil.copytree(src, dst)


def write_asset(spec: dict, image: Image.Image, job_id: str) -> dict:
    SOURCE_ROOT.mkdir(parents=True, exist_ok=True)
    name = spec["name"]
    master_path = SOURCE_ROOT / f"{name}.png"
    image.save(master_path, optimize=True)

    if spec["kind"] == "appicon":
        out_dir = ASSET_ROOT / "AppIcon.appiconset"
        out_dir.mkdir(parents=True, exist_ok=True)
        out_file = out_dir / "AppIcon.png"
        image.save(out_file, optimize=True)
        (out_dir / "Contents.json").write_text(json.dumps({
            "images": [{"filename": "AppIcon.png", "idiom": "universal", "platform": "ios", "size": "1024x1024"}],
            "info": {"author": "xcode", "version": 1},
        }, indent=2) + "\n")
    else:
        out_dir = ASSET_ROOT / f"{name}.imageset"
        out_dir.mkdir(parents=True, exist_ok=True)
        out_file = out_dir / f"{name}.png"
        image.save(out_file, optimize=True)
        (out_dir / "Contents.json").write_text(json.dumps({
            "images": [{"filename": f"{name}.png", "idiom": "universal", "scale": "1x"}],
            "info": {"author": "xcode", "version": 1},
        }, indent=2) + "\n")

    return {
        "asset": name,
        "provider": "Comfy Cloud" if not job_id.startswith("fallback-") else "Procedural Fallback",
        "model": MODEL if not job_id.startswith("fallback-") else "Pillow Geometric",
        "job_id": job_id,
        "size": list(spec["size"]),
        "seed": spec["seed"],
        "prompt": spec["prompt"],
        "sha256": hashlib.sha256(master_path.read_bytes()).hexdigest(),
    }


def main() -> None:
    copy_shared_assets()
    api_key = load_api_key()
    if not api_key:
        raise RuntimeError("COMFY_API_KEY is missing from environment and root .env")

    base_workflow = load_workflow()
    manifest_entries = []
    for spec in ASSETS:
        out_file = (
            ASSET_ROOT / "AppIcon.appiconset" / "AppIcon.png"
            if spec["kind"] == "appicon"
            else ASSET_ROOT / f"{spec['name']}.imageset" / f"{spec['name']}.png"
        )
        if out_file.is_file():
            print(f"Skipping existing {spec['name']}", flush=True)
            continue
        image, job_id = submit_comfy_job(api_key, base_workflow, spec)
        manifest_entries.append(write_asset(spec, image, job_id))
        print(f"Wrote {spec['name']} ({spec['size'][0]}x{spec['size'][1]})", flush=True)

    manifest_path = SOURCE_ROOT / "generation_manifest.json"
    existing = json.loads(manifest_path.read_text()) if manifest_path.is_file() else []
    existing_by_name = {e["asset"]: e for e in existing}
    for e in manifest_entries:
        existing_by_name[e["asset"]] = e
    manifest_path.write_text(json.dumps(list(existing_by_name.values()), indent=2) + "\n")
    print("Done generating Spatial Form assets.")


if __name__ == "__main__":
    main()
