# Project Clover — Issue Log

Use stable IDs. Append new issues; update an existing issue instead of duplicating
it. `ACCEPT` means the attempted change has sufficient evidence for the stated
gate only. Engineering acceptance never implies Founder Product acceptance.

## CLOVER-IMP-001 — V0.15 false-positive explosion

- **Issue ID:** `CLOVER-IMP-001`
- **Problem:** OCR fragments, legal copy, prices and UI text became product candidates;
  neighboring products could merge and unsupported prices could be inferred.
- **Evidence:** `docs/context/IMPORT_NEGATIVE_CASES.md` NC-001 and V0.15 records.
- **Attempted Fix:** V0.16 tightened semantic validation and reconstruction rules.
- **Files Changed:** Historical import parser/reconstruction files, primarily
  `lib/import/coupon_parser.dart` and later structured-reconstruction components.
- **Result:** False-positive protection improved in automated regression, but
  stricter filtering contributed to severe false negatives in real examples.
- **ACCEPT / REJECT:** `REJECT` as a universal strategy.
- **Reason:** Precision-only optimization destroys recall and does not deliver
  the low-effort product outcome.
- **Follow-up Action:** Keep negative fixtures; evaluate precision and recall
  together. Do not globally tighten or loosen thresholds.

## CLOVER-IMP-002 — V0.16 false-negative collapse

- **Issue ID:** `CLOVER-IMP-002`
- **Problem:** True products disappeared after stricter filtering; the FamilyMart
  reference showed about 8 visible products but only 1 usable candidate.
- **Evidence:** `docs/context/IMPORT_NEGATIVE_CASES.md` NC-002.
- **Attempted Fix:** Build 19 introduced local multi-signal region proposals,
  per-region OCR and one-tap recovery.
- **Files Changed:** `lib/import/local_image_region_proposal.dart`,
  `lib/import/local_import_service.dart`, `lib/import/document_understanding.dart`,
  `lib/import/import_screens.dart`, related tests.
- **Result:** 131 automated tests passed, but Build 19 Founder evidence still failed.
- **ACCEPT / REJECT:** `REJECT` as Product PASS.
- **Reason:** Synthetic layouts did not prove real Android promotional-image recall.
- **Follow-up Action:** Preserve regression cases; use Build 20 critical draft to
  test product usefulness before another reconstruction cycle.

## CLOVER-IMP-003 — Build 19 PX Mart image reconstruction failure

- **Issue ID:** `CLOVER-IMP-003`
- **Problem:** Ground truth 12 products produced 7 proposed regions, 0 direct
  imports, 4 review records and 9 excluded records; campaign/spec fragments were
  treated as identities and probable real-product text was excluded.
- **Evidence:** Founder Android test dated 2026-08-22 in
  `docs/context/FOUNDER_TEST_EVIDENCE.md`; source hash is recorded there.
- **Attempted Fix:** Build 19 local region proposal and one-tap recovery POC.
- **Files Changed:** `lib/import/local_image_region_proposal.dart`,
  `lib/import/local_import_service.dart`, `lib/import/coupon_parser.dart`,
  `lib/import/import_screens.dart` and image-region tests.
- **Result:** Founder Test failed; the first rule-level root cause remains unproven
  because the original device OCR line/coordinate trace is unavailable.
- **ACCEPT / REJECT:** `REJECT` for full reconstruction acceptance; `ACCEPT` only
  as preserved negative evidence.
- **Reason:** Green automated tests did not reproduce or resolve the real input.
- **Follow-up Action:** Do not block Build 20 on 12→7. Revisit only if Build 20
  Founder evidence proves multi-benefit reconstruction is actually required.

## CLOVER-IMP-004 — Native-text PDF review overload

- **Issue ID:** `CLOVER-IMP-004`
- **Problem:** Native PDF import produced 0 direct imports, 111 review records
  and 229 excluded records, including disclaimers and fragmented product evidence.
- **Evidence:** Founder Android evidence in
  `docs/context/FOUNDER_TEST_EVIDENCE.md` and NC-004/NC-005.
- **Attempted Fix:** Local PDFium native text plus coordinates, Product Cell
  grouping, structured representation, evidence ownership and deterministic validation.
- **Files Changed:** `lib/import/local_import_service.dart`,
  `lib/import/document_understanding.dart`, `lib/import/retailer_adapters.dart`,
  `lib/import/coupon_parser.dart`, `lib/import/import_screens.dart` and PDF tests.
- **Result:** Native extraction/local privacy worked; usable reconstruction did not.
- **ACCEPT / REJECT:** `ACCEPT` local native-text architecture; `REJECT` Product PASS.
- **Reason:** Extraction success is not Product Cell or ownership success.
- **Follow-up Action:** Dense PDF selection is deferred. For Build 20, screenshot
  the wanted benefit. Do not revert native PDFs to OCR-first or default cloud upload.

## CLOVER-MVP-005 — Full reconstruction blocked useful capture

- **Issue ID:** `CLOVER-MVP-005`
- **Problem:** A user could not save a simple owned benefit without passing the
  complete Product Object/reconstruction pipeline or reviewing parser debris.
- **Evidence:** The image and PDF failures above both had Direct Import = 0;
  Founder authorized `REDUCE IMPORT AMBITION` on 2026-09-07.
- **Attempted Fix:** Build 20 routes images through local OCR to a three-field
  `CriticalDraft`, then existing local Save and reminder services.
- **Files Changed:** `lib/import/critical_draft.dart`,
  `lib/import/critical_draft_screen.dart`, `lib/main.dart`,
  `lib/models/offer.dart`, `lib/offer_reminder_service.dart`, tests and docs.
- **Result:** Run #115 passed format, analyze, 140 tests, Android APK build and
  synthetic Android OCR/persistence/pending-reminder integration.
- **ACCEPT / REJECT:** `ACCEPT` for Engineering Gate; Product result is `PENDING`.
- **Reason:** The implementation meets the approved minimum architecture and
  preserves old paths, but no real-coupon Founder metrics exist yet.
- **Follow-up Action:** Execute `docs/development/BUILD20_FOUNDER_TEST.md`.

## CLOVER-REM-006 — Same-day benefits could miss the default reminder time

- **Issue ID:** `CLOVER-REM-006`
- **Problem:** The historical default of one day before expiry at 09:00 can be in
  the past when a benefit expiring today is captured.
- **Evidence:** Reminder scheduling requires a future timestamp; covered by
  `same-day reminder persists without moving on later app launches`.
- **Attempted Fix:** Add a zero-day reminder preset and persist a future same-day
  time selected during Build 20 capture.
- **Files Changed:** `lib/models/offer.dart`, `lib/main.dart`,
  `lib/import/critical_draft.dart`, `lib/import/critical_draft_screen.dart`.
- **Result:** Automated regression and Android pending-reminder integration passed.
- **ACCEPT / REJECT:** `ACCEPT` for scheduling state.
- **Reason:** The saved reminder time survives reload and appears in Android's
  pending state.
- **Follow-up Action:** Founder verifies actual same-day notification delivery on
  a real phone; pending state alone is not delivery evidence.

## CLOVER-UX-007 — Import sheet overflowed on a small viewport

- **Issue ID:** `CLOVER-UX-007`
- **Problem:** Adding the Founder-test-record entry caused a vertical overflow in
  the image/PDF selection bottom sheet during CI widget tests.
- **Evidence:** GitHub Actions Run #112: 135 tests passed, 5 failed; widget logs
  reported a 35-pixel bottom overflow.
- **Attempted Fix:** Replace the fixed `Column` with a shrink-wrapped `ListView`;
  update tests to scroll controls into view.
- **Files Changed:** `lib/import/import_screens.dart`,
  `test/critical_draft_test.dart`, `integration_test/critical_draft_device_test.dart`.
- **Result:** Run #115 passed all 140 Flutter tests.
- **ACCEPT / REJECT:** `ACCEPT`.
- **Reason:** The exact failing layout and interaction tests passed on the final head.
- **Follow-up Action:** Keep small-viewport widget coverage in the full suite.

## CLOVER-GOV-008 — Long-running Agent context became stale and contradictory

- **Issue ID:** `CLOVER-GOV-008`
- **Problem:** Long sessions accumulated superseded requirements, repeated old
  conclusions, stale local state and excessive handoff history, increasing the
  risk of reopening rejected paths or changing unrelated code.
- **Evidence:** Existing context files contain clearly marked superseded blocks;
  Build 20 work initially encountered a stale local checkout while the remote
  branch already contained newer context commits.
- **Attempted Fix:** Establish five canonical, purpose-separated governance files.
- **Files Changed:** `PROJECT_STATE.md`, `ISSUE_LOG.md`,
  `REJECTED_SOLUTIONS.md`, `TEST_CASES.md`, `HANDOFF.md` only.
- **Result:** Documents created; long-term behavior is not yet proven.
- **ACCEPT / REJECT:** `ACCEPT` as the current governance contract; effectiveness
  is `NEEDS CONFIRMATION` over future development cycles.
- **Reason:** The documents separate current state, history, rejection memory,
  executable regression intent and minimal handoff context.
- **Follow-up Action:** At every stage boundary, update the relevant canonical
  file and replace `HANDOFF.md`; never paste complete chat history into handoff.

## CLOVER-QA-009 — First redemption evidence must follow the same coupon

- **Problem:** The pilot requires real redemption, but the existing smoke test
  only checks scheduled state and separate screenshots do not prove the loop.
- **Evidence:** V7.2 slides 3–4 and 11; Build 20 Android CI Run #117.
- **Attempted Fix:** Add offline trial scoring and define the same-coupon
  real-device evidence chain. No app or cloud changes.
- **Files Changed:** `tool/score_founder_trial.py`, its unit test and QA docs.
- **Result:** Five scorer regression tests passed. Real-device evidence pending.
- **ACCEPT / REJECT:** Accept engineering tool; Product PASS remains pending.
- **Reason:** Synthetic input validates scoring only.
- **Follow-up Action:** Execute `TC-FOUNDER-013` and the first real redemption flow.
