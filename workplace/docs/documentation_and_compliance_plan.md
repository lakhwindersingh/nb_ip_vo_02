# Dokus Documentation, Legal & Compliance Plan

## 1. Documentation Deliverables
- [privacy_policy.md](privacy_policy.md) — On-device privacy guarantees, `PrivacyRedactor` PII stripping, TCC permission matrix, and StoreKit 2 billing privacy.
- [disclaimers_and_terms.md](disclaimers_and_terms.md) — Third-party trademark/portal non-affiliation notices, OCR accuracy disclaimer, and Free/Pro tier terms.
- [game_rules_and_tutorials.md](game_rules_and_tutorials.md) — Rules, win conditions, and no-guessing deduction guides for all 18 games.
- [puzzle_platform_architecture.md](puzzle_platform_architecture.md) — Quad-Space module architecture and Layer 0 foundation links.

## 2. Store Review & Regulatory Readiness Checklist
- [x] **Subtle Publisher Attribution**: Branded prominently as **Dokus** with subtle `"by Neutron Binary"` copyright/footer attribution.
- [x] **In-App Legal Access**: Privacy Policy, Disclaimers, and Terms accessible directly from the **Rules & Coach** tab (`LegalAndPrivacyView`).
- [x] **App Store Connect / Play Console Alignment**:
  - Privacy Nutrition Label: `Data Not Collected` for core gameplay & on-device OCR.
  - Purpose Strings (`Info.plist`): Camera (`NSCameraUsageDescription`), Calendars (`NSCalendarsUsageDescription`), Siri (`NSSiriUsageDescription`) to be populated before App Store submission.
  - Subscription Disclosures: Clear pricing, renewal, and cancellation terms in `TierPaywallSheet` and `disclaimers_and_terms.md`.
- [x] **Accessibility Compliance**: WCAG AA (`>= 4.5:1`) default and WCAG AAA (`>= 7.0:1`) High-Contrast mode with `48pt` minimum tap targets.
