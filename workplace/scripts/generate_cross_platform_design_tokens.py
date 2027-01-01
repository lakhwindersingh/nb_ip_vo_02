#!/usr/bin/env python3
"""Generate and validate the cross-platform SwiftUI and Compose token files."""

from __future__ import annotations

import argparse
import hashlib
import re
import sys
from pathlib import Path
from typing import Any

import yaml


ROOT = Path(__file__).resolve().parents[2]
CONTRACT_PATH = ROOT / ".nb/context/contracts/cross_platform_design_tokens_contract.yaml"
PALETTE_NAMES = ("color_tokens", "high_contrast_color_tokens")
SURFACE_NAMES = ("surface_primary", "surface_elevated")
SPECIAL_CONTRAST_PAIRS = (("on_accent_brand", "accent_brand"),)


def parse_hex(value: Any) -> tuple[int, int, int]:
    if not isinstance(value, str) or re.fullmatch(r"#[0-9A-Fa-f]{6}", value) is None:
        raise ValueError(f"Expected a six-digit RGB color, got {value!r}")
    return tuple(int(value[index : index + 2], 16) for index in (1, 3, 5))


def relative_luminance(rgb: tuple[int, int, int]) -> float:
    channels = [component / 255 for component in rgb]
    linear = [component / 12.92 if component <= 0.04045 else ((component + 0.055) / 1.055) ** 2.4 for component in channels]
    return 0.2126 * linear[0] + 0.7152 * linear[1] + 0.0722 * linear[2]


def contrast_ratio(first: str, second: str) -> float:
    values = sorted((relative_luminance(parse_hex(first)), relative_luminance(parse_hex(second))), reverse=True)
    return (values[0] + 0.05) / (values[1] + 0.05)


def validate_contract(contract: dict[str, Any]) -> None:
    accessibility = contract["accessibility_invariants"]
    standard_minimum = float(accessibility["normal_text_contrast_target"])
    increased_minimum = float(accessibility["increased_contrast_text_target"])
    if int(accessibility["min_tap_target_pt_dp"]) < 48:
        raise ValueError("The cross-platform minimum interactive target must be at least 48 pt/dp")

    palettes = {name: contract[name] for name in PALETTE_NAMES}
    standard_keys = set(palettes["color_tokens"])
    increased_keys = set(palettes["high_contrast_color_tokens"])
    if standard_keys != increased_keys:
        raise ValueError("Standard and increased-contrast palettes must define the same semantic roles")

    for palette_name, palette in palettes.items():
        minimum = standard_minimum if palette_name == "color_tokens" else increased_minimum
        for appearance in ("light", "dark"):
            surfaces = [palette[name][appearance] for name in SURFACE_NAMES]
            for role, appearances in palette.items():
                if role in SURFACE_NAMES or role == "on_accent_brand":
                    continue
                for surface in surfaces:
                    ratio = contrast_ratio(appearances[appearance], surface)
                    if ratio + 1e-9 < minimum:
                        raise ValueError(
                            f"{palette_name}.{role}.{appearance} has contrast {ratio:.2f}:1 "
                            f"against {surface}, below {minimum:.1f}:1"
                        )

            for foreground, background in SPECIAL_CONTRAST_PAIRS:
                ratio = contrast_ratio(palette[foreground][appearance], palette[background][appearance])
                if ratio + 1e-9 < minimum:
                    raise ValueError(
                        f"{palette_name}.{foreground}.{appearance} has contrast {ratio:.2f}:1 "
                        f"against {background}, below {minimum:.1f}:1"
                    )


def camel_case(value: str) -> str:
    parts = value.split("_")
    return parts[0] + "".join(part.capitalize() for part in parts[1:])


def color_components(hex_color: str) -> tuple[float, float, float]:
    return tuple(component / 255 for component in parse_hex(hex_color))


def swift_color(hex_color: str) -> str:
    red, green, blue = color_components(hex_color)
    return f"Color(red: {red:.6f}, green: {green:.6f}, blue: {blue:.6f})"


def kotlin_color(hex_color: str) -> str:
    return f"Color(0xFF{hex_color[1:].upper()})"


def generated_header(contract: dict[str, Any], source_hash: str, line_prefix: str) -> str:
    return (
        f"{line_prefix} Generated from the canonical design-token contract; do not edit.\n"
        f"{line_prefix} Contract version: {contract['version']}\n"
        f"{line_prefix} Source SHA-256: {source_hash}\n"
    )


def make_swift(contract: dict[str, Any], source_hash: str) -> str:
    roles = tuple(contract["color_tokens"])
    lines = [generated_header(contract, source_hash, "//").rstrip(), "import SwiftUI", ""]
    lines.extend(["public struct CrossPlatformVoicePalette: Sendable {", *[f"    public let {camel_case(role)}: Color" for role in roles], "", "    public init("])
    for index, role in enumerate(roles):
        suffix = "," if index < len(roles) - 1 else ""
        lines.append(f"        {camel_case(role)}: Color{suffix}")
    lines.extend(["    ) {", *[f"        self.{camel_case(role)} = {camel_case(role)}" for role in roles], "    }", "}", ""])
    lines.extend(
        [
            "public enum CrossPlatformVoiceTokens {",
            f"    public static let minimumTapTarget: CGFloat = {int(contract['accessibility_invariants']['min_tap_target_pt_dp'])}",
            f"    public static let defaultTransitionDuration: Double = {int(contract['motion_and_feedback']['default_transition_max_ms']) / 1000:.3f}",
            f"    public static let reducedMotionTransitionDuration: Double = {int(contract['motion_and_feedback']['reduced_motion_transition_ms']) / 1000:.3f}",
            "",
        ]
    )
    for palette_key, appearance, property_name in (
        ("color_tokens", "light", "standardLight"),
        ("color_tokens", "dark", "standardDark"),
        ("high_contrast_color_tokens", "light", "increasedContrastLight"),
        ("high_contrast_color_tokens", "dark", "increasedContrastDark"),
    ):
        values = contract[palette_key]
        lines.append(f"    public static let {property_name} = CrossPlatformVoicePalette(")
        for index, role in enumerate(roles):
            ending = "," if index < len(roles) - 1 else ""
            lines.append(f"        {camel_case(role)}: {swift_color(values[role][appearance])}{ending}")
        lines.append("    )")
        lines.append("")
    lines.extend(
        [
            "    public static func palette(isDark: Bool, increasedContrast: Bool) -> CrossPlatformVoicePalette {",
            "        if increasedContrast {",
            "            return isDark ? increasedContrastDark : increasedContrastLight",
            "        }",
            "        return isDark ? standardDark : standardLight",
            "    }",
            "}",
            "",
        ]
    )
    return "\n".join(lines)


def make_kotlin(contract: dict[str, Any], source_hash: str) -> str:
    roles = tuple(contract["color_tokens"])
    lines = [
        generated_header(contract, source_hash, "//").rstrip(),
        "package com.neutronbinary.androidassistant.kit.design",
        "",
        "import androidx.compose.runtime.Immutable",
        "import androidx.compose.ui.graphics.Color",
        "import androidx.compose.ui.unit.dp",
        "",
        "@Immutable",
        "data class CrossPlatformVoicePalette(",
        *[f"    val {camel_case(role)}: Color," for role in roles],
        ")",
        "",
        "object CrossPlatformVoiceTokens {",
        f"    val minimumTouchTarget = {int(contract['accessibility_invariants']['min_tap_target_pt_dp'])}.dp",
        f"    const val defaultTransitionDurationMillis = {int(contract['motion_and_feedback']['default_transition_max_ms'])}",
        f"    const val reducedMotionTransitionDurationMillis = {int(contract['motion_and_feedback']['reduced_motion_transition_ms'])}",
        "",
    ]
    for palette_key, appearance, property_name in (
        ("color_tokens", "light", "standardLight"),
        ("color_tokens", "dark", "standardDark"),
        ("high_contrast_color_tokens", "light", "increasedContrastLight"),
        ("high_contrast_color_tokens", "dark", "increasedContrastDark"),
    ):
        values = contract[palette_key]
        lines.append(f"    val {property_name} = CrossPlatformVoicePalette(")
        for role in roles:
            lines.append(f"        {camel_case(role)} = {kotlin_color(values[role][appearance])},")
        lines.extend(["    )", ""])
    lines.extend(
        [
            "    fun palette(isDark: Boolean, increasedContrast: Boolean): CrossPlatformVoicePalette = when {",
            "        increasedContrast && isDark -> increasedContrastDark",
            "        increasedContrast -> increasedContrastLight",
            "        isDark -> standardDark",
            "        else -> standardLight",
            "    }",
            "}",
            "",
        ]
    )
    return "\n".join(lines)


def expected_outputs(contract: dict[str, Any], source_hash: str) -> dict[Path, str]:
    paths = contract["runtime_prerequisites"]["generated_outputs"]
    if len(paths) != 2:
        raise ValueError("The contract must define exactly one Swift and one Kotlin output")
    resolved = [ROOT / path for path in paths]
    if any(ROOT not in path.parents for path in resolved):
        raise ValueError("Generated output path escapes the repository root")
    swift_path = next((path for path in resolved if path.suffix == ".swift"), None)
    kotlin_path = next((path for path in resolved if path.suffix == ".kt"), None)
    if swift_path is None or kotlin_path is None:
        raise ValueError("The contract must specify one .swift and one .kt generated output")
    return {swift_path: make_swift(contract, source_hash), kotlin_path: make_kotlin(contract, source_hash)}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="fail if generated outputs are stale")
    args = parser.parse_args()

    source_bytes = CONTRACT_PATH.read_bytes()
    contract = yaml.safe_load(source_bytes)
    if not isinstance(contract, dict):
        raise ValueError("The design-token contract must be a YAML mapping")
    validate_contract(contract)
    outputs = expected_outputs(contract, hashlib.sha256(source_bytes).hexdigest())

    stale = [path for path, content in outputs.items() if not path.exists() or path.read_text() != content]
    if args.check:
        if stale:
            for path in stale:
                print(f"Stale or missing generated token file: {path.relative_to(ROOT)}", file=sys.stderr)
            return 1
        print(f"Validated {len(outputs)} generated token files and all contrast targets.")
        return 0

    for path, content in outputs.items():
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(content)
        print(f"Generated {path.relative_to(ROOT)}")
    print("Validated all standard and increased-contrast token pairs.")
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except (KeyError, OSError, TypeError, ValueError, yaml.YAMLError) as error:
        print(f"Token generation failed: {error}", file=sys.stderr)
        raise SystemExit(1)