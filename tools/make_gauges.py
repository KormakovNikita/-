#!/usr/bin/env python3
"""Paint readable gauge faces, placards and the compass card for the cabin."""

import math
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

OUT = Path("/workspace/assets/textures/gauges")
OUT.mkdir(parents=True, exist_ok=True)
SIZE = 1024
CX = CY = SIZE // 2


def font(size: int) -> ImageFont.FreeTypeFont:
    for path in (
        "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
        "/usr/share/fonts/truetype/liberation/LiberationSans-Bold.ttf",
    ):
        if Path(path).exists():
            return ImageFont.truetype(path, size)
    return ImageFont.load_default()


def base(title: str, unit: str) -> tuple[Image.Image, ImageDraw.ImageDraw]:
    img = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    draw.ellipse((8, 8, SIZE - 8, SIZE - 8), fill=(18, 18, 17, 255))
    draw.ellipse((28, 28, SIZE - 28, SIZE - 28), fill=(58, 54, 46, 255))
    draw.ellipse((48, 48, SIZE - 48, SIZE - 48), fill=(236, 228, 206, 255))
    draw.ellipse((68, 68, SIZE - 68, SIZE - 68), outline=(186, 174, 148, 255), width=3)
    draw.text((CX, CY + 78), title, fill=(48, 40, 32, 255), font=font(34), anchor="mm")
    draw.text((CX, SIZE - 188), unit, fill=(52, 44, 34, 255), font=font(32), anchor="mm")
    return img, draw


def arc(draw: ImageDraw.ImageDraw, start_frac: float, end_frac: float, color, width: int = 16) -> None:
    box = (128, 128, SIZE - 128, SIZE - 128)
    start = 270 + (-120 + 240 * start_frac)
    end = 270 + (-120 + 240 * end_frac)
    draw.arc(box, start=start, end=end, fill=color, width=width)


def ticks(draw: ImageDraw.ImageDraw, labels: list[tuple[float, str]]) -> None:
    for i in range(25):
        frac = i / 24
        ang = math.radians(-120 + 240 * frac)
        major = i % 6 == 0
        inner = 358 if major else 378
        x0 = CX + math.sin(ang) * inner
        y0 = CY - math.cos(ang) * inner
        x1 = CX + math.sin(ang) * 412
        y1 = CY - math.cos(ang) * 412
        draw.line((x0, y0, x1, y1), fill=(28, 24, 20, 255), width=7 if major else 3)
    for frac, text in labels:
        ang = math.radians(-120 + 240 * frac)
        tx = CX + math.sin(ang) * 292
        ty = CY - math.cos(ang) * 292
        draw.text((tx, ty), text, fill=(18, 16, 14, 255), font=font(64), anchor="mm")


def save(img: Image.Image, name: str) -> None:
    img.save(OUT / name)
    print(OUT / name)


def placard() -> None:
    img = Image.new("RGBA", (512, 640), (22, 24, 23, 255))
    draw = ImageDraw.Draw(img)
    draw.rounded_rectangle((10, 10, 502, 630), radius=16, outline=(118, 104, 72, 255), width=5)
    draw.rounded_rectangle((28, 28, 248, 292), radius=12, outline=(70, 66, 56, 255), width=3)
    draw.rounded_rectangle((264, 28, 484, 292), radius=12, outline=(70, 66, 56, 255), width=3)
    draw.text((138, 52), "СЕТЬ", fill=(226, 206, 146, 255), font=font(36), anchor="mm")
    draw.text((138, 92), "ВКЛ", fill=(168, 162, 142, 255), font=font(20), anchor="mm")
    draw.text((374, 52), "СТАРТ", fill=(226, 206, 146, 255), font=font(36), anchor="mm")
    draw.text((374, 92), "ДЕРЖАТЬ", fill=(168, 162, 142, 255), font=font(18), anchor="mm")
    for x in (128, 256, 384):
        draw.ellipse((x - 22, 400, x + 22, 444), outline=(78, 74, 64, 255), width=3)
    draw.text((128, 478), "ШИНА", fill=(196, 190, 168, 255), font=font(24), anchor="mm")
    draw.text((256, 478), "МОТОР", fill=(196, 190, 168, 255), font=font(24), anchor="mm")
    draw.text((384, 478), "БАК", fill=(196, 190, 168, 255), font=font(24), anchor="mm")
    draw.text((256, 548), "12 В", fill=(150, 144, 124, 255), font=font(24), anchor="mm")
    img.save(OUT / "switch_plate.png")
    print(OUT / "switch_plate.png")


def quadrant() -> None:
    # Portrait placard. Top of the image faces the panel, left side is the pilot's left.
    img = Image.new("RGBA", (512, 720), (18, 19, 18, 255))
    draw = ImageDraw.Draw(img)
    draw.rounded_rectangle((10, 10, 502, 710), radius=18, outline=(132, 112, 72, 255), width=6)
    draw.rounded_rectangle((24, 24, 488, 696), radius=12, outline=(62, 58, 48, 255), width=2)
    draw.text((168, 58), "ТЯГА", fill=(226, 206, 146, 255), font=font(36), anchor="mm")
    draw.rounded_rectangle((118, 92, 168, 430), radius=16, fill=(32, 32, 30, 255))
    for y, label in ((118, "ВЗЛ"), (250, "КРЕЙС"), (392, "МАЛ")):
        draw.line((108, y, 178, y), fill=(176, 164, 132, 255), width=3)
        draw.text((250, y), label, fill=(214, 206, 180, 255), font=font(28), anchor="mm")
    draw.rounded_rectangle((300, 470, 470, 640), radius=14, outline=(78, 72, 58, 255), width=3)
    draw.text((385, 512), "ТОРМОЗ", fill=(214, 206, 180, 255), font=font(26), anchor="mm")
    draw.text((385, 556), "СТОЯН.", fill=(176, 164, 136, 255), font=font(22), anchor="mm")
    draw.text((385, 596), "ТЯНУТЬ", fill=(150, 144, 124, 255), font=font(20), anchor="mm")
    img.save(OUT / "quadrant.png")
    print(OUT / "quadrant.png")


def main() -> None:
    img, draw = base("СКОРОСТЬ", "км/ч")
    arc(draw, 0.0, 0.35, (46, 120, 62, 255))
    arc(draw, 0.35, 0.78, (196, 168, 92, 255))
    arc(draw, 0.78, 1.0, (168, 42, 32, 255))
    ticks(draw, [(i / 4, str(i * 50)) for i in range(5)])
    save(img, "airspeed.png")

    img, draw = base("ВЫСОТА", "м")
    ticks(draw, [(i / 4, str(i * 100)) for i in range(5)])
    save(img, "altitude.png")

    img, draw = base("ВАРИОМЕТР", "м/с")
    ticks(draw, [(0.0, "−8"), (0.25, "−4"), (0.5, "0"), (0.75, "+4"), (1.0, "+8")])
    draw.text((CX - 150, CY + 86), "ВН", fill=(110, 56, 36, 255), font=font(32), anchor="mm")
    draw.text((CX + 150, CY + 86), "ВВ", fill=(36, 84, 52, 255), font=font(32), anchor="mm")
    save(img, "vsi.png")

    img, draw = base("ТОПЛИВО", "литры")
    arc(draw, 0.0, 0.18, (168, 42, 32, 255))
    arc(draw, 0.18, 1.0, (46, 120, 62, 255))
    ticks(draw, [(0.0, "0"), (0.25, "20"), (0.5, "40"), (0.75, "60"), (1.0, "80")])
    save(img, "fuel.png")

    img, draw = base("ОБОРОТЫ", "×100")
    arc(draw, 0.28, 0.82, (46, 120, 62, 255))
    arc(draw, 0.82, 1.0, (168, 42, 32, 255))
    ticks(draw, [(0.0, "0"), (0.5, "14"), (1.0, "28")])
    save(img, "rpm.png")

    att = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    draw = ImageDraw.Draw(att)
    draw.rectangle((0, 0, SIZE, CY), fill=(74, 132, 168, 255))
    draw.rectangle((0, CY, SIZE, SIZE), fill=(122, 84, 48, 255))
    draw.rectangle((0, CY - 5, SIZE, CY + 5), fill=(244, 238, 222, 255))
    for offset, label, half in ((-168, "20", 54), (-84, "10", 86), (84, "10", 86), (168, "20", 54)):
        y = CY + offset
        draw.line((CX - half, y, CX + half, y), fill=(240, 234, 218, 255), width=7)
        draw.text((CX - half - 28, y), label, fill=(240, 234, 218, 255), font=font(28), anchor="mm")
        draw.text((CX + half + 28, y), label, fill=(240, 234, 218, 255), font=font(28), anchor="mm")
    save(att, "attitude.png")

    ring = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    draw = ImageDraw.Draw(ring)
    draw.ellipse((8, 8, SIZE - 8, SIZE - 8), fill=(16, 16, 15, 255))
    draw.ellipse((78, 78, SIZE - 78, SIZE - 78), fill=(0, 0, 0, 0))
    draw.ellipse((78, 78, SIZE - 78, SIZE - 78), outline=(78, 74, 64, 255), width=8)
    for deg, length in ((-60, 36), (-45, 22), (-30, 36), (-20, 18), (-10, 18), (10, 18), (20, 18), (30, 36), (45, 22), (60, 36)):
        ang = math.radians(deg)
        outer = 392
        inner = outer - length
        draw.line(
            (
                CX + math.sin(ang) * inner,
                CY - math.cos(ang) * inner,
                CX + math.sin(ang) * outer,
                CY - math.cos(ang) * outer,
            ),
            fill=(214, 206, 180, 255),
            width=6,
        )
    draw.polygon([(CX, 78), (CX - 18, 112), (CX + 18, 112)], fill=(232, 196, 84, 255))
    draw.line((CX - 168, CY, CX - 42, CY), fill=(236, 196, 72, 255), width=12)
    draw.line((CX + 42, CY, CX + 168, CY), fill=(236, 196, 72, 255), width=12)
    draw.line((CX, CY - 22, CX, CY + 34), fill=(236, 196, 72, 255), width=8)
    draw.ellipse((CX - 12, CY - 12, CX + 12, CY + 12), outline=(236, 196, 72, 255), width=4)
    save(ring, "attitude_ring.png")

    card = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    draw = ImageDraw.Draw(card)
    draw.ellipse((16, 16, SIZE - 16, SIZE - 16), fill=(28, 30, 28, 255))
    draw.ellipse((48, 48, SIZE - 48, SIZE - 48), fill=(232, 224, 200, 255))
    draw.ellipse((78, 78, SIZE - 78, SIZE - 78), outline=(168, 156, 128, 255), width=4)
    for deg in range(0, 360, 10):
        ang = math.radians(deg)
        major = deg % 30 == 0
        inner = 400 if major else 424
        draw.line(
            (
                CX + math.sin(ang) * inner,
                CY - math.cos(ang) * inner,
                CX + math.sin(ang) * 456,
                CY - math.cos(ang) * 456,
            ),
            fill=(42, 36, 28, 255),
            width=8 if deg % 90 == 0 else (5 if major else 3),
        )
    for deg, label in ((0, "С"), (90, "В"), (180, "Ю"), (270, "З")):
        ang = math.radians(deg)
        tx = CX + math.sin(ang) * 292
        ty = CY - math.cos(ang) * 292
        color = (168, 42, 32, 255) if label == "С" else (32, 28, 22, 255)
        draw.text((tx, ty), label, fill=color, font=font(132), anchor="mm")
    for deg, label in ((30, "3"), (60, "6"), (120, "12"), (150, "15"), (210, "21"), (240, "24"), (300, "30"), (330, "33")):
        ang = math.radians(deg)
        tx = CX + math.sin(ang) * 330
        ty = CY - math.cos(ang) * 330
        draw.text((tx, ty), label, fill=(64, 56, 44, 255), font=font(52), anchor="mm")
    draw.ellipse((CX - 18, CY - 18, CX + 18, CY + 18), fill=(48, 44, 36, 255))
    save(card, "compass.png")

    placard()
    quadrant()


if __name__ == "__main__":
    main()
