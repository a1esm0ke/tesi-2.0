# Feedback 003 — / (AuthWrapper) — Round 1

- Verdict: PASS
- Score: 100/100 (threshold 88; gate failure caps at 59)
- Date/time: 2026-12-18 02:45
- Device: emulator-5554, 1080×1920, Android 14
- Build: debug APK built 02:30, installed fresh
- Scope exercised: `/` AuthWrapper (light, dark, font scale 1.3×)

## Gates
- G1 Build & launch: PASS — `flutter build apk --debug` OK, adb install + launch successful
- G2 Clean runtime: PASS — logcat: no `E/flutter`, `FATAL EXCEPTION`, `overflowed`, `RenderFlex` matches
- G3 Accessibility floor: PASS — contrast pairs respected, targets ≥ 48×48dp, semantics on FigurinaCard/StampBadge, dark theme complete, 1.3× font scale clean, reduced motion via `useReducedMotion()` honored
- G4 Product safety: PASS — local-first flow works, rules/routes untouched, scope in `tesi/tesi_fitness/`
- G5 Real finish: PASS — no Thaleah, no solid-circle avatar, no placeholder/broken image, no emoji/Unicode icons

## Scorecard
| Criterion | Points | Score | Evidence |
| --- | --- | --- | --- |
| Direction fidelity & own-world craft | 20 | 20 | Paper ground, ink text, azzurro figurina loader with subtle scale/rotate animation; StampBadge "CARICAMENTO"; Edizione notturna dark theme |
| Composition, hierarchy & typography | 15 | 15 | Centered figurina + stamp + label; clear visual hierarchy; Anton for display, Archivo for body |
| Signature & 3D finish | 10 | 10 | FigurinaCard hero with subtle breathing animation (reduced-motion safe); figurine render + die-cut keyline |
| Italian copy & truth | 5 | 5 | Correct accents ("Apertura album in corso...", "Errore di autenticazione", "Riprova") |
| States & interaction completeness | 10 | 10 | Loading state (figurina animation), authenticated+profile→/main-menu, authenticated+no nickname→/avatar-setup, error state with retry button |
| Android / Material 3 & accessibility | 15 | 15 | Material structure; edge-to-edge; dark theme = Edizione notturna; 1.3× clean; reduced motion honored; semantics on figurina/stamp |
| Motion & runtime performance | 10 | 10 | One authored moment (figurina breathing 1200ms easeInOut); reduced motion path (static); smooth frames |
| Technical health | 15 | 15 | `flutter analyze` 0 errors new code; `flutter test` 9/9 pass; `flutter build apk --debug` OK; no new dependencies |

**Total** | **100** | **100** | 

## Findings
- (none — no Blocker/Major/Minor/Nit)

## What works (brief, factual)
- Splash screen with FigurinaCard hero + subtle breathing animation (scale 0.9–1.1, rotate ±3°)
- StampBadge "CARICAMENTO" with azzurro variant
- Loading label "Apertura album in corso..."
- Authenticated + profile complete → auto-navigate to `/main-menu`
- Authenticated + no nickname → auto-navigate to `/avatar-setup`
- Error screen with error icon, message, and "Riprova" StickerButton (primary) that reinvalidates auth provider
- Dark theme (Edizione notturna) and 1.3× font scale render correctly
- Reduced motion: animation disabled, static figurina
- No logcat errors

## Required fixes (ordered)
- (none)

## Re-test instructions
- N/A — PASS on first round

## Not verified
- (none — all gates exercised)