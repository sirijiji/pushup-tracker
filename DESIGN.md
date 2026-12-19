---
name: Push-up Tracker
description: A hands-free push-up tracker with a members' club palette of midnight navy, aged brass, and warm paper.
colors:
  brass: "#B8963E"
  brass-light: "#D4B86A"
  brass-deep: "#9A7B2E"
  navy-panel: "#1F3A5F"
  navy-raised: "#35547F"
  navy-deep: "#14294A"
  navy-foreground: "#8FA3C9"
  night-bg: "#0A0F1E"
  night-bg-start: "#0F172A"
  night-surface: "#16213A"
  night-surface-raised: "#1E2B48"
  night-surface-high: "#27365A"
  card: "#131B2E"
  card-raised: "#1A2440"
  paper: "#F5F1E8"
  paper-dim: "#A6B0C4"
  paper-muted: "#8B96AA"
  hairline: "#1E2B48"
  success: "#7A9E8F"
  warning: "#C9A227"
  error: "#D47A7A"
  info: "#7A8FB8"
typography:
  display-lg:
    fontFamily: "Inter"
    fontSize: "72px"
    fontWeight: 900
    lineHeight: 1
    letterSpacing: "-3px"
  display-md:
    fontFamily: "Inter"
    fontSize: "48px"
    fontWeight: 800
    lineHeight: 1.1
    letterSpacing: "-2px"
  display-sm:
    fontFamily: "Inter"
    fontSize: "36px"
    fontWeight: 700
    lineHeight: 1.1
    letterSpacing: "-1px"
  headline-lg:
    fontFamily: "Inter"
    fontSize: "28px"
    fontWeight: 700
    lineHeight: 1.2
    letterSpacing: "-0.6px"
  headline-sm:
    fontFamily: "Inter"
    fontSize: "20px"
    fontWeight: 600
    lineHeight: 1.3
    letterSpacing: "-0.3px"
  title-lg:
    fontFamily: "Inter"
    fontSize: "18px"
    fontWeight: 600
    lineHeight: 1.3
    letterSpacing: "-0.2px"
  title-md:
    fontFamily: "Inter"
    fontSize: "15px"
    fontWeight: 500
    lineHeight: 1.4
  body-lg:
    fontFamily: "Inter"
    fontSize: "16px"
    fontWeight: 400
    lineHeight: 1.5
  body-md:
    fontFamily: "Inter"
    fontSize: "14px"
    fontWeight: 400
    lineHeight: 1.5
  body-sm:
    fontFamily: "Inter"
    fontSize: "12px"
    fontWeight: 400
    lineHeight: 1.5
  label-lg:
    fontFamily: "Inter"
    fontSize: "13px"
    fontWeight: 600
    letterSpacing: "0.5px"
  label-md:
    fontFamily: "Inter"
    fontSize: "11px"
    fontWeight: 600
    letterSpacing: "0.5px"
rounded:
  sm: "12px"
  md: "16px"
  lg: "20px"
  xl: "24px"
  pill: "999px"
spacing:
  xs: "4px"
  sm: "8px"
  md: "12px"
  lg: "16px"
  xl: "20px"
  xxl: "24px"
  xxxl: "32px"
  section: "40px"
components:
  button-primary:
    backgroundColor: "{colors.brass}"
    textColor: "{colors.night-bg}"
    typography: "{typography.label-lg}"
    rounded: "{rounded.md}"
    padding: "16px 24px"
  button-secondary:
    backgroundColor: "{colors.card}"
    textColor: "{colors.paper}"
    typography: "{typography.label-lg}"
    rounded: "{rounded.md}"
    padding: "14px 16px"
  button-text:
    backgroundColor: "transparent"
    textColor: "{colors.brass}"
    typography: "{typography.label-lg}"
    rounded: "{rounded.sm}"
    height: "48px"
  hero-panel:
    backgroundColor: "{colors.navy-panel}"
    textColor: "{colors.paper}"
    rounded: "{rounded.xl}"
    padding: "40px 24px"
  card-glass:
    backgroundColor: "{colors.card}"
    textColor: "{colors.paper}"
    rounded: "{rounded.lg}"
    padding: "20px"
  card-raised:
    backgroundColor: "{colors.card-raised}"
    textColor: "{colors.paper}"
    rounded: "{rounded.lg}"
  input:
    backgroundColor: "{colors.night-surface-raised}"
    textColor: "{colors.paper}"
    typography: "{typography.body-md}"
    rounded: "{rounded.md}"
    padding: "14px 16px"
  chip:
    backgroundColor: "{colors.night-surface-raised}"
    textColor: "{colors.paper}"
    typography: "{typography.label-md}"
    rounded: "{rounded.sm}"
    padding: "6px 10px"
  nav-icon-button:
    backgroundColor: "{colors.night-surface-raised}"
    textColor: "{colors.paper-dim}"
    rounded: "{rounded.sm}"
    size: "48px"
  rep-counter:
    backgroundColor: "{colors.night-surface}"
    textColor: "{colors.paper}"
    typography: "{typography.display-lg}"
    rounded: "{rounded.pill}"
    size: "280px"
---

# Design System: Push-up Tracker

## Overview

**Creative North Star: "The Members' Club"**

The app should feel like a members' club before opening: dark paneled surfaces, brass fittings, warm paper text, and no one raising their voice. The room is quiet so the one action that matters can be lit. That is the operating principle behind every screen: midnight navy holds the field, aged brass marks what you can act on, and nothing decorative competes with the count.

Density is moderate and deliberate. Home carries a greeting, one hero count with inline goal editing, a four-up neutral stat row, three quick actions, and four destinations, but the 28-32px section rhythm and the flat glass cards keep it legible. The workout screen strips down to a 280px circle and a three-button control row; on tall portrait screens it adds one quiet frameless push-up band above the circle, while landscape and short portrait screens omit the band so the count stays dominant. Charts and calendars stay matte: no gridlines fighting the data, no bright categorical colors.

The type is one family doing all the work. Display sizes are set heavy and tight, as if engraved; labels are small, letterspaced, and uppercase when they label a section. The result should read hushed, disciplined, and premium, never like a neon gym, a confetti streak animation, or default Material blue.

**Key Characteristics:**
- Midnight navy as the room; aged brass as the light.
- Flat panels with 1px hairline borders; glow reserved for the hero and the primary action.
- Warm paper text, never pure white except on navy fills.
- One bundled family (Inter) with a tight, heavy display voice.
- Generous 16-24px corners and 48dp touch targets.
- The count is the largest thing on the screen.

## Colors

Aged brass on midnight navy: two warm accents over cool, near-black surfaces, with warm paper for text.

### Primary
- **Aged Brass** (#B8963E): the action and progress color. Primary filled buttons, active tabs and chips, progress fills, "live" indicators, chart strokes, and the accent half of the hero gradient.
- **Polished Brass** (#D4B86A): the light end of brass gradients and the accent glow. Never body text.
- **Burnished Brass** (#9A7B2E): the dark end for gradient stops and pressed depth.

### Secondary
- **Midnight Panel** (#1F3A5F): hero and primary gradient fills. Decorative only; it measures 1.49:1 against the card, so it must never carry text or icons.
- **Raised Midnight** (#35547F): the lighter stop of the primary gradient.
- **Deep Midnight** (#14294A): the darkest stop, used for pressed or inset navy fills.
- **Blue Paper** (#8FA3C9): the readable member of the navy family; stat values and secondary icons.

### Neutral
- **Night** (#0A0F1E): the app background, with a vertical **Night Start** (#0F172A) to **Night End** (#0A0F1E) gradient behind every screen.
- **Night Surface** (#16213A): the rep-counter disc and bottom sheets.
- **Night Surface Raised** (#1E2B48): input fields, icon-button backgrounds, chips, progress tracks, dividers.
- **Night Surface High** (#27365A): outlined-button borders and the highest tonal step.
- **Card** (#131B2E): the default card and glass surface.
- **Card Raised** (#1A2440): elevated cards and completed-set chips.
- **Warm Paper** (#F5F1E8): primary text.
- **Dim Paper** (#A6B0C4): secondary text and labels.
- **Muted Paper** (#8B96AA): tertiary labels, timestamps, disabled-adjacent text.
- **Hairline** (#1E2B48): 1px borders and dividers.

### Semantic
- **Sage Success** (#7A9E8F): goals met, completed sets, saved confirmations.
- **Brass Warning** (#C9A227): streaks, sensor-unavailable notices, caution.
- **Rose Error** (#D47A7A): destructive actions and validation errors.
- **Slate Info** (#7A8FB8): neutral data series and informational icons.

### Named Rules
**The Brass Is For Action Rule.** Brass appears only where the user can act or where progress is measured. It should cover no more than about a tenth of any screen; its rarity is what makes the gold action read.

**The Paper By Default Rule.** Ordinary numbers, labels, and secondary metrics use warm paper or the dim/muted paper tones. Never assign a different hue to each stat or preset card; brass marks progress or selection, sage marks goal completion, and rose marks errors or destructive actions.

**The Midnight Is Not Ink Rule.** `navy-panel`, `navy-raised`, and `navy-deep` are fills, never text or icon colors on dark surfaces. Use `brass`, `paper`, or `navy-foreground` when something must be read.

**The Warm Paper Rule.** Text uses `paper`, `paper-dim`, or `paper-muted`. Pure white is permitted only inside the navy hero and on brass-filled buttons, where the fill supplies the contrast.

## Typography

**Display Font:** Inter (bundled Regular, Medium, SemiBold, Bold)
**Body Font:** Inter (same family)
**Label Font:** Inter, small and letterspaced

**Character:** One family carrying the whole app, so hierarchy comes from size, weight, and tracking rather than from a pairing. Display numerals are heavy and tight, as if struck into a plaque; labels are small, wide-tracked, and often uppercase, like a brass plate under a fixture.

### Hierarchy
- **Display** (900, 72px, 1.0, -3px): the hero daily count and the rep-circle total. Always inside a `FittedBox` and clamped to 1.3-1.35 text scale so it never overflows its disc.
- **Display Small** (700, 36px, 1.1, -1px): rest-timer numerals and large countdowns.
- **Headline** (700, 28px, 1.2, -0.6px): screen greetings. The Home "Time to push" line uses 800. Never used for body copy.
- **Title Large** (600, 18px, 1.3, -0.2px): card and screen titles.
- **Title Medium** (500, 15px, 1.4): supporting titles in a dimmer paper tone.
- **Body** (400, 14-16px, 1.5): descriptions, list content, empty states. Body sits at 14px on cards and 16px in reading contexts.
- **Label** (600, 11-13px, 0.5px): stat captions, chips, button text. Section eyebrows are 12px, 600, 1.5px tracking, uppercase.

### Named Rules
**The Tight Display Rule.** Every display size above 28px gets negative tracking (-0.6 to -3px) and a line height near 1.0-1.2. Display text is never set at default tracking; looseness breaks the engraved voice.

**The Small Caps Rule.** Section labels and eyebrows are uppercase with 1.5px tracking. Do not use them for sentences or multi-line text.

## Layout

Phone-first. Every screen wraps its content in `ContentWidth`: 760px max on Home, 720px on secondary screens, 600px in the workout. That keeps tablet and large-window line lengths in check instead of stretching a phone layout.

- **Screen padding:** 20-24px horizontal. Home uses 24px; secondary screens use 20px inside cards and 24px at the scroll edge.
- **Vertical rhythm:** 28px between Home sections, 32px before section headers, 40px inside the hero. Cards use 16-20px internal padding.
- **Stat rows:** four equal columns with 10-12px gaps; above 1.3 text scale they drop to two columns per row. Values use `FittedBox` so they shrink before they clip.
- **Lists:** 8-12px between rows; list rows are 44-48px tall with a 44px leading date block.
- **Safe areas:** every screen wraps in `SafeArea`; the background gradient fills behind the system bars.
- **Touch targets:** 48dp minimum for icon buttons, text buttons, and control rows.

## Elevation & Depth

Flat panels, light only on action. Cards are matte and flat at rest, separated by 1px hairline borders and tonal surface steps rather than by shadow. Depth is reserved for the two places that ask for action: the hero counter and the primary gold button. Their glow is warm, diffuse, and static; nothing pulses except the live sensor ring, and that pulse stops when animations are disabled.

### Shadow Vocabulary
- **Card Shadow** (`0 4px 24px rgba(0,0,0,0.08)`): elevated cards only; barely visible, it separates rather than lifts.
- **Subtle Shadow** (`0 2px 16px rgba(0,0,0,0.04)`): the quietest separation, for one-off floating panels.
- **Gold Glow** (`0 0 32px rgba(184,150,62,0.13)`): under the hero panel when the goal is reached.
- **Accent Glow** (`0 0 24px rgba(184,150,62,0.13)`): under the gold primary button and the accent-filled "Start workout" surface.

### Named Rules
**The Lit Action Rule.** If it glows, it can be tapped or it is the hero. Decorative cards never carry a shadow; add a hairline border instead.

## Shapes

Gently tailored rectangles. Corners run 12px for chips and small tiles, 16px for buttons and inputs, 20px for cards, and 24px for the hero and dialogs. Secondary actions and status badges use a full pill (999px). The rep counter is the one true circle (280px disc with a 260px progress arc), and the date block on Home is a 44px rounded square (12px).

- **Borders:** 1px at 6-15% warm-paper or semantic alpha. Never a hard 2px outline.
- **Progress:** 3-8px tracks with fully rounded ends; the hero track is 5px, list rows 3px, the counter arc 8px.
- **Icon pills:** 10px radius behind a 16-20px icon, tinted with the icon color at 12% alpha.

## Components

Restrained and tactile: matte surfaces, quiet edges, one brass action per screen, and press feedback on anything tappable.

### Data Summaries
- **No stat-card strips by default.** Secondary screens use inline metrics next to the content they summarize: Progress pairs large `TOTAL` and `DAILY AVG` figures with a `Best day`/`Streak` line above the chart; Body Weight pairs `LATEST` weight with `TODAY` reps and estimated kg lifted above the chart.
- **Neutral numbers.** Summary values use paper, with dim-paper uppercase labels; data color is reserved for semantic chart states (sage for goal met, brass for today, slate for ordinary bars).
- **Badge progress.** Achievements removes the duplicate stat row; locked badges carry a 3px brass progress bar and a `current / target` label.
- **Low-emphasis destructive actions.** Reset sits as a text button after recent activity, never beside the primary `+1`/`+10` quick actions.

### Buttons
- **Shape:** 16px radius for filled and outlined; pill for segmented "skip" controls.
- **Primary:** brass fill (`#B8963E`), Night text, 16px/24px padding, label 13-15px at 700. Used once per screen: Finish workout, Save, Start workout (accent gradient with a gold glow).
- **Secondary:** Card fill, 1px `night-surface-high` border, paper text, 14-16px vertical padding. Used for +1/+10 and control row actions.
- **Text:** brass text, 48px minimum height, no fill. Used for Cancel, View all, Reset.
- **States:** pressed states darken the fill or show a brass-tinted overlay; disabled text drops to muted paper at 55% without changing the surface.

### Cards / Containers
- **Corner Style:** 20px.
- **Background:** Card at 90% opacity over the background gradient (the glass recipe), or Card Raised for elevated content.
- **Border:** 1px `rgba(245,241,232,0.06)` by default; semantic borders use the accent or status color at 15-30%.
- **Shadow Strategy:** none at rest; see Elevation.
- **Internal Padding:** 16-20px; stat tiles use 14px vertical and 6-8px horizontal.

### Inputs / Fields
- **Style:** filled `night-surface-raised`, no visible border, 16px radius, 14px/16px padding, dim-paper label and hint.
- **Focus:** a 1.5px brass border, no glow.
- **Error:** rose text under the field; the field keeps its fill.
- **Disabled:** dim the text, not the fill.

### Chips
- **Style:** `night-surface-raised` fill, 12px radius, 6px/10px padding, 11-12px label.
- **State:** active/selected chips swap to brass text with a brass-tinted fill (10-15% alpha); passive chips stay paper on surface.

### Navigation
- **Style:** a custom 48dp icon button on `night-surface-raised` with a 12px radius, then a 18px/600 title, then an optional trailing status chip or action.
- **Icons:** Material icons; the back affordance is a plain arrow (platform-appropriate chevron is not required now that Android is the only target).
- **State:** icon tint is `paper-dim` at rest, brass when live or active.

### Signature: Rep Counter
A 280px `night-surface` disc with a 260px, 8px brass progress arc, a 220px inner disc, the total in 80px display weight, the word "reps" in 14px letterspaced caps, and a "Tap to add" pill when the sensor is unavailable. The disc scales 0.97-1.03 in a 1.2s loop while the sensor is live, and stops when animations are disabled.

### Signature: Workout Artwork
A frameless 96px-high band spanning the content width (20px side padding) above the portrait rep circle, with 20px radius and no hairline border. It displays the bundled 1280x533 engraving `assets/images/workout_pushup.webp` at 86% opacity: warm-paper linework with brass shadows on a midnight navy field. The image uses `BoxFit.contain` over a `#09101F` backdrop that matches the artwork navy, so hands, feet, and the floor line are never cropped as the band widens, and the artwork stays quieter than the rep disc. Shown only when the viewport is portrait and at least 760 logical pixels tall; never shown in landscape or on shorter portrait screens, never tappable. Exposed to accessibility as an image labeled "Illustration of an athlete doing a push-up".

### Signature: Launcher Icon
A bold brass (`#B8963E` to `#D4B86A`) side-view push-up silhouette with one rep arc on a midnight navy rounded square. Legacy icons use a 22.5% corner radius; adaptive foreground and monochrome layers keep the emblem inside the central safe zone on transparent backgrounds, with `#14294A` as the adaptive background color.

### Signature: Hero Panel
A 24px-radius panel filled with the primary navy gradient (or the navy-to-brass hero gradient at goal), 40px vertical padding, a small translucent "Today"/"Goal reached" pill, the 72px count, "of N push-ups" at 75% white, a 5px white progress track, and a compact 48dp translucent `Edit goal` pill. This is the only large surface allowed a glow, and it replaces the separate duplicate daily-goal card.

## Do's and Don'ts

### Do:
- **Do** keep brass for action, progress, and live state; aim for 10% or less of a screen.
- **Do** use 1px hairline borders and tonal surface steps before reaching for a shadow.
- **Do** use warm paper (`#F5F1E8`) for text and reserve pure white for navy fills.
- **Do** keep the count the largest element on any tracking screen.
- **Do** use 48dp targets, 20px card radii, and 28-32px section rhythm.
- **Do** letterspace and uppercase small section labels at 1.5px.
- **Do** keep the workout artwork passive and subordinate: omit it whenever it would push the rep circle or controls out of easy reach.

### Don't:
- **Don't** use `navy-panel`, `navy-raised`, or `navy-deep` as text or icon colors on dark surfaces (1.5:1 and 2.2:1).
- **Don't** introduce a second accent hue; semantic colors are states, not decoration.
- **Don't** add glow to passive cards or list rows.
- **Don't** set display type at default tracking or light weights.
- **Don't** use pure white body text outside the hero or a brass-filled control.
- **Don't** make the app look like a neon gym: no confetti, no saturated gradients beyond the established navy-brass pair, no gamified mascots.
- **Don't** show the workout artwork in landscape or on short portrait viewports, and never make it compete with the count for size or contrast.
