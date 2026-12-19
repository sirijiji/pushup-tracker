# Branding masters

These PNGs are the editable sources for the Android launcher icon and the
workout illustration. The folder is intentionally not listed in `pubspec.yaml`,
so the masters do not ship in the app bundle.

| File | Size | Use |
| --- | --- | --- |
| `app_icon.png` | 1024x1024 RGBA | Legacy rounded-square launcher icon |
| `app_icon_foreground.png` | 1024x1024 RGBA | Adaptive icon foreground layer |
| `app_icon_monochrome.png` | 1024x1024 RGBA | Themed (monochrome) icon layer |
| `workout_pushup.png` | 1536x640 RGB | Source for the bundled workout illustration |

## Provenance

Generated locally on 2026-12-19 with ComfyUI Desktop and the installed
Qwen-Image 2.1 int8 diffusion model (`qwen_image_2.1_int8_convrot.safetensors`)
at 1024x1024 (icon emblem) and 1536x640 (illustration), 40 steps, Euler/simple.
The emblem was extracted, colorized in the app's brass tokens, and composited
onto the midnight navy rounded square with Pillow. The illustration was
color-graded toward the app navy and encoded to WebP.

## Rebuild Android resources

With Pillow installed, from the repository root:

```bash
python tool/build_brand_assets.py
```

This rebuilds all `android/app/src/main/res/mipmap-*` launcher files,
`mipmap-anydpi-v26/ic_launcher.xml`, and `assets/images/workout_pushup.webp`.
