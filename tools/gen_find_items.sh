#!/bin/bash
# 2장 찾는 물건 아이콘 셋(1×3, 자홍 바탕)을 Codex로 그린다. 결과: art/item/원본/find2.png
cd "$(dirname "$0")/.."
codex exec --skip-git-repo-check --image=art/item/원본/items.png "Generate one image with the image generation tool: three pixel-art item icons in a single horizontal row (3 columns x 1 row, equal square cells), in exactly the same pixel style, outline thickness, scale and warm palette as the attached icon sheet. NO grid lines, NO text. Solid flat magenta background (#FF00FF) everywhere outside the icons, no shadows. Icons centered with generous padding. (1) a small red leather dog collar with a little round brass name tag. (2) a small brown leather diary with a tiny golden padlock on its strap. (3) a woven straw sun hat with a red band and a small bite mark on the brim." < /dev/null > "${TMPDIR:-/tmp}/find2.log" 2>&1
sid=$(grep -i "session id" "${TMPDIR:-/tmp}/find2.log" | head -1 | awk '{print $3}')
f=$(ls -t "$HOME/.codex/generated_images/$sid"/*.png 2>/dev/null | head -1)
if [ -n "$f" ]; then cp "$f" art/item/원본/find2.png; echo "됨"; else echo "실패"; fi
