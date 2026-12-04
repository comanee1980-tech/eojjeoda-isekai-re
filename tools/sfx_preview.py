"""뽑은 효과음 미리 듣기 페이지: art/sound/미리듣기.html
고른 번호는 페이지 아래 "고른 것" 칸에 글로 모여서, 그대로 복사해 채팅에 붙이면 된다.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from sfx_list import SFX

KO = {"stamp_reject": "도장 쿵(반려)", "stamp_approve": "도장 쿵(승인)", "pen_write": "볼펜으로 쓰기", "paper_flip": "서류 넘기기",
      "paper_throw": "서류 날리기(국장)", "paper_collapse": "서류 더미 무너짐", "band_release": "붉은 띠 풀림", "callboard_flip": "호명판 딸깍",
      "ticket_pull": "번호표 뽑기", "staple": "스테이플러 탁", "phone_noti": "단체방 알림", "phone_send": "메시지 보내기",
      "phone_lowbat": "배터리 1% 경고", "phone_on": "잠금 화면 켜짐", "elevator_ding": "승강기 띵", "elevator_down": "승강기 내려감",
      "subway_depart": "막차 출발", "steel_door": "비상구 철문 열림", "campfire": "모닥불 타닥", "onsen_splash": "온천 첨벙",
      "slime": "슬라임 철퍽", "bee": "꿀벌 윙", "rat": "들쥐 찍찍", "cactus_pop": "선인장 튀어나옴", "penguin_slide": "펭귄 미끄러짐",
      "bat_flap": "박쥐 날갯짓", "snowball_hit": "눈덩이 맞음", "paper_golem": "서류 골렘 뭉침", "ticket_flutter": "번호표 나비",
      "mimic_rattle": "미믹 서류함 덜컹", "boss_appear": "보스 등장", "kingslime_spit": "왕슬라임 뱉기", "turtle_dig": "거북 모래 파고듦",
      "yeti_roar": "설인 포효", "fog_spread": "안개왕 안개", "rejected_boom": "국장 기각", "cheer": "루루 응원", "thrust": "돌진 찌르기",
      "spin_slash": "회전 베기"}

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
rows = []
for name, dur, _ in SFX:
    cells = "".join(
        f'<label><input type="radio" name="{name}" value="{k}"{" checked" if k == 1 else ""}> {k}번 '
        f'<audio controls preload="none" src="원본/{name}_{k}.mp3"></audio></label>'
        for k in (1, 2, 3))
    cells += f'<label><input type="radio" name="{name}" value="0"> 다 별로</label>'
    rows.append(f"<tr><td><b>{KO.get(name, name)}</b><br><small>{name}</small></td><td>{cells}</td></tr>")
html = f"""<!doctype html><html lang="ko"><meta charset="utf-8"><title>효과음 고르기</title>
<style>body{{font-family:'Malgun Gothic',sans-serif;margin:20px;background:#f6f3ec}}table{{border-collapse:collapse}}
td{{border-bottom:1px solid #ddd;padding:6px 10px;vertical-align:middle}}label{{display:inline-flex;align-items:center;gap:4px;margin-right:14px}}
audio{{height:28px;width:200px}}textarea{{width:100%;height:120px}}</style>
<h2>효과음 고르기 (기본은 모두 1번)</h2><p>들어 보고 가장 나은 번호를 고르세요. "다 별로"는 다시 뽑습니다. 다 고르면 맨 아래 글을 복사해 채팅에 붙여 주세요.</p>
<table>{''.join(rows)}</table><h3>고른 것</h3><textarea id="out" readonly></textarea>
<script>function upd(){{const o=[];document.querySelectorAll('tr').forEach(t=>{{const c=t.querySelector('input:checked');if(c&&c.value!=='1')o.push(c.name+' '+(c.value==='0'?'다시':c.value));}});
document.getElementById('out').value=o.length?'효과음 고름: '+o.join(', ')+' (나머지 1번)':'효과음 고름: 모두 1번';}}
document.addEventListener('change',upd);upd();</script></html>"""
open(os.path.join(ROOT, "art", "sound", "미리듣기.html"), "w", encoding="utf-8").write(html)
print("art/sound/미리듣기.html")
