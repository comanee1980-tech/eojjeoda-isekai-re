"""줄인 주인공 판(art/hero/hero_NN.png)으로 움직이는 미리보기를 만든다.

쓰는 법: py tools/hero_preview.py     (어쩌다이세계Re 폴더에서)
어느 동작이 어느 판 몇째 줄인지는 아래 ROWS에 적는다. 줄을 다시 뽑으면 여기만 고친다.
"""
import os
from PIL import Image, ImageOps

F = 96
BG = (122, 170, 84, 255)
D = "art/hero"

# 동작: 방향 -> (판 번호, 줄)   방향: D 아래, DR 오른쪽 아래, R 오른쪽, UR 오른쪽 위, U 위
ROWS = {
    "걷기":   {"D": (1, 0), "DR": (2, 0), "R": (1, 1), "UR": (2, 1), "U": (1, 2)},
    "베기1타": {"D": (5, 0), "DR": (5, 1), "R": (5, 2), "UR": (5, 3), "U": (6, 0)},
    "베기2타": {"D": (11, 0), "DR": (6, 2), "R": (11, 1), "UR": (7, 0), "U": (7, 1)},
    "베기3타": {"D": (7, 2), "DR": (7, 3), "R": (11, 2), "UR": (8, 1), "U": (8, 2)},
    "찌르기":  {"D": (9, 0), "DR": (9, 1), "R": (9, 2), "UR": (9, 3), "U": (10, 0)},
    "구르기":  {"D": (3, 3), "DR": (4, 0), "R": (3, 2), "UR": (4, 1), "U": (4, 2)},
    "맨손걷기": {"D": (12, 0), "DR": (12, 1), "R": (12, 2), "UR": (12, 3), "U": (13, 0)},
}
SINGLE = {"회전베기": (4, 3), "대지가르기": (8, 3), "숨쉬기": (10, 1), "쓰기": (10, 3),
          "서기": (3, 0), "기타": (3, 1), "몸짓": (10, 2),
          "맨손서기": (13, 1), "맨손기타": (13, 2), "맨손몸짓": (13, 3)}
DUR = {"걷기": 150, "베기1타": [110, 80, 130, 240], "베기2타": [110, 80, 130, 240],
       "베기3타": [160, 80, 160, 300], "찌르기": [140, 70, 160, 240], "구르기": 100, "맨손걷기": 150}

_cache = {}


def row(n, r):
    if n not in _cache:
        _cache[n] = Image.open(f"{D}/hero_{n:02d}.png")
    return [_cache[n].crop((c * F, r * F, (c + 1) * F, (r + 1) * F)) for c in range(4)]


def flip(fs):
    return [ImageOps.mirror(f) for f in fs]


def gif(name, grid, dur, scale=3):
    h, w = len(grid), len(grid[0])
    n = max(len(x) for r in grid for x in r)
    frames = []
    for i in range(n):
        cv = Image.new("RGBA", (F * w, F * h), BG)
        for y in range(h):
            for x in range(w):
                fs = grid[y][x]
                if fs:
                    cv.alpha_composite(fs[i % len(fs)], (x * F, y * F))
        frames.append(cv.resize((F * w * scale, F * h * scale), Image.NEAREST).convert("P", palette=Image.ADAPTIVE))
    frames[0].save(f"{D}/미리보기-{name}.gif", save_all=True, append_images=frames[1:], duration=dur, loop=0)
    return frames


def main():
    idle = row(*SINGLE["서기"])
    for k, (name, dirs) in enumerate(ROWS.items(), 1):
        r = {d: row(*dirs[d]) for d in dirs}
        center = row(*SINGLE["숨쉬기"]) if name == "걷기" else [idle[0]]
        grid = [[flip(r["UR"]), r["U"], r["UR"]], [flip(r["R"]), center, r["R"]], [flip(r["DR"]), r["D"], r["DR"]]]
        gif(f"{k}-{name}", grid, DUR[name])
    misc = row(*SINGLE["기타"])
    gif("7-회전베기·대지가르기·기타",
        [[row(*SINGLE["회전베기"]), row(*SINGLE["대지가르기"]), row(*SINGLE["쓰기"]), [misc[1]]],
         [[f] for f in row(*SINGLE["몸짓"])]], [150, 110, 170, 280])


if __name__ == "__main__":
    os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
    main()
