extends RefCounted
## 9장의 이야기 진행(혼자 남은 회사원). 새 구역은 없고 지나온 마을을 다시 돈다.
##
## 단계: c9_inn(8장 끝 → 여관 「꿀잠」 9-1)
##       → c9_town(9-2 혼자 걷는 마을: 여관 주인·상인·뚝딱·동동, 동동에게 나무 검)
##       → c9_well(9-3 저녁 우물가의 촌장, 연명 민원서 시작)
##       → c9_chulsu(9-4 마을 동쪽 길에서 철수)
##       → c9_gather(9-5·9-6 봉구·미나리·나나·돌쇠 차례 자유, 넷을 찾으면 네벨 나루터의 꾸벅과 뭉게)
##       → c9_plaza(9-7 엘름하임 광장, 보스 넷이 찾아옴)
##       → c9_end(9-8 넥타이, 9장 끝)
## 표시: t9_<사람>(9-2에서 만남), wood_sword(나무 검), pet9(연명 민원서에 쌓인 줄 번호들), c9_done

const STEPS := ["c9_inn", "c9_town", "c9_well", "c9_chulsu", "c9_gather", "c9_plaza", "c9_end"]
## 9-2에서 만날 사람: 대화창 이름 → 대본 토막 이름
const TOWN := {"여관 주인": "여관 주인", "상인": "상인", "뚝딱": "목수 뚝딱", "꼬마 동동": "꼬마 동동"}
## 9-5·9-6: 동료 id → [이름, 구역, 대본 토막, 할 일에 적는 곳]
const CREW := {
	"bonggu": ["봉구", "north", "봉구", "엘름 평원 북쪽 길"],
	"minari": ["미나리", "morel", "미나리", "모렐 마을 서쪽 입구"],
	"nana": ["나나", "oasis", "나나", "오아시스 동쪽 흙벽"],
	"dolsoe": ["돌쇠", "yetinest", "돌쇠", "설인 둥지 얼음벽"]}
## 연명 민원서에 쌓이는 줄(대본 9-5 차례): 그 줄이 쌓이는 구역
const PETITION_AREA := ["town", "morel", "oasis", "termen", "nebel", "nebel"]


static func step(w: Node) -> String:
	return w.flags.get("step", "")


static func active(w: Node) -> bool:
	return step(w) in STEPS


static func found(w: Node) -> int:
	var n := 0
	for id: String in CREW:
		if w.flags.get(id, false):
			n += 1
	return n


static func petition(w: Node) -> Array:
	return w.flags.get("pet9", [])


static func objective(w: Node) -> String:
	match step(w):
		"c9_inn": return ""
		"c9_town":
			var left: Array = []
			for who: String in TOWN:
				if not w.flags.get("t9_" + who, false):
					left.append(who)
			return "마을 사람들 만나기: " + ", ".join(left)
		"c9_well": return "저녁, 우물가의 촌장"
		"c9_chulsu": return "마을 동쪽 길로 나가 보자"
		"c9_gather":
			var parts: Array = []
			if found(w) < CREW.size():
				for id: String in CREW:
					if not w.flags.get(id, false):
						parts.append("· %s (%s)" % [CREW[id][0], CREW[id][3]])
			else:
				parts.append("· 꾸벅과 뭉게 (네벨 나루터)")
			parts.append("· 연명 민원서 %d / %d" % [petition(w).size(), PETITION_AREA.size()])
			return "\n".join(parts)
		"c9_plaza": return "엘름하임 광장의 촌장에게"
		"c9_end": return "9장 끝" if w.flags.get("c9_done", false) else ""
	return ""


static func targets(w: Node) -> Dictionary:
	match step(w):
		"c9_town":
			var who: Array = []
			for k: String in TOWN:
				if not w.flags.get("t9_" + k, false):
					who.append(k)
			return {"who": who, "area": ["town"]}
		"c9_well": return {"who": ["촌장"], "area": ["town"]}
		"c9_chulsu": return {"who": ["철수"], "area": ["east"]}
		"c9_gather":
			var who: Array = []
			var area: Array = []
			if found(w) < CREW.size():
				for id: String in CREW:
					if not w.flags.get(id, false):
						who.append(CREW[id][0])
						area.append(CREW[id][1])
			else:
				who.append("꾸벅")
				area.append("nebel")
			return {"who": who, "area": area}
		"c9_plaza": return {"who": ["촌장"], "area": ["town"]}
	return {"who": [], "area": []}


## 이야기 때문에 그 구역에 서 있는 사람(흩어진 동료, 찾아온 보스들)
static func extra_npcs(w: Node, area: String) -> Array:
	var out: Array = []
	var s := step(w)
	var spots: Dictionary = w._areas[area].get("spots", {})
	if s == "c9_chulsu" and area == "east":
		out.append({"who": "철수", "pos": Vector2(250, 543), "sheet": "res://art/chulsu/chulsu_02.png", "frame": 96,
			"idle": Vector2i(0, 1), "talk": Vector2i(3, 2), "scene": "9-4", "block": "", "acts": []})
	if s == "c9_gather":
		if area == "north" and not w.flags.get("bonggu", false):
			out.append({"who": "봉구", "pos": Vector2(1000, 900), "sheet": "res://art/bonggu/bonggu_02.png", "frame": 96,
				"idle": Vector2i(0, 1), "talk": Vector2i(3, 2), "scene": "9-6", "block": "", "acts": []})
		if area == "morel" and not w.flags.get("minari", false):
			out.append({"who": "미나리", "pos": spots.get("minari", Vector2(268, 500)), "sheet": "res://art/minari/minari_02.png", "frame": 96,
				"idle": Vector2i(0, 1), "talk": Vector2i(0, 3), "scene": "9-6", "block": "",
				"acts": [{"cells": [Vector2i(3, 2)], "fps": 1, "time": 2.0}]})
			out.append(_boss("버섯 대왕", "shroomking", spots.get("minari", Vector2(268, 500)) + Vector2(110, 50)))
		if area == "oasis" and not w.flags.get("nana", false):
			out.append({"who": "나나", "pos": spots.get("nana", Vector2(1512, 432)), "sheet": "res://art/nana/nana_02.png", "frame": 96,
				"idle": Vector2i(3, 2), "talk": Vector2i(2, 3), "scene": "9-6", "block": "",
				"acts": [{"cells": [Vector2i(0, 3)], "fps": 1, "time": 1.6}]})
			out.append(_boss("모래거북 대왕", "turtle", spots.get("nana", Vector2(1512, 432)) + Vector2(-150, 150)))
		if area == "yetinest" and not w.flags.get("dolsoe", false):
			var wall: Vector2 = spots.get("wall", Vector2(1420, 520))
			out.append({"who": "돌쇠", "pos": wall + Vector2(-140, 120), "sheet": "res://art/dolsoe/dolsoe_02.png", "frame": 96,
				"idle": Vector2i(3, 2), "talk": Vector2i(1, 2), "scene": "9-6", "block": "",
				"acts": [{"cells": [Vector2i(1, 2)], "fps": 1, "time": 1.2}]})
			out.append(_boss("설인 대장", "yeti", wall + Vector2(-250, 180)))
		if area == "nebel" and found(w) >= CREW.size() and not w.flags.get("kkubeok", false):
			out.append({"who": "꾸벅", "pos": spots.get("kkubeok", Vector2(1500, 578)), "sheet": "res://art/kkubeok/kkubeok_02.png", "frame": 96,
				"idle": Vector2i(3, 2), "talk": Vector2i(0, 3), "scene": "9-6", "block": "",
				"acts": [{"cells": [Vector2i(3, 3)], "fps": 1, "time": 1.4}]})
			out.append({"who": "뭉게", "pos": spots.get("kkubeok", Vector2(1500, 578)) + Vector2(70, 6), "sheet": "res://art/npc/villagers_16.png",
				"frame": 96, "idle": Vector2i(2, 2), "talk": Vector2i(2, 2), "scene": "9-6", "block": "", "acts": []})
	# 9-7·9-8: 광장에 찾아온 보스 넷
	if area == "town" and (s == "c9_plaza" and w.flags.get("c9_guests", false) or s == "c9_end"):
		out.append(_boss("버섯 대왕", "shroomking", Vector2(1150, 500)))
		out.append(_boss("모래거북 대왕", "turtle", Vector2(1190, 650)))
		out.append(_boss("설인 대장", "yeti", Vector2(790, 450)))
		out.append(_boss("왕슬라임", "kingslime", Vector2(1060, 700)))
	return out


static func _boss(who: String, kind: String, at: Vector2) -> Dictionary:
	return {"who": who, "pos": at, "sheet": "res://art/monster/%s_01.png" % kind, "frame": 224,
		"idle": Vector2i(0, 0), "talk": Vector2i(0, 0), "scene": "9-7", "block": "", "acts": []}


static func talk(w: Node, who: String) -> Dictionary:
	var s := step(w)
	match s:
		"c9_town":
			if TOWN.has(who) and not w.flags.get("t9_" + who, false):
				return {"scene": "9-2", "block": TOWN[who], "first": true, "then": func() -> void: w.town9_met(who)}
		"c9_well":
			if who == "촌장":
				return {"lines": [], "first": true, "then": func() -> void: pass, "event": "well"}
		"c9_chulsu":
			if who == "철수":
				return {"scene": "9-4", "block": "", "first": true, "then": func() -> void: w.rejoin9("chulsu")}
		"c9_gather":
			for id: String in CREW:
				if who == CREW[id][0] and not w.flags.get(id, false):
					return {"scene": "9-6", "block": CREW[id][2], "first": true, "then": func() -> void: w.rejoin9(id)}
			if who in ["꾸벅", "뭉게"] and found(w) >= CREW.size():
				return {"scene": "9-6", "block": "꾸벅과 뭉게", "first": true, "then": func() -> void: w.rejoin9("kkubeok")}
		"c9_plaza":
			if who == "촌장":
				return {"lines": [], "first": true, "event": "plaza"}
	# 9장 동안 마을 사람들의 짧은 말
	match who:
		"촌장":
			return {"lines": [{"t": "say", "who": who, "text": "밥은 먹었나. 먹었으면 됐네."}]}
		"농부 할머니":
			return {"lines": [{"t": "say", "who": who, "text": "볕이 좋지? 밥 먹고 나오니까 얼굴이 사람 같네."}]}
		"버섯 대왕":
			return {"lines": [{"t": "say", "who": who, "text": "우리도 민원 넣을 거야. 줄은 설 줄 알아."}]}
		"모래거북 대왕":
			return {"lines": [{"t": "say", "who": who, "text": "기다리는 건… 잘한다… 천천히… 가자…"}]}
		"설인 대장":
			return {"lines": [{"t": "say", "who": who, "text": "왜인지… 써라… 다음에는…"}]}
		"왕슬라임":
			return {"lines": [{"t": "stage", "text": "왕슬라임이 통 튀어 오른다. 끈적한 자국이 남는다. 젤리 날인이다."}]}
	if who == "뱃사공 노젓개":
		return w.Story6.talk(w, who)        # 네벨·대기소 기슭 배편은 6장 말 그대로
	return {}


static func set_step(w: Node, s: String) -> void:
	w.flags["step"] = s
	w.refresh_cast()
