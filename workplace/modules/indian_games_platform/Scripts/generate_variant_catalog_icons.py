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
SOURCE_ROOT = Path(__file__).resolve().parent / "variant_catalog_source_masters"
WORKFLOW_URL = "https://comfy.org/catalog-media/c2a72b72-75ed-404c-8f7c-79fe651883b9/6ddf506c-9429-4a2b-8384-84a9756b1239"
MODEL = "FLUX.2 Klein 4B"
NEGATIVE_PROMPT = (
    "text, letters, labels, numbers, watermark, extra props, multiple boards, duplicate pieces, "
    "cropped board, warped geometry, incorrect perspective, flat illustration, cartoon, "
    "busy background, gradients, blurry detail, harsh shadows"
)
GAMES = {
    "chaupar_team": {
        "seed": 2812281021,
        "prompt": (
            "Premium miniature Indian heritage board game catalog artwork, 3/4 isometric view. "
            "Show exactly one complete traditional four-arm Chaupar board: four equal cross arms, "
            "each arm three squares wide and eight squares long, meeting at a large central square "
            "ghar. Clearly visible four-color pawn groups at the arm starts in antique gold, ruby, "
            "sapphire, and emerald, plus three small ivory-and-gold four-sided long dice near the "
            "center. Deep indigo playing surface, warm carved sandalwood frame, fine antique-gold "
            "inlay, refined Indian craft, realistic polished materials. Board centered, fully visible, "
            "isolated on a perfectly flat vivid magenta background for clean cutout, no cast shadow."
        ),
    },
    "siru_kattam": {
        "seed": 2812281022,
        "prompt": (
            "Premium miniature Indian heritage board game catalog artwork, 3/4 isometric view. "
            "Show exactly one compact square Siru Kattam board with a clearly legible 3-by-3 grid "
            "of nine intersections, every horizontal and vertical line, and both diagonal lines. "
            "Place three small antique-gold round counters and three deep-sapphire round counters "
            "on distinct intersections, leaving the remaining intersections empty. Deep indigo "
            "playing surface, warm carved sandalwood frame, fine antique-gold inlay, refined Indian "
            "craft, realistic polished materials. Board centered, fully visible, isolated on a "
            "perfectly flat vivid magenta background for clean cutout, no cast shadow."
        ),
    },
    "panch_kone_solitaire": {
        "seed": 2812281023,
        "prompt": (
            "Premium miniature Indian heritage board game catalog artwork, 3/4 isometric view. "
            "Show exactly one five-point-star Panch Kone solitaire board with a clear pentagram "
            "and inner pentagon, ten distinct connected intersections, nine small antique-gold "
            "round counters and exactly one visibly empty intersection. Deep indigo board surface, "
            "warm carved sandalwood frame, fine antique-gold line inlay, refined Indian craft, "
            "realistic polished materials. Star board centered, fully visible, isolated on a "
            "perfectly flat vivid magenta background for clean cutout, no cast shadow."
        ),
    },
    "chaturanga": {
        "seed": 2812292001,
        "prompt": (
            "Premium Indian heritage board-game catalog artwork, 3/4 isometric view. Show exactly one "
            "complete square Chaturanga board with an eight-by-eight indigo playing surface, warm carved "
            "sandalwood frame, precise antique-gold grid inlay, and a small balanced arrangement of "
            "matching gold and sapphire round-piece medallions including one subtle elephant motif. "
            "Refined Indian craft, polished realistic materials, rich midnight navy and gold palette, "
            "board centered and fully visible, isolated on a perfectly flat vivid magenta background "
            "for clean cutout, no cast shadow."
        ),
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


def remove_matte_fringe(image, background):
    rgba = image.convert("RGBA")
    pixels = []
    for red, green, blue, alpha in rgba.getdata():
        if alpha == 0:
            pixels.append((0, 0, 0, 0))
            continue
        inverse_alpha = 255 - alpha
        foreground = tuple(
            max(0, min(255, round((channel * 255 - matte * inverse_alpha) / alpha)))
            for channel, matte in zip((red, green, blue), background)
        )
        pixels.append((*foreground, alpha))
    cleaned = Image.new("RGBA", rgba.size)
    cleaned.putdata(pixels)
    return cleaned


def normalize_icon(source):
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
        raise ValueError("Generated catalog icon could not be separated from its background")
    left, top, right, bottom = bounds
    center_x = (left + right) / 2
    center_y = (top + bottom) / 2
    crop_size = max(1, round(max(right - left, bottom - top) * 1.08))
    foreground = image.convert("RGBA")
    foreground.putalpha(alpha)
    foreground = remove_matte_fringe(foreground, background)
    crop_left = round(center_x - crop_size / 2)
    crop_top = round(center_y - crop_size / 2)
    cropped = foreground.crop((crop_left, crop_top, crop_left + crop_size, crop_top + crop_size))
    return cropped.resize((SIZE, SIZE), Image.Resampling.LANCZOS)


def generate_source(api_key, game_id, game):
    workflow = deepcopy(load_workflow())
    workflow["76"]["inputs"]["value"] = game["prompt"]
    workflow["75:67"]["inputs"]["text"] = NEGATIVE_PROMPT
    workflow["75:73"]["inputs"]["noise_seed"] = game["seed"]
    workflow["9"]["inputs"]["filename_prefix"] = f"pasacowrie_{game_id}_catalog_icon"
    base_url = os.environ.get("COMFY_BASE_URL", "https://cloud.comfy.org").rstrip("/")
    if urlsplit(base_url).scheme != "https" or urlsplit(base_url).hostname != "cloud.comfy.org":
        raise ValueError("COMFY_BASE_URL must point to https://cloud.comfy.org")
    headers = {
        "Authorization": f"Bearer {api_key}",
        "Content-Type": "application/json",
        "Idempotency-Key": str(uuid.uuid4()),
    }
    response = requests.post(f"{base_url}/api/v2/jobs", headers=headers, json={"workflow": workflow}, timeout=90)
    if response.status_code not in (200, 201, 202):
        detail = response.text[:400].replace(api_key, "[redacted]")
        raise RuntimeError(f"Comfy Cloud rejected the {game_id} catalog icon job (HTTP {response.status_code}): {detail}")
    body = response.json()
    job_id = body.get("id") or body.get("job", {}).get("id")
    if not job_id:
        raise RuntimeError("Comfy Cloud accepted the job without an ID; inspect job history before retrying")
    print(f"Comfy Cloud accepted {game_id} catalog art: {job_id}")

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
        raise RuntimeError(f"Comfy Cloud {game_id} job ended with status {job.get('status', 'unknown')}; not resubmitting")
    outputs = [output for output in job.get("outputs", []) if output.get("content_type") == "image/png"]
    if not outputs or not outputs[0].get("url"):
        raise RuntimeError("Comfy Cloud completed without a downloadable PNG")
    output_url = urljoin(f"{base_url}/", outputs[0]["url"])
    if urlsplit(output_url).scheme != "https" or urlsplit(output_url).hostname != urlsplit(base_url).hostname:
        raise RuntimeError("Comfy Cloud returned an unexpected catalog icon image host")
    image_response = requests.get(
        output_url,
        headers={"Authorization": f"Bearer {api_key}"},
        allow_redirects=False,
        timeout=45,
    )
    if image_response.status_code in (301, 302, 303, 307, 308):
        location = image_response.headers.get("Location", "")
        if not location.startswith("https://"):
            raise RuntimeError("Comfy Cloud returned a non-HTTPS catalog icon link")
        image_response = requests.get(location, allow_redirects=False, timeout=120)
    image_response.raise_for_status()
    image = Image.open(BytesIO(image_response.content))
    image.load()
    return normalize_icon(image)


def write_asset(game_id, game, master):
    SOURCE_ROOT.mkdir(parents=True, exist_ok=True)
    asset_name = f"Game_{game_id}"
    source_path = SOURCE_ROOT / f"{asset_name}.png"
    master.save(source_path, optimize=True)
    digest = hashlib.sha256(source_path.read_bytes()).hexdigest()
    image_set = ASSET_ROOT / f"{asset_name}.imageset"
    image_set.mkdir(parents=True, exist_ok=True)
    asset_path = image_set / f"{asset_name}.png"
    master.save(asset_path, optimize=True)
    (image_set / "Contents.json").write_text(json.dumps({
        "images": [{"filename": asset_path.name, "idiom": "universal"}],
        "info": {"author": "xcode", "version": 1},
    }, indent=2) + "\n")
    return {
        "asset": asset_name,
        "provider": "Comfy Cloud",
        "model": MODEL,
        "workflow": WORKFLOW_URL,
        "prompt": game["prompt"],
        "negative_prompt": NEGATIVE_PROMPT,
        "seed": game["seed"],
        "source_master_sha256": digest,
    }


def repair_existing_mattes():
    manifest_path = SOURCE_ROOT / "generation_manifest.json"
    manifests = json.loads(manifest_path.read_text()) if manifest_path.is_file() else {}
    for game_id in GAMES:
        asset_name = f"Game_{game_id}"
        source_path = SOURCE_ROOT / f"{asset_name}.png"
        asset_path = ASSET_ROOT / f"{asset_name}.imageset" / f"{asset_name}.png"
        if not source_path.is_file():
            continue
        if not source_path.is_file() or not asset_path.is_file():
            raise FileNotFoundError(f"Missing generated source or app asset for {game_id}")
        with Image.open(source_path) as source:
            cleaned = remove_matte_fringe(source, (255, 0, 255))
        cleaned.save(source_path, optimize=True)
        cleaned.save(asset_path, optimize=True)
        manifests.setdefault(game_id, {})["source_master_sha256"] = hashlib.sha256(source_path.read_bytes()).hexdigest()
    manifest_path.write_text(json.dumps(manifests, indent=2) + "\n")
    print(f"Removed magenta matte fringe from {len(GAMES)} existing catalog icons")


def main():
    import argparse

    parser = argparse.ArgumentParser(description="Generate PasaCowrie named-variant catalog icons with Comfy Cloud.")
    parser.add_argument("--force", action="store_true", help="Generate new masters even when source masters already exist.")
    parser.add_argument("--repair-matte", action="store_true", help="Remove background-color fringe from existing generated icons without new jobs.")
    parser.add_argument("--only", choices=sorted(GAMES), help="Process one catalog icon without changing the others.")
    arguments = parser.parse_args()
    if arguments.repair_matte:
        repair_existing_mattes()
        return
    api_key = ""
    manifest_path = SOURCE_ROOT / "generation_manifest.json"
    manifests = json.loads(manifest_path.read_text()) if manifest_path.is_file() else {}
    games = {arguments.only: GAMES[arguments.only]} if arguments.only else GAMES
    for game_id, game in games.items():
        master_path = SOURCE_ROOT / f"Game_{game_id}.png"
        if master_path.is_file() and not arguments.force:
            with Image.open(master_path) as existing:
                master = existing.convert("RGBA")
            print(f"Reusing normalized {game_id} master; no Cloud job submitted")
        else:
            if not api_key:
                api_key = load_api_key()
            if not api_key:
                raise SystemExit("Configure COMFY_API_KEY in the ignored root .env or process environment")
            master = generate_source(api_key, game_id, game)
        manifests[game_id] = write_asset(game_id, game, master)
    manifest_path.write_text(json.dumps(manifests, indent=2) + "\n")
    print(f"Wrote catalog icons for {len(games)} PasaCowrie games")


if __name__ == "__main__":
    main()