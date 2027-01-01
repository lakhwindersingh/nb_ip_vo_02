# Capability-Accurate Privacy & Product Notices

## Overview
This master plan governs accurate in-app privacy and product notices based on each app's reviewed implementation and tests. It does not provide legal advice, certify compliance, or generate App Store/Google Play privacy-label answers.

The contract separates local storage from peer sharing, purchases, external links, and user-imported content. It rejects absolute privacy, child-safety, accessibility, public-domain, fairness, and solvability claims unless an app-specific review supports them.

## Document Hierarchy
- [MANIFEST.yaml](./MANIFEST.yaml) — Capability inventory and plan metadata.
- [concise.md](./concise.md) — Current normative scope and product-notice requirements.
- [detailed.md](./detailed.md) — Current evidence boundaries; only the capability-accurate v1.1 scope is normative.
- [digital_compliance_and_legal_notices_contract.yaml](../../../context/contracts/digital_compliance_and_legal_notices_contract.yaml) — Verified capability descriptions and notice invariants.

## Target Platforms
- **iOS & iPadOS**: App-specific SwiftUI notices with local and platform-service disclosures.
- **Android**: Capability-accurate Compose notices where an Android app is implemented.
- **App Store & Google Play**: Privacy labels, Data Safety declarations, age ratings, and terms remain manual account/legal-review tasks.
