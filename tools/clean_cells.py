"""판의 칸마다 가장 큰 덩어리와 떨어져 칸 가장자리에 붙은 작은 조각(옆 칸에서 묻어 온 것)을 지운다.
쓰는 법: py tools/clean_cells.py <판.png> <칸 크기> [작다고 볼 픽셀 수, 기본 120]"""
import sys
import numpy as np
from PIL import Image


def parts(m):
    seen = np.zeros_like(m); out = []
    H, W = m.shape
    for y0, x0 in zip(*np.nonzero(m)):
        if seen[y0, x0]:
            continue
        st, p = [(y0, x0)], []
        seen[y0, x0] = True
        while st:
            y, x = st.pop(); p.append((y, x))
            for yy in (y - 1, y, y + 1):
                for xx in (x - 1, x, x + 1):
                    if 0 <= yy < H and 0 <= xx < W and m[yy, xx] and not seen[yy, xx]:
                        seen[yy, xx] = True; st.append((yy, xx))
        out.append(p)
    return out


def main():
    path, F = sys.argv[1], int(sys.argv[2])
    lim = int(sys.argv[3]) if len(sys.argv) > 3 else 120
    a = np.asarray(Image.open(path).convert("RGBA")).copy()
    n = 0
    for r in range(a.shape[0] // F):
        for c in range(a.shape[1] // F):
            cell = a[r * F:(r + 1) * F, c * F:(c + 1) * F]
            for p in parts(cell[..., 3] > 0):
                B = 16
                edge = all(y < B or y >= F - B or x < B or x >= F - B for y, x in p)
                ys = [y for y, x in p]; xs = [x for y, x in p]
                w, h = max(xs) - min(xs) + 1, max(ys) - min(ys) + 1
                sliver = len(p) < lim and min(w, h) <= 8 and max(w, h) >= 3 * min(w, h)   # 옆 칸에서 잘려 들어온 가는 줄
                if (edge and len(p) < lim) or sliver:
                    for y, x in p:
                        cell[y, x] = 0
                    n += 1
    Image.fromarray(a, "RGBA").save(path)
    print(path, "지운 조각", n)


if __name__ == "__main__":
    main()
