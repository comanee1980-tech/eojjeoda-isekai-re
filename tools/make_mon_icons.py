"""퇴치 의뢰에 붙이는 몬스터 아이콘: 몬스터 판의 서 있는 첫 칸을 잘라 32×32로.
결과: game/art/item/monsters.png (슬라임, 들쥐, 꿀벌 순)"""
import os
import numpy as np
from PIL import Image

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
MON = [("slime", 0), ("rat", 2), ("bee", 0), ("poison", 0), ("roar", 0), ("treant", 0),     # (이름, 서 있는 줄)
       ("cactus", 0), ("scorp", 0), ("snow", 0), ("penguin", 0), ("icebat", 0),             # 3·4장
       ("lakeslime", 0), ("crab", 0), ("wisp", 0), ("boar", 0), ("paper", 0),               # 5·6장
       ("ticket", 0), ("mimic", 1), ("silver", 0)]                                          # 7·8장
S, F = 32, 64


def main():
    os.chdir(ROOT)
    out = Image.new("RGBA", (S * len(MON), S), (0, 0, 0, 0))
    for i, (m, row) in enumerate(MON):
        sheet = Image.open(f"game/art/monster/{m}_01.png").convert("RGBA")
        cell = sheet.crop((0, row * F, F, row * F + F))
        box = cell.getbbox()
        cell = cell.crop(box)
        k = (S - 2) / max(cell.size)          # 작은 몬스터(들쥐·꿀벌)는 칸에 맞게 키운다
        cell = cell.resize((round(cell.size[0] * k), round(cell.size[1] * k)), Image.NEAREST)
        out.paste(cell, (i * S + (S - cell.size[0]) // 2, (S - cell.size[1]) // 2), cell)
    out.save("game/art/item/monsters.png")
    out.resize((S * len(MON) * 6, S * 6), Image.NEAREST).save("_shots/_mon_icons.png")
    print("ok")


if __name__ == "__main__":
    main()
