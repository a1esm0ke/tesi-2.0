# Re-evaluation Rubric — Album dei Campioni

The evaluator (`visual-qa`) scores the **live app on the emulator** against `PRODUCT.md`, `DESIGN.md` and the screen brief in `PLAN.md`. Code is evidence only for things the emulator cannot show (reduced motion implementation, unused states, semantics wiring); a screen cannot pass on code inspection alone.

**Stance:** be a ruthless design critic and QA engineer, not a coach. "Good for an AI" is a failing score. 90/100 means a thesis committee would see a product with a real identity and no obvious defects. Do not invent praise, do not round up, do not mark an untested state as passed. When between two scores, take the lower one and name the missing evidence.

## Gate conditions (any failure = verdict FAIL, score capped at 59)

- **G1 Build & launch** — debug APK builds, installs and opens the target route on `emulator-5554`; fresh install and saved-profile launches work.
- **G2 Clean runtime** — after clearing logcat and exercising the target flow: no `E/flutter`, `FATAL EXCEPTION`, `overflowed`, `RenderFlex` or missing-asset errors.
- **G3 Accessibility floor** — DESIGN.md contrast pairs respected; all interactive targets ≥ 48×48dp with ≥ 8dp separation; custom visuals/cards have Semantics; 1.3× font scale has no clipping or unreachable controls; dark theme works on the target; every authored animation has a reduced-motion path or is non-essential.
- **G4 Product safety** — local-first flow works with empty `uid`; domain rules, tier thresholds (`100` / `500`), cooldowns (24h / 7d), score rules and routes unchanged; no edits outside `tesi/tesi_fitness/`; no real personal data used.
- **G5 Real finish** — no Thaleah font, no old solid-circle avatar, no raw placeholder or broken image, no Unicode/emoji used as an icon, no unlabeled icon-only action.

## Scorecard (100 points)

| # | Criterion | Points | What earns the points | What loses them |
| --- | --- | --- | --- | --- |
| 1 | Direction fidelity & own-world craft | 20 | Unmistakably Album dei Campioni: paper ground, ink, spot-ink roles, Anton + Archivo, card-stock edges, die-cut stickers; consistent across every element on the screen. | Generic Material surfaces, old green/white look, mixed worlds, craft-floor violations (gradient text, decorative glass/blur, ring/gauge progress, eyebrows/kickers, nested cards, one-sided accent bars, emoji icons). |
| 2 | Composition, hierarchy & typography | 15 | Clear first glance → primary action; strong bento/asymmetric composition per plan; 8dp spacing rhythm; Archivo body measure readable; display roles not overused; no lone floating label. | Equal card grids, cramped/uneven spacing, misaligned baselines, Anton in paragraphs, tiny helper text, overflow risk, unbalanced whitespace, oversized empty areas. |
| 3 | Signature & 3D finish | 10 | FigurinaCard looks collectible at arm's length; figurine renders are clean cut-outs with consistent lighting and identity; tier differences readable; bustina reveal lands; foil/tilt feels physical, not decorative; sticker art crisp. | Jagged/haloed cut-outs, inconsistent characters, placeholder-grade art, flourishes competing with content, distracting permanent animations. |
| 4 | Italian copy & truth | 5 | Correct accents/encoding, sentence case, action-naming buttons, cooldown/empty states explained in plain Italian, demo content labelled, no invented claims. | Mojibake, English UI leaks, vague labels ("OK", "Continua" where a real action exists), uppercase paragraphs, misleading scores. |
| 5 | States & interaction completeness | 10 | Loading, empty, error, disabled, cooldown, selected, saved/success states exist and were actually captured; taps respond; back/system navigation works; no dead ends. | Unhandled blank tabs, spinners with no context, error without recovery, disabled button with no explanation, colour-only state. |
| 6 | Android / Material 3 & accessibility | 15 | Material controls and navigation remain conventional; edge-to-edge insets respected; dark theme is the designed Edizione notturna; 1.3× clean; focus/selected/error states non-colour-only; Semantics and target sizes verified. | iOS-like controls, bottom nav copied blindly, content under system bars, dark mode as a tinted invert, clipped labels, buttons < 48dp, contrast below AA. |
| 7 | Motion & runtime performance | 10 | One authored moment per flow; purposeful 100–600ms transitions; reduced motion path; smooth frames; assets sized sensibly; no layout jank on route change. | Scattered fades, infinite loops, jank on hero screen, huge decoded images, animations blocking scroll or gesture. |
| 8 | Technical health | 15 | `flutter analyze` 0 errors (no new warnings in touched files); relevant tests pass; code reuses tokens/shared widgets; no new dependency without a recorded decision; `impeccable detect` findings reviewed; `flutter-reviewer` findings resolved or deferred in writing. | Duplicated styling/hex in screens, dead code, ignored analyzer output, failing tests, unapproved dependencies, unreviewed detector output. |

**Verdicts:** PASS when score ≥ 88, zero Blocker/Major, all gates pass (screen/layer). For a phase gate: ≥ 88 on the weakest touched route + reviewer findings resolved. For final ship: holistic ≥ 92, zero Blocker/Major anywhere, all Minors triaged (fixed or explicitly deferred in `PROGRESS.md`).
**Severity:**
- **Blocker** — crash, broken core flow, data loss, invisible text, merged/overlapping layout, gate failure.
- **Major** — visible design-rule violation, missing required state, wrong copy visible to users, target < 48dp, contrast fail, unlabeled custom control, serious inconsistency.
- **Minor** — polish defect (alignment off by 4dp, weak spacing, small tonal inconsistency) that a careful designer would still fix.
- **Nit** — optional refinement.

## Evidence protocol

Capture into `docs/rework/screenshots/iteration-NN/` and reference paths in feedback:
- Light default per route/state, dark per route/state, font scale 1.3× per route (at least main states), plus any special state (cooldown, error, tier-up).
- Read every screenshot; blind scoring is not allowed.
- Record commands run and their results (analyze, test, build, logcat matches, settings restored).
- For each finding: what was on screen, what was expected (rule), what happened, evidence path.
- Untested items are stated as `NOT VERIFIED` with the reason — never implied to work.

## Feedback file template (`docs/rework/feedback/feedback-NNN-<slug>.md`)

```markdown
# Feedback NNN — <screen or phase> — Round R

- Verdict: PASS | FAIL
- Score: XX/100 (threshold 88; gate failure caps at 59)
- Date/time: YYYY-MM-DD HH:MM
- Device: emulator-5554, 1080×1920, <Android version>
- Build: debug APK built HH:MM, installed fresh? yes/no
- Scope exercised: <routes/states>

## Gates
- G1 Build & launch: PASS/FAIL — evidence
- G2 Clean runtime: PASS/FAIL — logcat excerpt (or "no matches")
- G3 Accessibility floor: PASS/FAIL — contrast, 48dp, semantics, dark, 1.3×, reduced motion evidence
- G4 Product safety: PASS/FAIL — local-mode flow, rules/routes untouched, scope check
- G5 Real finish: PASS/FAIL — placeholder/asset check

## Scorecard
| Criterion | Points | Score | Evidence |
| --- | --- | --- | --- |
| Direction fidelity & own-world craft | 20 | | |
| Composition, hierarchy & typography | 15 | | |
| Signature & 3D finish | 10 | | |
| Italian copy & truth | 5 | | |
| States & interaction completeness | 10 | | |
| Android / Material 3 & accessibility | 15 | | |
| Motion & runtime performance | 10 | | |
| Technical health | 15 | | |
| **Total** | **100** | **XX** | |

## Findings
- [Blocker|Major|Minor|Nit] F-01 — screen/state — expected … — actual … — rule ref — evidence: `screenshots/...png`
- (repeat; empty section means "no findings", not omitted)

## What works (brief, factual)
- …

## Required fixes (ordered)
1. F-01 …

## Re-test instructions
- …

## Not verified
- …
```

## Saving evidence & updating state

- Feedback files are immutable once written; a re-test is a new `NNN+1` file that references the previous one.
- Screenshots: `docs/rework/screenshots/iteration-NN/<slug>-<state>-<theme>.png`.
- The Director updates `PROGRESS.md`; QA does not edit app code or the progress checklist.
