#!/bin/bash
# 4장 인물·몬스터·보스 판을 잘라 게임 크기로 줄인다(원본이 있는 것만). 크기는 3장 그림에 맞췄다:
#   주인공 걷기 키 54, 나나·철수 45 → 돌쇠 60(주인공보다 머리 하나 큼) · 마을 사람 32–56 · 작은 몬스터 22 · 큰 보스 110–140
# 쓰는 법: bash tools/slice_ch4.sh   그다음 py tools/sync_assets.py
ROOT="/d/어쩌다이세계Re"; cd "$ROOT"
S=tools/slice_sheet.py
one() { [ -f "$1" ] || { echo "없음: $1"; return 1; }; }

# 돌쇠: 판1(걷기)로 비율을 재고 나머지 판에 같은 비율
if one "$(ls art/dolsoe/원본/판1-*.png 2>/dev/null)"; then
  sc=$(py $S "$(ls art/dolsoe/원본/판1-*.png)" 4 4 art/dolsoe/dolsoe_01.png --frame 96 --height 60 | grep -o "[0-9]\.[0-9]*" | head -1)
  echo "돌쇠 비율 $sc"
  for n in 2 3 4 5; do
    f=$(ls art/dolsoe/원본/판$n-*.png 2>/dev/null) && py $S "$f" 4 4 art/dolsoe/dolsoe_0$n.png --frame 96 --scale $sc
  done
fi
# 마을 사람(두 사람씩 한 판)
V=art/villagers/원본
f=$(ls $V/판11-*.png 2>/dev/null) && py $S "$f" 4 4 art/villagers/villagers_11.png --frame 96 --row-heights 44,44,52,52 --row-ref 0,0,2,2
f=$(ls $V/판12-*.png 2>/dev/null) && py $S "$f" 4 4 art/villagers/villagers_12.png --frame 96 --row-heights 32,32,52,52 --row-ref 0,0,2,2
f=$(ls $V/판13-*.png 2>/dev/null) && py $S "$f" 4 4 art/villagers/villagers_13.png --frame 96 --row-heights 54,54,56,56 --row-ref 0,0,2,2
# 작은 몬스터(6×6, 64칸)
for k in snow:26 penguin:22 icebat:20; do
  m=${k%%:*}; h=${k##*:}
  f=$(ls art/small_$m/원본/판1-*.png 2>/dev/null) && mkdir -p art/$m && py $S "$f" 6 6 art/$m/${m}_01.png --frame 64 --height $h --ref-rows 0
done
# 큰 보스(3×3, 224칸): 판1 첫 줄로 비율을 재고 나머지 판에 같은 비율
for k in golem:120 yeti:140; do
  m=${k%%:*}; h=${k##*:}
  f=$(ls art/$m/원본/판1-*.png 2>/dev/null) || continue
  mkdir -p art/$m
  sc=$(py $S "$f" 3 3 art/$m/${m}_01.png --frame 224 --height $h --ref-rows 0 | grep -o "[0-9]\.[0-9]*" | head -1)
  echo "$m 비율 $sc"
  for n in 2 3; do
    g=$(ls art/$m/원본/판$n-*.png 2>/dev/null) && py $S "$g" 3 3 art/$m/${m}_0$n.png --frame 224 --scale $sc
  done
done
echo "자르기 끝"
