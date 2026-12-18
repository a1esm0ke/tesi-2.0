# Design System: Album dei Campioni

<!-- impeccable:design-md 1 -->
---
name: Album dei Campioni
description: A collectible sticker-album world where every fitness session prints a new figurina.
colors:
  paper: "#F3EAD8"
  paper-deep: "#E7D9BF"
  card: "#FBF5E9"
  ink: "#152238"
  ink-soft: "#44536B"
  azzurro: "#1D4FBF"
  azzurro-deep: "#143A91"
  rosso: "#C9342A"
  rosso-deep: "#A3261F"
  ocra: "#E2A72E"
  verde: "#24745A"
  verde-deep: "#1B5A45"
  notte: "#0E1828"
  notte-surface: "#16243A"
  notte-raised: "#1E304B"
  notte-text: "#F3EAD8"
  notte-text-soft: "#C9D3E3"
  notte-outline: "#7C90AE"
  azzurro-light: "#8FB0FF"
  ocra-light: "#F0BE4A"
  rosso-light: "#FF7A6E"
  verde-light: "#62C99F"
typography:
  display:
    fontFamily: "Anton"
    fontSize: "44sp"
    fontWeight: 400
    lineHeight: 0.98
    letterSpacing: "0.01em"
  headline:
    fontFamily: "Anton"
    fontSize: "28sp"
    fontWeight: 400
    lineHeight: 1.05
    letterSpacing: "0.01em"
  title:
    fontFamily: "Archivo"
    fontSize: "20sp"
    fontWeight: 700
    lineHeight: 1.25
  body:
    fontFamily: "Archivo"
    fontSize: "16sp"
    fontWeight: 500
    lineHeight: 1.45
  body-small:
    fontFamily: "Archivo"
    fontSize: "14sp"
    fontWeight: 500
    lineHeight: 1.45
  label:
    fontFamily: "Archivo"
    fontSize: "14sp"
    fontWeight: 800
    lineHeight: 1.2
    letterSpacing: "0.06em"
  label-small:
    fontFamily: "Archivo"
    fontSize: "11sp"
    fontWeight: 700
    lineHeight: 1.2
    letterSpacing: "0.08em"
rounded:
  sm: "8px"
  md: "14px"
  lg: "20px"
  full: "999px"
spacing:
  xs: "4px"
  sm: "8px"
  md: "12px"
  lg: "16px"
  xl: "20px"
  xxl: "32px"
  section: "40px"
components:
  button-primary:
    backgroundColor: "{colors.azzurro}"
    textColor: "#FFFFFF"
    typography: "{typography.label}"
    rounded: "{rounded.md}"
    height: "52px"
    padding: "16px 20px"
  button-primary-pressed:
    backgroundColor: "{colors.azzurro-deep}"
    textColor: "#FFFFFF"
    rounded: "{rounded.md}"
  button-danger:
    backgroundColor: "{colors.rosso}"
    textColor: "#FFFFFF"
    typography: "{typography.label}"
    rounded: "{rounded.md}"
    height: "52px"
  button-secondary:
    backgroundColor: "{colors.ocra}"
    textColor: "{colors.ink}"
    typography: "{typography.label}"
    rounded: "{rounded.md}"
    height: "52px"
  button-outlined:
    backgroundColor: "{colors.card}"
    textColor: "{colors.ink}"
    typography: "{typography.label}"
    rounded: "{rounded.md}"
    height: "52px"
  figurina-card:
    backgroundColor: "{colors.azzurro}"
    textColor: "#FFFFFF"
    rounded: "{rounded.lg}"
    size: "100% × auto, min 420dp tall on compact"
  sticker-tile:
    backgroundColor: "{colors.card}"
    textColor: "{colors.ink}"
    rounded: "{rounded.md}"
    padding: "16px"
  paper-input:
    backgroundColor: "{colors.card}"
    textColor: "{colors.ink}"
    typography: "{typography.body}"
    rounded: "{rounded.sm}"
    padding: "16px"
  dark-surface:
    backgroundColor: "{colors.notte-surface}"
    textColor: "{colors.notte-text}"
    rounded: "{rounded.lg}"
---

## Overview

**Creative North Star: "L'Album dei Campioni"**

The app is a collectible sticker album for your own fitness. Every session — a quest, a mini-game, a quiz, a stats update — prints something you can see: a score stamp, a new rival sticker, and above all a new **figurina** of your avatar. The player is not looking at a dashboard; they are filling an album, one sticker at a time. The three body tiers are the three print runs of the same character: *Magro* (the rookie card), *Normale* (the full-colour starter), *Grosso* (the foil champion card).

The physical scene is a university student on a break between lectures, holding a phone in one hand in mixed indoor light and daylight, 30–90 seconds per session. The interface therefore reads like printed card stock: warm paper ground, dark ink, flat spot colours, numbered card metadata, die-cut white sticker borders and crisp condensed headlines. It refuses both category defaults: the dark neon fitness dashboard with progress rings and the white Material card grid with green icons.

Three-dimensional finish is used where it makes the collectible feel real, not as a costume: soft-vinyl 3D figurines baked into cut-out renders, and a real-time tilting card with foil sheen in Flutter. The rest of the interface stays flat, fast and legible.

**Key Characteristics:**
- Paper ground (`#F3EAD8`), ink text (`#152238`), four spot inks: azzurro, rosso, ocra, verde.
- Condensed poster display (Anton) over a workhorse grotesque (Archivo); no pixel font anywhere.
- Every card is a physical print artefact: 2dp ink rule, card-stock edge, soft ambient shadow, no glass.
- The hero **FigurinaCard** is the signature component and appears on the main menu, rivals album and game-over reveal.
- Sticker colour is semantic: azzurro = primario/azione, rosso = energia/errore, ocra = celebrazione/foil, verde = riuscita/salute.

## Colors

Two complete schemes. **Edizione diurna** (default) is printed on warm paper; **Edizione notturna** (dark) is the same album under stadium floodlights, not an inverted filter.

### Light — Edizione diurna

- **Carta** (`#F3EAD8`): scaffold ground and paper texture base.
- **Carta scura** (`#E7D9BF`): recesses, card-stock bottom edges, dividers, skeleton blocks.
- **Cartoncino** (`#FBF5E9`): card and sheet surfaces that sit on top of the ground.
- **Inchiostro** (`#152238`): all primary text, icon buttons, borders, game HUD on light grounds. Contrast on Carta 13.33:1, on Cartoncino 14.68:1.
- **Inchiostro morbido** (`#44536B`): secondary text, helper copy, metadata. On Carta 6.52:1, on Cartoncino 7.17:1.
- **Azzurro** (`#1D4FBF`): primary actions, hero card field, active tab indicator. White on Azzurro 7.18:1; Carta on Azzurro 6.01:1. Pressed: **Azzurro profondo** (`#143A91`, white 10.27:1).
- **Rosso** (`#C9342A`): energy, live states, destructive actions, junk-food stickers. White on Rosso 5.24:1. For error text on paper use **Rosso profondo** (`#A3261F`); Rosso on Carta is 4.38:1 and fails AA for normal text.
- **Ocra** (`#E2A72E`): foil, rewards, tier-up celebration. Always paired with Inchiostro text (7.44:1); never use Ocra as text on light grounds (1.79:1 on Carta).
- **Verde** (`#24745A`): success, healthy food, completed checklist marks. White on Verde 5.64:1; Verde as text on Cartoncino 5.20:1, on Carta 4.72:1. Pressed: **Verde profondo** (`#1B5A45`, white 8.09:1).

### Dark — Edizione notturna

- **Notte** (`#0E1828`): scaffold ground.
- **Notte superficie** (`#16243A`): cards and sheets. **Notte rialzata** (`#1E304B`): inputs, pressed layers, sheets over sheets only when unavoidable.
- **Carta notturna** (`#F3EAD8`): primary text on Notte (14.89:1) and on Notte superficie (13.04:1).
- **Carta notturna morbida** (`#C9D3E3`): secondary text (11.79:1 on Notte, 10.32:1 on Notte superficie).
- **Azzurro luce** (`#8FB0FF`), **Ocra luce** (`#F0BE4A`), **Rosso luce** (`#FF7A6E`), **Verde luce** (`#62C99F`): dark-scheme equivalents of the four inks. Use Notte (`#0E1828`) as text/icon colour on all four fills (7.00:1 to 10.31:1).
- **Bordo notte** (`#7C90AE`): interactive outlines and input borders (4.79:1 on Notte superficie). Decorative dividers may use `#33445F`; never use them for controls.

### Material 3 role mapping

| Role | Light | Dark |
| --- | --- | --- |
| `primary` / `onPrimary` | Azzurro / white | Azzurro luce / Notte |
| `secondary` / `onSecondary` | Ocra / Inchiostro | Ocra luce / Notte |
| `tertiary` / `onTertiary` | Rosso / white | Rosso luce / Notte |
| `error` / `onError` | Rosso profondo / white | Rosso luce / Notte |
| `surface` / `onSurface` | Carta / Inchiostro | Notte / Carta notturna |
| `surfaceContainer` / `onSurfaceVariant` | Cartoncino / Inchiostro morbido | Notte superficie / Carta notturna morbida |
| `outline` | Inchiostro morbido | Bordo notte |

**The Ink Owns Text Rule.** On light grounds, body text and outlines are Inchiostro or Inchiostro morbido; coloured inks fill shapes or carry white/ink text only in the verified pairs above. On dark grounds, text is Carta notturna; inks are light equivalents.

**The Spot Ink Rule.** Each surface gets one dominant ink (hero card azzurro, reward ocra, success verde, energy rosso); never four inks competing at equal area in one view. Paper and ink are always the majority.

## Typography

**Display Font:** Anton (OFL), condensed poster grotesque for headlines, scores and tier names. Uppercase only in display roles.  
**Body & UI Font:** Archivo (OFL, static weights 400/500/600/700/800), the workhorse for everything that must be read in a gym or a lecture hall. Numerals in timers and scores use tabular figures (`tnum`).  
The legacy `Thaleah` pixel font is retired and must not be referenced.

### Hierarchy (Material 3 roles, sp units)

- **displayLarge** — Anton 44sp / 0.98 / +0.01em: tier reveal, game-over headline, score on the figurina. Max two lines.
- **displayMedium** — Anton 36sp / 1.0: hero greeting and big game HUD values.
- **headlineLarge** — Anton 28sp / 1.05: screen titles in the app bar and section leads.
- **headlineMedium** — Anton 22sp / 1.1: card titles, quiz question header, sheet titles.
- **titleLarge / titleMedium** — Archivo 700, 20sp / 1.25 and 16sp / 1.3: component headings, dialog titles, list rows.
- **bodyLarge / bodyMedium** — Archivo 500, 16sp / 1.45 and 14sp / 1.45: body copy, helper text, exercise names. Sentence case.
- **labelLarge** — Archivo 800, 14sp / 1.2 / +0.06em, uppercase: buttons and tabs only.
- **labelSmall** — Archivo 700, 11sp / 1.2 / +0.08em, uppercase: card metadata ("N. 001", "EDIZIONE 2026", "FIGURINA"), stamps, thresholds. Never used as a kicker/eyebrow above a heading.

**The One Display Voice Rule.** Anton is for numbers, titles and tier names; never set a paragraph, helper text or form label in Anton. Body measure stays within 38ch on compact.

## Layout

- **Grid:** 4dp base unit; screen margins 20dp compact, 32dp medium, centered content max width 560dp on medium/expanded (tablets and foldables never stretch a phone column edge-to-edge).
- **Vertical rhythm:** after app bar 16dp; between sections 32–40dp; inside a sheet 12–16dp; labels sit 8dp from their field.
- **Main menu composition (bento, not equal cards):** compact header, hero FigurinaCard full-width in a 3:4 frame (about 40–46% of viewport height), ProgressStrip directly below, then: one wide Quest sticker (full width, azzurro); a row with a large square Minigiochi sticker (rosso) beside a stacked column of Quiz (ocra) and Competitor (verde); and a bottom row of two slim strips, Statistiche and QR Scanner (cartoncino with ink border). Never equal card grids; every tile keeps a distinct size, ink field and illustration.
- **Touch geometry:** every target is at least 48×48dp with 8dp separation; primary buttons 52dp tall, full width in sheets and dialogs.
- **Edge-to-edge:** honor status bar, navigation bar, cutout and IME insets; scrollable screens keep the primary action reachable above the keyboard. Game arenas lock portrait and reserve safe zones.
- **Breakpoints:** compact `<600dp`, medium `600–839dp`, expanded `≥840dp`. Medium/expanded may split the menu into a two-column album spread (figurina left, missions right); phone layout is the source of truth.

## Elevation & Depth

Depth is **card stock on paper**, not floating glass. A sheet is a crisp printed piece with thickness: 1–2dp ink border, a 2dp paper-deep bottom edge, and a short soft ambient shadow. Tonal layering is Carta → Cartoncino; dark scheme is Notte → Notte superficie → Notte rialzata.

- **Sheet shadow (light):** `0 2px 0 #E7D9BF, 0 8px 18px rgba(21, 34, 56, 0.14)` — use only on figurina cards and primary sheets.
- **Sticker lift (light):** `0 1px 0 #E7D9BF, 0 3px 8px rgba(21, 34, 56, 0.16)` — navigation stickers and die-cut props.
- **Sheet shadow (dark):** `0 2px 0 #0A1220, 0 8px 18px rgba(0, 0, 0, 0.35)`.
- **Pressed:** translate content 1dp down, swap fill to the `-deep` / dark text colour; no shadow change alone.
- **Foil:** an authored linear sweep (paper-white at 28% opacity) clipped to the card, run only on reveal/tier-up or while the hero card is tilted. Not a permanent loop.
- **No glass, no backdrop blur, no zero-offset coloured halos, no hard 4px-offset neobrutalist shadows.**

## Shapes

- **Radius:** 8dp (`sm`) inputs and small stamps; 14dp (`md`) buttons, tiles, dialogs; 20dp (`lg`) figurina cards and sheets; full for chips and tier badges.
- **Borders:** 2dp Inchiostro on cards, tiles and buttons in light; 2dp Carta notturna at 22% or Bordo notte on dark surfaces, with Bordo notte on interactive controls. Never use a one-sided accent bar.
- **Die-cut sticker contour:** die-cut props (food, exercise stickers, nav icons) get a 3dp Cartoncino outer stroke plus 1dp Inchiostro keyline. This is the one signature clip shape; do not mask photos with geometric shapes.
- **FigurinaCard silhouette:** 20dp radius, 2.5dp ink frame, inner 1dp cream keyline, figurine breaking slightly above the top frame; edition number and tier badge live on the card, not as floating labels.

## Components

- **FigurinaCard** — the signature. Variants `hero` (menu), `compact` (rivals, progress), `reveal` (game over). Background: Azzurro field with halftone dots and radial print rays; figurine render centered (3D vinyl look, die-cut cream keyline); bottom plate Cartoncino with player name (Anton 24sp), tier badge, score strip; top-right edition tab "N. 001". Tier treatments: Magro = clean azzurro field; Normale = azzurro + ocra rays; Grosso = azzurro→ocra foil bands with animated sheen and embossed border. The card can tilt ±6° under finger drag with perspective (Matrix4) and foil parallax; disabled when animations are off. Semantics: one node reading "Figurina di {nome}, livello {tier}, {punti} punti".
- **StickerButton** — Material button themed as a die-cut label: 52dp tall, 14dp radius, 2dp ink border, 2dp bottom edge, Archivo 800 uppercase 14sp, 0.06em. Variants: primary (Azzurro + white), secondary (Ocra + Inchiostro), outlined (Cartoncino + Inchiostro + 2dp border), danger (Rosso + white), text (Inchiostro, no fill, 48dp target). Disabled: 38% opacity with still-legible text, no press shift. Loading: inline 18dp spinner replaces leading icon, label stays.
- **StickerTile** — navigation sticker for the bento menu. Each has its own ink field (Quest azzurro, Minigiochi rosso, Quiz ocra, Competitor verde, Statistiche Cartoncino with ink border), an authored die-cut illustration 72–120dp, Anton uppercase title, one line of Archivo 500 description, optional numeric state chip. No nested cards. States: default, pressed, disabled/cooldown with StampBadge and explicit text.
- **BustinaPack** — sealed foil pack card for mini-games and quiz in the Sfide hub. Available: full-colour foil-striped wrapper, pack art, reward line, "Apri" cue. Cooldown: wrapper desaturated to Carta scura with 2dp ink outline, a rotated StampBadge reading the remaining time, plus plain body text ("Disponibile tra 18h 20m"). Never communicate cooldown by colour alone.
- **ProgressStrip** — horizontal segmented strip from 0 to the next tier, tick labels at 100 and 500, current score pin with tabular Archivo 700. Not a ring, not a sparkline, not a soft-shadowed rounded rectangle standing in for content. Semantics: progress bar value + text "320 di 500 punti per Grosso".
- **StampBadge** — rectangular ink stamp with 2dp border, 8dp radius, labelSmall uppercase, optional rotation −3°; carries cooldown, "NUOVO", "COMPLETATO", "APPROVATO". Always real text, never an icon alone.
- **PaperInput** — Material TextFormField themed on Cartoncino/Carta notturna: 56dp min height, 8dp radius, 1.5dp Inchiostro morbido/Bordo notte border, 2dp focus border in Azzurro/Azzurro luce plus floating label; error = Rosso profondo/Rosso luce border + icon + message below; helper text bodyMedium Inchiostro morbido. Numeric fields use numeric keyboards and suffix units.
- **App bar & tabs** — Material 3 AppBar with paper ground (light) or Notte (dark), no elevation, Anton headline title, 48dp leading icon; TabBar with 2dp ink indicator, Archivo 800 14sp labels and badge counts as plain text. Back always routes through Material back and system predictive Back.
- **Sheets & dialogs** — rounded-top 20dp Cartoncino/Notte superficie sheets for pickers, confirmations and exercise details; scrim Inchiostro at 45%; drag handle 4×32dp Carta scura/Bordo notte. No nested cards inside sheets.
- **Snackbars** — floating 14dp radius, 2dp border, Cartoncino/Notte rialzata fill with Inchiostro/Carta notturna text, leading state icon; action label in azzurro/azzurro luce.
- **Game HUD & arenas** — full-bleed ink fields (push-up: Azzurro; food catch: Carta ground with Azzurro sky band and Cartoncino table), scoreboard strip with Anton figures (tabular), pause/close as 48dp die-cut icon buttons, no decorative glass. Healthy vs junk food distinguished by icon shape and label, not hue alone.
- **Signature moment — "La figurina esce dalla bustina"** — on game over/tier-up: the pack scales to 0.94 and tears along a zig-zag clip (180ms), the new FigurinaCard rises out with a 4° settle and foil sweep (420ms, easeOutCubic), score delta counts up (600ms), confetti are 6–10 paper sticker bits (not infinite particles). Under reduced motion, crossfade pack → card in 150ms with no confetti, no tilt, no loop.
- **Motion grammar** — one authored moment per flow; everything else is purposeful: press (100ms, 1dp shift), page/tab transition (200ms fade-through), count-up (600ms), card tilt (follows finger, springs back 200ms). Easing: `Cubic(0.2, 0, 0, 1)` for enter, `Curves.easeOutCubic` for settle. Never animate text gradients, never loop shimmer, never block scrolling with tilt.

## Do's and Don'ts

### Do:
- **Do** keep material structure, navigation, dialogs, inputs and system Back Material 3-correct; the album world enters through colour, type, shape, illustration and motion.
- **Do** use Carta `#F3EAD8` grounds with Cartoncino `#FBF5E9` sheets in light, and Notte `#0E1828` with Notte superficie `#16243A` in dark; pair every fill with the verified text colour listed under Colors.
- **Do** keep every touch target at least 48×48dp, primary buttons 52dp, and test font scale 1.3× plus dark mode on every screen.
- **Do** write Italian UI copy in sentence case for body and titles, uppercase only for display/labels; buttons name the action ("Apri la bustina", "Carica video", "Salva statistiche").
- **Do** show cooldown and locked states with StampBadge text plus plain-language remaining time, and give every screen explicit empty/loading/error/retry states.
- **Do** use the authored 3D figurine renders (cut-out alpha PNG with die-cut keyline) and the live Flutter card tilt/foil for hero moments; label synthetic demo competitors as examples.
- **Do** present tiers Magro / Normale / Grosso as three print runs of a champion — growing presence, stance and kit — never as a body-shaming caricature.

### Don't:
- **Don't** ship the old look: Thaleah pixel font, `#2D6A4F` green-on-white Material cards, solid-circle avatars, or `Icons.*` tiles as the main visual.
- **Don't** use gradient text, decorative glass/blur, one-sided accent bars, hard offset shadows outside this print world's card-stock edge, or halo glows.
- **Don't** use ring/gauge progress, sparkline-like decoration, nested cards, or an eyebrow/kicker label above any heading.
- **Don't** use emoji, Unicode symbols or text glyphs as icons; use Material Icons (one family/weight per context) or authored die-cut SVG props.
- **Don't** put Ocra text on light grounds, Rosso text on Carta, white text on Ocra/Verde fills, or lower-contrast greys; check against the verified pairs.
- **Don't** add a 3D engine, heavy animation package, or new dependency for visual effect without an explicit decision in `docs/rework/PROGRESS.md`; baked renders + Flutter transforms are the default.
- **Don't** add network/Firebase requirements to the local-first loop, change score rules, tier thresholds (`100` / `500`), cooldown durations (24h minigame, 7d quiz), or routes without product approval.
- **Don't** edit the stale duplicate project at the workspace root `lib/`; the only app root is `tesi/tesi_fitness/`.
