#!/bin/bash
# 배치 그림(art/bg/<구역>/배치.png)을 N×N 조각으로 나눠 조각마다 자세히 다시 그린다.
# 쓰는 법: bash tools/gen_town.sh <구역> <N> <조각들 "행,열" ...>   (예: bash tools/gen_town.sh 마을 5 2,2 0,0)
#          bash tools/gen_town.sh <구역> <N> all [한 번에 몇 장]        (없는 조각만 전부, 기본 3장씩)
# 결과: art/bg/<구역>/조각/r<행>c<열>.png (뽑은 그대로), 참고로 준 확대 조각은 art/bg/<구역>/확대/
ROOT="/d/어쩌다이세계Re"; cd "$ROOT"
A="$1"; N="$2"; shift 2
D="art/bg/$A"; LOG="${TMPDIR:-/tmp}/town_$$"; mkdir -p "$LOG" "$D/조각" "$D/확대"
PROMPT="Generate one image with the image generation tool. The FIRST attached image is a blurry enlarged crop of one section of a pixel art map. Redraw this exact section as a crisp, fully detailed pixel art background for a top-down 2D RPG, 16:9 landscape, in the pixel art style, palette, outline weight and level of detail of the SECOND attached image (a style reference screenshot only; ignore its content and its characters). Keep EVERY building, roof, door, road, path, fence, tree, bush, rock, cliff, river, pond and object in exactly the same position, size, shape and color as in the first image; do not move, add or remove anything and do not change the framing or zoom. Be especially faithful along all four edges of the image: anything that is cut off by an edge must stay cut off at exactly the same place, because this image will be tiled next to its neighbours. Only sharpen and add fine detail: roof tiles, timber frames, windows, cobblestones, grass tufts, flowers, leaves, water ripples, rock cracks. No people, no animals, no text, no letters, no UI. Crisp pixel art, clean outlines, no anti-aliasing blur. ${TOWN_EXTRA}"

one() {
  r=$1; c=$2
  py - "$D" "$N" "$r" "$c" <<'EOF'
import sys
from PIL import Image
d,n,r,c=sys.argv[1],int(sys.argv[2]),int(sys.argv[3]),int(sys.argv[4])
im=Image.open(d+'/배치.png').convert('RGB'); W,H=im.size
box=(round(c*W/n),round(r*H/n),round((c+1)*W/n),round((r+1)*H/n))
im.crop(box).resize((1672,941),Image.LANCZOS).save(f'{d}/확대/r{r}c{c}.png')
EOF
  codex exec --skip-git-repo-check --image="$ROOT/$D/확대/r${r}c${c}.png" --image="$ROOT/art/시안/A-도트.png" "$PROMPT" > "$LOG/r${r}c${c}.log" 2>&1
  sid=$(grep -i "session id" "$LOG/r${r}c${c}.log" | head -1 | awk '{print $3}')
  f=$(ls "$HOME/.codex/generated_images/$sid"/*.png 2>/dev/null | head -1)
  if [ -n "$f" ]; then cp "$f" "$D/조각/r${r}c${c}.png"; echo "$A r${r}c${c} 됨"; else echo "$A r${r}c${c} 실패"; tail -2 "$LOG/r${r}c${c}.log"; fi
}

if [ "$1" = "all" ]; then
  P="${2:-3}"; k=0
  for r in $(seq 0 $((N-1))); do for c in $(seq 0 $((N-1))); do
    [ -f "$D/조각/r${r}c${c}.png" ] && continue
    one $r $c & k=$((k+1)); [ $((k % P)) -eq 0 ] && wait
  done; done; wait
else
  for rc in "$@"; do one ${rc%,*} ${rc#*,} & done; wait
fi
echo "$A 끝"
