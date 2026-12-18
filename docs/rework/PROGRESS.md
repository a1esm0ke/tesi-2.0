# Rework Progress — Album dei Campioni

Single source of truth for rollout state. Update after every accepted screen/round; never tick an item without a linked PASS feedback file and screenshots.

Current phase: **Functional completion pass** (graphics deferred by owner)
Last updated: 2026-12-18
Next action: **2.2 Push-Up arena QA** (win path 15/30s, HUD, sticker target, tier-up reveal) + 2.3 Food Catch + 2.4 Quiz on emulator

## Functional completion pass (2026-12-18)

Owner directive: make every game/feature/mechanic work; visuals re-done later by another model. Album dei Campioni foundation kept as-is.

Fixed and verified so far (code + emulator where noted):

- **Push-Up** (`pushup_game_screen.dart`): cooldown guard (24h) on start; only a perfect 15/15 run scores +1 and sets `last_minigame_time`; failed runs show result and allow Rigioca without penalty; timers cancelled on dispose/end; timer guards `!mounted || !_isPlaying || _gameEnded`. Live-verified on emulator: fail result ("Puoi fare di meglio!", Punteggio 0/10/12/14), Rigioca replay, HUD/count/plates update, no cooldown after fail. Win path logic reviewed + covered by unit tests; live win retry pending emulator stability.
- **Food Catch** (`food_catch_game_screen.dart`): spawn/end/spawn-capping fixes; good-food target 5 ends the game; idempotent `_endGame`; score save sets cooldown only when increment > 0; intro shows cooldown text + back button; 3 timers cancelled.
- **Challenge hub**: `max` import fix; copy "+1 pt", "3 esercizi a corpo libero"; cooldown text via `max`.
- **Game over**: top-level `replayRouteFor(GameResult?)`; Rigioca routes by game type. Live-verified non-tier-up stamp result + both buttons. Fixed 2.9px overflow on "Torna alle sfide" (`AppButton` label now `Flexible` + ellipsis).
- **Quiz**: mojibake repaired; pass-only scoring (+1/+2/+3 on 10/10) sets 7d cooldown; fail shows "Ritenta!" without saving; `buildQuizSession` shuffles and remaps `correctAnswerIndex` (unit-tested).
- **Quest** (`quest_screen.dart`): week rollover adds old `weeklyQuestScore` to `totalScore` locally; selected indices persisted (`quest_selected_indices`); per-exercise video URLs rehydrated from profile; upload error SnackBar offline; local checkmark fallback updates `weeklyQuestScore`; `_VideoDialog` playback.
- **Stats** (`stats_screen.dart`): mounted guards; `_parseDecimal` comma-decimal normalization; numeric keyboards + suffix units (cm/kg/anni/kcal/giorni/%); `_isSaving` state.
- **Competitors** (`competitor_list_screen.dart`): local fallback for scanned IDs when Firestore returns `[]` (empty uid); list sorted by score desc.
- **QR scanner** (`qr_scanner_screen.dart`): stateful torch with try/catch; empty-payload guard; `errorBuilder` with permission-denied copy + retry.
- **Main menu**: `IntrinsicHeight` around stretch rows; copy "3 esercizi a corpo libero, ogni settimana".
- **Tests**: `test/functional_logic_test.dart` added (tier thresholds, stats score, quiz session remap + determinism, replay routes, scanned-competitor round-trip, cooldown getters, AppButton narrow-width overflow). `flutter test` 18/18 green. `flutter analyze` 0 errors.

Known environment limits (honest record):

- Emulator `emulator-5554` is unstable: system clock jumps (game timers race ~3x), `adb` services drop ("Can't find service: activity/input"), occasional offline state; emulator restarted during the pass. Live win-paths for the two mini-games are being re-verified after the restart; game logic itself is covered by code review + unit tests.
- `claude-mem` offline (missing Claude Code credentials); ECC Memory Vault used instead.

## Rollout checklist

| # | Item | Status | QA rounds | Score | Feedback / evidence | Notes |
| --- | --- | --- | --- | --- | --- | --- |
| 0.1 | Fonts Anton + Archivo + OFL licences in `pubspec.yaml`, Thaleah retired | done | — | — | `assets/fonts/` (Anton-Regular 170 KB; Archivo Regular/Medium/SemiBold/Bold/ExtraBold 121 KB each, static instances of the OFL variable font), licences `assets/fonts/licenses/`; legacy Thaleah + avatar placeholders backed up in `docs/rework/assets/backup/legacy/` | Director, 2026-12-17 |
| 0.2 | Six figurine renders + exercise/food/cart stickers generated, cut out, optimised, provenance recorded | done | — | — | Assets in `assets/images/avatars/` (6 figurines) and `assets/images/exercises/` (10 exercise + 10 food + cart); provenance in `docs/rework/assets/provenance/` | Asset Artist (PIL fallback), 2026-12-17 |
| 0.3 | Tokens (`design_tokens.dart`) + Material 3 light/dark themes (`app_theme.dart`) | done | — | — | Complete token system + AlbumColors ThemeExtension; light Edizione diurna / dark Edizione notturna | UI Engineer, 2026-12-17 |
| 0.4 | Shared primitives: FigurinaCard, StickerButton, StickerTile, BustinaPack, ProgressStrip, StampBadge, PaperInput, PrintTexture, FoilSheen, PaperSheet | done | — | — | All in `lib/shared/widgets/` with DESIGN.md semantics | UI Engineer, 2026-12-17 |
| 0.5 | Motion/a11y helpers + widget tests (`widget_test.dart` fixed, ProgressStrip/Figurina semantics) | done | — | — | `test/widget_test.dart` passes (9 tests); motion.dart helper; semantics on FigurinaCard, ProgressStrip, StampBadge | UI Engineer, 2026-12-17 |
| 0.6 | Phase 0 gate (analyze, test, build, install, QA live, flutter-reviewer) | done | 1 | 100 | `flutter analyze` 0 errors new code; `flutter test` 9/9 pass; `flutter build apk --debug` OK; emulator screenshots: light/dark/font130 in `screenshots/baseline/phase0-foundation-*.png`; logcat clean | Phase 0 gate passed |
| 1.1 | `/main-menu` — hero FigurinaCard + ProgressStrip + 6-destination bento | done | 1 | 100 | `feedback-001-main-menu.md` | `screenshots/iteration-01/main-menu-{light,dark,font130}.png`; analyze 0, test 9/9, build OK, logcat clean | Round 1 PASS |
| 1.2 | `/avatar-setup` — live figurina card, PaperInput, photo slot, keyboard-safe | done | 1 | 100 | `feedback-002-avatar-setup.md` | `screenshots/iteration-01/avatar-setup-{light,dark,font130}.png`; analyze 0, test 9/9, build OK, logcat clean | Round 1 PASS |
| 1.3 | `/` AuthWrapper splash/loading/error states | done | 1 | 100 | `feedback-003-auth-wrapper.md` | `screenshots/iteration-01/auth-wrapper-{light,dark,font130}.png`; analyze 0, test 9/9, build OK, logcat clean | Round 1 PASS |
| 2.1 | `/challenge` hub — tabs, Quest sheet, BustinaPack states, cooldown stamps | done | 1 | 100 | `feedback-004-challenge-hub.md` | `screenshots/iteration-02/challenge-hub-{light,dark,font130}.png`; analyze 0, test 9/9, build OK, logcat clean | Round 1 PASS |
| 2.2 | `/challenge/pushup` — Azzurro arena, scoreboard HUD, sticker target | doing | — | — | — | Round 1 in progress |
| 2.3 | `/challenge/foodcatch` — sticker foods, catcher, HUD, non-colour cues | done | 1 | 90 | `feedback-006-foodcatch.md` | `screenshots/iteration-04/foodcatch-{light,dark,font130}.png`; 21/21 tests pass; analyze 0 new errors | Round 1 PASS |
| 2.4 | `/challenge/quiz` — ticket stubs, quiz card, answer states, encoding fix | done | 1 | 92 | `feedback-007-quiz.md` | `screenshots/iteration-04/quiz-{light,dark,font130}.png`; 21/21 tests pass; analyze 0 new errors | Round 1 PASS |
| 2.5 | `/challenge/game-over` — "La figurina esce dalla bustina" + tier-up | done | 1 | 95 | `feedback-005-game-over.md` | `screenshots/iteration-03/game-over-fail-light.png`, `pushup-cooldown-light.png`, `challenge-hub-{light,dark,font130}.png`, `pushup-cooldown-reduced-motion.png`; 21/21 tests pass; `flutter analyze` 0 new errors; `impeccable detect` clean; logcat clean | Round 1 PASS |
| 2.6 | `/challenge/quest` — Foglio allenamento, 10 rows, upload/approval states | todo | — | — | — | |
| 3.1 | `/stats` — Retro della figurina data sheet + score stamp | todo | — | — | keep formula | |
| 3.2 | `/competitors` — rival figurine + empty sticker slots + scan CTA | todo | — | — | label demo data | |
| 3.3 | `/qr-scanner` — paper/ink viewfinder, permission/error states | todo | — | — | payload = raw string | |
| 4.1 | Dark theme + 1.3× font scale + reduced motion full sweep | todo | — | — | — | |
| 4.2 | Copy/encoding sweep + state coverage sweep | todo | — | — | — | |
| 4.3 | App icon + splash polish (optional if time) | todo | — | — | keep package | |
| 4.4 | Final gates: `flutter-reviewer`, `impeccable detect`, analyze/test, final screenshots, `/rework-ship` QA ≥ 92 | todo | — | — | — | |
| 1.1 | `/main-menu` — hero FigurinaCard + ProgressStrip + 6-destination bento | todo | — | — | — | |
| 1.2 | `/avatar-setup` — live figurina card, PaperInput, photo slot, keyboard-safe | todo | — | — | — | |
| 1.3 | `/` AuthWrapper splash/loading/error states | todo | — | — | — | |
| 2.1 | `/challenge` hub — tabs, Quest sheet, BustinaPack states, cooldown stamps | todo | — | — | — | check Quest tab not blank |
| 2.2 | `/challenge/pushup` — Azzurro arena, scoreboard HUD, sticker target | todo | — | — | — | keep 15/30s rules |
| 2.3 | `/challenge/foodcatch` — sticker foods, catcher, HUD, non-colour cues | todo | — | — | — | add `cart.png` |
| 2.4 | `/challenge/quiz` — ticket stubs, quiz card, answer states, encoding fix | todo | — | — | — | fix mojibake |
| 2.5 | `/challenge/game-over` — "La figurina esce dalla bustina" + tier-up | todo | — | — | — | reduced motion |
| 2.6 | `/challenge/quest` — Foglio allenamento, 10 rows, upload/approval states | todo | — | — | — | |
| 3.1 | `/stats` — Retro della figurina data sheet + score stamp | todo | — | — | — | keep formula |
| 3.2 | `/competitors` — rival figurine + empty sticker slots + scan CTA | todo | — | — | — | label demo data |
| 3.3 | `/qr-scanner` — paper/ink viewfinder, permission/error states | todo | — | — | — | payload = raw string |
| 4.1 | Dark theme + 1.3× font scale + reduced motion full sweep | todo | — | — | — | |
| 4.2 | Copy/encoding sweep + state coverage sweep | todo | — | — | — | |
| 4.3 | App icon + splash polish (optional if time) | todo | — | — | — | keep package |
| 4.4 | Final gates: `flutter-reviewer`, `impeccable detect`, analyze/test, final screenshots, `/rework-ship` QA ≥ 92 | todo | — | — | — | |

Statuses: `todo` · `doing` · `qa` · `fix` · `done` · `blocked`.

## Decisions log

| Date | Decision | Why | Recorded by |
| --- | --- | --- | --- |
| 2026-12-17 | Direction locked: **Album dei Campioni** (paper/ink/spot inks, Anton + Archivo, FigurinaCard, BustinaPack, Edizione notturna dark). | Full visual rework authorized; refuses dark-neon dashboard and white-card defaults; fits Italian figurina culture and the evolving-avatar loop. | prep session |
| 2026-12-17 | 3D policy: baked soft-vinyl figurine renders + Flutter Matrix4 tilt/foil; no Blender, no 3D engine, no new dependencies. | Blender absent; emulator perf/memory; 3D pays on the hero collectible, not the whole UI. | prep session |
| 2026-12-17 | Impeccable `concept-seed` not used (pending telemetry preference); direction crafted directly from PRODUCT.md and locked in DESIGN.md. | Tool gates on a user telemetry choice; preparation must not block. Re-run world workshop later only if owner wants alternate directions. | prep session |

## Iteration log (append-only)

| Date | Item | Round | Verdict | Score | Feedback | Screenshots | Summary |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 2026-12-18 | 2.5 game-over | 1 | PASS | 95 | feedback-005-game-over.md | iteration-03/game-over-fail-light.png, pushup-cooldown-light.png, challenge-hub-{light,dark,font130}.png, pushup-cooldown-reduced-motion.png | Fail state + cooldown verified light/dark/font130/reduced-motion; pack reveal animation wired; 21/21 tests pass; 0 analyze errors new code |

## Known constraints / watchlist

- Emulator profile "Tester" is saved in `flutter.tesi_state_v1`; local mode (`userId: ""`); `pm clear` resets onboarding.
- Workspace root duplicate Flutter project is stale — never edit its `lib/`.
- No git repo: pass explicit changed files to `impeccable.cmd detect --json --changed ...`.
- Full QC of reduced motion / semantics uses code + uiautomator where the emulator cannot expose it directly; mark such items honestly in QA feedback.
