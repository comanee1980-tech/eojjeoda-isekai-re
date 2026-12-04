extends Node2D
## 날아가는 눈덩이·얼음덩이(삐진 눈사람, 꽁꽁이, 설인 대장). 던진 자리에서 노린 자리로 포물선을 그리며 날아간다.
## 떨어질 자리에는 그림자가 미리 보여서, 보고 비키거나 구르면 피할 수 있다. 맞았는지는 world가 정한다.
## 돌쇠가 막아서는 중이면 world가 block()을 불러 그 자리에서 부서진다.

signal landed(ball: Node2D)       ## 땅에 닿았다(world가 둘레의 주인공에게 피해를 준다)

const Sound := preload("res://core/sound.gd")

var from := Vector2.ZERO
var to := Vector2.ZERO
var damage := 10
var size := 7.0                   ## 눈덩이 반지름(보스는 크다)
var splash := 22.0                ## 떨어진 자리 둘레 이 안이면 맞는다
var speed := 260.0
var ice := false                  ## 얼음덩이(꽁꽁이): 푸르고 모나게
var blocked := false
var thrower: Node2D

var _t := 0.0
var _dur := 0.6
var _done := false
var _burst := 0.0


func _ready() -> void:
	position = from
	_dur = clampf(from.distance_to(to) / speed, 0.35, 1.6)
	z_index = 60
	top_level = true


func progress() -> float:
	return clampf(_t / _dur, 0.0, 1.0)


## 공이 지금 땅 위 어디쯤인가(그림자 자리)
func ground_pos() -> Vector2:
	return from.lerp(to, progress())


func block() -> void:
	if _done:
		return
	blocked = true
	_done = true
	Sound.play("parry", -3.0, 0.08, global_position)
	_burst = 0.35


func _process(delta: float) -> void:
	if _done:
		_burst -= delta
		queue_redraw()
		if _burst <= 0.0:
			queue_free()
		return
	_t += delta
	position = ground_pos()
	queue_redraw()
	if _t >= _dur:
		_done = true
		_burst = 0.35
		Sound.play("snowball_hit", -3.0, 0.1, global_position)
		landed.emit(self)


func _draw() -> void:
	var p := progress()
	if _done:
		# 부서지는 눈가루
		var k: float = 1.0 - _burst / 0.35
		for i in 8:
			var d := Vector2.from_angle(TAU * i / 8.0 + 0.3) * (6.0 + 22.0 * k) * Vector2(1.0, 0.6)
			draw_circle(d + Vector2(0, -size * 0.6 if blocked else 0.0), size * 0.45 * (1.0 - k), Color(0.92, 0.97, 1.0, 1.0 - k) if not ice else Color(0.6, 0.85, 1.0, 1.0 - k))
		return
	# 떨어질 자리: 붉은 테두리가 점점 진해진다(예고)
	var land := to - position
	draw_set_transform(land, 0.0, Vector2(1.0, 0.55))
	draw_circle(Vector2.ZERO, splash, Color(0.85, 0.25, 0.2, 0.10 + 0.18 * p))
	draw_arc(Vector2.ZERO, splash, 0, TAU, 28, Color(1, 0.4, 0.3, 0.35 + 0.45 * p), 1.5)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.55))
	draw_circle(Vector2.ZERO, size * 0.9, Color(0, 0, 0, 0.25))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# 공: 포물선 높이
	var h := sin(p * PI) * (30.0 + from.distance_to(to) * 0.18) + 16.0 * (1.0 - p)
	var c := Vector2(0, -h)
	if ice:
		var pts := PackedVector2Array()
		for i in 6:
			pts.append(c + Vector2.from_angle(TAU * i / 6.0 + _t * 6.0) * size * (1.0 if i % 2 == 0 else 0.75))
		draw_colored_polygon(pts, Color(0.62, 0.86, 1.0))
		draw_polyline(pts + PackedVector2Array([pts[0]]), Color(0.2, 0.4, 0.65), 1.5)
	else:
		draw_circle(c, size + 1.0, Color(0.35, 0.45, 0.6))
		draw_circle(c, size, Color(0.96, 0.98, 1.0))
		draw_circle(c + Vector2(-size * 0.3, -size * 0.35), size * 0.35, Color(1, 1, 1))
