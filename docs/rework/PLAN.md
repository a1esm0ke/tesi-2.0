# Rework Plan — Album dei Campioni

Status: ready to execute. Owner: `rework-director`. Design authority: `DESIGN.md`. Product truth: `PRODUCT.md`.
App root (the only one): `tesi/tesi_fitness/`. Workspace root stale Flutter copy is off-limits.

## 1. Mission

Replace the placeholder Material/pixel look of `tesi_fitness` with the committed world **Album dei Campioni**: a collectible sticker album where each fitness loop prints a new figurina of the player. "Bellissimo" here means: unmistakable identity, print-craft finish, one memorable 3D moment, and the same flows working better and faster on the Android emulator.

Non-negotiables carried into every task:
- Keep the app local-first: no new network/Firebase dependency on the core loop; local auth fallback and empty-`uid` Firestore guards stay.
- Keep domain rules and routes: tiers `lean ≤100`, `normal 101–500`, `heavy >500` (labels Magro / Normale / Grosso); score increments; 24h mini-game cooldown; 7d quiz cooldown; stats score formula; routes `/`, `/avatar-setup`, `/main-menu`, `/challenge` (+ `/quest`, `/pushup`, `/foodcatch`, `/quiz`, `/game-over`), `/stats`, `/competitors`, `/qr-scanner`.
- Material 3 owns structure, navigation and interaction; the world expresses through colour roles, type, shape, illustration and motion. 48dp targets, edge-to-edge insets, system Back, dark theme, font scale, reduced motion.
- Debug APK must stay installable and launchable after every accepted screen.
- Italian UI copy; code/docs/agent reports in English. No invented claims, no real photos of real people, demo rivals labelled as examples.
- No new dependency for visual effect without a recorded decision in `PROGRESS.md`. Default palette: baked renders + Flutter transforms/custom painting.

Starting-point problems this rework removes:
- Global pixel font `Thaleah` (retire), green/white Material 3 placeholder theme, generic `Icons.*` tiles, solid-circle avatar placeholders (`avatar_*.png` are ~350–770 B), SVG placeholders referenced as `.png` by code.
- Quiz copy shows UTF-8 mojibake (e.g. `attivitǟ��` instead of `attività`); verify and fix the real text while preserving every question's meaning/answers.
- `test/widget_test.dart` fails (missing `SharedPreferences` override). Phase 0 replaces it with a real smoke test.
- Do not assume the root duplicate project is current; never edit it.

## 2. Direction in one paragraph

Read `DESIGN.md` before any task. The player's avatar is a printed collectible: **FigurinaCard** (Azzurro field, halftone + rays, 3D vinyl figurine render with die-cut keyline, name plate, edition tab, score strip, tier foil for Grosso) on **paper** (`#F3EAD8`), **ink** (`#152238`), with spot inks azzurro / rosso / ocra / verde and Anton + Archivo. Main menu is a bento album page, not equal cards. Challenge hub sells mini-games and quiz as **BustinaPack** foil packs; cooldowns are StampBadges with remaining time. Tier-up is the signature moment "la figurina esce dalla bustina". Dark theme is Edizione notturna (`#0E1828`), not an inversion. 3D is used where it pays: six baked figurine renders (3 tiers × idle/celebrate) and the live card tilt/foil; no 3D engine.

## 3. Tooling wired for the rework

### Files
- `tesi/tesi_fitness/PRODUCT.md` — product truth; `DESIGN.md` — design tokens + rules.
- `tesi/tesi_fitness/AGENTS.md` — project rules for any agent working in the app root.
- `tesi/tesi_fitness/docs/rework/PLAN.md` — this plan; `RUBRIC.md` — strict evaluator rubric; `PROGRESS.md` — rollout checklist + loop state; `feedback/` — QA feedback files; `screenshots/` — QA captures; `assets/` — raw generations and provenance.
- Root `.opencode/opencode.json` — loads rework instructions (`AGENTS.md`, `PRODUCT.md`, `DESIGN.md`, this plan).
- Root `.opencode/agents/` — `rework-director` (primary), `ui-engineer`, `asset-artist`, `visual-qa` (subagents).
- Root `.opencode/commands/` — `/rework`, `/rework-screen`, `/rework-qa`, `/rework-assets`, `/rework-ship`.

### Existing ECC assets reused (do not duplicate)
- Skills: `impeccable` (craft floor, detector, Android reference), `dart-flutter-patterns`, `flutter-dart-code-review`, `accessibility`, `agent-self-evaluation`, `verification-loop`.
- Global agents: `flutter-reviewer` (phase gates and final code review), `dart-build-resolver` (if a build failure survives two fixes), `gan-planner` / `gan-evaluator` / `gan-generator` (method source; our project agents adapt the loop to Android).
- ECC hooks plugin is already global; root config only adds project instructions/commands and must not override the global model/plugins.

### Commands (OpenCode TUI, from workspace root)
- `/rework` — run the next unchecked item in `PROGRESS.md` through the full loop.
- `/rework-screen <route or phase>` — run one screen/phase loop, e.g. `/rework-screen /main-menu`.
- `/rework-assets <target>` — produce/refresh assets, e.g. `/rework-assets figurine renders`.
- `/rework-qa <route(s)>` — independent QA pass returning a feedback file.
- `/rework-ship` — run final gates and the ship review.
Also works by selecting the **Rework Director** primary agent and simply asking for the next item.

## 4. GAN-style loop adapted to the Android emulator

Roles: **Rework Director** = planner + art director; **Asset Artist** = asset producer; **UI Engineer** = generator; **Visual QA** = evaluator (never edits app code); **flutter-reviewer** = code-review gate.

Per screen or layer:
1. **Pick & brief** — Director takes the next unchecked item from `PROGRESS.md`, reads the actual files, writes a tight brief (scope, files, DESIGN.md sections, states to prove, acceptance criteria).
2. **Assets first** — if the screen needs renders/icons not yet present, delegate to `asset-artist`. Director generates any rasters via the harness image tool when available (prompts per §6) into `docs/rework/assets/raw/`; asset-artist cuts out, optimises, places and records provenance. No screen is "finished" with placeholder solid colours or broken asset paths.
3. **Implement** — `ui-engineer` implements one screen/layer per invocation, reusing tokens and shared widgets. Must run `flutter analyze` and the build gate before returning. It never edits feedback files.
4. **Evaluate live** — `visual-qa` builds, installs, walks the route/states on the emulator, captures light + dark + 1.3× font scale, checks logcat, scores with `RUBRIC.md`, writes `feedback/feedback-NNN-<slug>.md`, saves screenshots under `screenshots/iteration-NN/`.
5. **Fix** — Director sends the exact feedback IDs to `ui-engineer`; QA re-tests with a new feedback file. Max 3 rounds per screen; if still failing after 2 rounds, Director narrows scope or records a concrete blocker in `PROGRESS.md` and reports to the owner (never silently accepts).
6. **Accept & record** — accept only when QA verdict is PASS (score ≥ 88, zero Blocker/Major, accessibility gates green). Director updates `PROGRESS.md`: score, feedback path, screenshots, decisions.
7. **Phase gate** — after each phase: run `flutter-reviewer` on touched code, run `impeccable.cmd detect --json --changed <files>` from `tesi/tesi_fitness` (no git: pass changed files explicitly), fix real findings, re-run QA smoke. Final ship uses `/rework-ship`.

Feedback is evidence, not opinion: every issue names screen, state, expected vs actual, rule, severity, screenshot path. QA never praises; Director never overrules a Blocker.

## 5. Phases and screen briefs

Rollout order = visual impact first, then dependency. Each brief lists what to keep and what must visibly change. `PROGRESS.md` tracks status.

### Phase 0 — Foundation (no screen is "done" before this)
Scope: tokens, theme, fonts, shared primitives, assets pipeline, test baseline, emulator baseline captures.
- **Fonts & assets**: fetch OFL **Anton** (400) and **Archivo** (400/500/600/700/800) into `assets/fonts/`, include OFL licence files, declare in `pubspec.yaml`, remove `Thaleah` usage. Produce renders per §6: idle renders overwrite the three `assets/images/avatars/avatar_<lean|normal|heavy>.png` paths referenced by `BodyTierX.assetPath`; celebrate renders sit beside them; exercise/food/cart PNGs replace the missing `.png` targets of the placeholder `.svg` files. Remove stale placeholder `.png/.svg` files only after references are updated.
- **Tokens**: rewrite `lib/core/theme/design_tokens.dart` as the single source for palette light/dark, spacing, radii, motion durations/curves, type roles; no raw hex in screens.
- **Theme**: rewrite `lib/core/theme/app_theme.dart` for Material 3 light (Edizione diurna) and dark (Edizione notturna) using the DESIGN.md mapping; app bar, buttons, inputs, tabs, snackbars, dialogs/bottom sheets, chips; `ThemeMode.system` (respect OS), edge-to-edge system bars (`SystemUiOverlayStyle`/`AnnotatedRegion`).
- **Shared widgets** in `lib/shared/widgets/` (new files beside existing ones; reuse names where clear): `figurina_card.dart`, `sticker_button.dart` (theme-first, wrapper only if needed), `sticker_tile.dart`, `bustina_pack.dart`, `progress_strip.dart`, `stamp_badge.dart`, `paper_input.dart` (decoration helper), `print_texture.dart` (CustomPainter halftone/paper), `foil_sheen.dart` (CustomPainter/AnimatedBuilder), `paper_sheet.dart`. Delete/replace `avatar_display.dart` usage or rewrite it as the figurina render widget; keep old file name out of screens when possible.
- **Motion & a11y helpers**: extension/helper reading `MediaQuery.disableAnimations`; semantic wrappers for cards; constants from tokens.
- **Tests**: fix `test/widget_test.dart` with `SharedPreferences.setMockInitialValues({})`; add small widget tests for `ProgressStrip` thresholds (100/500), figurina semantics, and theme contrast tokens? Contrast test can be a plain unit test over token pairs if useful.
- **Assets**: generate the six figurines and the 10 exercise + 10 food stickers per §6 (or at least the three figurines needed by Phase 1; remaining before Phase 2).
- Gate: `flutter analyze` 0 errors, `flutter test` green, debug APK installs, baseline screenshots of current routes saved in `screenshots/baseline/` for before/after evidence.

### Phase 1 — Hero and onboarding
**`/main-menu` (`lib/features/home/screens/main_menu_screen.dart`) — the first impression.**
- Keep: greeting data, total score, tier and progress-to-next-tier logic, all six navigation actions (Quest Settimanale → `/challenge/quest`, Minigiochi → `/challenge`, Quiz → `/challenge/quiz`, Competitor → `/competitors`, QR Scanner → `/qr-scanner`, Statistiche → `/stats`), reload behavior if present, scrollability (no overflow).
- Change: paper background; compact header with greeting; hero **FigurinaCard** (tier render, name, tier badge, score, edition tab, tilt/foil on hero, reduced-motion safe); **ProgressStrip** to next tier with live values; bento of stickers — wide Quest (azzurro), large Minigiochi (rosso) beside stacked Quiz (ocra) + Competitor (verde), bottom row slim Statistiche + QR Scanner strips (cartoncino/ink); no equal boxes; no eyebrow text.
- Accept: first screen at arm's length reads "collectible album"; all destinations open; 48dp+; dark + 1.3× clean; FigurinaCard semantics; no solid-colour avatar left.

**`/avatar-setup` (`lib/features/auth/screens/avatar_setup_screen.dart`) — first-run card printing.**
- Keep: nickname validation rules, optional photo picker + Cloudinary path with local fallback, profile save + route to `/main-menu`; errors as snackbars/inline.
- Change: layout as "Stampa la tua prima figurina": live preview FigurinaCard/front plate updating nickname as typed, photo slot shown as a small portrait medallion inside the card (not a circle crop of the whole card); PaperInput for nickname; primary StickerButton "Entra nell'album" (or truthful equivalent), secondary "Scegli una foto" / "Cambia foto"; helper text explains photo optional; keyboard-aware scroll.
- Accept: empty/invalid/valid/submitting/photo-selected/error states captured; button 52dp; no overlap at 1.3× and keyboard open; onboarding to `/main-menu` works with profile saved.

**`/` AuthWrapper/splash (`lib/features/auth/screens/auth_wrapper.dart`).**
- Keep: auth/profile loading logic and local fallback.
- Change: replace generic spinner with album-opening mark (sticker/figurina loader using tokens), no permanent loop; error state with retry; route resolves fast to `/main-menu` or `/avatar-setup`.

### Phase 2 — Sfide hub and games
**`/challenge` hub (`lib/features/challenge/screens/challenge_hub_screen.dart`).**
- Keep: AppBar back behavior, three tabs (Quest, Minigiochi, Quiz), cooldown calculations and `canPlay` gating, tap routes to quest/pushup/foodcatch/quiz.
- Change: paper app bar/tabs with ink indicator; Quest tab as a single weekly team sheet (title "Quest Settimanale", description, progress if available, primary button "Vai alla Quest"); Minigiochi tab as two **BustinaPack** cards (Push-Up Challenge, Food Catch) with pack art, reward copy from code, available vs cooldown StampBadge + plain remaining time; Quiz tab as one pack with Easy/Normal/Hard reward summary and 7-day cooldown state; verify Quest tab is not blank on fresh/old profile (investigate and fix if empty).
- Accept: all three tabs rendered light/dark/1.3×; cooldown state (set stored timestamp in emulator prefs or use existing) shows readable text; available actions open correct routes.

**`/challenge/pushup` (`pushup_game_screen.dart`) — Push-Up Challenge.**
- Keep: 15 taps / 30s rules, timer, finish/save flow, result data passed to `/challenge/game-over`, route back safety.
- Change: Azzurro arena with paper texture/halftone; HUD scoreboard strip (tempo, taps `x/15`, reward); big die-cut push-up button/figurina sticker as target that presses with 1dp shift + scale, moves/target as current logic requires (do not alter game difficulty), haptics if available without new dependency; progress as 15 ink marks/plates (not a ring); clear end states.
- Accept: play through to game over; timer runs; no overflow; reduced-motion path; Back does not break.

**`/challenge/foodcatch` (`food_catch_game_screen.dart`) — Food Catch.**
- Keep: 60s loop, healthy vs junk logic, spawn/movement/collision/score/lives rules, save flow; do not rebalance.
- Change: sky band Azzurro + Cartoncino play field; falling foods as die-cut stickers (healthy green/ocra, junk rosso) with distinct silhouettes so colour is not the only cue; catcher uses new `assets/images/cart.png` (path already referenced in code, file currently missing); top scoreboard strip; pause/quit control 48dp; asset error fallbacks never show broken boxes.
- Accept: playable through end state; healthy/junk/spawns use new assets; readable over busy background; no overflow/logcat errors.

**`/challenge/quiz` (`quiz_screen.dart`) — Edizione Quiz.**
- Keep: Easy/Normal/Hard selection, 10 questions, scoring rules (≥10 correct full score), timer, save flow, 7-day cooldown, answers/indices.
- Change: difficulty as three ticket stubs with rewards (1/2/3 points); active question as a paper quiz card (question in Archivo titleLarge/Anton for numerals, readable measure), timer strip with tabular numerals; answers as four stacked sticker buttons with letter markers A–D; selected correct = Verde fill + white check icon + text state, wrong = Rosso fill + white X; neutral selected before confirm if logic requires; fix UTF-8 mojibake in question text (e.g. attività, è, più, ù) and verify all strings; result screen routes to game-over as before.
- Accept: complete a 10/10 run (use emulator UI; if too slow for QA, temporarily verify at least selection/feedback/finish behaviour and use code inspection for scoring; full pass optional). All visible copy has correct Italian accents.

**`/challenge/game-over` (`game_over_screen.dart`) — the signature moment.**
- Keep: reads `GameResult` extra, score delta, tier-upgrade detection (old vs new tier), "Rigioca" route logic (respect actual route strings), navigation back to main/challenge.
- Change: implement **"La figurina esce dalla bustina"**: pack tear → new FigurinaCard reveal → delta count-up → tier-up old/new comparison when upgraded (foil for Grosso), "Rigioca" secondary/outlined and "Torna all'album" primary (or accurate labels for actual destinations); if no tier-up, compact stamp result; missing extra/malformed state falls back gracefully; reduced motion crossfade.
- Accept: capture non-tier-up and tier-up states (seed local prefs with 99 → game adds points to cross 100 in test data if needed; restore after); confetti/paper bits ≤ 10 and no infinite loop; no overflow at 1.3×.

**`/challenge/quest` (`quest_screen.dart`) — Foglio allenamento.**
- Keep: weekly checklist of 10 bodyweight exercises, per-exercise video upload flow/state, checkmarks, approval/competitor data from Firestore when signed in, local storage, completion state.
- Change: one paper workout sheet with header (week/status), rows numbered 1–10 with die-cut exercise sticker (new assets), exercise name, state chip/stamp (Da fare / Video caricato / Approvato), upload button 48dp+, approval info/empty state; no nested cards; loading and error states; scrollable.
- Accept: all 10 rows render with real art; upload button opens picker (capture picker-permission/cancel path); no empty screen; dark/1.3× clean.

### Phase 3 — Data and social
**`/stats` (`stats_screen.dart`) — Retro della figurina.**
- Keep: six fields + validation, stats score calculation (`ScoreEngine.calcStatsScore`), save flow, resulting score feedback, keyboard types.
- Change: card-back data sheet layout: header "Retro della figurina", grouped form rows with PaperInput, units as suffix, numeric keyboard; live/preview summary showing computed stats score as StampBadge/sticker when valid; primary StickerButton "Salva statistiche"; error/helper states; scroll + IME insets.
- Accept: invalid + valid + saved states captured; no overflow with keyboard and 1.3×; computed value unchanged (compare before/after logic).

**`/competitors` (`competitor_list_screen.dart`) — Album dei rivali.**
- Keep: Firestore/local competitor loading, scanned IDs, score sorting/display, navigation to `/qr-scanner`, refresh/error/empty states.
- Change: album spread with 2-column grid of compact FigurinaCards for rivals (render by tier, name, score, tier badge) and dashed empty sticker slots with silhouette + "Scansiona un QR per aggiungerlo"; primary action to scan QR; if data is demo/empty, show useful empty state, no fake real users; label any seeded demo rivals as "Esempio".
- Accept: empty and populated (use synthetic local test data, restore after) states; dark/1.3×; scan CTA 48dp+.

**`/qr-scanner` (`qr_scanner_screen.dart`).**
- Keep: `mobile_scanner` flow, camera permission handling, on-detect resolution, cooldown/duplicate handling, return navigation.
- Change: camera view with paper/ink viewfinder frame (corner marks, not decorative glass over content), top instruction sheet "Inquadra il QR del tuo rivale", torch/close controls 48dp+, permission-denied state with clear copy + action ("Apri impostazioni" or retry per platform capability), error state. Payload is any trimmed QR string; code stores it directly as competitor id via `storage.addScannedCompetitor(scannedId)`, so a generated QR containing e.g. `demo-rivale-01` is a valid success-path test.
- Accept: scanner opens, permission-denied and cancel/back states clean; scan test QR `demo-rivale-01` on emulator camera (or via `mobile_scanner` test path if virtual camera cannot feed) and confirm it is stored/listed; if emulator camera cannot feed a QR, document as code-verified + test id seeded through `addScannedCompetitor` for the list screen.

### Phase 4 — Ship pass
- Dark theme full sweep (all routes/states), font scale 1.3× sweep, reduced motion checks, orientation/back/edge-to-edge audit, TalkBack semantics spot-check via code + uiautomator where practical.
- Copy sweep: Italian accents/encoding (quiz first), button labels name actions, no kickers, no placeholder text.
- State coverage: loading/empty/error/disabled/cooldown/saved for each route; snackbars/dialogs/sheets themed.
- App identity polish if time permits: app launcher icon (sticker mark) + splash colour (paper/night) in `android/app/src/main/res`; keep package name `com.example.tesi_fitness`.
- Code gates: `flutter analyze` 0 errors, `flutter test` green, `impeccable.cmd detect --json --changed <all touched dart files>` output reviewed, `flutter-reviewer` findings resolved, final debug APK installed and all main routes re-captured on emulator (light + dark key screens).
- Final ship QA: rubric ≥ 92 with zero Blocker/Major, accept deliverables updated in `PROGRESS.md` and reported to the owner in Italian.

## 6. Asset and 3D production

| Asset | Path | Spec |
| --- | --- | --- |
| Figurine renders ×3 idle + ×3 celebrate | Idle: overwrite `assets/images/avatars/avatar_<lean|normal|heavy>.png` (paths already in `BodyTierX.assetPath`). Celebrate: `assets/images/avatars/figurina_<lean|normal|heavy>_celebrate.png`. | RGBA cut-out, ~1024×1280, transparent background, feet baseline consistent, head/shoulders clear of frame, 3D soft-vinyl collectible look, studio key light top-left, no baked text; same character across tiers: lean = rookie azzurro kit, normal = starter kit with ocra trim, heavy = champion kit with foil/ocra accents and confident stance; celebrate pose arms up/chest out. Subject: athletic young adult; one consistent character across all six (gender-neutral presentation). |
| Exercise stickers ×10 | `assets/images/exercises/<pushup|squat|plank|burpee|mountain_climber|jumping_jacks|lunges|situp|dips|wall_sit>.png` | RGBA 512×512, die-cut contour (Cartoncino outer 3dp + Inchiostro 1dp keyline), bold stylised 3D-toy/flat hybrid, one spot ink per sticker + ink, readable at 56dp; names must match actual code references (grep first). |
| Food stickers ×5 good | `assets/images/exercises/good_food1..5.png` | RGBA 256×256, healthy items (e.g. mela, carota, broccolo, yogurt, insalata), verde/ocra accents, distinct silhouette per item. |
| Food stickers ×5 junk | `bad_food1..5.png` | RGBA 256×256, junk items (e.g. burger, patatine, bibita, ciambella, hot dog), rosso accents, distinct silhouette; shape never only colour. |
| Catcher sticker | `assets/images/cart.png` (path already referenced by `food_catch_game_screen.dart`; file is currently missing) | RGBA 512×512, die-cut plate/basket or hands-cup catcher in Cartoncino + Azzurro/Verdi, readable against paper play field. |
| Brand | `assets/brand/` + `docs/rework/assets/provenance/` | Optional wordmark/"Album dei Campioni" stamp as SVG; app icon 1024×1024 (sticker/figurina mark) + Android adaptive foreground 432×432 within safe zone; splash colour. |

Production rules:
- **Shared style prompt prefix** for all generated rasters: "collectible soft-vinyl 3D toy illustration, studio product lighting from top-left, glossy highlights, simplified rounded forms, crisp silhouette, limited palette of warm paper cream #F3EAD8, deep navy ink #152238, cobalt azzurro #1D4FBF, tomato red #C9342A, mustard ochre #E2A72E, field green #24745A, no text, no logos, no watermark, centered on a flat solid #00FF00 background for clean keying" (key colour chosen to avoid palette clashes). Then asset-specific subject line.
- Generate raw images into `docs/rework/assets/raw/` via harness `tools.generate_image` when available (portrait 3:4 or square as fits; use reference images of previous accepted tier for character consistency). Do not ship raw background; cut out via chroma-key/rembg/PIL script in `tesi/tesi_fitness/tool/assets/` (or `docs/rework/tools/`), inspect cut-out edges on both Carta and Notte, pad, optimise PNG (quantise/compress; figurines ideally < 350 KB each, stickers < 50 KB).
- Every shipped raster gets `docs/rework/assets/provenance/<asset-name>.json`: prompt, tool/model, date, source raw path, cut-out script, licence, synthetic=true. Fonts get OFL licence files under `assets/fonts/licenses/`.
- If image generation is unavailable or fails twice for an asset: author strong SVG vector art in the same palette (sticker-style exercises/food are very achievable; figurines as bold flat vector character with die-cut outline), record fallback in provenance, and never ship the old solid-circle placeholders.
- 3D policy: no Blender (not installed), no 3D engine in this rework. Depth comes from baked 3D figurine renders + Flutter `Matrix4` perspective tilt + `CustomPainter`/fragment foil sheen + card-stock layering. Revisit real-time 3D only if the owner explicitly asks and after measuring memory/frame cost on the emulator; record a decision first.

## 7. Verification protocol (emulator evidence)

Run from `tesi/tesi_fitness` unless noted.
- Device: `adb devices` must list `emulator-5554`. If none, start the test AVD (e.g. `& "$env:LOCALAPPDATA\Android\Sdk\emulator\emulator.exe" -avd flutter_emulator` in background; wait for `adb shell getprop sys.boot_completed` = 1). Never rely on limited-resource shortcuts if the device is offline.
- Build/install/launch:
  - `flutter analyze`
  - `flutter test`
  - `flutter build apk --debug`
  - `adb install -r build\app\outputs\flutter-apk\app-debug.apk`
  - `adb shell am start -n com.example.tesi_fitness/.MainActivity`
- Saved test state: emulator profile "Tester" exists in `flutter.tesi_state_v1` (local mode). To test onboarding, `adb shell pm clear com.example.tesi_fitness`, then complete onboarding with nickname "Tester"; never rely on a cleared emulator for other checks without re-seeding. Never use real personal data.
- Screenshots: `adb shell screencap -p /sdcard/qa.png` → `adb pull /sdcard/qa.png docs\rework\screenshots\...` (preferred on Windows PowerShell over binary stdout redirection). Read captures with the image viewer; judging blind is not QA.
- Navigation: use `adb shell uiautomator dump /sdcard/ui.xml` + `adb pull` to find exact bounds when unsure, then `adb shell input tap x y`. Text input: `adb shell input text "Tester"`; confirm keyboard with `adb shell input keyevent 66` (IME done), not `keyevent 4`.
- Dark theme: read `adb shell cmd uimode night` (value `yes`/`no`/`auto`), set with `adb shell cmd uimode night yes` / `no`, restore the recorded value after capture.
- Font scale: read `adb shell settings get system font_scale`, set `adb shell settings put system font_scale 1.3`, restore original value after capture (force-stop/relaunch or wait for config change).
- Reduced motion: check code paths honoring `MediaQuery.disableAnimations`; optionally set `adb shell settings put global animator_duration_scale 0`, verify no loops/blocked controls, restore original (usually `1`).
- Logcat: clear with `adb logcat -c` before a flow; after, scan `adb logcat -d -t 400 | Select-String -Pattern "E/flutter|FATAL EXCEPTION|overflowed|RenderFlex"` (expect no matches).
- `impeccable.cmd` (global path `C:\Users\olivi\.config\opencode\skills\impeccable\scripts\impeccable.cmd`, run from app root): `context` before a phase, `detect --json --changed <relative dart files>` after UI edits.

## 8. Definition of Done (ship)

- Every item in `PROGRESS.md` checked with a linked PASS feedback file; final ship QA ≥ 92/100, zero Blocker/Major.
- All routes launch from a fresh local profile and from the saved "Tester" profile; onboarding → main menu → hub → each game/quiz → game over → back works; quest, stats, competitors, QR scanner open without crash/overflow.
- Local mode works with empty `uid`; no Firebase errors crash the app; debug APK builds clean.
- `flutter analyze` 0 errors; `flutter test` green; `flutter-reviewer` gate clean or findings explicitly deferred with rationale in `PROGRESS.md`.
- Light + dark + font scale 1.3× screenshots for every main route in `docs/rework/screenshots/final/`; logcat clean for the final smoke run.
- No old placeholder art/Thaleah/solid circles; every shipped raster has provenance; design tokens match `DESIGN.md` (update DESIGN.md only if the built system intentionally evolves, and record why).
- Known limitations reported honestly in Italian (e.g., emulator vs real-device performance, QR hardware scan not testable).

## 9. Risk register

- **Generated-image consistency**: separate generations may drift in character/lighting. Mitigate with reference images and regenerating any tier that looks like a different person; accept 3–4 extra generations if needed.
- **Asset cut-out halos**: raw renders keyed imperfectly. Inspect on Carta and Notte; keep a neutral Cartoncino keyline around cut-outs to hide fringes.
- **Flutter raster memory**: six 1024×1280 RGBA images decoded at once can be heavy on low-RAM emulator. Decode only the needed tier/pose per screen where practical (e.g., `Image.asset` with `cacheWidth`), keep raw files out of assets, watch logcat for memory pressure.
- **Long build/emulator cycles**: build/install only at engineer gate and QA; don't rebuild per widget tweak when `flutter analyze` suffices until QA time.
- **Over-scoping**: Phases 0–3 are the product; app icon/splash are polish. If a game screen resists, keep its logic intact and simplify decoration rather than changing rules.
- **Telemetry/design tooling**: Impeccable `concept-seed` wants a telemetry preference and an interactive design round; not needed now that the direction is locked in `DESIGN.md`. The `impeccable detect` command and skills work without that decision.
- **No git**: changes are not versioned. Rely on `PROGRESS.md` and saved screenshots; do not run destructive resets; backup replaced assets before deleting.

## 10. Start here

1. Open the workspace root in OpenCode, select agent **Rework Director** (or run `/rework`).
2. First command: `/rework-screen Phase 0` (or let `/rework` pick it). It will request the figurine + sticker assets, implement tokens/theme/shared widgets, fix the test, capture the baseline and gate it through Visual QA.
3. Then proceed in order: `/rework-screen /main-menu`, `/rework-screen /avatar-setup`, `/rework-screen /challenge`, and so on following `PROGRESS.md`.
