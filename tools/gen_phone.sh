#!/bin/bash
# 가방의 휴대폰 아이콘(자홍 바탕 한 개)을 Codex로 그린다. 결과는 art/item/원본/phone.png로 옮긴다.
cd "$(dirname "$0")/.."
codex exec --skip-git-repo-check --image=art/item/원본/items.png "Draw ONE image: a single pixel-art item icon in exactly the same pixel style, outline thickness, scale and palette as the attached icon sheet. The icon: a modern black smartphone seen from the front, slightly tilted, dark screen with a tiny red low-battery bar in the top corner, thin silver edge. Centered with generous padding. Solid flat magenta background (#FF00FF) everywhere else, no shadow, no text, no other objects. Square image." < /dev/null
