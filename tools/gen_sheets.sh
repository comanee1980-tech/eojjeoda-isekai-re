#!/bin/bash
# 인물 동작 판을 Codex로 그린다.
# 쓰는 법: bash tools/gen_sheets.sh <인물> <참고 그림(쉼표로 여럿)> <판 번호들>
#   예: bash tools/gen_sheets.sh chulsu art/chulsu/원본/기준.png,art/hero/원본/판1-아래오른위베기.png 1
# 결과: art/<인물>/원본/판N-이름.png
ROOT="/d/어쩌다이세계Re"; cd "$ROOT"
WHO="$1"; REFS="$2"; shift 2
LOG="${TMPDIR:-/tmp}/sheets_$WHO"; mkdir -p "$LOG" "art/$WHO/원본"
IMG=(); IFS=',' read -ra R <<< "$REFS"; for r in "${R[@]}"; do IMG+=(--image="$ROOT/$r"); done

declare -A NAME PROMPT
case "$WHO" in
chulsu)
DESC="Chulsu, a cheerful teenage village boy who dreams of being a hero: a dented steel cooking pot worn upside-down as a helmet with its two side handles sticking out, brown hair poking out under it, round face, big eager eyes, red neckerchief, cream shirt, brown leather vest, brown shorts, brown boots, a WOODEN toy sword in his right hand. He is about three quarters of the height of the adult office worker hero"
SW="an eager wooden-sword swing: frame 1 wind-up, frame 2 mid-swing, frame 3 follow-through with a thin white arc trail, frame 4 recovery"
SM="a huge two-handed jumping overhead SMASH with the wooden sword: frame 1 sword raised high with both hands and knees bent, frame 2 leaping up, frame 3 slamming the sword down with a white impact burst and stars, frame 4 wobbling recovery"
NAME[1]="걷기-아래·오른아래·오른·오른위"
PROMPT[1]="Each row is a bouncy 4-frame walk cycle. Row 1: walking DOWN. Row 2: walking DOWN-RIGHT. Row 3: walking RIGHT. Row 4: walking UP-RIGHT."
NAME[2]="걷기위·서기·맞기·겁먹기"
PROMPT[2]="Row 1: bouncy 4-frame walk cycle walking UP. Row 2 (four separate standing idle poses): facing DOWN, facing DOWN-RIGHT, facing RIGHT, facing UP-RIGHT. Row 3 (four separate poses): standing idle facing UP; flinching from a hit (front view, pot helmet knocked askew); knocked out lying on his back with the pot rolled beside him; cheering with the wooden sword raised high and a big grin. Row 4: 4-frame loop of trembling in fear, front view, knees shaking, hiding behind his wooden sword, sweat drops."
NAME[3]="베기-아래·오른아래·오른·오른위"
PROMPT[3]="Every row is $SW. Row 1: attacking toward DOWN. Row 2: attacking toward DOWN-RIGHT. Row 3: attacking toward RIGHT (strict side profile). Row 4: attacking toward UP-RIGHT."
NAME[4]="베기위·내리치기-아래·오른아래·오른"
PROMPT[4]="Row 1: $SW, attacking toward UP. Rows 2 to 4 are $SM. Row 2: toward DOWN (square front view). Row 3: toward DOWN-RIGHT. Row 4: toward RIGHT (strict side profile)."
NAME[5]="내리치기-오른위·위·투구벗음·눈감고치기"
PROMPT[5]="Rows 1 and 2 are $SM. Row 1: toward UP-RIGHT. Row 2: toward UP. Row 3 (four separate poses): sitting on the ground hugging his knees with the pot helmet taken off and placed beside him, sad face, messy brown hair visible; the same sitting pose looking up; standing holding the pot helmet in both hands looking inside it; putting the pot helmet back on with a determined face. Row 4: the smash from rows above toward RIGHT in strict side profile but with his eyes squeezed shut in fear."
;;
bonggu)
DESC="Bonggu, a cocky teenage village archer boy who boasts he never misses but usually does: oversized olive-green hood with a white feather, dark messy hair, thick eyebrows, one eye squinting, smug toothy grin, a bandage across his nose, green short cape, cream shirt, brown fingerless gloves, brown knee-length trousers, dark boots, a leather quiver of white-fletched arrows on his back, a simple wooden short bow in his left hand. He is about three quarters of the height of the adult office worker hero"
SH="a quick bow shot: frame 1 nocking an arrow, frame 2 drawing the string back, frame 3 release with the arrow just leaving the bow and a small white streak, frame 4 lowering the bow and peeking to see if it hit"
AIM="a careful AIMED shot: frame 1 dropping to one knee and licking a finger to test the wind, frame 2 full draw with a bright glint on the arrowhead, frame 3 release with a long white streak and recoil, frame 4 standing up with a triumphant fist pump"
NAME[1]="걷기-아래·오른아래·오른·오른위"
PROMPT[1]="Each row is a swaggering 4-frame walk cycle, bow in hand, cape and hood feather bouncing. Row 1: walking DOWN. Row 2: walking DOWN-RIGHT. Row 3: walking RIGHT. Row 4: walking UP-RIGHT."
NAME[2]="걷기위·서기·맞기·빗나감"
PROMPT[2]="Row 1: swaggering 4-frame walk cycle walking UP. Row 2 (four separate standing idle poses): facing DOWN, facing DOWN-RIGHT, facing RIGHT, facing UP-RIGHT. Row 3 (four separate poses): standing idle facing UP; flinching from a hit (front view, hood flying back); knocked out lying on his back with arrows spilled from the quiver; smug pose blowing on his fingertips with eyes closed. Row 4: a 4-frame 'missed shot' reaction, front view: frame 1 jaw dropped staring ahead, frame 2 sweat drop and stiff smile, frame 3 looking away whistling innocently, frame 4 pointing at the sky as if blaming the wind."
NAME[3]="쏘기-아래·오른아래·오른·오른위"
PROMPT[3]="Every row is $SH. Row 1: shooting toward DOWN (square front view, arrow pointing at the viewer). Row 2: shooting toward DOWN-RIGHT. Row 3: shooting toward RIGHT (strict side profile). Row 4: shooting toward UP-RIGHT."
NAME[4]="쏘기위·겨눠쏘기-아래·오른아래·오른"
PROMPT[4]="Row 1: $SH, shooting toward UP (back view). Rows 2 to 4 are $AIM. Row 2: toward DOWN (square front view). Row 3: toward DOWN-RIGHT. Row 4: toward RIGHT (strict side profile)."
NAME[5]="겨눠쏘기-오른위·위·몸짓·묶임"
PROMPT[5]="Rows 1 and 2 are $AIM. Row 1: toward UP-RIGHT. Row 2: toward UP (back view). Row 3 (four separate front-view poses): jumping with joy pointing forward excitedly because he actually hit; standing with one finger raised in the air testing the wind, eyes closed, serious; sitting on the ground writing a letter on paper with a quill, shy face; proudly holding up four fingers. Row 4: 4-frame loop of him tied up from shoulders to knees with white office string and paper clips, hopping and wriggling angrily, front view, bow dropped at his feet."
;;
slime)
DESC="a common Slime monster: a small round translucent green jelly blob with two dot eyes and a tiny smile, glossy highlight, no limbs. It is small: it occupies only about half of the cell height"
NAME[1]="슬라임"
PROMPT[1]="Row 1: idle wobble loop, 4 frames (squash and stretch). Row 2: hopping forward loop, 4 frames (squash, launch, airborne stretched, land). Row 3: pounce attack, 4 frames: frame 1 a clear warning pose squashed very flat and trembling with an angry face, frame 2 leaping high stretched tall, frame 3 slamming down flattened wide with splash droplets, frame 4 jiggling recovery. Row 4: frame 1 hit reaction dented with eyes shut; frames 2 to 4 defeat: sagging, melting into a puddle, a small green puddle with one blob of jelly left."
;;
rat)
DESC="a Field Rat monster: a chubby brown field mouse the size of a small dog, big round ears, buck teeth, pink tail, mischievous eyes, on all fours, shown in side profile facing RIGHT. It is small: it occupies only about half of the cell height"
NAME[1]="들쥐"
PROMPT[1]="All rows side profile facing RIGHT. Row 1: fast scurrying run loop, 4 frames. Row 2: bite attack, 4 frames: frame 1 a clear warning pose crouched low, rump raised, tail straight up, teeth glinting, frame 2 dashing forward stretched out with speed lines, frame 3 chomping with jaws shut and a small white bite spark, frame 4 hopping backward. Row 3: frame 1 idle sitting up sniffing, frame 2 idle sitting up looking around, frame 3 hit reaction with eyes shut, frame 4 dizzy with swirl eyes. Row 4: defeat, 4 frames: tumbling, on its back with legs up, fading with a puff of dust, a small puff of dust only."
;;
bee)
DESC="a Honey Bee monster: a round fuzzy yellow-and-brown striped bee the size of a melon, small translucent wings, big cute angry eyes, a short stinger, carrying a tiny honey pot with its legs, flying, shown in side profile facing RIGHT. It is small: it occupies only about half of the cell height"
NAME[1]="꿀벌"
PROMPT[1]="All rows side profile facing RIGHT. Row 1: hovering flight loop, 4 frames, wings blurred in different positions, body bobbing. Row 2: dive sting attack, 4 frames: frame 1 a clear warning pose rearing up with the stinger pointed forward and a bright glint on it, frame 2 diving diagonally down-right with speed lines, frame 3 jabbing the stinger forward with a white spark, frame 4 pulling back up. Row 3: shot down, 4 frames: frame 1 hit by an arrow with eyes wide, frame 2 tumbling downward with wings limp, frame 3 lying on the ground dizzy with swirl eyes, frame 4 on the ground shaking its head getting up. Row 4: frame 1 hit reaction eyes shut; frames 2 and 3 defeat: spinning, puff of yellow dust; frame 4: the tiny honey pot alone as a dropped item."
;;
catboss)
GRID="3 columns by 3 rows"
DESC="Nyanglao the cat king boss of a sand temple: a large regal sphinx-like cat twice as tall as a person, sandy gold fur with dark stripes, a jeweled Egyptian-style headdress, golden collar, glowing green eyes, a long tail, mischievous grin. It fills most of each cell"
NAME[1]="냥라오-서기·울음·관"
PROMPT[1]="Each row is a 3-frame animation. Row 1: idle loop, tail swishing, smug grin. Row 2: CURSE YOWL: frame 1 warning pose arching its back with fur bristling and green aura, frame 2 yowling with the mouth wide open and dark green sound rings, frame 3 green curse wisps drifting out. Row 3: HIDING IN A COFFIN: frame 1 jumping into an open stone sarcophagus, frame 2 only its ears and eyes peeking out of the coffin, frame 3 the stone coffin lid closed with a faint green glow."
NAME[2]="냥라오-끌려나옴·할퀴기·사라짐"
PROMPT[2]="Nine separate frames. Row 1: frame 1 being yanked out of a coffin by the tail, shocked; frame 2 dizzy with swirl eyes; frame 3 hit reaction with eyes shut. Row 2: frame 1 warning pose crouching with claws raised; frame 2 swiping claws with three white slash marks; frame 3 pouncing forward. Row 3: defeat: frame 1 sitting down sulkily, frame 2 half dissolving into green smoke, frame 3 only a wisp of smoke and a small paw print left."
;;
turtle)
GRID="3 columns by 3 rows"
DESC="the Sand Turtle King boss: a gigantic desert tortoise three times as tall as a person with a huge golden domed shell covered in hexagon plates, a wrinkled sandy-brown head with tired drooping eyes and a cracked dry mouth, thick stumpy legs. A crumpled sheet of paper is stuck in a crack of its shell. It fills most of each cell"
NAME[1]="거북-서기·숨기·나옴"
PROMPT[1]="Each row is a 3-frame animation. Row 1: idle loop, lying low with eyes closed and eyelids trembling, breathing slowly. Row 2: SINKING INTO SAND: frame 1 pulling head and legs into the shell, frame 2 the shell sinking halfway into swirling sand, frame 3 only the top of the golden shell showing as a mound in the sand. Row 3: DRAGGED OUT: frame 1 sand bursting as it is pulled up, frame 2 flipped half over with legs flailing, frame 3 dizzy and exposed."
NAME[2]="거북-쿵·돌진·쓰러짐"
PROMPT[2]="Nine separate frames. Row 1: frame 1 warning pose rearing up on hind legs, frame 2 slamming down with a sand shockwave ring, frame 3 dust settling. Row 2: frame 1 hit on the shell with sparks; frame 2 the golden shell cracked; frame 3 sliding forward in a charge with a sand trail. Row 3: defeat: frame 1 tilting over sideways, frame 2 lying on its side with water gushing up from the sand beneath, frame 3 lying calm with a soggy paper floating in the water."
NAME[3]="거북-마시기·고개·종이"
PROMPT[3]="Nine separate frames, the turtle calm and gentle now. Row 1: frame 1 lifting its head slowly, frame 2 one eye open looking up shyly, frame 3 speaking softly. Row 2: frame 1 crawling slowly to the right, frame 2 dipping its head into a pool of water to drink, frame 3 drinking happily with a gulp. Row 3: frame 1 a close view of a soggy official paper with a red stamp stuck in a crack of the golden shell, frame 2 the paper being pulled out, frame 3 the turtle resting peacefully beside the water."
;;
shroomking)
GRID="3 columns by 3 rows"
DESC="the Mushroom King boss: a giant red-capped mushroom king three times as tall as a person, a huge round red cap with big white spots, a stout cream stem body with thick stubby legs and big mitten-like arms, a small golden crown set on top of the cap, red-rimmed teary eyes, a sulky lonely face rather than an evil one. It fills most of each cell"
NAME[1]="버섯대왕-서기·포자폭탄·고함"
PROMPT[1]="Each row is a 3-frame animation. Row 1: idle loop, heavy breathing, cap and crown bobbing, sulky face. Row 2: SPORE BOMB: frame 1 clear warning pose shaking its cap hard with purple spores gathering and a glowing purple aura, frame 2 hurling a big round purple spore bomb upward, frame 3 the bomb bursting into a wide purple poison cloud on the ground in front of it. Row 3: ROAR: frame 1 warning pose inhaling hugely with puffed cheeks, frame 2 roaring with the mouth wide open and huge white sound rings, frame 3 stomping with the ground shaking and dust."
NAME[2]="버섯대왕-맞음·절반·쓰러짐"
PROMPT[2]="Nine separate frames. Row 1: frame 1 hit reaction with eyes shut and spores puffing out; frame 2 stomping charge to the RIGHT with a dust trail; frame 3 dizzy with swirl eyes. Row 2: frame 1 at half health, slumping with a tearful lonely face; frame 2 sniffling; frame 3 angry again with fists raised. Row 3: defeat: frame 1 toppling backward with the crown flying off, frame 2 sitting heavily on the ground with the crown rolled beside it, frame 3 sitting and crying loudly with tears scattering like spores."
NAME[3]="버섯대왕-울기·종이·춤"
PROMPT[3]="Nine separate frames, all front view, NO crown on his cap in rows 2 and 3. Row 1: frame 1 sitting on the ground wailing with tears flying like spores; frame 2 sitting and pulling two crumpled sheets of paper out from under his cap; frame 3 sitting and holding out the two crumpled papers shyly. Row 2: frame 1 standing and carrying a long wooden banquet table piled with skewers above his head with both arms; frame 2 standing shyly with hands clasped; frame 3 a small village kid standing under the edge of his cap as if sheltering from rain while he smiles gently. Row 3: three frames of a clumsy happy dance: one foot raised, arms swinging, the ground shaking with small dust puffs."
;;
kingslime)
GRID="3 columns by 3 rows"
DESC="the King Slime boss: a huge fat translucent green jelly blob, three times as tall as a person, wearing a small golden crown tilted on top, heavy sleepy arrogant eyes and a pouting mouth, glossy highlights, no limbs. It fills most of each cell"
NAME[1]="왕슬라임-서기·방패·돌진"
PROMPT[1]="Each row is a 3-frame animation. Row 1: idle wobble loop (squash and stretch, crown bouncing). Row 2: jelly shield: frame 1 a thick glossy pale-green dome of jelly forming around him, frame 2 the dome fully formed and shining, frame 3 the dome with three big cracks in it. Row 3: charge attack: frame 1 a clear warning pose leaning far back squashed with an angry face and steam puffs, frame 2 hurtling forward to the right stretched with speed lines, frame 3 splatting flat after impact with droplets."
NAME[2]="왕슬라임-깨짐·소환·쓰러짐"
PROMPT[2]="Nine separate frames. Row 1: frame 1 the jelly shield dome shattering into flying shards with the boss shocked inside; frame 2 hit reaction dented with eyes shut and crown knocked upward; frame 3 dizzy and exposed with swirl eyes. Row 2: summoning: frame 1 puffing up huge with cheeks full, frame 2 spitting out three small green slimes, frame 3 deflated and panting. Row 3: defeat: frame 1 sagging with crown sliding off, frame 2 melted into a wide low puddle with the crown floating on it, frame 3 the same puddle with the crown and a wet crumpled sheet of paper with a red stamp mark lying in it."
;;
villagers)
DESC="friendly villagers of a cozy fantasy starter village, two different people per sheet, each described below; every person keeps exactly the same design in all eight of their cells"
STD="cell 1 standing idle facing DOWN (front), cell 2 front view talking with mouth open and a hand gesture, cell 3 standing in strict side profile facing RIGHT, cell 4 standing facing UP (back view)"
NAME[1]="촌장·여관주인"
PROMPT[1]="Rows 1 and 2 are the VILLAGE CHIEF: a short old man with a long white beard, white hair in a topknot, bushy eyebrows hiding his eyes, kind smile, dark green robe with gold trim, wooden walking cane. Row 1: $STD. Row 2: laughing heartily with head back; stroking his beard looking far away with a serious wistful face; two frames of walking slowly to the right with his cane. Rows 3 and 4 are the INNKEEPER: a cheerful young woman in her twenties, chestnut hair in a side braid, white blouse, orange skirt, cream apron, a small pillow-shaped brooch. Row 3: $STD. Row 4: surprised with a hand over her mouth; waving goodbye; hugging a big wobbly green jelly pillow happily; sweeping with a broom."
NAME[2]="상인·농부할머니"
PROMPT[2]="Rows 1 and 2 are the MERCHANT: a plump fast-talking man in his forties, thin curled mustache, red-and-white striped vest over a white shirt, small round cap, coin pouch on his belt, salesman grin. Row 1: $STD. Row 2: rubbing his hands together greedily; presenting goods with both arms spread wide; counting coins in his palm; bowing deeply. Rows 3 and 4 are the FARMER GRANDMA: a tiny bent old woman, grey hair bun under a white headscarf, flower-pattern loose trousers, dark blue vest, warm wrinkled smile, a hoe. Row 3: $STD. Row 4: squinting hard and peering forward as if she cannot see; holding out a cloth bundle full of carrots with both hands; carrying a wooden tray with a steaming bowl of rice; happily looking through a big round magnifying glass."
NAME[3]="동동·뚝딱"
PROMPT[3]="Rows 1 and 2 are DONGDONG: a small village boy about seven years old, half the height of an adult, bowl-cut black hair, gap-toothed grin, yellow tunic, green shorts, sandals, holding a tiny wooden toy sword. Row 1: $STD. Row 2: two frames of swinging the wooden sword playfully; hiding the wooden sword behind his back with a stubborn pout; reaching up on tiptoe to tug at something above him. Rows 3 and 4 are TTUKTTAK the CARPENTER: a burly middle-aged man, thick arms, short grey-streaked hair, stubbly chin, a pencil behind his ear, tan work apron over a brown shirt, tool belt, holding a hammer. Row 3: $STD. Row 4: two frames of hammering a plank; arms spread wide in a proud ta-da pose; scratching his head thinking with the pencil in his mouth."
NAME[4]="이장버섯수염·요리사국자"
PROMPT[4]="These are people of Morel, a mushroom festival village in a mossy forest. Rows 1 and 2 are HEADMAN MUSHROOM-BEARD: a short plump old man whose huge white beard is puffed into the round shape of a mushroom cap, bald head with a little mushroom-cap hat, round spectacles, an ochre festival sash over a moss-green vest, holding a rolled scroll. Row 1: $STD. Row 2: panicking with both arms flailing up and beard bristling; trembling with rage, beard shaking; proudly spreading his arms; walking quickly to the right. Rows 3 and 4 are COOK GUKJA: a young round-faced cook with a tall white chef hat, white jacket, red neckerchief, a big wooden ladle always in hand. Row 3: $STD. Row 4: crying with streaming tears hugging a bundle of empty wooden skewers; stirring a big steaming pot with the ladle; pointing accusingly with the ladle; jumping for joy."
NAME[5]="멍멍할아버지·바둑이"
PROMPT[5]="These are people of Morel, a mushroom festival village in a mossy forest. Rows 1 and 2 are GRANDPA MEONGMEONG: a thin tall old man with a long grey mustache, a woven straw hat, a brown knit vest over a cream shirt, baggy trousers, a dog leash in one hand. Row 1: $STD. Row 2: scratching his head with a sheepish grin; holding his tummy contentedly after a meal; cupping a hand to his ear listening; waving his straw hat. Rows 3 and 4 are BADUGI, his small dog: a fluffy white puppy with black spots, floppy ears, red collar, about one quarter of a person's height, drawn small in the cell. Row 3: sitting facing DOWN; barking with mouth open and small sound lines; standing in side profile facing RIGHT; sitting facing UP. Row 4: four frames of running to the RIGHT in side profile."
NAME[6]="여관언니·마을꼬마"
PROMPT[6]="These are people of Morel, a mushroom festival village in a mossy forest. Rows 1 and 2 are the INN LADY: a lively young woman in her early twenties, short wavy auburn hair with a leaf hairpin, a forest-green dress with a cream apron embroidered with little mushrooms, a lantern at her belt. Row 1: $STD. Row 2: peeking with a hand shading her eyes; whispering secretively with a hand beside her mouth; hugging a small locked diary nervously; waving a dust cloth. Rows 3 and 4 are a MOREL VILLAGE KID: a small child about seven, half the height of an adult, wearing a tiny red mushroom-cap hat with white spots, a green tunic, barefoot. Row 3: $STD. Row 4: crouching with hands over head as if sheltering from rain; giggling; staring up in awe; dancing."
NAME[7]="모렐상인·짐수레아저씨"
PROMPT[7]="These are people of Morel, a mushroom festival village in a mossy forest. Rows 1 and 2 are the MOREL MERCHANT: a cheerful round-bellied middle-aged woman peddler with rosy cheeks, curly brown hair under a wide brown mushroom-cap hat, a mossy green shawl, an apron with many pockets full of small tools, a big wooden backpack frame with hanging pots and bundles. Row 1: $STD. Row 2: holding up a gleaming sword proudly with both hands; counting coins; waving with a big smile; bowing. Rows 3 and 4 are the CART MAN: a stocky bearded man in a straw hat, rolled sleeves, suspenders, a coil of rope over his shoulder. Row 3: $STD. Row 4: wiping sweat with a towel; pulling a rope with effort; giving a thumbs up; laughing."
NAME[8]="족장꼬불수염·모래점할멈"
PROMPT[8]="These are people of a desert oasis village. Rows 1 and 2 are CHIEF KKOBUL-BEARD: a short tanned old man with a long white curly beard curling into spirals, a white head wrap with a blue band, a long sand-colored robe with a striped sash, holding a wooden measuring stick. Row 1: $STD. Row 2: measuring water depth with the stick; stroking his curly beard worried; laughing with arms wide; walking quickly to the right. Rows 3 and 4 are the SAND FORTUNE TELLER GRANNY: a tiny hunched old woman in a deep purple hooded shawl with jangling coin charms, big round earrings, one squinting eye, holding a crooked driftwood stick. Row 3: $STD. Row 4: drawing shapes in the sand with the stick; peering into a handful of sand mysteriously; pointing behind someone with a warning look; cackling."
NAME[9]="낙타터벅이·천막여관주인"
PROMPT[9]="These are inhabitants of a desert oasis village. Rows 1 and 2 are TEOBEOGI THE TALKING CAMEL: a sleepy one-hump camel with droopy eyelids, always chewing, a colorful woven saddle blanket, drawn about the same height as an adult person. Row 1: standing facing DOWN chewing; front view talking with mouth open; standing in strict side profile facing RIGHT; standing facing UP. Row 2: lying down resting; chewing with cheeks puffed; drinking from a water trough; yawning hugely. Rows 3 and 4 are the TENT INN KEEPER: a cheerful plump woman in her thirties, a bright orange head scarf, gold hoop earrings, a long striped desert dress, holding a brass water jug. Row 3: $STD. Row 4: pinching her nose at a smell then smiling awkwardly; pouring water from the jug; whispering a secret; waving."
NAME[11]="온천할멈·얼음낚시아저씨"
PROMPT[11]="These are people of Termen, a snowy hot-spring village. Rows 1 and 2 are the HOT SPRING GRANNY: a small round old woman with rosy cheeks, white hair in a bun with a wooden hairpin, a quilted indigo jacket over a light kimono-like robe, a towel over her shoulder, wooden sandals. Row 1: $STD. Row 2: dipping her hand into water and sighing; hands on hips scolding; laughing with eyes closed; holding up a basket of hot spring eggs. Rows 3 and 4 are the ICE FISHING MAN: a bushy-bearded middle-aged man in a thick fur hat with ear flaps, a patched brown parka, mittens, holding a short fishing rod. Row 3: $STD. Row 4: sitting on a small stool fishing through an ice hole; yawning bored; shaking his fist at something; proudly holding up a tiny fish."
NAME[12]="꼬마눈송이·온천마을상인"
PROMPT[12]="These are people of Termen, a snowy hot-spring village. Rows 1 and 2 are SNOWFLAKE, A VILLAGE KID: a small child about seven, half the height of an adult, a puffy white snowsuit, a red knitted hat with a pompom, red mittens, rosy cheeks. Row 1: $STD. Row 2: trembling with knees shaking; pointing excitedly; rolling a snowball; jumping happily. Rows 3 and 4 are the HOT SPRING VILLAGE MERCHANT: a thin nervous young man with a long scarf wound many times around his neck, earmuffs, a fur-trimmed coat, a tray of goods hung from his neck. Row 3: $STD. Row 4: rubbing his hands to warm them; shrugging with a forced smile; holding up a fluffy feather quilt; bowing."
NAME[13]="온천여관주인·나무꾼"
PROMPT[13]="These are people of Termen, a snowy hot-spring village. Rows 1 and 2 are the LOG INN KEEPER: a tall calm woman in her forties, black hair in a low ponytail, a thick knitted sweater, a long brown apron, carrying a stack of folded towels. Row 1: $STD. Row 2: bowing politely; offering a steaming cup of tea; waving; shaking snow off a towel. Rows 3 and 4 are a WOODCUTTER: a big jolly young man, red checked flannel coat, knit cap, an axe over his shoulder. Row 3: $STD. Row 4: chopping wood; carrying a bundle of logs; laughing; blowing on his cold hands."
NAME[14]="뱃사공노젓개·등대지기할멈"
PROMPT[14]="These are people of Nebel, a foggy lakeside ferry harbor. Rows 1 and 2 are the BOATMAN NOJEOTGAE: a weathered wiry old man with a grey stubbly beard, a battered wide-brimmed oilskin rain hat, a patched yellow raincoat, rolled trousers, holding a long wooden oar. Row 1: $STD. Row 2: sitting on a crate beside a rope with the oar across his knees; pointing far away across the water; untying a mooring rope cheerfully; laughing. Rows 3 and 4 are the LIGHTHOUSE KEEPER GRANNY: a tall thin old woman with long grey hair in a braid, round spectacles, a thick knitted shawl over a dark dress, holding a small brass lantern. Row 3: $STD. Row 4: raising the lantern high; looking at something with surprise and her hand on her chest; wiping a tear; waving from far away."
NAME[15]="개구리우체부·나루터여관주인"
PROMPT[15]="These are inhabitants of Nebel, a foggy lakeside ferry harbor. Rows 1 and 2 are the FROG MAILMAN: a small round green frog standing upright, about half the height of an adult, wearing a little blue mail cap and a blue postman vest, hugging a huge bulging brown mail sack bigger than himself with letters sticking out. Row 1: $STD. Row 2: crying with big tears hugging the sack; hopping excitedly with letters flying; reading an envelope; saluting. Rows 3 and 4 are the HARBOR INN KEEPER: a friendly middle-aged woman with curly red hair in a kerchief, freckles, a striped apron over a green dress, holding a steaming bowl of soup. Row 3: $STD. Row 4: covering her mouth in surprise and pointing; ladling soup; gossiping with a hand beside her mouth; waving."
NAME[16]="나루터상인·작은뭉게"
PROMPT[16]="Rows 1 and 2 are the HARBOR MERCHANT: a stout bearded fishmonger in rubber boots and a thick wool sweater, a knit cap, a wooden tray of fish and rope coils. Row 1: $STD. Row 2: holding up a big fish proudly; counting coins; tying a rope; bowing. Rows 3 and 4 are a SMALL CLOUD named Mungge, a puffy grey-white cloud creature only the size of a fist with big teary dark eyes and a small mouth, drawn small and centered in each cell. Row 3: four floating poses: shy looking down; smiling; crying a little drizzle; sleeping. Row 4: four poses: waving a tiny cloud arm; surprised; pointing; snuggling as if on a shoulder."
NAME[17]="구반장·황사장"
PROMPT[17]="These are people of Waiting Village, a humble camp town of ordinary modern Korean people who fell into a fantasy world years ago and still wear what they arrived in. Rows 1 and 2 are FOREMAN GU: a lean old man in his seventies with short grey hair, thick black-rimmed glasses, a faded brown cardigan over a grey shirt, a red armband on his left arm, holding a thick ledger and a pencil. Row 1: $STD. Row 2: sitting on a stool writing in the ledger; shaking his head slowly with a stern look; adjusting the armband; looking far away with a tired face. Rows 3 and 4 are BOSS HWANG: a stocky cheerful man in his forties with a buzz cut, a towel tied around his head, a white T-shirt with rolled sleeves, a stained red apron, holding a big round iron pot lid like a shield in one hand and a strainer ladle in the other. Row 3: $STD. Row 4: frying with the pot lid raised against oil splashes; holding out a piece of red-glazed fried chicken; wiping his eyes with his wrist; laughing with both arms open."
NAME[18]="한결·택배기사"
PROMPT[18]="These are people of Waiting Village, a humble camp town of ordinary modern Korean people who fell into a fantasy world. Rows 1 and 2 are HANGYEOL: a skinny high-school senior boy of eighteen with messy black hair and tired eyes, a navy Korean school uniform blazer with a loosened tie, worn sneakers, holding a battered hand-copied workbook. Row 1: $STD. Row 2: sitting on a crate solving problems in the workbook with a pencil; jumping up surprised; crying and laughing at once wiping his eyes; running forward waving the workbook. Rows 3 and 4 are the DELIVERY DRIVER: a weary man in his late thirties with short hair and stubble, a grey work cap, a blue quilted delivery vest over a long-sleeve shirt, work gloves, always hugging a small brown cardboard parcel box with a white shipping label. Row 3: $STD. Row 4: sitting on a log hugging the box and staring down; crying silently with the box; holding the box out with both hands; bowing politely."
NAME[19]="넥타이남자·작업복여자·앞치마노인"
PROMPT[19]="These are people of Waiting Village, a humble camp town of ordinary modern Korean people who fell into a fantasy world years ago. Row 1 is a TIRED OFFICE MAN in his fifties with thinning hair, a faded white shirt and a loose old necktie, slacks held up with string: $STD. Row 2 is a FACTORY WORKER WOMAN in her thirties with a short ponytail, a grey work uniform jumpsuit with patches and a name tag, carrying a wooden tray of goods (she runs the village stall): $STD. Rows 3 and 4 are an OLD MAN IN AN APRON in his seventies, bald with white side hair, a white kitchen apron over a sweater, slippers (he runs the village inn tent). Row 3: $STD. Row 4: scratching his head trying to remember; sweeping; offering a blanket; dozing on a chair."
NAME[20]="창구직원·근위대장격식"
PROMPT[20]="Rows 1 and 2 are a COUNTER CLERK GOLEM of a government service hall: a stiff human-sized figure made of neatly stacked white office papers and forms, wearing grey sleeve covers and a little office vest, and instead of a face it has a small wooden placard hung over its head like a sign (a blank cream placard with a brown frame, no text). Row 1: $STD. Row 2: stamping a paper with a rubber stamp; flipping its placard over; slumped asleep behind the placard; pointing stiffly to the side. Rows 3 and 4 are GUARD CAPTAIN GYEOKSIK, the royal guard captain who is etiquette wearing armor: a tall rigid man in his forties with a perfectly trimmed moustache, polished silver plate armor with gold trim, a tall plumed helmet with a red feather crest, a long royal blue cape, white gloves, a ceremonial sword at his hip, heels always together. Row 3: $STD. Row 4: kneeling on one knee with his head bowed and a hand on his chest; saluting crisply; unrolling a long gold-edged parchment scroll and reading; marching stiffly forward."
NAME[21]="근위병·빵집주인"
PROMPT[21]="Rows 1 and 2 are a ROYAL GUARD soldier: polished silver armor with a blue tabard, a closed helmet with a short blue plume, holding a long spear whose tip is a big red rubber official stamp instead of a blade. Row 1: $STD. Row 2: kneeling on one knee with the spear upright; pointing the stamp spear forward; marching with the spear on the shoulder; standing stiffly at attention. Rows 3 and 4 are a BAKER of the royal capital: a plump cheerful woman in her forties with a white baker's cap, flour on her cheeks, a white apron over a blue dress, holding a basket of round bread loaves. Row 3: $STD. Row 4: handing out a loaf; pulling a paper ticket from a small box and calling a number; wiping her brow tiredly; laughing with flour puffing up."
NAME[22]="왕도여관·왕도상인·번호표할아버지·공원아가씨"
PROMPT[22]="These are people of the orderly white-stone royal capital. Row 1 is an INNKEEPER: a slim neat man in his thirties with slick hair, a burgundy waistcoat over a white shirt, a little bow tie, holding a brass key ring: $STD. Row 2 is a MERCHANT: a sharp middle-aged woman with her hair in a bun, round spectacles, a green shop apron with many pockets, holding a ledger and an abacus: $STD. Row 3 is an OLD MAN WITH A TICKET: a frail old man in his eighties with a long white beard, a faded brown coat and a cane, clutching a very old yellowed paper number ticket: $STD. Row 4 is a YOUNG WOMAN IN THE PARK: a young woman in her twenties with long chestnut hair in a ribbon, a pale yellow dress, holding a closed parasol and a paper number ticket: $STD."
NAME[10]="오아시스상인·사막꼬마"
PROMPT[10]="These are people of a desert oasis village. Rows 1 and 2 are the OASIS MERCHANT: a lanky man with a thin pointed mustache, a red fez hat, a vest covered with hanging trinkets and small rugs over his shoulder. Row 1: $STD. Row 2: unrolling a rug proudly; holding up a shiny lamp; counting coins; bowing. Rows 3 and 4 are a DESERT KID: a small child about seven, half the height of an adult, a white head wrap, a light blue tunic, sandals, holding a tiny toy camel. Row 3: $STD. Row 4: building a sand castle; pointing excitedly; hiding behind the toy camel; jumping."
;;
small_slime|small_rat|small_bee|small_poison|small_roar|small_treant|small_cactus|small_scorp|dongdong)
GRID="6 columns by 6 rows"
SMALL="This is a SMALL low-resolution sprite: draw it with big chunky pixels and very few details, as if each sprite were only about 24 pixels tall, the same chunky pixel size as the big characters in the reference. Same design as the attached reference sheet. Each row is one 6-frame animation read left to right unless stated otherwise."
case "$WHO" in
small_cactus)
DESC="a Prickly Cactus monster: a small round green barrel cactus with a cute angry face, many white spines, a little pink flower on top, two stubby root feet. $SMALL"
NAME[1]="따끔선인장-작게"
PROMPT[1]="Row 1: idle bobbing loop. Row 2: hopping walk loop toward the RIGHT. Row 3: burrowed and popping out: frame 1 only a small bump of sand with a tiny flower showing, frame 2 the bump trembling, frame 3 bursting up out of the sand with sand flying, frame 4 fully out with spines flaring and white spike sparks, frames 5-6 settling. Row 4: frames 1-2 hit reaction; frames 3-6 defeat: toppling, crumbling, puff of sand, only its pink flower left on the ground. Row 5: burrowing back into the sand: sinking, half in, only top, small bump, flat sand, empty. Row 6: six separate items: a pink cactus flower; a single white spine; a small sand bump; an empty cell; an empty cell; an empty cell."
;;
small_scorp)
DESC="a Sand Scorpion monster: a chunky orange-brown scorpion with a thick armored shell plate on its back, big pincers, a curled tail with a glowing purple stinger, side profile facing RIGHT. $SMALL"
NAME[1]="모래전갈-작게"
PROMPT[1]="All rows side profile facing RIGHT. Row 1: idle loop, tail swaying, pincers clicking. Row 2: scuttling walk loop. Row 3: sting attack: frames 1-2 warning pose raising the tail high with the stinger glowing purple, frame 3 lunging forward, frame 4 jabbing with a purple spark, frames 5-6 pulling back. Row 4: shell broken: frame 1 hit by a big smash, frame 2 the back armor plate cracking, frame 3 shell pieces flying, frame 4 a softer pale body without its armor looking scared, frames 5-6 trembling. Row 5: frames 1-2 hit reaction; frames 3-6 defeat: flipping over, legs up, puff of sand, the purple stinger left on the ground. Row 6: six separate items: a curved purple scorpion stinger; a shell plate piece; an empty cell; an empty cell; an empty cell; an empty cell."
;;
small_poison)
DESC="a Poison Mushroom monster: a purple mushroom with a wide spotted cap (pale violet spots), a short pale stem body with two stubby legs and tiny arms, sly half-closed eyes and a smirk, faint purple spore haze. $SMALL"
NAME[1]="독버섯-작게"
PROMPT[1]="Row 1: idle swaying loop, cap bobbing. Row 2: waddling walk loop toward the RIGHT. Row 3: spore burst attack: frames 1-2 warning pose puffing up the cap, trembling and turning darker purple, frame 3 squeezing, frame 4 releasing a big round cloud of purple spores all around it, frames 5-6 spores drifting and the mushroom relieved. Row 4: frames 1-2 hit reaction with eyes shut; frames 3-6 defeat: wobbling, toppling over, crumbling into purple dust, a small cloth pouch of spores left behind. Row 5: popping up out of the ground: a tiny bump, cap emerging, half out, fully out, stretching, settled. Row 6: six separate items: a small cloth pouch tied with string full of purple spores; a single purple spore puff; a purple mushroom cap; an empty cell; an empty cell; an empty cell."
;;
small_roar)
DESC="a Shouting Mushroom monster: a bright orange mushroom with a frilly wavy cap like a chanterelle, a stout stem body with stubby legs, a very big mouth, angry thick eyebrows, always grumpy. $SMALL"
NAME[1]="버럭버섯-작게"
PROMPT[1]="Row 1: idle grumpy bouncing loop. Row 2: stomping walk loop toward the RIGHT. Row 3: ROAR attack: frames 1-2 warning pose taking a huge breath, puffing up with eyes bulging and cap flaring, frame 3 shouting with its mouth wide open and big white sound rings bursting outward, frame 4 bigger sound rings, frames 5-6 panting. Row 4: frames 1-2 hit reaction; frames 3-6 defeat: dizzy, collapsing, puff of orange dust, its frilly orange cap left on the ground. Row 5: shocked and shrinking when cheered at: flinching, cowering with hands over ears, small and quiet, peeking, sulking, sulking. Row 6: six separate items: a frilly orange mushroom cap; a white sound ring burst; an anger mark symbol; an empty cell; an empty cell; an empty cell."
;;
small_treant)
DESC="a Stump Spirit monster: a living old tree stump with a rough thick bark shell, the flat cut top showing growth rings with a little bundle of bright green medicinal herbs and a flower growing on top of its head, two root legs, two short branch arms, glowing amber eyes in a carved-looking face. It is a little bigger than the other small monsters. $SMALL"
NAME[1]="그루터기정령-작게"
PROMPT[1]="Row 1: idle creaking loop. Row 2: slow heavy walk loop toward the RIGHT, roots stepping. Row 3: big swing attack: frames 1-2 warning pose raising both branch arms high and leaning back, frame 3 swinging down hard to the RIGHT, frame 4 impact with a white swoosh and dust, frames 5-6 slow recovery. Row 4: bark broken: frame 1 hit by a big smash, frame 2 the thick bark shell cracking, frame 3 bark pieces flying off, frame 4 a smaller soft pale wood body without its shell looking embarrassed, frames 5-6 that peeled body trembling. Row 5: frames 1-2 hit reaction; frames 3-6 defeat: toppling over, crumbling to wood chips, leaves fluttering, the herb bundle left on the ground. Row 6: six separate items: a tied bundle of fresh green medicinal herbs; a piece of bark; a wood chip; an empty cell; an empty cell; an empty cell."
;;
small_slime)
DESC="a common Slime monster: a small round translucent green jelly blob with two dot eyes and a tiny smile, glossy highlight. $SMALL"
NAME[1]="슬라임-작게"
PROMPT[1]="Row 1: idle wobble loop. Row 2: hopping forward loop (squash, launch, rise, peak stretched, fall, land). Row 3: pounce attack: frames 1-2 warning pose squashed very flat and trembling with an angry face, frame 3 launching, frame 4 high in the air stretched tall, frame 5 slamming down flattened with droplets, frame 6 jiggling recovery. Row 4: frames 1-2 hit reaction dented with eyes shut; frames 3-6 defeat: sagging, melting, puddle, tiny puddle with one blob of jelly. Row 5: popping into existence out of a splat: splat, rising blob, forming, eyes appear, bounce, settled. Row 6: six separate items: a blob of green jelly, a jelly pillow, three small green droplets, an empty cell, an empty cell, an empty cell."
;;
small_rat)
DESC="a Field Rat monster: a chubby brown field mouse, big round ears, buck teeth, pink tail, side profile facing RIGHT. $SMALL"
NAME[1]="들쥐-작게"
PROMPT[1]="All rows side profile facing RIGHT. Row 1: fast scurrying run loop. Row 2: bite attack: frames 1-2 warning pose crouched low with rump raised and tail straight up, frame 3 dashing forward stretched with speed lines, frame 4 chomping with a white bite spark, frames 5-6 hopping backward. Row 3: idle sitting up: sniff, sniff, look left, look right, scratch ear, blink. Row 4: frames 1-2 hit reaction; frames 3-6 defeat: tumbling, on its back, puff of dust, tiny puff. Row 5: fleeing while carrying a carrot in its mouth, run loop. Row 6: dizzy sitting loop with swirl eyes."
;;
small_bee)
DESC="a Honey Bee monster: a round fuzzy yellow-and-brown striped bee, small translucent wings, big angry cute eyes, short stinger, carrying a tiny honey pot, flying, side profile facing RIGHT. $SMALL"
NAME[1]="꿀벌-작게"
PROMPT[1]="All rows side profile facing RIGHT. Row 1: hovering flight loop, wings in different positions, body bobbing. Row 2: dive sting attack: frames 1-2 warning pose rearing up with a bright glint on the stinger, frame 3 diving diagonally down-right with speed lines, frame 4 jabbing with a white spark, frames 5-6 pulling back up. Row 3: shot down: hit by an arrow, tumbling, tumbling lower, lying on the ground dizzy, shaking head, taking off again. Row 4: frames 1-2 hit reaction; frames 3-5 defeat: spinning, puff of yellow dust, smaller puff; frame 6 the tiny honey pot alone. Row 5: flying loop moving fast, leaning forward. Row 6: hovering loop without the honey pot."
;;
dongdong)
DESC="Dongdong, a small village boy about seven years old, bowl-cut black hair, gap-toothed grin, yellow tunic, green shorts, sandals, holding a tiny wooden toy sword. $SMALL He is small: only about 32 pixels tall"
NAME[1]="동동-작게"
PROMPT[1]="Row 1 (six separate poses): standing idle facing DOWN; front view talking with mouth open; standing side profile facing RIGHT; standing facing UP (back view); hiding the wooden sword behind his back with a stubborn pout; reaching up on tiptoe to tug at something above him. Row 2: walk cycle facing DOWN. Row 3: walk cycle side profile facing RIGHT. Row 4: walk cycle facing UP (back view). Row 5: playfully swinging the wooden sword, front view. Row 6 (six separate poses): laughing; crying; amazed with sparkling eyes; waving goodbye; handing the wooden sword forward with both hands seriously; cheering with both fists up."
;;
esac
;;
minari)
DESC="Minari, a cheerful teenage herbalist girl who travels selling odd potions: messy dark-green hair tied in two buns with a cream ribbon and a tiny green sprout growing on top of her head, round glasses, brown eyes, cream blouse, green apron dress with pockets, white frilled petticoat, white socks, brown lace-up boots, a brown leather satchel stuffed with herbs and lavender on her hip, often holding a small bunch of herbs. She is about three quarters of the height of the adult office worker hero"
TOSS="a light throw of a small round glass potion bottle: frame 1 pulling a bottle from the satchel, frame 2 wind-up, frame 3 throwing with the bottle leaving her hand and a small green sparkle trail, frame 4 recovery with a pleased smile"
CURE="spraying a healing antidote: frame 1 uncorking a big green bottle with both hands, frame 2 swinging it in an arc, frame 3 a wide shower of glittering green droplets and tiny leaves flying forward, frame 4 corking it again with a wink"
NAME[1]="걷기-아래·오른아래·오른·오른위"
PROMPT[1]="Each row is a light skipping 4-frame walk cycle, satchel bouncing. Row 1: walking DOWN. Row 2: walking DOWN-RIGHT. Row 3: walking RIGHT. Row 4: walking UP-RIGHT."
NAME[2]="걷기위·서기·맞기·몸짓"
PROMPT[2]="Row 1: skipping 4-frame walk cycle walking UP. Row 2 (four separate standing idle poses): facing DOWN, facing DOWN-RIGHT, facing RIGHT, facing UP-RIGHT. Row 3 (four separate poses): standing idle facing UP; flinching from a hit (front view, glasses askew); knocked out lying on her back with herbs scattered; reading the little label on a potion bottle, front view. Row 4 (four separate front-view poses): holding out a herb leaf to someone saying 'chew this'; sitting by a campfire holding a blade of grass; pointing with a know-it-all grin; laughing behind her hand."
NAME[3]="던지기-아래·오른아래·오른·오른위"
PROMPT[3]="Every row is $TOSS. Row 1: throwing toward DOWN. Row 2: toward DOWN-RIGHT. Row 3: toward RIGHT (strict side profile). Row 4: toward UP-RIGHT."
NAME[4]="던지기위·해독약-아래·오른아래·오른"
PROMPT[4]="Row 1: $TOSS, toward UP. Rows 2 to 4 are $CURE. Row 2: toward DOWN (square front view). Row 3: toward DOWN-RIGHT. Row 4: toward RIGHT (strict side profile)."
NAME[5]="해독약-오른위·위·약초비·부활꽃"
PROMPT[5]="Rows 1 and 2 are $CURE. Row 1: toward UP-RIGHT. Row 2: toward UP. Row 3: HERB RAIN, front view: frame 1 tossing a handful of seeds high, frame 2 arms raised, frame 3 green leaves and petals raining down around her with small healing sparkles, frame 4 twirling happily. Row 4: REVIVAL FLOWER, front view: frame 1 kneeling and planting a seed, frame 2 a glowing sprout rising, frame 3 a big shining white-and-gold flower blooming with a burst of light, frame 4 standing up proudly beside it."
;;
lulu)
DESC="Lulu, a runaway princess pretending to be an ordinary girl: very long wavy golden-blonde hair with one ahoge strand, red eyes, a bright smug open smile, a small golden crown set with red gems that she insists is just a hairband, a dark-brown hooded traveling cloak with a gold clasp, a frilly pink layered dress, brown lace-up boots, holding a small pink pennant cheering flag on a stick. She is about three quarters of the height of the adult office worker hero"
POKE="a weak clumsy poke with the little flag stick: frame 1 wind-up, frame 2 lunge, frame 3 poke with a tiny white sparkle, frame 4 stumbling back"
CHEER="loud CHEERING: frame 1 deep breath with the flag raised, frame 2 waving the flag wide and shouting with musical notes, frame 3 jumping with arms up and big golden sparkles and notes bursting outward, frame 4 landing with a proud grin"
NAME[1]="걷기-아래·오른아래·오른·오른위"
PROMPT[1]="Each row is a 4-frame walk cycle of someone not used to walking: slightly unsteady, cloak swaying, hair bouncing. Row 1: walking DOWN. Row 2: walking DOWN-RIGHT. Row 3: walking RIGHT. Row 4: walking UP-RIGHT."
NAME[2]="걷기위·서기·맞기·몸짓"
PROMPT[2]="Row 1: 4-frame walk cycle walking UP. Row 2 (four separate standing idle poses): facing DOWN, facing DOWN-RIGHT, facing RIGHT, facing UP-RIGHT. Row 3 (four separate poses): standing idle facing UP; flinching from a hit (front view, crown tilted); knocked out lying on her back with the flag beside her; tripping over a stone, arms flailing, front view. Row 4 (four separate front-view poses): frozen in shock with a hand over her mouth; nervously covering the crown with both hands; pointing proudly at herself; dozing off leaning on something."
NAME[3]="찌르기-아래·오른아래·오른·오른위"
PROMPT[3]="Every row is $POKE. Row 1: toward DOWN. Row 2: toward DOWN-RIGHT. Row 3: toward RIGHT (strict side profile). Row 4: toward UP-RIGHT."
NAME[4]="찌르기위·응원-아래·오른아래·오른"
PROMPT[4]="Row 1: $POKE, toward UP. Rows 2 to 4 are $CHEER. Row 2: facing DOWN (square front view). Row 3: facing DOWN-RIGHT. Row 4: facing RIGHT (strict side profile)."
NAME[5]="응원-오른위·위·박자·행진곡"
PROMPT[5]="Rows 1 and 2 are $CHEER. Row 1: facing UP-RIGHT. Row 2: facing UP. Row 3: KEEPING THE BEAT, front view: 4-frame loop of clapping her hands overhead in rhythm, small music notes popping. Row 4: ROYAL MARCH, front view: frame 1 standing tall with the flag held straight up like a royal standard, frame 2 marching in place with a regal face, frame 3 a big golden royal fanfare burst with trumpets of light and sparkles all around, frame 4 a graceful princess curtsy."
;;
nana)
DESC="Nana, a cocky teenage desert thief girl and treasure hunter: messy short pink hair with an ahoge, pink cat ears and a long pink cat tail, golden cat-like eyes, a fang in her grin, a yellow scarf, a dark navy cropped jacket over a white shirt with laces, dark blue shorts, brown belt with pouches, fingerless gloves, brown boots, a bulging brown sack of treasure on her back with gold coins and pearls spilling. She is about three quarters of the height of the adult office worker hero"
STAB="a quick dagger slash with a small curved dagger: frame 1 crouched ready, frame 2 darting in, frame 3 slashing with a thin white arc, frame 4 hopping back with a grin"
FIND="SNIFFING OUT hidden things: frame 1 crouching low with a hand at her ear and ears perked, frame 2 eyes glinting gold with a sparkle, frame 3 pointing sharply forward with a golden exclamation spark and a beam of light reaching the ground ahead, frame 4 smug grin with arms crossed"
NAME[1]="걷기-아래·오른아래·오른·오른위"
PROMPT[1]="Each row is a light sneaky 4-frame walk cycle, tail swaying, sack bouncing. Row 1: walking DOWN. Row 2: walking DOWN-RIGHT. Row 3: walking RIGHT. Row 4: walking UP-RIGHT."
NAME[2]="걷기위·서기·맞기·몸짓"
PROMPT[2]="Row 1: sneaky 4-frame walk cycle walking UP. Row 2 (four separate standing idle poses): facing DOWN, facing DOWN-RIGHT, facing RIGHT, facing UP-RIGHT. Row 3 (four separate poses): standing idle facing UP; flinching from a hit (front view, ears flat); knocked out lying on her back with coins scattered; sitting on top of a wall dangling her legs and rifling through a wallet. Row 4 (four separate front-view poses): holding up a small glowing smartphone to the sun curiously; tossing something to someone; shrugging with a smug grin; tail puffed up in surprise."
NAME[3]="베기-아래·오른아래·오른·오른위"
PROMPT[3]="Every row is $STAB. Row 1: toward DOWN. Row 2: toward DOWN-RIGHT. Row 3: toward RIGHT (strict side profile). Row 4: toward UP-RIGHT."
NAME[4]="베기위·찾아내기-아래·오른아래·오른"
PROMPT[4]="Row 1: $STAB, toward UP. Rows 2 to 4 are $FIND. Row 2: facing DOWN (square front view). Row 3: facing DOWN-RIGHT. Row 4: facing RIGHT (strict side profile)."
NAME[5]="찾아내기-오른위·위·슬쩍·그림자습격"
PROMPT[5]="Rows 1 and 2 are $FIND. Row 1: facing UP-RIGHT. Row 2: facing UP. Row 3: SWIPE, front view: frame 1 dashing past, frame 2 a quick hand flick, frame 3 holding up a stolen gold coin with a twinkle, frame 4 tucking it into the sack. Row 4: SHADOW STRIKE, front view: frame 1 melting into a dark shadow, frame 2 a dark purple blur streaking, frame 3 reappearing mid-slash with many afterimages, frame 4 landing in a crouch with a grin."
;;
dolsoe)
DESC="Dolsoe, a stoic, huge, broad-shouldered shield soldier in his thirties, a head taller than the adult office worker hero: square jaw, thick eyebrows, small serious eyes, short dark stubble, a battered steel helmet with a nose guard, a thick grey fur mantle over a dented iron breastplate, brown padded leather sleeves, heavy iron boots, and a HUGE rectangular wooden tower shield with iron rims and a carved snowflake, held in his left hand; a short club on his belt. Snow on his shoulders and helmet. He always looks calm and unmoving"
BASH="a heavy SHIELD BASH: frame 1 bracing low behind the shield, frame 2 stepping forward, frame 3 ramming the shield forward with a white impact burst, frame 4 recovering steadily"
BLOCK="STEPPING IN TO BLOCK: frame 1 one big sidestep with the shield coming up, frame 2 planting the tower shield firmly in the ground with both hands and bracing, frame 3 a white snow-burst impact splattering on the shield face while he does not move at all, frame 4 lowering the shield slightly with a calm nod"
NAME[1]="걷기-아래·오른아래·오른·오른위"
PROMPT[1]="Each row is a heavy, steady 4-frame walk cycle, shield swaying slightly. Row 1: walking DOWN. Row 2: walking DOWN-RIGHT. Row 3: walking RIGHT. Row 4: walking UP-RIGHT."
NAME[2]="걷기위·서기·맞기·몸짓"
PROMPT[2]="Row 1: heavy 4-frame walk cycle walking UP. Row 2 (four separate standing idle poses): facing DOWN, facing DOWN-RIGHT, facing RIGHT, facing UP-RIGHT. Row 3 (four separate poses): standing idle facing UP; taking a hit without flinching (front view, snow splattered on his face, eyes closed); knocked out lying on his back with the shield on his chest; standing stiffly in a snowfield with snow piled on his helmet and shoulders. Row 4 (four separate front-view poses): bowing his head silently; awkwardly standing SIDE BY SIDE pose, arms stiff at his sides; putting down his shield on the ground respectfully; sitting cross-legged very straight-backed."
NAME[3]="밀치기-아래·오른아래·오른·오른위"
PROMPT[3]="Every row is $BASH. Row 1: toward DOWN. Row 2: toward DOWN-RIGHT. Row 3: toward RIGHT (strict side profile). Row 4: toward UP-RIGHT."
NAME[4]="밀치기위·막아서기-아래·오른아래·오른"
PROMPT[4]="Row 1: $BASH, toward UP. Rows 2 to 4 are $BLOCK. Row 2: facing DOWN (square front view). Row 3: facing DOWN-RIGHT. Row 4: facing RIGHT (strict side profile)."
NAME[5]="막아서기-오른위·위·끌어당기기·수호의맹세"
PROMPT[5]="Rows 1 and 2 are $BLOCK. Row 1: facing UP-RIGHT. Row 2: facing UP. Row 3: TAUNT, front view: frame 1 banging the club on the shield, frame 2 shouting with a red angry-mark symbol, frame 3 red lines pulling in toward him, frame 4 bracing with a glare. Row 4: GUARDIAN OATH, front view: frame 1 raising the shield high, frame 2 slamming it into the ground, frame 3 a big translucent golden dome of light spreading out around him, frame 4 kneeling behind the shield inside the glowing dome."
;;
golem)
GRID="3 columns by 3 rows"
DESC="Kkongkkong, the ice golem gatekeeper: a hulking golem twice as tall as a person made of rough blue-white ice blocks and packed snow, a big square head with two small glowing pale-blue eyes and a crack for a mouth, huge block fists, moss and old frozen fish stuck inside its icy body. It looks old, tired and loyal. It fills most of each cell"
NAME[1]="꽁꽁이-서기·얼음덩이·서리갑옷"
PROMPT[1]="Each row is a 3-frame animation. Row 1: idle loop, standing guard, slowly breathing frost. Row 2: ICE CHUNK THROW: frame 1 warning pose lifting a big ice boulder overhead with both arms, frame 2 hurling it forward, frame 3 follow-through with ice shards. Row 3: FROST ARMOR: frame 1 crossing its arms as white frost crystals grow, frame 2 covered in a thick shining layer of spiky frost armor plates, frame 3 the frost armor glowing bright blue."
NAME[2]="꽁꽁이-갑옷깨짐·내리치기·흩어짐"
PROMPT[2]="Nine separate frames. Row 1: frame 1 frost armor shattering with ice shards flying; frame 2 staggering without armor; frame 3 hit reaction with eyes shut. Row 2: frame 1 warning pose raising both fists; frame 2 slamming the ground with a ring of ice cracks; frame 3 dust of snow settling. Row 3: defeat: frame 1 kneeling slowly, frame 2 cracking apart into big ice chunks, frame 3 a pile of ice pieces with one large chunk on top glowing faintly."
;;
yeti)
GRID="3 columns by 3 rows"
DESC="the Snow Yeti Chief: an enormous shaggy white-furred yeti three times as tall as a person, long arms, big hands with cracked red-chapped knuckles, a broad grey face with small worried dark eyes and big lower teeth, a thick woolly fur scarf around its neck. It looks scary at first but sad and anxious. It fills most of each cell"
NAME[1]="설인-서기·눈덩이·고함"
PROMPT[1]="Each row is a 3-frame animation. Row 1: idle loop, looking back over its shoulder nervously. Row 2: GIANT SNOWBALL: frame 1 warning pose lifting a gigantic snowball overhead, frame 2 hurling it, frame 3 follow-through with snow spray. Row 3: ROAR: frame 1 deep breath chest puffed, frame 2 roaring with mouth wide and big white sound rings, frame 3 echo rings fading."
NAME[2]="설인-맞음·절반·쓰러짐"
PROMPT[2]="Nine separate frames. Row 1: frame 1 hit reaction eyes shut; frame 2 stumbling back; frame 3 glancing anxiously behind itself. Row 2: frame 1 warning pose crouching to charge; frame 2 charging forward on all fours with snow flying; frame 3 skidding stop. Row 3: defeat: frame 1 falling to one knee, frame 2 kneeling with one hand still pressed against an ice wall to its right, frame 3 sitting slumped and breathing hard with misty breath."
NAME[3]="설인-종이·목도리·문"
PROMPT[3]="Nine separate frames, the yeti calm and gentle now. Row 1: frame 1 pulling a stiff frozen paper out of its fur, frame 2 holding the paper out, frame 3 pointing to the right with a big finger. Row 2: frame 1 pulling one ice block out from the bottom of a wall, frame 2 unwinding its woolly fur scarf from its neck, frame 3 holding the scarf out gently with both hands. Row 3: frame 1 pushing a huge ice block aside with both hands, frame 2 waving one big hand goodbye, frame 3 sitting quietly in the snow with a small smile."
;;
small_snow|small_penguin|small_icebat)
GRID="6 columns by 6 rows"
SMALL2="This is a SMALL low-resolution monster sprite: draw it with big chunky pixels and very few details, as if each sprite were only about 24 pixels tall. Match the attached reference sheet (a small monster of the same game) exactly in pixel size, palette style, outline weight and layout; only the creature is different. Each row is one 6-frame animation read left to right unless stated otherwise."
case "$WHO" in
small_snow)
DESC="a Sulky Snowman monster: a lumpy two-ball snowman with a grumpy pouting face made of coal eyes, a long orange carrot nose, twig arms, a tilted little bucket hat. $SMALL2"
NAME[1]="삐진눈사람-작게"
PROMPT[1]="Row 1: idle loop, sulking and bobbing. Row 2: sliding hop walk loop toward the RIGHT. Row 3: snowball throw: frames 1-2 warning pose scooping and raising a snowball high with a glint, frame 3 winding up, frame 4 throwing, frames 5-6 a round white snowball flying to the right. Row 4: frames 1-2 hit reaction; frames 3-6 defeat: wobbling, top ball falling off, melting into a puddle, only the carrot nose left. Row 5: six frames of a flying round snowball projectile spinning (small, centered). Row 6: six separate items: an orange carrot nose; a small snowball; a white splat of snow on the ground; an empty cell; an empty cell; an empty cell."
;;
small_penguin)
DESC="a Penguin Thief monster: a chubby little penguin with a black robber's eye mask, a tiny striped scarf, a sly grin, a small bulging coin sack, side profile facing RIGHT. $SMALL2"
NAME[1]="펭귄도둑-작게"
PROMPT[1]="All rows side profile facing RIGHT. Row 1: idle waddle-in-place loop, looking sneaky. Row 2: fast waddle-run loop. Row 3: steal: frames 1-2 warning pose crouching with a glint, frame 3 belly-sliding forward on the ice with speed lines, frame 4 bumping with a white spark, frame 5 grabbing a gold coin, frame 6 hugging the coin sack happily. Row 4: frames 1-2 hit reaction; frames 3-6 defeat: dizzy spin, falling on its belly, puff of snow, a black feather left on the ground. Row 5: fleeing: six frames of belly-sliding away fast with the coin sack, coins dropping behind. Row 6: six separate items: a black-and-white penguin feather; a gold coin; a small fish; an empty cell; an empty cell; an empty cell."
;;
small_icebat)
DESC="an Ice Bat monster: a small round pale-blue bat with frosty icicle-tipped wings, big ears, tiny fangs and glowing cyan eyes, side profile facing RIGHT. $SMALL2"
NAME[1]="얼음박쥐-작게"
PROMPT[1]="All rows side profile facing RIGHT. Row 1: hovering flight loop, wings flapping in different positions. Row 2: fast flying loop with speed lines. Row 3: dive bite: frames 1-2 warning pose rising up with eyes flashing, frame 3 diving down-right, frame 4 biting with a white spark, frames 5-6 flying back up. Row 4: shot down: frame 1 hit by an arrow, frames 2-3 tumbling down, frame 4 lying on the ground dizzy, frames 5-6 shaking its head and flying up again. Row 5: frames 1-2 hit reaction; frames 3-6 defeat: spinning, shattering into ice sparkles, a tiny ice crystal left. Row 6: six separate items: a small ice crystal; a frosty bat wing; an empty cell; an empty cell; an empty cell; an empty cell."
;;
esac
;;
kkubeok)
DESC="Kkubeok, a perpetually sleepy young wizard boy in his late teens: half-closed droopy eyes with dark circles, messy silver-lavender hair, a huge floppy dark-blue pointed wizard hat with little yellow stars pulled low, a long dark-blue robe with star trim a bit too big for him so the sleeves cover his hands, a wooden staff with a small white pillow tied to its tip, soft slippers. He yawns a lot. He is about three quarters of the height of the adult office worker hero"
ZAP="a lazy staff whack: frame 1 yawning while lifting the pillow staff, frame 2 swinging it, frame 3 a soft bonk with a tiny white puff, frame 4 leaning on the staff half-asleep"
FIRE="casting a FIREBALL: frame 1 eyes opening slightly with the staff raised, frame 2 a glowing orange flame gathering at the staff tip, frame 3 a round orange fireball shooting forward with a bright flash, frame 4 lowering the staff and yawning with a small smoke wisp"
NAME[1]="걷기-아래·오른아래·오른·오른위"
PROMPT[1]="Each row is a slow shuffling sleepy 4-frame walk cycle, hat flopping, robe swaying. Row 1: walking DOWN. Row 2: walking DOWN-RIGHT. Row 3: walking RIGHT. Row 4: walking UP-RIGHT."
NAME[2]="걷기위·서기·맞기·몸짓"
PROMPT[2]="Row 1: shuffling 4-frame walk cycle walking UP. Row 2 (four separate standing idle poses): facing DOWN, facing DOWN-RIGHT, facing RIGHT, facing UP-RIGHT. Row 3 (four separate poses): standing idle facing UP; flinching from a hit (front view, hat knocked askew); knocked out lying on his back snoring with a Z bubble; sleeping sitting against a wooden post with the hat over his eyes and a Z bubble. Row 4 (four separate front-view poses): one eye opening grumpily; a huge yawn with arms stretched; rubbing an eye; dozing off standing with head nodding forward."
NAME[3]="때리기-아래·오른아래·오른·오른위"
PROMPT[3]="Every row is $ZAP. Row 1: toward DOWN. Row 2: toward DOWN-RIGHT. Row 3: toward RIGHT (strict side profile). Row 4: toward UP-RIGHT."
NAME[4]="때리기위·화염구-아래·오른아래·오른"
PROMPT[4]="Row 1: $ZAP, toward UP. Rows 2 to 4 are $FIRE. Row 2: facing DOWN (square front view). Row 3: facing DOWN-RIGHT. Row 4: facing RIGHT (strict side profile)."
NAME[5]="화염구-오른위·위·잠의안개·별똥별비"
PROMPT[5]="Rows 1 and 2 are $FIRE. Row 1: facing UP-RIGHT. Row 2: facing UP. Row 3: SLEEP MIST, front view: frame 1 waving the pillow staff in a circle, frame 2 a soft lavender mist with tiny Z letters spreading out, frame 3 the mist wide around him, frame 4 him nodding off proudly. Row 4: STARFALL, front view: frame 1 pointing the staff straight up with eyes fully open for once, frame 2 the sky glowing with golden light, frame 3 many small falling stars streaking down around him, frame 4 collapsing asleep on his pillow staff."
;;
octo)
GRID="3 columns by 3 rows"
DESC="Ink, the octopus priest boss of a sunken lake temple: a large dignified purple-blue octopus twice as tall as a person wearing a tall white-and-gold priest's mitre and a tattered priestly stole, wise heavy-lidded eyes, eight curling tentacles, one tentacle shorter than the others, seaweed and small shells stuck to it. It fills most of each cell"
NAME[1]="먹물-서기·먹물·분신"
PROMPT[1]="Each row is a 3-frame animation. Row 1: idle loop, floating slightly, tentacles curling slowly. Row 2: INK SCARE: frame 1 warning pose puffing up with a dark aura, frame 2 spraying a big black ink cloud with scary eyes inside it, frame 3 ink splatters spreading. Row 3: WATER CLONES: frame 1 raising tentacles with water swirling, frame 2 splitting into a translucent watery copy beside it, frame 3 several watery copies around it."
NAME[2]="먹물-맞음·부르기·쓰러짐"
PROMPT[2]="Nine separate frames. Row 1: frame 1 hit reaction eyes shut; frame 2 staggering; frame 3 tentacles flailing. Row 2: frame 1 warning pose raising all tentacles; frame 2 summoning small floating blue-green spirit flames with a glow; frame 3 slamming tentacles on the floor with a water splash ring. Row 3: defeat: frame 1 sinking down slowly, frame 2 the mitre falling off, frame 3 lying still with a calm face, pointing one tentacle toward the right."
;;
fogking)
GRID="3 columns by 3 rows"
DESC="Mungge, the 'fog demon lord': a gigantic soft grey-white cloud creature three times as tall as a person, round and puffy, with big teary dark eyes, a wobbly pouting mouth, two stubby cloud arms, tiny purple sparkles of magic around it. It looks scary from far away but is actually a lonely crybaby. It fills most of each cell"
NAME[1]="뭉게-서기·방패·숨기"
PROMPT[1]="Each row is a 3-frame animation. Row 1: idle loop, puffing and sniffling, a few tears. Row 2: FOG SHIELD: frame 1 hugging itself, frame 2 wrapped in a thick translucent jelly-like fog bubble, frame 3 the bubble shining. Row 3: HIDING IN FOG: frame 1 spreading thin, frame 2 half faded into fog with only eyes visible, frame 3 almost invisible, just a faint outline and eyes."
NAME[2]="뭉게-구슬·고함·독안개"
PROMPT[2]="Nine separate frames. Row 1: DARK ORB: frame 1 warning pose holding up a dark purple orb, frame 2 throwing it like a tantrum, frame 3 follow-through. Row 2: ROAR: frame 1 deep breath puffing up, frame 2 wailing loudly with mouth wide and big white sound rings and tears flying, frame 3 sobbing. Row 3: POISON FOG: frame 1 sniffling, frame 2 releasing a sickly green-grey mist around itself, frame 3 the mist spreading."
NAME[3]="뭉게-분신·쓰러짐·작은뭉게"
PROMPT[3]="Nine separate frames. Row 1: CLONES: frame 1 stretching, frame 2 splitting into a smaller grey copy beside it, frame 3 three small copies around it. Row 2: defeat: frame 1 deflating with surprise, frame 2 sitting slumped and crying with a little drizzle of rain, frame 3 holding out a crumpled paper with a red stamp shyly. Row 3: the SMALL Mungge, now only the size of a fist (draw it small in the center of each cell): frame 1 small puffy cloud with teary eyes looking up hopefully, frame 2 small cloud smiling, frame 3 small cloud sitting as if on someone's shoulder."
;;
small_lakeslime|small_crab|small_wisp)
GRID="6 columns by 6 rows"
SMALL2="This is a SMALL low-resolution monster sprite: draw it with big chunky pixels and very few details, as if each sprite were only about 24 pixels tall. Match the attached reference sheet (a small monster of the same game) exactly in pixel size, palette style, outline weight and layout; only the creature is different. Each row is one 6-frame animation read left to right unless stated otherwise."
case "$WHO" in
small_lakeslime)
DESC="a Water Droplet Slime monster: a clear light-blue teardrop-shaped slime with a shiny highlight and a cute determined face, a tiny ripple at its base. $SMALL2"
NAME[1]="물방울슬라임-작게"
PROMPT[1]="Row 1: idle wobble loop. Row 2: bouncy hop toward the RIGHT loop. Row 3: attack: frames 1-2 warning pose squishing down, frame 3 springing forward, frame 4 splashing with white droplets, frames 5-6 recovering. Row 4: frames 1-2 hit reaction; frames 3-6 SPLITTING: stretching sideways, pinching in the middle, splitting into two smaller droplet slimes, two small slimes side by side. Row 5: EVAPORATING by fire: frame 1 flinching orange, frame 2 steaming, frame 3 shrinking with steam, frame 4 a tiny puddle with steam, frame 5 just steam, frame 6 empty. Row 6: six separate items: a clear blue jelly drop; a small water splash; an empty cell; an empty cell; an empty cell; an empty cell."
;;
small_crab)
DESC="a Pincer Crab monster: a chunky red-orange crab with a thick bumpy shell, big snapping pincers, stalk eyes with a grumpy look, side profile facing RIGHT. $SMALL2"
NAME[1]="집게꽃게-작게"
PROMPT[1]="All rows side profile facing RIGHT. Row 1: idle loop, pincers clicking. Row 2: sideways scuttling walk loop. Row 3: pinch attack: frames 1-2 warning pose raising both pincers high, frame 3 lunging, frame 4 snapping with a white spark, frames 5-6 pulling back. Row 4: shell broken: frame 1 hit by a big smash, frame 2 shell cracking, frame 3 shell pieces flying, frame 4 a soft pale crab without its shell looking embarrassed, frames 5-6 trembling. Row 5: frames 1-2 hit reaction; frames 3-6 defeat: flipping over, legs up, puff of sand, a white pearl left on the sand. Row 6: six separate items: a shiny white pearl; a red shell piece; an empty cell; an empty cell; an empty cell; an empty cell."
;;
small_wisp)
DESC="a Will-o-Wisp monster: a small floating blue-green spirit flame with a mischievous face, a wispy tail, faint glow, side profile facing RIGHT. $SMALL2"
NAME[1]="도깨비불-작게"
PROMPT[1]="All rows side profile facing RIGHT. Row 1: floating hover loop, flame flickering. Row 2: fast drifting loop with a trail. Row 3: BOO scare: frames 1-2 warning pose shrinking and glowing brighter, frame 3 puffing up huge with a scary open-mouth face, frame 4 a white 'boo' burst of rings, frames 5-6 giggling and shrinking back. Row 4: shot down: frame 1 hit by an arrow, frames 2-3 tumbling down, frame 4 a small flame flickering on the ground dizzy, frames 5-6 floating back up. Row 5: frames 1-2 hit reaction; frames 3-6 defeat: sputtering, shrinking, a puff of smoke, a tiny glowing ember left. Row 6: six separate items: a small glowing orange ember; a blue-green flame wisp; an empty cell; an empty cell; an empty cell; an empty cell."
;;
esac
;;
small_paper|small_boar)
GRID="6 columns by 6 rows"
SMALL2="This is a SMALL low-resolution monster sprite: draw it with big chunky pixels and very few details, as if each sprite were only about 28 pixels tall. Match the attached reference sheet (a small monster of the same game) exactly in pixel size, palette style, outline weight and layout; only the creature is different. Each row is one 6-frame animation read left to right unless stated otherwise."
case "$WHO" in
small_paper)
DESC="a Paper Golem monster: a stiff human-shaped figure made of many crumpled white paper sheets and old documents bundled together, no face except two dark holes for eyes, a big official order paper pinned on its chest with a red stamp mark and empty boxes, loose sheets fluttering around it, side profile facing RIGHT. $SMALL2"
NAME[1]="서류골렘-작게"
PROMPT[1]="All rows side profile facing RIGHT. Row 1: idle loop, papers fluttering, swaying stiffly. Row 2: stiff marching walk loop. Row 3: attack: frames 1-2 warning pose raising a paper arm high, frame 3 swinging down, frame 4 a slap with white paper bits flying, frames 5-6 pulling back. Row 4: frames 1-2 hit reaction; frames 3-6 COLLAPSING: papers flying apart, falling into a messy pile, a low pile of papers on the ground with the order paper on top, the same pile slightly fluttering. Row 5: RE-FORMING: frames 1-6 the paper pile swirling up and stacking back into the standing golem shape. Row 6: six separate items: a messy pile of papers with a red-stamped order paper on top (the same as row 4 frame 6); the same pile neatly stacked and still with black handwriting on the order paper; a single white paper sheet; a crumpled paper ball; an empty cell; an empty cell."
;;
small_boar)
DESC="a Wild Garlic Boar monster: a stocky brown bristly wild boar with small tusks, a few wild garlic bulbs and white garlic flowers stuck in its mane, a grumpy snout, side profile facing RIGHT. $SMALL2"
NAME[1]="알싸멧돼지-작게"
PROMPT[1]="All rows side profile facing RIGHT. Row 1: idle loop, sniffing the ground. Row 2: trotting walk loop. Row 3: charge: frames 1-2 warning pose pawing the ground with a puff of dust, frames 3-4 charging fast with speed lines, frame 5 a white impact, frame 6 skidding to a stop. Row 4: frames 1-2 hit reaction; frames 3-6 defeat: tumbling over, lying on its side, a puff of dust, a garlic bulb left on the grass. Row 5: frames 1-6 eating garlic loop. Row 6: six separate items: a white garlic bulb; a small boar tusk; an empty cell; an empty cell; an empty cell; an empty cell."
;;
esac
;;
injoo)
GRID="3 columns by 3 rows"
DESC="Injoo, the checkpoint chief boss: a big squat living red ink-pad tin, round and twice as tall as a person, a shiny red lacquered round lid like a hat, a stern face with small square spectacles painted on the tin, short thick arms ending in two huge wooden official seal stamps instead of hands, stubby legs, red ink dripping. It fills most of each cell"
NAME[1]="인주-서기·내리찍기·방패"
PROMPT[1]="Each row is a 3-frame animation. Row 1: idle loop, stamping its stamp hands together impatiently, red ink dripping. Row 2: STAMP SLAM: frame 1 warning pose raising both stamp hands high, frame 2 slamming them down, frame 3 a big red round seal mark on the ground with a shockwave ring. Row 3: PAPER SHIELD: frame 1 crossing its arms, frame 2 wrapped in three layers of floating translucent paper sheets like a barrier, frame 3 the barrier glowing red at the edges."
NAME[2]="인주-맞음·해제·반쯤"
PROMPT[2]="Nine separate frames. Row 1: frame 1 hit reaction eyes shut; frame 2 staggering; frame 3 lid knocked askew. Row 2: receiving documents: frame 1 holding out a stamp hand to take a paper; frame 2 one paper layer of the barrier falling away; frame 3 confused with question-mark sweat drops, the barrier shattering into paper bits. Row 3: half beaten: frame 1 panting with cracks in the tin; frame 2 slamming wildly; frame 3 dizzy with red ink leaking."
NAME[3]="인주-쓰러짐·기록"
PROMPT[3]="Nine separate frames. Row 1: defeat: frame 1 sinking down, frame 2 sitting slumped with red ink leaking out in a puddle, frame 3 lid fallen off, calm. Row 2: a red glowing light calming down: frame 1 sitting with an order paper on its chest, frame 2 the paper with new black handwriting glowing softly, frame 3 the red glow faded to a gentle warm color. Row 3: frame 1 writing carefully in a big ledger with its stamp hand; frame 2 stamping the ledger gently; frame 3 bowing stiffly."
;;
small_ticket|small_mimic)
GRID="6 columns by 6 rows"
SMALL2="This is a SMALL low-resolution monster sprite: draw it with big chunky pixels and very few details, as if each sprite were only about 26 pixels tall. Match the attached reference sheet (a small monster of the same game) exactly in pixel size, palette style, outline weight and layout; only the creature is different. Each row is one 6-frame animation read left to right unless stated otherwise."
case "$WHO" in
small_ticket)
DESC="a Number Ticket Moth monster: a small flying moth whose two pairs of wings are torn-off paper queue number tickets (pale cream paper with a perforated edge and a faint printed black number blob), a tiny dark body with two curly antennae and beady eyes, side profile facing RIGHT. $SMALL2"
NAME[1]="번호표나비-작게"
PROMPT[1]="All rows side profile facing RIGHT. Row 1: hovering loop, paper wings flapping. Row 2: fast zigzag flying loop with a little trail of paper dust. Row 3: dive attack: frames 1-2 warning pose rising up and folding the wings back, frame 3 diving forward, frame 4 a paper cut with white sparks, frames 5-6 fluttering back up. Row 4: shot down: frame 1 hit by an arrow through a wing, frames 2-3 spinning down, frame 4 lying on the floor dizzy, frames 5-6 fluttering back up. Row 5: frames 1-2 hit reaction; frames 3-6 defeat: wings tearing, tumbling, a puff of paper confetti, a single torn number ticket left on the floor. Row 6: six separate items: a torn paper number ticket; a small paper wing; an empty cell; an empty cell; an empty cell; an empty cell."
;;
small_mimic)
DESC="a Filing Cabinet Mimic monster: a short wooden office filing cabinet with three brass-handled drawers that is actually alive: the top drawer opens like a mouth full of paper teeth and a long paper tongue, two small angry eyes peek out from the gap, stubby wooden legs, side profile facing RIGHT. $SMALL2"
NAME[1]="서류함미믹-작게"
PROMPT[1]="All rows side profile facing RIGHT. Row 1: DISGUISED idle: an ordinary closed filing cabinet standing perfectly still, no eyes, no legs visible (all six frames almost identical, only a tiny tremble in frames 3 and 5). Row 2: walking loop on stubby wooden legs, drawer mouth chattering open and shut with eyes visible. Row 3: bite attack: frames 1-2 warning pose leaning back with the drawer mouth wide open, frame 3 lunging forward, frame 4 chomping with white paper bits flying, frames 5-6 pulling back. Row 4: REVEALED: frame 1 the closed cabinet, frame 2 a big white exclamation spark above it, frame 3 eyes popping open in the gap, frame 4 legs popping out, frames 5-6 standing alive and surprised. Row 5: frames 1-2 hit reaction; frames 3-6 defeat: drawers flying open, papers spilling out, collapsing on its side, a small brass key left on the floor. Row 6: six separate items: a small brass drawer key; a paper clip; an empty cell; an empty cell; an empty cell; an empty cell."
;;
esac
;;
staple)
GRID="3 columns by 3 rows"
DESC="Staple, the deputy counter clerk boss: a tall thin weary government clerk twice as tall as a person, wearing a dull grey office uniform with arm sleeve covers and a name badge, but his whole head is a huge black-and-silver desk stapler (a heavy office stapling machine) whose top jaw opens and shuts like a mouth with a CLACK, shiny steel staples glinting inside, two tired small eyes on the side of the stapler head, long arms holding a fan of paper forms. It fills most of each cell"
NAME[1]="스테이플-서기·서류쏘기·묶기"
PROMPT[1]="Each row is a 3-frame animation. Row 1: idle loop, stapler jaw clacking open and shut, shuffling papers. Row 2: PAPER SHOT: frame 1 warning pose pulling back a big stack of papers, frame 2 throwing a flurry of paper sheets forward, frame 3 papers flying with white streaks. Row 3: BINDING: frame 1 warning pose pulling out a long white paper strap, frame 2 lashing it forward like a lasso, frame 3 a tied bundle with a giant staple through the knot."
NAME[2]="스테이플-팻말·맞음·반쯤"
PROMPT[2]="Nine separate frames. Row 1: LUNCH BREAK SIGN: frame 1 pulling out a tall wooden standing signboard (blank, no text), frame 2 standing behind the signboard with a faint golden barrier glow, frame 3 the signboard knocked over flat on the floor and the clerk startled. Row 2: frame 1 hit reaction eyes shut; frame 2 staggering with staples spilling; frame 3 stapler jaw stuck open. Row 3: half beaten: frame 1 slumped and pleading with one hand raised; frame 2 clacking wildly in panic; frame 3 kneeling with papers scattered."
NAME[3]="스테이플-쓰러짐"
PROMPT[3]="Nine separate frames. Row 1: defeat: frame 1 sinking forward, frame 2 collapsed face down over a tall wooden desk, frame 3 a stream of steel staples pouring out of the stapler mouth onto the desk. Row 2: frame 1 lying on the desk weakly raising one finger, frame 2 the same with eyes half closed, frame 3 pointing toward the RIGHT. Row 3: frame 1 sitting on the floor with his back against the desk, tired; frame 2 the same holding a crumpled promotion application form; frame 3 the same, eyes closed, resting."
;;
gukjang)
DESC="the Director, the final clerk of the bureau: an old Korean office worker in his late sixties, thin, exactly the same height and body proportions as the attached hero, neat grey hair combed back, tired calm eyes, a yellowed white dress shirt with rolled sleeves, a dark necktie with a firm tight knot, dark grey trousers, worn black office shoes, a faded employee ID card on a lanyard around his neck, a small wooden rubber stamp in his right hand"
NAME[1]="국장-서기·찍기·반려·몸짓"
PROMPT[1]="Row 1: standing idle facing DOWN, calm breathing loop, holding the small stamp at his side (four frames, tiny shoulder and tie movement). Row 2: routine stamping facing DOWN: frame 1 picking up one paper with the left hand, frame 2 raising the small stamp, frame 3 pressing it down on the paper with a small red mark, frame 4 putting the paper aside, never looking at it. Row 3: REJECTION: frame 1 warning pose raising the stamp which has grown HUGE (as big as his torso) with a faint red glow, frame 2 the huge stamp high above his head, frame 3 slamming it down toward the ground in front of him with a big red round stamp mark and a red shockwave ring, frame 4 lowering it calmly. Row 4 (four separate poses facing DOWN): adjusting his tie knot with both hands; tilting his head slightly to the side to dodge something; raising one open palm forward calmly as if calling something back to him; writing slowly and carefully with a pen on a gold-bordered certificate held in his other hand."
NAME[2]="국장-앉기·일어서기·옆·뒤"
PROMPT[2]="Row 1: sitting on an invisible office chair facing DOWN (the chair is not drawn), stamping papers on an invisible desk: frame 1 picking up a paper, frame 2 stamp raised, frame 3 stamp pressed down, frame 4 placing it aside. Row 2: standing up slowly from the sitting pose facing DOWN: frame 1 still sitting, frame 2 hands on knees, frame 3 rising, frame 4 standing straight and fixing his tie. Row 3 (four separate standing poses): facing DOWN-RIGHT; facing RIGHT (strict side profile); facing UP-RIGHT; facing UP (back view). Row 4 (four separate poses facing DOWN): a faint silent smile; reaching into an old brown briefcase; holding out a yellow envelope; eyes closed, tired."
;;
small_silver)
GRID="6 columns by 6 rows"
SMALL2="This is a SMALL low-resolution monster sprite: draw it with big chunky pixels and very few details, as if each sprite were only about 14 pixels tall. Match the attached reference sheet (a small monster of the same game) exactly in pixel size, palette style, outline weight and layout; only the creature is different. Each row is one 6-frame animation read left to right unless stated otherwise."
DESC="a Paper Silverfish: a small harmless grey-silver segmented insect with a tapered body, many tiny legs, two long feelers at the front and three thin tails at the back, shiny silvery scales, small dull eyes, side profile facing RIGHT. $SMALL2"
NAME[1]="좀벌레-작게"
PROMPT[1]="All rows side profile facing RIGHT. Row 1: idle loop, feelers twitching, nibbling the corner of a small paper sheet. Row 2: fast wiggling crawl loop. Row 3: startled: frames 1-2 freezing with feelers up, frames 3-6 scurrying away quickly with a little dust trail. Row 4: nibbling: frames 1-6 chewing a ragged hole into a small yellowed paper sheet, paper crumbs flying. Row 5: frames 1-2 hit reaction flipping onto its back; frames 3-6 defeat: legs wiggling, fading into a small puff of paper dust, a nibbled paper scrap left on the floor. Row 6: six separate items: a nibbled paper scrap with holes; an empty cell; an empty cell; an empty cell; an empty cell; an empty cell."
;;
*) echo "모르는 인물: $WHO"; exit 1;;
esac

BASE="Generate one image with the image generation tool. A pixel art sprite sheet for a top-down 2D action RPG. Character: $DESC. Match the attached reference image(s) exactly in pixel art style, palette, outline weight and character design; if a hero sprite sheet is attached it is only a style and scale guide, do not draw that hero. Layout: strict ${GRID:-4 columns by 4 rows} grid of equal square cells on a flat solid magenta (#FF00FF) background, one full-body character centered in each cell, same scale in every cell, no borders, no shadows, no text. Crisp pixel art, clean dark outlines, no anti-aliasing. The whole body must move in every animation, never stiff: for people shoulders rotate, torso leans, arms move widely, loose clothing swings; for creatures use strong squash and stretch. Direction vocabulary: DOWN = facing the camera (front view). DOWN-RIGHT = three-quarter front view turned 45 degrees to the right. RIGHT = strict side profile, one eye visible. UP-RIGHT = three-quarter back view turned to the right (mostly the back, only a sliver of cheek, no eyes). UP = back view facing away. Each row is one 4-frame animation read left to right unless stated otherwise."

for n in "$@"; do
  (
    codex exec --skip-git-repo-check "${IMG[@]}" "$BASE ${PROMPT[$n]}" > "$LOG/$n.log" 2>&1
    sid=$(grep -i "session id" "$LOG/$n.log" | head -1 | awk '{print $3}')
    f=$(ls "$HOME/.codex/generated_images/$sid"/*.png 2>/dev/null | head -1)
    if [ -n "$f" ]; then cp "$f" "art/$WHO/원본/판$n-${NAME[$n]}.png"; echo "$WHO 판$n 됨"; else echo "$WHO 판$n 실패"; tail -3 "$LOG/$n.log"; fi
  ) &
done
wait
