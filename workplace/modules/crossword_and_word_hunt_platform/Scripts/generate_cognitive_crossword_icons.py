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
SOURCE_ROOT = Path(__file__).resolve().parent / "cognitive_crossword_source_masters"
WORKFLOW_URL = "https://comfy.org/catalog-media/c2a72b72-75ed-404c-8f7c-79fe651883b9/6ddf506c-9429-4a2b-8384-84a9756b1239"
MODEL = "FLUX.2 Klein 4B"
NEGATIVE_PROMPT = (
    "text, letters, labels, numbers, watermark, logo, extra props, duplicate boards, "
    "cropped puzzle, warped grid, incorrect perspective, flat illustration, cartoon, "
    "busy background, gradients, blurry detail, harsh shadows, magenta reflections, "
    "purple tint, colored bounce light"
)
STYLE = (
    "Premium LexiconForge editorial puzzle catalog artwork, miniature ivory crossword tile "
    "with a softly beveled near-black frame, restrained antique-gold inlay, matte parchment "
    "surface, precise recessed grid lines, polished realistic materials, refined craftsmanship, "
    "soft studio lighting, three-quarter tabletop perspective, centered square composition, "
    "entire object visible, isolated on a perfectly flat vivid magenta background for clean cutout, "
    "no cast shadow, no magenta light on the object."
)
GAMES = {
    "rebus_relay_crossword": {
        "seed": 2812281024,
        "motif": (
            "Show a compact crossword with one central square outlined by a distinctive double "
            "gold border, bridging one horizontal and one vertical word path; use a small pair of "
            "abstract inset glyph tiles to suggest a shared rebus token without readable text."
        ),
    },
    "meta_key_crossword": {
        "seed": 2812281025,
        "motif": (
            "Show four small crossword answer strips converging on one elegant antique-gold key "
            "medallion; mark one square on each strip with a tiny gold inset to suggest ordered "
            "letter extraction, with no readable writing."
        ),
    },
    "twin_grid_interlock": {
        "seed": 2812281026,
        "motif": (
            "Show two small ivory crossword grids side by side, joined by a pair of aligned gold "
            "bridge tiles between their inner edges; clearly communicate two linked boards as one "
            "coherent puzzle object."
        ),
    },
    "word_square_cross": {
        "seed": 2812281027,
        "motif": (
            "Show one precise square crossword grid with equal rows and columns, elegant gold "
            "corner markings, and a subtle mirrored center detail suggesting that every row and "
            "column forms a word; no readable writing."
        ),
    },
    "chain_link_crossword": {
        "seed": 2812281028,
        "motif": (
            "Show three short ivory crossword answer strips arranged in a clear progression and "
            "connected by two small antique-gold links; use a few repeated dark grid squares to "
            "suggest one-letter transformations, with no readable writing."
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


def remove_magenta_fringe(image):
    rgba = image.convert("RGBA")
    pixels = []
    for red, green, blue, alpha in rgba.getdata():
        magenta_strength = min(red, blue) - green
        if magenta_strength > 18 and abs(red - blue) < 110:
            alpha = 0
        pixels.append((red, green, blue, alpha) if alpha else (0, 0, 0, 0))
    cleaned = Image.new("RGBA", rgba.size)
    cleaned.putdata(pixels)
    return cleaned


def generate_source(api_key, game_id, game):
    workflow = deepcopy(load_workflow())
    workflow["76"]["inputs"]["value"] = f"{STYLE} {game['motif']}"
    workflow["75:67"]["inputs"]["text"] = NEGATIVE_PROMPT
    workflow["75:73"]["inputs"]["noise_seed"] = game["seed"]
    workflow["9"]["inputs"]["filename_prefix"] = f"lexiconforge_{game_id}_catalog_icon"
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
        raise RuntimeError(f"Comfy Cloud rejected the {game_id} catalog icon job (HTTP {response.status_code})")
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
    if urlsplit(output_url).scheme != "https" or urlsplit(output_url).hostname != parsed_base.hostname:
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
    master = remove_magenta_fringe(master)
    asset_name = f"Tile_{game_id}"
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
        "prompt": f"{STYLE} {game['motif']}",
        "negative_prompt": NEGATIVE_PROMPT,
        "seed": game["seed"],
        "source_master_sha256": digest,
    }


def main():
    import argparse

    parser = argparse.ArgumentParser(description="Generate LexiconForge cognitive-crossword catalog icons with Comfy Cloud.")
    parser.add_argument("--force", action="store_true", help="Generate new masters even when source masters already exist.")
    arguments = parser.parse_args()
    api_key = ""
    manifests = {}
    for game_id, game in GAMES.items():
        master_path = SOURCE_ROOT / f"Tile_{game_id}.png"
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
    (SOURCE_ROOT / "generation_manifest.json").write_text(json.dumps(manifests, indent=2) + "\n")
    print(f"Wrote catalog icons for {len(GAMES)} cognitive crossword variants")


if __name__ == "__main__":
    main()