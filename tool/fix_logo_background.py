"""Replace cream/white background in logo icon with flat AppColors.primary."""

from __future__ import annotations

from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
SOURCE = Path(
    r"C:\Users\muham\.cursor\projects\c-flutter-miftah\assets\miftah_logo_icon.png"
)
OUTPUT = ROOT / "assets" / "brand" / "miftah_logo_icon.png"

# AppColors.primary
BG = (0x2F, 0x4F, 0x3E)


def is_background(r: int, g: int, b: int, a: int) -> bool:
    if a < 20:
        return True
    # Кремовая «бумага» и белые края.
    if r > 210 and g > 200 and b > 180:
        return True
    # Очень светлые нейтральные пиксели по краям.
    return r > 230 and g > 225 and b > 215


def main() -> None:
    img = Image.open(SOURCE).convert("RGBA")
    px = img.load()
    w, h = img.size

    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            if is_background(r, g, b, a):
                px[x, y] = (*BG, 255)

    # Плоский зелёный фон под всем изображением — без «ореола» по краям.
    flat = Image.new("RGBA", img.size, (*BG, 255))
    flat.alpha_composite(img)
    flat.save(OUTPUT)
    print(f"Saved {OUTPUT}")


if __name__ == "__main__":
    main()
