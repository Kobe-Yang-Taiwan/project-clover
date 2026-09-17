# Project Clover — Current Project State

Last verified: 2026-09-17

Source branch: `agent/flutter-prototype-v0`

Source commit: `a59a9a82a82dd960001c5c414c2ab959931be6a6`

This file contains only the currently effective state. Replace obsolete facts;
do not append a chronological diary. History belongs in `ISSUE_LOG.md`, rejected
paths in `REJECTED_SOLUTIONS.md`, and the next-agent subset in `HANDOFF.md`.

## Project Goal

Help a user capture an owned benefit with very little effort, save the three
facts needed to use it, and receive a useful reminder before value is lost.

North Star: **Benefit Captured / Money Saved**.

Current MVP flow:

`Screenshot / Photo → Critical-Field Draft → Confirm / Correct → Local Save → Reminder`

Full automatic Product Reconstruction is not an MVP acceptance requirement.

## Current Version

- Version: `0.17.0+20` — Simplified Playable MVP / Build 20.
- Gate: **ENGINEERING READY — FOUNDER TEST PENDING**.
- Development branch: `agent/flutter-prototype-v0`.
- Draft PR: `#1`; open, Draft, not merged.
- `main`: not modified by Build 20 and not authorized for merge.

## Completed Features

- Android-first local offer management: add, edit, complete, restore, delete,
  search, filter, sort, backup and restore.
- Local persistence through the existing `OfferStore` / SharedPreferences path.
- Existing local notification scheduling and notification-to-offer navigation.
- Screenshot/photo selection through the existing image picker.
- Local Chinese ML Kit OCR for the current image path; no cloud call by default.
- Critical Draft limited to Benefit Name, Expiration Date, and Value/Discount.
- High/Medium/Low confidence display, evidence-backed candidates, date picker,
  quick correction, and Save without a complete Product Object.
- Discount mapped to the existing `Offer.note`; storage/backup schema remains
  compatible.
- Same-day reminder support and Android pending-notification state inspection.
- Bounded local Founder-test records (latest 50), without storing source images
  or sending analytics to a service.
- Legacy reconstruction engine, local native-text PDF path, structured evidence,
  cloud-provider boundary, and explicit cloud-consent rules remain preserved.

## In-progress Features

No additional product feature is authorized as in progress. The active work is
product validation:

- Founder test of approximately 10 real screenshots/photos.
- Verification of initial Name/Expiration/Value accuracy, completion rate,
  human actions, time, free-form typing, persistence after restart, and actual
  notification delivery/tap behavior.
- Evidence-based decision on whether the next change is extraction or confirmation UX.

## Known Limitations

- Build 20 real-coupon accuracy and low-friction metrics are not measured yet.
- Dates without a year remain unknown and require correction; values with unclear
  or long conditions may require correction rather than unsafe inference.
- A multi-benefit image can require the user to select the intended benefit;
  Build 20 does not claim automatic ownership reconstruction across products.
- Dense PDF tap-to-select is deferred. The old PDF experiment remains available,
  but users should screenshot the wanted benefit for the current MVP.
- Historical PX Mart failure remains open: 12 products, 7 proposed regions,
  0 direct imports, 4 review records and 9 excluded records.
- Historical native-text PDF failure remains open: 0 direct imports,
  111 review records and 229 excluded records.
- Android pending-notification evidence proves scheduling state, not delivery;
  device permission, OEM battery policy and timing still require Founder testing.
- No iOS, login, cloud sync, marketplace, recommendations, monetization or Value
  Recovered Dashboard is part of this build.

## Current Architecture

- UI: Flutter / Android-first.
- Capture: existing file picker for screenshots/photos; legacy PDF picker retained.
- Current image path: local ML Kit OCR → `CriticalDraft` → three-field review.
- Persistence: `OfferStore` → `OfferStorage` → SharedPreferences; local-first.
- Mapping: Name → `Offer.name`; Expiration → `Offer.expiresAt`; Value → `Offer.note`.
- Reminder: `OfferReminderScheduler` → Android local notifications; optional
  `OfferReminderInspector` checks the pending request.
- Legacy import path: source router → OCR/native PDF extraction → structured
  representation → reconstruction/classification; preserved but not an MVP gate.
- Cloud vision: provider-neutral proxy boundary; never silently used; explicit
  consent remains mandatory. It is not used by the new local image flow.
- Validation: Flutter unit/widget/integration tests plus GitHub Actions Android build.

## Next Recommended Step

Run the documented Build 20 Founder test on a real Android phone with approximately
10 real benefits. Record failures as attempts. Do not tune the old reconstruction
engine before this evidence identifies whether the dominant problem is critical-
field extraction or confirmation UX. Permit at most one targeted improvement
cycle before reconsidering the product/architecture decision.

## Last Known Good State

Engineering LKG (not Product LKG):

- Commit: `a59a9a82a82dd960001c5c414c2ab959931be6a6`.
- GitHub Actions: Run `34087018637` / #115 — success.
- Static analysis: `No issues found`.
- Flutter tests: 140 passed.
- Android debug APK: built and uploaded as artifact `10005699089`; GitHub's
  artifact-archive digest is SHA-256
  `5c820b5fe9808dea550b821329c050dfeb0b134e2952ec42402368ba1dac462c`.
- Android device evidence: artifact `10005760743`, synthetic raster processed
  by local ML Kit; saved Offer reloaded; pending notification verified; integration
  test passed. This is engineering evidence, not real-coupon accuracy evidence.
- Founder acceptance: **PENDING**. Do not call this Released or Product PASS.

Rollback/reference rule: if later work breaks an unrelated flow, compare against
this commit and its Run #115 evidence before broad refactoring.
