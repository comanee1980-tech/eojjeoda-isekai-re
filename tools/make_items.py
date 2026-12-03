"""가방 아이콘: art/item/원본/items.png(4×3, 자홍 바탕, 마지막 칸은 phone.png로 바꿈) -> game/art/item/items.png (칸마다 32×32)."""
import os
import numpy as np
from PIL import Image

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
S = 32


def main():
    os.chdir(ROOT)
    a = np.asarray(Image.open("art/item/원본/items.png").convert("RGB")).astype(int)
    h, w, _ = a.shape
    mag = (a[..., 0] > 200) & (a[..., 1] < 90) & (a[..., 2] > 200)
    rgba = np.dstack([a, np.where(mag, 0, 255)]).astype(np.uint8)
    out = Image.new("RGBA", (S * 4, S * 3), (0, 0, 0, 0))
    for r in range(3):
        for c in range(4):
            x0, x1 = c * w // 4, (c + 1) * w // 4
            y0, y1 = r * h // 3, (r + 1) * h // 3
            cell = rgba[y0:y1, x0:x1]
            if (r, c) == (2, 3) and os.path.exists("art/item/원본/phone.png"):   # 사원증 자리 -> 휴대폰
                p = np.asarray(Image.open("art/item/원본/phone.png").convert("RGB")).astype(int)
                pm = (p[..., 0] > 200) & (p[..., 1] < 90) & (p[..., 2] > 200)
                cell = np.dstack([p, np.where(pm, 0, 255)]).astype(np.uint8)
            ys, xs = np.nonzero(cell[..., 3])
            cell = cell[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
            im = Image.fromarray(cell, "RGBA")
            k = (S - 2) / max(im.size)
            im = im.resize((max(1, round(im.size[0] * k)), max(1, round(im.size[1] * k))), Image.BOX)
            px = np.asarray(im).copy()
            px[..., 3] = np.where(px[..., 3] > 110, 255, 0)
            im = Image.fromarray(px, "RGBA")
            out.paste(im, (c * S + (S - im.size[0]) // 2, r * S + (S - im.size[1]) // 2))
    os.makedirs("game/art/item", exist_ok=True)
    out.save("game/art/item/items.png")
    out.resize((S * 16, S * 12), Image.NEAREST).save("_shots/_items_check.png")
    print("ok")


if __name__ == "__main__":
    main()


def gear():
    """상점 장비 아이콘: art/item/원본/gear.png(1×3) -> game/art/item/gear.png (철검, 가죽 조끼, 정장)"""
    a = np.asarray(Image.open("art/item/원본/gear.png").convert("RGB")).astype(int)
    h, w, _ = a.shape
    mag = (a[..., 0] > 200) & (a[..., 1] < 90) & (a[..., 2] > 200)
    rgba = np.dstack([a, np.where(mag, 0, 255)]).astype(np.uint8)
    cells = [rgba[:, c * w // 3:(c + 1) * w // 3] for c in range(3)]
    if os.path.exists("art/item/원본/gear3.png"):     # 2장: 실바렌 숲검
        g = np.asarray(Image.open("art/item/원본/gear3.png").convert("RGB")).astype(int)
        gm = (g[..., 0] > 200) & (g[..., 1] < 90) & (g[..., 2] > 200)
        cells.append(np.dstack([g, np.where(gm, 0, 255)]).astype(np.uint8))
    if os.path.exists("art/item/원본/gear4.png"):     # 3장: 사막 여행자 겉옷
        g = np.asarray(Image.open("art/item/원본/gear4.png").convert("RGB")).astype(int)
        gm = (g[..., 0] > 200) & (g[..., 1] < 90) & (g[..., 2] > 200)
        cells.append(np.dstack([g, np.where(gm, 0, 255)]).astype(np.uint8))
    for extra in ("gear5", "gear6", "gear7"):                  # 4장: 설원 서리검, 새벽빛 갑옷
        if os.path.exists(f"art/item/원본/{extra}.png"):
            g = np.asarray(Image.open(f"art/item/원본/{extra}.png").convert("RGB")).astype(int)
            gm = (g[..., 0] > 200) & (g[..., 1] < 90) & (g[..., 2] > 200)
            cells.append(np.dstack([g, np.where(gm, 0, 255)]).astype(np.uint8))
    out = Image.new("RGBA", (S * len(cells), S), (0, 0, 0, 0))
    for c, cell in enumerate(cells):
        ys, xs = np.nonzero(cell[..., 3])
        im = Image.fromarray(cell[ys.min():ys.max() + 1, xs.min():xs.max() + 1], "RGBA")
        k = (S - 2) / max(im.size)
        im = im.resize((max(1, round(im.size[0] * k)), max(1, round(im.size[1] * k))), Image.BOX)
        px = np.asarray(im).copy()
        px[..., 3] = np.where(px[..., 3] > 110, 255, 0)
        im = Image.fromarray(px, "RGBA")
        out.paste(im, (c * S + (S - im.size[0]) // 2, (S - im.size[1]) // 2))
    out.save("game/art/item/gear.png")
    print("gear ok")


if __name__ == "__main__" and os.path.exists(os.path.join(ROOT, "art/item/원본/gear.png")):
    gear()
