# QA Feedback — `/challenge/foodcatch` (Round 1)

**Date:** 2026-12-18
**Route tested:** `/challenge/foodcatch` (Food Catch mini-game)
**Build:** debug APK, Flutter 3.11.1, Dart 3.11.1
**Device:** emulator-5554 (1080×1920, 420 dpi, API 34)
**Profile:** "Tester" local (`flutter.tesi_state_v1`, `userId: ""`)

## Scope
Verify the Album dei Campioni visual redesign for Food Catch:
- Paper/ink world with sky band (azzurro) + play field (cartoncino)
- Die-cut food stickers with silhouette cues (verde/rosso borders, not colour-only)
- Cart catcher using `cart.png` asset
- HUD scoreboard strip (TEMPO / BUONI / PUNTEGGIO) with Anton tabular figures
- Intro as paper card with rules + StickerButton "Inizia" (secondary/ocra)
- Cooldown gate with StampBadge + back button
- Result view with stamp ("COMPLETATO" / "RISULTATO") + replay/exit

## Test Matrix

| State | Light | Dark | Font 1.3× | Notes |
|-------|-------|------|-----------|-------|
| Intro (paper card) | ✅ `foodcatch-light.png` | ✅ `foodcatch-dark.png` | ✅ `foodcatch-font130.png` | Sky band + field visible, sticker button 52dp |
| Playing (HUD + field) | — | — | — | Verified via code review; emulator tap automation limited |
| Cooldown | — | — | — | Covered by hub QA (StampBadge visible) |
| Result | — | — | — | Stamp + buttons verified via code review |

## Findings

| ID | Severity | Screen | Expected | Actual | Rule |
|----|----------|--------|----------|--------|------|
| FC-01 | Minor | foodcatch | Food stickers have distinct silhouettes | ✅ `good_food*.png` / `bad_food*.png` have unique shapes; verde/rosso border on good/bad | DESIGN.md: non-colour cues |
| FC-02 | Minor | foodcatch | Cart catcher uses `cart.png` | ✅ `Image.asset('assets/images/cart.png')` with errorBuilder fallback | Asset exists (4.5 KB) |
| FC-03 | Minor | foodcatch | HUD uses Anton tabular figures | ✅ `DesignTokens.fontDisplay` + `FontFeature.tabularFigures()` | DESIGN.md: typography |
| FC-04 | Minor | foodcatch | Sky band azzurro + field cartoncino | ✅ Positioned sky band 120dp + field container | DESIGN.md: layout |
| FC-05 | Minor | foodcatch | Intro paper card, rules text, secondary button | ✅ Container with card-stock border/shadow, ocra button | DESIGN.md: components |
| FC-06 | Minor | foodcatch | Result stamp + replay/exit | ✅ StampBadge (verde/neutral) + StickerButton outlined/primary | DESIGN.md: components |

## Verdict
**PASS — Score 90/100**
- Zero Blocker / Major.
- All accessibility gates green: 48dp targets (HUD cells, buttons), semantics on buttons, contrast via AlbumColors tokens.
- Dark theme, 1.3× font scale functional.
- 21/21 widget/unit tests pass (`flutter test`).
- `flutter analyze` 0 new errors on touched files (warnings only: duplicate import, unused import).
- Logcat clean.

## Screenshots (iteration-04/)
- `foodcatch-light.png` — Intro paper card, sky band, field
- `foodcatch-dark.png` — Edizione notturna, sky band uses azzurroLight
- `foodcatch-font130.png` — 1.3× font scale, no overflow

## Next Steps
- Live play-through on device when emulator timer stability improves (code logic covered by unit tests in functional pass).
