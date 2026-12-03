#!/bin/bash
# 10장 격식 보스 판·국왕왕비 판·한 장 그림·얼굴 판을 게임 크기로 만든다(원본이 있는 것만).
# 쓰는 법: bash tools/slice_ch10.sh   그다음 py tools/sync_assets.py
ROOT="/d/어쩌다이세계Re"; cd "$ROOT"
S=tools/slice_sheet.py
V=art/villagers/원본
f=$(ls $V/판23-*.png 2>/dev/null) && py $S "$f" 4 4 art/villagers/villagers_23.png --frame 96 --row-heights 58,58,56,56 --row-ref 0,0,2,2
# 근위대장 격식(3×3, 224칸): 판1 첫 줄로 비율을 재고 나머지 판에 같은 비율
f=$(ls art/gyeoksik/원본/판1-*.png 2>/dev/null) && {
  sc=$(py $S "$f" 3 3 art/gyeoksik/gyeoksik_01.png --frame 224 --height 150 --ref-rows 0 | grep -o "[0-9]\.[0-9]*" | head -1)
  echo "격식 비율 $sc"
  for n in 2 3 4 5; do
    g=$(ls art/gyeoksik/원본/판$n-*.png 2>/dev/null) && py $S "$g" 3 3 art/gyeoksik/gyeoksik_0$n.png --frame 224 --scale $sc
  done
}
py - <<'PY'
import os
import numpy as np
from PIL import Image
for n in ("lulu_room10", "royals10", "sign10", "books10", "tower10", "torches10"):
    src = f"art/bg/원본/{n}.png"
    if os.path.exists(src):
        Image.open(src).convert("RGB").resize((1280, 720), Image.LANCZOS).save(f"art/bg/{n}.png")
def key(src, size, dst):
    a = np.asarray(Image.open(src).convert("RGB").resize(size, Image.LANCZOS)).astype(int)
    mag = (a[..., 0] > 170) & (a[..., 1] < 120) & (a[..., 2] > 170)
    Image.fromarray(np.dstack([a, np.where(mag, 0, 255)]).astype(np.uint8), "RGBA").save(dst)
if os.path.exists("art/portrait/원본/판11-10장-왕가.png"):
    key("art/portrait/원본/판11-10장-왕가.png", (288, 288), "art/portrait/portrait_11.png")
print("one-shot done")
PY
echo "자르기 끝"
