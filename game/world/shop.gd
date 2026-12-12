extends RefCounted
## 상점(엘름하임 상인의 가판대, 2장 모렐 상인의 가판대). 설계 문서: 무기·갑옷은 구역마다 한 단계씩, 돈은 물약과 장비에 쓴다.
## 장비 상태는 world.flags["gear"] = {"weapon": id, "armor": id}, 가진 장비는 world.flags["owned"] = [id, ...]

const Quests := preload("res://world/quests.gd")
const Util := preload("res://core/util.gd")

## 장비: 칸, 이름, 공격(더하는 피해), 방어(받는 피해를 줄이는 %), 설명
const GEAR := {
	"sword": {"slot": "weapon", "name": "낡은 검", "atk": 0, "def": 0,
		"desc": "엘름 평원에서 눈을 떴을 때 곁에 있던 검.\n날이 무디다."},
	"sword2": {"slot": "weapon", "name": "엘름 철검", "atk": 5, "def": 0,
		"desc": "상인이 왕도에서 들여온 쇠 검.\n묵직하고 날이 잘 선다."},
	"sword3": {"slot": "weapon", "name": "실바렌 숲검", "atk": 10, "def": 0,
		"desc": "실바렌 숲 대장장이가 벼린 은빛 검.\n날을 따라 푸른 기운이 돈다."},
	"sword4": {"slot": "weapon", "name": "설원 서리검", "atk": 16, "def": 0,
		"desc": "테르멘 대장간에서 얼음물에 담금질한 검.\n날에 서리 무늬가 앉아 있다."},
	"dawnsword": {"slot": "weapon", "name": "새벽빛 검", "atk": 24, "def": 0,
		"desc": "가라앉은 신전 가장 깊은 곳에 꽂혀 있던 검. 안개 속에서도 새벽처럼 밝다.\n손잡이의 쪽지: \"문 앞까지 왔음. 검은 두고 감. 집에는 필요 없으니까.\"\n출근용 검은 허리에 찼다."},
	"woodsword": {"slot": "weapon", "name": "나무 검 \"동동 꺼\"", "atk": 0, "def": 0,
		"desc": "꼬마 동동이 빌려준 나무 검. 가볍다.
손잡이에 삐뚤빼뚤 \"동동 꺼\". 크면 돌려주기로 했다."},
	"suit": {"slot": "armor", "name": "구겨진 정장", "atk": 0, "def": 0,
		"desc": "막차에서 입던 그대로. 넥타이도 아직 매고 있다.\n막아 주는 건 없다."},
	"vest": {"slot": "armor", "name": "가죽 조끼", "atk": 0, "def": 15,
		"desc": "정장 위에 걸치는 질긴 가죽 조끼.\n받는 피해가 줄어든다."},
	"desert": {"slot": "armor", "name": "사막 여행자 겉옷", "atk": 0, "def": 25,
		"desc": "모래바람을 막는 두툼한 리넨 겉옷.\n앞을 터 두어서 넥타이는 그대로 보인다."},
	"dawn": {"slot": "armor", "name": "새벽빛 갑옷", "atk": 0, "def": 40,
		"desc": "얼음 동굴 가장 깊은 곳에서 빌린 갑옷. 얼음 속에서도 따뜻한 빛이 난다.\n안쪽 천 조각: \"돌아올 때 찾아가겠음. 분실 시 연락 바람.\"\n주인을 만나면 돌려주기로 했다."},
}

## 가판대마다: 이름, 인사, 파는 것, 사 주는 것. 값은 PRICE·BUYS_PRICE(설계: 2장은 검만 한 단계)
const SHOPS := {
	"상인": {"title": "상인의 가판대", "greet": "상인: 어서 옵쇼! 돈은 몬스터한테서 버시고!",
		"stock": ["pot", "sword2", "vest"], "buys": ["jelly", "carrot", "honey"]},
	"오아시스 상인": {"title": "오아시스 상인의 가판대", "greet": "오아시스 상인: 물 빼고 다 있습니다! 물은… 거북한테 물어보시오.",
		"stock": ["pot", "sword3", "desert"], "buys": ["cflower", "sting", "spore", "cap", "herb"]},
	"온천마을 상인": {"title": "온천마을 상인의 가판대", "greet": "온천마을 상인: 장사가 되든 안 되든 저는 여기 있죠! …사실 못 나가는 거예요.",
		"stock": ["pot", "sword4"], "buys": ["nose", "feather", "crystal", "cflower", "sting"]},
	"나루터 상인": {"title": "나루터 상인의 가판대", "greet": "나루터 상인: 칼은 없소. 생선이랑 밧줄이랑 물약뿐이오!",
		"stock": ["pot"], "buys": ["pearl", "ember", "jelly", "nose", "feather", "crystal"]},
	"작업복 입은 여자": {"title": "기다림 마을 가판대", "greet": "작업복 입은 여자: 공장에선 볼트를 조였는데, 여기선 물약 뚜껑을 조여요.",
		"stock": ["pot"], "buys": ["tusk", "sheet", "pearl", "ember", "jelly"]},
	"왕도 상인": {"title": "왕도 상점", "greet": "왕도 상인: 번호표는 필요 없어요. 여긴 제 가게니까. …관리국엔 비밀이에요.",
		"stock": ["pot"], "buys": ["wing", "dkey", "sheet", "tusk", "pearl"]},
	"모렐 상인": {"title": "모렐 상인의 가판대", "greet": "모렐 상인: 축제 전날엔 칼도 잘 팔리지!",
		"stock": ["pot", "sword3", "vest"], "buys": ["spore", "cap", "herb", "jelly", "honey"]},
}
const PRICE := {"pot": 15, "sword2": 150, "vest": 120, "sword3": 360, "desert": 420, "sword4": 620}
const BUYS_PRICE := {"jelly": 3, "carrot": 3, "honey": 5, "spore": 6, "cap": 6, "herb": 5, "cflower": 8, "sting": 9, "nose": 10, "feather": 10, "crystal": 11, "pearl": 13, "ember": 13, "tusk": 15, "sheet": 14, "wing": 16, "dkey": 18}


## 지금 연 가판대(world._shop_who)
static func shop(w: Node) -> Dictionary:
	return SHOPS.get(w._shop_who, SHOPS["상인"])


static func gear(w: Node) -> Dictionary:
	if not w.flags.has("gear"):
		w.flags["gear"] = {"weapon": "sword", "armor": "suit"}
	return w.flags["gear"]


static func owned(w: Node) -> Array:
	if not w.flags.has("owned"):
		w.flags["owned"] = ["sword", "suit"]
	return w.flags["owned"]


static func name_of(id: String) -> String:
	if GEAR.has(id):
		return GEAR[id]["name"]
	return Quests.NAMES.get(id, id)


static func desc_of(id: String) -> String:
	if GEAR.has(id):
		var g: Dictionary = GEAR[id]
		var s: String = g["desc"]
		if int(g["atk"]) > 0:
			s += "\n공격 +%d" % int(g["atk"])
		if int(g["def"]) > 0:
			s += "\n받는 피해 -%d%%" % int(g["def"])
		return s
	return Quests.DESC.get(id, "")


## 찬 장비를 주인공 수치에 넣는다.
static func apply(w: Node) -> void:
	var g := gear(w)
	w.player.weapon_atk = int(GEAR[g["weapon"]]["atk"])
	w.player.armor_cut = float(GEAR[g["armor"]]["def"]) / 100.0
	# 그림: 가죽 조끼·철검을 찼으면 그 차림의 판으로
	var parts: Array = []
	if g["armor"] in ["vest", "desert", "dawn"]:
		parts.append(g["armor"])
	if g["weapon"] in ["sword2", "sword3", "sword4", "dawnsword"]:
		parts.append(g["weapon"])
	w.player.set_outfit("_".join(parts))


## 찬다. 정말 바꿔 찼으면 true(새벽빛 검·갑옷을 정한 뒤에는 거절하고 까닭을 띄운다)
static func equip(w: Node, id: String) -> bool:
	if not GEAR.has(id) or not id in owned(w):
		return false
	if GEAR[id]["slot"] == "weapon" and id != "dawnsword" and w.flags.get("dawn_sword", false):
		w._float_text("새벽빛 검을 들기로 했다. 출근용 검은 허리에 있다", w.player.global_position + Vector2(-110, -96), Color(0.9, 0.9, 0.9))
		return false
	if GEAR[id]["slot"] == "armor" and id != "dawn" and w.flags.get("dawn_armor", false):
		w._float_text("새벽빛 갑옷은 주인을 만날 때까지 입고 가기로 했다", w.player.global_position + Vector2(-110, -96), Color(0.9, 0.9, 0.9))
		return false
	gear(w)[GEAR[id]["slot"]] = id
	apply(w)
	return true


## 상점 창의 줄들. tab: "buy" 사기, "sell" 팔기
static func rows(w: Node, tab: String) -> Array:
	var out: Array = []
	if tab == "buy":
		for id: String in shop(w)["stock"]:
			var r := {"id": id, "name": name_of(id), "desc": desc_of(id), "price": int(PRICE[id])}
			if GEAR.has(id) and id in owned(w):
				r["state"] = "equipped" if gear(w)[GEAR[id]["slot"]] == id else "owned"
			else:
				r["state"] = "buy" if w.gold >= int(PRICE[id]) else "poor"
			r["note"] = "가진 것 %d개" % int(w.items.get(id, 0)) if not GEAR.has(id) else _compare(w, id)
			out.append(r)
	else:
		for id: String in shop(w)["buys"]:
			var n: int = int(w.items.get(id, 0))
			out.append({"id": id, "name": name_of(id), "desc": desc_of(id) + "\n(의뢰에 쓸 것은 남겨 두자)", "price": int(BUYS_PRICE[id]),
				"state": "sell" if n > 0 else "none", "note": "가진 것 %d개" % n, "n": n})
	return out


## 지금 찬 것과 견주는 글: "공격 +5 (지금 +0)"
static func _compare(w: Node, id: String) -> String:
	var g: Dictionary = GEAR[id]
	var cur: Dictionary = GEAR[gear(w)[g["slot"]]]
	if g["slot"] == "weapon":
		return "공격 +%d  (지금 %s +%d)" % [int(g["atk"]), cur["name"], int(cur["atk"])]
	return "받는 피해 -%d%%  (지금 %s)" % [int(g["def"]), cur["name"]]


## 산다. 돌려주는 글은 화면에 잠깐 띄운다.
static func buy(w: Node, i: int) -> String:
	var stock: Array = shop(w)["stock"]
	if i < 0 or i >= stock.size():
		return ""
	var id: String = stock[i]
	var price: int = PRICE[id]
	if GEAR.has(id) and id in owned(w):
		return "%s 찼다" % Util.josa(name_of(id), "을", "를") if equip(w, id) else ""
	if w.gold < price:
		return "돈이 모자란다 (%d골드 더)" % (price - w.gold)
	w.gold -= price
	if GEAR.has(id):
		owned(w).append(id)
		if equip(w, id):
			return "%s 사서 바로 찼다" % Util.josa(name_of(id), "을", "를")
		return "%s 사서 가방에 넣었다" % Util.josa(name_of(id), "을", "를")
	w.items[id] = int(w.items.get(id, 0)) + 1
	return "%s 1개를 샀다" % name_of(id)


static func sell_all(w: Node, i: int) -> String:
	var ids: Array = shop(w)["buys"]
	if i < 0 or i >= ids.size():
		return ""
	var id: String = ids[i]
	var n: int = int(w.items.get(id, 0))
	if n <= 0:
		return "팔 것이 없다"
	w.items[id] = 0
	w.gold += n * int(BUYS_PRICE[id])
	return "%s %d개를 %d골드에 팔았다" % [name_of(id), n, n * int(BUYS_PRICE[id])]


static func sell(w: Node, i: int) -> String:
	var ids: Array = shop(w)["buys"]
	if i < 0 or i >= ids.size():
		return ""
	var id: String = ids[i]
	if int(w.items.get(id, 0)) <= 0:
		return "팔 것이 없다"
	w.items[id] = int(w.items[id]) - 1
	w.gold += int(BUYS_PRICE[id])
	return "%s 1개를 %d골드에 팔았다" % [name_of(id), int(BUYS_PRICE[id])]
