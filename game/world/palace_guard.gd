extends Node2D
## 10-1 왕궁 뜰을 도는 근위병. 정해진 점들을 오가며 앞쪽 부채꼴을 본다.
## 주인공이 부채꼴 안에 들면 spotted를 보낸다. 가까이서 뛰면(발소리) 그쪽으로 돌아본다.

signal spotted(g: Node2D)

const SHEET := "res://art/npc/villagers_21.png"
const FRAME := 96
const SPEED := 46.0
const VIEW := 170.0                ## 보는 거리
const HALF := 0.55                 ## 부채꼴 반각(라디안)
const HEAR := 230.0                ## 뛰는 발소리가 들리는 거리

var path: Array = []               ## 오가는 점들
var player: Node2D
var calm := 0.0                    ## 들킨 뒤 잠깐 다시 보지 않는 시간
var _i := 0
var _wait := 0.0
var _look := Vector2.DOWN
var _turn_to := 0.0                ## 발소리 쪽을 보고 있는 남은 시간
var _sprite: Sprite2D
var _t := 0.0


func setup(points: Array, who_player: Node2D) -> void:
	path = points
	player = who_player
	position = path[0]
	_sprite = Sprite2D.new()
	_sprite.texture = load(SHEET)
	_sprite.centered = false
	_sprite.region_enabled = true
	_sprite.offset = Vector2(-FRAME / 2.0, -(FRAME - 6))
	add_child(_sprite)
	_show()


func _process(delta: float) -> void:
	_t += delta
	calm = max(0.0, calm - delta)
	_turn_to = max(0.0, _turn_to - delta)
	if player == null or player.frozen:
		_show()
		queue_redraw()
		return
	# 발소리: 가까이서 뛰면 그쪽을 본다
	if player.get("running") and position.distance_to(player.position) < HEAR:
		_look = (player.position - position).normalized()
		_turn_to = 1.6
	if _turn_to <= 0.0 and path.size() > 1:
		if _wait > 0.0:
			_wait -= delta
		else:
			var goal: Vector2 = path[(_i + 1) % path.size()]
			var d := goal - position
			if d.length() < 3.0:
				_i = (_i + 1) % path.size()
				_wait = 1.4
			else:
				_look = d.normalized()
				position += _look * min(SPEED * delta, d.length())
	if calm <= 0.0 and sees(player.position):
		calm = 4.0
		spotted.emit(self)
	_show()
	queue_redraw()


func sees(p: Vector2) -> bool:
	var d := p - position
	if d.length() > VIEW or d.length() < 1.0:
		return d.length() < 30.0
	return abs(_look.angle_to(d)) < HALF


func _show() -> void:
	var col := 0
	_sprite.flip_h = false
	if abs(_look.x) > abs(_look.y):
		col = 2
		_sprite.flip_h = _look.x < 0.0
	elif _look.y < 0.0:
		col = 3
	_sprite.region_rect = Rect2(col * FRAME, 0, FRAME, FRAME)
	_sprite.position.y = -abs(sin(_t * 7.0)) * 2.0 if _wait <= 0.0 and _turn_to <= 0.0 else 0.0


func _draw() -> void:
	# 보는 부채꼴(땅에 옅게)
	var a := _look.angle()
	var pts := PackedVector2Array([Vector2.ZERO])
	for k in 13:
		var ang := a - HALF + HALF * 2.0 * k / 12.0
		pts.append(Vector2(cos(ang), sin(ang)) * VIEW)
	var col := Color(1.0, 0.85, 0.4, 0.16) if calm <= 0.0 else Color(1.0, 0.4, 0.3, 0.2)
	if _turn_to > 0.0:
		col = Color(1.0, 0.6, 0.3, 0.24)
	draw_colored_polygon(pts, col)
