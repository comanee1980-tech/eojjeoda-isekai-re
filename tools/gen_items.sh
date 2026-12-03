#!/bin/bash
# 가방 물건 아이콘 한 장(4×3 칸, 자홍 바탕)을 Codex로 그린다. 결과는 art/item/원본/items.png
cd "$(dirname "$0")/.."
codex exec --skip-git-repo-check --image=art/ui/원본/player_frame.png "Draw ONE image: a pixel-art item icon sheet for a cozy fantasy action RPG, same pixel style and warm palette as the attached UI frame. Grid of 4 columns x 3 rows, each cell exactly square, icons centered in each cell with generous padding, nothing touching cell edges, NO grid lines, NO text, NO labels. Solid flat magenta background (#FF00FF) everywhere outside the icons, no shadows on the background. Clean dark outline on every icon, top-down 3/4 view, chunky readable at 32px.
Row 1: (1) small red healing potion in a round glass bottle with cork, (2) a wobbly blob of translucent green slime jelly, (3) an orange carrot with bite marks and green leaves, (4) a small clay honey pot with dripping golden honey.
Row 2: (5) a shiny red rubber ball, (6) old round brass-framed reading glasses / magnifier spectacles, (7) a red diamond-shaped Korean shield kite (bangpae-yeon) with a short string tail, (8) a plain worn iron short sword with leather grip.
Row 3: (9) a stack of three gold coins, (10) a brown leather traveller's backpack, (11) a folded parchment map with a red X, (12) an office ID badge card on a blue lanyard.
Save the image to the current directory as items.png" < /dev/null
