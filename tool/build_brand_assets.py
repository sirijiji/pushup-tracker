#!/usr/bin/env python3
"""Build Android launcher resources and the bundled workout image from branding masters.

Usage (from the repository root, with Pillow installed):

    python tool/build_brand_assets.py
"""

import re
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
BRANDING = ROOT / "assets" / "branding"
RES = ROOT / "android" / "app" / "src" / "main" / "res"
IMAGES = ROOT / "assets" / "images"

LEGACY_SIZES = {
    "mdpi": 48,
    "hdpi": 72,
    "xhdpi": 96,
    "xxhdpi": 144,
    "xxxhdpi": 192,
}
ADAPTIVE_SIZES = {
    "mdpi": 108,
    "hdpi": 162,
    "xhdpi": 216,
    "xxhdpi": 324,
    "xxxhdpi": 432,
}

ADAPTIVE_XML = """<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background" />
    <foreground android:drawable="@mipmap/ic_launcher_foreground" />
    <monochrome android:drawable="@mipmap/ic_launcher_monochrome" />
</adaptive-icon>
"""


def load_rgba(path: Path) -> Image.Image:
    return Image.open(path).convert("RGBA")


def _clean_alpha(alpha: Image.Image) -> Image.Image:
    """Drop invisible LANCZOS ringing so the artwork stays inside the safe circle."""
    return alpha.point(lambda value: 0 if value < 8 else value)


def save_resized(image: Image.Image, size: int, target: Path) -> None:
    target.parent.mkdir(parents=True, exist_ok=True)
    rgb = image.convert("RGB").resize((size, size), Image.Resampling.LANCZOS)
    alpha = _clean_alpha(
        image.getchannel("A").resize((size, size), Image.Resampling.LANCZOS)
    )
    resized = rgb.convert("RGBA")
    resized.putalpha(alpha)
    resized.save(target, optimize=True)


def save_monochrome(image: Image.Image, size: int, target: Path) -> None:
    """Resize the alpha mask only so transparent pixels cannot bleed gray into edges."""
    target.parent.mkdir(parents=True, exist_ok=True)
    alpha = _clean_alpha(
        image.getchannel("A").resize((size, size), Image.Resampling.LANCZOS)
    )
    resized = Image.new("RGBA", (size, size), (255, 255, 255, 0))
    resized.putalpha(alpha)
    resized.save(target, optimize=True)


def ensure_background_color() -> None:
    colors_path = RES / "values" / "colors.xml"
    colors_path.parent.mkdir(parents=True, exist_ok=True)
    content = colors_path.read_text(encoding="utf-8") if colors_path.exists() else (
        '<?xml version="1.0" encoding="utf-8"?>\n<resources>\n</resources>\n'
    )
    color_line = '<color name="ic_launcher_background">#14294A</color>'
    if 'name="ic_launcher_background"' in content:
        content = re.sub(
            r'<color name="ic_launcher_background">.*?</color>',
            color_line,
            content,
        )
    else:
        content = content.replace(
            "</resources>",
            f"    {color_line}\n</resources>",
        )
    colors_path.write_text(content, encoding="utf-8")


def build_icons() -> None:
    legacy = load_rgba(BRANDING / "app_icon.png")
    foreground = load_rgba(BRANDING / "app_icon_foreground.png")
    monochrome = load_rgba(BRANDING / "app_icon_monochrome.png")

    for density, size in LEGACY_SIZES.items():
        save_resized(
            legacy,
            size,
            RES / f"mipmap-{density}" / "ic_launcher.png",
        )

    for density, size in ADAPTIVE_SIZES.items():
        save_resized(
            foreground,
            size,
            RES / f"mipmap-{density}" / "ic_launcher_foreground.png",
        )
        save_monochrome(
            monochrome,
            size,
            RES / f"mipmap-{density}" / "ic_launcher_monochrome.png",
        )

    adaptive = RES / "mipmap-anydpi-v26" / "ic_launcher.xml"
    adaptive.parent.mkdir(parents=True, exist_ok=True)
    adaptive.write_text(ADAPTIVE_XML, encoding="utf-8")
    ensure_background_color()


def build_workout_image() -> None:
    artwork = Image.open(BRANDING / "workout_pushup.png").convert("RGB")
    if artwork.size != (1536, 640):
        raise SystemExit(f"workout_pushup.png must be 1536x640, got {artwork.size}")
    bundled = artwork.resize((1280, 533), Image.Resampling.LANCZOS)
    IMAGES.mkdir(parents=True, exist_ok=True)
    target = IMAGES / "workout_pushup.webp"
    bundled.save(target, format="WEBP", quality=88, method=6)


def verify() -> None:
    for density, size in LEGACY_SIZES.items():
        path = RES / f"mipmap-{density}" / "ic_launcher.png"
        with Image.open(path) as image:
            assert image.size == (size, size), (path, image.size)
            assert image.convert("RGBA").getpixel((0, 0))[3] == 0, path
    for density, size in ADAPTIVE_SIZES.items():
        for name in ("ic_launcher_foreground.png", "ic_launcher_monochrome.png"):
            path = RES / f"mipmap-{density}" / name
            with Image.open(path) as image:
                assert image.size == (size, size), (path, image.size)
                assert image.convert("RGBA").getpixel((0, 0))[3] == 0, path

    colors = (RES / "values" / "colors.xml").read_text(encoding="utf-8")
    assert '<color name="ic_launcher_background">#14294A</color>' in colors

    target = IMAGES / "workout_pushup.webp"
    with Image.open(target) as image:
        assert image.size == (1280, 533), image.size
    size_bytes = target.stat().st_size
    assert size_bytes < 400 * 1024, f"workout_pushup.webp is {size_bytes} bytes"
    print(f"Brand assets verified. workout_pushup.webp: {size_bytes / 1024:.1f} KB")


if __name__ == "__main__":
    build_icons()
    build_workout_image()
    verify()
