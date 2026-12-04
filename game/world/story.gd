extends RefCounted
## 1장의 이야기 진행. 지금 어느 단계인지(flags["step"])에 따라
## 누구에게 말을 걸면 대본의 어느 토막이 나오고 그다음 무엇이 바뀌는지를 정한다.

## 단계 순서
const STEPS := ["hello", "greet", "chulsu", "slime", "bonggu", "rat",
	"bridge1", "bridge2", "bridge3", "bridge4", "boss", "jelly", "depart", "end",
	"c2_case", "c2_hunt", "c2_boss", "c2_fest", "c2_end",      # 2장은 story2.gd
	"c3_arrive", "c3_case", "c3_ruin", "c3_boss", "c3_end",    # 3장은 story3.gd
	"c4_road", "c4_arrive", "c4_case", "c4_cave", "c4_boss", "c4_end",    # 4장은 story4.gd
	"c5_road", "c5_arrive", "c5_case", "c5_temple", "c5_boss", "c5_end",   # 5장은 story5.gd
	"c6_road", "c6_town", "c6_night", "c6_highway", "c6_end",              # 6장은 story6.gd
	"c7_road", "c7_hall", "c7_exam", "c7_boss", "c7_end",                 # 7장은 story7.gd
	"c8_archive", "c8_office", "c8_end",                                   # 8장은 story8.gd
	"c9_inn", "c9_town", "c9_well", "c9_chulsu", "c9_gather", "c9_plaza", "c9_end",
	"c10_sneak", "c10_hall", "c10_room", "c10_boss", "c10_sign", "c10_king", "c10_end",
	"c11_line", "c11_gate", "c11_desk", "c11_mungge", "c11_boss1", "c11_boss2", "c11_drawer", "c11_end",
	"c12_stamp", "c12_farewell", "c12_desk", "c12_last", "c12_ending", "c12_end"]    # 9장은 story9.gd
const Story2 := preload("res://world/story2.gd")
const Story3 := preload("res://world/story3.gd")
const Story4 := preload("res://world/story4.gd")
const Story5 := preload("res://world/story5.gd")
const Story6 := preload("res://world/story6.gd")
const Story7 := preload("res://world/story7.gd")
const Story8 := preload("res://world/story8.gd")
const Story9 := preload("res://world/story9.gd")
const Story10 := preload("res://world/story10.gd")
const Story11 := preload("res://world/story11.gd")
const Story12 := preload("res://world/story12.gd")
const GREET := ["여관 주인", "상인", "농부 할머니"]
const SLIMES := 5
const RATS := 8


## 철수가 회전 베기를 가르쳐 준다(대본에 없는 새 대사. 7-4 "실기는 아홉 번 다 합격"의 예고).
const TEACH_SPIN := [
	{"t": "say", "who": "철수", "text": "너, 칼을 그냥 막 휘두르더라."},
	{"t": "say", "who": "나", "text": "회사에서 칼 쓸 일은 없었습니다."},
	{"t": "say", "who": "철수", "text": "잘 봐. 용사 시험 실기 첫 과목."},
	{"t": "stage", "text": "철수가 제자리에서 한 바퀴 돈다. 두 바퀴 돈다. 세 바퀴째에 냄비 투구가 날아간다."},
	{"t": "say", "who": "철수", "text": "…어지러워."},
	{"t": "say", "who": "나", "text": "한 바퀴면 충분해 보입니다."},
	{"t": "say", "who": "철수", "text": "맞아. 한 바퀴. 실기는 아홉 번 다 붙었다니까."},
]


static func step(w: Node) -> String:
	return w.flags.get("step", "hello")


static func at_least(w: Node, s: String) -> bool:
	var cur := step(w)
	return cur == "free" or STEPS.find(cur) >= STEPS.find(s)


static func count(w: Node, kind: String) -> int:
	return int(w.kills.get(kind, 0)) - int(w.flags.get(kind + "_base", 0))


## 화면 오른쪽 위에 띄우는 지금 할 일
static func objective(w: Node) -> String:
	if Story2.active(w):
		return Story2.objective(w)
	if Story3.active(w):
		return Story3.objective(w)
	if Story4.active(w):
		return Story4.objective(w)
	if Story5.active(w):
		return Story5.objective(w)
	if Story6.active(w):
		return Story6.objective(w)
	if Story7.active(w):
		return Story7.objective(w)
	if Story8.active(w):
		return Story8.objective(w)
	if Story9.active(w):
		return Story9.objective(w)
	if Story10.active(w):
		return Story10.objective(w)
	if Story11.active(w):
		return Story11.objective(w)
	if Story12.active(w):
		return Story12.objective(w)
	match step(w):
		"hello": return "촌장에게 말을 걸자"
		"greet":
			var left: Array = []
			for g: String in GREET:
				if not w.flags.get("greet_" + g, false):
					left.append(g)
			return "마을 사람들과 인사하기: " + ", ".join(left) if not left.is_empty() else "촌장에게 돌아가자"
		"chulsu": return "마을 동쪽 길로 나가 보자"
		"slime": return "슬라임 잡기 %d / %d" % [min(count(w, "slime"), SLIMES), SLIMES] if count(w, "slime") < SLIMES else "철수에게 돌아가자"
		"bonggu": return "마을 북쪽 길로 나가 보자"
		"rat": return "들쥐 잡기 %d / %d" % [min(count(w, "rat"), RATS), RATS] if count(w, "rat") < RATS else "봉구에게 돌아가자"
		"bridge1": return "촌장에게 가 보자"
		"bridge2": return "목수 뚝딱에게 다리를 물어보자"
		"bridge3": return "촌장에게 보고하자"
		"bridge4": return "목수 뚝딱에게 다시 물어보자"
		"boss": return "북쪽 바위 둥지의 왕슬라임"
		"jelly": return "젤리를 목수 뚝딱에게 가져가자"
		"depart":
			var left: Array = w.Quests.required_left(w)
			if left.is_empty():
				return "다리를 건너자"
			return "떠나기 전에 부탁 들어주기 (%d명 남음)"   # 부탁한 사람 수. 붙임 띄어쓰기로 줄이 "명/남음"으로 갈리지 않게 % left.size()
		"end": return "1장 끝"
	return ""


## 이야기 때문에 그 구역에 잠깐 서 있는 사람(합류 전의 철수와 봉구)
static func extra_npcs(w: Node, area: String) -> Array:
	var s := step(w)
	if at_least(w, "c8_end") and s != "free":
		return Story9.extra_npcs(w, area) + Story10.extra_npcs(w, area) + Story11.extra_npcs(w, area) + Story12.extra_npcs(w, area)     # 8장 뒤: 흩어진 동료는 9장이 세운다(2~5장의 합류 전 모습은 다시 세우지 않음)
	var out: Array = Story2.extra_npcs(w, area) if at_least(w, "end") else []
	if at_least(w, "c2_end"):
		out.append_array(Story3.extra_npcs(w, area))
	if at_least(w, "c4_road"):
		out.append_array(Story4.extra_npcs(w, area))
	if at_least(w, "c5_road"):
		out.append_array(Story5.extra_npcs(w, area))
	if at_least(w, "c6_road"):
		out.append_array(Story6.extra_npcs(w, area))
	if at_least(w, "c7_road"):
		out.append_array(Story7.extra_npcs(w, area))
	if area == "east" and s in ["chulsu", "slime"]:
		out.append({"who": "철수", "pos": Vector2(250, 543), "sheet": "res://art/chulsu/chulsu_02.png", "frame": 96,
			"idle": Vector2i(0, 1), "talk": Vector2i(3, 2), "scene": "1-4", "block": "",
			"acts": [{"cells": [Vector2i(0, 3), Vector2i(1, 3), Vector2i(2, 3), Vector2i(3, 3)], "fps": 8, "time": 1.5}] if s == "slime" else []})
	if area == "north" and s in ["bonggu", "rat"]:
		out.append({"who": "봉구", "pos": Vector2(1000, 900), "sheet": "res://art/bonggu/bonggu_02.png", "frame": 96,
			"idle": Vector2i(0, 1), "talk": Vector2i(3, 2), "scene": "1-5", "block": "", "acts": []})
	return out


## 그 사람에게 말을 걸면 나오는 것: {scene, block, then}. then은 대화가 끝난 뒤에 할 일(없을 수 있음).
static func talk(w: Node, who: String) -> Dictionary:
	var s := step(w)
	if Story2.active(w):
		return Story2.talk(w, who)
	if Story3.active(w):
		return Story3.talk(w, who)
	if Story4.active(w):
		return Story4.talk(w, who)
	if Story5.active(w):
		return Story5.talk(w, who)
	if Story6.active(w):
		return Story6.talk(w, who)
	if Story7.active(w):
		return Story7.talk(w, who)
	if Story8.active(w):
		return Story8.talk(w, who)
	if Story9.active(w):
		return Story9.talk(w, who)
	if Story10.active(w):
		return Story10.talk(w, who)
	if Story11.active(w):
		return Story11.talk(w, who)
	if Story12.active(w):
		return Story12.talk(w, who)
	match who:
		"촌장":
			if s == "hello":
				return {"scene": "1-3", "block": "촌장 (의뢰 받기)", "then": func() -> void: set_step(w, "greet")}
			if s == "greet":
				for g: String in GREET:
					if not w.flags.get("greet_" + g, false):
						return {"scene": "1-3", "block": "촌장 (의뢰 받기)"}
				return {"scene": "1-3", "block": "촌장 (의뢰 끝)", "then": func() -> void: set_step(w, "chulsu")}
			if s == "bridge1":
				return {"scene": "1-6", "block": "촌장", "then": func() -> void: set_step(w, "bridge2")}
			if s == "bridge3":
				return {"scene": "1-6", "block": "촌장 (보고)", "then": func() -> void: set_step(w, "bridge4")}
			return {"scene": "1-3", "block": "촌장 (의뢰 끝)"}
		"여관 주인", "상인", "농부 할머니":
			return {"scene": "1-3", "block": who, "then": func() -> void:
				if step(w) == "greet":
					w.flags["greet_" + who] = true}
		"꼬마 동동":
			return {"scene": "1-3", "block": "꼬마 동동"}
		"뚝딱":
			if s == "bridge2":
				return {"scene": "1-6", "block": "목수 뚝딱", "then": func() -> void: set_step(w, "bridge3")}
			if s == "bridge4":
				return {"scene": "1-6", "block": "목수 뚝딱 (의뢰 받기)", "then": func() -> void: set_step(w, "boss")}
			if s == "jelly":
				return {"scene": "1-9", "block": "목수 뚝딱", "then": func() -> void: w.fix_bridge()}
			if s == "boss":
				return {"scene": "1-6", "block": "목수 뚝딱 (의뢰 받기)"}
			return {}
		"철수":
			if s == "chulsu":
				return {"scene": "1-4", "block": "", "then": func() -> void:
					w.flags["slime_base"] = int(w.kills.get("slime", 0))
					set_step(w, "slime")}
			if s == "slime":
				if count(w, "slime") >= SLIMES:
					return {"scene": "1-4", "block": "끝", "then": func() -> void:
						w.flags["chulsu"] = true
						set_step(w, "bonggu")
						w.teach_skill("spin", TEACH_SPIN)}
				return {"scene": "1-4", "block": "진행 중"}
		"봉구":
			if s == "bonggu":
				return {"scene": "1-5", "block": "", "then": func() -> void:
					w.flags["rat_base"] = int(w.kills.get("rat", 0))
					set_step(w, "rat")}
			if s == "rat":
				if count(w, "rat") >= RATS:
					return {"scene": "1-5", "block": "끝", "then": func() -> void:
						w.flags["bonggu"] = true
						set_step(w, "bridge1")}
				return {"scene": "1-5", "block": "진행 중"}
	return {}


## 지도에 표시할 이야기 목표: {"who": [사람 이름], "area": [가야 할 구역 id]}
static func targets(w: Node) -> Dictionary:
	if Story2.active(w):
		return Story2.targets(w)
	if Story3.active(w):
		return Story3.targets(w)
	if Story4.active(w):
		return Story4.targets(w)
	if Story5.active(w):
		return Story5.targets(w)
	if Story6.active(w):
		return Story6.targets(w)
	if Story7.active(w):
		return Story7.targets(w)
	if Story8.active(w):
		return Story8.targets(w)
	if Story9.active(w):
		return Story9.targets(w)
	if Story10.active(w):
		return Story10.targets(w)
	if Story11.active(w):
		return Story11.targets(w)
	if Story12.active(w):
		return Story12.targets(w)
	var s := step(w)
	match s:
		"hello": return {"who": ["촌장"], "area": ["town"]}
		"greet":
			var left: Array = []
			for g: String in GREET:
				if not w.flags.get("greet_" + g, false):
					left.append(g)
			return {"who": left if not left.is_empty() else ["촌장"], "area": ["town"]}
		"chulsu": return {"who": ["철수"], "area": ["east"]}
		"slime": return {"who": ["철수"] if count(w, "slime") >= SLIMES else [], "area": ["east"]}
		"bonggu": return {"who": ["봉구"], "area": ["north"]}
		"rat": return {"who": ["봉구"] if count(w, "rat") >= RATS else [], "area": ["north"]}
		"bridge1", "bridge3": return {"who": ["촌장"], "area": ["town"]}
		"bridge2", "bridge4", "jelly": return {"who": ["뚝딱"], "area": ["town"]}
		"boss": return {"who": [], "area": ["north"]}
		"depart", "end": return {"who": [], "area": ["east", "morel"]}
		"c2_end": return {"who": [], "area": ["dunes", "oasis"]}
	return {"who": [], "area": []}


static func set_step(w: Node, s: String) -> void:
	w.flags["step"] = s
	w.refresh_cast()
