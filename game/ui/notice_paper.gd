extends Control
## 2-7: 버섯 대왕이 꺼낸 공문을 크게 보여 준다. 사유 칸은 비어 있고, 붉은 "처리 완료" 도장의 구석에 작은 문양.
## 문양은 7-7에서 왕실 문양으로 밝혀진다(루루의 머리띠 한가운데에 같은 것).

const Util := preload("res://core/util.gd")
var _t := 0.0


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _draw() -> void:
	var a: float = min(1.0, _t * 3.0)
	draw_rect(Rect2(0, 0, 640, 360), Color(0, 0, 0, 0.55 * a))
	var r := Rect2(200, 30, 240, 220)
	draw_rect(Rect2(r.position + Vector2(3, 4), r.size), Color(0, 0, 0, 0.4 * a))
	draw_rect(r, Color(0.95, 0.92, 0.83, a))
	draw_rect(r, Color(0.5, 0.42, 0.3, a), false, 1.0)
	var f := Util.font()
	var ink := Color(0.15, 0.12, 0.1, a)
	draw_string(f, r.position + Vector2(0, 26), "공 문", HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 14, ink)
	draw_string(f, r.position + Vector2(16, 56), "모렐 마을 축제 참가 허가 취소", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, ink)
	draw_string(f, r.position + Vector2(16, 74), "대상: 남쪽 숲 거주 대형 균류", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, ink)
	for k in 3:
		var y := r.position.y + 100 + k * 18
		draw_string(f, Vector2(r.position.x + 16, y), ["날짜", "담당", "사유"][k], HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(ink, 0.7 * a))
		draw_line(Vector2(r.position.x + 48, y + 2), Vector2(r.end.x - 16, y + 2), Color(ink, 0.35 * a), 1.0)
	# 붉은 도장 "처리 완료"
	var c := r.position + Vector2(170, 180)
	var red := Color(0.8, 0.12, 0.12, 0.85 * a)
	draw_arc(c, 26, 0, TAU, 36, red, 2.5)
	draw_string(f, c + Vector2(-26, 4), "처리 완료", HORIZONTAL_ALIGNMENT_CENTER, 52, 10, red)
	# 구석의 작은 문양: 왕관 꼴(삼각 셋)과 그 아래 반달. 반짝이며 눈길을 끈다
	var e := r.position + Vector2(r.size.x - 22, r.size.y - 18)
	var g := Color(0.75, 0.1, 0.1, (0.6 + 0.4 * sin(_t * 6.0)) * a)
	draw_colored_polygon(PackedVector2Array([e + Vector2(-8, 2), e + Vector2(-6, -6), e + Vector2(-3, 0), e + Vector2(0, -8), e + Vector2(3, 0), e + Vector2(6, -6), e + Vector2(8, 2)]), g)
	draw_arc(e + Vector2(0, 5), 6, 0.2, PI - 0.2, 10, g, 1.5)
	draw_arc(e + Vector2(0, -1), 13, 0, TAU, 24, Color(1, 0.9, 0.4, 0.8 * a * (0.5 + 0.5 * sin(_t * 6.0))), 1.5)
