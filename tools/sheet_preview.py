"""인물 판(art/<인물>/<인물>_NN.png, 4×4, 칸 F)의 모든 줄을 한꺼번에 움직이는 GIF로 만든다.
쓰는 법: py tools/sheet_preview.py <인물> [--frame 96] [--scale 2]
결과: art/<인물>/미리보기-전체.gif   (가로: 판 번호, 세로: 줄)"""
import glob
import os
import sys
from PIL import Image

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
BG = (122, 170, 84, 255)


def main():
    os.chdir(ROOT)
    who = sys.argv[1]
    F = int(sys.argv[sys.argv.index("--frame") + 1]) if "--frame" in sys.argv else 96
    S = int(sys.argv[sys.argv.index("--scale") + 1]) if "--scale" in sys.argv else 2
    sheets = sorted(glob.glob(f"art/{who}/{who}_*.png"))
    ims = [Image.open(p).convert("RGBA") for p in sheets]
    frames = []
    for k in range(4):
        cv = Image.new("RGBA", (len(ims) * F, 4 * F), BG)
        for i, im in enumerate(ims):
            for r in range(4):
                cv.alpha_composite(im.crop((k * F, r * F, (k + 1) * F, (r + 1) * F)), (i * F, r * F))
        frames.append(cv.resize((cv.width * S, cv.height * S), Image.NEAREST).convert("RGB"))
    out = f"art/{who}/미리보기-전체.gif"
    frames[0].save(out, save_all=True, append_images=frames[1:], duration=160, loop=0)
    print(out)


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    main()
