extends Control
## 8장 서류 한 장을 화면 위쪽에 크게 보여 준다. 낭독되는 해설 줄이 한 줄씩 적힌다(add()).
##   style "print": 찍어 낸 소환 신청서(8-2), "note": 공책을 찢은 뭉게의 신청서(8-2),
##   "gold": 금박 테두리 용사 자격 인정서(8-8, art/bg/gold_paper.png)

const Util := preload("res://core/util.gd")
var title := ""
var style := "print"
var _t := 0.0
var _lines: Array = []        ## [{text, t}]
var _tex: Texture2D


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if style == "gold":
		var p := "res://art/bg/gold_paper.png"
		_tex = load(p) if ResourceLoader.exists(p) else null


func add(text: String) -> void:
	text = text.trim_prefix("\"").trim_suffix("\"").replace("\" ", " ").replace(" \"", " ")
	_lines.append({"text": text, "t": 0.0})
	preload("res://core/sound.gd").play("pen_write", -4.0)


func _process(delta: float) -> void:
	_t += delta
	for l: Dictionary in _lines:
		l["t"] = float(l["t"]) + delta
	queue_redraw()


func _draw() -> void:
	var a: float = min(1.0, _t * 2.0)
	var r := Rect2(205, 8, 230, 240)
	var ink := Color(0.18, 0.16, 0.2)
	var size := 8
	draw_rect(Rect2(r.position + Vector2(4, 5), r.size), Color(0, 0, 0, 0.35 * a))
	match style:
		"gold":
			if _tex != null:
				draw_texture_rect(_tex, r, false, Color(1, 1, 1, a))
			else:
				draw_rect(r, Color(0.95, 0.91, 0.78, a))
				draw_rect(r.grow(-4), Color(0.8, 0.62, 0.2, a), false, 3.0)
			ink = Color(0.25, 0.17, 0.06)
		"note":
			# 공책 종이: 파란 줄, 빨간 여백 줄, 찢긴 왼쪽 가장자리
			draw_rect(r, Color(0.97, 0.96, 0.9, a))
			for k in 20:
				draw_line(Vector2(r.position.x, r.position.y + 28 + k * 11), Vector2(r.end.x, r.position.y + 28 + k * 11), Color(0.55, 0.7, 0.9, 0.6 * a))
			draw_line(Vector2(r.position.x + 22, r.position.y), Vector2(r.position.x + 22, r.end.y), Color(0.9, 0.45, 0.45, 0.7 * a))
			for k in 24:
				draw_rect(Rect2(r.position.x - 2, r.position.y + k * 10, 3 + (k * 7) % 4, 6), Color(0.1, 0.1, 0.12, a))
			ink = Color(0.25, 0.25, 0.4)
			size = 9
		_:
			# 찍어 낸 양식: 회색 칸 줄과 귀퉁이의 작은 붉은 도장
			draw_rect(r, Color(0.94, 0.93, 0.89, a))
			draw_rect(r.grow(-6), Color(0.55, 0.55, 0.58, a), false, 1.0)
			draw_circle(r.end - Vector2(26, 26), 13.0, Color(0.8, 0.2, 0.2, 0.55 * a))
			draw_circle(r.end - Vector2(26, 26), 10.0, Color(0.94, 0.93, 0.89, a))
	var f := Util.font()
	var top := 46.0 if style == "gold" else 30.0
	draw_string(f, r.position + Vector2(0, top), title, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 12, Color(ink, a))
	var y := top + 22.0
	var pad := 38.0 if style == "gold" else 30.0
	for l: Dictionary in _lines:
		var b: float = min(1.0, float(l["t"]) * 2.5) * a
		for row: String in _wrap(f, String(l["text"]), size, r.size.x - pad * 2.0):
			draw_string(f, r.position + Vector2(pad, y), row, HORIZONTAL_ALIGNMENT_LEFT, r.size.x - pad * 2.0, size, Color(ink, b))
			y += size + 4.0
		y += 4.0


func _wrap(f: Font, text: String, sz: int, width: float) -> Array:
	var out: Array = []
	var cur := ""
	for ch: String in text.split(""):
		if f.get_string_size(cur + ch, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x > width and cur != "":
			out.append(cur)
			cur = "" if ch == " " else ch
		else:
			cur += ch
	if cur != "":
		out.append(cur)
	return out
