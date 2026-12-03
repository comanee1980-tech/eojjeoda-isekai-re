#!/bin/bash
# 9장 한 장 그림·반쯤 허문 얼음벽·소품을 게임 크기로 만든다(원본이 있는 것만).
# 쓰는 법: bash tools/slice_ch9.sh   그다음 py tools/make_drop_icons.py, py tools/sync_assets.py
ROOT="/d/어쩌다이세계Re"; cd "$ROOT"
py - <<'PY'
import os
import numpy as np
from PIL import Image
for n in ("inn_lying", "inn_meal", "well_dusk", "tie_mirror"):
    src = f"art/bg/원본/{n}.png"
    if os.path.exists(src):
        Image.open(src).convert("RGB").resize((1280, 720), Image.LANCZOS).save(f"art/bg/{n}.png")
# 설인 둥지 얼음벽: 원래 지도와 같은 크기로
src = "art/bg/설인둥지/원본/town_wall9.png"
if os.path.exists(src):
    Image.open(src).convert("RGB").resize((1920, 1080), Image.LANCZOS).save("art/bg/yetinest_wall9.png")
# 소품 셋(3×1, 분홍 바탕) → 칸마다 잘라 투명하게
src = "art/item/원본/props9.png"
if os.path.exists(src):
    a = np.asarray(Image.open(src).convert("RGB")).astype(int)
    mag = (a[..., 0] > 170) & (a[..., 1] < 120) & (a[..., 2] > 170)
    rgba = Image.fromarray(np.dstack([a, np.where(mag, 0, 255)]).astype(np.uint8), "RGBA")
    w, h = rgba.size
    os.makedirs("game/art/prop", exist_ok=True)
    for i, name in enumerate(("target", "stump", "stall")):
        c = rgba.crop((i * w // 3, 0, (i + 1) * w // 3, h))
        c = c.crop(c.getbbox())
        c.thumbnail((96, 96), Image.LANCZOS)
        c.save(f"game/art/prop/{name}9.png")
print("9장 자르기 끝")
PY
