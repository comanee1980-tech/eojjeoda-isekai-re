#!/bin/bash
# 11장 국장 판3·소품·한 장 그림을 게임 크기로 만든다(원본이 있는 것만).
# 쓰는 법: bash tools/slice_ch11.sh   그다음 py tools/sync_assets.py
ROOT="/d/어쩌다이세계Re"; cd "$ROOT"
S=tools/slice_sheet.py
# 국장(4×4, 96칸): 판1 첫 줄로 비율을 재고 판3에 같은 비율(판1 결과는 다시 써도 같다)
f=$(ls art/gukjang/원본/판1-*.png 2>/dev/null) && {
  sc=$(py $S "$f" 4 4 art/gukjang/gukjang_01.png --frame 96 --height 58 --ref-rows 0 | grep -o "[0-9]\.[0-9]*" | head -1)
  echo "국장 비율 $sc"
  g=$(ls art/gukjang/원본/판3-*.png 2>/dev/null) && py $S "$g" 4 4 art/gukjang/gukjang_03.png --frame 96 --scale $sc
}
py - <<'PY'
import os
import numpy as np
from PIL import Image
for n in ("line11", "counters11", "mungge11", "giant11", "drawer11", "dawn11"):
    src = f"art/bg/원본/{n}.png"
    if os.path.exists(src):
        Image.open(src).convert("RGB").resize((1280, 720), Image.LANCZOS).save(f"art/bg/{n}.png")
# 소품 여섯(3×2, 분홍 바탕) → 칸마다 잘라 투명하게
src = "art/item/원본/props11.png"
if os.path.exists(src):
    a = np.asarray(Image.open(src).convert("RGB")).astype(int)
    mag = (a[..., 0] > 170) & (a[..., 1] < 120) & (a[..., 2] > 170)
    rgba = Image.fromarray(np.dstack([a, np.where(mag, 0, 255)]).astype(np.uint8), "RGBA")
    w, h = rgba.size
    os.makedirs("game/art/prop", exist_ok=True)
    names = [("counter", 120), ("curtain", 220), ("icewall", 150), ("stamp", 56), ("paper", 40), ("desk", 140)]
    for i, (name, size) in enumerate(names):
        cx, cy = i % 3, i // 3
        c = rgba.crop((cx * w // 3, cy * h // 2, (cx + 1) * w // 3, (cy + 1) * h // 2))
        c = c.crop(c.getbbox())
        c.thumbnail((size, size), Image.LANCZOS)
        c.save(f"game/art/prop/{name}11.png")
print("11장 자르기 끝")
PY
