#!/bin/bash
# 주인공 판을 장비 차림으로 고쳐 그린다(같은 판을 참고 그림으로 붙이고 옷·검만 바꾸게 한다).
# 쓰는 법: bash tools/gen_hero_gear.sh <차림: vest|sword2|vest_sword2> <판 번호들>
# 결과: art/hero/<차림>/원본/판N-이름.png
ROOT="/d/어쩌다이세계Re"
KIND="$1"; shift
OUT="$ROOT/art/hero/$KIND/원본"; mkdir -p "$OUT"
LOG="${TMPDIR:-/tmp}/hero_gear_$KIND"; mkdir -p "$LOG"

VEST="He now wears a brown leather vest (sleeveless jerkin with stitched seams and two small brass buckles on the front) over his white dress shirt; the white rolled shirt sleeves, the necktie knot at the collar, the ID lanyard, slacks and shoes stay exactly as they are."
SWORD="The plain short sword in his hand is replaced by a clearly bigger iron longsword: the blade is about one and a half times as long and noticeably wider than before, with a pale blue-steel tint and a dark fuller line down the middle, a wide bright GOLD crossguard and a gold pommel. It must read as a different, better sword even when the sprite is shrunk very small. It is held exactly the same way in every frame and swing trails stay the same."
SWORD3="The plain short sword in his hand is replaced by a clearly bigger, elegant forest-steel longsword: the blade is about one and a half times as long and noticeably wider than before, a bright SILVER blade with a faint GREEN glow along its edge and a green leaf-shaped engraving near the hilt, a crossguard shaped like two curled green leaves, a dark wood grip wrapped in green cord. It must read as a different, better sword even when the sprite is shrunk very small, clearly different from a plain iron sword with a gold guard. It is held exactly the same way in every frame and swing trails stay the same."
DESERT="He now wears a light sand-colored desert traveler's coat over his white dress shirt: a loose knee-length linen coat with rolled sleeves, a soft hood hanging down his back, a wide brown cloth sash at the waist and a small water flask on a strap. The coat is OPEN at the front so his white shirt collar and his necktie are still clearly visible. Slacks and shoes stay the same."
DAWN="He now wears the DAWNLIGHT ARMOR over his white dress shirt: an old but beautiful light plate armor of warm pale-gold steel with a soft golden-orange glow along its edges, a rounded breastplate, layered shoulder guards, plated bracers and a short plated skirt over his slacks, worn leather straps. His necktie is pulled OUT over the breastplate and hangs clearly visible in front of the armor; the white shirt collar shows at the neck. Slacks below the plates and his shoes stay the same."
SWORD4="The plain short sword in his hand is replaced by a clearly bigger FROST-STEEL longsword: the blade is about one and a half times as long and noticeably wider than before, an icy pale-blue blade with white frost patterns along its edge, a crossguard shaped like two snowflake points in silver, a grip wrapped in white fur. It must read as a different, better sword even when the sprite is shrunk very small, clearly different from a gold-hilted sword or a green leaf sword. It is held exactly the same way in every frame and swing trails stay the same."
DAWNSWORD="The plain short sword in his hand is replaced by the DAWNLIGHT SWORD: a clearly bigger elegant longsword about one and a half times as long, a pale-gold blade that glows with a soft warm sunrise-orange light along its edge, a crossguard shaped like small rays of a rising sun in gold, a white-wrapped grip. His old plain short sword now hangs sheathed at his left hip. It must read as a different, legendary sword even when the sprite is shrunk very small. It is held exactly the same way in every frame and swing trails become warm golden."
case "$KIND" in
  vest) CHANGE="$VEST" ;;
  sword2) CHANGE="$SWORD" ;;
  vest_sword2) CHANGE="$VEST $SWORD" ;;
  sword3) CHANGE="$SWORD3" ;;
  desert) CHANGE="$DESERT" ;;
  desert_sword2) CHANGE="$DESERT $SWORD" ;;
  desert_sword3) CHANGE="$DESERT $SWORD3" ;;
  vest_sword3) CHANGE="$VEST $SWORD3" ;;
  dawn) CHANGE="$DAWN" ;;
  dawn_sword3) CHANGE="$DAWN $SWORD3" ;;
  dawn_sword4) CHANGE="$DAWN $SWORD4" ;;
  dawn_dawnsword) CHANGE="$DAWN $DAWNSWORD" ;;
esac

for n in "$@"; do
  src=$(ls "$ROOT/art/hero/원본/판$n-"*.png | head -1)
  name=$(basename "$src")
  (
    codex exec --skip-git-repo-check --image="$src" "Generate one image with the image generation tool: an edited copy of the attached pixel art sprite sheet. Keep EVERYTHING identical: the same 4x4 grid, the same magenta background, the same poses in every cell, the same position and size of the character in every cell, the same pixel style, outlines and palette, the same effects. Change only his outfit as follows. $CHANGE Crisp pixel art, no anti-aliasing, no text, no borders." < /dev/null > "$LOG/$n.log" 2>&1
    sid=$(grep -i "session id" "$LOG/$n.log" | head -1 | awk '{print $3}')
    f=$(ls -t "$HOME/.codex/generated_images/$sid"/*.png 2>/dev/null | head -1)
    if [ -n "$f" ]; then cp "$f" "$OUT/$name"; echo "$KIND 판$n 됨"; else echo "$KIND 판$n 실패"; tail -3 "$LOG/$n.log"; fi
  ) &
done
wait
