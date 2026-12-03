"""장비 차림 판(art/hero/<차림>/원본/판N-*.png)을 기본 판과 같은 비율로 잘라 art/hero/<차림>/hero_NN.png를 만들고,
기본 판과 나란히 붙인 확인 그림 _shots/_차림확인-<차림>-NN.png 를 남긴다.
쓰는 법: py tools/slice_hero_gear.py [차림...]   (기본: vest sword2 vest_sword2 sword3 vest_sword3)"""
import glob
import os
import re
import subprocess
import sys
import numpy as np
from PIL import Image

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
SCALE = "0.21132"     # 기본 주인공 판과 같은 비율
F = 96


def small_bits(m, limit=15):
    """m(참·거짓 칸)에서 limit보다 작은 덩어리의 자리들"""
    seen = np.zeros_like(m)
    out = []
    H, W = m.shape
    for y0, x0 in zip(*np.nonzero(m)):
        if seen[y0, x0]:
            continue
        stack, part = [(y0, x0)], []
        seen[y0, x0] = True
        while stack:
            y, x = stack.pop()
            part.append((y, x))
            for yy in range(y - 1, y + 2):
                for xx in range(x - 1, x + 2):
                    if 0 <= yy < H and 0 <= xx < W and m[yy, xx] and not seen[yy, xx]:
                        seen[yy, xx] = True
                        stack.append((yy, xx))
        if len(part) < limit:
            out += part
    return out


def small_parts(m, limit):
    """limit보다 작은 덩어리들(자리 목록의 목록)"""
    seen = np.zeros_like(m)
    out = []
    H, W = m.shape
    for y0, x0 in zip(*np.nonzero(m)):
        if seen[y0, x0]:
            continue
        stack, part = [(y0, x0)], []
        seen[y0, x0] = True
        while stack:
            y, x = stack.pop()
            part.append((y, x))
            for yy in range(y - 1, y + 2):
                for xx in range(x - 1, x + 2):
                    if 0 <= yy < H and 0 <= xx < W and m[yy, xx] and not seen[yy, xx]:
                        seen[yy, xx] = True
                        stack.append((yy, xx))
        if len(part) < limit:
            out.append(part)
    return out


def fit(base_p, gear_p):
    """칸마다 작은 점 찌꺼기를 지우고, 기본 판의 몸과 가장 잘 겹치도록 ±8px 안에서 옮긴다."""
    A = np.asarray(Image.open(base_p).convert("RGBA"))
    B = np.asarray(Image.open(gear_p).convert("RGBA")).copy()
    out = np.zeros_like(B)
    for r in range(B.shape[0] // F):
        for c in range(B.shape[1] // F):
            ys, xs = slice(r * F, (r + 1) * F), slice(c * F, (c + 1) * F)
            b = B[ys, xs].copy()
            a = A[ys, xs, 3] > 0
            m = b[..., 3] > 0
            for y, x in small_bits(m):          # 맞출 때는 작은 덩어리를 빼고 본다
                m[y, x] = False
            best, bd = -1, (0, 0)
            if a.any() and m.any():
                for dy in range(-8, 9):
                    for dx in range(-8, 9):
                        sh = np.roll(np.roll(m, dy, 0), dx, 1)
                        v = (sh & a).sum()
                        if v > best:
                            best, bd = v, (dy, dx)
            b = np.roll(np.roll(b, bd[0], 0), bd[1], 1)
            # 작은 덩어리(40px 미만) 가운데 원래 판 근처(3px)에 없는 것은 찌꺼기로 보고 지운다
            near = a.copy()
            for _ in range(3):
                near = near | np.roll(near, 1, 0) | np.roll(near, -1, 0) | np.roll(near, 1, 1) | np.roll(near, -1, 1)
            for part in small_parts(b[..., 3] > 0, 40):
                if not any(near[y, x] for y, x in part):
                    for y, x in part:
                        b[y, x] = 0
            out[ys, xs] = b
    Image.fromarray(out, "RGBA").save(gear_p)


def main():
    os.chdir(ROOT)
    kinds = sys.argv[1:] or ["vest", "sword2", "vest_sword2", "sword3", "vest_sword3", "desert", "desert_sword2", "desert_sword3", "dawn", "dawn_sword3", "dawn_sword4", "dawn_dawnsword"]
    for k in kinds:
        for src in sorted(glob.glob(f"art/hero/{k}/원본/판*.png")):
            n = int(re.search(r"판(\d+)-", os.path.basename(src)).group(1))
            out = f"art/hero/{k}/hero_{n:02d}.png"
            subprocess.run([sys.executable, "tools/slice_sheet.py", src, "4", "4", out, "--frame", "96", "--scale", SCALE],
                           check=True, capture_output=True)
            fit(f"art/hero/hero_{n:02d}.png", out)
            a = Image.open(f"art/hero/hero_{n:02d}.png").convert("RGBA")
            b = Image.open(out).convert("RGBA")
            c = Image.new("RGBA", (a.width * 2 + 8, a.height), (110, 150, 85, 255))
            c.alpha_composite(a, (0, 0))
            c.alpha_composite(b, (a.width + 8, 0))
            c.resize((c.width * 2, c.height * 2), Image.NEAREST).save(f"_shots/_차림확인-{k}-{n:02d}.png")
            print(f"{k} 판{n} -> {out}")


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    main()
