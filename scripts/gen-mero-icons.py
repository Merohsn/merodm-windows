#!/usr/bin/env python3
"""Extension icons and the in-UI mark, drawn from his MeroDM artwork.

Source: assets/brand/merodm/icon-master.png (his 2048 px master, cropped to the
white tile). The arrow is lifted off that tile and placed on a clean white
plate, so no grey page edge or tile shadow travels with it, and it is drawn at
84% of the canvas for the toolbar sizes, where the wordmark cannot render.

Writes:
  extension/static/icons/icon-16.png   toolbar (1x)
  extension/static/icons/icon-32.png   toolbar (2x)
  extension/static/icons/icon-48.png   extensions page
  extension/static/icons/icon-128.png  store / large
  extension/static/icons/mark-128.png  the mark in the popup header, options and video button
  app/src/assets/mero-arrow.png        the same arrow-only mark for the app small logo spots
  assets/brand/merodm/icon-128-wordmark.png  his full artwork, wordmark kept (store listing)

Run: python3 scripts/gen-mero-icons.py   (needs Pillow)
"""
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
MASTER = ROOT / "assets" / "brand" / "merodm" / "icon-master.png"
OUT = ROOT / "extension" / "static" / "icons"

# Where the arrow sits in the master (found by scanning the green/outline pixels
# above the wordmark, then re-found here so a new master cannot silently drift).
def arrow_box(im: Image.Image) -> tuple[int, int, int, int]:
    px = im.convert("RGBA").load()
    w, h = im.size
    xs: list[int] = []
    ys: list[int] = []
    for y in range(int(h * 0.74)):
        for x in range(w):
            r, g, b, a = px[x, y]
            if a < 40:
                continue
            if (g - r > 18 and g - b > 0) or max(r, g, b) < 140:
                xs.append(x)
                ys.append(y)
    if not xs:
        raise SystemExit("no arrow found in the master")
    return min(xs), min(ys), max(xs), max(ys)


def plate(size: int, arrow: Image.Image, fill: float) -> Image.Image:
    """A white rounded tile with the arrow centred at `fill` of its height."""
    ss = 8  # supersample, so the corners and the arrow edges stay clean
    big = size * ss
    canvas = Image.new("RGBA", (big, big), (0, 0, 0, 0))
    radius = round(big * 0.225)
    ImageDraw.Draw(canvas).rounded_rectangle((0, 0, big - 1, big - 1), radius=radius, fill=(255, 255, 255, 255))
    target_h = round(big * fill)
    target_w = round(arrow.width * target_h / arrow.height)
    art = arrow.resize((target_w, target_h), Image.LANCZOS)
    canvas.alpha_composite(art, ((big - target_w) // 2, (big - target_h) // 2))
    return canvas.resize((size, size), Image.LANCZOS)


def main() -> None:
    master = Image.open(MASTER).convert("RGBA")
    box = arrow_box(master)
    # a hair of breathing room around the arrow, so its outline is not clipped
    pad = 6
    arrow = master.crop((box[0] - pad, box[1] - pad, box[2] + pad + 1, box[3] + pad + 1))
    # the crop keeps the master's white background; the plate is white too, so it disappears
    print("arrow", arrow.size, "from", box)

    OUT.mkdir(parents=True, exist_ok=True)
    for size in (16, 32, 48, 128):
        plate(size, arrow, 0.84).save(OUT / f"icon-{size}.png")
    plate(128, arrow, 0.84).save(OUT / "mark-128.png")
    plate(256, arrow, 0.84).save(ROOT / "app" / "src" / "assets" / "mero-arrow.png")

    # his full artwork, wordmark kept, on the same white plate (store icon)
    full = Image.new("RGBA", master.size, (0, 0, 0, 0))
    ImageDraw.Draw(full).rounded_rectangle(
        (0, 0, master.width - 1, master.height - 1), radius=round(master.width * 0.225), fill=(255, 255, 255, 255)
    )
    full.alpha_composite(master.convert("RGBA"))
    full.resize((128, 128), Image.LANCZOS).save(OUT.parent.parent.parent / "assets" / "brand" / "merodm" / "icon-128-wordmark.png")

    for f in sorted(OUT.glob("*.png")):
        print(f.name, Image.open(f).size)


if __name__ == "__main__":
    main()
