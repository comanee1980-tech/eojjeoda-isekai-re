"""조각(art/bg/<구역>/조각/r<행>c<열>.png, N×N)을 384×216씩 줄여 이어 붙여 art/bg/<구역>/town.png(1920×1080)를 만든다.
쓰는 법: py tools/join_tiles.py <구역들> [--n 5]"""
import os
import sys
from PIL import Image

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")


def join(area, n=5):
    W, H = 1920 // n, 1080 // n
    big = Image.new("RGB", (1920, 1080))
    miss = []
    for r in range(n):
        for c in range(n):
            p = f"art/bg/{area}/조각/r{r}c{c}.png"
            if not os.path.exists(p):
                miss.append(f"r{r}c{c}")
                continue
            big.paste(Image.open(p).convert("RGB").resize((W, H), Image.BOX), (c * W, r * H))
    big.save(f"art/bg/{area}/town.png")
    print(area, "이음" + (f", 빠진 조각 {miss}" if miss else ""))


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    os.chdir(ROOT)
    for a in [x for x in sys.argv[1:] if not x.startswith("--")]:
        join(a)
