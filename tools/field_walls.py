"""들판의 막는 곳을 손으로 적은 표로 지도를 만든다(마을은 tools/town_walls.py).

표: tools/walls/<구역>.py 안에
  R   = [(왼쪽, 위, 오른쪽, 아래), ...]          막는 네모
  L   = [([(x, y), (x, y), ...], 굵기), ...]      막는 선(울타리·담장). 선을 따라 가림 띠도 생긴다
  OCC = [((왼쪽, 위, 오른쪽, 아래), 밑동y), ...]  뒤에 서면 가려지는 물건(바위·헛간 등, 없어도 됨)
나무 잎사귀 가림은 그림 도구가 칠한 잎사귀 지도(잎사귀-원본.png)를 쓴다.
좌표는 구역 그림(1920×1080) 기준.

쓰는 법: py tools/field_walls.py [구역...]   (기본: tools/walls 안의 표 전부)
결과: art/bg/<구역>/walk.png, occ.png, _막힘확인.png
"""
import os
import sys
import numpy as np
from PIL import Image, ImageDraw

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
W, H, CELL = 1920, 1080, 4


def load_table(area):
    env = {}
    with open(f"tools/walls/{area}.py", encoding="utf-8") as f:
        exec(f.read(), env)
    return env.get("R", []), env.get("L", []), env.get("OCC", [])


def wall_occ(L):
    out = []
    for pts, w in L:
        h = 40 if w >= 8 else 26
        for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
            n = max(1, int(max(abs(x1 - x0), abs(y1 - y0)) / 4))
            for k in range(n + 1):
                x = x0 + (x1 - x0) * k / n
                y = y0 + (y1 - y0) * k / n
                out.append(((int(x - 3), int(y - h), int(x + 3), int(y + 2)), int(y + 2)))
    return out


def build(area):
    R, L, OCC = load_table(area)
    d_ = f"art/bg/{area}"
    m = Image.new("L", (W, H), 255)
    d = ImageDraw.Draw(m)
    for x0, y0, x1, y1 in R:
        d.rectangle((x0, y0, x1, y1), fill=0)
    for pts, w in L:
        d.line(pts, fill=0, width=w, joint="curve")
        r = w / 2
        for x, y in pts:
            d.ellipse((x - r, y - r, x + r, y + r), fill=0)
    small = m.resize((W // CELL, H // CELL), Image.BOX).point(lambda v: 255 if v > 127 else 0)
    small.save(f"{d_}/walk.png")

    # 가림
    ow, oh = W // 2, H // 2
    base = np.zeros((oh, ow), np.int32)
    for (x0, y0, x1, y1), b in list(OCC) + wall_occ(L):
        sl = base[max(0, y0) // 2:y1 // 2 + 1, max(0, x0) // 2:x1 // 2 + 1]
        np.maximum(sl, b, out=sl)
    full_p = f"{d_}/막힘-원본.png"
    if os.path.exists(full_p):
        full = np.asarray(Image.open(full_p).convert("L").resize((ow, oh), Image.BOX)) < 128
        # 창문·문처럼 물건 안의 작은 구멍(16픽셀 이하)은 메운다: 불렸다가 깎기
        def sh(m, dx, dy):
            o = np.zeros_like(m)
            h_, w_ = m.shape
            o[max(0, dy):h_ + min(0, dy), max(0, dx):w_ + min(0, dx)] = m[max(0, -dy):h_ + min(0, -dy), max(0, -dx):w_ + min(0, -dx)]
            return o
        clo = full.copy()
        for _ in range(4):
            clo = clo | sh(clo, 1, 0) | sh(clo, -1, 0) | sh(clo, 0, 1) | sh(clo, 0, -1)
        for _ in range(4):
            clo = clo & sh(clo, 1, 0) & sh(clo, -1, 0) & sh(clo, 0, 1) & sh(clo, 0, -1)
        base[~(full | clo)] = 0               # 물건이 그려진 픽셀만 가린다
    can = f"{d_}/잎사귀-원본.png"
    if os.path.exists(can):
        c = np.asarray(Image.open(can).convert("L").resize((ow, oh), Image.BOX)) < 128
        for x in range(ow):
            col = c[:, x]
            y = oh - 1
            while y >= 0:
                if not col[y]:
                    y -= 1
                    continue
                y1 = y
                while y >= 0 and col[y]:
                    y -= 1
                b = (y1 + 1) * 2 + 30
                sl = base[min(y1 + 1, y + 1 + 12):y1 + 1, x]
                np.maximum(sl, b, out=sl)
    occ = np.zeros((oh, ow, 3), np.uint8)
    occ[..., 0] = base // 256
    occ[..., 1] = base % 256
    occ[..., 2] = np.where(base > 0, 255, 0)
    Image.fromarray(occ, "RGB").save(f"{d_}/occ.png")

    t = Image.open(f"{d_}/town.png").convert("RGB")
    red = Image.new("RGB", t.size, (255, 0, 0))
    Image.composite(t, Image.blend(t, red, 0.6), small.resize(t.size, Image.NEAREST)).save(f"{d_}/_막힘확인.png")
    free = np.asarray(small).mean() / 255 * 100
    print(f"{area}: 네모 {len(R)}, 선 {len(L)}, 가림 {len(OCC)}, 걸을 수 있는 곳 {free:.0f}%")


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    os.chdir(ROOT)
    areas = sys.argv[1:] or [f[:-3] for f in os.listdir("tools/walls") if f.endswith(".py")]
    for a in areas:
        build(a)
