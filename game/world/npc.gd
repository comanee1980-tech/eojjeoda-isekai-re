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
	var y := -(_frame - 6) + (_frame - 70) * 0.5 - 14.0 + sin(_t * 4.0) * 2.0
	if _frame <= 64:
		y = -48.0 + sin(_t * 4.0) * 2.0
	var col := Color(1, 0.85, 0.2) if mark == "!" else (Color(0.5, 1, 0.5) if mark == "?" else Color(0.75, 0.85, 1))
	draw_circle(Vector2(0, y), 7.0, Color(0.1, 0.07, 0.05))
	draw_circle(Vector2(0, y), 6.0, col)
	var f: Font = load("res://core/util.gd").font()
	draw_string(f, Vector2(-6, y + 4), mark, HORIZONTAL_ALIGNMENT_CENTER, 12, 11, Color(0.15, 0.08, 0.02))


func _show(cell: Vector2i) -> void:
	_sprite.region_rect = Rect2(cell.x * _frame, cell.y * _frame, _frame, _frame)
