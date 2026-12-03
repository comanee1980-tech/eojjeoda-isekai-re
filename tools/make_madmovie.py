"""매드무비 편집: _rec/clips/*.avi(-- --clip=이름 으로 녹화한 장면)에서 대목을 골라 장 제목 카드·음악과 이어 붙인다.
쓰는 법: py tools/make_madmovie.py   → _rec/어쩌다이세계Re-1~3장-매드무비.mp4
음악: 이계 프로젝트에 받아 둔 OpenGameArt CC0 곡(ASSETS.md에 출처). 끝 카드에 곡 이름과 만든 이를 적는다."""
import os
import subprocess

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
CLIPS = "_rec/clips"
TMP = "_rec/mm_tmp"
FONT = r"C\:/Windows/Fonts/malgunbd.ttf"
MUSIC = "D:/이계 프로젝트/client/public/audio/bgm/maplehill.mp3"   # Medieval: Rejoicing — RandomMind (CC0)
CREDIT = "음악  Medieval: Rejoicing · RandomMind (CC0, OpenGameArt)"
W, H, FPS = 1280, 720, 30

# (종류, 값...) 카드: ("card", 큰 글, 작은 글, 초) · 장면: ("clip", 이름, 시작, 길이, 빠르기)
PLAN = [
    ("card", "어쩌다 이세계 Re", "막차에서 졸았을 뿐인데", 3.0),
    ("clip", "intro", 0.5, 7.0, 1.5),
    ("card", "1장", "막차의 종점", 1.6),
    ("clip", "town", 2.0, 5.5, 1.0),
    ("clip", "slime", 1.0, 8.0, 1.3),
    ("clip", "kingslime", 0.5, 15.0, 1.3),
    ("card", "2장", "사라진 축제", 1.6),
    ("clip", "valley", 0.0, 3.0, 1.0),
    ("clip", "valley", 11.5, 5.0, 1.0),
    ("clip", "shroomking", 8.0, 10.5, 1.2),
    ("clip", "festival", 0.0, 6.0, 1.0),
    ("card", "3장", "말라 가는 오아시스", 1.6),
    ("clip", "oasis", 0.0, 7.0, 1.0),
    ("clip", "catboss", 0.0, 13.5, 1.2),
    ("clip", "turtle", 16.5, 5.0, 1.0),
    ("clip", "turtle", 0.0, 3.0, 1.0),
    ("clip", "papers", 1.0, 7.5, 1.0),
    ("card", "어쩌다 이세계 Re", "4장으로 계속", 4.0),
]


def run(args):
    subprocess.run(["ffmpeg", "-v", "error", "-y"] + args, check=True)


def text_file(name, s):
    p = f"{TMP}/{name}.txt"
    with open(p, "w", encoding="utf-8") as f:
        f.write(s)
    return p.replace(":", r"\:")


def main():
    os.chdir(ROOT)
    os.makedirs(TMP, exist_ok=True)
    parts = []
    for i, it in enumerate(PLAN):
        out = f"{TMP}/p{i:02d}.mp4"
        if it[0] == "card":
            _, big, small, dur = it
            tb, ts = text_file(f"b{i}", big), text_file(f"s{i}", small)
            vf = (f"drawtext=fontfile='{FONT}':textfile='{tb}':fontsize=64:fontcolor=0xFFE9B0:x=(w-tw)/2:y=h/2-70:borderw=3:bordercolor=0x2a1a10,"
                  f"drawtext=fontfile='{FONT}':textfile='{ts}':fontsize=30:fontcolor=0xF4EEDD:x=(w-tw)/2:y=h/2+20,"
                  f"fade=t=in:st=0:d=0.25,fade=t=out:st={dur - 0.3}:d=0.3")
            if i == len(PLAN) - 1:
                tc = text_file("credit", CREDIT)
                vf += f",drawtext=fontfile='{FONT}':textfile='{tc}':fontsize=18:fontcolor=0xBBBBBB:x=(w-tw)/2:y=h-60"
            run(["-f", "lavfi", "-i", f"color=c=0x0e0b14:s={W}x{H}:r={FPS}:d={dur}", "-vf", vf,
                 "-c:v", "libx264", "-pix_fmt", "yuv420p", "-r", str(FPS), out])
        else:
            _, name, st, dur, sp = it
            vf = (f"trim=start={st}:duration={dur},setpts=(PTS-STARTPTS)/{sp},scale={W}:{H}:flags=neighbor,fps={FPS},"
                  f"fade=t=in:st=0:d=0.12:color=white")
            run(["-i", f"{CLIPS}/{name}.avi", "-vf", vf, "-an", "-c:v", "libx264", "-crf", "18", "-pix_fmt", "yuv420p", out])
        parts.append(out)
    with open(f"{TMP}/list.txt", "w", encoding="utf-8") as f:
        for p in parts:
            f.write(f"file '{os.path.abspath(p)}'\n")
    run(["-f", "concat", "-safe", "0", "-i", f"{TMP}/list.txt", "-c", "copy", f"{TMP}/video.mp4"])
    dur = float(subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", f"{TMP}/video.mp4"],
                               capture_output=True, text=True).stdout)
    out = "_rec/어쩌다이세계Re-1~3장-매드무비.mp4"
    run(["-i", f"{TMP}/video.mp4", "-i", MUSIC, "-filter_complex",
         f"[1:a]atrim=0:{dur},afade=t=in:st=0:d=0.5,afade=t=out:st={dur - 3}:d=3,loudnorm=I=-16[a]",
         "-map", "0:v", "-map", "[a]", "-c:v", "copy", "-c:a", "aac", "-b:a", "192k", "-shortest", out])
    print(out, f"{dur:.1f}초")


if __name__ == "__main__":
    main()
