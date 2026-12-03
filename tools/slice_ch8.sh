#!/bin/bash
# 8장 국장·좀벌레 판과 한 장 그림·인정서 바탕·얼굴 판을 게임 크기로 만든다(원본이 있는 것만).
# 쓰는 법: bash tools/slice_ch8.sh   그다음 py tools/make_drop_icons.py, py tools/sync_assets.py
ROOT="/d/어쩌다이세계Re"; cd "$ROOT"
S=tools/slice_sheet.py
# 국장(4×4, 96칸): 주인공과 같은 키. 판1 첫 줄로 비율을 재고 판2에 같은 비율
f=$(ls art/gukjang/원본/판1-*.png 2>/dev/null) && {
  sc=$(py $S "$f" 4 4 art/gukjang/gukjang_01.png --frame 96 --height 58 --ref-rows 0 | grep -o "[0-9]\.[0-9]*" | head -1)
  echo "국장 비율 $sc"
  g=$(ls art/gukjang/원본/판2-*.png 2>/dev/null) && py $S "$g" 4 4 art/gukjang/gukjang_02.png --frame 96 --scale $sc
}
# 좀벌레(6×6, 64칸)
f=$(ls art/small_silver/원본/판1-*.png 2>/dev/null) && mkdir -p art/silver && py $S "$f" 6 6 art/silver/silver_01.png --frame 64 --height 13 --ref-rows 0
py - <<'PY'
import os
import numpy as np
from PIL import Image
for n in ("director_room", "retire_envelope", "meadow_alone"):
    src = f"art/bg/원본/{n}.png"
    if os.path.exists(src):
        Image.open(src).convert("RGB").resize((1280, 720), Image.LANCZOS).save(f"art/bg/{n}.png")
def key(src, size, dst):
    a = np.asarray(Image.open(src).convert("RGB").resize(size, Image.LANCZOS)).astype(int)
    mag = (a[..., 0] > 170) & (a[..., 1] < 120) & (a[..., 2] > 170)
    Image.fromarray(np.dstack([a, np.where(mag, 0, 255)]).astype(np.uint8), "RGBA").save(dst)
if os.path.exists("art/bg/원본/gold_paper.png"):
    im = Image.open("art/bg/원본/gold_paper.png").convert("RGB")
    a = np.asarray(im).astype(int)
    mag = (a[..., 0] > 170) & (a[..., 1] < 120) & (a[..., 2] > 170)
    ys, xs = np.where(~mag)
    im.crop((xs.min(), ys.min(), xs.max() + 1, ys.max() + 1)).save("art/bg/원본/gold_paper_crop.png")
    key("art/bg/원본/gold_paper_crop.png", (460, 480), "art/bg/gold_paper.png")
if os.path.exists("art/portrait/원본/판10-8장-국장.png"):
    key("art/portrait/원본/판10-8장-국장.png", (288, 288), "art/portrait/portrait_10.png")
print("one-shot done")
PY
echo "자르기 끝"
