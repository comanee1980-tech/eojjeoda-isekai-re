#!/bin/bash
# 6장 인물·몬스터·보스 판과 한 장 그림·얼굴 판·아이콘을 게임 크기로 만든다(원본이 있는 것만).
# 쓰는 법: bash tools/slice_ch6.sh   그다음 py tools/sync_assets.py
ROOT="/d/어쩌다이세계Re"; cd "$ROOT"
S=tools/slice_sheet.py
V=art/villagers/원본
f=$(ls $V/판17-*.png 2>/dev/null) && py $S "$f" 4 4 art/villagers/villagers_17.png --frame 96 --row-heights 50,50,52,52 --row-ref 0,0,2,2
f=$(ls $V/판18-*.png 2>/dev/null) && py $S "$f" 4 4 art/villagers/villagers_18.png --frame 96 --row-heights 54,54,53,53 --row-ref 0,0,2,2
f=$(ls $V/판19-*.png 2>/dev/null) && py $S "$f" 4 4 art/villagers/villagers_19.png --frame 96 --row-heights 52,50,48,48 --row-ref 0,1,2,2
# 작은 몬스터(6×6, 64칸)
for k in paper:24 boar:20; do
  m=${k%%:*}; h=${k##*:}
  f=$(ls art/small_$m/원본/판1-*.png 2>/dev/null) && mkdir -p art/$m && py $S "$f" 6 6 art/$m/${m}_01.png --frame 64 --height $h --ref-rows 0
done
# 인주(3×3, 224칸): 판1 첫 줄로 비율을 재고 나머지 판에 같은 비율
f=$(ls art/injoo/원본/판1-*.png 2>/dev/null) && {
  sc=$(py $S "$f" 3 3 art/injoo/injoo_01.png --frame 224 --height 135 --ref-rows 0 | grep -o "[0-9]\.[0-9]*" | head -1)
  echo "인주 비율 $sc"
  for n in 2 3; do
    g=$(ls art/injoo/원본/판$n-*.png 2>/dev/null) && py $S "$g" 3 3 art/injoo/injoo_0$n.png --frame 224 --scale $sc
  done
}
# 한 장 그림·얼굴 판
py - <<'PY'
import os
from PIL import Image
for n, size in [("bonfire_night", (1280, 720)), ("ledger_hall", (1280, 720)), ("capital_near", (960, 412))]:
    src = f"art/bg/원본/{n}.png"
    if os.path.exists(src):
        Image.open(src).convert("RGB").resize(size, Image.LANCZOS).save(f"art/bg/{n}.png")
src = "art/portrait/원본/판8-6장-아홉.png"
if os.path.exists(src):
    import numpy as np
    a = np.asarray(Image.open(src).convert("RGB").resize((288, 288), Image.LANCZOS)).astype(int)
    mag = (a[..., 0] > 170) & (a[..., 1] < 120) & (a[..., 2] > 170)
    Image.fromarray(np.dstack([a, np.where(mag, 0, 255)]).astype(np.uint8), "RGBA").save("art/portrait/portrait_08.png")
print("한 장 그림 끝")
PY
echo "자르기 끝"
