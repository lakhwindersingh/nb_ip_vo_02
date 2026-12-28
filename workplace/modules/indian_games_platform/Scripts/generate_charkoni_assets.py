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
from PIL import Image, ImageChops, ImageOps


SIZE = 512
ROOT = Path(__file__).resolve().parents[1]
ASSET_ROOT = ROOT / "App" / "Assets.xcassets"
MASTER_ROOT = Path(__file__).resolve().parent / "charkoni_source_masters"
WORKFLOW_URL = "https://comfy.org/catalog-media/c2a72b72-75ed-404c-8f7c-79fe651883b9/6ddf506c-9429-4a2b-8384-84a9756b1239"
MODEL = "FLUX.2 Klein 4B"
SEED = 2812261201
PROMPT = (
    "Single premium Indian heritage race-game pawn medallion, perfectly top-down orthographic view, "
    "one centered circular coin filling most of the square frame. The center has a bold, symmetrical "
    "four-petal lotus rosette in raised bas-relief with four tiny engraved dots, surrounded by a finely "
    "ridged concentric rim. Antique gold metal, crisp restrained hand engraving, crafted collectible "
    "game token, straight overhead with no perspective or tilt. Isolated on a perfectly flat vivid "
    "magenta background, no cast shadow."
)
NEGATIVE_PROMPT = (
    "letters, text, words, numbers, watermark, extra objects, multiple coins, stacked coins, "
    "angled view, perspective, side view, oval, cropped coin, cast shadow, textured background, "
    "gradients, blurry details, cluttered engraving"
)
PALETTES = {
    "Amber": {
        "Light": ("#513208", "#C98A25", "#FFF1C9"),
        "Dark": ("#68470D", "#DDAA36", "#FFF5D5"),
    },
    "Ruby": {
        "Light": ("#4E171C", "#C44A50", "#FFE8E5"),
        "Dark": ("#74232B", "#E66B70", "#FFF0EB"),
    },
    "Sapphire": {
        "Light": ("#102A4E", "#4F81C4", "#EAF3FF"),
        "Dark": ("#16395F", "#679AE0", "#F0F6FF"),
    },
    "Emerald": {
        "Light": ("#123B2F", "#338B63", "#E3F8E9"),
        "Dark": ("#18553F", "#54B987", "#ECFFF3"),
    },
}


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


def normalize_coin(source):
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
    alpha = distance.point(lambda value: max(0, min(255, (value - 45) * 255 // 60)))
    bounds = alpha.point(lambda value: 255 if value >= 64 else 0).getbbox()
    if bounds is None:
        raise ValueError("Generated pawn could not be separated from its background")
    left, top, right, bottom = bounds
    center_x = (left + right) / 2
    center_y = (top + bottom) / 2
    crop_size = max(SIZE, round(max(right - left, bottom - top) * 1.06))
    crop_left = round(center_x - crop_size / 2)
    crop_top = round(center_y - crop_size / 2)
    foreground = image.convert("RGBA")
    foreground.putalpha(alpha)
    cropped = foreground.crop((crop_left, crop_top, crop_left + crop_size, crop_top + crop_size))
    return cropped.resize((SIZE, SIZE), Image.Resampling.LANCZOS)


def generate_source(api_key):
    workflow = deepcopy(load_workflow())
    workflow["76"]["inputs"]["value"] = PROMPT
    workflow["75:67"]["inputs"]["text"] = NEGATIVE_PROMPT
    workflow["75:73"]["inputs"]["noise_seed"] = SEED
    workflow["9"]["inputs"]["filename_prefix"] = "charkoni_four_seat_pawn"
    base_url = os.environ.get("COMFY_BASE_URL", "https://cloud.comfy.org").rstrip("/")
    if urlsplit(base_url).scheme != "https" or urlsplit(base_url).hostname != "cloud.comfy.org":
        raise ValueError("COMFY_BASE_URL must point to https://cloud.comfy.org")
    headers = {
        "Authorization": f"Bearer {api_key}",
        "Content-Type": "application/json",
        "Idempotency-Key": str(uuid.uuid5(uuid.NAMESPACE_URL, f"charkoni-pawn-{SEED}")),
    }
    response = requests.post(f"{base_url}/api/v2/jobs", headers=headers, json={"workflow": workflow}, timeout=90)
    if response.status_code not in (200, 201, 202):
        raise RuntimeError(f"Comfy Cloud rejected the Charkoni pawn job (HTTP {response.status_code})")
    body = response.json()
    job_id = body.get("id") or body.get("job", {}).get("id")
    if not job_id:
        raise RuntimeError("Comfy Cloud accepted the job without returning an ID; inspect job history before retrying")
    print(f"Comfy Cloud accepted the Charkoni pawn job: {job_id}")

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
        raise RuntimeError(f"Comfy Cloud pawn job ended with status {job.get('status', 'unknown')}; not resubmitting")
    outputs = [output for output in job.get("outputs", []) if output.get("content_type") == "image/png"]
    if not outputs or not outputs[0].get("url"):
        raise RuntimeError("Comfy Cloud completed without a downloadable PNG")
    output_url = urljoin(f"{base_url}/", outputs[0]["url"])
    if urlsplit(output_url).scheme != "https" or urlsplit(output_url).hostname != urlsplit(base_url).hostname:
        raise RuntimeError("Comfy Cloud returned an unexpected pawn image host")
    image_response = requests.get(
        output_url,
        headers={"Authorization": f"Bearer {api_key}"},
        allow_redirects=False,
        timeout=45,
    )
    if image_response.status_code in (301, 302, 303, 307, 308):
        location = image_response.headers.get("Location", "")
        if not location.startswith("https://"):
            raise RuntimeError("Comfy Cloud returned a non-HTTPS pawn image link")
        image_response = requests.get(location, allow_redirects=False, timeout=120)
    image_response.raise_for_status()
    image = Image.open(BytesIO(image_response.content))
    image.load()
    return normalize_coin(image)


def recolor(master, palette):
    shadow, midtone, highlight = palette
    result = ImageOps.colorize(
        ImageOps.grayscale(master), black=shadow, mid=midtone, white=highlight, midpoint=128
    ).convert("RGBA")
    result.putalpha(master.getchannel("A"))
    return result


def write_assets(master):
    MASTER_ROOT.mkdir(parents=True, exist_ok=True)
    master_path = MASTER_ROOT / "CharkoniPawn.png"
    master.save(master_path, optimize=True)
    digest = hashlib.sha256(master_path.read_bytes()).hexdigest()
    for seat, appearances in PALETTES.items():
        set_name = f"InGame_CharkoniPawn_{seat}"
        image_set = ASSET_ROOT / f"{set_name}.imageset"
        image_set.mkdir(parents=True, exist_ok=True)
        images = []
        for appearance, palette in appearances.items():
            filename = f"{set_name}_{appearance}.png"
            recolor(master, palette).save(image_set / filename, optimize=True)
            images.append({
                "filename": filename,
                "idiom": "universal",
                "appearances": [{"appearance": "luminosity", "value": appearance.lower()}],
            })
        (image_set / "Contents.json").write_text(json.dumps({
            "images": images,
            "info": {"author": "xcode", "version": 1},
        }, indent=2) + "\n")
    provenance = {
        "provider": "Comfy Cloud",
        "model": MODEL,
        "workflow": WORKFLOW_URL,
        "prompt": PROMPT,
        "negative_prompt": NEGATIVE_PROMPT,
        "seed": SEED,
        "source_master_sha256": digest,
        "seat_colorways": list(PALETTES),
        "appearances": ["Light", "Dark"],
    }
    (MASTER_ROOT / "generation_manifest.json").write_text(json.dumps(provenance, indent=2) + "\n")
    print(f"Wrote one source master and eight matched Charkoni pawn assets under {ASSET_ROOT}")


def main():
    import argparse

    parser = argparse.ArgumentParser(description="Generate matched four-seat Charkoni coin pawns with Comfy Cloud.")
    parser.add_argument("--force", action="store_true", help="Generate a new source master even when one already exists.")
    arguments = parser.parse_args()
    master_path = MASTER_ROOT / "CharkoniPawn.png"
    if master_path.is_file() and not arguments.force:
        with Image.open(master_path) as existing:
            master = existing.convert("RGBA")
        print("Reusing the normalized Comfy source master; no Cloud job submitted")
    else:
        api_key = load_api_key()
        if not api_key:
            raise SystemExit("Configure COMFY_API_KEY in the ignored root .env or process environment")
        master = generate_source(api_key)
        print("Generated the Charkoni pawn source master with Comfy Cloud")
    write_assets(master)


if __name__ == "__main__":
    main()