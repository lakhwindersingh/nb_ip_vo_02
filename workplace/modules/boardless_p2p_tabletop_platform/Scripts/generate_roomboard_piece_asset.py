import hashlib
import json
import os
import time
import uuid
from copy import deepcopy
from io import BytesIO
from pathlib import Path
from statistics import median
from urllib.parse import urljoin, urlsplit

import requests
from PIL import Image, ImageChops


SIZE = 512
ROOT = Path(__file__).resolve().parents[1]
ASSET_ROOT = ROOT / "App" / "Assets.xcassets"
SOURCE_ROOT = Path(__file__).resolve().parent / "roomboard_source_masters"
WORKFLOW_URL = "https://comfy.org/catalog-media/c2a72b72-75ed-404c-8f7c-79fe651883b9/6ddf506c-9429-4a2b-8384-84a9756b1239"
MODEL = "FLUX.2 Klein 4B"
SEED = 2812293101
ASSET_NAME = "Piece_Minimalist_Relief"
PROMPT = (
    "One premium minimalist board-game token relief, exact straight-down top view, perfectly centered and "
    "circular, a flat ivory ceramic disk with a fine antique-gold engraved eight-petal rosette and two thin "
    "concentric rim lines, crisp understated craftsmanship, symmetrical, clean readable geometry at small size, "
    "even soft studio lighting, no perspective and no visible side wall. Isolated on a perfectly flat vivid "
    "magenta background for clean cutout, no cast shadow, no board, no additional pieces."
)
NEGATIVE_PROMPT = (
    "text, letters, numbers, watermark, extra props, multiple tokens, pawn shape, board, tabletop, "
    "isometric view, angled camera, perspective, side wall, deep cast shadow, blurry detail, asymmetrical ornament"
)


def load_api_key():
    key = os.environ.get("COMFY_API_KEY", "").strip()
    if key:
        return key
    env_file = Path(__file__).resolve().parents[4] / ".env"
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


def load_workflow():
    response = requests.get(WORKFLOW_URL, timeout=45)
    response.raise_for_status()
    return response.json()


def normalize_piece(source):
    image = source.convert("RGB")
    width, height = image.size
    samples = (
        image.getpixel((2, 2)), image.getpixel((width - 3, 2)),
        image.getpixel((2, height - 3)), image.getpixel((width - 3, height - 3)),
        image.getpixel((width // 2, 2)), image.getpixel((width // 2, height - 3)),
        image.getpixel((2, height // 2)), image.getpixel((width - 3, height // 2)),
    )
    background = tuple(round(median(sample[channel] for sample in samples)) for channel in range(3))
    difference = ImageChops.difference(image, Image.new("RGB", image.size, background))
    red, green, blue = difference.split()
    distance = ImageChops.lighter(ImageChops.lighter(red, green), blue)
    alpha = distance.point(lambda value: max(0, min(255, (value - 42) * 255 // 64)))
    bounds = alpha.point(lambda value: 255 if value >= 64 else 0).getbbox()
    if bounds is None:
        raise ValueError("Generated piece art could not be separated from its background")

    left, top, right, bottom = bounds
    center_x = (left + right) / 2
    center_y = (top + bottom) / 2
    crop_size = max(1, round(max(right - left, bottom - top) * 1.08))
    foreground = image.convert("RGBA")
    foreground.putalpha(alpha)
    pixels = []
    for red, green, blue, opacity in foreground.getdata():
        if opacity == 0:
            pixels.append((0, 0, 0, 0))
            continue
        channels = tuple(
            max(0, min(255, round((channel * 255 - matte * (255 - opacity)) / opacity)))
            for channel, matte in zip((red, green, blue), background)
        )
        pixels.append((*channels, opacity))
    foreground.putdata(pixels)
    crop_left = round(center_x - crop_size / 2)
    crop_top = round(center_y - crop_size / 2)
    cropped = foreground.crop((crop_left, crop_top, crop_left + crop_size, crop_top + crop_size))
    return cropped.resize((SIZE, SIZE), Image.Resampling.LANCZOS)


def generate_source(api_key):
    workflow = deepcopy(load_workflow())
    workflow["76"]["inputs"]["value"] = PROMPT
    workflow["75:67"]["inputs"]["text"] = NEGATIVE_PROMPT
    workflow["75:73"]["inputs"]["noise_seed"] = SEED
    workflow["9"]["inputs"]["filename_prefix"] = "roomboard_piece_relief"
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
        raise RuntimeError(f"Comfy Cloud rejected the Boardless piece-art job (HTTP {response.status_code}): {detail}")
    body = response.json()
    job_id = body.get("id") or body.get("job", {}).get("id")
    if not job_id:
        raise RuntimeError("Comfy Cloud accepted the job without an ID; inspect job history before retrying")
    print(f"Comfy Cloud accepted Boardless piece art: {job_id}")

    job = {}
    for _ in range(120):
        time.sleep(5)
        status_response = requests.get(
            f"{base_url}/api/v2/jobs/{job_id}",
            headers={"Authorization": f"Bearer {api_key}"},
            timeout=45,
        )
        status_response.raise_for_status()
        job = status_response.json()
        if job.get("status") in {"succeeded", "failed", "canceled", "expired"}:
            break
    if job.get("status") != "succeeded":
        raise RuntimeError(f"Comfy Cloud piece-art job ended with status {job.get('status', 'unknown')}; not resubmitting")

    outputs = [output for output in job.get("outputs", []) if output.get("content_type") == "image/png"]
    if not outputs or not outputs[0].get("url"):
        raise RuntimeError("Comfy Cloud completed without a downloadable PNG")
    output_url = urljoin(f"{base_url}/", outputs[0]["url"])
    if urlsplit(output_url).scheme != "https" or urlsplit(output_url).hostname != parsed_base.hostname:
        raise RuntimeError("Comfy Cloud returned an unexpected piece image host")
    image_response = requests.get(
        output_url,
        headers={"Authorization": f"Bearer {api_key}"},
        allow_redirects=False,
        timeout=45,
    )
    if image_response.status_code in (301, 302, 303, 307, 308):
        location = image_response.headers.get("Location", "")
        if not location.startswith("https://"):
            raise RuntimeError("Comfy Cloud returned a non-HTTPS piece image link")
        image_response = requests.get(location, allow_redirects=False, timeout=120)
    image_response.raise_for_status()
    image = Image.open(BytesIO(image_response.content))
    image.load()
    return normalize_piece(image), job_id


def write_asset(master, job_id):
    SOURCE_ROOT.mkdir(parents=True, exist_ok=True)
    source_path = SOURCE_ROOT / f"{ASSET_NAME}.png"
    master.save(source_path, optimize=True)
    asset_path = ASSET_ROOT / f"{ASSET_NAME}.imageset" / f"{ASSET_NAME}.png"
    asset_path.parent.mkdir(parents=True, exist_ok=True)
    master.save(asset_path, optimize=True)
    (asset_path.parent / "Contents.json").write_text(json.dumps({
        "images": [{"filename": asset_path.name, "idiom": "universal"}],
        "info": {"author": "xcode", "version": 1},
    }, indent=2) + "\n")

    manifest = {
        "asset": ASSET_NAME,
        "provider": "Comfy Cloud",
        "model": MODEL,
        "workflow": WORKFLOW_URL,
        "job_id": job_id,
        "prompt": PROMPT,
        "negative_prompt": NEGATIVE_PROMPT,
        "seed": SEED,
        "source_master_sha256": hashlib.sha256(source_path.read_bytes()).hexdigest(),
    }
    (SOURCE_ROOT / "generation_manifest.json").write_text(json.dumps(manifest, indent=2) + "\n")


def main():
    api_key = load_api_key()
    if not api_key:
        raise RuntimeError("COMFY_API_KEY is unavailable in the environment or ignored root .env")
    master, job_id = generate_source(api_key)
    write_asset(master, job_id)
    print(f"Wrote {ASSET_NAME} and its generation provenance")


if __name__ == "__main__":
    main()