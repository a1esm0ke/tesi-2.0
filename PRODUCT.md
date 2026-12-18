# Product

<!-- impeccable:product-schema 1 -->

## Platform

android

## Users

Inferred from the repository and the owner's brief (confirm with the owner):
- Primary: Italian-speaking young adults (roughly 18–30, university / early-work age) who train at home or at the gym and want a light, game-like push to keep moving.
- Secondary: classmates, gym friends and thesis reviewers who scan each other's QR code to add a "competitor" and compare scores.
- Usage scene: a phone in portrait, used between sets or on a break; short 30–90 second sessions; mixed indoor light; one-handed use; often offline or on flaky campus Wi-Fi.

## Product Purpose

`tesi_fitness` (working package name; no consumer brand name is fixed) is a fitness-gamification university thesis app that turns real exercise and fitness knowledge into one score and a visibly evolving avatar.
- The player creates a profile (nickname, optional photo), then earns points from three loops: a weekly quest of bodyweight exercises, a daily mini-game, and a weekly fitness quiz.
- The total score promotes the avatar through three body tiers (Magro / Normale / Grosso; thresholds 100 and 500 points).
- Success means a first-time player understands the loop from one screen, finishes a session in under a minute, and sees the avatar, score and rivals progress in a way worth returning for.

## Positioning

One avatar that grows with real effort: exercise, mini-games, quiz and body stats all feed the same total score, and the character changes body tier as the player progresses. Rivals are added by QR scan, making competition local and social instead of a global leaderboard. The loop is local-first, so it works even when Firebase/auth is unavailable.

## Operating Context

- Android phone, portrait (verified on a 1080×1920 emulator at 420 dpi). Flutter app.
- All UI copy is Italian; code, models and docs are English.
- Local-first storage: the profile is a JSON blob in `SharedPreferences` (key `flutter.tesi_state_v1`); cooldown timestamps and scanned competitor IDs live in the same store.
- Firebase anonymous auth + Firestore + Cloudinary upload are optional sync paths. In the current dev environment anonymous auth returns `CONFIGURATION_NOT_FOUND`, so the app runs with `userId == ""` and Firestore calls are no-ops.
- Verification loop used so far: `flutter build apk --debug`, `adb install -r`, `adb shell am start`, adb input + screenshots + logcat on `emulator-5554`.

## Capabilities and Constraints

Screens (routes in `lib/routing/app_router.dart`; `/challenge` has nested children):
- `/` AuthWrapper: splash → onboarding or main menu.
- `/avatar-setup`: nickname (validated) + optional photo picker (Cloudinary upload) → saves profile → main menu.
- `/main-menu`: greeting, evolving avatar with tier badge, progress to next tier, total score, navigation tiles (Quest Settimanale, Minigiochi, Quiz, Competitor, Statistiche).
- `/challenge`: hub with three tabs (Quest, Minigiochi, Quiz) and cooldown timers (mini-game 24 h, quiz 7 days).
- `/challenge/quest`: weekly checklist of ten bodyweight exercises (push-up, squat, plank, burpee, mountain climber, jumping jacks, lunges, sit-ups, tricep dips, wall sit) with video upload per exercise, checkmarks and rival/approval data from Firestore when signed in.
- `/challenge/pushup`: "Push-Up Challenge" — tap a moving button 15 times in 30 seconds.
- `/challenge/foodcatch`: "Food Catch" — catch healthy food, avoid junk food, 60 seconds.
- `/challenge/quiz`: Easy / Normal / Hard fitness quiz; a full score adds 1 / 2 / 3 points and starts a 7-day cooldown.
- `/challenge/game-over`: result, score delta, tier-upgrade reveal (old vs new avatar).
- `/stats`: physical stats form (height, weight, age, basal metabolism, training days/week, body fat %) → stats score.
- `/qr-scanner` and `/competitors`: scan a QR code to add a competitor; list with avatars and scores.

Fixed domain rules to preserve:
- `BodyTier`: `lean` (≤100 pts, "Magro"), `normal` (101–500, "Normale"), `heavy` (>500, "Grosso").
- Game/quiz results increment `totalScore`; cooldowns are ISO timestamps; stats score is computed by `ScoreEngine.calcStatsScore`.
- Local mode must keep working offline: never introduce a hard network/Firebase dependency for the core loop.

Technical constraints:
- Flutter, Riverpod 2.5, go_router 14, Freezed 2, flutter_animate 4.5, shared_preferences, image_picker, mobile_scanner, cached_network_image, video_player, Firebase (core/auth/firestore). Dart SDK ≥3.3 <4.0 (local toolchain 3.11.1).
- No git repository in this workspace and no CI. `test/widget_test.dart` is currently broken (missing `SharedPreferences` override).
- Asset reality: avatar PNGs are tiny solid-color placeholders (~350–770 B); exercise/food art exists only as minimal 223-byte SVG placeholders while code references `.png`; `Image.asset` calls rely on `errorBuilder` fallbacks.
- Typography: the Thaleah pixel font (10 KB) is applied globally, including body copy, and is hard to read at small sizes. The rework may replace it.
- No release pipeline: the visual rework must leave the debug build installable and runnable (`flutter build apk --debug`).

## Brand Commitments

- Language: Italian UI copy. Keep product wording that is true (e.g. "Sfide", "Quest Settimanale", "Minigiochi", "Competitor", tier names); fix mistakes only where verified.
- Name: `tesi_fitness` is the package/project name; no final consumer brand name or logo exists yet — open decision.
- Core identity: the evolving avatar and the three body tiers (Magro / Normale / Grosso) are the product's signature and must stay visible in any rework.
- Legacy look: the current pixel-game shell (Thaleah font, green `#2D6A4F` + gold `#E9C46A`, Material icon tiles, white cards) is placeholder styling, not a binding brand. The owner's brief for this round is "rework grafico totale, anche 3D se serve, rendilo bellissimo" — a full visual redesign is explicitly authorized.

## Evidence on Hand

- Source: `tesi/tesi_fitness/lib/**` (37 Dart files), `pubspec.yaml`, `assets/` (fonts + placeholder images).
- Emulator screenshots from the last pass: `C:\Users\olivi\AppData\Local\Temp\tesi_flow1..7.png` (onboarding, main menu, challenge hub).
- No real user photos, testimonials, analytics, brand assets or performance data exist. Any demonstration content created for the rework must be labeled synthetic.

## Product Principles

1. **The avatar is the reward.** Every loop ends in visible progress on the character and the score.
2. **Real effort, playful delivery.** Bodyweight exercise and fitness knowledge are the content; games are the wrapper, never a substitute.
3. **One-glance, one-minute sessions.** A session fits between sets: clear hierarchy, big targets, no reading required.
4. **Local-first resilience.** The core loop never blocks on network or auth.
5. **Italian, specific and honest.** Copy names the actual action and result; no invented claims or fake data.

## Accessibility & Inclusion

- Android Material 3 governs structure, navigation and controls; brand expression lives in theming, type, shape, illustration and motion.
- WCAG 2.2 AA contrast: 4.5:1 for body text, 3:1 for large text and UI components.
- Touch targets at least 48×48 dp with spacing; support system font scaling (test at 1.3×), dark mode and reduced motion.
- Body-tier presentation stays celebratory and neutral; never use shaming language about bodies.
