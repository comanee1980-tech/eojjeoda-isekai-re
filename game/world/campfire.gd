extends Node2D
## 2-9 모닥불: 그림 대신 그린 장작과 흔들리는 불꽃, 둘레의 따뜻한 빛.

var _t := 0.0


func _process(delta: float) -> void:
	if int(_t / 3.6) != int((_t + delta) / 3.6) or _t == 0.0:
		preload("res://core/sound.gd").play("campfire", -8.0, 0.05, global_position)
	_t += delta
	queue_redraw()


func _draw() -> void:
	# 둘레 빛
	for i in 4:
		draw_circle(Vector2(0, -6), 70.0 - i * 14.0, Color(1.0, 0.6, 0.25, 0.06 + i * 0.02))
	# 장작
	draw_line(Vector2(-12, 2), Vector2(12, -4), Color(0.35, 0.2, 0.1), 4.0)
	draw_line(Vector2(-12, -4), Vector2(12, 2), Color(0.3, 0.17, 0.08), 4.0)
	# 불꽃
	for i in 5:
		var k := float(i)
		var h := 14.0 + 6.0 * sin(_t * 9.0 + k * 1.7)
		var x := (k - 2.0) * 3.5 + sin(_t * 7.0 + k) * 1.5
		var col := Color(1.0, 0.85 - k * 0.08, 0.3, 0.9)
		draw_colored_polygon(PackedVector2Array([Vector2(x - 4, -2), Vector2(x + 4, -2), Vector2(x, -2 - h)]), col)
	# 불티
	for i in 3:
		var p := fmod(_t * 0.8 + i * 0.33, 1.0)
		draw_circle(Vector2(sin(_t * 3.0 + i) * 6.0, -20 - p * 30.0), 1.2, Color(1, 0.8, 0.4, 1.0 - p))
