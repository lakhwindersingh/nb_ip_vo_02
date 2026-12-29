import argparse
import hashlib
import json
import os
import time
import uuid
from io import BytesIO
from pathlib import Path
from urllib.parse import urljoin, urlsplit

import requests
from PIL import Image


ROOT = Path(__file__).resolve().parents[2]
WORKFLOW_URL = "https://comfy.org/catalog-media/c2a72b72-75ed-404c-8f7c-79fe651883b9/6ddf506c-9429-4a2b-8384-84a9756b1239"
BASE_URL = "https://cloud.comfy.org"
MODEL = "FLUX.2 Klein 4B"
WIDTH = 1344
HEIGHT = 768
MANIFEST_PATH = ROOT / "workplace" / "docs" / "app_hero_banner_generation_manifest.json"
STYLE = (
    "Premium editorial mobile-game hero artwork in a cohesive midnight-navy and antique-gold family. "
    "Wide horizontal 16:9 composition, matte near-black navy studio background, restrained engraved "
    "gold inlay, realistic crafted game object, three-quarter tabletop perspective, refined materials, "
    "soft warm key light, controlled highlights, crisp silhouette, elegant and uncluttered. Place the "
    "main object at the right-center and leave the left third dark and quiet for optional title overlays. "
    "Keep the full object visible with generous margins; no text, no lettering, no logo, no watermark."
)
NEGATIVE_PROMPT = (
    "text, letters, numerals, labels, logos, watermark, people, hands, extra objects, duplicate boards, "
    "cropped subject, warped geometry, incorrect perspective, flat cartoon illustration, low resolution, "
    "blurry detail, bright white background, neon colors, magenta reflections, purple tint, harsh shadows"
)
ICON_STYLE = (
    "Premium minimalist mobile-game app icon artwork in a cohesive midnight-navy and antique-gold family. "
    "Square 1:1 composition, one iconic central game object, clear silhouette readable at small size, "
    "polished realistic materials, restrained warm gold highlights on a deep matte navy background, "
    "balanced studio lighting, full icon artwork extends to the square canvas edges, no frame, no text, "
    "no letters, no numbers, no logo, no watermark."
)
ICON_APPS = {
    "udokus": {
        "asset_dir": "workplace/modules/ios_puzzle_platform/App/Assets.xcassets/AppIcon.appiconset",
        "filename": "AppIcon.png",
        "seed": 2812292001,
        "motif": (
            "A single precise three-by-three logic grid tile with thick antique-gold recessed lines, "
            "one luminous ivory square marker, elegant square navy base, no written digits or symbols."
        ),
    },
    "mazeshift": {
        "asset_dir": "workplace/modules/progressive_maze_games_platform/App/Assets.xcassets/AppIcon.appiconset",
        "filename": "AppIcon.png",
        "seed": 2812292002,
        "motif": (
            "A compact top-down square maze tile made of bold antique-gold corridors on deep navy stone, "
            "one small amber goal medallion at the center, simple paths and strong contrast, no gray outer backdrop."
        ),
    },
}
APPS = {
    "roomboard": {
        "asset_dir": "workplace/modules/boardless_p2p_tabletop_platform/App/Assets.xcassets/RoomBoardHeroBanner.imageset",
        "filename": "RoomBoardHeroBanner.png",
        "seed": 2812291001,
        "motif": "A refined wooden tabletop strategy board with clean gold grid lines and two distinct ivory and garnet playing tokens.",
    },
    "lexiconforge": {
        "asset_dir": "workplace/modules/crossword_and_word_hunt_platform/App/Assets.xcassets/LexiconForgeHeroBanner.imageset",
        "filename": "LexiconForgeHeroBanner.png",
        "seed": 2812291002,
        "motif": "An ivory crossword tile board with precise recessed squares, a few dark inlay blocks, and one small antique-gold letterless clue medallion.",
    },
    "chakrapatra": {
        "asset_dir": "workplace/modules/indian_card_games_platform/App/Assets.xcassets/ChakraPatraHeroBanner.imageset",
        "filename": "ChakraPatraHeroBanner.png",
        "seed": 2812291003,
        "motif": "A small fan of circular Indian Ganjifa cards around an ornate navy-and-gold sun medallion; card faces carry only abstract ornamental motifs, no readable marks.",
    },
    "pasacowrie": {
        "asset_dir": "workplace/modules/indian_games_platform/App/Assets.xcassets/PasaCowrieHeroBanner.imageset",
        "filename": "PasaCowrieHeroBanner.png",
        "seed": 2812291004,
        "motif": "A four-arm Indian race board meeting at a central square, engraved navy and gold pathways, with a few small cowrie shells and seat-distinct pawns.",
    },
    "dokus": {
        "asset_dir": "workplace/modules/ios_puzzle_platform/App/Assets.xcassets/DokusHeroBanner.imageset",
        "filename": "DokusHeroBanner.png",
        "seed": 2812291005,
        "motif": "A precise ivory logic-puzzle grid mounted on a dark navy base, with a few raised gold markers and no written digits or symbols.",
    },
    "mazeshift": {
        "asset_dir": "workplace/modules/progressive_maze_games_platform/App/Assets.xcassets/MazeShiftHeroBanner.imageset",
        "filename": "MazeShiftHeroBanner.png",
        "seed": 2812291006,
        "motif": "A layered dark-stone maze board with an elegant winding gold path leading toward one warm amber light at its center.",
    },
    "knotas": {
        "asset_dir": "workplace/modules/tactile_puzzle_platform/App/Assets.xcassets/KnotasHeroBanner.imageset",
        "filename": "KnotasHeroBanner.png",
        "seed": 2812291007,
        "motif": "A tactile puzzle of interwoven antique-gold cords and interlocking metal rings resting on a dark navy felt board, clearly separated loops and no hands.",
    },
}


def load_api_key():
    key = os.environ.get("COMFY_API_KEY", "").strip()
    if key:
        return key
    env_file = ROOT / ".env"
    if not env_file.is_file():
        return ""
    for line in env_file.read_text().splitlines():
        name, separator, value = line.strip().partition("=")
        if separator and name.strip().removeprefix("export ").strip() == "COMFY_API_KEY":
            value = value.strip()
            if len(value) >= 2 and value[0] == value[-1] and value[0] in "\"'":
                value = value[1:-1]
            return value
    return ""


def read_manifest():
    if MANIFEST_PATH.is_file():
        manifest = json.loads(MANIFEST_PATH.read_text())
        manifest.setdefault("banners", {})
        manifest.setdefault("icons", {})
        return manifest
    return {
        "provider": "Comfy Cloud",
        "model": MODEL,
        "workflow_url": WORKFLOW_URL,
        "resolution": {"width": WIDTH, "height": HEIGHT},
        "shared_style_prompt": STYLE,
        "negative_prompt": NEGATIVE_PROMPT,
        "banners": {},
        "icons": {},
    }


def write_manifest(manifest):
    MANIFEST_PATH.parent.mkdir(parents=True, exist_ok=True)
    temporary = MANIFEST_PATH.with_suffix(".json.tmp")
    temporary.write_text(json.dumps(manifest, indent=2) + "\n")
    temporary.replace(MANIFEST_PATH)


def load_workflow(app_id, kind):
    response = requests.get(WORKFLOW_URL, timeout=45)
    response.raise_for_status()
    workflow = response.json()
    assets = APPS if kind == "banner" else ICON_APPS
    style = STYLE if kind == "banner" else ICON_STYLE
    width, height = (WIDTH, HEIGHT) if kind == "banner" else (1024, 1024)
    workflow["76"]["inputs"]["value"] = f"{style} {assets[app_id]['motif']}"
    workflow["75:67"]["inputs"]["text"] = NEGATIVE_PROMPT
    workflow["75:68"]["inputs"]["value"] = width
    workflow["75:69"]["inputs"]["value"] = height
    workflow["75:73"]["inputs"]["noise_seed"] = assets[app_id]["seed"]
    workflow["9"]["inputs"]["filename_prefix"] = f"game_app_{kind}_{app_id}"
    return workflow


def poll_job(job_id, headers):
    for _ in range(120):
        time.sleep(5)
        response = requests.get(f"{BASE_URL}/api/v2/jobs/{job_id}", headers=headers, timeout=45)
        response.raise_for_status()
        job = response.json()
        if job.get("status") in {"succeeded", "failed", "canceled", "expired"}:
            return job
    raise TimeoutError(f"Comfy Cloud job {job_id} is still running; resume from the recorded manifest")


def submit_or_resume(app_id, kind, api_key, manifest):
    category = "banners" if kind == "banner" else "icons"
    assets = APPS if kind == "banner" else ICON_APPS
    style = STYLE if kind == "banner" else ICON_STYLE
    entry = manifest[category].get(app_id, {})
    headers = {"Authorization": f"Bearer {api_key}"}
    job_id = entry.get("job_id") if entry.get("status") == "running" else None
    if not job_id:
        workflow = load_workflow(app_id, kind)
        idempotency_key = str(uuid.uuid5(uuid.NAMESPACE_URL, f"game-app-{kind}-{app_id}-{assets[app_id]['seed']}"))
        response = requests.post(
            f"{BASE_URL}/api/v2/jobs",
            headers={
                **headers,
                "Content-Type": "application/json",
                "Idempotency-Key": idempotency_key,
            },
            json={"workflow": workflow},
            timeout=90,
        )
        if response.status_code not in (200, 201, 202):
            raise RuntimeError(f"Comfy Cloud rejected {app_id} {kind} art (HTTP {response.status_code})")
        body = response.json()
        job_id = body.get("id") or body.get("job", {}).get("id")
        if not job_id:
            raise RuntimeError("Comfy Cloud accepted the job without an ID; check job history before retrying")
        manifest[category][app_id] = {
            "status": "running",
            "job_id": job_id,
            "seed": assets[app_id]["seed"],
            "prompt": f"{style} {assets[app_id]['motif']}",
            "kind": kind,
        }
        write_manifest(manifest)
        print(f"Comfy Cloud accepted {app_id} {kind} art job {job_id}")

    job = poll_job(job_id, headers)
    if job.get("status") != "succeeded":
        manifest[category][app_id]["status"] = job.get("status", "unknown")
        write_manifest(manifest)
        raise RuntimeError(f"Comfy Cloud {app_id} {kind} job ended with status {job.get('status', 'unknown')}; not resubmitting")
    outputs = [output for output in job.get("outputs", []) if output.get("content_type") == "image/png"]
    if not outputs or not outputs[0].get("url"):
        raise RuntimeError("Comfy Cloud completed without a downloadable PNG")
    output_url = urljoin(f"{BASE_URL}/", outputs[0]["url"])
    if urlsplit(output_url).scheme != "https" or urlsplit(output_url).hostname != urlsplit(BASE_URL).hostname:
        raise RuntimeError("Comfy Cloud returned an unexpected hero image host")
    image_response = requests.get(output_url, headers=headers, allow_redirects=False, timeout=45)
    if image_response.status_code in (301, 302, 303, 307, 308):
        location = image_response.headers.get("Location", "")
        if not location.startswith("https://"):
            raise RuntimeError("Comfy Cloud returned a non-HTTPS hero image link")
        image_response = requests.get(location, allow_redirects=False, timeout=120)
    image_response.raise_for_status()
    image = Image.open(BytesIO(image_response.content)).convert("RGB")
    image.load()
    expected_size = (WIDTH, HEIGHT) if kind == "banner" else (1024, 1024)
    if image.size != expected_size:
        raise ValueError(f"Generated {kind} has unexpected dimensions {image.size}; expected {expected_size}")
    return image, job_id


def integrate_asset(app_id, kind, image, job_id, manifest):
    category = "banners" if kind == "banner" else "icons"
    app = APPS[app_id] if kind == "banner" else ICON_APPS[app_id]
    asset_dir = ROOT / app["asset_dir"]
    asset_path = asset_dir / app["filename"]
    asset_contents = json.loads((asset_dir / "Contents.json").read_text())
    if not any(item.get("filename") == app["filename"] and item.get("idiom") == "universal" for item in asset_contents["images"]):
        raise ValueError(f"Asset catalog does not map {app['filename']} as a universal image")
    temporary = asset_path.with_suffix(".png.tmp")
    image.save(temporary, format="PNG", optimize=True)
    temporary.replace(asset_path)
    digest = hashlib.sha256(asset_path.read_bytes()).hexdigest()
    width, height = image.size
    manifest[category][app_id].update({
        "status": "integrated",
        "job_id": job_id,
        "asset_path": str(asset_path.relative_to(ROOT)),
        "sha256": digest,
        "dimensions": {"width": width, "height": height},
    })
    write_manifest(manifest)
    print(f"Integrated {app_id} {kind} art ({width}x{height}, sha256 {digest[:12]})")


def main():
    parser = argparse.ArgumentParser(description="Generate consistent game-app hero banners and icons with Comfy Cloud.")
    parser.add_argument("--kind", choices=("banner", "icon"), default="banner", help="Choose an app hero banner or app icon.")
    parser.add_argument("--app", required=True, help="App key from the selected artwork family.")
    parser.add_argument("--force", action="store_true", help="Submit new art even if this asset is already integrated.")
    args = parser.parse_args()
    assets = APPS if args.kind == "banner" else ICON_APPS
    if args.app not in assets:
        parser.error(f"unknown {args.kind} app key {args.app!r}; choose from {', '.join(sorted(assets))}")
    manifest = read_manifest()
    category = "banners" if args.kind == "banner" else "icons"
    existing = manifest[category].get(args.app, {})
    if existing.get("status") == "integrated" and not args.force:
        print(f"{args.app} {args.kind} already integrated; skipping")
        return
    api_key = load_api_key()
    if not api_key:
        raise SystemExit("Configure COMFY_API_KEY in the ignored root .env or process environment")
    image, job_id = submit_or_resume(args.app, args.kind, api_key, manifest)
    integrate_asset(args.app, args.kind, image, job_id, manifest)


if __name__ == "__main__":
    main()