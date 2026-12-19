# Push-up Brand Assets and Workout Artwork Design

Date: 2026-12-19
Status: approved direction (recommended option)

## Intent and why

The app already has a clear members'-club identity in its UI, but its Android launcher icon is still the stock Flutter logo and its workout screen has no visual expression of the exercise it tracks. A custom icon gives the app a recognizable presence on the home screen. A push-up illustration inside the workout screen makes the app feel purpose-built while the user is in position, without competing with the rep count.

Both assets are generated locally with the installed ComfyUI Desktop instance. No cloud image service is used.

## Goals

- Replace the stock Android launcher icon with a brass push-up emblem on midnight navy that stays legible at 48 px.
- Ship a bundled, offline push-up illustration used on the portrait workout screen.
- Keep the rep count, set info, and controls fully visible and usable on phones and in landscape.
- Preserve the existing palette, quiet editorial tone, and accessibility semantics.

## Non-goals

- No changes to rep counting, proximity sensing, progression, presets, storage, or notifications.
- No Home-screen hero artwork. The illustration lives on the workout screen only.
- No new runtime packages, network calls, or downloaded fonts.
- No animated or multi-frame workout illustration; the existing rep pulse and haptic feedback remain.
- No iOS icon work beyond leaving inherited scaffolding untouched; Android is the release target.

## Anti-goals and constraints

- Icon must not use the Flutter logo, text, thin-stroke detail, or a photographic look.
- Artwork must not read as a neon gym, cartoon mascot, stock fitness photo, or gamified badge.
- Asset files stay local and reasonably small: bundled illustration under 400 KB.
- Normal text scaling and 48 dp touch targets must continue to work.

## Approaches considered

1. **Engraved editorial members' club (chosen):** brass emblem icon and a duotone/engraved-style horizontal push-up illustration in navy, brass, and warm paper. Best continuity with the existing design system.
2. **Flat geometric:** simpler vector-like shapes. Maximizes small-size clarity but loses the warm editorial character.
3. **Bold athletic poster:** high-contrast energetic silhouette. Stronger sports feel, but clashes with the app's quiet club voice.

Home-plus-workout placement was considered and rejected because it would add branding weight around the daily count, where the number should dominate.

## Design decisions

### Local generation

- Start the existing ComfyUI Desktop workspace at `D:\personalcomfyui\Personalcomfyui\ComfyUI`; it has an RTX 5060 Ti 16 GB and installed Qwen-Image 2.1/Turbo, Qwen-Image-Edit, Flux Krea, Z-Image, and an illustration LoRA.
- Use installed models only. Generate 4 to 6 candidates per asset, pick the strongest, and iterate on anatomy and icon legibility.
- Keep curated master PNGs in `assets/branding/` (not bundled in the app).

### Icon

- Side-view push-up figure (bottom position), bold brass silhouette with one restrained brass/paper arc suggesting a rep, on deep midnight navy.
- Master: 1024 px RGBA rounded-square PNG with transparent corners.
- Legacy Android icon: `mipmap-mdpi` 48, `hdpi` 72, `xhdpi` 96, `xxhdpi` 144, `xxxhdpi` 192.
- Adaptive icon: `mipmap-anydpi-v26/ic_launcher.xml` with color background `#14294A`, foreground PNGs at 108/162/216/324/432 px (transparent, emblem inside central safe zone), and monochrome PNGs at the same sizes for themed icons.

### Workout illustration

- Horizontal panoramic side view of an athlete holding the bottom of a push-up on a floor line, engraved/editorial line work with warm paper highlights and brass accents on a midnight navy field. No text, no logos, no UI.
- Master: 1536x640 PNG; bundled asset: 1280x533 lossy WebP under `assets/images/workout_pushup.webp`.
- Integrated as `WorkoutArtwork` (`lib/widgets/workout_artwork.dart`): a frameless 96 px tall rounded band (20 px radius, 86% opacity, no hairline border) above the rep circle in the portrait body. Updated after the UI audit so the count remains the dominant element.
- Visibility rule: portrait only and viewport height at least 760 logical pixels. Hidden in landscape and on shorter portrait screens so the rep circle and controls keep priority. The image is contained (never cropped) over a backdrop matching its `#09101F` navy, so the figure and floor line survive wide portrait widths such as tablets.
- Accessibility: exposed as an image with label "Illustration of an athlete doing a push-up"; no interaction.

## What is left to the builder

Generate and curate candidates, derive all Android icon resources and the bundled WebP, implement `WorkoutArtwork`, wire it into `CounterScreen`, add tests for asset dimensions/transparency, artwork visibility, short-screen behavior, and semantics, then run analyze, tests, an APK build, and refresh docs/previews.
