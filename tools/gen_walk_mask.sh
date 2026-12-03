#!/bin/bash
# 구역 그림(art/bg/<구역>/town.png)에서 흑백 지도 두 가지를 Codex로 뽑는다.
#   full : 물체의 겉모습 전체가 검은색 (지붕, 잎사귀 포함)  -> art/bg/<구역>/막힘-원본.png   (뒤로 가면 가려지는 곳을 정할 때 씀)
#   foot : 물체가 땅에 닿는 발밑만 검은색 (나무는 밑동만)    -> art/bg/<구역>/발밑-원본.png   (걸을 수 없는 곳)
# 쓰는 법: bash tools/gen_walk_mask.sh <full|foot> <구역들>
# 그다음 py tools/make_walk.py 로 게임용 지도를 만든다.
ROOT="/d/어쩌다이세계Re"; cd "$ROOT"
MODE="$1"; shift
LOG="${TMPDIR:-/tmp}/walkmask_$MODE"; mkdir -p "$LOG"
HEAD="Generate one image with the image generation tool. Make a COLLISION MASK of the attached top-down (three-quarter view) pixel art map. Output an image with exactly the same framing, layout and aspect ratio as the attached map, using only two flat colors and no shading, no outlines, no texture, no anti-aliasing: pure WHITE for ground a person can walk on, pure BLACK for what blocks walking. Nothing else in the image."
if [ "$MODE" = "full" ]; then
  OUT="막힘-원본"
  P="$HEAD WHITE: roads, dirt paths, cobblestones, open grass, meadow, tall grass, flowers in the grass, packed-earth arena floor, slime puddles and jelly stains on the ground, shallow marshy puddles, doorsteps and stairs, the intact planks of bridges, and gate openings with the road through them. BLACK: every building, shed and lean-to including its whole roof, wells, signposts, milestones, benches, lamp posts, barrels, crates, workbenches, stacked lumber, straw archery targets, beehives, all fences, palisades, hedges and stone walls (leave gate openings white), every tree (trunk and whole canopy), dense forest, bushes, boulders, rocks, cliffs and rocky ridges, ponds, rivers and all deep water, the broken gap of a bridge, giant mushrooms. Each black shape must cover exactly the same pixels as the object in the map."
elif [ "$MODE" = "canopy" ]; then
  OUT="잎사귀-원본"
  P="$HEAD This is a TREE-CROWN mask, used to let a person walk behind trees: paint BLACK only the leafy crowns (the round foliage tops) of real TREES, exactly covering the foliage. Everything else is WHITE, including tree trunks, bushes, shrubs, hedges, flower beds, crop fields, vegetables, grass, vines on fences, and all buildings, fences and objects."
else
  OUT="발밑-원본"
  P="$HEAD This is a FOOTPRINT mask: paint BLACK only the part of each object that actually stands on the ground, so that a person can walk BEHIND tall things. Rules: TREES: black only a small blob at the very bottom of the trunk where it meets the ground (about the width of the trunk and as tall as it is wide); the whole leafy canopy and the upper trunk must be WHITE. LAMP POSTS, SIGNPOSTS, SCARECROWS, SWING FRAMES, GATE POSTS: black only the small base of each post; the lamp head, sign and crossbars are WHITE. The NOTICE BOARD and the WELL: black only the bottom third (the legs / the stone ring); their roofs are WHITE. BUILDINGS, sheds, stables and market stalls: black the walls and the roof together as one solid shape, EXCEPT the top strip of the roof (the upper quarter of the building's height), which is WHITE. FENCES, palisades, hedges, stone walls, bushes, flower planters, benches, barrels, crates, lumber, carts, boulders, rocks, cliffs, crop beds, ponds, rivers and deep water, the broken gap of a bridge, giant mushroom stems: fully BLACK as they appear. Gate openings and the roads through them: WHITE. Everything else (grass, roads, plaza, paths, doorsteps, intact bridge planks, puddles, arena floor) is WHITE."
fi
for a in "$@"; do
  (
    codex exec --skip-git-repo-check --image="$ROOT/art/bg/$a/town.png" "$P" > "$LOG/$a.log" 2>&1
    sid=$(grep -i "session id" "$LOG/$a.log" | head -1 | awk '{print $3}')
    f=$(ls "$HOME/.codex/generated_images/$sid"/*.png 2>/dev/null | head -1)
    if [ -n "$f" ]; then cp "$f" "art/bg/$a/$OUT.png"; echo "$a $MODE 됨"; else echo "$a $MODE 실패"; tail -2 "$LOG/$a.log"; fi
  ) &
done
wait
