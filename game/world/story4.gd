extends RefCounted
## 4장의 이야기 진행(식어 가는 온천). story3.gd와 같은 꼴.
##
## 단계: c4_road(3장 끝, 동쪽 설원으로) → c4_arrive(테르멘 도착, 온천 할멈에게) → c4_case(수사 셋 + 돌쇠)
##       → c4_cave(할멈에게 보고 뒤, 얼음 동굴의 꽁꽁이) → c4_boss(새벽빛 갑옷 뒤, 설인 대장) → c4_end(4-7·4-8 뒤, 4-9)
## 표시: clue4_fisher·clue4_kid·clue4_shop, dolsoe_q·dolsoe(합류), stamp_termen, cave_told, boss_golem, yeti_told, boss_yeti, c4_done

const STEPS := ["c4_road", "c4_arrive", "c4_case", "c4_cave", "c4_boss", "c4_end"]
const ARRIVE_SPLIT := 7      ## 4-1에서 이 줄부터가 온천 할멈. 앞은 마을에 들어서며 저절로 나오는 일행 대사
const CLUES := {"얼음낚시 아저씨": "clue4_fisher", "꼬마 눈송이": "clue4_kid", "온천마을 상인": "clue4_shop"}
const BLOCK := {"얼음낚시 아저씨": "얼음낚시 아저씨", "꼬마 눈송이": "꼬마 눈송이", "온천마을 상인": "상인"}
const SNOWMEN := 8

## 돌쇠가 대지 가르기를 가르쳐 준다(대본에 없는 새 대사. 4-3 "옆에 섰다가 막았다"와 이어짐).
const TEACH_SLAM := [
	{"t": "say", "who": "돌쇠", "text": "너는 칼을 옆으로만 휘두른다. 둘러싸이면 끝이다."},
	{"t": "say", "who": "나", "text": "둘러싸인 적은 없었습니다. 회사에서는요."},
	{"t": "stage", "text": "돌쇠가 방패를 높이 들었다가 눈밭에 내리꽂는다. 쿵. 둘레의 눈이 한꺼번에 튀어 오르고, 나뭇가지의 눈까지 우수수 떨어진다."},
	{"t": "say", "who": "돌쇠", "text": "땅을 때리면 둘레가 다 흔들린다. 흔들리는 동안은 아무도 덤비지 못한다."},
	{"t": "say", "who": "나", "text": "결재판을 책상에 내려놓는 것과 비슷하군요. 다들 조용해집니다."},
	{"t": "say", "who": "돌쇠", "text": "…그게 뭔지는 모르겠지만, 아마 맞다."},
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


static func snowmen(w: Node) -> int:
	return int(w.kills.get("snow", 0)) - int(w.flags.get("snow_base", 0))


static func objective(w: Node) -> String:
	match step(w):
		"c4_road": return "오아시스 동쪽, 걷힌 모래 폭풍 너머로"
		"c4_arrive": return "온천에 손을 담그고 있는 할머니에게 가 보자"
		"c4_case":
			var parts: Array = []
			parts.append("· 까닭 묻기 %d/3 (낚시꾼·눈송이·상인)" % clues(w) if clues(w) < 3 else "· 온천 할멈에게 보고하자")
			if not w.flags.get("dolsoe", false):
				if w.flags.get("dolsoe_q", false):
					parts.append("· 삐진 눈사람 %d/%d (돌쇠)" % [min(snowmen(w), SNOWMEN), SNOWMEN] if snowmen(w) < SNOWMEN else "· 돌쇠에게 돌아가자")
				else:
					parts.append("· 마을 동쪽 끝, 눈을 맞고 선 사내")
			if parts.size() == 1:
				return String(parts[0]).substr(2)
			return "\n".join(parts)
		"c4_cave":
			if not w.flags.get("dolsoe", false):
				return "돌쇠와 함께 가자"
			if not w.flags.get("cave_told", false):
				return "얼음낚시 아저씨에게 동굴 이야기를 듣자"
			return "남동쪽 얼음 동굴의 꽁꽁이"
		"c4_boss": return "온천 할멈에게 가 보자" if not w.flags.get("yeti_told", false) else "북동쪽 얼음 언덕 위, 설인 대장의 둥지"
		"c4_end": return "온천 할멈에게 가 보자" if not w.flags.get("c4_done", false) else "4장 끝"
	return ""


static func targets(w: Node) -> Dictionary:
	var who: Array = []
	match step(w):
		"c4_road": return {"who": [], "area": ["oasis", "snowfield", "termen"]}
		"c4_arrive": return {"who": ["온천 할멈"], "area": ["termen"]}
		"c4_case":
			for k: String in CLUES:
				if not w.flags.get(CLUES[k], false):
					who.append(k)
			if clues(w) >= 3:
				who.append("온천 할멈")
			if not w.flags.get("dolsoe", false) and (not w.flags.get("dolsoe_q", false) or snowmen(w) >= SNOWMEN):
				who.append("돌쇠")
			var area: Array = ["termen"]
			if w.flags.get("dolsoe_q", false) and not w.flags.get("dolsoe", false) and snowmen(w) < SNOWMEN:
				area.append("snowfield")
			return {"who": who, "area": area}
		"c4_cave":
			if not w.flags.get("cave_told", false) or not w.flags.get("dolsoe", false):
				return {"who": ["얼음낚시 아저씨"], "area": ["termen"]}
			return {"who": [], "area": ["icecave"]}
		"c4_boss":
			if not w.flags.get("yeti_told", false):
				return {"who": ["온천 할멈"], "area": ["termen"]}
			return {"who": [], "area": ["bathill", "yetinest"]}
		"c4_end":
			if not w.flags.get("c4_done", false):
				return {"who": ["온천 할멈"], "area": ["termen"]}
	return {"who": [], "area": []}


## 이야기 때문에 그 구역에 있는 사람(합류 전의 돌쇠)
static func extra_npcs(w: Node, area: String) -> Array:
	var out: Array = []
	if area != "termen" or w.flags.get("dolsoe", false) or not w.Story.at_least(w, "c4_arrive"):
		return out
	var spots: Dictionary = w._areas["termen"].get("spots", {})
	out.append({"who": "돌쇠", "pos": spots.get("dolsoe", Vector2(1660, 540)), "sheet": "res://art/dolsoe/dolsoe_02.png", "frame": 96,
		"idle": Vector2i(3, 2), "talk": Vector2i(1, 2), "scene": "4-2", "block": "",
		"acts": [{"cells": [Vector2i(1, 2)], "fps": 1, "time": 1.2}]})
	return out


static func talk(w: Node, who: String) -> Dictionary:
	var s := step(w)
	match who:
		"온천 할멈":
			if s == "c4_arrive":
				return {"lines": w.scene_lines("4-1").slice(ARRIVE_SPLIT), "first": true, "then": func() -> void:
					set_step(w, "c4_case")}
			if s == "c4_case":
				if clues(w) >= 3:
					return {"scene": "4-3", "block": "온천 할멈에게 보고", "first": true, "then": func() -> void: set_step(w, "c4_cave")}
				return {"lines": [{"t": "say", "who": who, "text": "낚시꾼 아저씨, 꼬마 눈송이, 상인한테 무슨 일인지 좀 물어봐 줄래?"}], "first": true}
			if s == "c4_cave":
				return {"lines": [{"t": "say", "who": who, "text": "그 녀석을 혼내려면 몸부터 덥혀야지. 동네 일 좀 도와주면서 기다려 봐."}]}
			if s == "c4_boss" and not w.flags.get("yeti_told", false):
				return {"scene": "4-6", "block": "온천 할멈 (의뢰 받기)", "first": true, "then": func() -> void:
					w.flags["yeti_told"] = true
					w._save()}
			if s == "c4_boss":
				return {"lines": [{"t": "say", "who": who, "text": "설인 대장은 북동쪽 얼음 언덕 꼭대기에 있어. 눈덩이는 돌쇠, 고함은 루루!"}]}
			if s == "c4_end" and not w.flags.get("c4_done", false):
				return {"scene": "4-9", "block": "온천 할멈", "first": true, "then": func() -> void: w.onsen_night()}
		"얼음낚시 아저씨", "꼬마 눈송이", "온천마을 상인":
			if s == "c4_case" and not w.flags.get(CLUES[who], false):
				return {"scene": "4-3", "block": BLOCK[who], "first": true, "then": func() -> void:
					w.flags[CLUES[who]] = true
					w._save()}
			if who == "얼음낚시 아저씨" and s == "c4_cave" and not w.flags.get("cave_told", false):
				if not w.flags.get("dolsoe", false):
					return {"lines": [{"t": "say", "who": who, "text": "남동쪽 얼음 동굴? 거긴 방패 든 친구 없이는 못 가. 동쪽 끝에 서 있는 그 사내 말이야."}], "first": true}
				return {"scene": "4-4", "block": "동굴 입구", "first": true, "then": func() -> void:
					w.flags["cave_told"] = true
					w._save()}
			if who == "꼬마 눈송이" and s == "c4_end":
				return {"lines": [{"t": "say", "who": who, "text": "설인 아저씨한테 물어봤어! \"우어어\"는 \"조심해\"래!"}]}
		"돌쇠":
			if w.flags.get("dolsoe", false):
				return {}
			if not w.flags.get("dolsoe_q", false):
				return {"scene": "4-2", "block": "", "first": true, "then": func() -> void:
					w.flags["dolsoe_q"] = true
					w.flags["snow_base"] = int(w.kills.get("snow", 0))
					w._save()}
			if snowmen(w) >= SNOWMEN:
				return {"scene": "4-2", "block": "끝", "first": true, "then": func() -> void:
					w.flags["dolsoe"] = true
					w.refresh_cast()
					w.after_join("dolsoe")}
			return {"scene": "4-2", "block": "진행 중", "first": true}
		"온천 여관 주인":
			if s == "c4_end":
				return {"lines": [{"t": "say", "who": who, "text": "물이 다시 뜨거워졌어요. 오늘 밤은 다들 푹 담그고 가세요."}]}
		"나무꾼":
			return {"lines": [{"t": "say", "who": who, "text": "온천이 식으니 장작이 두 배로 들어. 팔이 빠지겠어!"} if s != "c4_end" else
				{"t": "say", "who": who, "text": "온천이 데워졌으니 이제 장작은 반만 패도 되겠어. 남는 힘으로 눈사람이나 만들까."}]}
	return {}


static func set_step(w: Node, s: String) -> void:
	w.flags["step"] = s
	w.refresh_cast()
