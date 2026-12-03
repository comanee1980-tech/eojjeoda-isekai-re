extends RefCounted
## 12장의 이야기 진행(퇴근). 국장실 → 문서고 맨 안쪽 문 앞(archive12) 한 곳.
##
## 단계: c12_stamp(12-1 처리 완료) → c12_farewell(12-2 국장이 먼저 문을 지남)
##       → c12_desk(12-3 주인공 창구: 줄 넷 + 구 반장, 동료 일곱은 골라서)
##       → c12_last(12-3 마지막 한 장, 12-4 고르기) → c12_ending(12-5·12-6) → c12_end(+c12_done)
## 표시: q12_<줄 선 사람>(처리함), t12_<동료 id>(문 앞에서 이야기함), c12_door(비상구가 드러남),
##       c12_gone(국장이 떠남), ending("a" 돌아간다 · "b" 남는다 · "c" 출퇴근)

const Story7 := preload("res://world/story7.gd")
const STEPS := ["c12_stamp", "c12_farewell", "c12_desk", "c12_last", "c12_ending", "c12_end"]
const DOOR := Vector2(1676, 975)            ## 비상구 철문(11장 붉은 막 자리)
const MYDESK := Vector2(1480, 985)          ## 주인공 창구(책상 조각)
const START := Vector2(1540, 1000)
## 줄(대본 토막 이름 → [자리, 판, 칸])
const QUEUE := {
	"황 사장": [Vector2(1390, 1000), 17, Vector2i(0, 2)],
	"한결": [Vector2(1320, 1005), 18, Vector2i(0, 0)],
	"택배 기사": [Vector2(1250, 1000), 18, Vector2i(0, 2)],
	"꼬마 동동": [Vector2(1240, 960), -1, Vector2i(0, 0)],
}
const FIRST := ["황 사장", "택배 기사", "한결", "꼬마 동동"]
const LAST := "구 반장"
const LAST_AT := Vector2(1390, 1000)
## 동료(id → [이름, 자리, 그림판]) — 11장 창구 자리 그대로
const MATES := {
	"chulsu": ["철수", Vector2(480, 300), "res://art/chulsu/chulsu_02.png"],
	"bonggu": ["봉구", Vector2(780, 700), "res://art/bonggu/bonggu_02.png"],
	"minari": ["미나리", Vector2(420, 580), "res://art/minari/minari_02.png"],
	"nana": ["나나", Vector2(360, 900), "res://art/nana/nana_02.png"],
	"dolsoe": ["돌쇠", Vector2(1290, 820), "res://art/dolsoe/dolsoe_02.png"],
	"kkubeok": ["꾸벅", Vector2(1100, 700), "res://art/kkubeok/kkubeok_02.png"],
	"lulu": ["루루", Vector2(1440, 580), "res://art/lulu/lulu_02.png"]}
const ORDER := ["chulsu", "bonggu", "minari", "nana", "dolsoe", "kkubeok", "lulu"]


static func step(w: Node) -> String:
	return w.flags.get("step", "")


static func active(w: Node) -> bool:
	return step(w) in STEPS


static func first_done(w: Node) -> int:
	var n := 0
	for who: String in FIRST:
		if w.flags.get("q12_" + who, false):
			n += 1
	return n


static func queue_done(w: Node) -> bool:
	return first_done(w) >= FIRST.size() and w.flags.get("q12_" + LAST, false)


static func talked(w: Node) -> int:
	var n := 0
	for id: String in ORDER:
		if w.flags.get("t12_" + id, false):
			n += 1
	return n


static func objective(w: Node) -> String:
	match step(w):
		"c12_desk":
			var t := "동료와 이야기 %d / 7 (골라서)" % talked(w)
			if first_done(w) < FIRST.size():
				return "창구 앞 줄 처리 %d / %d\n%s" % [first_done(w), FIRST.size() + 1, t]
			if not w.flags.get("q12_" + LAST, false):
				return "맨 끝 차례: 구 반장\n%s" % t
			return "내 창구로 돌아가 마지막 한 장\n%s" % t
		"c12_end": return "엔딩을 봤다" if w.flags.get("c12_done", false) else ""
	return ""


static func targets(w: Node) -> Dictionary:
	if step(w) != "c12_desk":
		return {"who": [], "area": []}
	var who: Array = []
	for q: String in FIRST:
		if not w.flags.get("q12_" + q, false):
			who.append(q)
	if who.is_empty() and not w.flags.get("q12_" + LAST, false):
		who.append(LAST)
	if who.is_empty():
		who.append("내 창구")
	return {"who": who, "area": ["archive12"]}


static func _v(n: int) -> String:
	return "res://art/npc/villagers_%02d.png" % n


static func _npc(who: String, at: Vector2, sheet: String, frame: int, idle: Vector2i, talk: Vector2i) -> Dictionary:
	return {"who": who, "pos": at, "sheet": sheet, "frame": frame, "idle": idle, "talk": talk, "scene": "", "block": "", "acts": []}


## 이야기 때문에 서 있는 사람
static func extra_npcs(w: Node, area: String) -> Array:
	var out: Array = []
	var s := step(w)
	if area != "archive12" or not s in ["c12_stamp", "c12_farewell", "c12_desk", "c12_last", "c12_ending"]:
		return out
	# 동료 일곱: 창구마다 선다
	for id: String in ORDER:
		var m: Array = MATES[id]
		out.append(_npc(m[0], m[1], m[2], 96, Vector2i(0, 1), Vector2i(0, 1)))
	if s in ["c12_stamp", "c12_farewell"] and not w.flags.get("c12_gone", false):
		out.append(_npc("국장", DOOR + Vector2(-90, 20), "res://art/gukjang/gukjang_01.png", 96, Vector2i(0, 0), Vector2i(0, 0)))
	if s == "c12_farewell":
		out.append(_npc("촌장", Vector2(1330, 1005), _v(1), 96, Vector2i(0, 0), Vector2i(1, 0)))
		out.append(_npc("등대지기 할멈", Vector2(1390, 1000), _v(14), 96, Vector2i(0, 2), Vector2i(1, 2)))
		out.append(_npc("뱃사공 노젓개", Vector2(1260, 1000), _v(14), 96, Vector2i(0, 1), Vector2i(1, 0)))
		out.append({"who": "설인 대장", "pos": Vector2(1230, 955), "sheet": "res://art/monster/yeti_01.png", "frame": 224,
			"idle": Vector2i(0, 0), "talk": Vector2i(0, 0), "scene": "", "block": "", "acts": []})
	if s in ["c12_desk", "c12_last", "c12_ending"]:
		out.append(_npc("내 창구", MYDESK, "res://art/prop/mydesk12.png", 130, Vector2i(0, 0), Vector2i(0, 0)))
		for q: String in FIRST:
			if w.flags.get("q12_" + q, false) and q in ["한결", "택배 기사"]:
				continue                      # 전출: 문을 지나갔다
			var d: Array = QUEUE[q]
			if d[1] < 0:
				out.append(_npc(q, d[0], "res://art/npc/dongdong_01.png", 64, Vector2i(0, 0), Vector2i(1, 0)))
			else:
				out.append(_npc(q, d[0] + (Vector2(0, -60) if w.flags.get("q12_" + q, false) else Vector2.ZERO), _v(d[1]), 96, d[2], d[2] + Vector2i(1, 0)))
		out.append(_npc("촌장", Vector2(1200, 945), _v(1), 96, Vector2i(0, 0), Vector2i(1, 0)))
		if first_done(w) >= FIRST.size():
			out.append(_npc(LAST, LAST_AT + Vector2(-30, 0), _v(17), 96, Vector2i(0, 0), Vector2i(1, 0)))
	return out


## 그 동료의 대본 줄("동료와 한 명씩" 안에서 이름 머리줄부터 다음 머리줄 앞까지)
static func mate_lines(w: Node, name: String) -> Array:
	var out: Array = []
	var on := false
	for l: Dictionary in w.find_block("12-3", "동료와 한 명씩"):
		if l["t"] == "choice":
			if on:
				break
			on = String(l["text"]) == name
			continue
		if on:
			out.append(l)
	return out


static func talk(w: Node, who: String) -> Dictionary:
	var s := step(w)
	if s == "c12_desk":
		if who in FIRST:
			if w.flags.get("q12_" + who, false):
				return {"lines": [{"t": "say", "who": who, "text": {"황 사장": "가보로 걸어 놓을 거예요!", "꼬마 동동": "볼펜 어떻게 잡아?"}.get(who, "다녀오겠습니다.")}]}
			return {"lines": w.find_block("12-3", who), "first": true, "then": func() -> void: w.queue12_done(who)}
		if who == LAST:
			if w.flags.get("q12_" + LAST, false):
				return {"lines": [{"t": "say", "who": who, "text": "안내소 간판은 내가 쓰겠네."}]}
			return {"lines": w.find_block("12-3", LAST), "first": true, "then": func() -> void: w.queue12_done(LAST)}
		if who == "촌장":
			return {"lines": [{"t": "say", "who": who, "text": "내 차례는 맨 끝 뒤일세. 동동이 것부터 봐 주게."}]}
		for id: String in ORDER:
			if who == MATES[id][0]:
				if w.flags.get("t12_" + id, false):
					return {"lines": [{"t": "say", "who": who, "text": ["문 앞에 있을게.", "다 읽으면 불러.", "천천히 해."][randi() % 3]}]}
				return {"lines": mate_lines(w, who), "first": true, "then": func() -> void: w.mate12_done(id)}
		if who == "내 창구":
			if not queue_done(w):
				return {"lines": [{"t": "say", "who": "나", "text": "(줄이 아직 남았다. 앞사람들을 다 읽고 가자.)"}]}
			return {"lines": [{"t": "say", "who": "나", "text": "(줄이 끝났다. 창구에 한 장이 남았다.)"}], "first": true, "then": func() -> void: w.last12()}
	return Story7.talk(w, who)


static func set_step(w: Node, s: String) -> void:
	w.flags["step"] = s
	w.refresh_cast()
