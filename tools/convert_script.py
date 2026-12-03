"""대본(docs/N장-대사.md)을 게임 자료(game/data/chNN.json)로 바꾼다.

쓰는 법:
  py tools/convert_script.py            열두 장 전부 바꾸고 장별 수를 보여 준다
  py tools/convert_script.py 1 3        고른 장만

대본의 꼴(자세한 것은 docs/설계.md 6번):
  ## 1-3. 제목 [꼬리표]     장면
  ### 소제목                장면 안의 토막
  이름: 대사                대화창 한 번      -> say
  해설: 글                  이름 없는 글      -> say (who "")
  나: (혼잣말)                혼잣말              -> say (inner true)
  이름 (조건): 대사         조건 붙은 줄      -> say (cond "조건")
  *움직임*                  연출              -> stage
  *…습니다.*                작가 메모         -> 버림
  **고르는 말**             선택지            -> choice
장면 번호가 없는 머리글(적는 법, 심는 것, 쓰면서 …) 아래는 건너뛴다.
모르는 꼴을 만나면 멈추고 어느 줄인지 알려 준다.
"""
import json
import os
import re
import sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
SCENE = re.compile(r"^##\s+(\d+-\d+[a-z]?)\.\s*(.*?)\s*((?:\[[^\]]+\])*)\s*$")
BLOCK = re.compile(r"^###\s+(.*?)\s*$")
SAY = re.compile(r"^([^:*|#\-][^:]{0,40}?):\s?(.*)$")
WHO = re.compile(r"^(.*?)\s*\(([^)]*)\)$")


def convert(ch):
    path = os.path.join(ROOT, "docs", f"{ch}장-대사.md")
    scenes, cur, block, live = [], None, None, False
    errors = []
    with open(path, encoding="utf-8") as f:
        for no, raw in enumerate(f, 1):
            line = raw.strip()
            if not line:
                continue
            if line.startswith("## "):
                m = SCENE.match(line)
                if m:
                    cur = {"id": m.group(1), "title": m.group(2), "tags": re.findall(r"\[([^\]]+)\]", m.group(3)), "blocks": []}
                    block = {"name": "", "lines": []}
                    cur["blocks"].append(block)
                    scenes.append(cur)
                    live = True
                else:
                    live = False
                continue
            if line.startswith("# "):
                live = False
                continue
            if not live:
                continue
            if line == "---":
                continue
            m = BLOCK.match(line)
            if m:
                block = {"name": m.group(1), "lines": []}
                cur["blocks"].append(block)
                continue
            if line.startswith("**") and line.endswith("**"):
                block["lines"].append({"t": "choice", "text": line.strip("*").strip()})
                continue
            if line.startswith("*") and line.endswith("*"):
                text = line.strip("*").strip()
                if "니다." in text or text.endswith("니다"):
                    continue  # 작가 메모
                block["lines"].append({"t": "stage", "text": text})
                continue
            m = SAY.match(line)
            if m:
                who, text = m.group(1).strip(), m.group(2).strip()
                e = {"t": "say", "who": who, "text": text}
                if text.startswith("★"):
                    e["orig"] = True
                    e["text"] = text = text[1:].strip()
                w = WHO.match(who)
                if w:
                    e["who"], e["cond"] = w.group(1).strip(), w.group(2).strip()
                if e["who"] == "해설":
                    e["who"] = ""
                if e["who"] == "나" and text.startswith("(") and text.endswith(")"):
                    e["inner"] = True
                    e["text"] = text[1:-1]
                block["lines"].append(e)
                continue
            errors.append(f"{ch}장 {no}줄: 모르는 꼴: {line[:60]}")
    for s in scenes:
        s["blocks"] = [b for b in s["blocks"] if b["lines"]]
    return scenes, errors


def main():
    chs = [int(a) for a in sys.argv[1:]] or list(range(1, 13))
    out_dir = os.path.join(ROOT, "game", "data")
    os.makedirs(out_dir, exist_ok=True)
    bad, longest = [], ("", 0, "")
    for ch in chs:
        scenes, errors = convert(ch)
        bad += errors
        says = [l for s in scenes for b in s["blocks"] for l in b["lines"] if l["t"] == "say"]
        stage = sum(1 for s in scenes for b in s["blocks"] for l in b["lines"] if l["t"] == "stage")
        orig = sum(1 for l in says if l.get("orig"))
        for s in scenes:
            for b in s["blocks"]:
                for l in b["lines"]:
                    if l["t"] == "say" and len(l["text"]) > longest[1]:
                        longest = (f"{ch}장 {s['id']}", len(l["text"]), l["text"])
        print(f"{ch:>2}장: 장면 {len(scenes):>2}, 대화창 {len(says):>3} (★ {orig}), 연출 {stage}")
        if not errors:
            with open(os.path.join(out_dir, f"ch{ch:02d}.json"), "w", encoding="utf-8") as f:
                json.dump({"chapter": ch, "scenes": scenes}, f, ensure_ascii=False, indent=1)
    print(f"가장 긴 줄: {longest[0]} ({longest[1]}자) {longest[2]}")
    if bad:
        print("\n".join(bad))
        sys.exit(1)


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    main()
