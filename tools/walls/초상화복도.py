# 초상화 복도(밤) 막힌 곳 표. 좌표는 art/bg/초상화복도/town.png(1920×1080) 기준.
# 왼쪽 가운데 → 왕궁 뜰, 오른쪽 위 흰 두 짝 문 → 루루의 방. 위 줄 초상화·탁자·갑옷, 아래 줄 창문은 벽.
from PIL import Image as _Image, ImageDraw as _Draw

def _줄(poly):
    m = _Image.new("L", (1920, 1080), 0)
    _Draw.Draw(m).polygon(poly, fill=255)
    px = m.load()
    out = []
    for y in range(0, 1080, 4):
        x = 0
        while x < 1920:
            if px[x + 2, y + 2] == 0:
                x0 = x
                while x < 1920 and px[x + 2, y + 2] == 0:
                    x += 4
                out.append((x0, y, x - 1, y + 3))
            else:
                x += 4
    # 위아래로 같은 줄은 합친다
    합 = []
    열린 = {}
    for x0, y0, x1, y1 in out:
        k = (x0, x1)
        if k in 열린 and 합[열린[k]][3] == y0 - 1:
            a = 합[열린[k]]
            합[열린[k]] = (a[0], a[1], a[2], y1)
        else:
            열린[k] = len(합)
            합.append((x0, y0, x1, y1))
    return 합


바닥 = [(0, 500), (1625, 500), (1625, 300), (1700, 300), (1700, 280), (1790, 280), (1790, 300), (1845, 300),
        (1845, 715), (0, 715)]

R = _줄(바닥)
L = []
OCC = []
