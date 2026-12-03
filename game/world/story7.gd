extends RefCounted
## 7장의 이야기 진행(번호표 4만 번). story6.gd와 같은 꼴.
##
## 단계: c7_road(6장 끝, 검문소 쇠창살 문 → 왕도 서쪽 성문, 7-1)
##       → c7_hall(광장 동쪽 전입 관리국 → 민원동: 7-2 창구가 돌고 돈다 → 규정집 7-3 → 창구를 차례로 44번까지)
##       → c7_exam(접수 완료. 홀 오른쪽 위 용사 자격 심사과 7-4 → 7-5)
##       → c7_boss(홀 끝 승강기 앞 창구 대리 스테이플 7-6)
##       → c7_end(7-7 근위대 → 7-8 계약 → 7-9 열쇠, 루루가 떠남 → 7장 끝)
## 표시: c7_gate(검문소 문), c7_hello(7-1), c7_hall_in(7-2 첫머리), c7_seen1·c7_seen3·c7_loop(돌고 도는 고리를 봄),
##       c7_reason(규정집을 읽고 사유서를 씀), c7_q(사유서 뒤 몇 번째 창구까지 했나), c7_slid(순서 틀림을 한 번 봄),
##       c7_sign18(18번 팻말을 뒤집음), c7_exam_seen, boss_staple, c7_done

const Story6 := preload("res://world/story6.gd")
const STEPS := ["c7_road", "c7_hall", "c7_exam", "c7_boss", "c7_end"]
## 사유서를 낸 뒤 도는 창구 순서(7-3)
const ORDER := ["2", "3", "4", "7", "11", "18", "44"]
## 창구에 붙은 말(7-3 "창구를 도는 중")
const CLOSED := ["8", "9", "10"]


static func step(w: Node) -> String:
	return w.flags.get("step", "")


static func active(w: Node) -> bool:
	return step(w) in STEPS


static func q(w: Node) -> int:
	return int(w.flags.get("c7_q", 0))


## 다음에 갈 창구 번호(사유서 뒤). 다 했으면 ""
static func next_counter(w: Node) -> String:
	if not w.flags.get("c7_reason", false):
		return ""
	var k := q(w)
	return ORDER[k] if k < ORDER.size() else ""


static func objective(w: Node) -> String:
	match step(w):
		"c7_road": return "검문소 쇠창살 문을 지나 왕도로"
		"c7_hall":
			if not w.flags.get("c7_hall_in", false):
				return "광장 동쪽, 호명판 아래 전입 관리국으로"
			if not w.flags.get("c7_seen1", false):
				return "민원은 순서대로. 1번 창구부터"
			if not w.flags.get("c7_seen3", false):
				return "확인 도장은 3번 창구"
			if not w.flags.get("c7_loop", false):
				return "접수증은 2번 창구"
			if not w.flags.get("c7_reason", false):
				return "창구가 서로를 요구한다. 왼쪽 벽의 규정집을 읽자"
			var n := next_counter(w)
			if n == "2":
				return "사유서를 들고 2번 창구로"
			if n == "7":
				return "7번 창구 (수입 인지)"
			if n == "18":
				return "18번 창구 (점심시간 팻말을 뒤집자)"
			return "%s번 창구" % n
		"c7_exam": return "홀 오른쪽 위 복도 끝, 용사 자격 심사과"
		"c7_boss": return "홀 끝, 승강기 앞의 책상"
		"c7_end": return "7장 끝" if w.flags.get("c7_done", false) else ""
	return ""


static func targets(w: Node) -> Dictionary:
	match step(w):
		"c7_road": return {"who": [], "area": ["checkpoint", "capital"]}
		"c7_hall":
			if not w.flags.get("c7_hall_in", false):
				return {"who": [], "area": ["capital"]}
			var who: Array = []
			if not w.flags.get("c7_seen1", false):
				who.append("1번 창구")
			elif not w.flags.get("c7_seen3", false):
				who.append("3번 창구")
			elif not w.flags.get("c7_loop", false):
				who.append("2번 창구")
			elif w.flags.get("c7_reason", false) and next_counter(w) != "":
				who.append(next_counter(w) + "번 창구")
			return {"who": who, "area": ["hall"]}
		"c7_exam", "c7_boss": return {"who": [], "area": ["hall"]}
	return {"who": [], "area": []}


## 이야기 때문에 그 구역에 있는 사람: 7-7부터 민원동의 근위대
static func extra_npcs(w: Node, area: String) -> Array:
	var out: Array = []
	if area == "hall" and w.flags.get("c7_guards", false):
		var spots: Dictionary = w._areas["hall"].get("spots", {})
		var at: Vector2 = spots.get("guards", Vector2(960, 700))
		out.append({"who": "근위대장 격식", "pos": at, "sheet": "res://art/npc/villagers_20.png", "frame": 96,
			"idle": Vector2i(0, 2), "talk": Vector2i(1, 2), "scene": "", "block": "", "acts": []})
		for k in 2:
			out.append({"who": "근위병", "pos": at + Vector2(-70 + 140 * k, 60), "sheet": "res://art/npc/villagers_21.png", "frame": 96,
				"idle": Vector2i(3, 1), "talk": Vector2i(3, 1), "scene": "", "block": "", "acts": []})
	return out


static func _say(who: String, text: String) -> Dictionary:
	return {"lines": [{"t": "say", "who": who, "text": text}]}


static func talk(w: Node, who: String) -> Dictionary:
	var s := step(w)
	if who.ends_with("번 창구"):
		return counter(w, who.trim_suffix("번 창구"))
	match who:
		"빵집 주인":
			return _say(who, "번호표 뽑으세요! 빵 하나에 한 장, 반 개에도 한 장. …저도 이게 이상한 줄은 알아요.")
		"번호표 할아버지":
			if w.flags.get("c7_done", false) or s == "c7_end":
				return _say(who, "1번이 대답을 안 한다고? 허허… 난 2번이라네. 삼십 년째 바로 다음이야.")
			return _say(who, "이거? 삼십 년 전에 뽑은 번호표야. 2번이지. 1번만 불리면 바로 내 차례라네.")
		"공원 아가씨":
			return _say(who, "의자에 앉는 데도 번호표가 있어요. 앉아서 기다리려고 줄을 서서 기다리는 거죠.")
		"근위대장 격식":
			return _say(who, "예법 제1조. 전하 앞에서는 발뒤꿈치를 맞춘다.")
		"근위병":
			return _say(who, "…(발뒤꿈치를 맞춘다)")
	return Story6.talk(w, who)        # 기다림 마을 사람들·뱃사공은 6장 말 그대로


## 창구에 말을 걸었다. n은 창구 번호(글자)
static func counter(w: Node, n: String) -> Dictionary:
	var s := step(w)
	var clerk := "창구 직원"
	if s != "c7_hall":
		return _say(clerk, "처리 완료. 다음 민원인.")
	if not w.flags.get("c7_reason", false):
		match n:
			"1":
				return {"lines": w.find_block("7-2", "1번 창구"), "first": not w.flags.get("c7_seen1", false), "then": func() -> void:
					w.flags["c7_seen1"] = true
					w._save()}
			"3":
				if w.flags.get("c7_seen1", false):
					return {"lines": w.find_block("7-2", "3번 창구"), "first": not w.flags.get("c7_seen3", false), "then": func() -> void:
						w.flags["c7_seen3"] = true
						w._save()}
			"4":
				if w.flags.get("c7_seen1", false):
					return _say(clerk, "전출 신청서. 3번 창구의 확인 도장 필요.")
			"2":
				if w.flags.get("c7_seen3", false):
					return {"lines": w.find_block("7-2", "2번 창구"), "first": not w.flags.get("c7_loop", false), "then": func() -> void:
						w.flags["c7_loop"] = true
						w.hud.show_tip("돌고 도는 창구", "4번은 3번이, 3번은 2번이, 2번은 4번이 필요하다.\n왼쪽 벽에 규정집이 붙어 있다. 가까이 가서 읽어 보자.")
						w._save()}
		if n == "1":
			return _say(clerk, "용건.")
		return {"lines": [{"t": "say", "who": clerk, "text": "순서 위반. 1번 창구로."}], "then": func() -> void: w.counter_slide()}
	# 사유서를 쓴 뒤: 정해진 순서대로
	var k := q(w)
	var want := next_counter(w)
	var done_idx := ORDER.find(n)
	if done_idx >= 0 and done_idx < k:
		return _say(clerk, "처리 완료. 다음 창구로.")
	if n == "1":
		return _say(clerk, "용건. …사유서? 2번 창구.")
	if n != want:
		return {"lines": [{"t": "say", "who": clerk, "text": "순서 위반. 1번 창구로."}], "then": func() -> void: w.counter_slide()}
	match n:
		"2":
			return {"lines": w.find_block("7-3", "다시 2번 창구"), "first": true, "then": func() -> void:
				w.items.erase("reason")
				w.counter_done(n)}
		"7":
			return {"lines": [{"t": "say", "who": clerk, "text": "수입 인지. 한 장 백 골드. …민원인 부담."}], "first": true, "then": func() -> void:
				w.gold = max(0, w.gold - 100)
				w.items["rstamp"] = 1
				w._float_text("-100 골드 · +수입 인지", w.player.global_position + Vector2(-50, -84), Color(1, 0.95, 0.7), "rstamp")
				w.counter_done(n)}
		"11":
			return {"lines": [{"t": "say", "who": clerk, "text": "수입 인지 확인. 처리."}], "first": true, "then": func() -> void:
				w.items.erase("rstamp")
				w.counter_done(n)}
		"18":
			return {"lines": [
				{"t": "stage", "text": "18번 창구 팻말에 \"점심시간\". 주인공이 팻말을 뒤집는다. 뒷면에 \"민원인이 직접 처리 가능\"."},
				{"t": "say", "who": "나", "text": "(도장은 서랍 안에 있습니다. 찍습니다.)", "inner": true}], "first": true, "then": func() -> void:
				w.flags["c7_sign18"] = true
				w.counter_done(n)}
		"44":
			return {"lines": w.find_block("7-3", "마지막 창구"), "first": true, "then": func() -> void:
				w.items["receipt"] = 1
				w.counter_done(n)
				set_step(w, "c7_exam")
				w.hud.show_tip("접수 완료, 처리 중", "접수만 되었다. 홀 오른쪽 위 복도 끝에 \"용사 자격 심사과\"가 있다.")
				w._save()}
	return {"lines": [{"t": "say", "who": clerk, "text": "확인. 처리."}], "first": true, "then": func() -> void: w.counter_done(n)}


static func set_step(w: Node, s: String) -> void:
	w.flags["step"] = s
	w.refresh_cast()
