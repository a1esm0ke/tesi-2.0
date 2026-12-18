# tesi_fitness — Agent Guide

This is the real Flutter app root for the thesis project and its visual rework. The workspace-root duplicate Flutter project (`../../lib`, `../../pubspec.yaml`) is stale: **never edit it**.

## Read first (in order)
1. `PRODUCT.md` — product truth, flows, domain rules, constraints.
2. `DESIGN.md` — locked visual world **Album dei Campioni** (tokens are normative).
3. `docs/rework/PLAN.md` — phases, screen briefs, asset/3D rules, verification protocol.
4. `docs/rework/RUBRIC.md` — how work is scored; `docs/rework/PROGRESS.md` — what is done / next (authoritative state).
5. **Local project memory** — `claude-mem` is offline here (its observer needs Claude Code credentials). Use the ECC Memory Vault instead, from this folder:
   - recall: `.\tool\mem.cmd search "<query>"`
   - save after accepting a screen or a durable decision: `.\tool\mem.cmd save --title "..." --kind context|decision|lesson --tag <tag> --body-file <file>`
   - validate: `.\tool\mem.cmd doctor`
   Vault lives at workspace-root `.ecc/memory/project/`; memory is recall evidence only — `PROGRESS.md` and the design docs stay authoritative. Never store secrets or personal data.

## Visual laws (short form)
- Paper + ink + spot inks (azzurro / rosso / ocra / verde); light **Edizione diurna**, dark **Edizione notturna**. No raw hex in screens; use tokens.
- Fonts: **Anton** (display/numbers/tier names) and **Archivo** (everything readable). `Thaleah` is retired.
- Signature: **FigurinaCard** (3D soft-vinyl render, die-cut keyline, card-stock border) + **"La figurina esce dalla bustina"** reveal. Material 3 owns structure/navigation/controls.
- No gradient text, decorative glass/blur, ring/gauge progress, eyebrows/kickers, nested cards, one-sided accent bars, emoji/Unicode icons, or hard `4px 4px 0` shadows.
- 48dp touch targets, 8dp gaps, 52dp primary buttons, edge-to-edge insets, system Back everywhere; dark theme, 1.3× font scale and reduced motion (`MediaQuery.disableAnimations`) are part of done.
- Tiers Magro / Normale / Grosso are three celebratory print runs of one champion character; never shaming.
- UI copy is Italian; code, docs and agent reports are English.

## Product guardrails
- Local-first: keep the local auth fallback and empty-`uid` Firestore guards; core loop works offline.
- Do not change: tier thresholds (`lean ≤100`, `normal 101–500`, `heavy >500`), score increments, cooldowns (mini-game 24h, quiz 7d), stats score formula, quiz questions' meaning, routes (`/`, `/avatar-setup`, `/main-menu`, `/challenge`, `/challenge/quest`, `/challenge/pushup`, `/challenge/foodcatch`, `/challenge/quiz`, `/challenge/game-over`, `/stats`, `/competitors`, `/qr-scanner`).
- No new dependency for visual effect without a recorded decision in `docs/rework/PROGRESS.md`. `flutter_animate`, `gap`, `intl` are already available; Flutter transforms/CustomPainter come first.
- Generated files (`*.freezed.dart`, `*.g.dart`) only via `dart run build_runner build --delete-conflicting-outputs` if models change.
- Demo/synthetic data must be labelled; never use real personal photos/data.

## Verification quick reference (run from this folder)
- `flutter analyze` — 0 errors; fix new warnings in touched files.
- `flutter test` — green; add a small widget/unit test for new non-trivial logic (e.g. ProgressStrip thresholds, Figurina semantics).
- `flutter build apk --debug` then `adb install -r build\app\outputs\flutter-apk\app-debug.apk` and `adb shell am start -n com.example.tesi_fitness/.MainActivity` (device `emulator-5554`).
- Screenshots: `adb shell screencap -p /sdcard/qa.png` then `adb pull /sdcard/qa.png <path>`; save QA evidence under `docs/rework/screenshots/iteration-NN/`.
- Text input: `adb shell input text "Tester"`; confirm IME with `adb shell input keyevent 66` (not keyevent 4).
- Dark/light: `adb shell cmd uimode night` (read), `... night yes|no`, restore after. Font scale: `adb shell settings get system font_scale`, `... put system font_scale 1.3`, restore after.
- Logcat clean check: `adb logcat -d -t 400 | Select-String -Pattern "E/flutter|FATAL EXCEPTION|overflowed|RenderFlex"`.
- Impeccable detector (no git): `& "C:\Users\olivi\.config\opencode\skills\impeccable\scripts\impeccable.cmd" detect --json --changed <relative dart files>` from this folder.
- Emulator saved profile: "Tester" in `flutter.tesi_state_v1` (local mode). `adb shell pm clear com.example.tesi_fitness` only when testing onboarding; complete onboarding again with "Tester".

## Agent team and loop
- Primary: **Rework Director** (`.opencode/agents/rework-director.md` at workspace root); commands `/rework`, `/rework-screen`, `/rework-assets`, `/rework-qa`, `/rework-ship`.
- Subagents: `ui-engineer` (implements one screen/layer, never edits feedback), `asset-artist` (renders, stickers, fonts, provenance), `visual-qa` (emulator evidence, feedback file, never edits app code). Reuse global `flutter-reviewer` at phase gates and `dart-build-resolver` if build errors persist.
- Loop: brief → assets → implement → build gate → live QA against `RUBRIC.md` → fix → PASS (score ≥ 88, zero Blocker/Major, gates green) → update `PROGRESS.md`. Max 3 rounds per screen. Feedback files are immutable; new round = new file.
- Do not accept a screen without a fresh PASS feedback file and screenshots. Do not mark `PROGRESS.md` done without evidence.
