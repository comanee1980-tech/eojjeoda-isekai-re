extends Control
## 5-4: 새벽빛 검 손잡이에 끈으로 묶여 있던 누렇게 바랜 쪽지. 회사원의 글씨.

const Util := preload("res://core/util.gd")
var _t := 0.0


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _draw() -> void:
	var a: float = min(1.0, _t * 2.0)
	draw_rect(Rect2(0, 0, 640, 360), Color(0.02, 0.03, 0.06, 0.55 * a))
	var r := Rect2(190, 40, 260, 200)
	draw_rect(Rect2(r.position + Vector2(3, 4), r.size), Color(0, 0, 0, 0.35 * a))
	draw_rect(r, Color(0.86, 0.79, 0.6, a))
	# 접힌 자국과 얼룩
	draw_line(Vector2(r.position.x, r.position.y + 100), Vector2(r.end.x, r.position.y + 100), Color(0.6, 0.52, 0.36, 0.5 * a), 1.0)
	draw_line(Vector2(r.position.x + 130, r.position.y), Vector2(r.position.x + 130, r.end.y), Color(0.6, 0.52, 0.36, 0.35 * a), 1.0)
	draw_circle(r.position + Vector2(220, 40), 16, Color(0.7, 0.6, 0.4, 0.25 * a))
	# 끈 구멍
	draw_circle(r.position + Vector2(130, 10), 4, Color(0.45, 0.35, 0.2, a))
	var f := Util.font()
	var ink := Color(0.18, 0.15, 0.2, a)
	var lines := ["문 앞까지 왔음.", "검은 두고 감.", "집에는 필요 없으니까."]
	for i in lines.size():
		draw_string(f, r.position + Vector2(22, 52 + i * 26), lines[i], HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 40, 14, ink)
	var small: float = clampf((_t - 1.6) * 2.0, 0.0, 1.0)      # 아래 작은 글씨는 조금 늦게
	draw_string(f, r.position + Vector2(110, 170), "드디어 퇴근.", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(ink, small * a))
	draw_line(r.position + Vector2(108, 174), r.position + Vector2(178, 174), Color(ink, 0.5 * small * a), 1.0)
