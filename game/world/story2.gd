extends RefCounted
## 2장의 이야기 진행(사라진 축제). 1장의 story.gd와 같은 꼴로,
## 지금 단계(flags["step"])와 표시(flags)에 따라 누구에게 말을 걸면 대본의 어느 토막이 나오는지 정한다.
##
## 단계: c2_case(수사·미나리·루루를 함께 진행) → c2_hunt(이장에게 보고, 마을 의뢰가 열림)
##       → c2_boss(동료 넷이 모이고 이장의 의뢰를 받음) → c2_fest(버섯 대왕을 쓰러뜨림, 2-7·2-8·2-9) → c2_end
## 표시: clue_국자·clue_할아버지·clue_언니(수사 단서), minari_q·minari(합류), lulu_q·lulu(합류), stamp_morel(이동석)

const STEPS := ["c2_case", "c2_hunt", "c2_boss", "c2_fest", "c2_end"]
const CLUES := {"요리사 국자": "clue_cook", "멍멍 할아버지": "clue_grandpa", "여관 주인 언니": "clue_inn"}
const HERBS := 5
const ROARS := 5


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


static func roars(w: Node) -> int:
	return int(w.kills.get("roar", 0)) - int(w.flags.get("roar_base", 0))


static func objective(w: Node) -> String:
	match step(w):
		"c2_case":
			# 할 일이 여럿이라 한 줄에 하나씩(할 일 칸은 줄이 여럿이면 막대를 그리지 않는다)
			var parts: Array = []
			if clues(w) < 3:
				parts.append("· 본 것 묻기 %d/3 (국자·할아버지·여관 언니)" % clues(w))
			else:
				parts.append("· 이장에게 보고하자")
			if not w.flags.get("minari", false):
				if w.flags.get("minari_q", false):
					var h: int = int(w.items.get("herb", 0))
					parts.append("· 약초 다발 %d/%d (미나리)" % [min(h, HERBS), HERBS] if h < HERBS else "· 미나리에게 약초를 주자")
				else:
					parts.append("· 서쪽 입구의 소녀를 만나자")
			if not w.flags.get("lulu", false):
				if w.flags.get("lulu_q", false):
					parts.append("· 버럭버섯 %d/%d (루루)" % [min(roars(w), ROARS), ROARS] if roars(w) < ROARS else "· 루루에게 돌아가자")
				else:
					parts.append("· 무대 앞의 소녀를 만나자")
			if parts.size() == 1:
				return String(parts[0]).substr(2)
			return "
".join(parts)
		"c2_hunt":
			var left: Array = []
			if not w.flags.get("minari", false):
				left.append("미나리")
			if not w.flags.get("lulu", false):
				left.append("루루")
			if not left.is_empty():
				return "%s와 함께 가자" % " · ".join(left) if left.size() > 1 else ("%s 함께 가자" % w.Util.josa(left[0], "과", "와"))
			return "이장에게 둥지 이야기를 듣자"
		"c2_boss": return "남쪽 골짜기를 지나 버섯 대왕의 둥지로"
		"c2_fest": return "축제"
		"c2_end": return "동쪽 길로 사막을 향해"
	return ""


## 지도에 표시할 이야기 목표
static func targets(w: Node) -> Dictionary:
	var who: Array = []
	match step(w):
		"c2_case":
			for k: String in CLUES:
				if not w.flags.get(CLUES[k], false):
					who.append(k)
			if clues(w) >= 3:
				who.append("이장 버섯수염")
			if not w.flags.get("minari", false) and (not w.flags.get("minari_q", false) or int(w.items.get("herb", 0)) >= HERBS):
				who.append("미나리")
			if not w.flags.get("lulu", false) and (not w.flags.get("lulu_q", false) or roars(w) >= ROARS):
				who.append("루루")
			var area: Array = ["morel"]
			if w.flags.get("minari_q", false) and not w.flags.get("minari", false) and int(w.items.get("herb", 0)) < HERBS:
				area.append("forest")
			if w.flags.get("lulu_q", false) and not w.flags.get("lulu", false) and roars(w) < ROARS:
				area.append("valley")
			return {"who": who, "area": area}
		"c2_hunt": return {"who": ["이장 버섯수염"], "area": ["morel"]}
		"c2_boss": return {"who": [], "area": ["valley", "shroomnest"]}
	return {"who": [], "area": []}


## 이야기 때문에 그 구역에 서 있는 사람(합류 전의 미나리·루루)
static func extra_npcs(w: Node, area: String) -> Array:
	var out: Array = []
	if area != "morel":
		return out
	var spots: Dictionary = w._areas["morel"].get("spots", {})
	if not w.flags.get("minari", false):
		out.append({"who": "미나리", "pos": spots.get("minari", Vector2(220, 520)), "sheet": "res://art/minari/minari_02.png", "frame": 96,
			"idle": Vector2i(0, 1), "talk": Vector2i(0, 3), "scene": "2-2", "block": "",
			"acts": [{"cells": [Vector2i(3, 2)], "fps": 1, "time": 2.0}]})
	if not w.flags.get("lulu", false):
		out.append({"who": "루루", "pos": spots.get("lulu", Vector2(1150, 560)), "sheet": "res://art/lulu/lulu_02.png", "frame": 96,
			"idle": Vector2i(0, 1), "talk": Vector2i(2, 3), "scene": "2-4", "block": "",
			"acts": [{"cells": [Vector2i(2, 3)], "fps": 1, "time": 1.6}, {"cells": [Vector2i(3, 2)], "fps": 1, "time": 1.0}]})
	return out


## 말을 걸면: {scene, block, then} 또는 {lines, then}. first가 참이면 마을 의뢰보다 먼저 나온다.
static func talk(w: Node, who: String) -> Dictionary:
	var s := step(w)
	match who:
		"이장 버섯수염":
			if s == "c2_case":
				if clues(w) >= 3:
					return {"scene": "2-3", "block": "이장에게 보고", "first": true, "then": func() -> void: set_step(w, "c2_hunt")}
				return {"lines": [{"t": "say", "who": who, "text": "요리사 국자, 멍멍 할아버지, 여관 주인한테 본 걸 물어보게."}], "first": true}
			if s == "c2_hunt":
				if w.flags.get("minari", false) and w.flags.get("lulu", false):
					return {"scene": "2-5", "block": "이장 (의뢰 받기)", "first": true, "then": func() -> void: set_step(w, "c2_boss")}
				var lines: Array = []
				if not w.flags.get("minari", false):
					lines.append({"t": "say", "who": who, "text": "포자에 독이 있으니 해독할 줄 아는 약초꾼을 꼭 데려가게."})
				if not w.flags.get("lulu", false):
					lines.append({"t": "say", "who": who, "text": "버럭버섯이 고함을 지르면 다들 겁먹어서 힘이 빠진다네. 응원해 줄 사람이 있으면 좋을 텐데."})
				return {"lines": lines}
			if s == "c2_boss":
				return {"lines": [{"t": "say", "who": who, "text": "버섯 대왕은 남쪽 숲 깊은 곳 둥지에 산다네."}]}
			if s in ["c2_fest", "c2_end"]:
				return {"lines": [{"t": "say", "who": who, "text": "그 길로 가면 사막이 나오지. 자네의 모험은 이제부터야!"}]}
		"요리사 국자", "멍멍 할아버지", "여관 주인 언니":
			if s == "c2_case" and not w.flags.get(CLUES[who], false):
				return {"scene": "2-3", "block": who, "first": true, "then": func() -> void:
					w.flags[CLUES[who]] = true
					w._save()}
		"미나리":
			if w.flags.get("minari", false):
				return {}
			if not w.flags.get("minari_q", false):
				return {"scene": "2-2", "block": "", "first": true, "then": func() -> void:
					w.flags["minari_q"] = true
					w._save()}
			if int(w.items.get("herb", 0)) >= HERBS:
				return {"scene": "2-2", "block": "끝", "first": true, "then": func() -> void:
					w.items["herb"] = int(w.items["herb"]) - HERBS
					w.flags["minari"] = true
					w.refresh_cast()
					w.after_join("minari")}
			return {"scene": "2-2", "block": "진행 중", "first": true}
		"루루":
			if w.flags.get("lulu", false):
				return {}
			if not w.flags.get("lulu_q", false):
				return {"scene": "2-4", "block": "", "first": true, "then": func() -> void:
					w.flags["lulu_q"] = true
					w.flags["roar_base"] = int(w.kills.get("roar", 0))
					w._save()}
			if roars(w) >= ROARS:
				return {"scene": "2-4", "block": "끝", "first": true, "then": func() -> void:
					w.flags["lulu"] = true
					w.refresh_cast()
					w.after_join("lulu")}
			return {"scene": "2-4", "block": "진행 중", "first": true}
		"바둑이":
			return {"lines": [{"t": "say", "who": "바둑이", "text": "멍! 멍멍!"}]}
		"마을 꼬마":
			if s in ["c2_fest", "c2_end"]:
				return {"lines": [{"t": "say", "who": "마을 꼬마", "text": "버섯 대왕 갓 밑은 비가 안 들어와요!"}]}
			return {"lines": [{"t": "say", "who": "마을 꼬마", "text": "축제는 내일인데… 꼬치가 없대요."}]}
	return {}


static func set_step(w: Node, s: String) -> void:
	w.flags["step"] = s
	w.refresh_cast()
