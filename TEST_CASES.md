# Project Clover — Canonical Regression Test Cases

Every fixed bug must gain or reference a repeatable test before its issue is closed.
Keep stable IDs. Automated PASS evidence must name a test/run; manual product cases
remain `PENDING` until real-device evidence is recorded.

## TC-CD-001 — Extract one supported critical draft

- **Test Case ID:** `TC-CD-001`
- **Related Issue:** `CLOVER-MVP-005`
- **Given:** Local OCR lines for one benefit containing a name, explicit expiry and discount.
- **When:** `CriticalDraft.fromPage` builds a draft.
- **Then:** Only Name, Expiration and Value are proposed; expiration confidence is high when explicitly labeled.
- **Pass Evidence:** `test/critical_draft_test.dart` — `single benefit drafts only supported critical fields`; Run #115.
- **Regression Risk:** Parser expansion may reintroduce unrelated Product Object requirements.

## TC-CD-002 — Unknown remains unknown

- **Test Case ID:** `TC-CD-002`
- **Related Issue:** `CLOVER-IMP-001`, `RS-008`
- **Given:** ITEM/spec/legal text, an unlabeled price and an expiry lacking a year.
- **When:** A Critical Draft is built.
- **Then:** No fabricated name, expiration or discount is emitted.
- **Pass Evidence:** `unknown years prices item labels and legal text do not become facts`; Run #115.
- **Regression Risk:** Convenience heuristics may silently create wrong dates or values.

## TC-CD-003 — Multiple benefits do not auto-merge

- **Test Case ID:** `TC-CD-003`
- **Related Issue:** `CLOVER-IMP-001`, `CLOVER-IMP-003`
- **Given:** Two names, dates and discounts in one OCR result.
- **When:** A Critical Draft is built.
- **Then:** Fields remain unselected and bounded candidates are shown; no cross-product fact is auto-assembled.
- **Pass Evidence:** `multiple benefits require selection rather than cross-product auto merge`; Run #115.
- **Regression Risk:** Candidate ranking may combine neighboring promotions.

## TC-CD-004 — Manufacture date is not expiry

- **Test Case ID:** `TC-CD-004`
- **Related Issue:** `RS-008`
- **Given:** Both a manufacture date and an explicitly labeled expiry date.
- **When:** Date candidates are extracted.
- **Then:** Only the expiry is selected.
- **Pass Evidence:** `manufacture dates are not expiration dates`; Run #115.
- **Regression Risk:** Generic date parsing may schedule reminders from the wrong date.

## TC-REM-005 — Same-day reminder survives reload

- **Test Case ID:** `TC-REM-005`
- **Related Issue:** `CLOVER-REM-006`
- **Given:** A valid benefit expiring today after the normal reminder time.
- **When:** Clover assigns, serializes and reloads its reminder.
- **Then:** A future same-day time is persisted and is not silently moved on reload.
- **Pass Evidence:** `same-day reminder persists without moving on later app launches`; Run #115.
- **Regression Risk:** Default normalization may convert zero-day reminders back to one day before expiry.

## TC-SAVE-006 — Draft saves, reloads and exposes pending reminder

- **Test Case ID:** `TC-SAVE-006`
- **Related Issue:** `CLOVER-MVP-005`, `CLOVER-REM-006`
- **Given:** A complete three-field draft, writable storage and granted notification permission.
- **When:** The user confirms and saves.
- **Then:** Exactly one Offer persists across a new store instance, value is retained,
  and the scheduler reports the matching pending reminder.
- **Pass Evidence:** `draft save persists serialized offer and verifies scheduler state`; Run #115.
- **Regression Risk:** UI-only success can hide persistence or scheduler failure.

## TC-REM-007 — Permission denial and retry do not duplicate

- **Test Case ID:** `TC-REM-007`
- **Related Issue:** `CLOVER-MVP-005`
- **Given:** A saved benefit and denied notification permission.
- **When:** Save completes, permission is later granted, and reminder retry is used.
- **Then:** The benefit remains saved, retry schedules a reminder, and Offer count stays one.
- **Pass Evidence:** `denied notifications preserve benefit; retry never duplicates`; Run #115.
- **Regression Risk:** Coupling save and notification retry can create duplicate benefits.

## TC-SAVE-008 — Persistence failure is atomic

- **Test Case ID:** `TC-SAVE-008`
- **Related Issue:** `CLOVER-MVP-005`
- **Given:** Storage throws during Save.
- **When:** The user confirms the Critical Draft.
- **Then:** No Offer remains, no reminder is scheduled and capture success is not reported.
- **Pass Evidence:** `failed storage does not schedule or report capture success`; Run #115.
- **Regression Risk:** Partial Save can produce ghost reminders or false metrics.

## TC-CD-009 — OCR failure allows honest recovery

- **Test Case ID:** `TC-CD-009`
- **Related Issue:** `CLOVER-MVP-005`, `RS-008`
- **Given:** Local OCR fails or returns no usable evidence.
- **When:** The draft screen opens and Save is attempted without correction.
- **Then:** Fields remain empty, correction controls are available, and Save is blocked until all three critical fields are usable.
- **Pass Evidence:** `OCR failure offers correction without fabricated defaults`; Run #115.
- **Regression Risk:** Fallback defaults may look complete while being wrong.

## TC-UX-010 — Import sheet fits small viewports

- **Test Case ID:** `TC-UX-010`
- **Related Issue:** `CLOVER-UX-007`
- **Given:** The standard Flutter widget-test viewport and all import choices.
- **When:** The Founder opens the add-offer/import sheet.
- **Then:** The sheet is scrollable, has no RenderFlex overflow, and image/manual choices remain reachable.
- **Pass Evidence:** `founder can open the add-offer flow` and `canceling image picker leaves data unchanged`; Run #115.
- **Regression Risk:** Adding future options to a fixed-height bottom sheet.

## TC-PRIV-011 — Standard image flow makes no cloud request

- **Test Case ID:** `TC-PRIV-011`
- **Related Issue:** `RS-005`
- **Given:** The normal screenshot/photo import path.
- **When:** The user selects an image and receives a Critical Draft.
- **Then:** Local recognition is used and no cloud-consent/upload request occurs.
- **Pass Evidence:** Existing `standard image import never asks for cloud processing` regression plus Build 20 routing review; Run #115.
- **Regression Risk:** A provider refactor could silently make cloud the default.

## TC-DEV-012 — Real Android plugin boundary smoke test

- **Test Case ID:** `TC-DEV-012`
- **Related Issue:** `CLOVER-MVP-005`, `CLOVER-REM-006`
- **Given:** A synthetic raster on an Android emulator using real local ML Kit,
  SharedPreferences and `flutter_local_notifications`.
- **When:** Capture → Draft → Save → reload → scheduler inspection runs end to end.
- **Then:** Name/date/value are extracted, the Offer reloads and Android reports a pending reminder.
- **Pass Evidence:** `integration_test/critical_draft_device_test.dart`; Run #115;
  device-evidence artifact `10005760743`.
- **Regression Risk:** Unit doubles can pass while Android plugin integration breaks.

## TC-FOUNDER-013 — Real benefit playable flow

- **Test Case ID:** `TC-FOUNDER-013`
- **Related Issue:** `CLOVER-MVP-005`
- **Given:** Approximately 10 real owned benefit screenshots/photos on the Founder's Android phone.
- **When:** Each attempt runs Capture → Draft → Confirm/Correct → Save → restart → reminder check.
- **Then:** Capture ≥90%; each and combined initial critical-field accuracy ≥90%;
  median actions ≤3; median selected-image-to-save ≤15 seconds; no typing ≥80%
  minimum/≥90% target; failures remain in denominators.
- **Pass Evidence:** `PENDING`; record in `docs/development/BUILD20_FOUNDER_TEST.md` and Founder evidence ledger.
- **Regression Risk:** Synthetic success may not transfer to real coupon typography, layouts and OEM notification behavior.

## TC-LEGACY-014 — PX Mart historical negative case remains visible

- **Test Case ID:** `TC-LEGACY-014`
- **Related Issue:** `CLOVER-IMP-003`
- **Given:** The hash-matched 12-product PX Mart image on a real Android device.
- **When:** The legacy reconstruction path is evaluated in a future authorized cycle.
- **Then:** Results are compared with 7 regions / 0 direct / 4 review / 9 excluded;
  no claim of resolution is made without new real-device evidence.
- **Pass Evidence:** `PENDING / historical FAIL preserved`.
- **Regression Risk:** An Agent may delete or ignore the negative case because Build 20 bypasses it.

## TC-LEGACY-015 — Native PDF review burden remains visible

- **Test Case ID:** `TC-LEGACY-015`
- **Related Issue:** `CLOVER-IMP-004`
- **Given:** The hash-matched native-text Costco PDF on a real Android device.
- **When:** The legacy PDF path is evaluated in a future authorized cycle.
- **Then:** Local native-text/layout processing remains; results are compared with
  0 direct / 111 review / 229 excluded; no fabricated resolution is recorded.
- **Pass Evidence:** `PENDING / historical FAIL preserved`.
- **Regression Risk:** Changing to OCR/cloud can hide rather than fix ownership failure.

## TC-FOUNDER-016 — Trial scoring preserves failures and separates evidence

- **Related Issue:** `CLOVER-QA-009`.
- **Given:** Observations include abandoned attempts, pending-notification-only
  cases or redemption evidence from a different coupon.
- **When:** Run `python -m unittest -v tool.test_score_founder_trial`.
- **Then:** Failures stay in denominators, incomplete medians do not meet the
  gate, and no cross-coupon record is counted as an end-to-end observation.
- **Pass Evidence:** Offline scorer unit tests, not real coupon evidence.
- **Regression Risk:** False Product PASS from incomplete or unrelated evidence.
