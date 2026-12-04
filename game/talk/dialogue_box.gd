extends Control
## 대화창. 대본에서 바꾼 줄들을 차례로 보여 준다.
## 한 번 누르면 줄이 다 나오고, 한 번 더 누르면 다음 줄로 간다.

signal finished
signal page_shown(page: Dictionary)   ## 한 장을 보여 줄 때마다(연출을 거는 곳)

const Util := preload("res://core/util.gd")
const Sound := preload("res://core/sound.gd")
## 대본 속 소리 흉내말 → 효과음(그 장이 나올 때 한 번)
const ONOMA := [["쿵.", "stamp_reject"], ["쿵,", "stamp_reject"], ["쿵!", "stamp_reject"], ["철컥", "staple"], ["짝짝짝", "cheer"],
	["덜컹", "subway_depart"], ["쾅", "band_release"], ["끼익", "steel_door"], ["사각, 사각", "pen_write"], ["팔랑", "paper_flip"]]
const CHARS_PER_SEC := 45.0
const PAGE_CHARS := 74        ## 두 줄에 들어가는 글자 수. 넘으면 문장 끝에서 나눈다
const PORTRAITS := {"나": 0, "철수": 1, "봉구": 2, "촌장": 3, "여관 주인": 4, "상인": 5, "농부 할머니": 6, "꼬마 동동": 7, "뚝딱": 8}
## 2장 사람들: 두 번째 얼굴 판(portrait_04)의 칸
const PORTRAITS2 := {"미나리": 0, "루루": 1, "이장 버섯수염": 2, "요리사 국자": 3, "멍멍 할아버지": 4, "여관 주인 언니": 5, "버섯 대왕": 6}
## 3장 사람들: 셋째 얼굴 판(portrait_05)
## 4장 사람들: 넷째 얼굴 판(portrait_06)
const PORTRAITS4 := {"돌쇠": 0, "온천 할멈": 1, "얼음낚시 아저씨": 2, "꼬마 눈송이": 3, "온천마을 상인": 4, "온천 여관 주인": 5, "꽁꽁이": 6, "설인 대장": 7, "나무꾼": 8}
## 5장 사람들: 다섯째 얼굴 판(portrait_07)
const PORTRAITS5 := {"꾸벅": 0, "뱃사공 노젓개": 1, "등대지기 할멈": 2, "개구리 우체부": 3, "나루터 여관 주인": 4, "나루터 상인": 5, "문어 신관 먹물": 6, "안개 마왕 뭉게": 7, "뭉게": 8}
## 6장 사람들: 여섯째 얼굴 판(portrait_08)
const PORTRAITS6 := {"구 반장": 0, "황 사장": 1, "한결": 2, "택배 기사": 3, "검문소장 인주": 4, "넥타이 맨 남자": 5, "작업복 입은 여자": 6, "앞치마 두른 노인": 7, "서류 골렘": 8}
const PORTRAITS8 := {"국장": 0}
## 10장 사람들: 열한째 얼굴 판(portrait_11)
const PORTRAITS10 := {"국왕": 0, "왕비": 1}
const PORTRAITS7 := {"창구 직원": 0, "창구 대리 스테이플": 1, "근위대장 격식": 2, "근위병": 3, "빵집 주인": 4, "왕도 여관 주인": 5, "왕도 상인": 6, "번호표 할아버지": 7, "공원 아가씨": 8}
const PORTRAITS3 := {"나나": 0, "족장 꼬불수염": 1, "모래점 할멈": 2, "낙타 터벅이": 3, "천막 여관 주인": 4, "오아시스 상인": 5, "냥라오": 6, "모래거북 대왕": 7}

var active := false

var _pages: Array = []        ## [{who, text, kind}]
var _i := 0
var _shown := 0.0
var _panel: Panel
var _name: Label
var _text: Label
var _face: TextureRect
var _hint: Label
var _stage: Label
var _faces: Texture2D
var _faces2: Texture2D
var _faces3: Texture2D
var _faces4: Texture2D
var _faces5: Texture2D
var _faces6: Texture2D
var _faces7: Texture2D
var _faces8: Texture2D
var _faces10: Texture2D


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_faces = load("res://art/portrait/portrait_01.png")
	_faces2 = load("res://art/portrait/portrait_04.png")
	_faces3 = load("res://art/portrait/portrait_05.png")
	_faces4 = load("res://art/portrait/portrait_06.png") if ResourceLoader.exists("res://art/portrait/portrait_06.png") else null
	_faces5 = load("res://art/portrait/portrait_07.png") if ResourceLoader.exists("res://art/portrait/portrait_07.png") else null
	_faces6 = load("res://art/portrait/portrait_08.png") if ResourceLoader.exists("res://art/portrait/portrait_08.png") else null
	_faces7 = load("res://art/portrait/portrait_09.png") if ResourceLoader.exists("res://art/portrait/portrait_09.png") else null
	_faces8 = load("res://art/portrait/portrait_10.png") if ResourceLoader.exists("res://art/portrait/portrait_10.png") else null
	_faces10 = load("res://art/portrait/portrait_11.png") if ResourceLoader.exists("res://art/portrait/portrait_11.png") else null

	_panel = Panel.new()
	_panel.position = Vector2(16, 262)
	_panel.size = Vector2(608, 86)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.11, 0.10, 0.16, 0.94)
	sb.border_color = Color(0.86, 0.78, 0.55)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(5)
	_panel.add_theme_stylebox_override("panel", sb)
	add_child(_panel)

	_face = TextureRect.new()
	_face.position = Vector2(8, 7)
	_face.size = Vector2(72, 72)
	_face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_panel.add_child(_face)

	_name = Util.label(12, Color(1.0, 0.86, 0.5))
	_name.position = Vector2(90, 6)
	_panel.add_child(_name)

	_text = Util.label(13)
	_text.position = Vector2(90, 26)
	_text.size = Vector2(506, 52)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.add_theme_constant_override("line_spacing", 3)
	_panel.add_child(_text)

	_hint = Util.label(10, Color(1, 1, 1, 0.6))
	_hint.text = "▼"
	_hint.position = Vector2(588, 66)
	_panel.add_child(_hint)

	# 아직 만들지 않은 연출은 그 글을 회색으로 띄운다
	_stage = Util.label(12, Color(0.85, 0.85, 0.85))
	_stage.position = Vector2(40, 280)
	_stage.size = Vector2(560, 60)
	_stage.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_stage.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_stage.add_theme_color_override("font_outline_color", Color.BLACK)
	_stage.add_theme_constant_override("outline_size", 4)
	add_child(_stage)

	visible = false


## 대본의 줄들(변환기가 만든 꼴)을 튼다. 조건이 붙은 줄(싸우는 중 말풍선)은 건너뛴다.
func play(lines: Array) -> void:
	_pages.clear()
	for l: Dictionary in lines:
		if l["t"] == "stage":
			_pages.append({"who": "", "text": l["text"], "kind": "stage"})
		elif l["t"] == "say" and not l.has("cond"):
			var kind := "say"
			if l.get("inner", false):
				kind = "inner"
			elif l["who"] == "":
				kind = "narration"
			for part: String in _split(l["text"]):
				_pages.append({"who": l["who"], "text": part, "kind": kind})
	if _pages.is_empty():
		finished.emit()
		return
	_i = 0
	active = true
	visible = true
	_show_page()


func advance() -> void:
	if not active:
		return
	var total: int = _pages[_i]["text"].length()
	if _shown < total:
		_shown = total
		return
	_i += 1
	if _i >= _pages.size():
		active = false
		visible = false
		finished.emit()
	else:
		_show_page()


func _process(delta: float) -> void:
	if not active:
		return
	var p: Dictionary = _pages[_i]
	_shown = min(_shown + CHARS_PER_SEC * delta, p["text"].length())
	var done: bool = _shown >= p["text"].length()
	if p["kind"] == "stage":
		_stage.visible_characters = -1
	else:
		_text.visible_characters = -1 if done else int(_shown)
	_hint.visible = done


func _unhandled_input(event: InputEvent) -> void:
	if not active:
		return
	var click: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	if event.is_action_pressed("interact") or event.is_action_pressed("roll") or click:
		advance()
		get_viewport().set_input_as_handled()


func _show_page() -> void:
	var p: Dictionary = _pages[_i]
	var said := false
	for o: Array in ONOMA:
		if String(p["text"]).contains(o[0]):
			var nm: String = o[1]
			if nm == "stamp_reject" and (String(p["text"]).contains("승인") or String(p["text"]).contains("처리 완료")):
				nm = "stamp_approve"
			Sound.play(nm)
			said = true
			break
	if not said and _i > 0:
		Sound.play("paper_flip", -18.0, 0.15)
	page_shown.emit(p)
	_shown = 0.0
	var is_stage: bool = p["kind"] == "stage"
	_panel.visible = not is_stage
	_stage.visible = is_stage
	if is_stage:
		_stage.text = "( %s )" % p["text"]
		_shown = p["text"].length()
		return
	_text.text = p["text"]
	_text.visible_characters = 0
	match p["kind"]:
		"inner":
			_name.text = "나 (혼잣말)"
			_text.add_theme_color_override("font_color", Color(0.72, 0.82, 0.95))
		"narration":
			_name.text = ""
			_text.add_theme_color_override("font_color", Color(0.95, 0.93, 0.85))
		_:
			_name.text = p["who"]
			_text.add_theme_color_override("font_color", Color.WHITE)
	var who: String = "나" if p["kind"] == "inner" else p["who"]
	if PORTRAITS.has(who) or PORTRAITS2.has(who) or PORTRAITS3.has(who) or (PORTRAITS4.has(who) and _faces4 != null) or (PORTRAITS5.has(who) and _faces5 != null) or (PORTRAITS6.has(who) and _faces6 != null) or (PORTRAITS7.has(who) and _faces7 != null) or (PORTRAITS8.has(who) and _faces8 != null) or (PORTRAITS10.has(who) and _faces10 != null):
		var n: int = 0
		var at := AtlasTexture.new()
		for pair: Array in [[PORTRAITS, _faces], [PORTRAITS2, _faces2], [PORTRAITS3, _faces3], [PORTRAITS4, _faces4], [PORTRAITS5, _faces5], [PORTRAITS6, _faces6], [PORTRAITS7, _faces7], [PORTRAITS8, _faces8], [PORTRAITS10, _faces10]]:
			if (pair[0] as Dictionary).has(who):
				n = pair[0][who]
				at.atlas = pair[1]
				break
		at.region = Rect2((n % 3) * 96, (n / 3) * 96, 96, 96)
		_face.texture = at
		_face.visible = true
		_name.position.x = 90
		_text.position.x = 90
		_text.size.x = 506
	else:
		_face.visible = false
		_name.position.x = 16
		_text.position.x = 16
		_text.size.x = 580


## 두 줄을 넘는 글은 문장 끝에서 나눠 여러 번에 보여 준다.
func _split(text: String) -> Array:
	if text.length() <= PAGE_CHARS:
		return [text]
	var out: Array = []
	var cur := ""
	var sentence := ""
	for ch in text:
		sentence += ch
		if ch in [".", "?", "!", "…"]:
			continue
		if ch == " " and sentence.length() > 1 and sentence[sentence.length() - 2] in [".", "?", "!", "…"]:
			if cur.length() + sentence.length() > PAGE_CHARS and cur != "":
				out.append(cur.strip_edges())
				cur = ""
			cur += sentence
			sentence = ""
	if cur.length() + sentence.length() > PAGE_CHARS and cur != "":
		out.append(cur.strip_edges())
		cur = ""
	cur += sentence
	if cur.strip_edges() != "":
		out.append(cur.strip_edges())
	return out
