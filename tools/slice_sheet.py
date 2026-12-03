"""분홍 바탕 동작 판을 칸으로 잘라 도트 크기로 줄인다.

쓰는 법:
  py tools/slice_sheet.py <판.png> <행> <열> <결과.png> [--frame 64] [--height 44] [--colors 32] [--scale F]

- 분홍(#FF00FF)을 투명으로 바꾼다.
- 모든 칸을 같은 비율로 줄인다(가장 키 큰 걷기 칸이 --height 픽셀이 되도록, 또는 --scale로 직접).
- 발바닥을 칸마다 같은 높이에 맞춘다.
- 색을 --colors 개로 줄여 도트답게 만든다.
결과는 <열>×<행> 칸짜리 한 장이고, 줄인 비율을 출력한다(다른 판에 --scale로 넘기면 크기가 맞는다).
"""
import argparse
import numpy as np
from PIL import Image


def key_magenta(img):
    a = np.asarray(img.convert("RGB")).astype(int)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    bg = (r > 150) & (b > 150) & (g < 110) & (abs(r - b) < 90)
    out = np.dstack([a, np.where(bg, 0, 255)]).astype(np.uint8)
    return Image.fromarray(out, "RGBA")


def bbox(cell):
    return cell.getchannel("A").getbbox()


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("src"); ap.add_argument("rows", type=int); ap.add_argument("cols", type=int)
    ap.add_argument("dst")
    ap.add_argument("--frame", type=int, default=64)
    ap.add_argument("--height", type=int, default=44)
    ap.add_argument("--colors", type=int, default=32)
    ap.add_argument("--scale", type=float, default=0)
    ap.add_argument("--ref-rows", default="", help="키를 재는 행(쉼표). 비우면 전부")
    ap.add_argument("--row-heights", default="", help="줄마다 맞출 키(쉼표). 한 판에 사람이 여럿일 때")
    ap.add_argument("--row-ref", default="", help="줄마다 키를 잴 기준 줄(쉼표). 그 줄 첫 칸의 키를 잰다")
    a = ap.parse_args()

    img = key_magenta(Image.open(a.src))
    W, H = img.size
    cw, ch = W / a.cols, H / a.rows
    cells = [[img.crop((round(c * cw), round(r * ch), round((c + 1) * cw), round((r + 1) * ch)))
              for c in range(a.cols)] for r in range(a.rows)]

    scale = a.scale
    if not scale:
        rows = [int(x) for x in a.ref_rows.split(",")] if a.ref_rows else range(a.rows)
        hs = [bbox(cells[r][c])[3] - bbox(cells[r][c])[1] for r in rows for c in range(a.cols) if bbox(cells[r][c])]
        scale = a.height / max(hs)
    print(f"scale={scale:.5f}")

    F = a.frame
    base = F - 6  # 발바닥 줄
    sheet = Image.new("RGBA", (a.cols * F, a.rows * F), (0, 0, 0, 0))
    row_scale = [scale] * a.rows
    if a.row_heights:
        hs = [float(x) for x in a.row_heights.split(",")]
        refs = [int(x) for x in a.row_ref.split(",")] if a.row_ref else list(range(a.rows))
        for r in range(a.rows):
            bb = bbox(cells[refs[r]][0])
            row_scale[r] = hs[r] / (bb[3] - bb[1])
        print("row scales", [round(s, 4) for s in row_scale])
    for r in range(a.rows):
        scale = row_scale[r]
        # 한 줄 안에서는 가장 낮은 발바닥을 기준으로 삼는다(뛰어오른 칸이 땅에 붙지 않게).
        bots = [bbox(cells[r][c])[3] for c in range(a.cols) if bbox(cells[r][c])]
        row_bot = max(bots) if bots else 0
        for c in range(a.cols):
            cell = cells[r][c]
            bb = bbox(cell)
            if not bb:
                continue
            w, h = max(1, round(cell.width * scale)), max(1, round(cell.height * scale))
            small = cell.resize((w, h), Image.BOX)
            arr = np.asarray(small).copy()
            arr[..., 3] = np.where(arr[..., 3] >= 128, 255, 0)
            small = Image.fromarray(arr, "RGBA")
            sb = bbox(small)
            if not sb:
                continue
            x = c * F + (F - w) // 2
            lift = round((row_bot - bb[3]) * scale)
            y = r * F + base - sb[3] - lift
            sheet.alpha_composite(small, (x, y))

    # 색 줄이기 (투명은 그대로)
    arr = np.asarray(sheet).copy()
    alpha = arr[..., 3]
    rgb = Image.fromarray(arr[..., :3], "RGB").quantize(a.colors, method=Image.MEDIANCUT, dither=Image.NONE).convert("RGB")
    out = np.dstack([np.asarray(rgb), alpha]).astype(np.uint8)
    out[alpha == 0] = 0
    Image.fromarray(out, "RGBA").save(a.dst)
    print("saved", a.dst)


if __name__ == "__main__":
    main()
