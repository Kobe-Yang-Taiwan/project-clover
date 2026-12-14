# Build 21 — Batch review for coupon-list screenshots

Founder feedback, 2026-12-14: a FamilyMart screen shows four coupons but Build 20
exposes one draft with header, thumbnail, and mixed coupon candidates. Keep
original screenshots private. `test/coupon_list_draft_test.dart` transcribes
the relevant evidence and approximates its coordinates, not actual ML Kit logs.

- Local OCR only. Detect a vertical list from repeated aligned exchange-coupon
  badges and claim labels; read fields in each card's main text column. Do not
  apply this path to arbitrary grids, flyers, or PDF.
- Prefill separate selectable rows, keep offer terms, and save selected rows
  atomically. Unrecognized layouts retain single-coupon review.
- Three cards are visibly claimable; their listed claim deadlines may schedule
  claim reminders. The already-claimed milk-tea card has no verified usage date
  in the list; users must supply that date or deselect it. This never claims or
  redeems a coupon. Internal single-draft metrics do not score batch attempts.
- Acceptance on Android: import the same screenshot while its dates are usable
  (or supply valid confirmed dates for replay), verify four rows and isolated
  names/terms, verify the second row does not use the claim deadline, confirm
  selected items in one action, reopen, and check each reminder and its wording.
- The separate PX Mart and native PDF failures remain open.
