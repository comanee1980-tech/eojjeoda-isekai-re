extends RefCounted
## 8장의 이야기 진행(국장). story7.gd와 같은 꼴. 플레이보다 컷신이 많다.
##
## 단계: c8_archive(7장 끝, 민원동 승강기 → 문서고: 8-1, 가운데 서가 8-2)
##       → c8_office(서가를 본 뒤. 골짜기 끝 문 → 국장실: 8-3 → 8-4 → 8-5 → 8-6 → 8-7 지는 싸움 → 8-8)
##       → c8_end(8-9 엘름 평원 풀밭에 혼자, 8장 끝)
## 표시: c8_lift(승강기가 문서고로 내려감), c8_in(8-1 첫머리), c8_bug(좀벌레를 처음 봄), c8_forms(8-2를 봄),
##       c8_alone(8-7에서 동료가 모두 사라짐), no_sword(검 두 자루를 회수당함), c8_done

const Story7 := preload("res://world/story7.gd")
const STEPS := ["c8_archive", "c8_office", "c8_end"]
## 8-7에서 국장이 반려하는 차례(대본 순서)와 그 순간을 알리는 연출 줄
const VANISH := [
	["dolsoe", "돌쇠가 사라진다"],
	["minari", "미나리가 풀을 꺼내다 사라진다"],
	["nana", "나나가 사라진다"],
	["kkubeok", "꾸벅이 사라진다"],
	["bonggu", "봉구가 사라진다"]]


static func step(w: Node) -> String:
	return w.flags.get("step", "")


static func active(w: Node) -> bool:
	return step(w) in STEPS


static func objective(w: Node) -> String:
	match step(w):
		"c8_archive":
			if not w.flags.get("c8_lift", false):
				return "홀 끝의 승강기로"
			return "종이 골짜기를 따라 내려가자"
		"c8_office": return "골짜기 끝, 문패 없는 문"
		"c8_end": return "8장 끝" if w.flags.get("c8_done", false) else ""
	return ""


static func targets(w: Node) -> Dictionary:
	match step(w):
		"c8_archive":
			if not w.flags.get("c8_lift", false):
				return {"who": [], "area": ["hall"]}
			return {"who": [], "area": ["archive"]}
		"c8_office": return {"who": [], "area": ["archive", "office"]}
	return {"who": [], "area": []}


static func extra_npcs(_w: Node, _area: String) -> Array:
	return []


static func talk(w: Node, who: String) -> Dictionary:
	return Story7.talk(w, who)          # 민원동·왕도 사람들은 7장 말 그대로


static func set_step(w: Node, s: String) -> void:
	w.flags["step"] = s
	w.refresh_cast()
