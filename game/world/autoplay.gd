extends Node
const Util := preload("res://core/util.gd")
const Story := preload("res://world/story.gd")
const Quests := preload("res://world/quests.gd")
## "-- --play": 녹화용 자동 플레이. 사람처럼 길을 찾아 걷고, 실제로 싸우고, 대사는 읽을 만한 속도로 넘긴다.
## 저장은 하지 않는다(world._test). 녹화: --write-movie 파일.avi --fixed-fps 30 -- --play
## 마을 의뢰 넷은 길어서 받는 모습만 보이고 자막으로 건너뛴다.

var w: Node                    ## world
var _astar: AStarGrid2D
var _astar_area := ""
var _held: Array = []          ## 지금 누르고 있는 이동 키
var _caption: Label


func start(world: Node) -> void:
	w = world
	w.player.use_mouse = false
	_caption = Util.label(16, Color(1, 0.95, 0.8))
	_caption.add_theme_color_override("font_outline_color", Color.BLACK)
	_caption.add_theme_constant_override("outline_size", 6)
	_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_caption.size = Vector2(640, 24)
	_caption.position = Vector2(0, 150)
	_caption.z_index = 30
	_caption.modulate.a = 0.0
	w._fade.get_parent().add_child(_caption)
	_run()


# ------------------------------------------------------------------ 기본 동작
func wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout


func press(action: String) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = true
	Input.parse_input_event(ev)
	await get_tree().process_frame
	var ev2 := InputEventAction.new()
	ev2.action = action
	ev2.pressed = false
	Input.parse_input_event(ev2)


func hold_dir(v: Vector2) -> void:
	var want: Array = []
	if v.x > 0.38: want.append("move_right")
	if v.x < -0.38: want.append("move_left")
	if v.y > 0.38: want.append("move_down")
	if v.y < -0.38: want.append("move_up")
	for a: String in _held:
		if not a in want:
			Input.action_release(a)
	for a: String in want:
		if not a in _held:
			Input.action_press(a)
	_held = want


## 8방향 가운데 원하는 쪽에 가장 가깝고 실제로 갈 수 있는 방향
func _best_dir(me: Vector2, want: Vector2) -> Vector2:
	var best := want
	var best_dot := -2.0
	for k in 8:
		var d := Vector2.from_angle(k * PI / 4.0)
		var dot := d.dot(want)
		if dot > best_dot and w.player.can_stand(me + d * 3.0):
			best_dot = dot
			best = d
	return best


func stop() -> void:
	hold_dir(Vector2.ZERO)


## 자막을 잠깐 띄운다.
func caption(text: String, sec: float = 2.5) -> void:
	_caption.text = text
	var tw := create_tween()
	tw.tween_property(_caption, "modulate:a", 1.0, 0.4)
	tw.tween_interval(sec)
	tw.tween_property(_caption, "modulate:a", 0.0, 0.5)
	await tw.finished


## 대화창이 떠 있으면 한 장씩 읽고 넘긴다. 이어지는 대화·화면 넘김까지 기다린다.
func read() -> void:
	await wait(0.3)
	var idle := 0
	while idle < 12:
		if w.box.active:
			idle = 0
			var p: Dictionary = w.box._pages[w.box._i]
			var t: String = p["text"]
			# 글이 다 나올 때까지 기다린 뒤 읽는 시간
			while w.box.active and w.box._shown < t.length():
				await wait(0.05)
			await wait(clamp(t.length() / 16.0, 1.1, 3.6) if p["kind"] != "stage" else 1.8)
			if w.box.active:
				await press("interact")
		elif w._fade.color.a > 0.01 or w._moving_area or w._cover.visible:
			idle = 0
		else:
			idle += 1
		await wait(0.08)


# ------------------------------------------------------------------ 길 찾기
func _grid() -> AStarGrid2D:
	if _astar_area == w.area_id and _astar != null:
		return _astar
	var img: Image = w.player.walk_map
	_astar = AStarGrid2D.new()
	_astar.region = Rect2i(0, 0, img.get_width(), img.get_height())
	_astar.cell_size = Vector2(4, 4)
	_astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_astar.update()
	for y in img.get_height():
		for x in img.get_width():
			if not w.player.can_stand(Vector2(x * 4 + 2, y * 4 + 2)):     # 주인공 발 넓이로 본다
				_astar.set_point_solid(Vector2i(x, y))
	# 벽에 바짝 붙지 않게: 막힌 칸 둘레 한 칸도 무겁게
	for y in img.get_height():
		for x in img.get_width():
			if not _astar.is_point_solid(Vector2i(x, y)):
				for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					var q := Vector2i(x, y) + d
					if _astar.is_in_boundsv(q) and _astar.is_point_solid(q):
						_astar.set_point_weight_scale(Vector2i(x, y), 4.0)
						break
	_astar_area = w.area_id
	return _astar


func _cell(p: Vector2) -> Vector2i:
	return Vector2i(clamp(int(p.x / 4.0), 0, 479), clamp(int(p.y / 4.0), 0, 269))


func _free_cell(c: Vector2i) -> Vector2i:
	var g := _grid()
	if not g.is_point_solid(c):
		return c
	for r in range(1, 20):
		for dy in range(-r, r + 1):
			for dx in range(-r, r + 1):
				var q := c + Vector2i(dx, dy)
				if g.is_in_boundsv(q) and not g.is_point_solid(q):
					return q
	return c


## 그 자리까지 걸어간다. 구역이 바뀌면(문을 지나면) 멈춘다. 닿으면 참.
func walk_to(target: Vector2, tol: float = 10.0, run: bool = false, max_t: float = 40.0) -> bool:
	var area0: String = w.area_id
	var path: PackedVector2Array = _grid().get_point_path(_free_cell(_cell(w.player.position)), _free_cell(_cell(target)))
	if path.is_empty():
		print("  !! 길 없음 %s -> %s (구역 %s)" % [w.player.position.round(), target.round(), w.area_id])
	var i := 0
	var t := 0.0
	var stuck := 0.0
	var last: Vector2 = w.player.position
	if run:
		Input.action_press("run")
	while t < max_t:
		if w.area_id != area0 or w._moving_area:
			break
		if w.box.active:
			stop()
			await read()
			if w.area_id != area0:
				break
		var me: Vector2 = w.player.position
		if me.distance_to(target) <= tol:
			break
		while i < path.size() - 1 and me.distance_to(path[i] + Vector2(2, 2)) < 7.0:
			i += 1
		# 앞쪽 점이 곧장 보이면 건너뛴다(덜 꺾이게)
		var goal: Vector2 = (path[min(i + 3, path.size() - 1)] + Vector2(2, 2)) if path.size() > 0 else target
		if i >= path.size() - 1:
			goal = target
		hold_dir(_best_dir(me, (goal - me).normalized()))
		await get_tree().process_frame
		var dt := get_process_delta_time()
		t += dt
		if w.player.position.distance_to(last) < 0.5:
			stuck += dt
			if stuck > 0.6:
				# 걸리면 다시 길을 찾는다
				path = _grid().get_point_path(_free_cell(_cell(w.player.position)), _free_cell(_cell(target)))
				i = 0
				stuck = 0.0
		else:
			stuck = 0.0
		last = w.player.position
	stop()
	Input.action_release("run")
	return w.player.position.distance_to(target) <= tol


## 대화·화면 넘김·연출이 다 끝나 주인공이 움직일 수 있을 때까지 기다린다.
func settle() -> void:
	var calm := 0.0
	while calm < 1.5:
		if w.box.active:
			await read()
			calm = 0.0
		elif w.player.frozen or w._moving_area or w._cover.visible or w._fade.color.a > 0.01:
			calm = 0.0
		else:
			calm += 0.1
		await wait(0.1)


## 그 구역의 문을 지나 옆 구역으로 간다. 못 넘으면 두 번 더 해 본다.
func go_area(to: String) -> void:
	for tries in 3:
		await settle()
		if w.area_id == to:
			return
		await _go_area_once(to)
	if w.area_id != to:
		print("  !! %s(으)로 못 감 (지금 %s, 자리 %s)" % [to, w.area_id, w.player.position.round()])


func _go_area_once(to: String) -> void:
	for e: Dictionary in w._areas[w.area_id]["exits"]:
		if e["to"] == to:
			var r: Rect2 = e["rect"]
			await walk_to(r.get_center(), 6.0, true)
			var n := 0
			while w.area_id != to and n < 60:
				hold_dir((r.get_center() - w.player.position).normalized())
				await wait(0.05)
				n += 1
			stop()
			while w._moving_area:
				await wait(0.05)
			await wait(0.4)
			return


func npc(who: String) -> Node2D:
	for n: Node2D in w.npcs:
		if n.who == who:
			return n
	return null


## 그 사람에게 걸어가 말을 걸고 대화를 끝까지 읽는다.
func talk(who: String) -> void:
	print("[%.0f초] %s에게 말 걸기 (구역 %s, 단계 %s)" % [Time.get_ticks_msec() / 1000.0, who, w.area_id, Story.step(w)])
	await settle()
	var n := npc(who)
	if n == null:
		print("  !! %s 없음" % who)
		return
	await walk_to(n.position + Vector2(-26, 14), 14.0)
	var face: Vector2 = n.position - w.player.position
	w.player.facing = w.player._dir_index(face) if w.player.has_method("_dir_index") else w.player.facing
	await wait(0.25)
	if w._near == n:
		await press("interact")
	else:
		w.talk_to(n)
	await read()
	await wait(0.3)


# ------------------------------------------------------------------ 싸움
func _alive(kind: String = "") -> Array:
	var out: Array = []
	for m: Variant in w.monsters:
		if is_instance_valid(m) and m.state not in ["dying", "sleep", "gone"] and (kind == "" or m.kind == kind):
			out.append(m)
	return out


## 그 몬스터를 n마리 잡는다(잡은 수로 센다).
var _skip_foes: Array = []


func fight(kind: String, n: int, max_t: float = 200.0) -> void:
	await settle()
	print("[%.0f초] %s %d마리 잡기" % [Time.get_ticks_msec() / 1000.0, kind, n])
	var k0: int = int(w.kills.get(kind, 0))
	var area0: String = w.area_id
	var t := 0.0
	while int(w.kills.get(kind, 0)) - k0 < n and t < max_t:
		if w.area_id != area0:
			# 쓰러져 마을로 돌아왔으면 다시 간다
			print("  쓰러짐 → %s(으)로 돌아감" % area0)
			await go_area(area0)
		var foes := _alive(kind).filter(func(m: Node2D) -> bool: return not m in _skip_foes)
		if foes.is_empty():
			await wait(0.5)
			t += 0.5
			continue
		foes.sort_custom(func(a: Node2D, b: Node2D) -> bool:
			return a.global_position.distance_to(w.player.position) < b.global_position.distance_to(w.player.position))
		var m: Node2D = foes[0]
		t += await _engage(m, 12.0)
	stop()
	print("  잡음 %d / %d" % [int(w.kills.get(kind, 0)) - k0, n])
	# 갈 수 없는 곳에 남은 몬스터 때문에 모자라면 채워서 이야기를 잇는다
	var left: int = n - (int(w.kills.get(kind, 0)) - k0)
	if left > 0:
		w.kills[kind] = int(w.kills.get(kind, 0)) + left


## 한 마리에게 다가가 벤다. 걸린 시간을 돌려준다.
func _engage(m: Node2D, limit: float) -> float:
	var t := 0.0
	while is_instance_valid(m) and m.state != "dying" and t < limit:
		if w.box.active:
			stop()
			await read()
		if w.player.hp < w.player.max_hp * 0.5 and int(w.items.get("pot", 0)) > 0:
			w.drink_potion()
		var d: Vector2 = m.global_position - w.player.position
		var reach: float = 34.0 + (m.radius if "radius" in m else 0.0)
		if d.length() > reach:
			# 멀면 길을 따라, 가까우면 곧장
			if d.length() > 120.0:
				var p: PackedVector2Array = _grid().get_point_path(_free_cell(_cell(w.player.position)), _free_cell(_cell(m.global_position)))
				if p.is_empty():
					_skip_foes.append(m)
					return t + 0.1
				await walk_to(m.global_position, reach, false, 1.0)
				t += 1.0
				continue
			hold_dir(d.normalized())
			await get_tree().process_frame
			t += get_process_delta_time()
			continue
		# 닿으면 그쪽을 보고 벤다. 둘레에 셋이 넘으면 회전 베기
		hold_dir(d.normalized())
		await get_tree().process_frame
		if _alive().filter(func(x: Node2D) -> bool: return x.global_position.distance_to(w.player.position) < 60.0).size() >= 2 \
				and w.player.learned.get("spin", false) and w.player.cool[0] <= 0.0 and w.player.mp >= 15.0:
			await press("skill_1")
		else:
			await press("attack")
		stop()
		await wait(0.2)
		t += 0.25
		# 몬스터가 덤빌 낌새면 옆으로 굴러 피한다
		if is_instance_valid(m) and m.state == "warn" and w.player.sp > 30.0 and randf() < 0.5:
			hold_dir(d.normalized().orthogonal())
			await press("roll")
			await wait(0.35)
			stop()
	return t


# ------------------------------------------------------------------ 1장
func _run() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--goarea="):
			# 길 찾기 시험: 마을 가운데에서 그 문으로
			w.box.visible = false
			w.box.active = false
			w._cover.visible = false
			w.player.frozen = false
			w.flags["step"] = "free"
			w.load_area("town", Vector2(860, 640))
			await wait(0.5)
			var to := a.substr(9)
			var t0 := Time.get_ticks_msec()
			await go_area(to)
			print("문 시험 %s: 지금 구역 %s, 자리 %s, %.1f초" % [to, w.area_id, w.player.position.round(), (Time.get_ticks_msec() - t0) / 1000.0])
			get_tree().quit()
			return
	await wait(0.6)
	w.items["pot"] = 12            # 녹화가 끊기지 않게 물약을 넉넉히
	# 1-1, 1-2: 사무실·막차·들판
	await read()
	await wait(1.0)
	# 엘름하임으로
	await go_area("town")
	await talk("촌장")
	for who: String in ["여관 주인", "상인", "농부 할머니"]:
		await talk(who)
	await talk("촌장")
	# 동쪽 들판: 철수
	await go_area("east")
	await talk("철수")
	await talk("철수")
	await fight("slime", 5)
	await talk("철수")
	await wait(0.6)
	# 북쪽 들판: 봉구 (마을을 지나서)
	await go_area("town")
	await go_area("north")
	await talk("봉구")
	await talk("봉구")
	await fight("rat", 8)
	await talk("봉구")
	# 마을 의뢰: 받는 모습만 보이고 건너뛴다
	await go_area("town")
	for who: String in ["여관 주인", "상인", "꼬마 동동", "농부 할머니"]:
		await talk(who)
	await caption("— 마을 의뢰를 하나씩 끝내는 중 —", 2.0)
	for id: String in ["z0_jelly", "z0_rats", "z0_carrot", "z0_glasses", "z0_ball", "z0_kite", "z0_honey"]:
		var d: Dictionary = Quests.find(id)
		Quests.give(w, d["reward"])
		if not w.flags.has("q"):
			w.flags["q"] = {}
		w.flags["q"][id] = {"s": "done", "base": 0, "got": []}
	await wait(0.5)
	await caption("마을 의뢰 넷을 마쳤다", 1.8)
	# 다리 이야기
	await talk("촌장")
	await talk("뚝딱")
	await talk("촌장")
	await talk("뚝딱")
	# 왕슬라임
	await go_area("north")
	await walk_to(Vector2(960, 420), 14.0, true)
	await walk_to(Vector2(960, 330), 14.0)
	await read()
	var t := 0.0
	while w.boss != null and is_instance_valid(w.boss) and w.boss.state not in ["dying", "gone"] and t < 160.0:
		t += await _engage(w.boss, 4.0)
	await read()
	await wait(1.5)
	await read()
	# 다리를 고친다
	await go_area("town")
	await talk("뚝딱")
	await read()
	await wait(1.0)
	# 다리를 건넌다
	for k in 3:
		Input.action_press("move_right")
		await wait(1.2)
		Input.action_release("move_right")
		await read()
	Input.action_press("move_right")
	await wait(5.0)
	Input.action_release("move_right")
	await read()
	await wait(2.0)
	print("녹화 끝: 단계 %s, 레벨 %d" % [Story.step(w), w.player.level])
	get_tree().quit()
