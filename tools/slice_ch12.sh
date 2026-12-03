#!/bin/bash
# 12장 한 장 그림·소품을 게임 크기로 만든다(원본이 있는 것만).
# 쓰는 법: bash tools/slice_ch12.sh   그다음 py tools/sync_assets.py
ROOT="/d/어쩌다이세계Re"; cd "$ROOT"
py - <<'PY'
import os
import numpy as np
from PIL import Image
for n in ("approve12", "callboard12", "farewell12", "home12", "office_front12", "chicken12",
          "board12", "rainbow12", "opendoor12", "friday12", "sign12"):
    src = f"art/bg/원본/{n}.png"
    if os.path.exists(src):
        Image.open(src).convert("RGB").resize((1280, 720), Image.LANCZOS).save(f"art/bg/{n}.png")
# 소품 둘(2×1, 분홍 바탕) → 칸마다 잘라 투명하게
src = "art/item/원본/props12.png"
if os.path.exists(src):
    a = np.asarray(Image.open(src).convert("RGB")).astype(int)
    mag = (a[..., 0] > 170) & (a[..., 1] < 120) & (a[..., 2] > 170)
    rgba = Image.fromarray(np.dstack([a, np.where(mag, 0, 255)]).astype(np.uint8), "RGBA")
    w, h = rgba.size
    os.makedirs("game/art/prop", exist_ok=True)
    for i, (name, size) in enumerate([("exitdoor", 150), ("mydesk", 130)]):
        c = rgba.crop((i * w // 2, 0, (i + 1) * w // 2, h))
        c = c.crop(c.getbbox())
        c.thumbnail((size, size), Image.LANCZOS)
        c.save(f"game/art/prop/{name}12.png")
print("12장 자르기 끝")
PY
