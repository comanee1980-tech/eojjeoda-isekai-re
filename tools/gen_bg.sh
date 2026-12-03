#!/bin/bash
# 배경(방 한 장)을 Codex로 그린다. 쓰는 법: bash tools/gen_bg.sh <이름들>   (예: village field)
# 결과: art/bg/원본/<이름>.png   참고 그림은 시안 A (다리는 부서진 다리 그림)
ROOT="/d/어쩌다이세계Re"; cd "$ROOT"
LOG="${TMPDIR:-/tmp}/bg"; mkdir -p "$LOG" art/bg/원본
REF="$ROOT/art/시안/A-도트.png"

BASE="Generate one image with the image generation tool. A background image for one room of a top-down 2D pixel art action RPG, 16:9 landscape, in exactly the same pixel art style, palette and three-quarter top-down camera as the attached reference screenshot. The camera is zoomed OUT compared with the reference: show about 1.6 times more area, so that a standing adult would be only about one-sixth of the image height and a house door about one-fifth. IMPORTANT: draw NO people, NO monsters, NO animals, NO text, NO letters, NO UI. Leave clear open walkable ground in the middle of the image for characters to be added later. Crisp pixel art, clean outlines, no anti-aliasing blur."

declare -A P
P[office]="Scene: a small corporate office at 11 PM, only one desk lamp and one monitor lit, the rest dim blue. Rows of desks with monitors, office chairs, a towering stack of paper documents on the lit desk with a red ink stamp and stamp pad, a wall clock, a water cooler, a window showing night city lights. Lonely overtime mood."
P[subway]="Scene: the interior of the last subway train of the night, seen from the same three-quarter top-down angle: long bench seats along both sides, hanging hand straps, sliding doors, dark windows with streaks of passing lights, fluorescent lighting, completely empty, sleepy mood."
P[field]="Scene: a wide bright green meadow in morning light, wild flowers, a few trees and bushes at the edges, a dirt path leading to the right edge, a big flat patch of flattened grass in the center where someone landed. Open, peaceful."
P[village]="Scene: a cozy fantasy starter village square: a half-timbered inn with a red roof and a hanging bed sign at the top left, a merchant's striped market stall at the left, a wooden quest notice board with pinned papers at the top center, a stone well, a few cottages, wooden fences, a cobblestone square in the middle, dirt paths leaving at the top, right and bottom edges."
P[bridge_broken]="Scene: the east edge of the meadow: a dirt road running from the left edge to a river that flows from top to bottom on the right side; a wooden bridge over the river is BROKEN in the middle with snapped planks and a gap; a carpenter's workbench with planks, a saw and a bucket near the bank on the left side; the far bank at the right edge has mushrooms growing among the trees."
P[north_road]="Scene: a hilly grassland north of the village: a winding dirt road going from the bottom edge to the top edge, tall grass patches, small burrow holes in the ground, a few archery straw targets with arrows stuck around them (mostly missing the targets), wild flower bushes with beehives hanging from two trees."
P[slime_meadow]="Scene: a damp meadow east of the village: lush grass, small ponds and puddles, glistening patches of green jelly residue on the ground, reeds, mossy stones, a dirt path from the left edge to the right edge."
P[nest]="Scene: a boss arena: a wide circular nest ringed by big grey boulders and rocky cliffs, the ground in the center is flat packed earth covered with glossy green slime puddles and jelly strands stretching between rocks, a single entrance path at the bottom edge, a few bones and broken wooden signs stuck in the slime, dim cool light."

for n in "$@"; do
  (
    ref="$REF"; extra=""
    if [ "$n" = "bridge_fixed" ]; then
      ref="$ROOT/art/bg/원본/bridge_broken.png"
      prompt="Generate one image with the image generation tool. Redraw the attached pixel art background EXACTLY as it is (same layout, same camera, same style, same river, road, trees and workbench), with one change only: the wooden bridge is now fully repaired and complete, with fresh light-colored new planks in the middle held together by glossy green jelly glue at the joints. No people, no monsters, no text."
    else
      prompt="$BASE ${P[$n]}"
    fi
    codex exec --skip-git-repo-check --image="$ref" "$prompt" > "$LOG/$n.log" 2>&1
    sid=$(grep -i "session id" "$LOG/$n.log" | head -1 | awk '{print $3}')
    f=$(ls "$HOME/.codex/generated_images/$sid"/*.png 2>/dev/null | head -1)
    if [ -n "$f" ]; then cp "$f" "art/bg/원본/$n.png"; echo "$n 됨"; else echo "$n 실패"; tail -3 "$LOG/$n.log"; fi
  ) &
done
wait
