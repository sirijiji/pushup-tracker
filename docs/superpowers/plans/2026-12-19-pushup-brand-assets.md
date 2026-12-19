# Push-up Brand Assets Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Replace the stock launcher icon with a custom brass push-up emblem and add a locally generated push-up illustration to the portrait workout screen.

**Architecture:** Generate curated masters with local ComfyUI, derive Android icon resources and one optimized bundled WebP, then add a small stateless `WorkoutArtwork` widget that `CounterScreen` shows only in tall portrait layouts. Tests pin dimensions, visibility rules, overflow safety, and semantics.

**Tech Stack:** Flutter 3.50 / Dart 3.14, Pillow 12 for asset post-processing, local ComfyUI Desktop (Qwen-Image 2.1 Turbo or installed fallback), Android mipmap and adaptive icon resources.

**Spec:** `docs/superpowers/specs/2026-12-19-pushup-brand-assets-design.md`

## Global Constraints

- No new runtime dependencies; offline assets only.
- No changes to rep counting, progression, storage, presets, or notifications.
- Icon palette: aged brass / deep midnight navy; no text or thin detail; must read at 48 px.
- Bundled illustration under 400 KB; master files stay out of the bundled asset list.
- Artwork appears only when `!isLandscape` and viewport height is at least 760 logical pixels.
- Never bundle `assets/branding/` in `pubspec.yaml`.
- Do not touch existing unrelated modified files under `linux/flutter/`.

## Review Focus

- Decoding a missing or wrong-format illustration asset must fail the asset test, not silently show a broken card in the UI.
- Very short portrait screens must hide the artwork and keep the rep circle and controls reachable without overflow.
- Landscape at 1920x1080 must stay free of overflow and hide artwork.
- Adaptive icon foreground corners must be transparent so launcher masks and themed icons render cleanly.
- Semantics must announce the illustration as an image while keeping all existing counter controls tappable.

---

### Task 1: Generate and package launcher icon assets

**Files:**
- Create: `assets/branding/app_icon.png`, `assets/branding/app_icon_foreground.png`, `assets/branding/app_icon_monochrome.png`
- Modify: `android/app/src/main/res/mipmap-{mdpi,hdpi,xhdpi,xxhdpi,xxxhdpi}/ic_launcher.png`
- Create: `android/app/src/main/res/mipmap-*/ic_launcher_foreground.png`, `android/app/src/main/res/mipmap-*/ic_launcher_monochrome.png`
- Create: `android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml`
- Create or modify: `android/app/src/main/res/values/colors.xml`

**Interfaces:**
- Produces: Android launcher icon `@mipmap/ic_launcher` backed by legacy PNGs, adaptive XML, color `ic_launcher_background`, foreground and monochrome mipmaps.

- [ ] **Step 1: Start local ComfyUI and verify health**

Run the installed workspace server and confirm `/system_stats` returns the RTX 5060 Ti. Do not download models.

- [ ] **Step 2: Generate icon candidates**

Generate 4 to 6 brass push-up emblem candidates with local Qwen-Image 2.1 Turbo (fallback: installed Flux Krea or Z-Image Turbo). Use a dark unused color or pure black field so the emblem mask can be extracted cleanly. Pick the candidate with the clearest side-view push-up silhouette and best 48 px recognition.

- [ ] **Step 3: Build masters and Android resources**

Use Pillow to threshold/clean the emblem mask, colorize it brass (`#B8963E` to `#D4B86A`), and composite:
- `app_icon.png`: 1024x1024 RGBA, midnight navy rounded square, transparent corners.
- `app_icon_foreground.png`: 1024x1024 RGBA, transparent background, emblem within the central safe zone (about 60% of canvas).
- `app_icon_monochrome.png`: 1024x1024 RGBA, white emblem with alpha on transparent background.
- Legacy launcher PNGs at 48, 72, 96, 144, 192 px into the five `mipmap-*` dirs.
- Foreground and monochrome PNGs at 108, 162, 216, 324, 432 px.
- `mipmap-anydpi-v26/ic_launcher.xml` referencing `@color/ic_launcher_background`, `@mipmap/ic_launcher_foreground`, `@mipmap/ic_launcher_monochrome`.
- `values/colors.xml` with `ic_launcher_background = #14294A` and existing file content preserved if present.

- [ ] **Step 4: Verify assets**

Run a Pillow check printing every icon's dimensions and confirming legacy corner alpha is 0, foreground/monochrome corner alpha is 0, and a 48x48 preview is still readable. Expect exactly the listed sizes and no decoded-error output.

- [ ] **Step 5: Commit (if committing is requested)**

Stage only the icon/branding files above and commit as `feat: add custom push-up launcher icon`.

---

### Task 2: Generate and bundle workout illustration

**Files:**
- Create: `assets/branding/workout_pushup.png`
- Create: `assets/images/workout_pushup.webp`
- Modify: `pubspec.yaml` (add `assets/images/` only)

**Interfaces:**
- Produces: bundled asset `assets/images/workout_pushup.webp` decoded at 1280x533, referenced by `WorkoutArtwork`.

- [ ] **Step 1: Generate illustration candidates**

Generate 4 to 6 horizontal engraved/editorial push-up illustrations with the local ComfyUI server. Prompt for one athlete at the bottom of a push-up, side view, midnight navy field, brass and warm paper line work, no text. Pick the candidate with correct anatomy, clean floor line, and usable panoramic crop.

- [ ] **Step 2: Crop, optimize, and bundle**

Center-crop master to 1536x640 and save as `assets/branding/workout_pushup.png`. Resize to 1280x533, encode lossy WebP (quality about 86-90) at `assets/images/workout_pushup.webp`. Add `assets/images/` under `flutter: assets:` in `pubspec.yaml`; do not add `assets/branding/`.

- [ ] **Step 3: Verify file**

Check master and WebP decode at 1536x640 and 1280x533; WebP size must be under 409,600 bytes.

- [ ] **Step 4: Commit (if committing is requested)**

Stage `assets/branding/workout_pushup.png`, `assets/images/workout_pushup.webp`, and `pubspec.yaml`; commit as `feat: add locally generated workout illustration asset`.

---

### Task 3: Show workout artwork in counter screen

**Files:**
- Create: `lib/widgets/workout_artwork.dart`
- Modify: `lib/screens/counter_screen.dart`
- Test: `test/brand_assets_test.dart`, `test/counter_screen_test.dart`

**Interfaces:**
- Produces: `class WorkoutArtwork extends StatelessWidget { const WorkoutArtwork({super.key}); }` with root key `Key('workoutArtwork')`, fixed height 120, clipping radius 20, hairline border, asset `assets/images/workout_pushup.webp`, semantics label "Illustration of an athlete doing a push-up".
- Consumes: bundled asset from Task 2; Android resources from Task 1 for file-level assertions.

- [ ] **Step 1: Write failing asset tests**

Create `test/brand_assets_test.dart` with tests that decode each Android mipmap set and assert dimensions (legacy 48/72/96/144/192; foreground and monochrome 108/162/216/324/432), corner alpha 0, adaptive XML references its three resources and color, and `assets/images/workout_pushup.webp` decodes to 1280x533 and is under 409,600 bytes.

- [ ] **Step 2: Run asset tests to confirm failure before resources/code**

Run: `flutter test test/brand_assets_test.dart`
Expected: FAIL on missing new resources/asset.

- [ ] **Step 3: Write failing widget tests**

In `test/counter_screen_test.dart` add:
- portrait 1080x1920 shows `Key('workoutArtwork')`, image semantics label, and no exception;
- 360x800 portrait shows artwork with `repTotal` still present and no exception;
- 360x640 portrait hides artwork and has no exception;
- existing landscape test also asserts artwork is absent.

- [ ] **Step 4: Run counter tests to confirm failure**

Run: `flutter test test/counter_screen_test.dart`
Expected: FAIL because `WorkoutArtwork` and its key do not exist yet.

- [ ] **Step 5: Implement `WorkoutArtwork` and integrate**

Create `lib/widgets/workout_artwork.dart` as specified. In `_CounterScreenState.build`, pass `showArtwork` (`!isLandscape && constraints.maxHeight >= 760`) to `_buildPortraitBody`; when true render `const WorkoutArtwork()` above the rep circle with a 20 px gap. Do not render it in landscape.

- [ ] **Step 6: Run tests**

Run: `flutter test test/brand_assets_test.dart test/counter_screen_test.dart`
Expected: PASS all tests.

- [ ] **Step 7: Commit (if committing is requested)**

Stage the widget, screen, and test files; commit as `feat: show push-up artwork on portrait workout screen`.

---

### Task 4: Refresh docs, preview, and full verification

**Files:**
- Modify: `README.md`, `DESIGN.md`, `PRODUCT.md`
- Modify: `docs/screenshots/workout.png` if a deterministic Flutter render can be produced

**Interfaces:**
- Consumes: final assets and screen behavior from Tasks 1 to 3.

- [ ] **Step 1: Update docs**

Document the custom icon and workout artwork in README features/structure/assets, add a Workout Artwork component note to DESIGN.md, and update PRODUCT.md evidence line to include bundled app icon and illustration assets.

- [ ] **Step 2: Refresh workout screenshot**

Render a portrait `CounterScreen` preview with the bundled Inter fonts and seeded fake reps, and replace `docs/screenshots/workout.png` at the same logical size/aspect as the existing screenshot. Leave `workout-landscape.png` unchanged because landscape has no artwork.

- [ ] **Step 3: Run full verification**

Run:
- `flutter analyze` -> No issues found.
- `flutter test` -> all tests pass.
- `flutter build apk --debug` -> APK builds and includes updated resources.

- [ ] **Step 4: Commit (if committing is requested)**

Stage docs and screenshots; commit as `docs: document brand assets and refresh workout preview`.
