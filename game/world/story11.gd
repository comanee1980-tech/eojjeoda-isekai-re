extends RefCounted
## 11장의 이야기 진행(도장 전쟁). 왕도 밤 → 민원동 → 문서고(민원 처리) → 국장실.
##
## 단계: c11_line(10장 끝 → 관리국 정문 앞 줄 11-1)
##       → c11_gate(11-2: 정문의 모래거북 → 민원동 얼음벽·도장 비 → 승강기 앞 스테이플·인주)
##       → c11_desk(11-3: 문서고 빈 창구 일곱에 동료가 앉음, 창구마다 들러 처리 → 가운데 책상)
##       → c11_mungge(11-4) → c11_boss1(11-5 국장 1단계) → c11_boss2(11-6 기각, 궁극기 잇기)
##       → c11_drawer(11-7) → c11_end(11-8, 11장 끝)
## 표시: c11_turtle·c11_yeti·c11_hallway(본청 돌파 장면을 봄), d11_<id>(그 창구를 처리함), c11_done

const Story7 := preload("res://world/story7.gd")
const STEPS := ["c11_line", "c11_gate", "c11_desk", "c11_mungge", "c11_boss1", "c11_boss2", "c11_drawer", "c11_end"]
const NIGHT := ["capital", "hall", "archive11"]
## 11-3 창구: 동료 id → [이름, 창구 이름, 자리, 그림판, 서기 칸]
const DESKS := {
	"chulsu": ["철수", "자격 심사 창구", Vector2(480, 300), "res://art/chulsu/chulsu_02.png", Vector2i(0, 1)],
	"minari": ["미나리", "구호 창구", Vector2(420, 580), "res://art/minari/minari_02.png", Vector2i(0, 1)],
	"bonggu": ["봉구", "우편 창구", Vector2(780, 700), "res://art/bonggu/bonggu_02.png", Vector2i(0, 1)],
	"nana": ["나나", "분실물 창구", Vector2(360, 900), "res://art/nana/nana_02.png", Vector2i(0, 1)],
	"dolsoe": ["돌쇠", "보호 요청 창구", Vector2(1290, 820), "res://art/dolsoe/dolsoe_02.png", Vector2i(0, 1)],
	"kkubeok": ["꾸벅", "소환 신청 창구", Vector2(1590, 300), "res://art/kkubeok/kkubeok_02.png", Vector2i(0, 1)],
	"lulu": ["루루", "대기실", Vector2(1440, 580), "res://art/lulu/lulu_02.png", Vector2i(0, 1)]}
const CENTER := Vector2(930, 700)          ## 가운데 책상(주인공)
const ORDER := ["chulsu", "minari", "bonggu", "nana", "dolsoe", "kkubeok", "lulu"]


static func step(w: Node) -> String:
	return w.flags.get("step", "")


static func active(w: Node) -> bool:
	return step(w) in STEPS


static func done_desks(w: Node) -> int:
	var n := 0
	for id: String in ORDER:
		if w.flags.get("d11_" + id, false):
			n += 1
	return n


static func objective(w: Node) -> String:
	match step(w):
		"c11_line": return ""
		"c11_gate":
			if w.area_id == "capital":
				return "관리국 정문으로"
			if w.area_id == "hall":
				return "얼음벽 구멍을 지나 승강기로\n(붉은 원에 떨어지는 반려 도장을 피하자)"
			return "관리국 민원동"
		"c11_desk":
			if done_desks(w) < ORDER.size():
				return "창구를 돌며 민원 처리 %d / %d" % [done_desks(w), ORDER.size()]
			return "가운데 책상에서 전부 읽는다"
		"c11_mungge": return ""
		"c11_boss1": return "국장"
		"c11_boss2", "c11_drawer": return ""
		"c11_end": return "11장 끝" if w.flags.get("c11_done", false) else ""
	return ""


static func targets(w: Node) -> Dictionary:
	match step(w):
		"c11_gate": return {"who": ["창구 대리 스테이플", "검문소장 인주"], "area": ["hall"]}
		"c11_desk":
			var who: Array = []
			for id: String in ORDER:
				if not w.flags.get("d11_" + id, false):
					who.append(DESKS[id][0])
			if who.is_empty():
				who.append("가운데 책상")
			return {"who": who, "area": ["archive11"]}
		"c11_boss1": return {"who": [], "area": ["office11"]}
	return {"who": [], "area": []}


static func _boss(who: String, kind: String, at: Vector2) -> Dictionary:
	return {"who": who, "pos": at, "sheet": "res://art/monster/%s_01.png" % kind, "frame": 224,
		"idle": Vector2i(0, 0), "talk": Vector2i(0, 0), "scene": "", "block": "", "acts": []}


static func _v(n: int) -> String:
	return "res://art/npc/villagers_%02d.png" % n


## 이야기 때문에 서 있는 사람
static func extra_npcs(w: Node, area: String) -> Array:
	var out: Array = []
	var s := step(w)
	if area == "capital" and s in ["c11_line", "c11_gate"]:
		# 관리국 정문 앞 줄(번호순). 17: 구 반장·황 사장, 18: 한결·택배 기사, 19: 넥타이·작업복·앞치마
		out.append({"who": "황 사장", "pos": Vector2(1525, 700), "sheet": _v(17), "frame": 96, "idle": Vector2i(0, 2), "talk": Vector2i(1, 2), "scene": "", "block": "", "acts": []})
		out.append({"who": "구 반장", "pos": Vector2(1450, 715), "sheet": _v(17), "frame": 96, "idle": Vector2i(0, 0), "talk": Vector2i(1, 0), "scene": "", "block": "", "acts": []})
		out.append({"who": "한결", "pos": Vector2(1600, 715), "sheet": _v(18), "frame": 96, "idle": Vector2i(0, 0), "talk": Vector2i(1, 0), "scene": "", "block": "", "acts": []})
		out.append({"who": "택배 기사", "pos": Vector2(1670, 735), "sheet": _v(18), "frame": 96, "idle": Vector2i(0, 2), "talk": Vector2i(1, 2), "scene": "", "block": "", "acts": []})
		out.append({"who": "넥타이 맨 남자", "pos": Vector2(1380, 745), "sheet": _v(19), "frame": 96, "idle": Vector2i(0, 0), "talk": Vector2i(1, 0), "scene": "", "block": "", "acts": []})
		out.append({"who": "작업복 입은 여자", "pos": Vector2(1320, 770), "sheet": _v(19), "frame": 96, "idle": Vector2i(0, 1), "talk": Vector2i(1, 1), "scene": "", "block": "", "acts": []})
		out.append({"who": "앞치마 두른 노인", "pos": Vector2(1260, 790), "sheet": _v(19), "frame": 96, "idle": Vector2i(0, 2), "talk": Vector2i(1, 2), "scene": "", "block": "", "acts": []})
		if s == "c11_gate":
			out.append(_boss("모래거북 대왕", "turtle", Vector2(1525, 560)))
	if area == "hall" and s == "c11_gate":
		out.append(_boss("설인 대장", "yeti", Vector2(700, 990)))
		out.append(_boss("버섯 대왕", "shroomking", Vector2(760, 640)))
		out.append(_boss("왕슬라임", "kingslime", Vector2(1180, 450)))
		out.append({"who": "창구 대리 스테이플", "pos": Vector2(660, 300), "sheet": "res://art/staple/staple_01.png", "frame": 224,
			"idle": Vector2i(0, 0), "talk": Vector2i(0, 0), "scene": "", "block": "", "acts": []})
		out.append({"who": "검문소장 인주", "pos": Vector2(1260, 300), "sheet": "res://art/injoo/injoo_01.png", "frame": 224,
			"idle": Vector2i(0, 0), "talk": Vector2i(0, 0), "scene": "", "block": "", "acts": []})
	if area == "archive11" and s == "c11_desk":
		for id: String in ORDER:
			var d: Array = DESKS[id]
			out.append({"who": d[0], "pos": d[2], "sheet": d[3], "frame": 96, "idle": d[4], "talk": d[4], "scene": "", "block": "", "acts": []})
		out.append({"who": "개구리 우체부", "pos": DESKS["bonggu"][2] + Vector2(60, 10), "sheet": _v(15), "frame": 96, "idle": Vector2i(0, 0), "talk": Vector2i(1, 0), "scene": "", "block": "", "acts": []})
		out.append({"who": "빵집 주인", "pos": DESKS["dolsoe"][2] + Vector2(-70, 20), "sheet": _v(21), "frame": 96, "idle": Vector2i(0, 2), "talk": Vector2i(1, 2), "scene": "", "block": "", "acts": []})
		out.append({"who": "황 사장", "pos": CENTER + Vector2(-80, 40), "sheet": _v(17), "frame": 96, "idle": Vector2i(0, 2), "talk": Vector2i(1, 2), "scene": "", "block": "", "acts": []})
		out.append({"who": "한결", "pos": CENTER + Vector2(90, 40), "sheet": _v(18), "frame": 96, "idle": Vector2i(0, 0), "talk": Vector2i(1, 0), "scene": "", "block": "", "acts": []})
		out.append({"who": "택배 기사", "pos": Vector2(250, 300), "sheet": _v(18), "frame": 96, "idle": Vector2i(0, 2), "talk": Vector2i(1, 2), "scene": "", "block": "", "acts": []})
		out.append({"who": "가운데 책상", "pos": CENTER, "sheet": "res://art/prop/desk11.png", "frame": 140, "idle": Vector2i(0, 0), "talk": Vector2i(0, 0), "scene": "", "block": "", "acts": []})
	return out


static func talk(w: Node, who: String) -> Dictionary:
	var s := step(w)
	if s == "c11_gate" and who in ["창구 대리 스테이플", "검문소장 인주"]:
		return {"lines": w.find_block("11-2", "승강기 앞"), "first": true, "then": func() -> void: w.lift11()}
	if s == "c11_desk":
		for id: String in ORDER:
			if who == DESKS[id][0]:
				if w.flags.get("d11_" + id, false):
					return {"lines": [{"t": "say", "who": who, "text": ["다음 거!", "아직 산더미야.", "계속한다."][randi() % 3]}]}
				return {"lines": w.desk11_lines(id), "first": true, "then": func() -> void: w.desk11_done(id)}
		if who == "가운데 책상":
			if done_desks(w) < ORDER.size():
				return {"lines": [{"t": "say", "who": "나", "text": "(아직 창구가 남았다. 다 돌고 와서 읽자.)"}]}
			return {"lines": w.find_block("11-3", "주인공: 가운데 책상"), "first": true, "then": func() -> void: w.center11_done()}
		if who == "개구리 우체부":
			return {"lines": [{"t": "say", "who": who, "text": "개굴! 다녀오겠습니다!"}]}
		if who == "빵집 주인":
			return {"lines": [{"t": "say", "who": who, "text": "어머니… 처리됐어요."}]}
	if s in ["c11_line", "c11_gate", "c11_desk"]:
		match who:
			"황 사장": return {"lines": [{"t": "say", "who": who, "text": "새 솥뚜껑이에요. 이번엔 안 찌그러뜨릴 거예요!"}]}
			"구 반장": return {"lines": [{"t": "say", "who": who, "text": "번호순으로. 그래도 줄은 섰네."}]}
			"한결": return {"lines": [{"t": "say", "who": who, "text": "저 아무나 아니에요. 적어 놨어요."}]}
			"택배 기사": return {"lines": [{"t": "say", "who": who, "text": "앞에서 길 터 드릴게요!"}]}
	return Story7.talk(w, who)


static func set_step(w: Node, s: String) -> void:
	w.flags["step"] = s
	w.refresh_cast()
