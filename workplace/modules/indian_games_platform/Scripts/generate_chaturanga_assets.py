import argparse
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
ASSET_ROOT = Path(__file__).resolve().parents[1] / "App" / "Assets.xcassets"
MASTER_ROOT = Path(__file__).resolve().parent / "chaturanga_source_masters"
WORKFLOW_URL = "https://comfy.org/catalog-media/c2a72b72-75ed-404c-8f7c-79fe651883b9/6ddf506c-9429-4a2b-8384-84a9756b1239"
MODEL = "FLUX.2 Klein 4B"
KINDS = ("Ashva", "Gaja", "Mantri", "Padati", "Raja", "Ratha")
SEEDS = {kind: 260122701 + index for index, kind in enumerate(("Padati", "Raja", "Mantri", "Gaja", "Ashva", "Ratha"))}
MOTIFS = {
    "Ashva": "a noble horse-head emblem with a flowing mane",
    "Gaja": "a dignified elephant-head emblem with a curled trunk",
    "Mantri": "a royal lotus-and-diamond minister emblem",
    "Padati": "an ancient Indian infantry helmet above a small shield emblem",
    "Raja": "a bold royal crown emblem with a single central jewel",
    "Ratha": "a ceremonial two-wheeled chariot emblem with a clear axle and canopy",
}
NEGATIVE_PROMPT = "letters, text, words, numbers, watermark, extra objects, multiple coins, stacked coins, angled view, perspective, side view, oval, cropped coin, cast shadow, textured background, gradients, blurry details, cluttered engraving, green metal"
PALETTES = {
    ("Gold", "Light"): ("#432706", "#C98A25", "#FFF1C9"),
    ("Sapphire", "Light"): ("#102A4E", "#4F81C4", "#EAF3FF"),
    ("Gold", "Dark"): ("#63440A", "#DCA42D", "#FFF4C9"),
    ("Sapphire", "Dark"): ("#16395F", "#679AE0", "#F0F6FF"),
}


def load_workflow():
    response = requests.get(WORKFLOW_URL, timeout=45)
    response.raise_for_status()
    return response.json()


def build_prompt(kind):
    return (
        "Single premium Indian heritage tabletop-game coin token, perfectly top-down orthographic view, "
        "one centered circular medallion filling most of the square frame. Central raised bas-relief is "
        f"{MOTIFS[kind]}, bold iconic silhouette, readable engraved contours, detailed but restrained "
        "minting, concentric ridged rim, antique bronze with fine metallic relief, crisp edge, "
        "collectible-quality crafted coin. Isolated on a perfectly flat uniform vivid magenta background, "
        "no cast shadow, centered, straight overhead, no perspective, no tilt."
    )


def validate_cloud_url(base_url):
    parsed = urlsplit(base_url)
    if parsed.scheme != "https" or parsed.hostname != "cloud.comfy.org" or parsed.path not in ("", "/"):
        raise ValueError("COMFY_BASE_URL must point to https://cloud.comfy.org")
    return base_url.rstrip("/")


def submit_and_download(kind, base_url, api_key, template):
    workflow = deepcopy(template)
    workflow["76"]["inputs"]["value"] = build_prompt(kind)
    workflow["75:67"]["inputs"]["text"] = NEGATIVE_PROMPT
    workflow["75:73"]["inputs"]["noise_seed"] = SEEDS[kind]
    workflow["9"]["inputs"]["filename_prefix"] = f"chaturanga_{kind.lower()}_coin"
    headers = {
        "Authorization": f"Bearer {api_key}",
        "Content-Type": "application/json",
        "Idempotency-Key": str(uuid.uuid4()),
    }
    try:
        response = requests.post(f"{base_url}/api/v2/jobs", headers=headers, json={"workflow": workflow}, timeout=90)
    except requests.RequestException as error:
        raise RuntimeError(f"Submission outcome for {kind} is unknown; inspect Cloud job history and do not resubmit automatically ({type(error).__name__})") from None
    if response.status_code not in (200, 201, 202):
        try:
            code = response.json().get("error", {}).get("code", "unknown")
        except (ValueError, AttributeError):
            code = "unknown"
        raise RuntimeError(f"Comfy Cloud rejected {kind}: HTTP {response.status_code}, code={code}")
    body = response.json()
    job_id = body.get("id") or body.get("job", {}).get("id")
    if not job_id:
        raise RuntimeError(f"Cloud accepted {kind} but returned no job ID; inspect job history and do not resubmit")
    print(f"Comfy job accepted for {kind}: {job_id}")

    job = {}
    terminal = {"succeeded", "failed", "canceled", "expired"}
    for _ in range(120):
        time.sleep(5)
        status_response = requests.get(f"{base_url}/api/v2/jobs/{job_id}", headers={"Authorization": f"Bearer {api_key}"}, timeout=45)
        status_response.raise_for_status()
        job = status_response.json()
        if job.get("status") in terminal:
            break
    if job.get("status") != "succeeded":
        raise RuntimeError(f"Comfy job for {kind} ended with status {job.get('status', 'unknown')}; no automatic resubmission attempted")
    outputs = [output for output in job.get("outputs", []) if output.get("content_type") == "image/png"]
    if not outputs or not outputs[0].get("url"):
        raise RuntimeError(f"Comfy job for {kind} succeeded without a downloadable PNG link")

    output_url = urljoin(f"{base_url}/", outputs[0]["url"])
    parsed_output = urlsplit(output_url)
    if parsed_output.scheme != "https" or parsed_output.hostname != urlsplit(base_url).hostname:
        raise RuntimeError(f"Comfy returned an unexpected asset host for {kind}")
    asset_response = requests.get(output_url, headers={"Authorization": f"Bearer {api_key}"}, allow_redirects=False, timeout=45)
    if asset_response.status_code in (301, 302, 303, 307, 308):
        location = asset_response.headers.get("Location", "")
        if not location.startswith("https://"):
            raise RuntimeError(f"Comfy returned a non-HTTPS signed asset link for {kind}")
        asset_response = requests.get(location, timeout=120)
    asset_response.raise_for_status()
    try:
        image = Image.open(BytesIO(asset_response.content))
        image.load()
    except (OSError, ValueError) as error:
        raise RuntimeError(f"Comfy output for {kind} was not a readable image ({type(error).__name__})") from None
    return image.convert("RGB")


def normalize_coin(source):
    image = source.convert("RGB")
    width, height = image.size
    edge_samples = (
        image.getpixel((2, 2)),
        image.getpixel((width - 3, 2)),
        image.getpixel((2, height - 3)),
        image.getpixel((width - 3, height - 3)),
        image.getpixel((width // 2, 2)),
        image.getpixel((width // 2, height - 3)),
        image.getpixel((2, height // 2)),
        image.getpixel((width - 3, height // 2)),
    )
    background = tuple(round(median(sample[channel] for sample in edge_samples)) for channel in range(3))
    background_image = Image.new("RGB", image.size, background)
    difference = ImageChops.difference(image, background_image)
    red, green, blue = difference.split()
    distance = ImageChops.lighter(ImageChops.lighter(red, green), blue)
    alpha = distance.point(lambda value: max(0, min(255, (value - 45) * 255 // 60)))
    bounds = alpha.point(lambda value: 255 if value >= 64 else 0).getbbox()
    if bounds is None:
        raise ValueError("Generated coin could not be separated from its background")
    left, top, right, bottom = bounds
    center_x = (left + right) / 2
    center_y = (top + bottom) / 2
    crop_size = max(right - left, bottom - top) * 1.06
    crop_size = max(SIZE, round(crop_size))
    crop_left = round(center_x - crop_size / 2)
    crop_top = round(center_y - crop_size / 2)

    foreground = image.convert("RGBA")
    foreground.putalpha(alpha)
    cropped = foreground.crop((crop_left, crop_top, crop_left + crop_size, crop_top + crop_size))
    return cropped.resize((SIZE, SIZE), Image.Resampling.LANCZOS)


def master_digest(master):
    data = BytesIO()
    master.save(data, format="PNG", optimize=True)
    return hashlib.sha256(data.getvalue()).hexdigest()


def recolor(master, palette):
    shadow, midtone, highlight = palette
    result = ImageOps.colorize(
        ImageOps.grayscale(master),
        black=shadow,
        mid=midtone,
        white=highlight,
        midpoint=128,
    ).convert("RGBA")
    result.putalpha(master.getchannel("A"))
    return result


def save_variants(masters):
    asset_records = {}
    for kind, master in masters.items():
        master_path = MASTER_ROOT / f"{kind}.png"
        master.save(master_path, optimize=True)
        asset_records[kind] = {"seed": SEEDS[kind], "master_sha256": master_digest(master)}
        for side in ("Gold", "Sapphire"):
            image_set = ASSET_ROOT / f"InGame_Chaturanga_{kind}_{side}.imageset"
            manifest = json.loads((image_set / "Contents.json").read_text())
            appearance_entries = {item.get("appearances", [{}])[0].get("value") for item in manifest["images"]}
            if appearance_entries != {"light", "dark"}:
                raise ValueError(f"Asset catalog must define light and dark variants: {image_set}")
            for appearance in ("Light", "Dark"):
                suffix = "" if appearance == "Light" else "_Dark"
                filename = f"InGame_Chaturanga_{kind}_{side}{suffix}.png"
                if filename not in {item["filename"] for item in manifest["images"]}:
                    raise ValueError(f"Asset catalog is missing {filename}")
                recolor(master, PALETTES[(side, appearance)]).save(image_set / filename, optimize=True)

    provenance = {
        "provider": "Comfy Cloud",
        "model": MODEL,
        "workflow": WORKFLOW_URL,
        "prompt_style": "Top-down antique bronze Chaturanga coin with a vivid magenta isolation background",
        "prompts": {kind: build_prompt(kind) for kind in KINDS},
        "negative_prompt": NEGATIVE_PROMPT,
        "pieces": asset_records,
    }
    (MASTER_ROOT / "generation_manifest.json").write_text(json.dumps(provenance, indent=2) + "\n")


def parse_reuse_arguments(values):
    reused = {}
    for value in values:
        kind, separator, path = value.partition("=")
        if not separator or kind not in KINDS or not path:
            raise ValueError("--reuse-master must be PIECE=PATH, using one of the six Chaturanga piece names")
        reused[kind] = Path(path)
    return reused


def main():
    parser = argparse.ArgumentParser(description="Generate Chaturanga coin artwork with Comfy Cloud and create matched appearance variants.")
    parser.add_argument("--reuse-master", action="append", default=[], metavar="PIECE=PATH", help="Reuse an existing Comfy-generated source image without spending another Cloud run.")
    parser.add_argument("--force", action="store_true", help="Regenerate pieces even when normalized source masters already exist.")
    arguments = parser.parse_args()
    reused = parse_reuse_arguments(arguments.reuse_master)
    base_url = validate_cloud_url(os.environ.get("COMFY_BASE_URL", "https://cloud.comfy.org"))
    api_key = os.environ.get("COMFY_API_KEY", "").strip()
    needs_cloud = any(
        kind not in reused and (arguments.force or not (MASTER_ROOT / f"{kind}.png").is_file())
        for kind in KINDS
    )
    if needs_cloud and not api_key:
        raise SystemExit("Set COMFY_API_KEY in the process environment; do not put credentials in the repository.")

    MASTER_ROOT.mkdir(parents=True, exist_ok=True)
    template = load_workflow() if needs_cloud else None
    masters = {}
    for kind in KINDS:
        stored_master = MASTER_ROOT / f"{kind}.png"
        if kind in reused:
            with Image.open(reused[kind]) as existing:
                master = normalize_coin(existing)
            print(f"Reused Comfy source image for {kind}")
        elif stored_master.is_file() and not arguments.force:
            with Image.open(stored_master) as existing:
                master = ImageOps.grayscale(existing).convert("RGBA")
                master.putalpha(existing.getchannel("A"))
            print(f"Reused normalized source master for {kind}")
        else:
            generated = submit_and_download(kind, base_url, api_key, template)
            master = normalize_coin(generated)
            print(f"Generated Comfy coin master for {kind}")
        master.save(stored_master, optimize=True)
        masters[kind] = master

    save_variants(masters)
    print(f"Wrote six source masters and 24 matched Chaturanga appearance assets under {ASSET_ROOT}")


if __name__ == "__main__":
    main()