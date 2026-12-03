extends RefCounted
## 10장의 이야기 진행(공주 퇴사). 왕도 밤 → 왕궁 뜰 → 초상화 복도 → 루루의 방.
##
## 단계: c10_sneak(9장 끝 → 왕도 밤 골목 10-1, 담장 덩굴 구멍 → 왕궁 뜰, 근위병 눈을 피해 옆문으로)
##       → c10_hall(초상화 복도, 맨 끝 어린 루루 초상화 → 루루의 방 문)
##       → c10_room(루루의 방에 들면 10-2·10-3 한 장 그림)
##       → c10_boss(10-4 근위대장 격식)
##       → c10_sign(10-5 해지, 루루 합류) → c10_king(10-6) → c10_end(10-7, 10장 끝)
## 표시: c10_caught(근위병에게 처음 들킴, 재접수 중), c10_portrait(어린 루루 초상화를 봄), boss_gyeoksik, c10_done

const Story7 := preload("res://world/story7.gd")
const STEPS := ["c10_sneak", "c10_hall", "c10_room", "c10_boss", "c10_sign", "c10_king", "c10_end"]
## 밤인 구역(10장 동안)
const NIGHT := ["capital", "palace", "palhall", "luluroom"]


static func step(w: Node) -> String:
	return w.flags.get("step", "")


static func active(w: Node) -> bool:
	return step(w) in STEPS


static func objective(w: Node) -> String:
	match step(w):
		"c10_sneak":
			if w.area_id == "palace":
				return "근위병 눈을 피해 왕궁 옆문으로\n(뛰면 발소리가 난다)"
			return "나나가 손짓하는 담장 덩굴 구멍으로"
		"c10_hall": return "복도 끝, 루루의 방"
		"c10_room": return "루루의 방"
		"c10_boss": return "근위대장 격식"
		"c10_sign", "c10_king": return ""
		"c10_end": return "10장 끝" if w.flags.get("c10_done", false) else ""
	return ""


static func targets(w: Node) -> Dictionary:
	match step(w):
		"c10_sneak": return {"who": [], "area": ["palace", "palhall"]}
		"c10_hall": return {"who": [], "area": ["palhall", "luluroom"]}
		"c10_room", "c10_boss": return {"who": [], "area": ["luluroom"]}
	return {"who": [], "area": []}


## 이야기 때문에 서 있는 사람: 담장 위의 나나(합류해 있으면 세우지 않음), 루루의 방의 루루·국왕·왕비
static func extra_npcs(w: Node, area: String) -> Array:
	var out: Array = []
	var s := step(w)
	if area == "luluroom" and s in ["c10_room", "c10_boss"]:
		out.append({"who": "루루", "pos": Vector2(1400, 640), "sheet": "res://art/lulu/lulu_02.png", "frame": 96,
			"idle": Vector2i(0, 1), "talk": Vector2i(2, 3), "scene": "", "block": "", "acts": []})
		var roy := "res://art/npc/villagers_23.png"
		if ResourceLoader.exists(roy):
			out.append({"who": "국왕", "pos": Vector2(1250, 360), "sheet": roy, "frame": 96,
				"idle": Vector2i(0, 0), "talk": Vector2i(1, 0), "scene": "", "block": "", "acts": [{"cells": [Vector2i(0, 1)], "fps": 1, "time": 1.4}]})
			out.append({"who": "왕비", "pos": Vector2(1340, 380), "sheet": roy, "frame": 96,
				"idle": Vector2i(0, 2), "talk": Vector2i(1, 2), "scene": "", "block": "", "acts": []})
	return out


static func talk(w: Node, who: String) -> Dictionary:
	match who:
		"루루":
			if step(w) == "c10_boss":
				return {"lines": [{"t": "say", "who": who, "text": "나 여기서 응원할게. 깃발 들고!"}]}
		"국왕":
			return {"lines": [{"t": "say", "who": who, "text": "격식… 조금만 살살…"}]}
		"왕비":
			return {"lines": [{"t": "say", "who": who, "text": "끝까지 보겠습니다. 이번에는."}]}
	return Story7.talk(w, who)          # 왕도 사람들은 7장 말 그대로


static func set_step(w: Node, s: String) -> void:
	w.flags["step"] = s
	w.refresh_cast()
