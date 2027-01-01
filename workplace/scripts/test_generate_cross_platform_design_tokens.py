from __future__ import annotations

import copy
import hashlib

import pytest
import yaml

from generate_cross_platform_design_tokens import (
    CONTRACT_PATH,
    expected_outputs,
    validate_contract,
)


def load_contract() -> dict:
    return yaml.safe_load(CONTRACT_PATH.read_text())


def test_generated_outputs_are_deterministic() -> None:
    source = CONTRACT_PATH.read_bytes()
    contract = yaml.safe_load(source)
    source_hash = hashlib.sha256(source).hexdigest()

    first = expected_outputs(contract, source_hash)
    second = expected_outputs(contract, source_hash)

    assert first == second


def test_malformed_color_is_rejected() -> None:
    contract = copy.deepcopy(load_contract())
    contract["color_tokens"]["text_primary"]["light"] = "#FFF"

    with pytest.raises(ValueError, match="six-digit RGB"):
        validate_contract(contract)


def test_insufficient_contrast_is_rejected() -> None:
    contract = copy.deepcopy(load_contract())
    contract["color_tokens"]["text_primary"]["light"] = contract["color_tokens"]["surface_primary"]["light"]

    with pytest.raises(ValueError, match="below 4.5:1"):
        validate_contract(contract)


def test_high_contrast_palette_meets_seven_to_one_target() -> None:
    contract = load_contract()

    validate_contract(contract)
    assert contract["accessibility_invariants"]["increased_contrast_text_target"] == 7.0