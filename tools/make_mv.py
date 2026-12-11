"""엔딩곡 「다녀오겠습니다」 뮤직비디오: 게임 장면 그림을 천천히 움직이며 가사 자막을 얹는다.
쓰는 법: py tools/make_mv.py  → _rec/mv/어쩌다이세계Re_다녀오겠습니다_MV.mp4
가사 시간은 faster-whisper로 잰 것(_rec/mv/asr.json)을 보고 손으로 적었다.
"""
import os
import subprocess
import sys

from PIL import Image, ImageDraw, ImageFont, ImageFilter

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
BG = os.path.join(ROOT, "game", "art", "bg")
OUT = os.path.join(ROOT, "_rec", "mv")
SONG = os.path.join(ROOT, "art", "sound", "수노", "27_ending_song.wav")
FONT = os.path.join(ROOT, "game", "fonts", "DNFBitBitv2.ttf")
W, H, FPS = 1920, 1080, 30
XF = 0.7          # 장면 사이 겹치기(초)

# (시작 초, 그림, 움직임) — 움직임: in 다가가기, out 물러나기, l·r 옆으로 흐르기
SHOTS = [
    (0.0, "office", "in"),
    (9.0, "home12", "in"),
    (14.6, "line11", "r"),
    (19.7, "meadow_alone", "out"),
    (24.7, "inn_meal", "in"),
    (30.3, "board12", "l"),
    (35.6, "dawn11", "in"),
    (41.4, "tie_mirror", "in"),
    (46.2, "farewell12", "in"),
    (51.6, "boat_sunset", "r"),
    (55.8, "rainbow12", "out"),
    (58.8, "callboard12", "in"),
    (62.5, "royal_towers", "r"),
    (68.8, "capital_near", "l"),
    (75.0, "@party", "r"),
    (81.6, "bonfire_night", "in"),
    (84.4, "friday12", "in"),
    (89.5, "well_dusk", "out"),
    (94.6, "approve12", "in"),
    (100.0, "books10", "l"),
    (105.8, "office_front12", "in"),
    (110.4, "elevator_down", "out"),
    (116.3, "onsen_night", "r"),
    (120.4, "chicken12", "in"),
    (126.8, "sign12", "in"),
    (131.1, "ledger_hall", "in"),
    (136.6, "torches10", "r"),
    (139.5, "opendoor12", "in"),
    (144.2, "title", "out"),
    (149.7, "counters11", "l"),
    (154.0, "rainbow12", "out"),
    (166.5, "inn_meal", "out"),
]
END = 177.2

# (시작, 끝, 가사) — 원래 가사로 적는다(인식 글자는 시간만 씀)
LYRICS = [
    (9.0, 14.4, "멈춰 버린 휴대폰엔 열한 시 오십팔 분"),
    (14.6, 19.6, "번호표를 손에 쥐고 줄 끝에 서 있었지"),
    (19.8, 24.7, "모르는 길 모르는 하늘 낯선 이름 부르는 소리"),
    (24.8, 30.1, "\"처음 왔으면 밥부터 먹게\" 그 말에 울컥했었지"),
    (30.4, 35.0, "사유는 몰라도 돼 도장은 나중이야"),
    (35.7, 40.4, "오늘 하루 같이 걸어 준 너희가 있었으니까"),
    (41.6, 46.2, "다녀오겠습니다 넥타이는 한 뼘만 풀고"),
    (46.3, 50.8, "반려된 날들도 다 내가 걸어온 길이야"),
    (51.7, 55.8, "다녀오겠습니다 어디에 있든 돌아올게"),
    (55.9, 58.8, "문은 열려 있으니까"),
    (58.9, 62.4, "다녀와, 그 한마디면 돼"),
    (75.1, 79.2, "냄비 투구 반짝이고 졸린 마법사는 하품"),
    (79.2, 84.4, "고양이 귀 흔들면서 다 같이 웃던 저녁"),
    (84.4, 89.4, "서류보다 먼저 읽는 건 사람의 얼굴이라는 걸"),
    (89.6, 94.4, "한참을 돌고 돌아서 이제야 알게 됐어"),
    (94.7, 99.8, "처리 완료 그 말이 처음으로 맞는 날"),
    (100.1, 105.2, "내 이름 적힌 칸에 친구가 찍어 준 도장"),
    (106.0, 110.5, "다녀오겠습니다 넥타이는 한 뼘만 풀고"),
    (110.5, 115.4, "반려된 날들도 다 내가 걸어온 길이야"),
    (116.4, 120.4, "다녀오겠습니다 어디에 있든 돌아올게"),
    (120.5, 123.3, "문은 열려 있으니까"),
    (123.5, 126.7, "다녀와, 그 한마디면 돼"),
    (126.9, 131.1, "대기 인원 영 명 호명은 필요할 때마다"),
    (131.2, 136.6, "궁금하면 물어봐 읽고 답할게"),
    (139.6, 144.2, "다녀오겠습니다 월요일 새벽 문턱을 넘어"),
    (144.3, 149.2, "솥뚜껑 햇빛에 번쩍 오늘도 살아가 볼게"),
    (149.8, 154.0, "다녀오겠습니다 어디에 있든 너희 곁에"),
    (154.1, 156.9, "문은 열려 있으니까"),
    (157.0, 159.6, "(다녀와!)"),
    (160.8, 163.6, "다녀오겠습니다"),
    (166.6, 169.6, "밥은 먹었어?"),
]


def load(name):
    if name == "@party":
        p = os.path.join(ROOT, "_shots", "youtube", "g3.png")
    else:
        p = os.path.join(BG, name + ".png")
    im = Image.open(p).convert("RGB")
    # 넉넉하게 키워 두고(움직일 여유) 프레임마다 잘라 줄인다
    s = max(W * 1.18 / im.width, H * 1.18 / im.height)
    return im.resize((int(im.width * s), int(im.height * s)), Image.LANCZOS)


def view(im, move, t):
    """t: 0~1 진행. 그림에서 W×H 비율의 창을 골라 W×H로."""
    iw, ih = im.size
    e = t * t * (3 - 2 * t)          # 부드럽게
    if move == "in":
        z = 1.0 + 0.12 * e
    elif move == "out":
        z = 1.12 - 0.12 * e
    else:
        z = 1.06
    cw = W * 1.18 / z               # z=1이면 짧은 쪽을 꽉 채움, 클수록 다가감
    ch = cw * H / W
    if ch > ih:
        ch = ih
        cw = ch * W / H
    cx, cy = iw / 2, ih / 2
    if move == "l":
        cx = iw / 2 + (iw - cw) / 2 * (0.8 - 1.6 * e)
    elif move == "r":
        cx = iw / 2 - (iw - cw) / 2 * (0.8 - 1.6 * e)
    x0 = max(0, min(iw - cw, cx - cw / 2))
    y0 = max(0, min(ih - ch, cy - ch / 2))
    return im.resize((W, H), Image.BILINEAR, box=(x0, y0, x0 + cw, y0 + ch))


def text_layer(font, small):
    cache = {}

    def get(txt, big=False):
        key = (txt, big)
        if key in cache:
            return cache[key]
        f = small if not big else font
        d0 = ImageDraw.Draw(Image.new("L", (1, 1)))
        tw = int(d0.textlength(txt, font=f)) + 40
        th = f.size + 40
        lay = Image.new("RGBA", (tw, th), (0, 0, 0, 0))
        d = ImageDraw.Draw(lay)
        d.text((20, 14), txt, font=f, fill=(255, 246, 214, 255), stroke_width=5, stroke_fill=(40, 26, 20, 255))
        sh = lay.filter(ImageFilter.GaussianBlur(6))
        out = Image.new("RGBA", (tw, th), (0, 0, 0, 0))
        out.alpha_composite(Image.new("RGBA", (tw, th), (0, 0, 0, 0)))
        a = sh.split()[3].point(lambda v: v * 0.6)
        out.paste((0, 0, 0, 255), (0, 4), a)
        out.alpha_composite(lay)
        cache[key] = out
        return out
    return get


def alpha_of(t, a, b, fade=0.35):
    if t < a or t > b:
        return 0.0
    return max(0.0, min(1.0, (t - a) / fade, (b - t) / fade))


def main():
    sys.stdout.reconfigure(encoding="utf-8")
    os.makedirs(OUT, exist_ok=True)
    font = ImageFont.truetype(FONT, 96)
    lyr = ImageFont.truetype(FONT, 52)
    get = text_layer(font, lyr)
    imgs = {}
    for _, n, _ in SHOTS:
        if n not in imgs:
            imgs[n] = load(n)
    starts = [s[0] for s in SHOTS] + [END]
    dst = os.path.join(OUT, "어쩌다이세계Re_다녀오겠습니다_MV.mp4")
    ff = subprocess.Popen(["ffmpeg", "-loglevel", "error", "-y", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(FPS),
                           "-i", "-", "-i", SONG, "-c:v", "libx264", "-preset", "medium", "-crf", "18", "-pix_fmt", "yuv420p",
                           "-c:a", "aac", "-b:a", "256k", "-shortest", "-movflags", "+faststart", dst], stdin=subprocess.PIPE)
    n = int(END * FPS)
    title1 = get("어쩌다 이세계 Re", True)
    title2 = get("엔딩곡 「다녀오겠습니다」")
    for i in range(n):
        t = i / FPS
        k = max(j for j in range(len(SHOTS)) if SHOTS[j][0] <= t)
        a, b = starts[k], starts[k + 1]
        name, move = SHOTS[k][1], SHOTS[k][2]
        frame = view(imgs[name], move, (t - a) / (b - a + XF))
        # 앞 장면에서 넘어오는 겹침
        if k > 0 and t - a < XF:
            pa, pb = starts[k - 1], a
            prev = view(imgs[SHOTS[k - 1][1]], SHOTS[k - 1][2], (t - pa) / (pb - pa + XF))
            frame = Image.blend(prev, frame, (t - a) / XF)
        # 처음 검은 화면에서 밝아짐, 끝에서 어두워짐
        dark = 0.0
        if t < 1.5:
            dark = 1 - t / 1.5
        elif t > END - 4.0:
            dark = min(1.0, (t - (END - 4.0)) / 3.0)
        if dark > 0:
            frame = Image.blend(frame, Image.new("RGB", (W, H)), dark)
        fr = frame.convert("RGBA")
        # 제목(처음·끝)
        for (ta, tb) in [(1.2, 8.4), (169.8, 176.6)]:
            al = alpha_of(t, ta, tb, 0.8)
            if al > 0:
                for lay, y in [(title1, 390), (title2, 520)]:
                    l2 = lay.copy()
                    l2.putalpha(l2.split()[3].point(lambda v: int(v * al)))
                    fr.alpha_composite(l2, ((W - lay.width) // 2, y))
        # 가사
        for (la, lb, txt) in LYRICS:
            al = alpha_of(t, la, lb)
            if al > 0:
                lay = get(txt)
                if al < 1:
                    lay = lay.copy()
                    lay.putalpha(lay.split()[3].point(lambda v: int(v * al)))
                fr.alpha_composite(lay, ((W - lay.width) // 2, H - 170))
        ff.stdin.write(fr.convert("RGB").tobytes())
        if i % 300 == 0:
            print(f"{t:6.1f}초 / {END}")
    ff.stdin.close()
    ff.wait()
    print("됨:", dst)


if __name__ == "__main__":
    main()
