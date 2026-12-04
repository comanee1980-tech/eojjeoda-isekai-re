extends Node2D
## 봉구의 화살. 노린 몬스터 쪽으로 날아가 맞거나, 빗나가면 옆으로 지나쳐 땅에 꽂힌다.

signal landed(hit: bool, shooter: String)

const SPEED := 360.0
const Sound := preload("res://core/sound.gd")

var foe: Node2D
var damage := 0
var sure := true              ## 거짓이면 빗나간다
var duty := false             ## 겨눠 쏘기(날아다니는 것을 떨어뜨린다)
var shooter := ""
var fire := false             ## 꾸벅의 화염구(물방울 슬라임을 증발시키고 분신을 지운다)
var say_damage: Callable

var _goal := Vector2.ZERO
var _dir := Vector2.RIGHT
var _stuck := 0.0


func _ready() -> void:
	z_index = 5
	_goal = foe.global_position + Vector2(0, -12)
	if not sure:
		# 빗나감: 옆으로 벗어난 곳을 지나 더 멀리 간다
		var side := (_goal - global_position).normalized().orthogonal() * (22.0 if randf() < 0.5 else -22.0)
		_goal += side + (_goal - global_position).normalized() * 46.0
	_dir = (_goal - global_position).normalized()
	rotation = _dir.angle()
	Sound.play("fx_fire" if fire else "arrow", -4.0, 0.08, global_position)


func _process(delta: float) -> void:
	if _stuck > 0.0:
		_stuck -= delta
		modulate.a = clamp(_stuck, 0.0, 1.0)
		if _stuck <= 0.0:
			queue_free()
		return
	if sure and is_instance_valid(foe):
		_goal = foe.global_position + Vector2(0, -12)
		_dir = (_goal - global_position).normalized()
		rotation = _dir.angle()
	var step := SPEED * delta
	if global_position.distance_to(_goal) <= step:
		global_position = _goal
		if sure and is_instance_valid(foe) and foe.state != "dying":
			if duty:
				foe.ground(4.0)
			if foe.take_hit(damage, global_position - _dir * 20.0, 50.0, "fire" if fire else "arrow"):
				say_damage.call(str(damage), foe.global_position + Vector2(0, -26), Color(0.75, 1.0, 0.7))
			landed.emit(true, shooter)
			queue_free()
		else:
			landed.emit(false, shooter)
			_stuck = 1.6           # 땅에 꽂힌 채 잠깐 남는다
	else:
		global_position += _dir * step


func _draw() -> void:
	if fire:
		draw_circle(Vector2.ZERO, 6.0, Color(1, 0.5, 0.15, 0.45))
		draw_circle(Vector2.ZERO, 4.0, Color(1, 0.7, 0.25))
		draw_circle(Vector2(1, -1), 2.0, Color(1, 0.95, 0.7))
		draw_line(Vector2(-12, 0), Vector2(-4, 0), Color(1, 0.55, 0.2, 0.6), 2.0)
		return
	draw_line(Vector2(-9, 0), Vector2(5, 0), Color(0.45, 0.3, 0.18), 1.0)
	draw_line(Vector2(5, 0), Vector2(8, 0), Color(0.85, 0.85, 0.9), 2.0)
	draw_line(Vector2(-9, 0), Vector2(-6, -2), Color.WHITE, 1.0)
	draw_line(Vector2(-9, 0), Vector2(-6, 2), Color.WHITE, 1.0)
