#!/usr/bin/env python3
"""Stylize CC0 ground maps: ash palette, softer grit, readable large forms."""

from pathlib import Path

import numpy as np
from PIL import Image, ImageEnhance, ImageFilter

ROOT = Path("/workspace/assets/textures")
OUT = ROOT / "stylized"
OUT.mkdir(parents=True, exist_ok=True)

JOBS = [
    (ROOT / "pbr/withered_grass/withered_grass_diff_1k.jpg", "ash_grass.png", (0.78, 0.72, 0.56), 2.4),
    (ROOT / "pbr/brown_mud_03/brown_mud_03_diff_1k.jpg", "ash_mud.png", (0.74, 0.66, 0.52), 2.6),
    (ROOT / "pbr/aerial_rocks_02/aerial_rocks_02_diff_1k.jpg", "ash_rock.png", (0.76, 0.74, 0.68), 1.8),
    (ROOT / "pbr/burned_ground_01/burned_ground_01_diff_1k.jpg", "ash_burn.png", (0.62, 0.58, 0.52), 2.2),
    (ROOT / "pbr/rubble/rubble_diff_1k.jpg", "ash_rubble.png", (0.78, 0.74, 0.66), 1.6),
    (ROOT / "pbr/dry_ground_01/dry_ground_01_diff_1k.jpg", "ash_dry.png", (0.80, 0.72, 0.56), 2.4),
    (ROOT / "pbr/rocks_ground_02/rocks_ground_02_diff_1k.jpg", "ash_ground.png", (0.76, 0.72, 0.62), 3.2),
    (ROOT / "pbr/asphalt_02/asphalt_02_diff_1k.jpg", "ash_asphalt.png", (0.70, 0.68, 0.62), 1.4),
    (ROOT / "pbr/concrete_floor_worn_001/concrete_floor_worn_001_diff_1k.jpg", "ash_concrete.png", (0.72, 0.68, 0.58), 1.8),
]


def fbm(size: int, seed: int) -> np.ndarray:
    rng = np.random.default_rng(seed)
    acc = np.zeros((size, size), dtype=np.float32)
    amp = 1.0
    total = 0.0
    for scale in (6, 12, 24):
        grid = rng.random((scale + 1, scale + 1)).astype(np.float32)
        tile = np.asarray(
            Image.fromarray((grid * 255).astype(np.uint8)).resize((size, size), Image.BICUBIC),
            dtype=np.float32,
        ) / 255.0
        acc += tile * amp
        total += amp
        amp *= 0.5
    return acc / total


def grade(src: Path, tint: tuple[float, float, float], blur: float, seed: int) -> Image.Image:
    img = Image.open(src).convert("RGB").resize((1024, 1024), Image.Resampling.BICUBIC)
    soft = img.filter(ImageFilter.GaussianBlur(radius=blur))
    mixed = Image.blend(img, soft, 0.48)
    mixed = ImageEnhance.Color(mixed).enhance(0.28)
    arr = np.asarray(mixed, dtype=np.float32) / 255.0
    luma = arr[:, :, 0] * 0.30 + arr[:, :, 1] * 0.55 + arr[:, :, 2] * 0.15
    macro = fbm(1024, seed)
    value = np.clip(0.34 + luma * 0.52 + (macro - 0.5) * 0.16, 0.16, 0.82)
    tint_v = np.array(tint, dtype=np.float32)
    rgb = value[:, :, None] * tint_v[None, None, :]
    # Keep a little of the softened source so stones still read as stones.
    rgb = rgb * 0.72 + arr * tint_v[None, None, :] * 0.28
    rgb = np.clip(rgb, 0.0, 1.0)
    return Image.fromarray((rgb * 255).astype(np.uint8), "RGB")


def main() -> None:
    for i, (src, name, tint, blur) in enumerate(JOBS):
        out = OUT / name
        grade(src, tint, blur, 11 + i * 9).save(out, "PNG")
        print(out)


if __name__ == "__main__":
    main()
