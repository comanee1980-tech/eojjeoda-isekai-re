extends Node2D
## 길 안내: 지금 이야기 목표(이 구역의 보스 자리, 아니면 가야 할 구역으로 나가는 길)까지
## 땅에 빛나는 점을 찍어 목표 쪽으로 흘려 보낸다. 벽을 피해 걷는 길(A*)을 따라간다.
const Story := preload("res://world/story.gd")
const Screen := preload("res://core/screen.gd")
const CELL := 8                 ## 길찾기 칸 크기(픽셀)
const GAP := 22.0               ## 점 사이 거리

var w: Node                     ## world
var _astar: AStarGrid2D
var _area := ""
var _goal := Vector2.INF
var _path := PackedVector2Array()
var _t := 0.0
var _redo := 0.0


func tick(delta: float) -> void:
	_t += delta
	_redo -= delta
	if not Screen.guide_on():             # 설정에서 껐다(F8)
		visible = false
		_path = PackedVector2Array()
		return
	var g: Vector2 = _find_goal()
	var on: bool = g != Vector2.INF and not w.box.active and not w._moving_area and not w._cover.visible \
		and not w.player.frozen and w.player.position.distance_to(g) > 60.0
	visible = on
	if not on:
		_path = PackedVector2Array()
		return
	if _redo <= 0.0 or g != _goal or _area != w.area_id or _path.is_empty() or w.player.position.distance_to(_path[0]) > 40.0:
		_redo = 0.35
		_goal = g
		_path = _find_path(w.player.position, g)
	queue_redraw()


## 다음 목표 자리. 없으면 INF
func _find_goal() -> Vector2:
	if not w.flags.has("step") or w.flags["step"] == "free":
		return Vector2.INF
	var tg: Dictionary = Story.targets(w)
	var areas: Array = tg.get("area", [])
	# 이 구역이 목표이고 아직 잠든 보스가 있으면: 싸움이 시작되는 자리
	if w.area_id in areas and w.boss != null and is_instance_valid(w.boss) and w.boss.state == "sleep" \
			and w._boss_info.has("trigger") and Story.at_least(w, w._boss_info.get("need", "boss")):
		return (w._boss_info["trigger"] as Rect2).get_center()
	# 목표 구역으로 나가는 길 가운데 가장 가까운 곳
	var best := Vector2.INF
	for e: Dictionary in w._areas[w.area_id]["exits"]:
		if not (e["to"] in areas) or e["to"] == w.area_id:
			continue
		if (e.has("need") and not Story.at_least(w, e["need"])) or (e.has("flag") and not w.flags.get(e["flag"], false)):
			continue
		var r: Rect2 = e["rect"]
		var c: Vector2 = r.get_center()
		var dir := Vector2(-1 if c.x < 200 else (1 if c.x > 1720 else 0), -1 if c.y < 200 else (1 if c.y > 880 else 0))
		c -= dir * 30.0       # 화면 끝보다 조금 안쪽(걸을 수 있는 곳)
		if best == Vector2.INF or w.player.position.distance_to(c) < w.player.position.distance_to(best):
			best = c
	return best


func _grid() -> AStarGrid2D:
	if _area == w.area_id and _astar != null:
		return _astar
	_astar = AStarGrid2D.new()
	_astar.region = Rect2i(0, 0, 1920 / CELL, 1080 / CELL)
	_astar.cell_size = Vector2(CELL, CELL)
	_astar.offset = Vector2(CELL / 2.0, CELL / 2.0)
	_astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_astar.update()
	for y in 1080 / CELL:
		for x in 1920 / CELL:
			if not w.player.can_stand(Vector2(x * CELL + CELL / 2.0, y * CELL + CELL / 2.0)):
				_astar.set_point_solid(Vector2i(x, y))
	_area = w.area_id
	return _astar


func _free(p: Vector2) -> Vector2i:
	var g := _grid()
	var c := Vector2i(clampi(int(p.x / CELL), 0, 1920 / CELL - 1), clampi(int(p.y / CELL), 0, 1080 / CELL - 1))
	if not g.is_point_solid(c):
		return c
	for r in range(1, 12):
		for dy in range(-r, r + 1):
			for dx in range(-r, r + 1):
				var q := c + Vector2i(dx, dy)
				if g.is_in_boundsv(q) and not g.is_point_solid(q):
					return q
	return c


func _find_path(from: Vector2, to: Vector2) -> PackedVector2Array:
	var p: PackedVector2Array = _grid().get_point_path(_free(from), _free(to))
	if p.is_empty():
		return PackedVector2Array([from, to])
	return p


func _draw() -> void:
	if _path.size() < 2:
		return
	# 길을 따라 GAP마다 목표 쪽을 가리키는 작은 화살표(검은 테두리 + 흰 속). 시간에 따라 목표 쪽으로 흘러간다
	var shift: float = fmod(_t * 40.0, GAP)
	var total := 0.0
	var next: float = 34.0 + shift          # 주인공 발밑은 비운다
	for i in range(1, _path.size()):
		var a: Vector2 = _path[i - 1]
		var b: Vector2 = _path[i]
		var seg: float = a.distance_to(b)
		while seg > 0.0 and next <= total + seg:
			var p: Vector2 = a.lerp(b, (next - total) / seg)
			# 방향은 조금 앞의 길을 본다(계단처럼 꺾인 칸 길에서 흔들리지 않게)
			var ahead: Vector2 = _path[min(i + 3, _path.size() - 1)]
			var d: Vector2 = (ahead - p).normalized() if ahead.distance_to(p) > 1.0 else (b - a).normalized()
			var fade: float = clamp((next - 34.0) / 50.0, 0.0, 1.0)
			_chevron(p, d, fade)
			next += GAP
		total += seg
	# 목표 자리: 숨 쉬는 고리
	var s: float = 0.5 + 0.5 * sin(_t * 4.0)
	var end: Vector2 = _path[_path.size() - 1]
	draw_arc(end, 16.0 + 6.0 * s, 0.0, TAU, 32, Color(0, 0, 0, 0.6), 6.0)
	draw_arc(end, 16.0 + 6.0 * s, 0.0, TAU, 32, Color(1, 1, 0.85, 0.95 - 0.35 * s), 3.0)


## 꺾쇠 화살표 하나(＞ 모양)
func _chevron(p: Vector2, d: Vector2, a: float) -> void:
	var n := Vector2(-d.y, d.x)
	var pts := PackedVector2Array([p - d * 5.0 + n * 8.0, p + d * 5.0, p - d * 5.0 - n * 8.0])
	draw_polyline(pts, Color(0.05, 0.03, 0.0, 0.75 * a), 6.0)
	draw_polyline(pts, Color(1.0, 0.98, 0.85, a), 3.0)
