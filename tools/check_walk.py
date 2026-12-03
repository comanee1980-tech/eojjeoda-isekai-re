"""걸을 수 있는 곳 지도(walk.png)에서, 정한 자리들이 서로 걸어서 이어지는지 확인한다.

쓰는 법: py tools/check_walk.py
구역마다 "처음 자리"에서 걸어서 닿는 넓이와, 꼭 닿아야 하는 자리(문, 사람 앞)에 닿는지를 보여 준다.
"""
import os
import sys
from collections import deque
from PIL import Image

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
CELL = 4
# 구역: (처음 자리, {이름: 닿아야 하는 자리})
CHECK = {
    "마을": ((860, 640), {"서문": (40, 524), "북문": (958, 44), "동문": (1880, 524), "촌장 앞": (921, 440),
                        "여관 앞": (560, 500), "상인 앞": (990, 890), "할머니 앞": (430, 748), "할머니 마당 샛문 안": (510, 766), "목수 앞": (1440, 470), "목수 집 뒤": (1345, 320), "촌장 집 옆 길": (1290, 420)}),
    "서쪽들판": ((1840, 505), {"마을로": (1900, 505), "떨어진 자리": (560, 540), "큰 나무 언덕": (330, 330), "연못가": (560, 900)}),
    "북쪽들판": ((963, 1000), {"마을로": (963, 1060), "과녁": (300, 830), "둥지 안": (1000, 200), "사냥꾼 움막 앞": (1500, 880)}),
    "동쪽들판": ((70, 543), {"마을로": (20, 543), "슬라임 풀밭": (900, 400), "목수 작업대 앞": (1060, 620), "다리 앞": (1290, 543)}),
}


def main():
    os.chdir(ROOT)
    ok = True
    for area, (start, goals) in CHECK.items():
        m = Image.open(f"art/bg/{area}/walk.png").convert("L")
        w, h = m.size
        px = m.load()
        free = lambda x, y: 0 <= x < w and 0 <= y < h and px[x, y] > 128
        # 주인공은 발 둘레 좌우 2칸이 비어야 설 수 있다
        stand = lambda x, y: free(x, y) and free(x - 2, y) and free(x + 2, y) and free(x, y - 1)
        sx, sy = start[0] // CELL, start[1] // CELL
        seen = {(sx, sy)} if stand(sx, sy) else set()
        q = deque(seen)
        while q:
            x, y = q.popleft()
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                n = (x + dx, y + dy)
                if n not in seen and stand(*n):
                    seen.add(n)
                    q.append(n)
        print(f"{area}: 처음 자리 {start} {'설 수 있음' if seen else '막힘!'}, 걸어서 닿는 넓이 {len(seen) * 100 // (w * h)}%")
        for name, (gx, gy) in goals.items():
            c = (gx // CELL, gy // CELL)
            near = any((c[0] + dx, c[1] + dy) in seen for dx in range(-6, 7) for dy in range(-6, 7))
            if not near:
                ok = False
            print(f"   {name} {(gx, gy)}: {'닿음' if near else '못 닿음!'}")
    sys.exit(0 if ok else 1)


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    main()
