#!/bin/bash
# 7장 인물·몬스터·보스 판과 한 장 그림·얼굴 판·아이콘을 게임 크기로 만든다(원본이 있는 것만).
# 쓰는 법: bash tools/slice_ch7.sh   그다음 py tools/sync_assets.py
ROOT="/d/어쩌다이세계Re"; cd "$ROOT"
S=tools/slice_sheet.py
V=art/villagers/원본
f=$(ls $V/판20-*.png 2>/dev/null) && py $S "$f" 4 4 art/villagers/villagers_20.png --frame 96 --row-heights 52,52,58,58 --row-ref 0,0,2,2
f=$(ls $V/판21-*.png 2>/dev/null) && py $S "$f" 4 4 art/villagers/villagers_21.png --frame 96 --row-heights 56,56,52,52 --row-ref 0,0,2,2
f=$(ls $V/판22-*.png 2>/dev/null) && py $S "$f" 4 4 art/villagers/villagers_22.png --frame 96 --row-heights 54,52,50,52 --row-ref 0,1,2,3
# 작은 몬스터(6×6, 64칸)
for k in ticket:22 mimic:28; do
  m=${k%%:*}; h=${k##*:}
  f=$(ls art/small_$m/원본/판1-*.png 2>/dev/null) && mkdir -p art/$m && py $S "$f" 6 6 art/$m/${m}_01.png --frame 64 --height $h --ref-rows 0
done
# 스테이플(3×3, 224칸): 판1 첫 줄로 비율을 재고 나머지 판에 같은 비율
f=$(ls art/staple/원본/판1-*.png 2>/dev/null) && {
  sc=$(py $S "$f" 3 3 art/staple/staple_01.png --frame 224 --height 150 --ref-rows 0 | grep -o "[0-9]\.[0-9]*" | head -1)
  echo "스테이플 비율 $sc"
  for n in 2 3; do
    g=$(ls art/staple/원본/판$n-*.png 2>/dev/null) && py $S "$g" 3 3 art/staple/staple_0$n.png --frame 224 --scale $sc
  done
}
# 한 장 그림·두루마리·얼굴 판
py - <<'PY'
import os
import numpy as np
from PIL import Image
for n, size in [("exam_room", (1280, 720)), ("guards_kneel", (1280, 720)), ("elevator_down", (1280, 720))]:
    src = f"art/bg/원본/{n}.png"
    if os.path.exists(src):
        Image.open(src).convert("RGB").resize(size, Image.LANCZOS).save(f"art/bg/{n}.png")
def key(src, size, dst):
    a = np.asarray(Image.open(src).convert("RGB").resize(size, Image.LANCZOS)).astype(int)
    mag = (a[..., 0] > 170) & (a[..., 1] < 120) & (a[..., 2] > 170)
    Image.fromarray(np.dstack([a, np.where(mag, 0, 255)]).astype(np.uint8), "RGBA").save(dst)
if os.path.exists("art/bg/원본/contract_scroll.png"):
    key("art/bg/원본/contract_scroll.png", (480, 500), "art/bg/contract_scroll.png")
if os.path.exists("art/portrait/원본/판9-7장-아홉.png"):
    key("art/portrait/원본/판9-7장-아홉.png", (288, 288), "art/portrait/portrait_09.png")
print("한 장 그림 끝")
PY
echo "자르기 끝"
