"""그린 그림 가운데 게임에 쓰는 것만 game/art로 복사하고, 동작 표를 game/data/hero_anim.json으로 내보낸다.

쓰는 법: py tools/sync_assets.py
원본·확대·조각 같은 작업용 그림은 프로젝트에 넣지 않는다.
"""
import glob
import json
import os
import shutil
import sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import hero_preview as hp  # noqa: E402

COPY = [
    ("art/hero/hero_*.png", "hero"),
    ("art/hero/vest/hero_*.png", "hero/vest"),          # 장비 차림(가죽 조끼, 철검, 둘 다)
    ("art/hero/sword2/hero_*.png", "hero/sword2"),
    ("art/hero/vest_sword2/hero_*.png", "hero/vest_sword2"),
    ("art/hero/sword3/hero_*.png", "hero/sword3"),
    ("art/hero/vest_sword3/hero_*.png", "hero/vest_sword3"),
    ("art/hero/desert/hero_*.png", "hero/desert"),
    ("art/hero/desert_sword2/hero_*.png", "hero/desert_sword2"),
    ("art/hero/desert_sword3/hero_*.png", "hero/desert_sword3"),
    ("art/chulsu/chulsu_*.png", "chulsu"),
    ("art/bonggu/bonggu_*.png", "bonggu"),
    ("art/villagers/villagers_*.png", "npc"),
    ("art/dongdong/dongdong_*.png", "npc"),
    ("art/slime/slime_*.png", "monster"),
    ("art/rat/rat_*.png", "monster"),
    ("art/bee/bee_*.png", "monster"),
    ("art/kingslime/kingslime_*.png", "monster"),
    ("art/portrait/portrait_*.png", "portrait"),
    ("art/minari/minari_*.png", "minari"),        # 2장
    ("art/lulu/lulu_*.png", "lulu"),
    ("art/nana/nana_*.png", "nana"),            # 3장
    ("art/cactus/cactus_*.png", "monster"),
    ("art/scorp/scorp_*.png", "monster"),
    ("art/catboss/catboss_*.png", "monster"),
    ("art/turtle/turtle_*.png", "monster"),
    ("art/poison/poison_*.png", "monster"),
    ("art/roar/roar_*.png", "monster"),
    ("art/treant/treant_*.png", "monster"),
    ("art/shroomking/shroomking_*.png", "monster"),
    ("art/dolsoe/dolsoe_*.png", "dolsoe"),          # 4장
    ("art/snow/snow_*.png", "monster"),
    ("art/penguin/penguin_*.png", "monster"),
    ("art/icebat/icebat_*.png", "monster"),
    ("art/golem/golem_*.png", "monster"),
    ("art/yeti/yeti_*.png", "monster"),
    ("art/hero/dawn/hero_*.png", "hero/dawn"),
    ("art/hero/dawn_sword3/hero_*.png", "hero/dawn_sword3"),
    ("art/hero/dawn_sword4/hero_*.png", "hero/dawn_sword4"),
    ("art/hero/dawn_dawnsword/hero_*.png", "hero/dawn_dawnsword"),
    ("art/kkubeok/kkubeok_*.png", "kkubeok"),        # 5장
    ("art/lakeslime/lakeslime_*.png", "monster"),
    ("art/crab/crab_*.png", "monster"),
    ("art/wisp/wisp_*.png", "monster"),
    ("art/octo/octo_*.png", "monster"),
    ("art/fogking/fogking_*.png", "monster"),
    ("art/paper/paper_*.png", "monster"),            # 6장
    ("art/boar/boar_*.png", "monster"),
    ("art/injoo/injoo_*.png", "injoo"),
    ("art/ticket/ticket_*.png", "monster"),          # 7장
    ("art/mimic/mimic_*.png", "monster"),
    ("art/staple/staple_*.png", "staple"),
    ("art/silver/silver_*.png", "monster"),          # 8장
    ("art/gukjang/gukjang_*.png", "gukjang"),
    ("art/gyeoksik/gyeoksik_*.png", "gyeoksik"),     # 10장
]
MAPS = {"마을": "town", "서쪽들판": "west", "북쪽들판": "north", "동쪽들판": "east",
        "모렐마을": "morel", "동쪽숲": "forest", "남쪽골짜기": "valley", "버섯둥지": "shroomnest",
        "오아시스마을": "oasis", "모래언덕": "dunes", "전갈골짜기": "canyon", "모래유적": "ruin", "거북둥지": "turtlenest",
        "테르멘마을": "termen", "눈사람벌판": "snowfield", "펭귄빙판": "penguinice", "박쥐얼음언덕": "bathill", "설인둥지": "yetinest", "얼음동굴": "icecave",
        "네벨나루터": "nebel", "안개호숫길": "fogroad", "꽃게모래톱": "sandbar", "도깨비불늪": "wispmarsh", "가라앉은신전": "temple", "뭉게둥지": "fognest",
        "대기소기슭": "waitshore", "기다림마을": "waitvil", "알싸풀밭": "garlic", "동쪽가도": "highway", "검문소": "checkpoint",
        "왕도": "capital", "민원동": "hall", "문서고": "archive", "국장실": "office8",
        "왕궁뜰": "palace", "초상화복도": "palhall", "루루의방": "luluroom"}
NAMES = {"걷기": "walk", "베기1타": "slash1", "베기2타": "slash2", "베기3타": "slash3", "찌르기": "thrust", "구르기": "roll",
         "회전베기": "spin", "대지가르기": "slam", "숨쉬기": "breath", "쓰기": "write", "서기": "idle", "기타": "misc", "몸짓": "gesture",
         "맨손걷기": "walk_unarmed", "맨손서기": "idle_unarmed", "맨손기타": "misc_unarmed", "맨손몸짓": "gesture_unarmed"}


def main():
    os.chdir(ROOT)
    n = 0
    for pat, sub in COPY:
        os.makedirs(f"game/art/{sub}", exist_ok=True)
        for f in glob.glob(pat):
            shutil.copy2(f, f"game/art/{sub}/{os.path.basename(f)}")
            n += 1
    os.makedirs("game/art/bg", exist_ok=True)
    for kor, eng in MAPS.items():
        src = f"art/bg/{kor}/town.png"
        if os.path.exists(src):
            shutil.copy2(src, f"game/art/bg/{eng}.png")
            n += 1
        fixed = f"art/bg/{kor}/town_fixed.png"    # 이야기가 지나 모습이 바뀐 구역(고친 다리)
        if os.path.exists(fixed):
            shutil.copy2(fixed, f"game/art/bg/{eng}_fixed.png")
            n += 1
        for kind in ("walk", "occ"):      # 걸을 수 있는 곳 지도와 가림 지도
            src = f"art/bg/{kor}/{kind}.png"
            if os.path.exists(src):
                shutil.copy2(src, f"game/art/bg/{eng}_{kind}.png")
                n += 1
    for one in ("office", "subway", "ice_mural", "onsen_night", "royal_towers", "boat_sunset", "bonfire_night", "ledger_hall", "capital_near",
                "exam_room", "guards_kneel", "elevator_down", "contract_scroll",
                "director_room", "retire_envelope", "meadow_alone", "gold_paper",
                "inn_lying", "inn_meal", "well_dusk", "tie_mirror", "yetinest_wall9",
                "lulu_room10", "royals10", "sign10", "books10", "tower10", "torches10",
                "line11", "counters11", "mungge11", "giant11", "drawer11", "dawn11",
                "approve12", "callboard12", "farewell12", "home12", "office_front12", "chicken12",
                "board12", "rainbow12", "opendoor12", "friday12", "sign12", "title"):               # 한 장짜리 배경(첫 장면)
        if os.path.exists(f"art/bg/{one}.png"):
            shutil.copy2(f"art/bg/{one}.png", f"game/art/bg/{one}.png")
            n += 1
    anim = {"frame": hp.F, "foot": [48, 90],
            "dirs": {NAMES[k]: {d: list(v) for d, v in dirs.items()} for k, dirs in hp.ROWS.items()},
            "single": {NAMES[k]: list(v) for k, v in hp.SINGLE.items()}}
    os.makedirs("game/data", exist_ok=True)
    with open("game/data/hero_anim.json", "w", encoding="utf-8") as f:
        json.dump(anim, f, ensure_ascii=False, indent=1)
    print(f"그림 {n}장 복사, 동작 표 내보냄")


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    main()
