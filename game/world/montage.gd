extends "res://world/autoplay.gd"
## "-- --clip=이름": 매드무비용 짧은 장면 하나를 연기하고 끝난다(녹화: --write-movie 파일.avi --fixed-fps 30).
## 화면 틀(HUD)은 숨기고, 몬스터·기술·보스만 보이게 한다. 저장하지 않는다.

const Shop := preload("res://world/shop.gd")


func _run() -> void:
	var clip := ""
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--clip="):
			clip = a.substr(7)
	w.hud.visible = false
	for n: String in ["_prompt", "_info", "_goal", "_kill_text"]:
		var l: Variant = w.get(n)
		if l != null and l is CanvasItem:
			l.visible = false
	w.items["pot"] = 30
	match clip:
		"intro": await _intro()
		"town": await _town()
		"slime": await _slime()
		"kingslime": await _kingslime()
		"festival": await _festival()
		"shroomking": await _shroomking()
		"valley": await _valley()
		"oasis": await _oasis()
		"catboss": await _catboss()
		"turtle": await _turtle()
		"papers": await _papers()
	print("장면 끝: ", clip)
	get_tree().quit()


## 장면 준비: 그 장까지 온 상태(동료, 레벨, 기술 다 익힘, 필살기 게이지 가득)로 그 구역 그 자리에 선다.
func setup(step: String, area: String, at: Vector2, members: Array, lv: int, gear: Array, done: Array = []) -> void:
	var f := {"step": step, "bridge": true, "mushroom_gone": true, "auto_skill": true}
	for d: String in done:
		f[d] = true
	var all := ["chulsu", "bonggu", "minari", "lulu", "nana"]
	var joined: Array = members.duplicate()
	for id: String in all:
		if id in members:
			f[id] = true
			f["join_lv_" + id] = -10
	f["bench"] = []
	w.flags = f
	w.player.learned = {"spin": true, "thrust": true, "slam": true}
	w.player.set_level(lv)
	w.player.hp = w.player.max_hp
	w.flags["gear"] = {"weapon": gear[0], "armor": gear[1]}
	w.flags["owned"] = ["sword", "suit", gear[0], gear[1]]
	Shop.apply(w)
	w.load_area(area, at)
	w.refresh_cast(false)
	for c: Node2D in w.party:
		c.snap_to_leader()
		c.ult = 100.0
	w._cam.reset_smoothing()
	await wait(0.4)


func _ult(id: String) -> void:
	for i in w.party.size():
		if w.party[i].id == id:
			w.party[i].ult = 100.0
			w.give_skill(i)


func _order(id: String) -> void:
	for i in w.party.size():
		if w.party[i].id == id:
			w.give_order(i)


func _spawn_ring(kind: String, n: int, r: float) -> void:
	for k in n:
		var a := TAU * k / n
		w.spawn_monster(kind, w.player.position + Vector2(cos(a), sin(a) * 0.7) * r)


## 그 자리에서 t초 동안 싸운다(가장 가까운 적부터)
func brawl(t: float) -> void:
	var tm := get_tree().create_timer(t)       # 게임 시간으로(녹화는 실제보다 느리게 돈다)
	while tm.time_left > 0.0:
		var foes := _alive()
		if foes.is_empty():
			await wait(0.2)
			continue
		foes.sort_custom(func(a: Node2D, b: Node2D) -> bool:
			return a.global_position.distance_to(w.player.position) < b.global_position.distance_to(w.player.position))
		await _engage(foes[0], 1.5)
	stop()


# ------------------------------------------------------------------ 장면들
func _intro() -> void:
	# 사무실 도장 → 불 끄기 → 막차(첫 장면 그대로, 대사는 빨리)
	var tm := get_tree().create_timer(26.0)
	while tm.time_left > 0.0 and w.box.active:
		await wait(1.1)
		press("interact")
		await wait(0.05)
		press("interact")


func _town() -> void:
	await setup("free", "town", Vector2(380, 640), ["chulsu", "bonggu"], 5, ["sword", "suit"])
	w.player.armed = false
	await walk_to(Vector2(1000, 650), 14.0, true, 6.0)
	await walk_to(Vector2(1250, 560), 14.0, true, 3.0)


func _slime() -> void:
	await setup("free", "east", Vector2(820, 420), ["chulsu", "bonggu"], 6, ["sword2", "vest"])
	_spawn_ring("slime", 7, 70.0)
	await wait(0.3)
	await brawl(4.0)
	press("skill_1")
	await wait(0.6)
	_spawn_ring("slime", 5, 60.0)
	await brawl(4.0)
	press("skill_1")
	await wait(1.0)


func _kingslime() -> void:
	await setup("boss", "north", Vector2(960, 420), ["chulsu", "bonggu"], 6, ["sword2", "vest"])
	var b: Node2D = w.boss
	b.wake()
	await wait(0.6)
	for k in 3:
		_order("chulsu")
		await brawl(1.4)
	await brawl(2.0)
	_ult("bonggu")
	await wait(1.4)
	_ult("chulsu")
	await brawl(2.5)
	b.take_hit(9999, w.player.position, 0.0, "sword")
	await wait(2.0)


func _festival() -> void:
	await setup("c2_fest", "morel", Vector2(1150, 640), ["chulsu", "bonggu", "minari", "lulu"], 8, ["sword3", "vest"])
	w.player.armed = false
	w.set_night(true)
	var king := Sprite2D.new()
	king.texture = load("res://art/monster/shroomking_03.png")
	king.region_enabled = true
	king.centered = false
	king.offset = Vector2(-112, -210)
	king.position = w._areas["morel"]["spots"]["king_seat"]
	king.self_modulate = Color(1.55, 1.45, 1.2)
	w._actors.add_child(king)
	for k in 12:
		king.region_rect = Rect2((k % 3) * 224, 2 * 224, 224, 224)
		await wait(0.3)
	await walk_to(Vector2(1000, 620), 14.0, false, 2.0)


func _shroomking() -> void:
	await setup("c2_boss", "shroomnest", Vector2(960, 420), ["chulsu", "minari", "lulu"], 8, ["sword3", "vest"])
	w.boss.wake()
	await brawl(3.0)
	_order("lulu")
	await brawl(2.5)
	_order("minari")
	await brawl(2.0)
	_ult("lulu")
	await wait(1.2)
	_ult("chulsu")
	await brawl(2.5)
	_ult("minari")
	await brawl(1.5)
	w.boss.take_hit(9999, w.player.position, 0.0, "sword")
	await wait(2.2)


func _valley() -> void:
	await setup("c2_boss", "valley", Vector2(500, 600), ["chulsu", "minari", "lulu"], 8, ["sword3", "vest"])
	_spawn_ring("poison", 4, 80.0)
	_spawn_ring("roar", 2, 110.0)
	await brawl(5.0)
	press("skill_1")
	await brawl(3.0)


func _oasis() -> void:
	await setup("c3_case", "oasis", Vector2(300, 560), ["chulsu", "minari", "nana"], 10, ["sword3", "desert"])
	w.player.armed = false
	await walk_to(Vector2(760, 645), 14.0, true, 3.5)
	await walk_to(Vector2(1150, 600), 14.0, true, 3.0)


func _catboss() -> void:
	await setup("c3_ruin", "ruin", Vector2(1300, 560), ["chulsu", "lulu", "nana"], 11, ["sword3", "desert"])
	var b: Node2D = w.boss
	b.wake()
	await brawl(2.5)
	b._hits = 9
	b._next = 0.0
	await wait(1.5)
	_order("nana")
	await wait(0.8)
	press("skill_2")
	await brawl(2.0)
	_ult("nana")
	await wait(1.0)
	_ult("lulu")
	await brawl(2.0)
	b.take_hit(9999, w.player.position, 0.0, "sword")
	await wait(2.0)


func _turtle() -> void:
	await setup("c3_boss", "turtlenest", Vector2(960, 480), ["chulsu", "minari", "nana"], 13, ["sword3", "desert"])
	var b: Node2D = w.boss
	b.wake()
	b._next = 0.3
	await brawl(3.0)
	for k in 3:
		_order("chulsu")
		await brawl(1.2)
	press("skill_3")
	await wait(1.0)
	_ult("chulsu")
	await brawl(2.0)
	_ult("nana")
	await brawl(2.0)
	b.take_hit(9999, w.player.position, 0.0, "sword")
	await wait(2.5)


func _papers() -> void:
	await setup("c3_end", "oasis", Vector2(760, 645), ["chulsu", "minari", "nana"], 13, ["sword3", "desert"])
	w.set_night(true)
	var p := Control.new()
	p.set_script(load("res://ui/three_papers.gd"))
	w._fade.get_parent().add_child(p)
	for m in [0, 1, 2, 3, 4, 5]:
		p.mode = m
		await wait(1.1 if m < 4 else 1.8)
