"""2장 떨굼 아이콘: 몬스터 판 마지막 줄(6×6, 64칸)에 같이 그린 물건을 잘라 32×32로 키운다.
결과: game/art/item/drops.png (약초 다발, 독 포자 주머니, 버럭버섯 갓 순)"""
import os
from PIL import Image

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
SRC = [("art/treant/treant_01.png", 0), ("art/poison/poison_01.png", 0), ("art/roar/roar_01.png", 0)]
SRC4 = [("art/snow/snow_01.png", 0), ("art/penguin/penguin_01.png", 0), ("art/icebat/icebat_01.png", 0),
        ("art/crab/crab_01.png", 0), ("art/wisp/wisp_01.png", 0)]     # 5장: 꽃게 진주, 도깨비 불씨
S, F = 32, 64


def main():
    os.chdir(ROOT)
    extra = []
    if os.path.exists("art/item/원본/find2.png"):      # 찾는 물건: 목걸이, 일기장, 밀짚모자
        import numpy as np
        a = np.asarray(Image.open("art/item/원본/find2.png").convert("RGB")).astype(int)
        mag = (a[..., 0] > 200) & (a[..., 1] < 90) & (a[..., 2] > 200)
        rgba = Image.fromarray(np.dstack([a, np.where(mag, 0, 255)]).astype(np.uint8), "RGBA")
        w = rgba.width
        for c in range(3):
            extra.append(rgba.crop((c * w // 3, 0, (c + 1) * w // 3, rgba.height)))
    # 4장 떨굼(당근 코, 펭귄 깃털, 얼음 결정): 몬스터 판 마지막 줄 첫 칸. 앞 번호가 바뀌지 않게 맨 뒤에 붙인다
    for p, col in SRC4:
        if os.path.exists(p):
            c = Image.open(p).convert("RGBA").crop((col * F, 5 * F, (col + 1) * F, 6 * F))
            extra.append(c)
    # 6장 물건(4×2 자홍 바탕): 마늘, 엄니, 빈 양식, 번호표, 도시락, 솥뚜껑, 택배 상자, 볼펜. 11번부터
    # 7장 물건(4×2): 사유서, 수입 인지, 접수증, 서류철, 응원 깃발, 승강기 열쇠, 번호표 날개, 서랍 열쇠. 19번부터
    for sheet in ("art/item/원본/items6.png", "art/item/원본/items7.png", "art/item/원본/items8.png", "art/item/원본/items9.png", "art/item/원본/items10.png"):     # 10: 9장 물건(4×2) 39번부터     # 9: 선인장 꽃·나침반·황금 낚싯대·전갈 독침(4×1). 35번부터
        if not os.path.exists(sheet):
            break
        import numpy as np
        a = np.asarray(Image.open(sheet).convert("RGB")).astype(int)
        mag = (a[..., 0] > 180) & (a[..., 1] < 110) & (a[..., 2] > 180)
        rgba = Image.fromarray(np.dstack([a, np.where(mag, 0, 255)]).astype(np.uint8), "RGBA")
        w, h = rgba.size
        rows = max(1, round(h / (w / 4)))
        for r in range(rows):
            for c in range(4):
                extra.append(rgba.crop((c * w // 4, r * h // rows, (c + 1) * w // 4, (r + 1) * h // rows)))
    out = Image.new("RGBA", (S * (len(SRC) + len(extra)), S), (0, 0, 0, 0))
    for i, (p, col) in enumerate(SRC):
        cell = Image.open(p).convert("RGBA").crop((col * F, 5 * F, (col + 1) * F, 6 * F))
        cell = cell.crop(cell.getbbox())
        k = (S - 4) / max(cell.size)
        cell = cell.resize((max(1, round(cell.size[0] * k)), max(1, round(cell.size[1] * k))), Image.NEAREST)
        out.paste(cell, (i * S + (S - cell.size[0]) // 2, (S - cell.size[1]) // 2), cell)
    for j, cell in enumerate(extra):
        cell = cell.crop(cell.getbbox())
        k = (S - 2) / max(cell.size)
        cell = cell.resize((max(1, round(cell.size[0] * k)), max(1, round(cell.size[1] * k))), Image.BOX)
        px = cell.load()
        for y in range(cell.height):
            for x in range(cell.width):
                r, g, b, al = px[x, y]
                px[x, y] = (r, g, b, 255 if al > 110 else 0)
        i = len(SRC) + j
        out.paste(cell, (i * S + (S - cell.size[0]) // 2, (S - cell.size[1]) // 2), cell)
    # 칙칙하게 줄어든 칸은 제 색으로 물들인다(6 당근 코: 주황, 10 도깨비 불씨: 불빛)
    from PIL import ImageOps
    for idx, dark, light in [(6, (120, 50, 10), (255, 170, 60)), (10, (150, 40, 0), (255, 220, 90))]:
        if idx * S < out.width:
            c = out.crop((idx * S, 0, (idx + 1) * S, S))
            g = ImageOps.colorize(c.convert("L"), dark, light).convert("RGBA")
            g.putalpha(c.getchannel("A"))
            out.paste(g, (idx * S, 0))
    out.save("game/art/item/drops.png")
    out.resize((out.width * 6, S * 6), Image.NEAREST).save("_shots/_drop_icons.png")
    print("ok")


if __name__ == "__main__":
    main()
