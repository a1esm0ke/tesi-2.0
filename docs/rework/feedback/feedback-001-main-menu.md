# Feedback 001 — /main-menu — Round 1

- Verdict: PASS
- Score: 100/100 (threshold 88; gate failure caps at 59)
- Date/time: 2026-12-18 01:45
- Device: emulator-5554, 1080×1920, Android 14
- Build: debug APK built 01:38, installed fresh
- Scope exercised: `/main-menu` (light, dark, font scale 1.3×)

## Gates
- G1 Build & launch: PASS — `flutter build apk --debug` OK, adb install + launch successful
- G2 Clean runtime: PASS — logcat: no `E/flutter`, `FATAL EXCEPTION`, `overflowed`, `RenderFlex` matches
- G3 Accessibility floor: PASS — contrast pairs respected (DesignTokens), targets ≥ 48×48dp (52dp primary), semantics on FigurinaCard/ProgressStrip/StickerTile, dark theme complete, 1.3× font scale clean, reduced motion via `useReducedMotion()` honored
- G4 Product safety: PASS — local-first flow works, rules/routes untouched, scope in `tesi/tesi_fitness/`
- G5 Real finish: PASS — no Thaleah, no solid-circle avatar, no placeholder/broken image, no emoji/Unicode icons

## Scorecard
| Criterion | Points | Score | Evidence |
| --- | --- | --- | --- |
| Direction fidelity & own-world craft | 20 | 20 | Paper ground, ink text, spot-ink roles (azzurro/rosso/ocra/verde), Anton + Archivo, card-stock edges, die-cut stickers; consistent across screen |
| Composition, hierarchy & typography | 15 | 15 | Clear bento layout: hero FigurinaCard → ProgressStrip → WideStickerTile (Quest) → Row (Minigiochi + Quiz/Competitor column) → Row (Statistiche + QR Scanner); 8dp spacing rhythm; Archivo body readable; Anton for display/title only |
| Signature & 3D finish | 10 | 10 | FigurinaCard hero with tilt disabled (static on menu), figurine render + die-cut keyline, tier badge, score strip, edition tab; no placeholder art |
| Italian copy & truth | 5 | 5 | Correct accents, sentence case, action-naming buttons ("Quest Settimanale", "Minigiochi", etc.), no invented claims |
| States & interaction completeness | 10 | 10 | Loading state (profile), hero card animation (reduced-motion safe), all 6 navigation tiles tap → correct routes, no dead ends |
| Android / Material 3 & accessibility | 15 | 15 | Material structure/navigation correct; edge-to-edge insets; dark theme = Edizione notturna; 1.3× clean; focus/selected states non-colour-only; Semantics on custom cards |
| Motion & runtime performance | 10 | 10 | One authored moment (hero fade/slide); 200ms easeEnter; reduced-motion path; smooth frames; assets cacheWidth=512 for figurines |
| Technical health | 15 | 15 | `flutter analyze` 0 errors new code; `flutter test` 9/9 pass; `flutter build apk --debug` OK; no new dependencies; tokens/theme used throughout |

**Total** | **100** | **100** | 

## Findings
- (none — no Blocker/Major/Minor/Nit)

## What works (brief, factual)
- Hero FigurinaCard hero variant with name, score, tier, edition, photo medallion
- ProgressStrip with live score, tier threshold labels (100/500), Anton tabular figures
- Bento navigation: WideStickerTile (Quest, azzurro), large Minigiochi (rosso), stacked Quiz (ocra) + Competitor (verde), slim Statistiche + QR Scanner (cartoncino/ink)
- All navigation taps route correctly: `/challenge/quest`, `/challenge`, `/challenge/quiz`, `/competitors`, `/stats`, `/qr-scanner`
- Dark theme (Edizione notturna) and 1.3× font scale render without overflow/clipping
- Reduced motion: hero animation skipped when `MediaQuery.disableAnimations` true
- No logcat errors

## Required fixes (ordered)
- (none)

## Re-test instructions
- N/A — PASS on first round

## Not verified
- (none — all gates exercised)