#!/bin/bash
# 3장 장비 아이콘(사막 여행자 겉옷). 결과: art/item/원본/gear4.png
cd "$(dirname "$0")/.."
codex exec --skip-git-repo-check --image=art/item/원본/gear.png "Generate one image with the image generation tool: ONE pixel-art item icon in exactly the same pixel style, outline thickness, scale and palette as the attached icon sheet. The icon: a light sand-colored desert traveler's linen coat, front view, open at the front, a soft hood at the collar, rolled sleeves, a wide brown cloth sash and a small leather water flask hanging from it. Centered with generous padding. Solid flat magenta background (#FF00FF) everywhere else, no shadow, no text. Square image." < /dev/null > "${TMPDIR:-/tmp}/gear4.log" 2>&1
sid=$(grep -i "session id" "${TMPDIR:-/tmp}/gear4.log" | head -1 | awk '{print $3}')
f=$(ls -t "$HOME/.codex/generated_images/$sid"/*.png 2>/dev/null | head -1)
if [ -n "$f" ]; then cp "$f" art/item/원본/gear4.png; echo "겉옷 아이콘 됨"; else echo "실패"; fi
