extends Control
## 7-1: 전입 관리국 문 위의 커다란 호명판. "현재 호명 번호: 1". 아래 녹슨 놋쇠 명판은 나중에 보인다(plaque()).

const Util := preload("res://core/util.gd")
var _t := 0.0
var _plaque := -1.0           ## 명판이 보이기 시작한 뒤 흐른 시간(-1이면 아직)


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	preload("res://core/sound.gd").play("callboard_flip")


func plaque() -> void:
	if _plaque < 0.0:
		_plaque = 0.0


func _process(delta: float) -> void:
	_t += delta
	if _plaque >= 0.0:
		_plaque += delta
	queue_redraw()


func _draw() -> void:
	var a: float = min(1.0, _t * 2.0)
	var f := Util.font()
	var r := Rect2(160, 20, 320, 150)
	draw_rect(Rect2(r.position + Vector2(3, 4), r.size), Color(0, 0, 0, 0.35 * a))
	draw_rect(r, Color(0.78, 0.62, 0.28, a))
	draw_rect(r.grow(-6), Color(0.06, 0.06, 0.08, a))
	draw_rect(r, Color(0.45, 0.32, 0.12, a), false, 2.0)
	draw_string(f, r.position + Vector2(0, 30), "전입 관리국", HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 13, Color(0.95, 0.85, 0.5, a))
	draw_string(f, r.position + Vector2(0, 50), "현재 호명 번호", HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 10, Color(0.9, 0.9, 0.9, 0.8 * a))
	# 숫자 하나가 천천히 깜빡인다
	var blink := 0.75 + 0.25 * sin(_t * 2.0)
	draw_string(f, r.position + Vector2(0, 118), "1", HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 56, Color(1.0, 0.55, 0.25, a * blink))
	if _plaque >= 0.0:
		var b: float = min(1.0, _plaque * 2.0)
		var p := Rect2(220, 178, 200, 34)
		draw_rect(p, Color(0.45, 0.38, 0.2, b))
		draw_rect(p.grow(-3), Color(0.55, 0.47, 0.26, b))
		for k in 6:
			draw_circle(p.position + Vector2(20 + k * 31, 8 + (k * 7) % 18), 4.0 + k % 3, Color(0.3, 0.45, 0.35, 0.55 * b))
		draw_rect(p, Color(0.3, 0.24, 0.12, b), false, 1.0)
		draw_string(f, p.position + Vector2(0, 22), "호명 개시일: 삼십 년 전", HORIZONTAL_ALIGNMENT_CENTER, p.size.x, 10, Color(0.15, 0.12, 0.08, b))
