#!/bin/bash
# 주인공 동작 판을 Codex로 그린다. 쓰는 법: bash tools/gen_hero_sheets.sh <판 번호들>  (예: 3 4 5 6)
# 결과: art/hero/원본/판N-이름.png   (참고 그림: 판1)
ROOT="/d/어쩌다이세계Re"
REF="$ROOT/art/hero/원본/판1-아래오른위베기.png"
LOG="${TMPDIR:-/tmp}/hero_sheets"; mkdir -p "$LOG"

BASE="Generate one image with the image generation tool. A pixel art sprite sheet of the SAME character as in the attached reference sprite sheet (tired Korean office worker in his thirties, messy black hair, half-closed tired eyes, white dress shirt with rolled sleeves, dark blue necktie, blue ID lanyard with white card, dark grey slacks, black shoes, plain short sword in his right hand), identical style, proportions, palette and size as the reference. Layout: strict 4 columns by 4 rows grid of equal square cells on a flat solid magenta (#FF00FF) background, one full-body character centered in each cell, same scale in every cell, no borders, no shadows, no text. Crisp pixel art, clean dark outlines, no anti-aliasing. The whole body must move in every animation, never a stiff torso: shoulders rotate, torso twists and leans, arms move widely, necktie and lanyard swing with the motion, hair bounces. Direction vocabulary: DOWN = facing the camera (front view). DOWN-RIGHT = three-quarter front view turned 45 degrees to the right. RIGHT = pure side view. UP-RIGHT = three-quarter back view turned to the right (mostly his back, only a sliver of cheek, no eyes). UP = back view facing away from the camera. Each row is one 4-frame animation read left to right unless stated otherwise."

S1="a clumsy amateur HORIZONTAL slash swung from his right side across to his left: frame 1 wind-up with sword pulled back, frame 2 mid-swing, frame 3 follow-through with a thin white crescent arc trail, frame 4 off-balance recovery"
S2="a BACKHAND return slash swung from his left side back across to his right, body twisting the other way: frame 1 sword cocked at left hip, frame 2 mid-swing, frame 3 follow-through with a thin white crescent arc trail, frame 4 recovery"
S3="a big two-handed OVERHEAD chop: frame 1 sword raised high above the head with both hands, frame 2 swinging down, frame 3 sword slammed down in front with a white vertical arc trail and small impact sparks, frame 4 bent forward panting"
TH="a lunging THRUST: frame 1 crouch with sword drawn back at the hip, frame 2 dashing forward low, frame 3 full lunge with arm and sword fully extended and white speed lines behind him, frame 4 skidding stop"
ROLL="a dodge roll: frame 1 dive crouch, frame 2 tucked ball mid-roll, frame 3 tucked ball upside down, frame 4 rising to feet"

declare -A NAME PROMPT
NAME[3]="서기·맞기·구르기"
PROMPT[3]="Row 1 (four separate standing idle poses, one per cell): facing DOWN, facing DOWN-RIGHT, facing RIGHT, facing UP-RIGHT. Row 2 (four separate poses): standing idle facing UP; flinching from a hit (front view, eyes shut, leaning back, tie flying up); knocked out lying flat on his back; standing front view writing on a sheet of paper with a ballpoint pen, sword sheathed at the hip. Row 3: $ROLL, rolling toward RIGHT. Row 4: $ROLL, rolling toward DOWN (toward the camera)."
NAME[4]="구르기·회전베기"
PROMPT[4]="Row 1: $ROLL, rolling toward DOWN-RIGHT. Row 2: $ROLL, rolling toward UP-RIGHT. Row 3: $ROLL, rolling toward UP (away from camera). Row 4: a SPIN slash on the spot: frame 1 crouched wind-up facing down, frame 2 spinning with sword out to the right, frame 3 spinning with back to camera and sword out to the left, frame 4 finishing facing down; a white circular ring trail around him in frames 2 and 3, tie whipping around."
NAME[5]="베기1-아래·오른아래·오른·오른위"
PROMPT[5]="Every row is $S1. Row 1: attacking toward DOWN. Row 2: attacking toward DOWN-RIGHT. Row 3: attacking toward RIGHT. Row 4: attacking toward UP-RIGHT."
NAME[6]="베기1위·베기2-아래·오른아래·오른"
PROMPT[6]="Row 1: $S1, attacking toward UP. Rows 2 to 4 are $S2. Row 2: attacking toward DOWN. Row 3: attacking toward DOWN-RIGHT. Row 4: attacking toward RIGHT."
NAME[7]="베기2-오른위·위·베기3-아래·오른아래"
PROMPT[7]="Rows 1 and 2 are $S2. Row 1: attacking toward UP-RIGHT. Row 2: attacking toward UP. Rows 3 and 4 are $S3. Row 3: attacking toward DOWN. Row 4: attacking toward DOWN-RIGHT."
NAME[8]="베기3-오른·오른위·위·대지가르기"
PROMPT[8]="Rows 1 to 3 are $S3. Row 1: attacking toward RIGHT. Row 2: attacking toward UP-RIGHT. Row 3: attacking toward UP. Row 4: a leaping GROUND SLAM facing down: frame 1 deep crouch, frame 2 jumping high with sword held point-down in both hands, frame 3 landing and stabbing the sword into the ground with cracks and a white shockwave ring, frame 4 kneeling with the sword in the ground."
NAME[9]="찌르기-아래·오른아래·오른·오른위"
PROMPT[9]="Every row is $TH. Row 1: thrusting toward DOWN. Row 2: thrusting toward DOWN-RIGHT. Row 3: thrusting toward RIGHT. Row 4: thrusting toward UP-RIGHT."
NAME[10]="찌르기위·숨쉬기·몸짓·쓰기"
PROMPT[10]="Row 1: $TH, thrusting toward UP. Row 2: tired idle breathing loop facing DOWN, 4 frames: shoulders rise and fall, head dips, tie sways slightly. Row 3 (four separate front-view poses): looking down at a smartphone held in his left hand with a faint screen glow; scratching the back of his head awkwardly; bowing politely at the waist; startled with a small jump and wide eyes. Row 4: 4-frame loop of writing on a sheet of paper with a ballpoint pen, front view, sword sheathed at the hip, pen hand moving across the paper."

NAME[11]="다시-베기2아래·베기2오른·베기3오른·숨쉬기오른"
PROMPT[11]="Be strict about directions in this sheet. Row 1: $S2, attacking toward DOWN: a square symmetrical FRONT view, he faces the viewer directly, both eyes visible, chest facing the camera, feet side by side; the sword sweeps horizontally across in front of his belly from the viewer's right to the viewer's left. Row 2: $S2, attacking toward RIGHT: a strict SIDE PROFILE exactly like the walking-right row of the reference: only one eye visible, nose pointing to the right edge, body seen edge-on, the sword sweeps toward the right edge of the cell. Row 3: $S3, attacking toward RIGHT: the same strict SIDE PROFILE, only one eye visible, nose pointing right, sword chopping down onto the ground to his right. Row 4: tired idle breathing loop in strict side profile facing RIGHT, 4 frames."

SHEATHED="IMPORTANT OVERRIDE for this whole sheet: his hands are EMPTY. The short sword is NOT in his hand; it is sheathed in a plain brown leather scabbard hanging from his belt at his left hip, hilt visible. Everything else about him is identical to the reference."
NAME[12]="맨손걷기-아래·오른아래·오른·오른위"
PROMPT[12]="$SHEATHED Each row is a relaxed tired 4-frame walk cycle (contact, passing, opposite contact, passing) with both empty arms swinging naturally opposite to the legs, shoulders swaying, necktie and lanyard swinging, the scabbard bouncing at his hip. Row 1: walking DOWN. Row 2: walking DOWN-RIGHT. Row 3: walking RIGHT. Row 4: walking UP-RIGHT."
NAME[13]="맨손걷기위·맨손서기·숨쉬기"
PROMPT[13]="$SHEATHED Row 1: relaxed tired 4-frame walk cycle walking UP (back view), empty arms swinging, scabbard at the hip. Row 2 (four separate standing idle poses, arms hanging loosely): facing DOWN, facing DOWN-RIGHT, facing RIGHT, facing UP-RIGHT. Row 3: frame 1 standing idle facing UP (back view); frames 2 to 4: three frames of a tired idle breathing loop facing DOWN (shoulders rise, fall, head dips). Row 4 (four separate front-view poses): hands in pockets; loosening his necktie with one hand; stretching both arms up with a yawn; rubbing the back of his neck."

for n in "$@"; do
  (
    codex exec --skip-git-repo-check --image="$REF" "$BASE ${PROMPT[$n]}" > "$LOG/$n.log" 2>&1
    sid=$(grep -i "session id" "$LOG/$n.log" | head -1 | awk '{print $3}')
    f=$(ls "$HOME/.codex/generated_images/$sid"/*.png 2>/dev/null | head -1)
    if [ -n "$f" ]; then cp "$f" "$ROOT/art/hero/원본/판$n-${NAME[$n]}.png"; echo "판$n 됨"; else echo "판$n 실패"; tail -3 "$LOG/$n.log"; fi
  ) &
done
wait
