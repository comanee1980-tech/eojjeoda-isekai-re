"""흑백 지도 두 장으로 게임용 지도 두 장을 만든다.

재료 (tools/gen_walk_mask.sh가 뽑음, 검은색 = 물체):
  art/bg/<구역>/막힘-원본.png   물체의 겉모습 전체 (지붕, 잎사귀 포함)
  art/bg/<구역>/발밑-원본.png   물체가 땅에 닿는 발밑만 (나무는 밑동만). 없으면 겉모습 전체를 발밑으로 쓴다
결과:
  walk.png  걸을 수 있는 곳(흰색). 한 칸 4픽셀. 발밑 지도에서 만든다
  occ.png   가림 지도. 한 칸 2픽셀. 겉모습에는 들지만 발밑은 아닌 곳(잎사귀, 등불 머리, 지붕 윗단)마다
            "이 물체의 발밑은 세로 몇 픽셀인가"를 적는다(빨강×256+초록, 파랑=표시).
            게임에서 주인공의 발이 그보다 위(뒤)에 있으면 그 부분이 가려진다.
  _막힘확인.png  구역 그림에 발밑(붉은색)과 가림(푸른색)을 겹친 확인용 그림

쓰는 법: py tools/make_walk.py [구역...]
그림 도구가 문의 지붕까지 막아 버리므로, 문과 길목은 OPEN에 적어 손으로 뚫는다.
"""
import os
import sys
import numpy as np
from PIL import Image

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
W, H = 1920, 1080
CELL = 4      # walk.png 한 칸
OCELL = 2     # occ.png 한 칸
# 구역: [(왼쪽, 위, 오른쪽, 아래)] 1920×1080 기준. 이 네모 안은 걸을 수 있게 뚫는다.
OPEN = {
    "마을": [(915, 0, 1003, 125), (0, 492, 200, 560), (1720, 492, 1920, 560),   # 북문, 서문, 동문 (넉넉하게)
             (508, 742, 568, 792),                                              # 할머니네 마당 울타리의 샛문
             (1404, 664, 1456, 688)],                                           # 그네 가로대(공중에 걸린 것)
    "서쪽들판": [(1740, 455, 1920, 560),      # 마을 서문으로 가는 길
             (1640, 495, 1750, 560),          # 문 앞 길 한가운데(그림 도구가 잘못 칠함)
             (510, 460, 565, 505), (668, 552, 720, 596)],   # 떨어진 자리에 흩어진 종이 두 장
    "북쪽들판": [(905, 920, 1020, 1080),      # 마을 북문으로 가는 길
             (700, 170, 1200, 330)],          # 둥지 안(바닥의 젤리 자국과 부서진 팻말이 막히지 않게)     # 마을 북문으로 가는 길
    "동쪽들판": [(0, 500, 190, 590),          # 마을 동문에서 나온 길
             (0, 520, 1300, 572)],            # 동쪽 큰길 전체(그림 도구가 길 위를 칠해 놓은 곳)         # 마을 동문에서 나온 길
}
CLOSE = {    # 구역: 막는 네모 (그림 도구가 놓친 곳)
    "서쪽들판": [(1795, 190, 1850, 455), (1780, 600, 1870, 770)],   # 마을 서문 위아래 울타리
    "마을": [(834, 524, 918, 592),    # 우물 돌 둘레(지붕 아래 입구까지)
             (916, 772, 1060, 872)],  # 과일 가판대 판대와 차양 아랫단(안쪽으로 못 들어가게)
}
# 구역: 가림까지 지우는 네모. OPEN은 발밑만 뚫고 가림은 남긴다(문 지붕 아래를 지나면 지붕에 가려져야 하므로).
# 그림을 고쳐 물체가 아예 없어진 곳만 여기에 적는다.
CLEAR = {
    "마을": [(508, 742, 568, 792)],   # 할머니네 샛문 (울타리를 없앤 자리)
}
# 구역 그림을 손보는 곳: (가져올 네모, 붙일 자리). 지금은 쓰지 않는다(티가 나서 조각을 다시 그리는 쪽을 씀).
PAINT = {
}
THIN = ["북쪽들판", "동쪽들판", "서쪽들판"]   # 가는 선(길 가장자리 돌 테두리 따위)이 잘못 막힌 구역: 두 칸 이하 굵기의 막힘을 지운다


def shift(m, dx, dy):
    out = np.zeros_like(m)
    h, w = m.shape
    out[max(0, dy):h + min(0, dy), max(0, dx):w + min(0, dx)] = m[max(0, -dy):h + min(0, -dy), max(0, -dx):w + min(0, -dx)]
    return out


def drop_thin(m, n=2):
    """막힘에서 굵기 2n칸(=4n픽셀) 이하의 선을 지운다(n번 깎았다가 n번 다시 불린다)."""
    er = m.copy()
    for _ in range(n):
        e = er.copy()
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            e &= shift(er, dx, dy)
        er = e
    di = er.copy()
    for _ in range(n):
        d = di.copy()
        for dx in (-1, 0, 1):
            for dy in (-1, 0, 1):
                d |= shift(di, dx, dy)
        di = d
    return di & m


def free_floor_blobs(m, town):
    """바닥에 깔린 것(초록 젤리 자국, 흩어진 종이)으로 칠해진 막힘 덩어리는 푼다. 덩어리 절반 넘게 그 색이면."""
    from collections import deque
    t = town.astype(int)
    r, g, b = t[..., 0], t[..., 1], t[..., 2]
    jelly = (g > 170) & (g - r > 35) & (g - b > 80) & (r > 90)
    paper = (r > 200) & (g > 190) & (b > 160) & (abs(r - g) < 40)
    floor = jelly | paper
    h, w = m.shape
    seen = np.zeros_like(m)
    out = m.copy()
    for y, x in zip(*np.nonzero(m)):
        if seen[y, x]:
            continue
        q = deque([(y, x)])
        seen[y, x] = True
        pts = [(y, x)]
        while q:
            cy, cx = q.popleft()
            for ny, nx in ((cy + 1, cx), (cy - 1, cx), (cy, cx + 1), (cy, cx - 1)):
                if 0 <= ny < h and 0 <= nx < w and m[ny, nx] and not seen[ny, nx]:
                    seen[ny, nx] = True
                    q.append((ny, nx))
                    pts.append((ny, nx))
        if len(pts) > 1500:
            continue
        ys = np.array([p_[0] for p_ in pts]); xs = np.array([p_[1] for p_ in pts])
        if floor[ys, xs].mean() > 0.4:
            out[ys, xs] = False
    return out


def short_columns(m, max_h):
    """세로줄 덩어리 가운데 높이가 max_h칸 이하인 부분만 참."""
    h, w = m.shape
    out = np.zeros_like(m)
    for x in range(w):
        col = m[:, x]
        y = 0
        while y < h:
            if not col[y]:
                y += 1
                continue
            y0 = y
            while y < h and col[y]:
                y += 1
            if y - y0 <= max_h:
                out[y0:y, x] = True
    return out


def fill_columns_per_object(m):
    """이어진 덩어리마다, 각 세로줄에서 덩어리의 맨 위와 맨 아래 사이를 모두 채운다."""
    h, w = m.shape
    lab = np.zeros((h, w), np.int32)
    out = m.copy()
    from collections import deque
    cur = 0
    flat = m.ravel()
    seen = np.zeros(h * w, bool)
    for start in np.flatnonzero(flat):
        if seen[start]:
            continue
        cur += 1
        q = deque([start])
        seen[start] = True
        pts = [start]
        while q:
            p_ = q.popleft()
            y, x = divmod(p_, w)
            for n in ((p_ - 1) if x > 0 else -1, (p_ + 1) if x < w - 1 else -1, p_ - w, p_ + w):
                if 0 <= n < h * w and flat[n] and not seen[n]:
                    seen[n] = True
                    q.append(n)
                    pts.append(n)
        if len(pts) < 20:
            continue
        idx = np.array(pts)
        ys, xs = np.divmod(idx, w)
        order = np.argsort(xs, kind="stable")
        xs, ys = xs[order], ys[order]
        cut = np.flatnonzero(np.diff(xs)) + 1
        for gx, gy in zip(np.split(xs, cut), np.split(ys, cut)):
            out[gy.min():gy.max() + 1, gx[0]] = True
    return out


def base_only_for_poles(m):
    """가늘고 키 큰 막힘(가로등, 표지판 기둥, 깃대)은 밑동 12픽셀만 남긴다. 너비 14픽셀 이하, 높이 24픽셀 넘는 덩어리."""
    from collections import deque
    h, w = m.shape
    seen = np.zeros_like(m)
    out = m.copy()
    for y, x in zip(*np.nonzero(m)):
        if seen[y, x]:
            continue
        q = deque([(y, x)])
        seen[y, x] = True
        pts = [(y, x)]
        while q:
            cy, cx = q.popleft()
            for ny, nx in ((cy + 1, cx), (cy - 1, cx), (cy, cx + 1), (cy, cx - 1)):
                if 0 <= ny < h and 0 <= nx < w and m[ny, nx] and not seen[ny, nx]:
                    seen[ny, nx] = True
                    q.append((ny, nx))
                    pts.append((ny, nx))
        ys = [p[0] for p in pts]
        xs = [p[1] for p in pts]
        if max(xs) - min(xs) + 1 <= 7 and max(ys) - min(ys) + 1 > 12:
            bottom = max(ys)
            for py, px in pts:
                if py < bottom - 5:
                    out[py, px] = False
    return out


def load(path, size):
    return np.asarray(Image.open(path).convert("L").resize(size, Image.BOX)) < 128   # True = 물체


def rects(mask, area, table, value, cell):
    for x0, y0, x1, y1 in table.get(area, []):
        mask[y0 // cell:max(y0 // cell + 1, y1 // cell), x0 // cell:max(x0 // cell + 1, x1 // cell)] = value


def canopy_of(cand, town):
    """막힘 후보(겉모습에는 들지만 발밑은 아닌 곳)를 덩어리로 나눠, 초록이 많은 덩어리(나무 잎사귀와 줄기)만 고른다.
    지붕·등불·우물·게시판·그네·문은 초록이 적어서 빠진다(= 막힌다)."""
    t = town.astype(int)
    r, g, b = t[..., 0], t[..., 1], t[..., 2]
    green = (g > r * 1.02) & (g > b * 1.2) & (g > 60)
    h, w = cand.shape
    lab = np.zeros((h, w), np.int32)
    out = np.zeros((h, w), bool)
    flat = cand.ravel()
    seen = np.zeros(h * w, bool)
    from collections import deque
    for start in np.flatnonzero(flat):
        if seen[start]:
            continue
        q = deque([start])
        seen[start] = True
        pts = []
        while q:
            p = q.popleft()
            pts.append(p)
            y, x = divmod(p, w)
            for n in (p - 1 if x > 0 else -1, p + 1 if x < w - 1 else -1, p - w, p + w):
                if 0 <= n < h * w and flat[n] and not seen[n]:
                    seen[n] = True
                    q.append(n)
        idx = np.array(pts)
        ys, xs = np.divmod(idx, w)
        if green[ys, xs].mean() >= 0.45:
            out[ys, xs] = True
    return out


def build(area):
    d = f"art/bg/{area}"
    if area in PAINT:
        t = Image.open(f"{d}/town.png").convert("RGB")
        for box, at in PAINT[area]:
            t.paste(t.crop(box), at)
        t.save(f"{d}/town.png")
    full_p, foot_p = f"{d}/막힘-원본.png", f"{d}/발밑-원본.png"
    has_foot = os.path.exists(foot_p)

    # 막는 곳: 물건 그림의 세로줄마다 "아랫부분"만 막는다(땅에 닿는 쪽).
    # 그 위(지붕, 등불 머리, 우물 지붕, 게시판 윗부분, 잎사귀)는 걸을 수 있고, 거기 서면 물건이 주인공을 가린다.
    # 물(파란색)과 그림 도구가 발밑으로 칠한 것 가운데 낮은 것(울타리·덤불·밭)은 그대로 막는다.
    ow, oh = W // OCELL, H // OCELL
    full = load(full_p, (ow, oh))
    foot = load(foot_p, (ow, oh)) if has_foot else full.copy()
    rects(full, area, CLEAR, False, OCELL)
    rects(foot, area, CLEAR, False, OCELL)
    town = np.asarray(Image.open(f"{d}/town.png").convert("RGB").resize((ow, oh), Image.BOX)).astype(int)
    town8 = town.astype(np.uint8)
    water = (town[..., 2] > town[..., 0] * 1.25) & (town[..., 2] > town[..., 1] * 1.02) & (town[..., 2] > 90)

    # 세로로 8픽셀 이하 끊긴 곳은 이어 붙인다(가판대 차양과 판대처럼 한 물건이 끊겨 보이는 것)
    closed = full.copy()
    for g in range(1, 5):
        up = np.zeros_like(full); up[:-g] = full[g:]
        dn = np.zeros_like(full); dn[g:] = full[:-g]
        closed |= up & dn
    # 나무 잎사귀(뒤로 지나갈 수 있음): 그림 도구가 잎사귀만 칠한 지도가 있으면 그것을, 없으면 초록 덩어리로 짐작
    can_p = f"{d}/잎사귀-원본.png"
    canopy = (load(can_p, (ow, oh)) & full) if os.path.exists(can_p) else canopy_of(full & ~foot, town8)
    full_body = closed & ~canopy
    # 한 물건(이어진 덩어리) 안에서는 같은 세로줄의 위·아래 사이를 채운다: 문·창문처럼 지도에 구멍 난 곳도 벽으로 친다
    full_body = fill_columns_per_object(full_body)
    strip = np.zeros((oh, ow), bool)      # 세로줄 덩어리마다 아랫부분
    bottom = np.zeros((oh, ow), np.int32)  # 그 칸이 든 세로줄 덩어리의 맨 아래(칸)
    for x in range(ow):
        col = full_body[:, x]
        y = oh - 1
        while y >= 0:
            if not col[y]:
                y -= 1
                continue
            y1 = y
            while y >= 0 and col[y]:
                y -= 1
            y0 = y + 1                      # 덩어리: y0..y1
            n = y1 - y0 + 1
            k = int(min(max(n * 0.7, 7), 40))   # 아랫부분 칸 수 (높이의 70%, 14–80픽셀). 가판대 차양 아래 안쪽까지 들어가지 않게
            if n * OCELL <= 44:
                k = n                            # 키 작은 물건(화분, 의자, 통, 덤불)은 위에 올라서지 않게 통째로 막는다
            # 바로 아래(48픽셀 안)에 같은 물건의 다른 부분이 있으면 공중에 뜬 부분이다(그네 가로대, 차양 끝, 처마): 막지 않는다
            below = col[y1 + 1:min(oh, y1 + 25)]
            if not below.any():
                strip[max(0, y1 - k + 1):y1 + 1, x] = True
            bottom[y0:y1 + 1, x] = y1 + 1
    # 막는 곳 = 물건 아래 70% + 그림 도구가 땅에 닿는다고 칠한 것(밭, 울타리, 덤불, 통) 전부. 잎사귀는 빼고.
    # 땅에 닿는 지도는 낮은 덩어리(세로 44픽셀 이하: 밭, 울타리, 덤불, 통)만 믿는다. 집처럼 큰 것은 아래 70%만.
    low_foot = (foot & short_columns(foot, 22)) if area == "마을" else (foot & strip)   # 들판의 발밑 지도는 길까지 칠해 놓아서 믿지 않는다
    blocked = ((strip & full_body) | low_foot | (foot & water)) & ~canopy
    if area in THIN:
        blocked = drop_thin(blocked)
    blocked = base_only_for_poles(blocked)
    blocked = free_floor_blobs(blocked, town)
    rects(blocked, area, OPEN, False, OCELL)
    rects(blocked, area, CLOSE, True, OCELL)

    # 걸을 수 있는 곳(한 칸 4픽셀): 2×2 가운데 둘 이상 막혔으면 막힌 칸
    foot4 = blocked.reshape(oh // 2, 2, ow // 2, 2).sum(axis=(1, 3)) >= 2
    Image.fromarray(np.where(foot4, 0, 255).astype(np.uint8)).save(f"{d}/walk.png")

    # 가림 지도: 물건 그림 전체. 칸마다 "이 물건의 맨 아래"를 적는다.
    # 등불 머리처럼 기둥보다 넓은 곳도 기둥과 같은 맨 아래를 갖게, 가로로 12칸(24픽셀)까지 큰 값을 나눠 준다.
    # 가림은 물건 안쪽의 작은 빈칸(게시판의 종이, 창문)까지 채워서 건다: 가로·세로 24픽셀 이하 빈칸
    # 가림은 나무 잎사귀와 키 큰 물건(세로 40픽셀 넘는 것)만. 풀숲·길 가장자리는 가리지 않는다
    tall = closed & ~short_columns(closed, 20)
    over = tall | canopy
    for g in range(1, 13):
        lf = np.zeros_like(full); lf[:, g:] = full[:, :-g]
        rt = np.zeros_like(full); rt[:, :-g] = full[:, g:]
        over |= lf & rt & tall
        up = np.zeros_like(full); up[:-g] = full[g:]
        dn = np.zeros_like(full); dn[g:] = full[:-g]
        over |= up & dn & tall
    base = bottom.copy()
    # 같은 가로 덩어리 안에서 120픽셀(60칸)까지 가장 낮은 땅(다리 끝)을 나눠 준다: 게시판 판 가운데도 다리 끝 높이를 갖는다
    for sgn in (1, -1):
        conn = over.copy()
        for d_ in range(1, 61):
            step = np.roll(over, sgn * d_, axis=1)
            if sgn > 0:
                step[:, :d_] = False
            else:
                step[:, -d_:] = False
            conn &= step
            if not conn.any():
                break
            sh = np.roll(bottom, sgn * d_, axis=1)
            take = conn & (sh > base)
            base[take] = sh[take]
    # 같은 세로 덩어리 안에서는 위쪽이 아래쪽의 땅 높이를 물려받는다(빈칸이었던 곳도)
    for y in range(oh - 2, -1, -1):
        m_ = over[y] & over[y + 1] & (base[y + 1] > base[y])
        base[y][m_] = base[y + 1][m_]
    px = np.clip(base * OCELL, 0, 65535)
    occ = np.zeros((oh, ow, 3), np.uint8)
    occ[..., 0] = px // 256
    occ[..., 1] = px % 256
    occ[..., 2] = np.where(over, 255, 0)
    Image.fromarray(occ, "RGB").save(f"{d}/occ.png")

    # 확인용
    t = np.asarray(Image.open(f"{d}/town.png").convert("RGB").resize((ow, oh), Image.BOX)).astype(float)
    foot_o = np.asarray(Image.fromarray(foot4).resize((ow, oh), Image.NEAREST))
    t[over & ~foot_o] = t[over & ~foot_o] * 0.55 + np.array([0, 90, 255]) * 0.45
    t[foot_o] = t[foot_o] * 0.45 + np.array([255, 0, 0]) * 0.55
    Image.fromarray(t.astype(np.uint8)).save(f"{d}/_막힘확인.png")
    print(area, "됨", "(발밑 지도 있음)" if has_foot else "(발밑 지도 없음: 겉모습 전체를 막음)",
          f"걸을 수 있는 곳 {100 - foot4.mean() * 100:.0f}%")


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    os.chdir(ROOT)
    # 마을은 손으로 적은 표(tools/town_walls.py)를 쓴다
    # 손으로 적은 표가 있는 구역(마을: tools/town_walls.py, 들판: tools/walls/)은 건너뛴다
    areas = sys.argv[1:] or [a for a in os.listdir("art/bg") if os.path.exists(f"art/bg/{a}/막힘-원본.png")
                             and a != "마을" and not os.path.exists(f"tools/walls/{a}.py")]
    for a in areas:
        build(a)
