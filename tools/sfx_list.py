"""일레븐랩스로 새로 만드는 효과음 목록. (이름, 길이 초, 영어 설명)
뽑기: py tools/gen_sfx.py [이름...]   → art/sound/원본/<이름>_<1~3>.mp3
"""
STYLE = "Clean isolated game sound effect, no music, no voice, no background noise."
SFX = [
    # ── 이야기·서류 ──
    ("stamp_reject", 1.0, "A heavy wooden rubber stamp slammed hard onto paper on a wooden desk, deep ominous thud, official rejection"),
    ("stamp_approve", 1.0, "A rubber stamp pressed firmly onto paper on a desk, satisfying bright thump with a tiny pleasant chime, approval"),
    ("pen_write", 1.5, "A ballpoint pen quickly scribbling handwriting on paper, close-up"),
    ("paper_flip", 0.6, "Single sheet of paper being flipped over quickly"),
    ("paper_throw", 1.0, "A sheaf of papers flung through the air, fast fluttering whoosh"),
    ("paper_collapse", 1.5, "A tall pile of paper documents and folders toppling over and sliding onto the floor"),
    ("band_release", 1.5, "Magical glowing ribbons snapping loose and fluttering down, soft sparkling release"),
    ("callboard_flip", 0.8, "Old mechanical number board flipping to the next number with a wooden clack"),
    ("ticket_pull", 0.6, "Pulling a paper queue ticket from a ticket dispenser, short tear and click"),
    ("staple", 0.5, "A heavy office stapler punching through paper, sharp metallic chunk"),
    # ── 휴대폰 ──
    ("phone_noti", 1.0, "Smartphone group chat message notification, short cheerful double ping"),
    ("phone_send", 0.6, "Smartphone message sent swoosh, short and soft"),
    ("phone_lowbat", 1.0, "Smartphone low battery warning, short two descending beeps"),
    ("phone_on", 0.5, "Smartphone screen waking up, tiny soft click"),
    # ── 장소·분위기 ──
    ("elevator_ding", 1.5, "Old office elevator arrival bell ding, single clear chime"),
    ("elevator_down", 3.0, "Old elevator car descending, mechanical hum and cable rattle"),
    ("subway_depart", 4.0, "Late night subway train doors closing and the train departing from the platform"),
    ("steel_door", 1.5, "Heavy steel emergency exit door handle pushed and the door swinging open with a metallic creak"),
    ("campfire", 4.0, "Small campfire crackling softly, gentle wood pops, loopable"),
    ("onsen_splash", 1.0, "Stepping into a hot spring pool, gentle water splash"),
    # ── 몬스터 ──
    ("slime", 0.6, "Cute small slime monster squelch, wet jelly splat"),
    ("bee", 1.0, "A big cartoon bee buzzing past"),
    ("rat", 0.6, "Small field rat squeak, cartoonish"),
    ("cactus_pop", 0.7, "A cactus monster bursting up out of sand, sandy pop"),
    ("penguin_slide", 1.0, "A penguin belly sliding fast across ice, scrape and whoosh"),
    ("bat_flap", 0.8, "Small ice bat flapping leathery wings"),
    ("snowball_hit", 0.5, "A snowball hitting someone, soft powdery thump"),
    ("paper_golem", 1.2, "Papers rustling and crumpling together into a creature, paper monster forming"),
    ("ticket_flutter", 1.0, "Paper butterflies fluttering lightly, papery wing flaps"),
    ("mimic_rattle", 1.0, "A metal filing cabinet monster rattling its drawers aggressively"),
    # ── 보스 ──
    ("boss_appear", 2.5, "Dramatic fantasy boss appearance, deep boom with rising low rumble"),
    ("kingslime_spit", 0.8, "Giant slime spitting a glob of goo, big wet splat"),
    ("turtle_dig", 1.5, "A giant turtle burrowing into sand, heavy sand shifting rumble"),
    ("yeti_roar", 2.0, "Huge yeti roaring, powerful beast roar echoing in snowy mountains"),
    ("fog_spread", 2.5, "Thick magical fog spreading, eerie airy whoosh"),
    ("rejected_boom", 2.0, "Giant magical rubber stamp crashing down with a booming shockwave, the word rejected as a sound, epic"),
    # ── 우리 쪽 ──
    ("cheer", 1.0, "Bright magical cheer sparkle, pom-pom shake with a short twinkle, power-up"),
    ("thrust", 0.6, "Fast sword thrust dash, sharp piercing whoosh"),
    ("spin_slash", 0.8, "Big spinning sword slash, wide circular whoosh"),
]
