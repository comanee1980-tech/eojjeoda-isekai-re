extends Control
## 3-7: 공문 세 장을 납작한 돌 위에 나란히 놓는다. 주인공이 한 장씩 짚을 때마다(page 연출에 맞춰) 그 장이 밝아지고,
## "날짜 없음. 담당자 없음. 사유 없음."에서 세 장의 같은 빈칸에 붉은 테두리가 차례로 켜진다.
## mode: 0 세 장만 · 1 첫째 짚음 · 2 둘째 · 3 셋째 · 4 빈칸 셋 모두 · 5 도장
## 4-7에서는 count = 4(설인의 "방벽 설치 명령"까지 네 장): mode 6 제목을 차례로 짚음 · 7 네 장 모두 "막는 서류"로 붉게

const Util := preload("res://core/util.gd")
const PAPERS := [
	["엘름 평원", "왕슬라임 둥지 거주 불허", "대상: 북쪽 바위 둥지 거주 대형 슬라임"],
	["모렐 마을", "축제 참가 허가 취소", "대상: 남쪽 숲 거주 대형 균류"],
	["오아시스", "용수 사용 정지", "대상: 전 주민 및 대형 파충류"],
	["테르멘", "동쪽 경계 방벽 설치 명령", "대상: 설원 거주 대형 설인"],
	["네벨", "소환 신청 승인 · 친구 1명", "배송 완료(주소: 엘름 평원)"],
]
var mode := 0
var count := 3
var _t := 0.0


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _draw() -> void:
	var a: float = min(1.0, _t * 2.5)
	draw_rect(Rect2(0, 0, 640, 360), Color(0.02, 0.02, 0.05, 0.6 * a))
	# 납작한 돌(4-7은 얼음판)
	var stone := Color(0.42, 0.38, 0.34, a) if count == 3 else Color(0.62, 0.78, 0.88, a)
	draw_rect(Rect2(60, 70, 520, 210), stone)
	draw_rect(Rect2(60, 70, 520, 210), Color(0.25, 0.22, 0.2, a) if count == 3 else Color(0.3, 0.45, 0.6, a), false, 2.0)
	var f := Util.font()
	var cw := 150.0 if count == 3 else (116.0 if count == 4 else 96.0)
	var gap := 16.0 if count == 3 else (12.0 if count == 4 else 8.0)
	var x0 := 60.0 + (520.0 - (count * cw + (count - 1) * gap)) / 2.0
	for i in count:
		var r := Rect2(x0 + i * (cw + gap), 86, cw, 180)
		var lit: bool = mode == i + 1 or (mode >= 4 and mode != 6) or (mode == 6 and _blank_t() * 1.2 >= i)
		var paper := Color(0.95, 0.92, 0.83, a) if lit or mode == 0 else Color(0.72, 0.7, 0.64, a)
		draw_rect(Rect2(r.position + Vector2(2, 3), r.size), Color(0, 0, 0, 0.35 * a))
		draw_rect(r, paper)
		draw_rect(r, Color(0.5, 0.42, 0.3, a), false, 1.0)
		var ink := Color(0.15, 0.12, 0.1, a)
		draw_string(f, r.position + Vector2(0, 18), "공 문", HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 11, ink)
		draw_string(f, r.position + Vector2(0, 34), PAPERS[i][0], HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 8, Color(ink, 0.6 * a))
		draw_string(f, r.position + Vector2(8, 54), PAPERS[i][1], HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 16, 8, ink)
		draw_string(f, r.position + Vector2(8, 68), PAPERS[i][2], HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 16, 7, Color(ink, 0.8 * a))
		for k in 3:
			var y := r.position.y + 90 + k * 16
			draw_string(f, Vector2(r.position.x + 8, y), ["날짜", "담당", "사유"][k], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(ink, 0.7 * a))
			draw_line(Vector2(r.position.x + 36, y + 2), Vector2(r.end.x - 8, y + 2), Color(ink, 0.35 * a), 1.0)
			if mode >= 4:
				var on := clampf((_blank_t() - k * 0.35) * 3.0, 0.0, 1.0)
				draw_rect(Rect2(r.position.x + 34, y - 10, r.size.x - 40, 14), Color(0.85, 0.1, 0.1, on * a), false, 1.5)
		# 붉은 도장과 구석 문양
		var c := r.position + Vector2(r.size.x - 38, r.size.y - 30)
		var red := Color(0.8, 0.12, 0.12, 0.85 * a)
		draw_arc(c, 20, 0, TAU, 28, red, 2.0)
		draw_string(f, c + Vector2(-20, 3), "처리 완료", HORIZONTAL_ALIGNMENT_CENTER, 40, 7, red)
		var e := c + Vector2(24, 18)
		draw_colored_polygon(PackedVector2Array([e + Vector2(-5, 1), e + Vector2(-4, -4), e + Vector2(-2, 0), e + Vector2(0, -5), e + Vector2(2, 0), e + Vector2(4, -4), e + Vector2(5, 1)]), red)
		if mode == 5:
			draw_arc(c, 24 + sin(_t * 6.0) * 2.0, 0, TAU, 28, Color(1, 0.9, 0.4, a), 1.5)
		if lit and mode in [1, 2, 3]:
			draw_rect(r.grow(3), Color(1, 0.9, 0.5, (0.6 + 0.3 * sin(_t * 5.0)) * a), false, 2.0)
		if mode == 6 and lit:
			draw_line(Vector2(r.position.x + 8, 57 + r.position.y - 0), Vector2(r.end.x - 8, 57 + r.position.y), Color(0.85, 0.1, 0.1, a), 1.5)
		if count == 5 and i == 4:
			draw_rect(r.grow(2), Color(0.35, 0.8, 0.4, (0.6 + 0.3 * sin(_t * 3.0)) * a), false, 2.0)
			draw_string(f, Vector2(r.position.x, r.end.y + 16), "처음으로 허락", HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 9, Color(0.6, 1, 0.65, a))
		if mode == 7:
			draw_rect(r.grow(3), Color(0.9, 0.15, 0.15, (0.6 + 0.3 * sin(_t * 4.0)) * a), false, 2.0)
			draw_string(f, Vector2(r.position.x, r.end.y + 16), "막는 서류", HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 9, Color(1, 0.6, 0.55, a))


var _mode4_at := -1.0


func _blank_t() -> float:
	if _mode4_at < 0.0:
		_mode4_at = _t
	return _t - _mode4_at
