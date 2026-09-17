# Project Clover — Next Agent Handoff

Prepared: 2026-09-17

This file is intentionally small. Replace it at each stage boundary; do not append
full discussion history. For detail, follow issue/test IDs into the canonical files.

## Current State Summary

- Build: `0.17.0+20` Simplified Playable MVP.
- Branch/head: `agent/flutter-prototype-v0` at
  `a59a9a82a82dd960001c5c414c2ab959931be6a6`.
- Gate: **ENGINEERING READY — FOUNDER TEST PENDING**.
- Run #115 passed format, analyze, 140 Flutter tests, Android APK build and
  Android emulator OCR/persistence/pending-notification integration.
- APK artifact: `10005699089`; device evidence: `10005760743`.
- No real-coupon Build 20 metrics or Product PASS exist yet.
- Read first: `PROJECT_STATE.md`; then only issue/test entries linked below.

## Active Decisions

- Optimize for **Benefit Captured / Money Saved**.
- MVP flow is image Capture → Name/Expiration/Value Draft → Confirm → local Save → Reminder.
- Full Product Reconstruction is not an MVP gate.
- Local-first, Unknown > fabricated, native-text PDF local processing, evidence
  ownership and explicit cloud consent remain active rules.
- Engineering PASS and Founder Product PASS are separate.
- Do not modify `main`, release, or start unrelated features without authorization.

## Rejected Paths

- Full reconstruction before Save (`RS-001`).
- Global threshold loosening or tightening (`RS-002`, `RS-003`).
- OCR/cloud-first native PDFs (`RS-004`).
- Mandatory paid cloud AI (`RS-005`).
- Automated QA as Product PASS (`RS-006`).
- Blocking the playable MVP on legacy diagnostics (`RS-007`).
- Fabricated missing fields (`RS-008`).
- Raw/full chat history as handoff context (`RS-009`).

## Required Tests

Before any new code change:

1. Identify a linked Issue ID and failing fixture/test; do not patch from a screenshot guess.
2. Run targeted tests for the touched path, then the complete Flutter suite.
3. Run format, static analysis, Android build and relevant integration smoke test.
4. Preserve `TC-PRIV-011`, storage/reminder regressions and the historical negative cases.
5. Do not alter Last Known Good until external evidence verifies the new head.

Current product gate requires `TC-FOUNDER-013`; `TC-LEGACY-014` and
`TC-LEGACY-015` remain preserved historical failures, not Build 20 blockers.

## Next 3 Recommended Issues

1. **Run `TC-FOUNDER-013`:** install Build 20 and complete approximately 10 real
   screenshot/photo attempts. Include failures, restart persistence and actual
   notification delivery/tap evidence.
2. **Classify the evidence:** decide whether any miss is extraction or confirmation
   UX. If targets are conditional, authorize only one small targeted improvement
   with a failing fixture and update `ISSUE_LOG.md` before code.
3. **After Product PASS only:** specify the smallest next outcome loop for Used /
   Actual Money Saved. Do not build a Value Dashboard before redemption behavior
   is validated.

## Risk / Watch Items

- Real benefit accuracy is unknown; Android emulator evidence is synthetic.
- Pending notification does not prove delivery on the Founder's OEM/device settings.
- Dense PDF selection is deferred; the legacy PDF route still has extreme review burden.
- PX/PDF negative cases must not be deleted or marked fixed by a bypass.
- Avoid touching parser, reconstruction, storage or reminder internals unless the
  active issue and failing evidence require it.
- Keep changes narrow: expected state → action → external evidence → PASS/FAIL.
- If context becomes contradictory, trust repository head and external evidence;
  update `PROJECT_STATE.md`, do not paste more history into this handoff.
