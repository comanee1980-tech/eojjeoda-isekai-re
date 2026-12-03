#!/bin/bash
# 2장 장비 아이콘(실바렌 숲검) 하나를 Codex로 그린다. 결과: art/item/원본/gear3.png
cd "$(dirname "$0")/.."
codex exec --skip-git-repo-check --image=art/item/원본/gear.png "Generate one image with the image generation tool: ONE pixel-art item icon in exactly the same pixel style, outline thickness, scale and palette as the attached icon sheet. The icon: an elegant forest-steel longsword, diagonal: bright silver blade with a faint green glow along its edge and a small green leaf engraving near the hilt, a crossguard shaped like two curled green leaves, dark wood grip wrapped in green cord. Clearly fancier than the iron sword in the reference. Centered with generous padding. Solid flat magenta background (#FF00FF) everywhere else, no shadow, no text. Square image." < /dev/null > "${TMPDIR:-/tmp}/gear3.log" 2>&1
sid=$(grep -i "session id" "${TMPDIR:-/tmp}/gear3.log" | head -1 | awk '{print $3}')
f=$(ls -t "$HOME/.codex/generated_images/$sid"/*.png 2>/dev/null | head -1)
if [ -n "$f" ]; then cp "$f" art/item/원본/gear3.png; echo "검 아이콘 됨"; else echo "검 아이콘 실패"; fi
