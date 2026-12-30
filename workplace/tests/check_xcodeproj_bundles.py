#!/usr/bin/env python3
"""Verify all .xcodeproj bundles in workplace/modules/ have unique, consistent bundle IDs."""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
MODULES_DIR = ROOT / "workplace" / "modules"
BUNDLE_RE = re.compile(r"PRODUCT_BUNDLE_IDENTIFIER\s*=\s*([^;\s]+)\s*;")


def main() -> int:
    projects = sorted(MODULES_DIR.glob("*/*.xcodeproj"))
    if not projects:
        print("❌ No .xcodeproj directories found under workplace/modules/", file=sys.stderr)
        return 1

    seen_bundles: dict[str, Path] = {}
    errors: list[str] = []

    for proj in projects:
        pbxproj = proj / "project.pbxproj"
        if not pbxproj.is_file():
            errors.append(f"{proj}: missing project.pbxproj")
            continue

        matches = [m.strip('"') for m in BUNDLE_RE.findall(pbxproj.read_text(encoding="utf-8"))]
        unique_in_proj = sorted(set(matches))
        if not unique_in_proj:
            errors.append(f"{proj.name}: no PRODUCT_BUNDLE_IDENTIFIER found")
            continue
        if len(unique_in_proj) > 1:
            errors.append(f"{proj.name}: inconsistent bundle IDs across configurations: {unique_in_proj}")
            continue

        bundle_id = unique_in_proj[0]
        if bundle_id in seen_bundles:
            errors.append(
                f"Duplicate bundle ID '{bundle_id}' in {proj.name} and {seen_bundles[bundle_id].name}"
            )
        else:
            seen_bundles[bundle_id] = proj
            print(f"  ✅ {proj.parent.name}/{proj.name}: {bundle_id}")

        plan = proj.parent / "TestPlan.xctestplan"
        if plan.is_file():
            try:
                json.loads(plan.read_text(encoding="utf-8"))
            except json.JSONDecodeError as exc:
                errors.append(f"{plan}: invalid JSON ({exc})")

    if errors:
        for err in errors:
            print(f"❌ {err}", file=sys.stderr)
        return 1

    print(f"✅ Verified {len(projects)} .xcodeproj bundles with {len(seen_bundles)} unique bundle IDs.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
