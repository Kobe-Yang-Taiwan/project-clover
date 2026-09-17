# Project Clover — Rejected Solutions

These are durable negative decisions. Do not retry a path unless its stated
condition has materially changed and new evidence is recorded in `ISSUE_LOG.md`.
A new Agent must read this file before proposing Import architecture changes.

## RS-001 — Full Product Reconstruction as an MVP Save gate

- **Rejected Solution:** Require every imported promotion to become a complete,
  trusted Product Object before it can be saved.
- **Context:** Build 19 image and native-PDF Founder tests produced zero direct imports.
- **Why Rejected:** It optimizes parser completeness rather than captured value,
  exposes internal fragments to users and blocks simple benefits.
- **Do Not Retry Condition:** Do not restore this as the MVP gate unless real
  Build 20 usage proves the three-field Benefit model cannot support activation.
- **Possible Alternative:** Critical Draft: Name, Expiration, Value → confirm → save.

## RS-002 — Globally lower detection/classification thresholds

- **Rejected Solution:** Improve recall by accepting more OCR blocks everywhere.
- **Context:** V0.15 promoted descriptions, legal text, prices and UI fragments.
- **Why Rejected:** It recreates false candidates, cross-product contamination
  and high review burden.
- **Do Not Retry Condition:** Never change a global threshold from one screenshot
  or without paired recall/precision evidence and a failing fixture.
- **Possible Alternative:** Evidence-specific candidate choices, tap selection,
  or a local rule backed by a real reproducible fixture.

## RS-003 — Globally tighten filters for precision

- **Rejected Solution:** Suppress uncertainty by rejecting weak candidates broadly.
- **Context:** V0.16 reduced false positives but lost real products; FamilyMart
  showed roughly 1 usable candidate for 8 visible products.
- **Why Rejected:** Precision-only optimization makes capture unusable.
- **Do Not Retry Condition:** Do not tighten filters without measuring true-item
  recall on the same representative real dataset.
- **Possible Alternative:** Preserve unknowns, show bounded field candidates and
  use low-friction correction rather than deleting uncertain evidence.

## RS-004 — OCR-first or cloud-first native-text PDF processing

- **Rejected Solution:** Rasterize every native PDF and process it through OCR or cloud vision.
- **Context:** PDF native text and coordinates already work locally; the failure
  is grouping/ownership/reconstruction, not simply OCR accuracy.
- **Why Rejected:** Loses high-quality layout evidence, increases privacy/cost
  risk and attacks the wrong layer.
- **Do Not Retry Condition:** Keep native-text local-first whenever a reliable text
  layer exists. Cloud use still requires explicit consent.
- **Possible Alternative:** Future tap-selected PDF region → local evidence → Critical Draft.

## RS-005 — Mandatory paid cloud AI in the free/core path

- **Rejected Solution:** Require a cloud multimodal request for every image/PDF import.
- **Context:** Clover is local-first and has no approved recurring inference revenue model.
- **Why Rejected:** Creates privacy friction, unbounded Founder cost and provider dependency.
- **Do Not Retry Condition:** Do not make cloud mandatory without an approved
  privacy model, sustainable economics and explicit Founder decision.
- **Possible Alternative:** Local OCR/core flow; dormant provider-neutral cloud
  boundary for separately approved benchmark or paid/fallback experiments.

## RS-006 — Engineering PASS equals Product PASS

- **Rejected Solution:** Treat passing tests, successful CI or an APK artifact as Founder acceptance.
- **Context:** Build 19 passed 131 tests and Android CI but failed real PX/PDF use.
- **Why Rejected:** Automated fixtures prove engineering behavior, not real-world
  benefit accuracy, interaction burden or reminder delivery.
- **Do Not Retry Condition:** Never mark Product PASS without representative
  Founder/human real-device evidence.
- **Possible Alternative:** Maintain separate Engineering, Product, Behavior,
  Outcome and Business gates.

## RS-007 — Diagnostic perfection before a playable MVP

- **Rejected Solution:** Block Build 20 until every 12→7 and 111/229 reconstruction
  root cause is traced and fixed.
- **Context:** The Founder explicitly reduced import ambition on 2026-09-07.
- **Why Rejected:** It delays the actual product question: whether three useful
  fields plus quick confirmation are enough.
- **Do Not Retry Condition:** Do not make legacy diagnostic completion a Build 20
  gate unless Build 20 directly depends on the broken stage.
- **Possible Alternative:** Preserve negative evidence; validate the simplified flow first.

## RS-008 — Fabricate missing dates, values or identities

- **Rejected Solution:** Guess a year, price, discount or name to make a draft complete.
- **Context:** OCR promotional material is ambiguous and neighboring products can contaminate fields.
- **Why Rejected:** A confident wrong reminder or value is worse than an explicit unknown.
- **Do Not Retry Condition:** No field may be inferred without evidence sufficient
  for that field; unknown must remain visible and correctable.
- **Possible Alternative:** Candidate selection, date picker, concise correction.

## RS-009 — Full conversation history as persistent Agent context

- **Rejected Solution:** Carry all chats, debug attempts and superseded plans into every new task.
- **Context:** Long-running Codex work showed stale assumptions, compaction loss,
  duplicated work and greater risk of reopening old paths.
- **Why Rejected:** More context is not better context; it mixes active decisions
  with historical noise and increases contradiction surface.
- **Do Not Retry Condition:** Do not use raw conversation history as the primary
  handoff or source of truth.
- **Possible Alternative:** Pull the minimum sufficient set: `PROJECT_STATE.md`,
  active issue entries, rejected paths, linked tests and the current `HANDOFF.md`.
