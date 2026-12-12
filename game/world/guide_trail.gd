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
var _flash := 0.0               ## "누를 때만"일 때 남은 보이는 시간
var _tg: Dictionary = {}        ## 누른 마을 의뢰의 목표(비면 이야기 목표)
const FLASH := 7.0


## 할 일·마을 의뢰를 눌렀다: 잠깐 그쪽 길을 보인다. 갈 곳이 있으면 true
func flash(tg: Dictionary = {}) -> bool:
	_tg = tg
	_flash = FLASH
	_redo = 0.0
	return _find_goal() != Vector2.INF


func tick(delta: float) -> void:
	_t += delta
	_redo -= delta
	_flash -= delta
	var mode := Screen.guide_mode()
	if _flash <= 0.0 and not _tg.is_empty():
		_tg = {}                             # 잠깐 보인 의뢰 길은 시간이 다 되면 주요 목표로 돌아간다(늘 켬에서도)
		_redo = 0.0
	if mode == "off" or (mode == "click" and _flash <= 0.0):     # 껐거나, 누른 뒤 시간이 다 됐다
		visible = false
		_path = PackedVector2Array()
		return
	modulate.a = clampf(_flash, 0.0, 1.0) if mode == "click" else 1.0        # 마지막 1초에 흐려진다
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
	var tg: Dictionary = _tg
	if tg.is_empty():
		if not w.flags.has("step") or w.flags["step"] == "free":
			return Vector2.INF
		tg = Story.targets(w)
	var areas: Array = tg.get("area", [])
	# 이 구역 안의 자리(주울 물건)나 사람
	if tg.has("pos") and tg.get("spot_area", "") == w.area_id:
		return tg["pos"]
	for n: Node2D in w.npcs:
		if n.who in tg.get("who", []):
			return (n.get_meta("talk_at") as Vector2) if n.has_meta("talk_at") else n.position + Vector2(0, 24)
	if not _tg.is_empty() and w.area_id in areas and not tg.has("pos") and tg.get("who", []).is_empty():
		return Vector2.INF          # 이미 사냥터에 와 있다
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
	if best == Vector2.INF and not (w.area_id in areas):      # 목표 구역이 두 칸 넘게 떨어져 있다
		best = _hop(areas)
	return best


## 목표 구역이 바로 옆이 아니면: 구역 사이 길(나가는 곳)을 넓게 더듬어 첫 번째로 나갈 곳
func _hop(areas: Array) -> Vector2:
	var seen := {w.area_id: true}
	var queue: Array = []          # [구역, 처음 나간 곳의 가운데]
	for e: Dictionary in w._areas[w.area_id]["exits"]:
		if _open(e) and not seen.has(e["to"]):
			seen[e["to"]] = true
			queue.append([e["to"], _inside(e["rect"])])
	while not queue.is_empty():
		var cur: Array = queue.pop_front()
		if cur[0] in areas:
			return cur[1]
		if not w._areas.has(cur[0]):
			continue
		for e: Dictionary in w._areas[cur[0]]["exits"]:
			if _open(e) and not seen.has(e["to"]):
				seen[e["to"]] = true
				queue.append([e["to"], cur[1]])
	return Vector2.INF


func _open(e: Dictionary) -> bool:
	return not ((e.has("need") and not Story.at_least(w, e["need"])) or (e.has("flag") and not w.flags.get(e["flag"], false)))


func _inside(r: Rect2) -> Vector2:
	var c: Vector2 = r.get_center()
	var dir := Vector2(-1 if c.x < 200 else (1 if c.x > 1720 else 0), -1 if c.y < 200 else (1 if c.y > 880 else 0))
	return c - dir * 30.0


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
	for r in range(1, 40):                   # 둘레를 한 겹씩 넓혀 가며 가장 가까운 설 수 있는 칸
		for dy in range(-r, r + 1):
			for dx in range(-r, r + 1):
				if absi(dx) != r and absi(dy) != r:
					continue
				var q := c + Vector2i(dx, dy)
				if g.is_in_boundsv(q) and not g.is_point_solid(q):
					return q
	return c


## 벽을 피해 가는 길. 막힌 곳 안을 눌러 닿을 수 없으면 갈 수 있는 데까지(가장 가까운 곳)만 간다
func _find_path(from: Vector2, to: Vector2) -> PackedVector2Array:
	var p: PackedVector2Array = _grid().get_point_path(_free(from), _free(to), true)
	if p.is_empty():
		return PackedVector2Array([from])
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
