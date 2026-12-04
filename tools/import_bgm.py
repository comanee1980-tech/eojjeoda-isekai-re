"""수노에서 받은 음악(art/sound/수노/*.wav|mp3)을 게임용 OGG로 바꾼다 → game/sound/bgm/<이름>.ogg
앞뒤 무음을 자르고 소리 크기를 -16 LUFS로 맞춘다. 끝 2초는 서서히 줄인다(반복할 때 툭 끊기지 않게).
두 버전을 받았으면 01_theme_a.wav, 01_theme_b.wav처럼: 게임이 번갈아 고른다.
쓰는 법: py tools/import_bgm.py   (이미 바꾼 것은 원본이 더 새것일 때만 다시)
"""
import glob
import os
import subprocess
import sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
SRC = os.path.join(ROOT, "art", "sound", "수노")
DST = os.path.join(ROOT, "game", "sound", "bgm")


def dur(p):
    out = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", p],
                         capture_output=True, text=True).stdout.strip()
    return float(out or 0)


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    os.makedirs(DST, exist_ok=True)
    files = sorted(glob.glob(os.path.join(SRC, "*.wav")) + glob.glob(os.path.join(SRC, "*.mp3")) + glob.glob(os.path.join(SRC, "*.m4a")))
    for f in files:
        name = os.path.splitext(os.path.basename(f))[0].replace("★", "").strip().replace(" ", "_")
        dst = os.path.join(DST, name + ".ogg")
        if os.path.exists(dst) and os.path.getmtime(dst) > os.path.getmtime(f):
            continue
        tmp = dst + ".tmp.wav"
        subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", f, "-af",
                        "silenceremove=start_periods=1:start_threshold=-50dB,areverse,silenceremove=start_periods=1:start_threshold=-50dB,areverse",
                        tmp], check=True)
        d = dur(tmp)
        subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", tmp, "-af",
                        f"loudnorm=I=-16:TP=-1.5:LRA=11,afade=t=out:st={max(0.0, d - 2.0):.2f}:d=2", "-ar", "44100",
                        "-c:a", "libvorbis", "-q:a", "5", dst], check=True)
        os.remove(tmp)
        print(f"{name} 됨 ({d:.0f}초)")
    print("끝. Godot 가져오기(--headless --import)를 돌리면 게임에서 나온다.")
