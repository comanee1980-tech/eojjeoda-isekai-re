extends Control
## 6-1: 대기소 기슭의 커다란 나무 표지판. 글씨 아래 숫자판이 달려 있고, 번호표를 뽑으면 한 칸 달칵 넘어간다.

const Util := preload("res://core/util.gd")
var count := 40112
var _t := 0.0
var _flip := -1.0             ## 넘어가는 중이면 0부터 1까지


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func flip() -> void:
	_flip = 0.0


func _process(delta: float) -> void:
	_t += delta
	if _flip >= 0.0:
		_flip += delta * 2.5
		if _flip >= 0.5 and count == 40112:
			count = 40113
		if _flip >= 1.0:
			_flip = -1.0
	queue_redraw()


func _num(n: int) -> String:
	var s := str(n)
	return s.substr(0, s.length() - 3) + "," + s.substr(s.length() - 3)


func _draw() -> void:
	var a: float = min(1.0, _t * 2.0)
	var r := Rect2(170, 22, 300, 150)
	draw_rect(Rect2(r.position + Vector2(3, 4), r.size), Color(0, 0, 0, 0.35 * a))
	draw_rect(r, Color(0.52, 0.36, 0.22, a))
	for k in 5:
		draw_line(Vector2(r.position.x, r.position.y + 30 * k + 15), Vector2(r.end.x, r.position.y + 30 * k + 15), Color(0.42, 0.28, 0.16, 0.6 * a), 1.0)
	draw_rect(r, Color(0.3, 0.2, 0.1, a), false, 2.0)
	var f := Util.font()
	var ink := Color(0.98, 0.94, 0.82, a)
	draw_string(f, r.position + Vector2(0, 26), "전입 관리국 임시 대기소", HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 13, ink)
	draw_string(f, r.position + Vector2(0, 46), "순서대로 호명합니다.", HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 10, Color(ink, 0.8 * a))
	# 숫자판: 검은 칸에 흰 숫자, 넘어갈 때 위아래로 접힌다
	var board := Rect2(r.position.x + 40, r.position.y + 60, r.size.x - 80, 40)
	draw_rect(board, Color(0.08, 0.08, 0.1, a))
	var sy := 1.0
	if _flip >= 0.0:
		sy = abs(cos(_flip * PI))
	var txt := "대기 인원 %s명" % _num(count)
	draw_set_transform(board.get_center(), 0.0, Vector2(1.0, max(0.05, sy)))
	draw_string(f, Vector2(-board.size.x / 2.0, 6), txt, HORIZONTAL_ALIGNMENT_CENTER, board.size.x, 16, Color(1, 1, 1, a))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_line(Vector2(board.position.x, board.get_center().y), Vector2(board.end.x, board.get_center().y), Color(0, 0, 0, 0.8 * a), 1.0)
	draw_string(f, r.position + Vector2(0, 128), "금일 호명: 0명 · 전일 호명: 0명 · 금월 호명: 0명", HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 9, Color(ink, 0.75 * a))
