"""화면 틀 그림(art/ui/원본/*.png)을 게임용으로 다듬는다.

원본은 색 표시가 든 판이다: 바깥은 초록(#00FF00), 얼굴·아이콘 자리는 하늘색(#00FFFF), 막대 자리는 분홍(#FF00FF).
- 틀만 잘라 내고, 정한 너비로 줄인다.
- 초록·하늘색·분홍 자리는 투명하게 뚫는다(게임에서 그 밑에 얼굴과 막대를 그리고 틀을 위에 얹는다).
- 자리들의 네모를 game/data/ui_frames.json에 적는다: portrait(가장 큰 하늘색), icons(작은 하늘색, 위→아래), bars(분홍, 위→아래).

쓰는 법: py tools/make_ui.py
"""
import json
import os
import sys
from collections import deque
import numpy as np
from PIL import Image

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
FRAMES = {"player_frame": 184, "member_frame": 118}   # 이름: 게임에서의 너비(640×360 기준)


def components(mask):
    h, w = mask.shape
    seen = np.zeros_like(mask)
    out = []
    for y, x in zip(*np.nonzero(mask)):
        if seen[y, x]:
            continue
        q = deque([(y, x)])
        seen[y, x] = True
        ys, xs = [y], [x]
        while q:
            cy, cx = q.popleft()
            for ny, nx in ((cy + 1, cx), (cy - 1, cx), (cy, cx + 1), (cy, cx - 1)):
                if 0 <= ny < h and 0 <= nx < w and mask[ny, nx] and not seen[ny, nx]:
                    seen[ny, nx] = True
                    q.append((ny, nx))
                    ys.append(ny)
                    xs.append(nx)
        if len(ys) > 30:
            out.append((min(xs), min(ys), max(xs) + 1, max(ys) + 1, len(ys)))
    return out


def build(name, width, info):
    im = np.asarray(Image.open(f"art/ui/원본/{name}.png").convert("RGB")).astype(int)
    r, g, b = im[..., 0], im[..., 1], im[..., 2]
    green = (g > 200) & (r < 90) & (b < 90)
    cyan = (g > 200) & (b > 200) & (r < 90)
    mag = (r > 200) & (b > 200) & (g < 90)
    ys, xs = np.nonzero(~green)
    x0, y0, x1, y1 = xs.min(), ys.min(), xs.max() + 1, ys.max() + 1
    s = width / (x1 - x0)
    height = round((y1 - y0) * s)

    crop = Image.fromarray(im[y0:y1, x0:x1].astype(np.uint8)).resize((width, height), Image.BOX)
    hole = (green | cyan | mag)[y0:y1, x0:x1]
    alpha = np.asarray(Image.fromarray(np.where(hole, 0, 255).astype(np.uint8)).resize((width, height), Image.BOX))
    rgba = np.dstack([np.asarray(crop), np.where(alpha > 140, 255, 0)]).astype(np.uint8)
    os.makedirs("game/art/ui", exist_ok=True)
    Image.fromarray(rgba, "RGBA").save(f"game/art/ui/{name}.png")

    def rects(mask):
        out = []
        for a, b_, c, d, n in components(mask[y0:y1, x0:x1]):
            out.append([round(a * s), round(b_ * s), round((c - a) * s), round((d - b_) * s), n])
        return out

    cy = sorted(rects(cyan), key=lambda q: -q[4])
    mg = sorted(rects(mag), key=lambda q: q[1])
    info[name] = {"size": [width, height], "portrait": cy[0][:4],
                  "icons": [q[:4] for q in sorted(cy[1:], key=lambda q: q[1])],
                  "bars": [q[:4] for q in mg]}
    print(name, info[name])


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    os.chdir(ROOT)
    info = {}
    for n, w in FRAMES.items():
        build(n, w, info)
    with open("game/data/ui_frames.json", "w", encoding="utf-8") as f:
        json.dump(info, f, ensure_ascii=False, indent=1)
