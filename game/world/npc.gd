extends Node2D
## 마을 사람. 서 있다가 가끔 제 할 일을 하고, 말을 걸면 말하는 모습으로 바뀐다.
## "wander"가 있으면 그 둘레를 돌아다닌다(꼬마 동동).

var who := ""                 ## 대본에 나오는 이름
var scene_id := ""            ## 말을 걸면 트는 장면 (예: "1-3")
var block_prefix := ""        ## 그 장면 안의 토막 이름 앞부분
var talking := false
var mark := ""                ## 머리 위 표시: "!" 새 의뢰, "?" 끝낼 수 있음, "…" 말 전할 상대
var _mark_drawn := ""
var can_walk: Callable        ## 그 자리에 설 수 있는지 묻는 함수(막힌 곳으로 돌아다니지 않게)

var _sprite: Sprite2D
var _frame := 96
var _idle := Vector2i.ZERO    ## 판에서 서 있는 칸 (열, 줄)
var _talk := Vector2i.ZERO
var _acts: Array = []         ## 가끔 하는 몸짓: {cells: [칸...], fps, time}
var _wander: Dictionary = {}  ## {radius, speed, rows: {D, R, U, play}, frames}
var _home := Vector2.ZERO

var _t := 0.0
var _wait := 0.0              ## 다음 몸짓까지 남은 시간
var _act: Dictionary = {}
var _act_t := 0.0
var _target := Vector2.ZERO
var _moving := false
var _dir := "D"
var _flip := false


func setup(data: Dictionary) -> void:
	who = data["who"]
	scene_id = data["scene"]
	block_prefix = data["block"]
	position = data["pos"]
	_home = position
	_frame = data["frame"]
	_idle = data["idle"]
	_talk = data["talk"]
	_acts = data.get("acts", [])
	_wander = data.get("wander", {})
	_wait = randf_range(1.0, 4.0)
	_sprite = Sprite2D.new()
	_sprite.texture = load(data["sheet"])
	_sprite.centered = false
	_sprite.region_enabled = true
	_sprite.offset = Vector2(-_frame / 2.0, -(_frame - 6))
	add_child(_sprite)
	_show(_idle)


func _process(delta: float) -> void:
	_t += delta
	if mark != "" or _mark_drawn != "":
		_mark_drawn = mark
		queue_redraw()
	_sprite.flip_h = false
	if talking:
		_act = {}
		_moving = false
		_show(_talk if int(_t / 0.35) % 2 == 0 else _idle)
		return
	if not _wander.is_empty():
		_do_wander(delta)
		return
	if not _act.is_empty():
		_act_t += delta
		var cells: Array = _act["cells"]
		_show(cells[int(_act_t * float(_act["fps"])) % cells.size()])
		if _act_t >= float(_act["time"]):
			_act = {}
			_wait = randf_range(2.0, 5.0)
		return
	_show(_idle)
	_wait -= delta
	if _wait <= 0.0 and not _acts.is_empty():
		_act = _acts[randi() % _acts.size()]
		_act_t = 0.0


func _do_wander(delta: float) -> void:
	var rows: Dictionary = _wander["rows"]
	var n: int = int(_wander["frames"])
	if _moving:
		var to := _target - position
		if to.length() < 3.0:
			_moving = false
			_wait = randf_range(0.6, 2.2)
			_act_t = 0.0
			# 멈추면 가끔 나무 검을 휘두른다
			_act = {"play": true} if randf() < 0.5 else {}
		else:
			var nxt: Vector2 = position + to.normalized() * float(_wander["speed"]) * delta
			if can_walk.is_valid() and not can_walk.call(nxt):
				_moving = false          # 막히면 그만 가고 다른 곳을 고른다
				_wait = 0.3
				return
			position = nxt
			if abs(to.x) > abs(to.y):
				_dir = "R"; _flip = to.x < 0
			else:
				_dir = "D" if to.y > 0 else "U"; _flip = false
			_sprite.flip_h = _flip
			_show(Vector2i(int(_t * 9.0) % n, int(rows[_dir])))
		return
	_wait -= delta
	if not _act.is_empty():
		_act_t += delta
		_show(Vector2i(int(_act_t * 9.0) % n, int(rows["play"])))
	else:
		_show(_idle)
	if _wait <= 0.0:
		_act = {}
		var r: float = float(_wander["radius"])
		_target = _home + Vector2(randf_range(-r, r), randf_range(-r * 0.6, r * 0.6))
		_moving = true


func _draw() -> void:
	if mark == "":
		return
	# 머리 바로 위에 말풍선(꼬리가 머리를 가리킨다). "!" 노랑, "?" 초록, "…" 하늘
	var y := roundf(_head_y() - 9.0 + sin(_t * 3.0) * 1.5)
	var fill := Color(1.0, 0.84, 0.25) if mark == "!" else (Color(0.55, 0.92, 0.45) if mark == "?" else Color(0.72, 0.86, 1.0))
	var ink := Color(0.16, 0.1, 0.05)
	var w := 13.0 if mark != "…" else 17.0
	var r := Rect2(-w / 2.0, y - 8.0, w, 13.0)
	var tail := PackedVector2Array([Vector2(-3, y + 5), Vector2(3, y + 5), Vector2(0, y + 9)])
	# 테두리(1칸 크게) → 속
	draw_rect(r.grow(1.0), ink)
	draw_colored_polygon(PackedVector2Array([Vector2(-4, y + 5), Vector2(4, y + 5), Vector2(0, y + 10)]), ink)
	draw_rect(r, fill)
	draw_colored_polygon(tail, fill)
	draw_rect(Rect2(r.position + Vector2(1, 1), Vector2(w - 2.0, 2.0)), fill.lightened(0.45))      # 윗부분 빛
	draw_rect(Rect2(r.position + Vector2(0, 11), Vector2(w, 2.0)), fill.darkened(0.2))             # 아랫부분 그늘
	if mark == "!":
		draw_rect(Rect2(-1, y - 6, 2, 6), ink)
		draw_rect(Rect2(-1, y + 1, 2, 2), ink)
	elif mark == "?":
		draw_rect(Rect2(-2, y - 6, 4, 1), ink)
		draw_rect(Rect2(-3, y - 5, 1, 2), ink)
		draw_rect(Rect2(2, y - 5, 1, 3), ink)
		draw_rect(Rect2(0, y - 2, 2, 1), ink)
		draw_rect(Rect2(-1, y - 1, 1, 1), ink)
		draw_rect(Rect2(-1, y + 1, 2, 2), ink)
	else:
		for k in 3:
			draw_rect(Rect2(-5 + k * 4, y - 1, 2, 2), ink)


## 서 있는 그림에서 머리 꼭대기 높이(발 = 0). 한 번 재어 둔다
var _head := INF
func _head_y() -> float:
	if _head == INF:
		_head = -48.0
		var img: Image = _sprite.texture.get_image() if _sprite and _sprite.texture else null
		if img:
			if img.is_compressed():
				img.decompress()
			var used := img.get_region(Rect2i(_idle.x * _frame, _idle.y * _frame, _frame, _frame)).get_used_rect()
			if used.size.y > 0:
				_head = _sprite.offset.y + used.position.y
	return _head


func _show(cell: Vector2i) -> void:
	_sprite.region_rect = Rect2(cell.x * _frame, cell.y * _frame, _frame, _frame)
