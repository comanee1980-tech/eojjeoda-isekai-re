#!/bin/bash
# 상점 장비 아이콘 3개(1×3, 자홍 바탕)를 Codex로 그린다. 결과를 art/item/원본/gear.png로 옮긴다.
cd "$(dirname "$0")/.."
codex exec --skip-git-repo-check --image=art/item/원본/items.png "Draw ONE image: three pixel-art item icons in a single horizontal row (3 columns x 1 row, equal square cells), in exactly the same pixel style, outline thickness, scale and warm palette as the attached icon sheet. NO grid lines, NO text. Solid flat magenta background (#FF00FF) everywhere outside the icons, no shadows. Icons centered with generous padding.
(1) a sturdy polished iron longsword with a brass crossguard and blue-wrapped grip, clearly better than a worn short sword, diagonal.
(2) a brown leather vest / jerkin armor with stitched seams and two small buckles, front view.
(3) a rumpled dark navy office suit jacket with a white shirt collar and a loosened red necktie, front view." < /dev/null
