"""조각을 이어 붙인 구역 그림(town.png)의 조각마다 다른 밝기를 배치 그림(배치.png)의 큰 밝기에 맞춘다.
조각 크기보다 큰 흐림으로 두 그림의 밝기 비를 구해 곱한다(자잘한 그림은 그대로). 원래 그림은 town_seams.png로 남긴다.
쓰는 법: py tools/fix_seams.py <구역들> [--blur 70]"""
import os
import sys
import numpy as np
from PIL import Image, ImageFilter

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")


def fix(area, blur=24, n=5):
    d = f"art/bg/{area}"
    src = f"{d}/town_seams.png" if os.path.exists(f"{d}/town_seams.png") else f"{d}/town.png"
    town = Image.open(src).convert("RGB")
    if src.endswith("town.png"):
        town.save(f"{d}/town_seams.png")
    # 조각(5×5)마다 곱할 색 이득. 이웃한 조각끼리 경계 띠(16px) 평균 색이 같아지게 풀고(최소제곱, 이리저리 되풀이),
    # 전체 평균은 1에 묶는다. 칸 경계는 조금 흐려서 부드럽게 잇는다
    t = np.asarray(town).astype(float)
    H, W = t.shape[:2]
    S = 16
    ys = [r * H // n for r in range(n + 1)]
    xs = [c * W // n for c in range(n + 1)]
    pairs = []                                   # (r1, c1, a, r2, c2, b): 경계 양쪽 띠 평균
    for r in range(n):
        for c in range(n):
            if c + 1 < n:
                x = xs[c + 1]
                pairs.append((r, c, t[ys[r]:ys[r + 1], x - S:x].reshape(-1, 3).mean(0), r, c + 1, t[ys[r]:ys[r + 1], x:x + S].reshape(-1, 3).mean(0)))
            if r + 1 < n:
                y = ys[r + 1]
                pairs.append((r, c, t[y - S:y, xs[c]:xs[c + 1]].reshape(-1, 3).mean(0), r + 1, c, t[y:y + S, xs[c]:xs[c + 1]].reshape(-1, 3).mean(0)))
    g = np.ones((n, n, 3))
    lam = 0.02
    for _ in range(400):
        for r in range(n):
            for c in range(n):
                num = lam * np.ones(3) * 1.0
                den = lam * np.ones(3)
                for (r1, c1, a1, r2, c2, b2) in pairs:
                    if (r1, c1) == (r, c):
                        num += a1 * g[r2, c2] * b2
                        den += a1 * a1
                    elif (r2, c2) == (r, c):
                        num += b2 * g[r1, c1] * a1
                        den += b2 * b2
                g[r, c] = num / den
        g /= g.reshape(-1, 3).mean(0)
    g = np.clip(g, 0.75, 1.3)
    gain = np.ones_like(t)
    for r in range(n):
        for c in range(n):
            gain[ys[r]:ys[r + 1], xs[c]:xs[c + 1]] = g[r, c]
    gi = Image.fromarray(np.clip(gain * 100.0, 0, 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(blur))
    out = np.clip(t * (np.asarray(gi).astype(float) / 100.0), 0, 255).astype(np.uint8)
    Image.fromarray(out).save(f"{d}/town.png")
    print(area, "이음매 밝기 맞춤")


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    os.chdir(ROOT)
    b = 24
    if "--blur" in sys.argv:
        b = int(sys.argv[sys.argv.index("--blur") + 1])
    for a in [x for x in sys.argv[1:] if not x.startswith("--") and not x.isdigit()]:
        fix(a, b)
