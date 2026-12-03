extends RefCounted
## 3장의 이야기 진행(말라 가는 오아시스). story2.gd와 같은 꼴.
##
## 단계: c3_case(수사 셋 + 나나) → c3_ruin(족장에게 보고, 모래점 할멈이 유적을 알려 줌, 마을 의뢰 열림)
##       → c3_boss(냥라오를 쓰러뜨리고 족장 의뢰를 받음) → c3_end(거북 뒤 3-6·3-7·3-8)
## 표시: clue3_할멈·clue3_낙타·clue3_여관, nana_q·nana(합류), stamp_oasis, boss_catboss, boss_turtle

const STEPS := ["c3_arrive", "c3_case", "c3_ruin", "c3_boss", "c3_end"]
const ARRIVE_SPLIT := 9      ## 3-1에서 이 줄부터가 족장(물가에서 깊이를 재는 노인). 앞은 도착하며 저절로 나오는 일행 대사
const CLUES := {"모래점 할멈": "clue3_seer", "낙타 터벅이": "clue3_camel", "천막 여관 주인": "clue3_inn"}
const CACTI := 8

## 나나가 돌진 찌르기를 가르쳐 준다(대본에 없는 새 대사. 3-2의 "도적의 눈"과 이어짐).
const TEACH_THRUST := [
	{"t": "say", "who": "나나", "text": "너, 칼을 휘두르기 전에 꼭 한 번 멈추더라. 결재 도장 찍기 전처럼."},
	{"t": "say", "who": "나", "text": "확인하는 습관입니다."},
	{"t": "say", "who": "나나", "text": "확인하다가 다 놓쳐. 도적은 보는 순간 이미 손이 가 있어."},
	{"t": "stage", "text": "나나가 낮게 웅크렸다가 한달음에 앞으로 미끄러진다. 지나간 자리에 모래가 늦게 날린다."},
	{"t": "say", "who": "나나", "text": "몸을 낮추고, 한 번에. 뛰는 동안은 아무도 못 잡아."},
	{"t": "say", "who": "나", "text": "결재 없이 바로 집행이군요."},
	{"t": "say", "who": "나나", "text": "그거야. 너도 할 줄 아네."},
]


static func step(w: Node) -> String:
	return w.flags.get("step", "")


static func active(w: Node) -> bool:
	return step(w) in STEPS


static func clues(w: Node) -> int:
	var n := 0
	for k: String in CLUES.values():
		if w.flags.get(k, false):
			n += 1
	return n


static func cacti(w: Node) -> int:
	return int(w.kills.get("cactus", 0)) - int(w.flags.get("cactus_base", 0))


static func objective(w: Node) -> String:
	match step(w):
		"c3_arrive": return "물가에서 깊이를 재는 노인에게 가 보자"
		"c3_case":
			var parts: Array = []
			parts.append("· 본 것 묻기 %d/3 (할멈·터벅이·여관)" % clues(w) if clues(w) < 3 else "· 족장에게 보고하자")
			if not w.flags.get("nana", false):
				if w.flags.get("nana_q", false):
					parts.append("· 따끔선인장 %d/%d (나나)" % [min(cacti(w), CACTI), CACTI] if cacti(w) < CACTI else "· 나나에게 돌아가자")
				else:
					parts.append("· 마을 동쪽 흙담 위의 소녀")
			if parts.size() == 1:
				return String(parts[0]).substr(2)
			return "\n".join(parts)
		"c3_ruin":
			if not w.flags.get("nana", false):
				return "나나와 함께 가자"
			if not w.flags.get("ruin_told", false):
				return "모래점 할멈에게 가 보자"
			return "북동쪽 모래 유적의 냥라오"
		"c3_boss": return "족장에게 가 보자" if not w.flags.get("turtle_told", false) else "남동쪽 모래 언덕의 모래거북 대왕"
		"c3_end": return "모래점 할멈에게 인사하고 가자" if not w.flags.get("c3_done", false) else "3장 끝"
	return ""


static func targets(w: Node) -> Dictionary:
	var who: Array = []
	match step(w):
		"c3_arrive": return {"who": ["족장 꼬불수염"], "area": ["oasis"]}
		"c3_case":
			for k: String in CLUES:
				if not w.flags.get(CLUES[k], false):
					who.append(k)
			if clues(w) >= 3:
				who.append("족장 꼬불수염")
			if not w.flags.get("nana", false) and (not w.flags.get("nana_q", false) or cacti(w) >= CACTI):
				who.append("나나")
			var area: Array = ["oasis"]
			if w.flags.get("nana_q", false) and not w.flags.get("nana", false) and cacti(w) < CACTI:
				area.append("dunes")
			return {"who": who, "area": area}
		"c3_ruin":
			if not w.flags.get("ruin_told", false):
				return {"who": ["모래점 할멈"], "area": ["oasis"]}
			return {"who": [], "area": ["ruin"]}
		"c3_boss":
			if not w.flags.get("turtle_told", false):
				return {"who": ["족장 꼬불수염"], "area": ["oasis"]}
			return {"who": [], "area": ["turtlenest"]}
		"c3_end":
			if not w.flags.get("c3_done", false):
				return {"who": ["모래점 할멈"], "area": ["oasis"]}
	return {"who": [], "area": []}


## 이야기 때문에 그 구역에 있는 사람(합류 전의 나나)
static func extra_npcs(w: Node, area: String) -> Array:
	var out: Array = []
	if area != "oasis" or w.flags.get("nana", false):
		return out
	var spots: Dictionary = w._areas["oasis"].get("spots", {})
	out.append({"who": "나나", "pos": spots.get("nana", Vector2(1560, 560)), "sheet": "res://art/nana/nana_02.png", "frame": 96,
		"idle": Vector2i(3, 2), "talk": Vector2i(2, 3), "scene": "3-2", "block": "",
		"acts": [{"cells": [Vector2i(0, 3)], "fps": 1, "time": 1.6}]})
	return out


static func talk(w: Node, who: String) -> Dictionary:
	var s := step(w)
	match who:
		"족장 꼬불수염":
			if s == "c3_arrive":
				return {"lines": w.scene_lines("3-1").slice(ARRIVE_SPLIT), "first": true, "then": func() -> void: set_step(w, "c3_case")}
			if s == "c3_case":
				if clues(w) >= 3:
					return {"scene": "3-3", "block": "족장에게 보고", "first": true, "then": func() -> void: set_step(w, "c3_ruin")}
				return {"lines": [{"t": "say", "who": who, "text": "모래점 할멈, 낙타 터벅이, 천막 여관 주인한테 무슨 일인지 물어봐 주게."}], "first": true}
			if s == "c3_ruin":
				return {"lines": [{"t": "say", "who": who, "text": "그 녀석을 혼내려면 준비를 단단히 해야 하네. 먼저 마을 사람들 부탁을 들어주며 힘을 기르게."}]}
			if s == "c3_boss" and not w.flags.get("turtle_told", false):
				return {"scene": "3-5", "block": "족장 (의뢰 받기)", "first": true, "then": func() -> void:
					w.flags["turtle_told"] = true
					w._save()}
			if s == "c3_boss":
				return {"lines": [{"t": "say", "who": who, "text": "모래거북 대왕은 남동쪽 모래 언덕 둥지에 있네."}]}
			if s == "c3_end":
				return {"scene": "3-8", "block": "족장"}
		"모래점 할멈", "낙타 터벅이", "천막 여관 주인":
			if s == "c3_case" and not w.flags.get(CLUES[who], false):
				return {"scene": "3-3", "block": who, "first": true, "then": func() -> void:
					w.flags[CLUES[who]] = true
					w._save()}
			if who == "모래점 할멈" and s == "c3_ruin" and w.flags.get("nana", false) and not w.flags.get("ruin_told", false):
				return {"scene": "3-4", "block": "모래점 할멈 (의뢰 받기)", "first": true, "then": func() -> void:
					w.flags["ruin_told"] = true
					w._save()}
			if who == "모래점 할멈" and s == "c3_end" and not w.flags.get("c3_done", false):
				return {"scene": "3-8", "block": "모래점 할멈", "first": true, "then": func() -> void: w.chapter3_end()}
			if who == "낙타 터벅이" and s == "c3_end":
				return {"lines": [{"t": "say", "who": who, "text": "…우물우물. 이번엔 예의 바르게 마시네."}]}
		"나나":
			if w.flags.get("nana", false):
				return {}
			if not w.flags.get("nana_q", false):
				return {"scene": "3-2", "block": "", "first": true, "then": func() -> void:
					w.flags["nana_q"] = true
					w.flags["cactus_base"] = int(w.kills.get("cactus", 0))
					w._save()}
			if cacti(w) >= CACTI:
				return {"scene": "3-2", "block": "끝", "first": true, "then": func() -> void:
					w.flags["nana"] = true
					w.refresh_cast()
					w.after_join("nana")}
			return {"scene": "3-2", "block": "진행 중", "first": true}
		"사막 꼬마":
			return {"lines": [{"t": "say", "who": "사막 꼬마", "text": "오아시스 물이 자꾸 줄어요. 거북이가 다 마신대요!"}]}
	return {}


static func set_step(w: Node, s: String) -> void:
	w.flags["step"] = s
	w.refresh_cast()
