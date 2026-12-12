extends Control
## 화면 틀: 주인공 칸(왼쪽 위), 할 일(오른쪽 위), 동료 칸(왼쪽 아래), 지역 이름 띠, 보스 체력, 조작 안내.
## 모양은 모두 여기서 코드로 그린다(그림 파일 없음). world.gd는 값만 넘긴다.

const Util := preload("res://core/util.gd")

# 색
const INK := Color(0.08, 0.07, 0.11, 0.86)       # 칸 바탕
const INK2 := Color(0.14, 0.12, 0.18, 0.9)
const GOLD := Color(0.93, 0.78, 0.45)
const GOLD_DIM := Color(0.62, 0.5, 0.3)
const CREAM := Color(1.0, 0.96, 0.86)
const HP := Color(0.88, 0.25, 0.26)
const HP_HI := Color(1.0, 0.52, 0.48)
const SP := Color(0.42, 0.8, 0.36)
const SP_HI := Color(0.7, 0.95, 0.6)
const MP := Color(0.3, 0.52, 0.95)
const MP_HI := Color(0.6, 0.78, 1.0)
const READY := Color(0.45, 0.88, 0.5)
const WAIT := Color(0.95, 0.66, 0.28)

var _faces: Texture2D
var _faces2: Texture2D
var _faces3: Texture2D
var _faces4: Texture2D
var _faces5: Texture2D
var _pf: Texture2D            ## 주인공 칸 틀 그림
var _mf: Texture2D            ## 동료 칸 틀 그림
var _L: Dictionary            ## 틀 안의 자리(얼굴, 막대, 아이콘): data/ui_frames.json
const P_AT := Vector2(4, 4)   ## 주인공 칸 자리
var _t := 0.0

# 주인공
var _hp := 100.0
var _hp_max := 100.0
var _hp_lag := 100.0          ## 맞으면 하얗게 천천히 따라 줄어드는 막대
var _hurt_flash := 0.0
var _hp_text: Label
var _me_name: Label
var _sp := 100.0
var _sp_max := 100.0
var _mp := 60.0
var _mp_max := 60.0
var _tired := false
var _res_text: Array = []     ## 기력·마나 숫자
var _level := 1
var _exp_frac := 0.0
var _lvup := 0.0              ## 레벨 업 반짝임

# 할 일
var _quest := ""
var _quest_flash := 0.0
var _quest_head: Label
var _quest_text: Label
var _quest_count: Label
var _quest_prog := -1.0       ## 0–1, 수가 없으면 -1
var _quest_h := 0.0

# 동료: [{name, face, duty, ready(0–1), key}]
var _party: Array = []
var _party_labels: Array = []

# 지역 이름 띠
var _banner_name: Label
var _banner_sub: Label
var _banner_a := 0.0
var _banner_y := 0.0
var _banner_w := 200.0

# 보스
var _boss_on := false
var _boss_frac := 1.0
var _boss_label: Label
var _boss_note: Label

var _hint: Label
var _skills: Array = []       ## 주인공 기술: {name, key, mp, cool, lv, ok, why, desc}
var _buttons: Array = []      ## 이번에 그린 단추들: {rect, kind, idx, tip}
var _tip_title := ""          ## 도움말 카드
var _tip_text := ""
var _tip_t := 0.0
var _help := false            ## F1 도움말 판
var _help_text := ""
var _side: Array = []         ## 진행 중인 곁가지: {text, done, who}
var _gold := 0
var _pots := 0
var _board: Dictionary = {}   ## 게시판 창: {rows, rep_name, rep}. 비었으면 닫힘
var _skill_label: Label
var _skill_a := 0.0

# 작은 지도(오른쪽 위)와 큰 지도(M)
const MM := Rect2(474, 6, 160, 90)   ## 작은 지도 자리(구역 그림 1920×1080을 12분의 1로)
const QX := 6.0                      ## 할 일 칸 왼쪽(주인공 칸 아래)
const QY := 92.0                     ## 할 일 칸 맨 위
const QW := 150.0
var quest_folded := false            ## 할 일·마을 의뢰 칸을 접었는가(L 키, 머리 누르기)
var _map_tex: Texture2D
var _map_name := ""
var _map_me := Vector2.ZERO
var _map_dir := Vector2.DOWN
var _map_dots: Array = []     ## {p, kind, label, mark}
var _big_map := false

# 가방 창(I)
const ICON := Util.ITEM_ICON
var _icons: Texture2D
var _mon_icons: Texture2D
var _gear_icons: Texture2D
var _drop_icons: Texture2D
var _auto := true             ## 동료 기술 자동
var _auto_show := false       ## 동료가 있을 때만 단추를 그린다
var _shop: Dictionary = {}    ## 상점 창: {tab, rows, gold, msg, msg_t}. 비었으면 닫힘
var bag_page := 0             ## 가방 물건이 스무 칸을 넘으면 몇 쪽째인가
var _bag: Dictionary = {}     ## {items: [{id, name, n, desc}], stats, skills, gold}. 비었으면 닫힘


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_faces = load("res://art/portrait/portrait_01.png")
	_faces2 = load("res://art/portrait/portrait_04.png")
	_faces3 = load("res://art/portrait/portrait_05.png")
	_faces4 = load("res://art/portrait/portrait_06.png") if ResourceLoader.exists("res://art/portrait/portrait_06.png") else _faces3
	_faces5 = load("res://art/portrait/portrait_07.png") if ResourceLoader.exists("res://art/portrait/portrait_07.png") else _faces4
	if ResourceLoader.exists("res://art/item/items.png"):
		_icons = load("res://art/item/items.png")
	if ResourceLoader.exists("res://art/item/gear.png"):
		_gear_icons = load("res://art/item/gear.png")
	if ResourceLoader.exists("res://art/item/monsters.png"):
		_mon_icons = load("res://art/item/monsters.png")
	_pf = load("res://art/ui/player_frame.png")
	_mf = load("res://art/ui/member_frame.png")
	_L = Util.read_json("res://data/ui_frames.json")

	# 주인공 이름은 틀의 놋쇠 명판 위에(어두운 글씨로 새긴 것처럼)
	_me_name = _label(9, Color(0.27, 0.16, 0.06), P_AT + Vector2(66, 7))
	_me_name.size = Vector2(93, 12)
	_me_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_me_name.text = "대리"
	var hb: Array = _L["player_frame"]["bars"][0]
	_hp_text = _label(7, CREAM, P_AT + Vector2(hb[0] + 2, hb[1] - 1), 2)
	_hp_text.size = Vector2(hb[2] - 6, 10)
	# 기력·마나 숫자: 가는 막대 위에 테두리 글씨로 얹는다
	for k in [1, 2]:
		var b: Array = _L["player_frame"]["bars"][k]
		var l := _label(7, CREAM, P_AT + Vector2(b[0] + 2, b[1] - 4), 2)
		l.size = Vector2(b[2] - 6, 10)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		_res_text.append(l)
	_hp_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	_quest_head = _label(8, GOLD, Vector2(0, 0))
	_quest_head.text = "할 일"
	_quest_text = _label(8, CREAM, Vector2(0, 0))
	_quest_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_quest_text.size = Vector2(QW - 20.0, 14)
	_quest_text.add_theme_constant_override("paragraph_spacing", 0)    # 할 일이 여러 줄일 때 줄 사이를 좁게
	_quest_text.add_theme_constant_override("line_spacing", 1)
	_quest_count = _label(8, CREAM, Vector2(0, 0))
	_quest_count.size = Vector2(40, 10)
	_quest_count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	_banner_name = _label(18, CREAM, Vector2(0, 0), 5)
	_banner_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner_name.size = Vector2(640, 24)
	_banner_sub = _label(9, GOLD, Vector2(0, 0), 3)
	_banner_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner_sub.size = Vector2(640, 12)

	_boss_label = _label(10, CREAM, Vector2(170, 34), 4)
	_boss_label.size = Vector2(300, 14)
	_boss_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_boss_note = _label(8, GOLD, Vector2(170, 60), 3)
	_boss_note.size = Vector2(300, 10)
	_boss_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	_skill_label = _label(16, Color(1, 0.92, 0.55), Vector2(0, 150), 5)
	_skill_label.size = Vector2(640, 22)
	_skill_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_skill_label.modulate.a = 0.0

	_hint = _label(8, Color(1, 1, 1, 0.55), Vector2(0, 349), 3)
	_hint.size = Vector2(634, 10)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_hint.text = "F1 도움말"


func _label(size: int, color: Color, at: Vector2, outline: int = 0) -> Label:
	var l := Util.label(size, color)
	if outline > 0:
		l.add_theme_color_override("font_outline_color", Color(0.06, 0.04, 0.04))
		l.add_theme_constant_override("outline_size", outline)
	l.position = at
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)
	return l


# ------------------------------------------------------------------ 값 받기
func set_stamina(sp: float, sp_max: float, mp: float, mp_max: float, tired: bool) -> void:
	_sp = sp
	_sp_max = max(1.0, sp_max)
	_mp = mp
	_mp_max = max(1.0, mp_max)
	_tired = tired


## 주인공에게 걸린 것: [{id, left}] (독, 움찔, 응원, 박자)
var _status: Array = []


func set_status(list: Array) -> void:
	_status = list


func set_level(level: int, frac: float) -> void:
	if level > _level:
		_lvup = 2.0
	_level = level
	_exp_frac = clamp(frac, 0.0, 1.0)
	_me_name.text = "대리 · Lv %d" % level


func set_player(hp: int, hp_max: int) -> void:
	if float(hp) < _hp:
		_hurt_flash = 0.35
	_hp = hp
	_hp_max = max(1, hp_max)


func set_quest(text: String) -> void:
	text = text.replace(char(13), "")       # 윈도우 줄바꿈이 빈 줄을 하나 더 만들지 않게
	if text == _quest:
		return
	_quest = text
	_quest_flash = 1.2 if text != "" else 0.0
	# "슬라임 잡기 3 / 5" 처럼 수가 있으면 막대로 보여 준다
	var re := RegEx.new()
	re.compile("^(.*?)\\s*(\\d+)\\s*/\\s*(\\d+)$")
	var m := re.search(text)
	if m:
		_quest_text.text = m.get_string(1)
		_quest_count.text = "%s / %s" % [m.get_string(2), m.get_string(3)]
		_quest_prog = float(m.get_string(2)) / max(1.0, float(m.get_string(3)))
	else:
		_quest_text.text = text
		_quest_count.text = ""
		_quest_prog = -1.0


## 동료 목록. 칸마다 {name, face(얼굴 칸 번호), duty, ready(0–1), key}
func set_party(list: Array) -> void:
	_party = list
	while _party_labels.size() < list.size():
		var n := _label(8, Color(0.27, 0.16, 0.06), Vector2.ZERO)
		var d := _label(7, GOLD, Vector2.ZERO, 2)
		var k := _label(8, Color(0.27, 0.16, 0.06), Vector2.ZERO)
		k.size = Vector2(12, 12)
		k.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_party_labels.append([n, d, k])
	for i in _party_labels.size():
		var on := i < list.size()
		for l: Label in _party_labels[i]:
			l.visible = on
		if on:
			var o := _member_at(i)
			_party_labels[i][0].text = list[i]["name"]
			_party_labels[i][0].position = o + Vector2(38, 4)
			_party_labels[i][0].size = Vector2(40, 10)
			_party_labels[i][0].horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			_party_labels[i][1].text = ""
			_party_labels[i][1].position = o + Vector2(76, 4)
			_party_labels[i][2].text = str(list[i]["key"])
			_party_labels[i][2].position = o + Vector2(5, 3)


## 지역 이름 띠를 띄운다. "엘름 평원 · 동쪽"이면 큰 글씨는 "엘름 평원", 작은 글씨는 "동쪽".
func show_area(full_name: String, sub_default: String = "") -> void:
	var parts := full_name.split(" · ")
	_banner_name.text = parts[0]
	_banner_sub.text = parts[1] if parts.size() > 1 else sub_default
	_banner_w = max(150.0, _banner_name.get_minimum_size().x + 70.0)
	var tw := create_tween()
	_banner_a = 0.0
	_banner_y = -10.0
	tw.tween_property(self, "_banner_a", 1.0, 0.45)
	tw.parallel().tween_property(self, "_banner_y", 0.0, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(2.0)
	tw.tween_property(self, "_banner_a", 0.0, 0.8)


func set_boss(on: bool, name: String = "", frac: float = 1.0, note: String = "") -> void:
	_boss_on = on
	_boss_frac = clamp(frac, 0.0, 1.0)
	_boss_label.text = name
	_boss_note.text = note
	_boss_label.visible = on
	_boss_note.visible = on


func set_side(list: Array) -> void:
	_side = list


func set_wallet(gold: int, pots: int) -> void:
	_gold = gold
	_pots = pots


## 구역이 바뀌면 지도 그림과 이름을 바꾼다.
func set_map(tex: Texture2D, area_name: String) -> void:
	_map_tex = tex
	_map_name = area_name


## 매 칸 주인공 자리와 점들을 넘겨받는다.
func set_map_dots(me: Vector2, dir: Vector2, dots: Array) -> void:
	_map_me = me
	_map_dir = dir
	_map_dots = dots


func set_big_map(on: bool) -> void:
	_big_map = on


func big_map_open() -> bool:
	return _big_map


func show_bag(d: Dictionary) -> void:
	if _bag.is_empty():
		bag_page = 0              # 새로 열면 첫 쪽부터
	_bag = d


func hide_bag() -> void:
	_bag = {}


func set_auto(on: bool, show: bool) -> void:
	_auto = on
	_auto_show = show


## 동료 바꾸기 창: {members: [{id, name, face, lv, duty, rest}]}. 비었으면 닫힘
var _lineup: Dictionary = {}
var _lineup_can := false        ## 동료가 넷 이상이라 바꿀 수 있다


func set_lineup_can(on: bool) -> void:
	_lineup_can = on


func show_lineup(d: Dictionary) -> void:
	_lineup = d


func lineup_open() -> bool:
	return not _lineup.is_empty()


func _draw_lineup() -> void:
	draw_rect(Rect2(0, 0, 640, 360), Color(0, 0, 0, 0.5))
	var ms: Array = _lineup["members"]
	var cw := 112.0
	var box := Rect2(320.0 - (ms.size() * (cw + 8.0) + 16.0) / 2.0, 70, ms.size() * (cw + 8.0) + 16.0, 196)
	_panel(box, GOLD, Color(0.13, 0.1, 0.08, 0.98))
	_txt(box.position + Vector2(14, 20), "동료 바꾸기", 13, GOLD)
	_txt(Vector2(box.end.x - 200, box.position.y + 19), "같이 싸우는 동료는 셋 · 쉴 사람을 누른다", 8, Color(CREAM, 0.75), true, 186, HORIZONTAL_ALIGNMENT_RIGHT)
	for i in ms.size():
		var m: Dictionary = ms[i]
		var r := Rect2(box.position + Vector2(12 + i * (cw + 8.0), 32), Vector2(cw, 136))
		var rest: bool = m["rest"]
		var hot := r.has_point(get_local_mouse_position())
		draw_rect(r, Color(0.2, 0.15, 0.11) if not rest else Color(0.1, 0.09, 0.1))
		draw_rect(r, (GOLD if hot else (Color(0.35, 0.3, 0.3) if rest else GOLD_DIM)), false, 1.0)
		# 얼굴
		var n: int = m["face"]
		var sheet: Texture2D = _face_sheet(n)
		n = n % 10
		var fr := Rect2(r.position + Vector2((cw - 64.0) / 2.0, 8), Vector2(64, 64))
		draw_rect(fr.grow(1), GOLD_DIM)
		draw_texture_rect_region(sheet, fr, Rect2((n % 3) * 96 + 8, (n / 3) * 96 + 2, 80, 80), Color(1, 1, 1) if not rest else Color(0.5, 0.5, 0.55))
		_txt(Vector2(r.position.x, r.position.y + 86), m["name"], 11, CREAM if not rest else Color(0.65, 0.63, 0.6), true, cw, HORIZONTAL_ALIGNMENT_CENTER)
		_txt(Vector2(r.position.x, r.position.y + 99), "Lv %d · %s" % [int(m["lv"]), m["duty"]], 8, Color(CREAM, 0.7), true, cw, HORIZONTAL_ALIGNMENT_CENTER)
		var tag := Rect2(r.position + Vector2(10, 108), Vector2(cw - 20, 18))
		draw_rect(tag, Color(0.3, 0.55, 0.3) if not rest else Color(0.4, 0.36, 0.33))
		draw_rect(tag, Color(0.1, 0.07, 0.04), false, 1.0)
		_txt(Vector2(tag.position.x, tag.position.y + 13), ("%d번 · 같이 싸움" % int(m["slot"])) if not rest else "쉬는 중", 9, Color.WHITE, true, tag.size.x, HORIZONTAL_ALIGNMENT_CENTER)
		_buttons.append({"rect": r, "kind": "lineup_pick", "idx": i,
			"tip": ("%s 쉬게 한다\n지금 쉬는 동료가 대신 같이 싸운다." % m["name"]) if not rest else ("%s 쉬는 중\n다른 동료를 누르면 그 동료 대신 같이 싸운다." % m["name"])})
	var cb := Rect2(Vector2(box.end.x - 70, box.end.y - 24), Vector2(58, 16))
	draw_rect(cb, INK2)
	draw_rect(cb, GOLD_DIM, false, 1.0)
	_txt(Vector2(cb.position.x, cb.position.y + 12), "닫기", 9, CREAM, true, cb.size.x, HORIZONTAL_ALIGNMENT_CENTER)
	_buttons.append({"rect": cb, "kind": "lineup_close", "idx": 0, "tip": "닫기 [Esc]"})
	_txt(Vector2(box.position.x + 14, box.end.y - 12), "V 키로도 차례로 바꾼다 · 싸우는 중에도 바꿀 수 있다", 8, Color(CREAM, 0.6))


func show_shop(d: Dictionary) -> void:
	var keep_msg: String = _shop.get("msg", "")
	var keep_t: float = _shop.get("msg_t", 0.0)
	_shop = d
	if not d.has("msg") and not d.is_empty():
		_shop["msg"] = keep_msg
		_shop["msg_t"] = keep_t


func shop_say(msg: String) -> void:
	if not _shop.is_empty():
		_shop["msg"] = msg
		_shop["msg_t"] = 2.5


func shop_open() -> bool:
	return not _shop.is_empty()


func bag_open() -> bool:
	return not _bag.is_empty()


## 휴대폰 화면: {} 이면 닫힘. {"from", "lines"} 잠금 화면에 떠 있는 알림
var _phone: Dictionary = {}


func show_phone(d: Dictionary) -> void:
	if not d.is_empty() and d != _phone:
		preload("res://core/sound.gd").play("phone_noti" if _phone.is_empty() else "phone_send", -2.0)
	_phone = d


func phone_open() -> bool:
	return not _phone.is_empty()


func show_board(rows: Array, rep_name: String, rep: int, title: String = "엘름하임 게시판") -> void:
	_board = {"rows": rows, "rep_name": rep_name, "rep": rep, "title": title}


func hide_board() -> void:
	_board = {}


func set_skills(list: Array) -> void:
	_skills = list


## 처음 해 보는 사람에게 보여 주는 도움말 카드(10초 뒤 사라진다).
func show_tip(title: String, text: String) -> void:
	_tip_title = title
	_tip_text = text
	_tip_t = 10.0


func toggle_help(text: String) -> void:
	_help = not _help
	_help_text = text


## 그 자리의 단추. 없으면 빈 사전.
func button_at(p: Vector2) -> Dictionary:
	for b: Dictionary in _buttons:
		if (b["rect"] as Rect2).has_point(p):
			return b
	return {}


func mouse_on_button() -> bool:
	return not button_at(get_local_mouse_position()).is_empty()


## 필살기 이름을 화면 가운데에 크게 띄운다.
func show_skill(text: String) -> void:
	_skill_label.text = text
	var tw := create_tween()
	_skill_label.modulate.a = 0.0
	_skill_label.scale = Vector2(1, 1)
	tw.tween_property(_skill_label, "modulate:a", 1.0, 0.15)
	tw.tween_interval(1.1)
	tw.tween_property(_skill_label, "modulate:a", 0.0, 0.5)


func set_hint_visible(on: bool) -> void:
	_hint.visible = on


# ------------------------------------------------------------------ 그리기
func _process(delta: float) -> void:
	_t += delta
	_hurt_flash = max(0.0, _hurt_flash - delta)
	_lvup = max(0.0, _lvup - delta)
	_tip_t = max(0.0, _tip_t - delta)
	_quest_flash = max(0.0, _quest_flash - delta)
	_hp_lag = move_toward(_hp_lag, _hp, 40.0 * delta) if _hp_lag > _hp else _hp
	_hp_text.text = "%d / %d" % [int(_hp), int(_hp_max)]
	if _res_text.size() == 2:
		_res_text[0].text = "%d / %d" % [int(_sp), int(_sp_max)]
		_res_text[1].text = "%d / %d" % [int(_mp), int(_mp_max)]
	# 할 일 칸 자리
	var qx := QX
	_quest_head.position = Vector2(qx + 16, QY + 1)
	_quest_text.position = Vector2(qx + 7, QY + 13)
	_quest_h = 20.0 + max(11.0, _quest_text.get_minimum_size().y)
	if _quest_prog >= 0.0:
		_quest_h += 10.0
	_quest_count.position = Vector2(qx + QW - 44.0, QY + _quest_h - 11.0)
	if quest_folded:
		_quest_h = 16.0
	for l: Label in [_quest_head, _quest_text, _quest_count]:
		l.visible = _quest != "" and not _big_map and _bag.is_empty() and _board.is_empty() and _shop.is_empty() and _lineup.is_empty() \
			and (l == _quest_head or not quest_folded)
	# 띠
	var by := 54.0 + _banner_y
	_banner_name.position = Vector2(0, by - 2)
	_banner_sub.position = Vector2(0, by + 22)
	_banner_name.modulate.a = _banner_a if not _boss_on else 0.0
	_banner_sub.modulate.a = _banner_a if not _boss_on else 0.0
	# 가방·큰 지도가 열리면 화면 틀의 글씨(라벨)는 숨긴다(창 위로 비치지 않게)
	var cover := _big_map or not _bag.is_empty() or not _board.is_empty() or not _shop.is_empty() or not _lineup.is_empty()
	for ch in get_children():
		if ch is Label:
			(ch as Label).self_modulate.a = 0.0 if cover else 1.0
	queue_redraw()


func _draw() -> void:
	_buttons.clear()
	_draw_player()
	if _quest != "":
		_draw_quest()
	for i in _party.size():
		_draw_member(i, _party[i])
		_draw_member_skills(i, _party[i])
	_draw_skill_bar()
	if _auto_show and not _party.is_empty():
		_draw_auto()
	_draw_side()
	_draw_wallet()
	_draw_minimap()
	var cover := _big_map or not _bag.is_empty() or not _board.is_empty() or not _shop.is_empty() or not _lineup.is_empty()
	if _banner_a > 0.01 and not cover and not _boss_on:     # 보스 체력 막대와 겹치지 않게
		_draw_banner()
	if _boss_on:
		_draw_boss()
	if not _board.is_empty():
		_draw_board()
	if not _shop.is_empty():
		_draw_shop()
	if _big_map:
		_draw_big_map()
	if not _bag.is_empty():
		_draw_bag()
	if not _phone.is_empty():
		_draw_phone()
	if not _lineup.is_empty():
		_draw_lineup()
	if _tip_t > 0.0 and not cover:
		_draw_tip()
	if _help:
		_draw_help()
	var hb := button_at(get_local_mouse_position())
	if not hb.is_empty():
		_draw_tooltip(hb)


func _panel(r: Rect2, border: Color = GOLD_DIM, bg: Color = INK) -> void:
	# 그림자, 바탕, 테두리, 안쪽 밝은 선
	draw_rect(Rect2(r.position + Vector2(1, 2), r.size), Color(0, 0, 0, 0.35))
	draw_rect(r, bg)
	draw_rect(r, border, false, 1.0)
	draw_line(r.position + Vector2(1, 1), Vector2(r.end.x - 1, r.position.y + 1), Color(1, 1, 1, 0.08), 1.0)
	# 네 귀퉁이 장식
	for c: Vector2 in [r.position, Vector2(r.end.x - 3, r.position.y), Vector2(r.position.x, r.end.y - 3), r.end - Vector2(3, 3)]:
		draw_rect(Rect2(c, Vector2(3, 3)), border)


## 얼굴 번호: 0–9 첫 판, 10–19 둘째(2장), 20–29 셋째(3장), 30– 넷째(4장)
func _face_sheet(n: int) -> Texture2D:
	return _faces if n < 10 else (_faces2 if n < 20 else (_faces3 if n < 30 else (_faces4 if n < 40 else _faces5)))


func _face(n: int, r: Rect2) -> void:
	draw_rect(r.grow(1), GOLD_DIM)
	draw_rect(r, INK2)
	draw_texture_rect_region(_faces, r, Rect2((n % 3) * 96 + 8, (n / 3) * 96 + 4, 80, 80))


func _bar(r: Rect2, frac: float, col: Color, hi: Color, lag: float = -1.0) -> void:
	draw_rect(r.grow(1), Color(0, 0, 0, 0.6))
	draw_rect(r, Color(0.2, 0.17, 0.22))
	if lag > frac:
		draw_rect(Rect2(r.position, Vector2(r.size.x * lag, r.size.y)), Color(1, 0.95, 0.85, 0.85))
	var w: float = r.size.x * clamp(frac, 0.0, 1.0)
	if w > 0.5:
		draw_rect(Rect2(r.position, Vector2(w, r.size.y)), col)
		draw_rect(Rect2(r.position, Vector2(w, max(1.0, r.size.y * 0.35))), hi)


func _draw_player() -> void:
	var L: Dictionary = _L["player_frame"]
	var o := P_AT
	# 얼굴과 막대를 먼저 그리고 틀을 위에 얹는다(틀의 그 자리는 뚫려 있다)
	var pr: Array = L["portrait"]
	var face_r := Rect2(o + Vector2(pr[0], pr[1]), Vector2(pr[2], pr[3])).grow(1)
	draw_rect(face_r, Color(0.22, 0.17, 0.14))
	draw_texture_rect_region(_faces, face_r, Rect2(8, 2, 80, 80))
	if _hurt_flash > 0.0:
		draw_rect(face_r, Color(1, 0.2, 0.2, 0.5 * _hurt_flash / 0.35))
	var frac := _hp / _hp_max
	var col := HP if frac > 0.3 else HP.lerp(Color(1, 0.2, 0.2), 0.5 + 0.5 * sin(_t * 8.0))
	var sc := SP if not _tired else SP.lerp(Color(0.9, 0.85, 0.3), 0.5 + 0.5 * sin(_t * 14.0))
	var bars: Array = L["bars"]
	_slot_bar(o, bars[0], frac, col, HP_HI, _hp_lag / _hp_max)
	_slot_bar(o, bars[1], _sp / _sp_max, sc, SP_HI)
	_slot_bar(o, bars[2], _mp / _mp_max, MP, MP_HI)
	draw_texture(_pf, o)
	# 경험치 막대: 칸 바로 아래 가는 금색 줄
	var fw: float = L["size"][0]
	var fh: float = L["size"][1]
	var er := Rect2(o + Vector2(10, fh + 1), Vector2(fw - 20, 3))
	draw_rect(er.grow(1), Color(0, 0, 0, 0.7))
	draw_rect(er, Color(0.2, 0.16, 0.12))
	draw_rect(Rect2(er.position, Vector2(er.size.x * _exp_frac, er.size.y)), Color(1, 0.84, 0.35))
	if _lvup > 0.0:
		var a: float = min(1.0, _lvup)
		draw_rect(Rect2(o, Vector2(fw, fh)).grow(2), Color(1, 0.9, 0.4, a), false, 2.0)
		draw_string(Util.font(), o + Vector2(fw + 6, 30), "레벨 업!", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1, 0.92, 0.5, a))
	# 막대 옆 작은 구멍의 아이콘: 하트, 번개(기력), 물방울(마나)
	var ic: Array = L["icons"]
	if ic.size() >= 3:
		_heart(o + _center(ic[0]) + Vector2(0, 0.5), 1.4)
		_bolt(o + _center(ic[1]), SP)
		_drop(o + _center(ic[2]), MP)


func _center(r: Array) -> Vector2:
	return Vector2(r[0] + r[2] / 2.0, r[1] + r[3] / 2.0)


## 틀의 막대 자리에 막대를 채운다(자리보다 1픽셀 크게 그려 틀 가장자리 밑으로 들어가게).
func _slot_bar(o: Vector2, r: Array, frac: float, col: Color, hi: Color, lag: float = -1.0) -> void:
	var rr := Rect2(o + Vector2(r[0], r[1]), Vector2(r[2], r[3])).grow(1)
	draw_rect(rr, Color(0.12, 0.08, 0.08))
	if lag > frac:
		draw_rect(Rect2(rr.position, Vector2(rr.size.x * clamp(lag, 0.0, 1.0), rr.size.y)), Color(1, 0.93, 0.8))
	var w: float = rr.size.x * clamp(frac, 0.0, 1.0)
	if w > 0.5:
		draw_rect(Rect2(rr.position, Vector2(w, rr.size.y)), col)
		draw_rect(Rect2(rr.position, Vector2(w, max(1.0, floor(rr.size.y * 0.4)))), hi)
		draw_rect(Rect2(rr.position + Vector2(0, rr.size.y - 1), Vector2(w, 1)), col.darkened(0.35))


func _bolt(c: Vector2, col: Color) -> void:
	draw_colored_polygon(PackedVector2Array([c + Vector2(0.8, -2.6), c + Vector2(-1.6, 0.4), c + Vector2(0, 0.4),
		c + Vector2(-0.8, 2.6), c + Vector2(1.6, -0.4), c + Vector2(0, -0.4)]), col)


func _drop(c: Vector2, col: Color) -> void:
	draw_circle(c + Vector2(0, 0.6), 1.6, col)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-1.5, 0.3), c + Vector2(1.5, 0.3), c + Vector2(0, -2.6)]), col)


func _heart(c: Vector2, s: float) -> void:
	draw_circle(c + Vector2(-s, -s * 0.5), s, HP)
	draw_circle(c + Vector2(s, -s * 0.5), s, HP)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-s * 2, -s * 0.3), c + Vector2(s * 2, -s * 0.3), c + Vector2(0, s * 2)]), HP)


func _draw_quest() -> void:
	var qx := QX
	var r := Rect2(qx, QY, QW, _quest_h)
	var border := GOLD_DIM.lerp(GOLD, min(1.0, _quest_flash))
	_panel(r, border)
	# 머리: 마름모 표시와 "할 일"
	var d := Vector2(qx + 9, QY + 7)
	draw_colored_polygon(PackedVector2Array([d + Vector2(0, -3), d + Vector2(3, 0), d + Vector2(0, 3), d + Vector2(-3, 0)]), GOLD)
	if not quest_folded:
		draw_line(Vector2(qx + 38, QY + 7), Vector2(r.end.x - 30, QY + 7), Color(GOLD_DIM, 0.6), 1.0)
	if _quest_flash > 0.0:
		draw_rect(r, Color(1, 0.9, 0.5, 0.12 * _quest_flash))
	# 접기 단추(머리 오른쪽): ▾ 펼침 · ▸ 접힘
	var fb := Rect2(Vector2(r.end.x - 26, QY + 2), Vector2(23, 11))
	var hot := Rect2(qx, QY, QW, 16).has_point(get_local_mouse_position())
	draw_rect(fb, INK2 if not hot else Color(0.3, 0.25, 0.15))
	draw_rect(fb, GOLD_DIM, false, 1.0)
	var c := fb.position + Vector2(8, 6)
	if quest_folded:
		draw_colored_polygon(PackedVector2Array([c + Vector2(-2, -3), c + Vector2(3, 0), c + Vector2(-2, 3)]), GOLD)
	else:
		draw_colored_polygon(PackedVector2Array([c + Vector2(-3, -2), c + Vector2(3, -2), c + Vector2(0, 3)]), GOLD)
	_txt(fb.position + Vector2(13, 10), "L", 7, Color(CREAM, 0.7))
	_buttons.append({"rect": Rect2(qx, QY, QW, 16), "kind": "quest_fold", "idx": 0,
		"tip": "할 일 칸 접기/펴기 [L]\n접으면 할 일과 마을 의뢰가 한 줄로 줄어든다."})
	if quest_folded:
		var n_side: int = _side.size()
		if n_side > 0:
			_txt(Vector2(qx + 40, QY + 10), "마을 의뢰 %d" % n_side, 7, Color(CREAM, 0.6))
		return
	_buttons.append({"rect": Rect2(qx, QY + 16, QW, _quest_h - 16.0), "kind": "quest_goal", "idx": 0,
		"tip": "누르면 잠깐 길 안내 화살표가 나온다\nF8: 누를 때만 · 늘 켬 · 끔"})
	if _quest_prog >= 0.0:
		_bar(Rect2(qx + 8, QY + _quest_h - 8.0, QW - 52.0, 4), _quest_prog, READY if _quest_prog >= 1.0 else GOLD, Color(1, 1, 1, 0.35))


## 할 일 칸 아래: 진행 중인 곁가지 의뢰
func _draw_side() -> void:
	if _side.is_empty() or quest_folded:
		return
	var qx := QX
	var y := QY + (_quest_h + 3.0 if _quest != "" else 0.0)
	var n: int = min(_side.size(), 5)
	var r := Rect2(qx, y, QW, 13 + n * 11)
	var hover: Dictionary = {}
	var hover_y := 0.0
	_panel(r, GOLD_DIM, Color(0.08, 0.07, 0.11, 0.72))
	_txt(r.position + Vector2(7, 10), "마을 의뢰", 7, GOLD)
	for k in n:
		var s: Dictionary = _side[k]
		var col := Color(0.6, 1, 0.6) if s["done"] else CREAM
		var ix := 10.0
		if s.get("item", "") != "":
			_icon(s["item"], Rect2(r.position + Vector2(6, 12 + k * 11), Vector2(10, 10)))
			ix = 18.0
		# 끝낸 의뢰는 오른쪽에 "누구에게"를 붙이고, 이름이 길면 "…"로 줄여 겹치지 않게
		var who_txt: String = (String(s["who"]) + "에게") if s["done"] else ""
		var who_w: float = Util.font().get_string_size(who_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 7).x if who_txt != "" else 0.0
		var line: String = ("✔ " if s["done"] else ("" if ix > 10.0 else "· ")) + String(s["text"]).replace("  (찾음)", "")
		var room: float = r.size.x - ix - 8.0 - (who_w + 6.0 if who_txt != "" else 0.0)
		while line.length() > 2 and Util.font().get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, 7).x > room:
			line = line.substr(0, line.length() - 2) + "…"
		_txt(r.position + Vector2(ix, 21 + k * 11), line, 7, col)
		if who_txt != "":
			_txt(Vector2(r.end.x - 5 - who_w, r.position.y + 21 + k * 11), who_txt, 7, Color(0.6, 1, 0.6), true)
		var row := Rect2(r.position.x + 2, r.position.y + 13 + k * 11, r.size.x - 4, 11)
		_buttons.append({"rect": row, "kind": "side_goal", "idx": k, "id": s.get("id", "")})
		if row.has_point(get_local_mouse_position()) and s.has("detail"):
			draw_rect(row, Color(1, 0.9, 0.6, 0.12))
			hover = s["detail"]
			hover_y = row.position.y
	if not hover.is_empty():
		_draw_side_detail(hover, Vector2(r.end.x + 4, hover_y - 4))


## 마을 의뢰 줄에 마우스를 올리면 오른쪽에 뜨는 상세 창
func _draw_side_detail(d: Dictionary, at: Vector2) -> void:
	const W := 190.0
	var lines: Array = []          # [글, 크기, 색]
	lines.append([String(d["title"]), 8, GOLD])
	lines.append(["맡긴 사람: " + String(d["giver"]), 7, Color(0.8, 0.8, 0.85)])
	var story := String(d["story"]).replace("\"", "")
	for ln: String in _wrap(story, W - 12.0, 7):
		lines.append([ln, 7, CREAM])
	for ln: String in _wrap(String(d["prog"]), W - 12.0, 7):
		lines.append([ln, 7, Color(0.6, 1, 0.6) if d["done"] else Color(1, 0.85, 0.5)])
	if String(d["reward"]) != "":
		lines.append(["보상: " + String(d["reward"]), 7, GOLD])
	var h := 8.0
	for l: Array in lines:
		h += 11.0 if l[1] == 8 else 10.0
	h += 4.0
	var p := at
	p.y = clampf(p.y, 2.0, 360.0 - h - 2.0)
	var r := Rect2(p, Vector2(W, h))
	_panel(r, GOLD, Color(0.07, 0.06, 0.1, 0.94))
	var y := r.position.y + 11.0
	for i in lines.size():
		var l: Array = lines[i]
		_txt(Vector2(r.position.x + 6, y), l[0], l[1], l[2])
		y += 11.0 if l[1] == 8 else 10.0
		if i == 1:
			draw_line(Vector2(r.position.x + 5, y - 6), Vector2(r.end.x - 5, y - 6), Color(GOLD_DIM, 0.6))
			y += 2.0


## 글을 너비에 맞게 줄로 자른다(띄어쓰기 단위, 너무 긴 낱말은 글자 단위)
func _wrap(s: String, width: float, size: int) -> Array:
	var f := Util.font()
	var out: Array = []
	var cur := ""
	for word: String in s.split(" ", false):
		var t := word if cur == "" else cur + " " + word
		if f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x <= width:
			cur = t
			continue
		if cur != "":
			out.append(cur)
		cur = word
		while f.get_string_size(cur, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > width and cur.length() > 1:
			var k := cur.length() - 1
			while k > 1 and f.get_string_size(cur.substr(0, k), HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > width:
				k -= 1
			out.append(cur.substr(0, k))
			cur = cur.substr(k)
	if cur != "":
		out.append(cur)
	return out


func toggle_quest() -> void:
	quest_folded = not quest_folded


## 주인공 칸 아래: 돈과 물약
func _draw_wallet() -> void:
	var o := P_AT + Vector2(10, float(_L["player_frame"]["size"][1]) + 8)
	draw_circle(o + Vector2(4, 4), 4.0, Color(1, 0.82, 0.3))
	draw_circle(o + Vector2(4, 4), 2.5, Color(0.9, 0.65, 0.15))
	_txt(o + Vector2(11, 8), "%d" % _gold, 9, CREAM)
	var px := o + Vector2(56, 0)
	draw_rect(Rect2(px + Vector2(1, 3), Vector2(6, 6)), Color(0.9, 0.3, 0.35))
	draw_rect(Rect2(px + Vector2(2, 0), Vector2(4, 3)), Color(0.8, 0.75, 0.7))
	_txt(px + Vector2(11, 8), "%d" % _pots, 9, CREAM)
	_txt(px + Vector2(22, 8), "[C]", 7, Color(CREAM, 0.6))
	# 걸린 것(독·움찔·응원·박자): 지갑 옆에 작은 딱지
	var sx := o.x + 104.0
	for st: Dictionary in _status:
		var info: Array = {"poison": ["독", Color(0.6, 0.3, 0.8), "독\n초마다 체력이 준다. 미나리의 해독약으로 풀린다."],
			"fear": ["움찔", Color(0.55, 0.55, 0.6), "움찔\n고함에 놀라 느려지고 칼을 못 휘두른다. 루루의 응원으로 풀린다."],
			"cheer": ["응원", Color(0.85, 0.6, 0.2), "응원\n그동안 고함이 안 통한다."],
			"beat": ["박자", Color(0.85, 0.35, 0.3), "박자\n그동안 칼이 세진다."]}[st["id"]]
		var w := 30.0
		var r := Rect2(Vector2(sx, o.y - 1), Vector2(w, 11))
		var blink: bool = st["id"] in ["poison", "fear"] and int(_t * 4.0) % 2 == 0
		draw_rect(r, info[1].lightened(0.15) if blink else info[1])
		draw_rect(r, Color(0, 0, 0, 0.6), false, 1.0)
		_txt(r.position + Vector2(0, 9), "%s %d" % [info[0], int(ceil(float(st["left"])))], 7, Color.WHITE, true, w, HORIZONTAL_ALIGNMENT_CENTER)
		_buttons.append({"rect": r, "kind": "info", "idx": 0, "tip": info[2]})
		sx += w + 3.0


func _draw_board() -> void:
	var box := Rect2(150, 60, 340, 210)
	_panel(box, GOLD, Color(0.16, 0.11, 0.07, 0.97))
	_txt(box.position + Vector2(14, 20), _board.get("title", "엘름하임 게시판"), 13, GOLD)
	_txt(Vector2(box.end.x - 170, box.position.y + 20), "명성 %d · %s" % [int(_board["rep"]), _board["rep_name"]], 9, CREAM, true, 156, HORIZONTAL_ALIGNMENT_RIGHT)
	var rows: Array = _board["rows"]
	for i in rows.size():
		var b: Dictionary = rows[i]
		var r := Rect2(box.position + Vector2(10, 30 + i * 52), Vector2(320, 46))
		var done: bool = int(b["prog"]) >= int(b["need"])
		draw_rect(r, Color(0.93, 0.86, 0.68) if not done else Color(0.85, 0.95, 0.7))
		draw_rect(r, Color(0.35, 0.22, 0.1), false, 1.0)
		_keycap(Rect2(r.position + Vector2(6, 6), Vector2(12, 11)), str(i + 1), done)
		if b.get("item", "") != "":
			_icon(b["item"], Rect2(r.position + Vector2(218, 4), Vector2(28, 28)))
		_txt(r.position + Vector2(24, 15), b["title"], 10, Color(0.2, 0.12, 0.05), false)
		_txt(r.position + Vector2(24, 30), "보상  %d골드 · 경험치 %d" % [int(b["gold"]), int(b["exp"])], 8, Color(0.35, 0.25, 0.12), false)
		_bar(Rect2(r.position + Vector2(24, 36), Vector2(170, 4)), float(b["prog"]) / float(b["need"]), READY if done else GOLD, Color(1, 1, 1, 0.3))
		_txt(r.position + Vector2(200, 41), "%d / %d" % [int(b["prog"]), int(b["need"])], 8, Color(0.35, 0.25, 0.12), false)
		var btn := Rect2(r.position + Vector2(250, 12), Vector2(62, 22))
		draw_rect(btn, Color(0.3, 0.6, 0.3) if done else Color(0.55, 0.5, 0.45))
		draw_rect(btn, Color(0.2, 0.12, 0.05), false, 1.0)
		_txt(btn.position + Vector2(0, 15), "완료하기" if done else "진행 중", 9, Color.WHITE if done else Color(0.9, 0.88, 0.85), true, 62, HORIZONTAL_ALIGNMENT_CENTER)
		_buttons.append({"rect": btn, "kind": "board", "idx": i, "tip": "게시판 의뢰\n잡은 수·모은 물건은 게시판에 붙은 뒤부터 센다.\n다 하면 이 단추나 %d 키로 끝낸다." % (i + 1)})
	_txt(Vector2(box.position.x, box.end.y - 8), "1·2·3 완료하기 · F 또는 Esc 닫기 · 끝내면 명성이 오르고 새 의뢰가 붙는다", 8, Color(CREAM, 0.8), true, box.size.x, HORIZONTAL_ALIGNMENT_CENTER)


func _member_at(i: int) -> Vector2:
	return Vector2(4 + i * 122, 360 - 4 - int(_L["member_frame"]["size"][1]))


func _draw_member(i: int, m: Dictionary) -> void:
	var L: Dictionary = _L["member_frame"]
	var o := _member_at(i)
	var pr: Array = L["portrait"]
	var face_r := Rect2(o + Vector2(pr[0], pr[1]), Vector2(pr[2], pr[3])).grow(1)
	draw_rect(face_r, Color(0.22, 0.17, 0.14))
	var n: int = m["face"]
	var sheet: Texture2D = _face_sheet(n)
	n = n % 10
	draw_texture_rect_region(sheet, face_r, Rect2((n % 3) * 96 + 8, (n / 3) * 96 + 2, 80, 80))
	var ready: bool = m["ready"] >= 1.0
	if not ready:
		draw_rect(face_r, Color(0, 0, 0, 0.45))     # 지시를 못 받을 때는 얼굴이 어둡다
	var bars: Array = L["bars"]
	_slot_bar(o, bars[0], m.get("hp", 1.0), HP, HP_HI)
	var mp: bool = m.get("res_kind", "sp") == "mp"
	_slot_bar(o, bars[1], m.get("res", 1.0), MP if mp else SP, MP_HI if mp else SP_HI)
	# 지시 한 번에 드는 만큼 눈금
	var cost: float = m.get("cost", 0.0)
	var br: Array = bars[1]
	if cost > 0.0:
		var k := cost
		while k < 0.999:
			var x: float = o.x + br[0] + br[2] * k
			draw_line(Vector2(x, o.y + br[1]), Vector2(x, o.y + br[1] + br[3]), Color(0, 0, 0, 0.55), 1.0)
			k += cost
	draw_texture(_mf, o)
	# 필살기 게이지: 칸 위쪽 가는 금색 줄. 다 차면 빛난다
	var W: float = L["size"][0]
	var u: float = m.get("ult", 0.0)
	if not m.get("ultknown", true):
		u = -1.0
	if u >= 0.0:
		draw_rect(Rect2(o + Vector2(6, -3), Vector2(W - 12, 2)), Color(0, 0, 0, 0.6))
	if u >= 0.0:
		draw_rect(Rect2(o + Vector2(6, -3), Vector2((W - 12) * u, 2)), Color(1, 0.85, 0.35) if u < 1.0 else Color(1, 1, 0.6).lerp(Color(1, 0.6, 0.2), 0.5 + 0.5 * sin(_t * 10.0)))
	# 길게 누르는 중이면 얼굴 위에 차오르는 고리
	var h: float = m.get("hold", 0.0)
	if h > 0.0:
		var pc := o + Vector2(pr[0] + pr[2] / 2.0, pr[1] + pr[3] / 2.0)
		draw_arc(pc, 13.0, -PI / 2, -PI / 2 + TAU * min(h, 1.0), 24, Color(1, 0.9, 0.5), 2.0)
	if ready:
		draw_rect(Rect2(o, Vector2(L["size"][0], L["size"][1])).grow(1), Color(READY, 0.35 + 0.25 * sin(_t * 4.0)), false, 1.0)
	if _lineup_can:
		var cr := Rect2(o, Vector2(L["size"][0], L["size"][1]))
		if cr.has_point(get_local_mouse_position()):
			draw_rect(cr.grow(1), Color(1, 0.9, 0.5, 0.8), false, 1.0)
		_buttons.append({"rect": cr, "kind": "lineup_open", "idx": i, "tip": "동료 바꾸기 [V]\n누르면 같이 싸울 셋을 고르는 창이 열린다."})


# ------------------------------------------------------------------ 기술 칸과 단추
func _txt(p: Vector2, s: String, size: int, col: Color, outline: bool = true, w: float = -1, align := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	if outline:
		draw_string_outline(Util.font(), p, s, align, w, size, 3, Color(0.05, 0.03, 0.03, col.a))
	draw_string(Util.font(), p, s, align, w, size, col)


func _keycap(r: Rect2, key: String, on: bool) -> void:
	draw_rect(r, GOLD if on else Color(0.45, 0.4, 0.33))
	draw_rect(r, Color(0.25, 0.15, 0.05), false, 1.0)
	_txt(Vector2(r.position.x, r.end.y - 2), key, 8, Color(0.2, 0.12, 0.04), false, r.size.x, HORIZONTAL_ALIGNMENT_CENTER)


## 동료 칸 위의 단추 두 줄: [1] 맡은 일, [1 꾹] 둘째 기술(필살기가 차면 필살기)
func _draw_member_skills(i: int, m: Dictionary) -> void:
	var o := _member_at(i)
	var W: float = _L["member_frame"]["size"][0]
	var key: String = str(m["key"])
	var rows := [
		{"kind": "duty", "cap": key, "name": m["duty"], "ok": m["ready"] >= 1.0, "cost": m.get("cost_txt", ""),
			"tip": "%s · %s\n%s 키를 짧게 누르거나 이 단추를 누른다.\n%s" % [m["name"], m["duty"], key, m.get("duty_desc", "")]},
	]
	var ult_on: bool = m.get("ult", 0.0) >= 1.0
	if ult_on:
		rows.append({"kind": "skill", "cap": key + "꾹", "name": "★" + m["ult_name"], "ok": true, "cost": "",
			"tip": "필살기 · %s\n%s 키를 꾹 누르거나 이 단추를 누른다.\n%s" % [m["ult_name"], key, m.get("ult_desc", "")]})
	elif m.get("skill2", "") != "" and not m.get("s2known", true):
		rows.append({"kind": "locked", "cap": key + "꾹", "name": m["skill2"], "ok": false, "cost": "Lv+%d" % int(m.get("s2left", 0)),
			"tip": "%s · %s (아직 못 익힘)\n주인공과 함께 레벨이 %d 더 오르면 익힌다.\n%s" % [m["name"], m["skill2"], int(m.get("s2left", 0)), m.get("skill2_desc", "")]})
	elif m.get("skill2", "") != "":
		rows.append({"kind": "skill", "cap": key + "꾹", "name": m["skill2"], "ok": m.get("s2ok", false), "cost": m.get("s2cost_txt", ""),
			"tip": "%s · %s\n%s 키를 꾹(0.4초) 누르거나 이 단추를 누른다.\n%s" % [m["name"], m["skill2"], key, m.get("skill2_desc", "")]})
	for r in rows.size():
		var row: Dictionary = rows[r]
		var rr := Rect2(o + Vector2(0, -32 + r * 14), Vector2(W, 12))
		var glow: bool = row["name"].begins_with("★")
		draw_rect(rr, Color(0.25, 0.12, 0.05, 0.9) if glow else INK)
		draw_rect(rr, (Color(1, 0.8, 0.3).lerp(Color(1, 0.5, 0.2), 0.5 + 0.5 * sin(_t * 8.0))) if glow else (GOLD_DIM if row["ok"] else Color(0.3, 0.27, 0.25)), false, 1.0)
		var capw := 13.0 if row["cap"].length() == 1 else 22.0
		_keycap(Rect2(rr.position + Vector2(1, 1), Vector2(capw, 10)), row["cap"], row["ok"])
		_txt(rr.position + Vector2(capw + 4, 10), row["name"], 8, CREAM if row["ok"] else Color(0.6, 0.57, 0.53))
		if row["cost"] != "":
			_txt(Vector2(rr.end.x - 30, rr.position.y + 10), row["cost"], 7, (SP_HI if m.get("res_kind", "sp") == "sp" else MP_HI) if row["ok"] else (Color(0.62, 0.58, 0.52) if row["kind"] == "locked" else Color(1, 0.45, 0.4)), true, 27, HORIZONTAL_ALIGNMENT_RIGHT)
		_buttons.append({"rect": rr, "kind": row["kind"], "idx": i, "tip": row["tip"]})


## 동료 칸 위: 동료 기술 자동/수동 단추
func _draw_auto() -> void:
	var o := _member_at(0) + Vector2(0, -50)
	var r := Rect2(o, Vector2(84, 15))
	var hot := r.has_point(get_local_mouse_position())
	draw_rect(r, Color(0.12, 0.28, 0.14, 0.92) if _auto else INK)
	draw_rect(r, (READY if _auto else GOLD_DIM).lightened(0.2 if hot else 0.0), false, 1.0)
	_keycap(Rect2(r.position + Vector2(2, 2), Vector2(11, 11)), "T", _auto)
	# 켜짐 표시 불
	draw_circle(r.position + Vector2(20, 7.5), 3.0, READY if _auto else Color(0.4, 0.38, 0.36))
	_txt(r.position + Vector2(26, 11), "동료 기술 " + ("자동" if _auto else "수동"), 8, CREAM if _auto else Color(0.75, 0.72, 0.68))
	_buttons.append({"rect": r, "kind": "auto", "idx": 0, "tip": "동료 기술 자동/수동  [T]\n자동: 때가 맞으면 동료가 알아서 기술을 쓴다.\n수동: 숫자 키(짧게·꾹)로 직접 시킨다.\n자동이어도 숫자 키로 바로 시킬 수 있다."})


## 화면 아래 가운데: 주인공 기술 셋 (Q·E·R)
func _draw_skill_bar() -> void:
	if _skills.is_empty():
		return
	var n := _skills.size()
	var sz := 30.0
	var gap := 6.0
	var x0 := 320.0 - (n * sz + (n - 1) * gap) / 2.0
	if _party.size() >= 3:                 # 동료 칸 셋이 가운데까지 오면 그 오른쪽으로 비킨다
		x0 = max(x0, 4.0 + _party.size() * 122.0 + 10.0)
	var y0 := 360.0 - sz - 8.0
	for i in n:
		var k: Dictionary = _skills[i]
		var r := Rect2(x0 + i * (sz + gap), y0, sz, sz)
		var locked: bool = k["locked"]
		_panel(r, GOLD if k["ok"] else GOLD_DIM, INK2)
		var c := r.get_center() + Vector2(0, 1)
		var col := CREAM if not locked else Color(0.4, 0.38, 0.36)
		match k["id"]:
			"spin":
				draw_arc(c, 8.0, 0.4, TAU - 0.3, 20, col, 2.0)
				draw_colored_polygon(PackedVector2Array([c + Vector2(8, -5), c + Vector2(11, 1), c + Vector2(4, 0)]), col)
			"thrust":
				draw_line(c + Vector2(-9, 6), c + Vector2(7, -6), col, 2.0)
				draw_colored_polygon(PackedVector2Array([c + Vector2(9, -8), c + Vector2(3, -6), c + Vector2(7, -2)]), col)
				draw_line(c + Vector2(-9, 0), c + Vector2(-4, -4), Color(col, 0.6), 1.0)
			"slam":
				draw_line(c + Vector2(0, -9), c + Vector2(0, 3), col, 2.0)
				draw_colored_polygon(PackedVector2Array([c + Vector2(-4, 1), c + Vector2(4, 1), c + Vector2(0, 6)]), col)
				draw_line(c + Vector2(-10, 8), c + Vector2(10, 8), col, 1.0)
				draw_line(c + Vector2(-8, 5), c + Vector2(-11, 2), col, 1.0)
				draw_line(c + Vector2(8, 5), c + Vector2(11, 2), col, 1.0)
		# 다시 쓸 때까지: 위에서부터 어둡게 덮는다
		var cf: float = k["cool"]
		if cf > 0.0 and not locked:
			draw_rect(Rect2(r.position, Vector2(sz, sz * cf)), Color(0, 0, 0, 0.6))
			_txt(Vector2(r.position.x, c.y + 4), "%d" % ceil(k["cool_s"]), 10, CREAM, true, sz, HORIZONTAL_ALIGNMENT_CENTER)
		if locked:
			draw_rect(r, Color(0, 0, 0, 0.45))
			# 자물쇠
			var lc := c + Vector2(0, 2)
			draw_arc(lc + Vector2(0, -4), 3.5, PI, TAU, 10, Color(1, 0.8, 0.5), 1.5)
			draw_rect(Rect2(lc + Vector2(-5, -4), Vector2(10, 8)), Color(1, 0.8, 0.5))
		else:
			_txt(Vector2(r.position.x, r.end.y - 2), "%d" % int(k["mp"]), 7, MP_HI if k["mp_ok"] else Color(1, 0.45, 0.4), true, sz - 2, HORIZONTAL_ALIGNMENT_RIGHT)
		_keycap(Rect2(r.position + Vector2(-3, -4), Vector2(11, 10)), k["key"], not locked)
		_buttons.append({"rect": r, "kind": "me", "idx": i,
			"tip": "%s  [%s]\n%s\n마나 %d · 다시 쓰기 %d초%s" % [k["name"], k["key"], k["desc"], int(k["mp"]), int(k["cool_max"]),
				("
아직 못 배웠다 · " + String(k["teach"])) if locked else ""]})


func _draw_tooltip(b: Dictionary) -> void:
	if String(b.get("tip", "")) == "":
		return
	var lines: PackedStringArray = String(b["tip"]).split("\n")
	var w := 0.0
	for l in lines:
		w = max(w, Util.font().get_string_size(l, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x)
	var h := 6.0 + lines.size() * 12.0
	var r: Rect2 = b["rect"]
	var p := Vector2(clamp(r.position.x, 4.0, 636.0 - w - 12.0), r.position.y - h - 4.0)
	var box := Rect2(p, Vector2(w + 12.0, h))
	_panel(box, GOLD, Color(0.07, 0.06, 0.09, 0.95))
	for k in lines.size():
		_txt(p + Vector2(6, 13 + k * 12), lines[k], 9, GOLD if k == 0 else CREAM, false)


func _draw_tip() -> void:
	var a: float = min(1.0, _tip_t * 2.0)
	var lines: PackedStringArray = _tip_text.split("\n")
	var w := Util.font().get_string_size(_tip_title, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
	for l in lines:
		w = max(w, Util.font().get_string_size(l, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x)
	var box := Rect2(320.0 - (w + 28) / 2.0, 96, w + 28, 26 + lines.size() * 14)
	draw_rect(Rect2(box.position + Vector2(2, 3), box.size), Color(0, 0, 0, 0.4 * a))
	draw_rect(box, Color(0.08, 0.06, 0.1, 0.93 * a))
	draw_rect(box, Color(GOLD, a), false, 1.0)
	_txt(box.position + Vector2(14, 16), _tip_title, 12, Color(GOLD, a))
	for k in lines.size():
		_txt(box.position + Vector2(14, 32 + k * 14), lines[k], 10, Color(CREAM, a))


func _draw_help() -> void:
	# 긴 줄은 상자 안(372px)에서 줄을 바꾼다. 그래도 화면보다 길면 줄 사이를 좁힌다
	var rows: Array = []
	for l: String in _help_text.split("\n"):
		var head := l.begins_with("■")
		var fs := 10 if head else 9
		var parts: Array = [l]          # 넘치는 줄만 바꾼다(줄 앞 들여쓰기와 칸 맞춤은 그대로)
		if Util.font().get_string_size(l, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > 372.0:
			parts = _wrap(l, 372.0, fs)
		for k in parts.size():
			rows.append([("   " if k > 0 else "") + String(parts[k]), head])
	var lh := clampf((360.0 - 40.0 - 8.0 - 30.0) / maxf(rows.size(), 1.0), 9.5, 13.0)
	var box := Rect2(120, 40, 400, 30 + rows.size() * lh)
	box.size.y = minf(box.size.y, 360.0 - 48.0)
	_panel(box, GOLD, Color(0.07, 0.06, 0.09, 0.96))
	_txt(box.position + Vector2(14, 18), "도움말  (F1로 닫기)", 12, GOLD)
	for k in rows.size():
		var head: bool = rows[k][1]
		_txt(box.position + Vector2(14, 34 + k * lh), rows[k][0], 10 if head else 9, GOLD if head else CREAM)


func _draw_banner() -> void:
	var a := _banner_a
	var cy := 66.0 + _banner_y
	var w: float = _banner_w
	var h := 26.0
	var x0 := 320.0 - w / 2.0
	var x1 := 320.0 + w / 2.0
	var red := Color(0.42, 0.11, 0.12, 0.92 * a)
	var dark := Color(0.25, 0.06, 0.07, 0.92 * a)
	var gold := Color(GOLD, a)
	# 뒤로 접힌 꼬리
	for s: float in [-1.0, 1.0]:
		var ex := x0 if s < 0 else x1
		var tail := PackedVector2Array([
			Vector2(ex - s * 4, cy - h / 2 + 6), Vector2(ex + s * 26, cy - h / 2 + 6),
			Vector2(ex + s * 18, cy + 4), Vector2(ex + s * 26, cy + h / 2 + 6), Vector2(ex - s * 4, cy + h / 2 + 6)])
		draw_colored_polygon(tail, dark)
		draw_polyline(tail + PackedVector2Array([tail[0]]), Color(gold, 0.6 * a), 1.0)
	# 몸통
	var body := Rect2(x0, cy - h / 2, w, h)
	draw_rect(Rect2(body.position + Vector2(0, 3), body.size), Color(0, 0, 0, 0.35 * a))
	draw_rect(body, red)
	draw_line(Vector2(x0, cy - h / 2 + 2), Vector2(x1, cy - h / 2 + 2), gold, 1.0)
	draw_line(Vector2(x0, cy + h / 2 - 2), Vector2(x1, cy + h / 2 - 2), gold, 1.0)
	# 양옆 작은 장식
	for s: float in [-1.0, 1.0]:
		var c := Vector2(320.0 + s * (w / 2.0 - 12.0), cy)
		draw_colored_polygon(PackedVector2Array([c + Vector2(0, -4), c + Vector2(4, 0), c + Vector2(0, 4), c + Vector2(-4, 0)]), gold)


func _draw_boss() -> void:
	var r := Rect2(170, 32, 300, 38)
	_panel(r, Color(0.75, 0.35, 0.3))
	_bar(Rect2(180, 50, 280, 7), _boss_frac, Color(0.55, 0.85, 0.3), Color(0.8, 1.0, 0.6))


# ------------------------------------------------------------------ 지도
const DOT := {"me": Color(1, 1, 1), "ally": Color(0.45, 0.9, 0.5), "npc": Color(1, 0.85, 0.35), "mon": Color(0.95, 0.3, 0.3),
	"boss": Color(1, 0.25, 0.6), "item": Color(0.55, 0.9, 1.0), "exit": Color(0.93, 0.78, 0.45), "board": Color(0.85, 0.65, 0.4)}


## 구역 좌표를 지도 칸 안 좌표로
func _on_map(r: Rect2, p: Vector2) -> Vector2:
	return r.position + Vector2(p.x / 1920.0 * r.size.x, p.y / 1080.0 * r.size.y)


func _icon(id: String, r: Rect2) -> void:
	if _icons != null and ICON.has(id):
		var n: int = ICON[id]
		var cw: float = _icons.get_width() / 4.0
		var ch: float = _icons.get_height() / 3.0
		draw_texture_rect_region(_icons, r, Rect2((n % 4) * cw, (n / 4) * ch, cw, ch))
	elif Util.DROP_ICON.has(id):
		# 그림을 붙들고 있어야 한다(그리기 뒤 바로 풀리면 하얀 네모가 된다)
		if _drop_icons == null:
			_drop_icons = load("res://art/item/drops.png")
		draw_texture_rect_region(_drop_icons, r, Rect2(int(Util.DROP_ICON[id]) * 32, 0, 32, 32))
	elif _gear_icons != null and Util.GEAR_ICON.has(id):
		draw_texture_rect_region(_gear_icons, r, Rect2(int(Util.GEAR_ICON[id]) * 32, 0, 32, 32))
	elif _mon_icons != null and Util.MON_ICON.has(id):
		draw_texture_rect_region(_mon_icons, r, Rect2(int(Util.MON_ICON[id]) * 32, 0, 32, 32))
	else:
		draw_rect(r.grow(-r.size.x * 0.25), GOLD_DIM)


## 주인공 화살표(보는 쪽으로 뾰족)
func _me_arrow(c: Vector2, dir: Vector2, s: float) -> void:
	var d := dir.normalized() if dir.length() > 0.01 else Vector2.DOWN
	var n := d.orthogonal()
	var pts := PackedVector2Array([c + d * s * 1.6, c - d * s + n * s, c - d * s * 0.4, c - d * s - n * s])
	var big := PackedVector2Array()
	for p in pts:
		big.append(c + (p - c) * 1.35)
	draw_colored_polygon(big, Color(0, 0, 0, 0.85))
	draw_colored_polygon(pts, DOT["me"])


func _map_dot(r: Rect2, d: Dictionary, big: bool) -> void:
	var p := _on_map(r, d["p"])
	var k: String = d["kind"]
	var col: Color = DOT.get(k, CREAM)
	var s := 3.0 if big else 1.6
	match k:
		"exit":
			# 바깥을 가리키는 화살표(못 가는 곳은 회색)
			var dv: Vector2 = d.get("dir", Vector2.ZERO)
			if dv == Vector2.ZERO:
				dv = Vector2.RIGHT
			dv = dv.normalized()
			var nv := dv.orthogonal()
			var ak := 2.4 if big else 1.5
			var tip := p + dv * s * 1.4
			var tri := PackedVector2Array([tip + dv * s * ak * 0.4, tip - dv * s * ak + nv * s * ak, tip - dv * s * ak - nv * s * ak])
			var big_tri := PackedVector2Array()
			for q in tri:
				big_tri.append(tip + (q - tip) * 1.5)
			draw_colored_polygon(big_tri, Color(0, 0, 0, 0.75))
			draw_colored_polygon(tri, Color(0.55, 0.55, 0.55) if d.get("locked", false) else col)
		"boss":
			draw_circle(p, s * 2.0 + 1.0, Color(0, 0, 0, 0.7))
			draw_circle(p, s * 2.0, col)
		"board":
			draw_rect(Rect2(p - Vector2(s, s), Vector2(s, s) * 2).grow(1), Color(0, 0, 0, 0.7))
			draw_rect(Rect2(p - Vector2(s, s), Vector2(s, s) * 2), col)
		"item":
			# 찾을 물건: 그 물건 그림(작은 지도 10px, 큰 지도 18px)이 살짝 떠오르내린다
			var sz := 18.0 if big else 10.0
			var bob := sin(_t * 3.0) * (1.5 if big else 0.8)
			draw_circle(p, sz * 0.62, Color(1, 0.95, 0.6, 0.25 + 0.15 * sin(_t * 5.0)))
			if d.get("item", "") != "":
				_icon(d["item"], Rect2(p - Vector2(sz / 2.0, sz / 2.0 + bob), Vector2(sz, sz)))
			else:
				draw_circle(p, s, col)
		_:
			draw_circle(p, s + 0.8, Color(0, 0, 0, 0.7))
			draw_circle(p, s, col)
	if d.get("goal", false):
		# 이야기 목표: 금색 고리가 숨 쉬듯 커졌다 작아진다
		var gr := (s * 2.6 if big else s * 3.2) + sin(_t * 5.0) * (1.6 if big else 1.0)
		draw_arc(p, gr, 0, TAU, 20, Color(0, 0, 0, 0.6), 2.5)
		draw_arc(p, gr, 0, TAU, 20, Color(1, 0.85, 0.25), 1.5)
	var mark: String = d.get("mark", "")
	if mark != "":
		_txt(p + Vector2(-6, -s - 2), mark, 9 if big else 7, Color(1, 0.95, 0.4), true, 12, HORIZONTAL_ALIGNMENT_CENTER)


func _draw_minimap() -> void:
	if _map_tex == null:
		return
	var r := MM
	_panel(r.grow(3), GOLD_DIM)
	draw_texture_rect(_map_tex, r, false, Color(0.8, 0.8, 0.84))
	for d: Dictionary in _map_dots:
		_map_dot(r, d, false)
	# 사람 이름: 작은 글씨로 점 위에(겹치면 뒤에 오는 이름은 건너뛴다)
	var used: Array = []
	for d: Dictionary in _map_dots:
		if d["kind"] != "npc" or String(d.get("label", "")) == "":
			continue
		var lab: String = String(d["label"]).replace("이장 버섯수염", "이장").replace("요리사 국자", "국자").replace("멍멍 할아버지", "할아버지") \
			.replace("여관 주인 언니", "여관 언니").replace("여관 주인", "여관").replace("농부 할머니", "할머니").replace("꼬마 동동", "동동")
		var p := _on_map(r, d["p"])
		var w := Util.font().get_string_size(lab, HORIZONTAL_ALIGNMENT_LEFT, -1, 7).x
		var box := Rect2(Vector2(clamp(p.x - w / 2.0, r.position.x, r.end.x - w), p.y - 12), Vector2(w, 8))
		var clash := false
		for u: Rect2 in used:
			if u.intersects(box):
				clash = true
		if clash:
			continue
		used.append(box)
		_txt(Vector2(box.position.x, box.position.y + 7), lab, 7, Color(1, 0.95, 0.7), true)
	_me_arrow(_on_map(r, _map_me), _map_dir, 2.4)
	# 이름 띠
	var nb := Rect2(r.position.x - 3, r.end.y + 4, r.size.x + 6, 12)
	draw_rect(nb, Color(0.08, 0.07, 0.11, 0.8))
	_txt(nb.position + Vector2(0, 9), _map_name, 8, CREAM, true, nb.size.x, HORIZONTAL_ALIGNMENT_CENTER)
	# 지도·가방 단추(작은 지도 왼쪽)
	var mb := Rect2(r.position.x - 33, r.position.y - 3, 26, 26)
	var bb := Rect2(r.position.x - 33, r.position.y + 28, 26, 26)
	for pair: Array in [[mb, "map", "M", "지도 [M]\n이 구역 전체를 크게 본다."], [bb, "bag", "I", "가방 [I]\n가진 물건과 주인공의 능력치를 본다."]]:
		var br: Rect2 = pair[0]
		var hot := br.has_point(get_local_mouse_position())
		_panel(br, GOLD if hot else GOLD_DIM, INK2 if hot else INK)
		_icon(pair[1], br.grow(-2))
		_keycap(Rect2(br.end - Vector2(9, 9), Vector2(9, 9)), pair[2], false)
		_buttons.append({"rect": br, "kind": pair[1], "idx": 0, "tip": pair[3]})


func _draw_big_map() -> void:
	draw_rect(Rect2(0, 0, 640, 360), Color(0, 0, 0, 0.55))
	var r := Rect2(80, 30, 480, 270)
	_panel(Rect2(r.position - Vector2(6, 6), r.size + Vector2(12, 34)), GOLD, Color(0.12, 0.09, 0.06, 0.98))
	draw_texture_rect(_map_tex, r, false)
	draw_rect(r, Color(0.05, 0.04, 0.08, 0.12))
	var tb := Rect2(r.position.x + 150, r.position.y - 16, 180, 18)
	_panel(tb, GOLD, Color(0.25, 0.08, 0.08, 0.98))
	_txt(tb.position + Vector2(0, 13), _map_name, 11, CREAM, true, tb.size.x, HORIZONTAL_ALIGNMENT_CENTER)
	for d: Dictionary in _map_dots:
		_map_dot(r, d, true)
	for d: Dictionary in _map_dots:
		var lab: String = d.get("label", "")
		if lab == "" or d["kind"] == "mon":
			continue
		var p := _on_map(r, d["p"])
		var w := Util.font().get_string_size(lab, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
		var x: float = clamp(p.x - w / 2.0, r.position.x + 2, r.end.x - w - 2)
		var y: float = clamp(p.y + 13.0, r.position.y + 10, r.end.y - 3)
		var col: Color = DOT.get(d["kind"], CREAM)
		_txt(Vector2(x, y), lab, 8, col.lightened(0.35), true)
	_me_arrow(_on_map(r, _map_me), _map_dir, 4.0)
	# 범례
	var lx := r.position.x - 4
	var ly := r.end.y + 18
	for e: Array in [["me", "나"], ["ally", "동료"], ["npc", "사람"], ["mon", "몬스터"], ["item", "찾을 물건"], ["exit", "나가는 길"], ["board", "게시판"]]:
		draw_circle(Vector2(lx + 4, ly - 3), 3.0, Color(0, 0, 0, 0.8))
		draw_circle(Vector2(lx + 4, ly - 3), 2.4, DOT[e[0]])
		_txt(Vector2(lx + 10, ly), e[1], 8, CREAM, true)
		lx += 18 + Util.font().get_string_size(e[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
	draw_arc(Vector2(lx + 4, ly - 3), 4.0, 0, TAU, 16, Color(1, 0.85, 0.25), 1.5)
	_txt(Vector2(lx + 11, ly), "할 일", 8, CREAM, true)
	_txt(Vector2(r.end.x - 110, ly), "M 또는 Esc 닫기", 8, Color(CREAM, 0.8), true, 114, HORIZONTAL_ALIGNMENT_RIGHT)


# ------------------------------------------------------------------ 가방
func _draw_bag() -> void:
	draw_rect(Rect2(0, 0, 640, 360), Color(0, 0, 0, 0.45))
	var box := Rect2(96, 40, 448, 270)
	_panel(box, GOLD, Color(0.13, 0.1, 0.08, 0.98))
	_icon("bag", Rect2(box.position + Vector2(10, 5), Vector2(22, 22)))
	_txt(box.position + Vector2(36, 21), "가방", 13, GOLD)
	_txt(Vector2(box.end.x - 150, box.position.y + 20), "I 또는 Esc 닫기", 8, Color(CREAM, 0.7), true, 140, HORIZONTAL_ALIGNMENT_RIGHT)
	var st: Dictionary = _bag["stats"]

	# 왼쪽: 주인공
	var L := Rect2(box.position + Vector2(10, 32), Vector2(168, 228))
	draw_rect(L, Color(0.06, 0.05, 0.08, 0.6))
	draw_rect(L, Color(GOLD_DIM, 0.6), false, 1.0)
	_face(0, Rect2(L.position + Vector2(8, 8), Vector2(36, 36)))
	_txt(L.position + Vector2(52, 21), "대리", 12, CREAM)
	_txt(L.position + Vector2(52, 37), "레벨 %d" % int(st["lv"]), 10, GOLD)
	var er := Rect2(L.position + Vector2(8, 52), Vector2(152, 5))
	_bar(er, float(st["exp"]) / float(st["need"]), Color(1, 0.84, 0.35), Color(1, 0.95, 0.7))
	_txt(L.position + Vector2(8, 69), "경험치 %d / %d" % [int(st["exp"]), int(st["need"])], 8, Color(CREAM, 0.8), true, 152, HORIZONTAL_ALIGNMENT_RIGHT)
	var rows := [["체력", "%d / %d" % [int(st["hp"]), int(st["hp_max"])], HP_HI], ["기력", "%d" % int(st["sp_max"]), SP_HI],
		["마나", "%d" % int(st["mp_max"]), MP_HI], ["공격력", "%d" % int(st["atk"]), CREAM],
		["받는 피해", ("-%d%%" % int(st.get("def", 0))) if int(st.get("def", 0)) > 0 else "줄임 없음", CREAM]]
	for k in rows.size():
		var y: float = L.position.y + 84 + k * 12
		_txt(Vector2(L.position.x + 10, y), rows[k][0], 9, Color(CREAM, 0.75))
		_txt(Vector2(L.position.x + 60, y), rows[k][1], 9, rows[k][2], true, 96, HORIZONTAL_ALIGNMENT_RIGHT)
	# 장비 칸: 무기, 옷
	_txt(Vector2(L.position.x + 10, L.position.y + 151), "장비", 9, GOLD)
	var eq: Array = _bag.get("equip", [])
	for k in eq.size():
		var e: Dictionary = eq[k]
		var slot := Rect2(L.position + Vector2(8 + k * 80, 156), Vector2(26, 26))
		_slot(slot, slot.has_point(get_local_mouse_position()))
		_icon(e["id"], slot.grow(-1))
		_txt(slot.position + Vector2(29, 11), e["slot"], 7, Color(CREAM, 0.55))
		_txt(slot.position + Vector2(29, 23), e["name"], 8, CREAM)
		_buttons.append({"rect": slot, "kind": "info", "idx": 0, "tip": "%s\n%s" % [e["name"], e["desc"]]})
	# 배운 기술
	_txt(Vector2(L.position.x + 10, L.position.y + 194), "기술", 9, GOLD)
	var sk: Array = _bag["skills"]
	for k in sk.size():
		var s: Dictionary = sk[k]
		var kr := Rect2(L.position + Vector2(8 + k * 52, 199), Vector2(48, 22))
		draw_rect(kr, INK2 if s["ok"] else Color(0.1, 0.09, 0.1, 0.8))
		draw_rect(kr, GOLD_DIM if s["ok"] else Color(0.3, 0.28, 0.3), false, 1.0)
		_keycap(Rect2(kr.position + Vector2(2, 2), Vector2(9, 9)), s["key"], false)
		_txt(kr.position + Vector2(0, 18), s["name"] if s["ok"] else "잠김", 7, CREAM if s["ok"] else Color(0.6, 0.58, 0.6), true, 48, HORIZONTAL_ALIGNMENT_CENTER)
		_buttons.append({"rect": kr, "kind": "info", "idx": 0, "tip": "%s  [%s]\n%s\n%s" % [s["name"], s["key"], s["desc"], ("마나 %d" % int(s["mp"])) if s["ok"] else s["teach"]]})

	# 오른쪽: 물건 칸 5×4
	var G := Rect2(box.position + Vector2(188, 32), Vector2(250, 228))
	var all_items: Array = _bag["items"]
	var cs := 46.0
	var per := 20 if all_items.size() <= 20 else 19          # 넘치면 마지막 칸은 「다음 쪽」
	var pages := int(ceil(all_items.size() / float(per)))
	if bag_page >= pages:
		bag_page = 0
	for k in 20:
		var c := Rect2(G.position + Vector2((k % 5) * (cs + 5), floor(k / 5.0) * (cs + 5)), Vector2(cs, cs))
		if per == 19 and k == 19:
			var hot_p := c.has_point(get_local_mouse_position())
			_slot(c, hot_p)
			_txt(c.position + Vector2(0, 20), "%d/%d" % [bag_page + 1, pages], 9, GOLD, true, cs, HORIZONTAL_ALIGNMENT_CENTER)
			_txt(c.position + Vector2(0, 34), "다음 ▶", 8, CREAM, true, cs, HORIZONTAL_ALIGNMENT_CENTER)
			_buttons.append({"rect": c, "kind": "bag_page", "idx": 0, "tip": "다음 쪽"})
			continue
		var ai := bag_page * per + k
		if ai >= all_items.size():
			_slot(c, false)
			continue
		var it: Dictionary = all_items[ai]
		var hot := c.has_point(get_local_mouse_position())
		_slot(c, hot)
		_icon(it["id"], Rect2(c.position + Vector2(7, 5), Vector2(32, 32)))
		if it["id"] != "phone":
			_txt(c.position + Vector2(0, cs - 3), "%d" % int(it["n"]) if not it.get("gear", false) else "", 9, CREAM, true, cs - 4, HORIZONTAL_ALIGNMENT_RIGHT)
		_buttons.append({"rect": c, "kind": "item", "idx": ai, "tip": "%s\n%s" % [it["name"], it["desc"]]})
	# 돈
	var gy: float = G.end.y - 14
	_icon("gold", Rect2(Vector2(G.position.x, gy - 4), Vector2(18, 18)))
	_txt(Vector2(G.position.x + 22, gy + 9), "%d 골드" % int(_bag["gold"]), 10, Color(1, 0.88, 0.5))
	_txt(Vector2(G.end.x - 190, gy + 9), "물약은 마시고, 장비는 차고, 휴대폰은 꺼내 본다", 8, Color(CREAM, 0.6), true, 190, HORIZONTAL_ALIGNMENT_RIGHT)


func _slot(r: Rect2, hot: bool) -> void:
	draw_rect(r, Color(0.2, 0.15, 0.11) if not hot else Color(0.3, 0.23, 0.15))
	draw_rect(r, Color(0.05, 0.03, 0.02), false, 1.0)
	draw_line(r.position + Vector2(1, 1), Vector2(r.end.x - 1, r.position.y + 1), Color(1, 1, 1, 0.07), 1.0)
	if hot:
		draw_rect(r.grow(1), GOLD, false, 1.0)


# ------------------------------------------------------------------ 휴대폰
## 잠금 화면: 통신 없음, 배터리 1%, 막차에서 멈춘 시계, 부장의 문자.
func _draw_phone() -> void:
	draw_rect(Rect2(0, 0, 640, 360), Color(0, 0, 0, 0.6))
	var body := Rect2(248, 30, 144, 280)
	# 몸체와 테두리
	draw_rect(Rect2(body.position + Vector2(3, 4), body.size), Color(0, 0, 0, 0.5))
	draw_rect(body.grow(1), Color(0.55, 0.55, 0.58))
	draw_rect(body, Color(0.06, 0.06, 0.07))
	var scr := body.grow(-6)
	# 바탕화면: 밤하늘 그러데이션
	for k in 28:
		var y0: float = scr.position.y + scr.size.y * k / 28.0
		var c := Color(0.07, 0.09, 0.2).lerp(Color(0.25, 0.16, 0.3), float(k) / 27.0)
		draw_rect(Rect2(scr.position.x, y0, scr.size.x, scr.size.y / 28.0 + 1), c)
	for st: Vector2 in [Vector2(20, 60), Vector2(96, 44), Vector2(118, 90), Vector2(40, 120), Vector2(80, 70), Vector2(110, 140)]:
		draw_rect(Rect2(scr.position + st, Vector2(1, 1)), Color(1, 1, 1, 0.5))
	# 카메라 구멍
	draw_circle(Vector2(body.get_center().x, scr.position.y + 5), 2.0, Color(0, 0, 0))
	# 위 상태 줄
	_txt(scr.position + Vector2(5, 12), "통신 없음", 7, Color(1, 1, 1, 0.85), false)
	var bat := Rect2(Vector2(scr.end.x - 22, scr.position.y + 5), Vector2(14, 7))
	draw_rect(bat, Color(1, 1, 1, 0.8), false, 1.0)
	draw_rect(Rect2(bat.end.x, bat.position.y + 2, 1.5, 3), Color(1, 1, 1, 0.8))
	var blink := 0.5 + 0.5 * sin(_t * 5.0)
	draw_rect(Rect2(bat.position + Vector2(1.5, 1.5), Vector2(2, 4)), Color(1, 0.25, 0.2, 0.4 + 0.6 * blink))
	_txt(Vector2(bat.position.x - 22, scr.position.y + 12), "1%", 7, Color(1, 0.45, 0.4), false, 20, HORIZONTAL_ALIGNMENT_RIGHT)
	# 시계: 막차에서 멈춘 그대로(콜론도 깜빡이지 않는다)
	_txt(Vector2(scr.position.x, scr.position.y + 70), "11:58", 34, Color(1, 1, 1, 0.95), false, scr.size.x, HORIZONTAL_ALIGNMENT_CENTER)
	# 알림
	var y := scr.position.y + 92
	for msg: Dictionary in _phone.get("notes", []):
		var lines: Array = msg["lines"]
		var nb := Rect2(scr.position.x + 5, y, scr.size.x - 10, 32 + lines.size() * 12)
		draw_rect(nb, Color(1, 1, 1, 0.82))
		draw_rect(Rect2(nb.position + Vector2(5, 5), Vector2(9, 9)), Color(0.3, 0.75, 0.4))
		_txt(nb.position + Vector2(18, 13), "메시지", 7, Color(0.25, 0.25, 0.3), false)
		_txt(Vector2(nb.end.x - 44, nb.position.y + 13), "오후 11:02", 6, Color(0.4, 0.4, 0.45), false, 40, HORIZONTAL_ALIGNMENT_RIGHT)
		_txt(nb.position + Vector2(6, 25), msg["from"], 8, Color(0.08, 0.08, 0.1), false)
		for k in lines.size():
			_txt(nb.position + Vector2(6, 25 + (k + 1) * 12), lines[k], 8, Color(0.15, 0.15, 0.2), false)
		y = nb.end.y + 5
	_txt(Vector2(scr.position.x, scr.end.y - 10), "위로 밀어서 잠금 해제", 7, Color(1, 1, 1, 0.45), false, scr.size.x, HORIZONTAL_ALIGNMENT_CENTER)
	draw_rect(Rect2(body.get_center().x - 18, scr.end.y - 5, 36, 2), Color(1, 1, 1, 0.5))
	# 혼잣말 한 줄
	var said: String = _phone.get("inner", "")
	if said != "":
		_txt(Vector2(0, body.end.y + 22), "나 (혼잣말)  " + said, 10, Color(0.72, 0.82, 0.95), true, 640, HORIZONTAL_ALIGNMENT_CENTER)
	_txt(Vector2(0, body.end.y + 40), "아무 데나 누르면 넣는다", 8, Color(CREAM, 0.6), true, 640, HORIZONTAL_ALIGNMENT_CENTER)


# ------------------------------------------------------------------ 상점
func _draw_shop() -> void:
	_shop["msg_t"] = max(0.0, float(_shop.get("msg_t", 0.0)) - get_process_delta_time())
	var rows: Array = _shop["rows"]
	var RH := 30.0                                   # 한 줄 높이
	var box := Rect2(150, 40, 340, 96 + rows.size() * (RH + 4.0))
	_panel(box, GOLD, Color(0.16, 0.11, 0.07, 0.97))
	# 머리: 가판대 차양처럼 빨강·흰 줄무늬
	var aw := Rect2(box.position + Vector2(2, 2), Vector2(box.size.x - 4, 10))
	for k in int(aw.size.x / 12.0) + 1:
		var x0: float = aw.position.x + k * 12
		draw_rect(Rect2(x0, aw.position.y, min(12.0, aw.end.x - x0), 10), Color(0.75, 0.2, 0.2) if k % 2 == 0 else Color(0.95, 0.9, 0.82))
	_txt(box.position + Vector2(12, 28), _shop.get("title", "상인의 가판대"), 12, GOLD)
	_txt(box.position + Vector2(12, 41), _shop.get("greet", ""), 8, Color(CREAM, 0.75))
	_icon("gold", Rect2(Vector2(box.end.x - 86, box.position.y + 16), Vector2(14, 14)))
	_txt(Vector2(box.end.x - 70, box.position.y + 28), "%d 골드" % int(_shop["gold"]), 10, Color(1, 0.88, 0.5))
	# 사기 / 팔기 꼬리표
	var tab: String = _shop["tab"]
	for k in 2:
		var tr := Rect2(box.position + Vector2(10 + k * 56, 48), Vector2(52, 15))
		var on: bool = (tab == "buy") == (k == 0)
		draw_rect(tr, Color(0.93, 0.86, 0.68) if on else Color(0.35, 0.26, 0.18))
		draw_rect(tr, Color(0.35, 0.22, 0.1), false, 1.0)
		_txt(tr.position + Vector2(0, 11), "사기" if k == 0 else "팔기", 9, Color(0.2, 0.12, 0.05) if on else CREAM, false, tr.size.x, HORIZONTAL_ALIGNMENT_CENTER)
		_buttons.append({"rect": tr, "kind": "shop_tab", "idx": k, "tip": "사기 / 팔기\n← → 키로도 바꾼다."})
	for i in rows.size():
		var b: Dictionary = rows[i]
		var r := Rect2(box.position + Vector2(8, 68 + i * (RH + 4.0)), Vector2(box.size.x - 16, RH))
		var st: String = b["state"]
		var dim: bool = st in ["poor", "none"]
		var hot := r.has_point(get_local_mouse_position())
		draw_rect(r, (Color(0.93, 0.86, 0.68) if not dim else Color(0.72, 0.67, 0.56)).lightened(0.06 if hot else 0.0))
		draw_rect(r, Color(0.35, 0.22, 0.1), false, 1.0)
		if i < 3:
			_keycap(Rect2(r.position + Vector2(4, 4), Vector2(10, 10)), str(i + 1), false)
		var ic := Rect2(r.position + Vector2(18, 3), Vector2(24, 24))
		_icon(b["id"], ic)
		var ink := Color(0.2, 0.12, 0.05) if not dim else Color(0.35, 0.28, 0.2)
		_txt(r.position + Vector2(48, 13), b["name"], 9, ink, false)
		_txt(r.position + Vector2(48, 25), "%s · %d골드" % [b["note"], int(b["price"])], 7, Color(0.42, 0.3, 0.15) if not dim else Color(0.55, 0.25, 0.18), false)
		var kind := "shop_buy" if tab == "buy" else "shop_sell"
		var label: String = {"buy": "사기", "poor": "돈 모자람", "owned": "차기", "equipped": "차고 있음", "sell": "1개 팔기", "none": "없음"}[st]
		var live: bool = st in ["buy", "owned", "sell"]
		var btn := Rect2(Vector2(r.end.x - 62, r.position.y + 6), Vector2(56, 18))
		# 팔기: 여럿이면 "다 팔기"도
		if st == "sell" and int(b.get("n", 0)) > 1:
			var all := Rect2(Vector2(btn.position.x - 60, btn.position.y), Vector2(56, 18))
			draw_rect(all, Color(0.55, 0.4, 0.2))
			draw_rect(all, Color(0.2, 0.12, 0.05), false, 1.0)
			_txt(Vector2(all.position.x, all.position.y + 13), "다 팔기", 8, Color.WHITE, true, all.size.x, HORIZONTAL_ALIGNMENT_CENTER)
			_buttons.append({"rect": all, "kind": "shop_sell_all", "idx": i, "tip": "%s %d개를 모두 판다 · %d골드" % [b["name"], int(b["n"]), int(b["n"]) * int(b["price"])]})
		draw_rect(btn, Color(0.3, 0.6, 0.3) if live else Color(0.5, 0.46, 0.42))
		draw_rect(btn, Color(0.2, 0.12, 0.05), false, 1.0)
		_txt(Vector2(btn.position.x, btn.position.y + 13), label, 8, Color.WHITE if live else Color(0.88, 0.85, 0.82), true, btn.size.x, HORIZONTAL_ALIGNMENT_CENTER)
		_buttons.append({"rect": btn, "kind": kind, "idx": i, "tip": "%s  ·  %d골드\n%s" % [b["name"], int(b["price"]), b["desc"]]})
		_buttons.append({"rect": ic, "kind": "info", "idx": i, "tip": "%s\n%s" % [b["name"], b["desc"]]})
	var msg: String = _shop.get("msg", "")
	var foot: float = box.end.y - 8
	if msg != "" and float(_shop.get("msg_t", 0.0)) > 0.0:
		var a: float = min(1.0, float(_shop["msg_t"]) * 2.0)
		_txt(Vector2(box.position.x, foot - 12), msg, 9, Color(1, 0.95, 0.6, a), true, box.size.x, HORIZONTAL_ALIGNMENT_CENTER)
	else:
		_txt(Vector2(box.position.x, foot - 12), "", 9, CREAM)
	_txt(Vector2(box.position.x, foot), "1·2·3 고르기 · ←→ 사기/팔기 · F 또는 Esc 닫기", 7, Color(CREAM, 0.7), true, box.size.x, HORIZONTAL_ALIGNMENT_CENTER)
