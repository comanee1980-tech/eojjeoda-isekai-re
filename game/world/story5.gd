extends RefCounted
## 5장의 이야기 진행(안개 마왕 뭉게). story4.gd와 같은 꼴.
##
## 단계: c5_road(4장 끝, 얼음벽의 문으로) → c5_arrive(나루터 도착, 뱃사공에게) → c5_case(수사 셋 + 꾸벅 깨우기)
##       → c5_temple(뱃사공에게 보고 뒤, 등대지기 할멈 → 가라앉은 신전의 먹물 → 새벽빛 검)
##       → c5_boss(뱃사공 의뢰 → 뭉게 둥지) → c5_end(5-6·5-7 뒤, 뱃사공에게 가면 5-8·5-9)
## 표시: clue5_keeper·clue5_frog·clue5_inn, kku_wake(0–3)·kkubeok(합류), stamp_nebel, temple_told, boss_octo, dawn_sword,
##       fog_told, boss_fogking, fog_gone, c5_done, mungge(어깨 위 작은 뭉게)

const STEPS := ["c5_road", "c5_arrive", "c5_case", "c5_temple", "c5_boss", "c5_end"]
const ARRIVE_SPLIT := 5      ## 5-1에서 이 줄부터가 뱃사공(부두의 노인). 앞은 안개 속을 걸어오며 저절로 나오는 일행 대사
const CLUES := {"등대지기 할멈": "clue5_keeper", "개구리 우체부": "clue5_frog", "나루터 여관 주인": "clue5_inn"}
const WAKE := [3, 6]         ## 5-2를 세 번에 나눠 튼다: [0,3) 첫째, [3,6) 둘째, 6부터 셋째(깨어나 합류)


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


static func objective(w: Node) -> String:
	match step(w):
		"c5_road": return "설인 둥지 얼음벽의 문을 지나 동쪽으로"
		"c5_arrive": return "부두의 노를 든 노인에게 가 보자"
		"c5_case":
			var parts: Array = []
			parts.append("· 아는 것 묻기 %d/3 (등대 할멈·개구리·여관)" % clues(w) if clues(w) < 3 else "· 뱃사공에게 보고하자")
			if not w.flags.get("kkubeok", false):
				parts.append("· 부두 말뚝에서 자는 마법사 깨우기 %d/3" % int(w.flags.get("kku_wake", 0)))
			if parts.size() == 1:
				return String(parts[0]).substr(2)
			return "\n".join(parts)
		"c5_temple":
			if not w.flags.get("temple_told", false):
				return "등대지기 할멈에게 가 보자"
			if not w.flags.get("dawn_sword", false):
				return "북서쪽 가라앉은 신전의 문어 신관"
		"c5_boss": return "뱃사공에게 가 보자" if not w.flags.get("fog_told", false) else "남동쪽 곶, 안개 마왕 뭉게의 둥지"
		"c5_end": return "부두의 뱃사공에게 가자" if not w.flags.get("c5_done", false) else "5장 끝"
	return ""


static func targets(w: Node) -> Dictionary:
	var who: Array = []
	match step(w):
		"c5_road": return {"who": [], "area": ["yetinest", "fogroad", "nebel"]}
		"c5_arrive": return {"who": ["뱃사공 노젓개"], "area": ["nebel"]}
		"c5_case":
			for k: String in CLUES:
				if not w.flags.get(CLUES[k], false):
					who.append(k)
			if clues(w) >= 3:
				who.append("뱃사공 노젓개")
			if not w.flags.get("kkubeok", false):
				who.append("꾸벅")
			return {"who": who, "area": ["nebel"]}
		"c5_temple":
			if not w.flags.get("temple_told", false):
				return {"who": ["등대지기 할멈"], "area": ["nebel"]}
			return {"who": [], "area": ["temple"]}
		"c5_boss":
			if not w.flags.get("fog_told", false):
				return {"who": ["뱃사공 노젓개"], "area": ["nebel"]}
			return {"who": [], "area": ["fognest"]}
		"c5_end":
			if not w.flags.get("c5_done", false):
				return {"who": ["뱃사공 노젓개"], "area": ["nebel"]}
	return {"who": [], "area": []}


## 이야기 때문에 그 구역에 있는 사람(합류 전의 꾸벅: 부두 말뚝에 기대 잔다)
static func extra_npcs(w: Node, area: String) -> Array:
	var out: Array = []
	if area != "nebel" or w.flags.get("kkubeok", false) or not w.Story.at_least(w, "c5_arrive"):
		return out
	var spots: Dictionary = w._areas["nebel"].get("spots", {})
	out.append({"who": "꾸벅", "pos": spots.get("kkubeok", Vector2(1180, 640)), "sheet": "res://art/kkubeok/kkubeok_02.png", "frame": 96,
		"idle": Vector2i(3, 2), "talk": Vector2i(0, 3), "scene": "5-2", "block": "",
		"acts": [{"cells": [Vector2i(3, 3)], "fps": 1, "time": 1.4}]})
	return out


static func talk(w: Node, who: String) -> Dictionary:
	var s := step(w)
	match who:
		"뱃사공 노젓개":
			if s == "c5_arrive":
				return {"lines": Array(w.find_scene_blocks("5-1")[0]["lines"]).slice(ARRIVE_SPLIT), "first": true, "then": func() -> void:
					set_step(w, "c5_case")}
			if s == "c5_case":
				if clues(w) >= 3:
					return {"scene": "5-1", "block": "뱃사공에게 보고", "first": true, "then": func() -> void: set_step(w, "c5_temple")}
				return {"lines": [{"t": "say", "who": who, "text": "등대지기 할멈, 개구리 우체부, 여관 주인한테 아는 게 있는지 물어봐 주게."}], "first": true}
			if s == "c5_temple":
				return {"lines": [{"t": "say", "who": who, "text": "등대 할멈이 옛날이야기를 잘 알지. 한번 들어 보게."}]}
			if s == "c5_boss" and not w.flags.get("fog_told", false):
				return {"scene": "5-5", "block": "뱃사공 (의뢰 받기)", "first": true, "then": func() -> void:
					w.flags["fog_told"] = true
					w._save()}
			if s == "c5_boss":
				return {"lines": [{"t": "say", "who": who, "text": "안개 핵은 남동쪽 곶일세. 단계마다 필요한 동료가 다르니, 쉬는 동료도 불러 가며 싸우게!"}]}
			if s == "c5_end" and not w.flags.get("c5_done", false):
				return {"scene": "5-8", "block": "", "first": true, "then": func() -> void: w.boat_night()}
		"등대지기 할멈", "개구리 우체부", "나루터 여관 주인":
			if s == "c5_case" and not w.flags.get(CLUES[who], false):
				return {"scene": "5-1", "block": who, "first": true, "then": func() -> void:
					w.flags[CLUES[who]] = true
					w._save()}
			if who == "등대지기 할멈" and s == "c5_temple" and not w.flags.get("temple_told", false):
				var lines: Array = w.find_block("5-3", "등대지기 할멈") + w.find_block("5-4", "신전 입구")
				return {"lines": lines, "first": true, "then": func() -> void:
					w.flags["temple_told"] = true
					w._save()}
			if who == "개구리 우체부" and s == "c5_end":
				return {"lines": [{"t": "say", "who": who, "text": "개굴개굴! 받는 사람이 보여요! 석 달 치 전부 배달할 거예요!"}]}
		"꾸벅":
			if w.flags.get("kkubeok", false):
				return {}
			var n: int = int(w.flags.get("kku_wake", 0))
			var all: Array = w.scene_lines("5-2")
			if n == 0:
				return {"lines": all.slice(0, WAKE[0]), "first": true, "then": func() -> void: w.flags["kku_wake"] = 1}
			if n == 1:
				return {"lines": all.slice(WAKE[0], WAKE[1]), "first": true, "then": func() -> void: w.flags["kku_wake"] = 2}
			return {"lines": all.slice(WAKE[1]), "first": true, "then": func() -> void:
				w.flags["kku_wake"] = 3
				w.flags["kkubeok"] = true
				w.refresh_cast()
				w.after_join("kkubeok")}
		"나루터 상인":
			if s == "c5_end":
				return {"lines": [{"t": "say", "who": who, "text": "안개가 걷히니 물고기가 다 보이네! 오늘은 대풍이야!"}]}
	return {}


static func set_step(w: Node, s: String) -> void:
	w.flags["step"] = s
	w.refresh_cast()
