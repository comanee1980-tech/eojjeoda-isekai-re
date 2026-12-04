"""일레븐랩스 효과음 뽑기. 키는 환경 변수 ELEVENLABS_API_KEY(사용자 변수, 레지스트리에서도 읽음).
쓰는 법: py tools/gen_sfx.py [이름...] [--n 3]   (이름이 없으면 목록 전부, 이미 있는 파일은 건너뜀)
결과: art/sound/원본/<이름>_<k>.mp3
"""
import json
import os
import sys
import urllib.request
from concurrent.futures import ThreadPoolExecutor

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from sfx_list import SFX, STYLE

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
OUT = os.path.join(ROOT, "art", "sound", "원본")


def key():
    k = os.environ.get("ELEVENLABS_API_KEY")
    if not k and os.name == "nt":
        import winreg
        with winreg.OpenKey(winreg.HKEY_CURRENT_USER, "Environment") as h:
            k = winreg.QueryValueEx(h, "ELEVENLABS_API_KEY")[0]
    return k


def one(job):
    name, dur, text, k, api = job
    dst = os.path.join(OUT, f"{name}_{k}.mp3")
    if os.path.exists(dst):
        return f"{name}_{k} 있음"
    body = json.dumps({"text": f"{text}. {STYLE}", "duration_seconds": dur, "prompt_influence": 0.5}).encode()
    req = urllib.request.Request("https://api.elevenlabs.io/v1/sound-generation?output_format=mp3_44100_128",
                                 data=body, headers={"xi-api-key": api, "Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(req, timeout=120) as r:
            data = r.read()
    except urllib.error.HTTPError as e:
        return f"{name}_{k} 실패 {e.code} {e.read()[:200]!r}"
    with open(dst, "wb") as f:
        f.write(data)
    return f"{name}_{k} 됨"


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    args = sys.argv[1:]
    n = 3
    if "--n" in args:
        i = args.index("--n"); n = int(args[i + 1]); del args[i:i + 2]
    os.makedirs(OUT, exist_ok=True)
    api = key()
    jobs = [(nm, d, t, k, api) for nm, d, t in SFX if not args or nm in args for k in range(1, n + 1)]
    with ThreadPoolExecutor(3) as ex:
        for msg in ex.map(one, jobs):
            print(msg, flush=True)
