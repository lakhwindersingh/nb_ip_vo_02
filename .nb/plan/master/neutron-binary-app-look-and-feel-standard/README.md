# Neutron Binary Accessible Cross-Platform Visual & Asset Standard (`master_neutron_binary_look_and_feel_standard`)

> **Layer**: `master` (Layer 0 Root)  
> **Reference Implementation**: Udokus (`workplace/modules/ios_puzzle_platform/`)

## Overview
Shared semantic tokens and accessible responsive-component rules for supported SwiftUI and Compose consumers. Preserve app-specific palettes and game identity; interactive shared controls target at least `48pt`/`48dp`, generated art preserves aspect ratio, and newly generated assets require provenance. No blanket accessibility certification or screenshot-pixel parity is claimed.

## Files
- [`MANIFEST.yaml`](./MANIFEST.yaml)
- [`concise.md`](./concise.md)
- [`detailed.md`](./detailed.md)

## Implemented Token Source
- [Shared semantic token contract](../../../context/contracts/cross_platform_design_tokens_contract.yaml)
- [Generator](../../../../workplace/scripts/generate_cross_platform_design_tokens.py)
- [Dokus-specific palette overlay](../../../../workplace/config/puzzle_design_tokens.yaml)
