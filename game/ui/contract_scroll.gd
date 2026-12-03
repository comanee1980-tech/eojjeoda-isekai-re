extends Control
## 7-8: 근위대장 격식이 펼친 용사 공급 계약 두루마리. 낭독되는 조항이 한 줄씩 적힌다(add()).

const Util := preload("res://core/util.gd")
var _t := 0.0
var _lines: Array = []        ## [{text, t}]
var _tex: Texture2D


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var p := "res://art/bg/contract_scroll.png"
	_tex = load(p) if ResourceLoader.exists(p) else null


func add(text: String) -> void:
	text = text.trim_prefix("\"").trim_suffix("\"")
	_lines.append({"text": text, "t": 0.0})


func _process(delta: float) -> void:
	_t += delta
	for l: Dictionary in _lines:
		l["t"] = float(l["t"]) + delta
	queue_redraw()


func _draw() -> void:
	var a: float = min(1.0, _t * 2.0)
	var r := Rect2(200, 6, 240, 250)
	if _tex != null:
		draw_texture_rect(_tex, r, false, Color(1, 1, 1, a))
	else:
		draw_rect(r, Color(0.93, 0.88, 0.74, a))
		draw_rect(r, Color(0.75, 0.6, 0.25, a), false, 3.0)
	var f := Util.font()
	var ink := Color(0.22, 0.15, 0.08)
	draw_string(f, r.position + Vector2(0, 46), "용사 공급 계약", HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 12, Color(ink, a))
	var y := 66.0
	for l: Dictionary in _lines:
		var b: float = min(1.0, float(l["t"]) * 2.5) * a
		for row: String in _wrap(f, String(l["text"]), 8, r.size.x - 70):
			draw_string(f, r.position + Vector2(35, y), row, HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 70, 8, Color(ink, b))
			y += 11.0
		y += 4.0


func _wrap(f: Font, text: String, size: int, width: float) -> Array:
	var out: Array = []
	var cur := ""
	for ch: String in text.split(""):
		if f.get_string_size(cur + ch, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > width and cur != "":
			out.append(cur)
			cur = ch.strip_edges(true, false) if ch == " " else ch
		else:
			cur += ch
	if cur != "":
		out.append(cur)
	return out
