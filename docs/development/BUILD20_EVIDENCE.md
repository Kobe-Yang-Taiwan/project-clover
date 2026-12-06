# Build 20 development evidence

Version: 0.17.0+20. Gate: **ENGINEERING READY — FOUNDER TEST PENDING**.

[Run #117](https://github.com/Kobe-Yang-Taiwan/project-clover/actions/runs/47524060755)
passed format, analyze, Flutter tests, Android APK build and the synthetic Android
integration check on `4785cff2814ca740166678f144b2d5112513d54a`. The
[APK ZIP](https://github.com/Kobe-Yang-Taiwan/project-clover/actions/runs/47524060755/artifacts/15934762573)
expires 2026-12-19. Extracted APK SHA-256:
`d4bc84f87a14cd135ef02a033c4339f551b8ccc9a12227a944c7f6e92fd65e42`.
Integration evidence establishes persistence and a pending notification;
it does not establish notification delivery or true redemption.

Changes: new critical draft extractor/screen and bounded local testing records;
main routes images to it; import sheet labels PDF legacy; Offer supports zero-day
reminder; Android scheduler exposes pending-state query; targeted tests;
version/workflow and product/context documentation.

Subsequent V7.2 milestone preparation adds only offline Founder-trial scoring
and evidence instructions. It does not change the app, workflow, or APK.

Known limitations: local OCR recognition and low-friction metrics unmeasured on
real coupons; dates without year need correction; multi-benefit images require
choosing the intended benefit, no ownership inference claimed. Original image
is previewed but not copied into Offer storage. Discount stored in existing note.
Dense PDF selection deferred; legacy PDF debug/review burden remains.
Notifications are inexact, require Android permission, and pending state is not
proof of delivered notification. Founder must verify delivery and reopening.

Founder test: PENDING. Historical image and PDF failures remain active in
docs/context/IMPORT_NEGATIVE_CASES.md and FOUNDER_TEST_EVIDENCE.md.
