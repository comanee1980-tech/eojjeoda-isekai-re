extends RefCounted
## 6장의 이야기 진행(왕도 가는 길). story5.gd와 같은 꼴.
##
## 단계: c6_road(5장 끝, 네벨 뱃사공에게 → 배로 대기소 기슭, 6-1)
##       → c6_town(기다림 마을: 구 반장 인사 · 황 사장 마늘 · 한결)
##       → c6_night(셋 다 끝나면 밤, 마을 가운데 모닥불로 → 6-5)
##       → c6_highway(동쪽 가도가 열림: 서류 골렘과 볼펜 6-6 → 검문소장 인주 6-7)
##       → c6_end(인주를 쓰러뜨린 뒤 6-8 명부 → 6-9 떠나는 아침 → 6장 끝)
## 표시: c6_hello(6-2 첫머리), gu_met, hwang_quest·hwang_done, hg_quest·hg_done, bonfire, pen(볼펜), golem_met,
##       capital_seen, forms(인주 싸움에서 나나가 가져온 양식), boss_injoo, c6_done

const STEPS := ["c6_road", "c6_town", "c6_night", "c6_highway", "c6_end"]
const GARLIC := 5            ## 황 사장의 마늘
const PASSERS := ["넥타이 맨 남자", "작업복 입은 여자", "앞치마 두른 노인"]


static func step(w: Node) -> String:
	return w.flags.get("step", "")


static func active(w: Node) -> bool:
	return step(w) in STEPS


static func garlic(w: Node) -> int:
	return int(w.items.get("garlic", 0))


static func town_left(w: Node) -> Array:
	var out: Array = []
	if not w.flags.get("gu_met", false):
		out.append("구 반장")
	if not w.flags.get("hwang_done", false):
		out.append("황 사장")
	if not w.flags.get("hg_done", false):
		out.append("한결")
	return out


static func objective(w: Node) -> String:
	match step(w):
		"c6_road": return "네벨 나루터의 뱃사공에게 가자 (호수 동쪽으로)"
		"c6_town":
			var parts: Array = []
			if not w.flags.get("gu_met", false):
				parts.append("· 마을 어귀의 구 반장에게 인사")
			if not w.flags.get("hwang_quest", false):
				parts.append("· 마을 가운데 통닭집의 황 사장")
			elif not w.flags.get("hwang_done", false):
				parts.append("· 마늘 %d/%d (마을 남쪽 알싸한 풀밭)" % [min(garlic(w), GARLIC), GARLIC] if garlic(w) < GARLIC else "· 마늘을 황 사장에게")
			if not w.flags.get("hg_done", false):
				parts.append("· 마을 동쪽 끝 천막의 학생" if not w.flags.get("hg_quest", false) else "· 한결에게 다시 말 걸기")
			if parts.size() == 1:
				return String(parts[0]).substr(2)
			return "\n".join(parts)
		"c6_night": return "밤이 깊었다. 마을 가운데 모닥불로"
		"c6_highway":
			if not w.flags.get("pen", false):
				return "마을 동쪽 문으로, 동쪽 가도를 따라 왕도로"
			return "동쪽 가도 끝의 검문소"
		"c6_end": return "6장 끝" if w.flags.get("c6_done", false) else ""
	return ""


static func targets(w: Node) -> Dictionary:
	match step(w):
		"c6_road": return {"who": ["뱃사공 노젓개"], "area": ["nebel"]}
		"c6_town":
			var who: Array = []
			if not w.flags.get("gu_met", false):
				who.append("구 반장")
			if not w.flags.get("hwang_quest", false) or (not w.flags.get("hwang_done", false) and garlic(w) >= GARLIC):
				who.append("황 사장")
			if not w.flags.get("hg_done", false):
				who.append("한결")
			var area: Array = ["waitvil"]
			if w.flags.get("hwang_quest", false) and not w.flags.get("hwang_done", false) and garlic(w) < GARLIC:
				area.append("garlic")
			return {"who": who, "area": area}
		"c6_night": return {"who": [], "area": ["waitvil"]}
		"c6_highway": return {"who": [], "area": ["highway", "checkpoint"]}
	return {"who": [], "area": []}


## 이야기 때문에 그 구역에 있는 사람: 대기소 기슭의 뱃사공(네벨로 돌아가는 배)
static func extra_npcs(w: Node, area: String) -> Array:
	var out: Array = []
	if area == "waitshore" and w.Story.at_least(w, "c6_town"):
		var spots: Dictionary = w._areas["waitshore"].get("spots", {})
		out.append({"who": "뱃사공 노젓개", "pos": spots.get("boatman", Vector2(400, 600)), "sheet": "res://art/npc/villagers_14.png", "frame": 96,
			"idle": Vector2i(0, 1), "talk": Vector2i(1, 0), "scene": "", "block": "",
			"acts": [{"cells": [Vector2i(1, 1)], "fps": 1, "time": 1.6}]})
	return out


static func _say(who: String, text: String) -> Dictionary:
	return {"lines": [{"t": "say", "who": who, "text": text}]}


static func talk(w: Node, who: String) -> Dictionary:
	var s := step(w)
	match who:
		"뱃사공 노젓개":
			if w.area_id == "nebel" and s == "c6_road":
				return {"lines": [{"t": "say", "who": who, "text": "다들 배에 탔나? 동쪽 기슭까지 건네주지. 거기서부턴 걸어가야 하네."}],
					"first": true, "then": func() -> void: w.ferry("waitshore")}
			if w.area_id == "nebel":
				return {"lines": [{"t": "say", "who": who, "text": "동쪽 기슭으로 다시 건너가겠나? 노는 내가 젓지."}],
					"then": func() -> void: w.ferry("waitshore")}
			if w.area_id == "waitshore":
				return {"lines": [{"t": "say", "who": who, "text": "네벨 나루터로 돌아가겠나? 멀미하는 녀석들은 눈 감고 있게."}],
					"then": func() -> void: w.ferry("nebel")}
		"구 반장":
			if not w.flags.get("gu_met", false) and s == "c6_town":
				return {"scene": "6-2", "block": "구 반장", "first": true, "then": func() -> void:
					w.flags["gu_met"] = true
					check_town(w)}
			if s == "c6_night":
				return _say(who, "모닥불 가에 앉게. 오늘 밤은 번호 순서 없이 앉아도 되네.")
			if s == "c6_highway":
				return _say(who, "가도로 가겠다고? …반장으로서 말리진 않겠네. 줄을 벗어나는 사람도 가끔은 있어야지.")
			return _say(who, "새치기 금지, 번호표 양도 금지. 그리고 묻지 않기. 그게 이 마을의 규칙일세.")
		"황 사장":
			if s == "c6_town" and not w.flags.get("hwang_quest", false):
				return {"lines": w.find_block("6-3", "") + w.find_block("6-3", "의뢰 받기"), "first": true, "then": func() -> void:
					w.flags["hwang_quest"] = true
					w._save()}
			if s == "c6_town" and not w.flags.get("hwang_done", false):
				if garlic(w) >= GARLIC:
					return {"scene": "6-3", "block": "끝", "first": true, "then": func() -> void:
						w.items["garlic"] = garlic(w) - GARLIC
						w.flags["hwang_done"] = true
						check_town(w)}
				return {"lines": [{"t": "say", "who": who, "text": "마늘은요? %d개 있으면 돼요! 마을 남쪽 풀밭, 냄새 독한 데로 가 봐요." % GARLIC}], "first": true}
			if s == "c6_night":
				return _say(who, "오늘은 마늘 양념이야! 모닥불로 와요, 다 같이 먹게!")
			return _say(who, "반 마리? 한 마리? 오늘은 마늘 양념도 있어요!")
		"한결":
			if s == "c6_town" and not w.flags.get("hg_quest", false):
				return {"lines": w.find_block("6-4", "") + w.find_block("6-4", "의뢰 받기"), "first": true, "then": func() -> void:
					w.flags["hg_quest"] = true
					w._save()}
			if s == "c6_town" and not w.flags.get("hg_done", false):
				return {"scene": "6-4", "block": "끝", "first": true, "then": func() -> void:
					w.flags["hg_done"] = true
					check_town(w)}
			return _say(who, "여덟 번째 푸는 중이에요. 이번엔 진짜 공부예요.")
		"택배 기사":
			if w.flags.get("bonfire", false):
				return _say(who, "…이 상자, 아직은 제가 안고 있을게요.")
			return _say(who, "……")
		"넥타이 맨 남자", "작업복 입은 여자", "앞치마 두른 노인":
			var b: Array = w.find_block("6-2", "마을 사람들")
			for l: Dictionary in b:
				if l.get("who", "") == who:
					return {"lines": [l]}
	return {}


## 마을의 셋(구 반장·황 사장·한결)이 다 끝나면 밤이 된다
static func check_town(w: Node) -> void:
	w._save()
	if step(w) == "c6_town" and town_left(w).is_empty():
		set_step(w, "c6_night")
		w.night_village()


static func set_step(w: Node, s: String) -> void:
	w.flags["step"] = s
	w.refresh_cast()
