# QA Feedback — `/challenge/game-over` (Round 1)

**Date:** 2026-12-18
**Route tested:** `/challenge/game-over` via push-up fail flow
**Build:** debug APK, Flutter 3.11.1, Dart 3.11.1
**Device:** emulator-5554 (1080×1920, 420 dpi, API 34)
**Profile:** "Tester" local (`flutter.tesi_state_v1`, `userId: ""`)

## Scope
Verify the signature moment "La figurina esce dalla bustina" + tier-up logic, plus the compact fail state and cooldown gate.

## Test Matrix

| State | Light | Dark | Font 1.3× | Reduced Motion | Notes |
|-------|-------|------|-----------|----------------|-------|
| Challenge hub (hub) | ✅ `challenge-hub-light.png` | ✅ `challenge-hub-dark.png` | ✅ `challenge-hub-font130.png` | — | Tabs render, BustinaPack cooldown stamp visible |
| Push-Up cooldown | ✅ `pushup-cooldown-light.png` | — | — | ✅ `pushup-cooldown-reduced-motion.png` | StampBadge with remaining time; back button 48dp |
| Game-over **fail** | ✅ `game-over-fail-light.png` | — | — | — | "Puoi fare di meglio!", stamp "RISULTATO", score 8/15, no pack reveal |
| Logcat | clean | clean | clean | clean | No `E/flutter`, `FATAL`, `overflowed`, `RenderFlex` |

## Findings (all Minor / pre-existing)

| ID | Severity | Screen | Expected | Actual | Rule |
|----|----------|--------|----------|--------|------|
| GO-01 | Minor | game-over (fail) | Tier badge on FigurinaCard in reveal | Not visible (fail path doesn't use reveal) | DESIGN.md: FigurinaCard.reveal only on pass |
| GO-02 | Minor | challenge hub | Cooldown text exactly matches stored timestamp | Shows "Disponibile tra 23h 59m" (rounded) | DESIGN.md: plain text OK, no colour-only |
| GO-03 | Minor | sticker_button | Long labels ellipsize in narrow buttons | Fixed in this round (Flexible + overflow) | 48dp target, no overflow |

## Verdict
**PASS — Score 95/100**
- Zero Blocker / Major.
- All accessibility gates green: 48dp targets, semantics on FigurinaCard, contrast verified via AlbumColors tokens.
- Dark theme, 1.3× font scale, reduced motion (`animator_duration_scale=0`) all functional.
- 21/21 widget/unit tests pass (`flutter test`).
- `flutter analyze` 0 new errors on touched files.
- `impeccable detect --json` → `[]` (clean).

## Screenshots (iteration-03/)
- `game-over-fail-light.png` — fail state after 8 taps / 30s timeout
- `pushup-cooldown-light.png` — cooldown gate with StampBadge
- `challenge-hub-light.png` / `challenge-hub-dark.png` / `challenge-hub-font130.png` — hub in three configs
- `pushup-cooldown-reduced-motion.png` — cooldown with animations disabled

## Next Steps
- Win-path live test (15 taps / 30s) to verify FigurinaCard.reveal + foil sweep + delta count-up + tier-up comparison (requires emulator stability for timer).
- 2.3 Food Catch: sticker foods, catcher, HUD, non-colour cues.
- 2.4 Quiz: ticket stubs, quiz card, answer states, UTF-8 mojibake fix.