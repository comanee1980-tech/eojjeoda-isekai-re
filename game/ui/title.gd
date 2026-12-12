extends Control
## 첫 화면: 이어하기 / 새로 시작 / 설정 / 끝내기, 저장 칸 셋.
## 명령줄에 무엇이든 붙어 있으면(시험·찍기 --story, --shot= …) 첫 화면 없이 바로 게임으로 간다.
## 단, "-- --title"은 첫 화면만 찍는다(_shots/title-*.png).

const Util := preload("res://core/util.gd")
const Screen := preload("res://core/screen.gd")
const Sound := preload("res://core/sound.gd")
const Areas := preload("res://world/areas.gd")
const WORLD := "res://world/world.tscn"
const BG := ["res://art/bg/title.png", "res://art/bg/rainbow12.png"]

const C_ON := Color(1.0, 0.86, 0.42)
const C_OFF := Color(0.95, 0.93, 0.88)
const C_DIM := Color(0.55, 0.55, 0.58)

var _bg: Sprite2D               ## 움직이는 것은 Node2D로(Control은 픽셀에 맞춰 반올림돼 톡톡 끊긴다)
var _papers: Array = []
var _fade: ColorRect
var _panel: PanelContainer
var _list: VBoxContainer
var _title_box: Control
var _hint: Label
var _rows: Array = []          ## {label, act: Callable, on: bool}
var _sel := 0
var _mode := "main"            ## main / slots_load / slots_new / confirm / settings
var _busy := false
var _areas := {}


func _ready() -> void:
	Util.register_input()                   # 시험으로 바로 게임에 들어갈 때도 키가 먼저 있어야 한다
	var args := OS.get_cmdline_user_args()
	var game_args := Array(args).filter(func(a: String) -> bool: return not (a in ["--title", "--as-demo"] or a.begins_with("--title-pick=")))
	# 「처음부터실행」(--new 하나만): 바로 1번 칸을 덮지 않고 「새로 시작」 칸 고르기를 연다(첫 진입 한 번만)
	var new_only := game_args == ["--new"]
	if new_only:
		game_args = []
	if not game_args.is_empty():
		get_tree().change_scene_to_file.call_deferred(WORLD)
		return
	Util.register_input()
	Util.migrate_save()
	if not "--title" in args:
		Screen.apply_saved()
	_areas = Areas.all()
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR    # 첫 화면은 큰 그림이라 부드럽게(도트 방식이면 천천히 움직일 때 톡톡 끊긴다)
	size = Vector2(640, 360)
	_build()
	if new_only and not Util.new_asked:
		Util.new_asked = true
		_show_slots.call_deferred(true)
	Sound.music("01_theme")
	_show_main()
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", 0.0, 1.2)
	if "--title" in args:
		_shots.call_deferred()
	for a: String in args:            # 시험: "--title-pick=1"(1번 칸 이어하기) / "--title-pick=new3"(3번 칸 새로)
		if a.begins_with("--title-pick="):
			_test_pick.call_deferred(a.trim_prefix("--title-pick="))


# ---------------------------------------------------------------- 그리기
func _build() -> void:
	_bg = Sprite2D.new()
	for p: String in BG:
		if ResourceLoader.exists(p):
			_bg.texture = load(p)
			break
	_bg.centered = false
	if _bg.texture:                          # 조금 크게(672×378) 깔고 천천히 흔든다(멈춘 그림처럼 안 보이게)
		_bg.scale = Vector2(672, 378) / _bg.texture.get_size()
	_bg.position = Vector2(-16, -9)
	add_child(_bg)
	var drift := create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	drift.tween_property(_bg, "position", Vector2(-4, -15), 14.0)
	drift.tween_property(_bg, "position", Vector2(-28, -3), 16.0)
	drift.tween_property(_bg, "position", Vector2(-16, -9), 12.0)

	for i in 14:                             # 바람에 날리는 서류
		var p := Polygon2D.new()
		var half := Vector2(2.5, 3.5) if i % 3 else Vector2(2, 2.5)
		p.polygon = PackedVector2Array([-half, Vector2(half.x, -half.y), half, Vector2(-half.x, half.y)])
		p.color = Color(1, 1, 0.97, 0.85)
		p.position = Vector2(randf_range(-40, 640), randf_range(0, 360))
		p.set_meta("v", Vector2(randf_range(14, 30), randf_range(-6, 4)))
		p.set_meta("ph", randf() * TAU)
		add_child(p)
		_papers.append(p)

	var g := Gradient.new()                  # 메뉴 쪽 아래를 살짝 어둡게
	g.set_color(0, Color(0, 0, 0, 0))
	g.set_color(1, Color(0.03, 0.02, 0.08, 0.55))
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill_from = Vector2(0, 0.35)
	gt.fill_to = Vector2(0, 1)
	var shade_t := TextureRect.new()
	shade_t.texture = gt
	shade_t.size = Vector2(640, 360)
	shade_t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shade_t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade_t)

	_title_box = Control.new()
	add_child(_title_box)
	var t := Util.label(50, Color(1.0, 0.97, 0.88))      # 제목은 비트비트체 글자(제목 그림은 art/ui/로고에 남겨 둠)
	t.text = "어쩌다 이세계"
	t.add_theme_color_override("font_outline_color", Color(0.22, 0.12, 0.08))
	t.add_theme_constant_override("outline_size", 10)
	t.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.45))
	t.add_theme_constant_override("shadow_offset_x", 2)
	t.add_theme_constant_override("shadow_offset_y", 3)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.size = Vector2(640, 64)
	t.position = Vector2(-26, 28)
	_title_box.add_child(t)
	var stamp := Control.new()               # 「Re」는 빨간 결재 도장처럼 쿵 찍힌다(제목 끝 글자 바로 옆)
	var tw_px: float = Util.font().get_string_size(t.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 50).x
	stamp.position = Vector2(t.position.x + 320.0 + tw_px / 2.0 + 4.0, 30)
	stamp.pivot_offset = Vector2(26, 22)
	stamp.rotation = deg_to_rad(-12)
	_title_box.add_child(stamp)
	var ring := ReferenceRect.new()
	ring.border_color = Color(0.86, 0.12, 0.1)
	ring.border_width = 3.0
	ring.editor_only = false
	ring.size = Vector2(52, 44)
	stamp.add_child(ring)
	var re := Util.label(26, Color(0.88, 0.13, 0.1))
	re.text = "Re"
	re.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	re.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	re.size = Vector2(52, 44)
	stamp.add_child(re)
	stamp.scale = Vector2(2.4, 2.4)
	stamp.modulate.a = 0.0
	var sw := create_tween()
	sw.tween_interval(1.0)
	sw.tween_callback(func() -> void: stamp.modulate.a = 1.0)
	sw.tween_property(stamp, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	sw.tween_callback(func() -> void: Sound.play("stamp_approve", -4.0, 0.0))
	if Util.is_demo():                       # 체험판 표시
		var badge := Util.label(13, Color(1, 0.95, 0.8))
		badge.text = " 체험판 · 1~2장 "
		var bs := StyleBoxFlat.new()
		bs.bg_color = Color(0.75, 0.15, 0.12, 0.9)
		bs.set_corner_radius_all(3)
		bs.content_margin_left = 4
		bs.content_margin_right = 4
		badge.add_theme_stylebox_override("normal", bs)
		badge.position = Vector2(t.position.x + 320.0 + tw_px / 2.0, 76)      # Re 도장 밑
		_title_box.add_child(badge)
	var sub := Util.label(13, Color(1, 0.95, 0.85))
	sub.text = "야근하던 회사원, 서류 들고 이세계로"
	sub.add_theme_color_override("font_outline_color", Color(0.15, 0.08, 0.05))
	sub.add_theme_constant_override("outline_size", 5)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.size = Vector2(640, 20)
	sub.position = Vector2(0, 96)
	_title_box.add_child(sub)

	_panel = PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.09, 0.07, 0.12, 0.78)
	sb.border_color = Color(0.85, 0.72, 0.45, 0.9)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(3)
	sb.content_margin_left = 16
	sb.content_margin_right = 16
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	_panel.add_theme_stylebox_override("panel", sb)
	add_child(_panel)
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 3)
	_panel.add_child(_list)

	_hint = Util.label(10, Color(0.85, 0.85, 0.8))
	_hint.text = "↑↓ 고르기 · F / Enter 정하기 · Esc 뒤로"
	_hint.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	_hint.add_theme_constant_override("outline_size", 4)
	_hint.position = Vector2(8, 342)
	add_child(_hint)

	_fade = ColorRect.new()
	_fade.color = Color(0, 0, 0, 1)
	_fade.size = Vector2(640, 360)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fade)


func _process(delta: float) -> void:
	var t := Time.get_ticks_msec() / 1000.0
	for p: Polygon2D in _papers:
		var v: Vector2 = p.get_meta("v")
		var ph: float = p.get_meta("ph")
		p.position += Vector2(v.x, v.y + sin(t * 1.7 + ph) * 10.0) * delta
		p.rotation = sin(t * 1.3 + ph) * 0.6
		p.scale.x = 0.45 + absf(cos(t * 1.4 + ph)) * 0.55      # 팔랑팔랑 뒤집힘
		if p.position.x > 660 or p.position.y < -20 or p.position.y > 380:
			p.position = Vector2(randf_range(-60, -10), randf_range(40, 330))


# ---------------------------------------------------------------- 메뉴
func _set_rows(rows: Array, sel: int, width: float, y: float) -> void:
	for c in _list.get_children():
		_list.remove_child(c)
		c.queue_free()
	_panel.size = Vector2.ZERO
	_rows.clear()
	for r: Dictionary in rows:
		var l := Util.label(r.get("size", 15), C_OFF)
		l.text = r["text"]
		l.horizontal_alignment = r.get("align", HORIZONTAL_ALIGNMENT_CENTER)
		l.custom_minimum_size = Vector2(width, 0)
		l.mouse_filter = Control.MOUSE_FILTER_STOP
		var on: bool = r.get("on", true)
		var k := _rows.size()
		l.mouse_entered.connect(func() -> void:
			if on and _sel != k:
				_sel = k
				_paint()
				Sound.play("click", -10.0))
		l.gui_input.connect(func(e: InputEvent) -> void:
			if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and on:
				_sel = k
				_pick())
		_list.add_child(l)
		_rows.append({"label": l, "act": r.get("act", Callable()), "on": on, "text": r["text"]})
	_sel = clampi(sel, 0, _rows.size() - 1)
	if not _rows[_sel]["on"]:
		_step(1, false)
	_paint()
	_panel.reset_size.call_deferred()
	_place.call_deferred(y)


func _place(y: float) -> void:
	_panel.reset_size()
	_panel.position = Vector2((640 - _panel.size.x) / 2.0, y)


func _paint() -> void:
	for i in _rows.size():
		var r: Dictionary = _rows[i]
		var l: Label = r["label"]
		var on: bool = r["on"]
		l.add_theme_color_override("font_color", C_ON if i == _sel and on else (C_OFF if on else C_DIM))
		l.text = ("▶ " + r["text"] + "  ") if i == _sel and on else r["text"]


func _step(d: int, snd: bool = true) -> void:
	for n in _rows.size():
		_sel = posmod(_sel + d, _rows.size())
		if _rows[_sel]["on"]:
			break
	_paint()
	if snd:
		Sound.play("click", -10.0)


func _pick() -> void:
	if _busy or _rows.is_empty():
		return
	var r: Dictionary = _rows[_sel]
	if not r["on"]:
		return
	var act: Callable = r["act"]
	if act.is_valid():
		act.call()


func _unhandled_input(event: InputEvent) -> void:
	if _busy:
		return
	if event.is_action_pressed("move_up"):
		_step(-1)
	elif event.is_action_pressed("move_down"):
		_step(1)
	elif event.is_action_pressed("interact") or (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE):
		_pick()
	elif event.is_action_pressed("close"):
		if _mode != "main":
			Sound.play("win_close", -6.0)
			_show_main()
	elif event.is_action_pressed("fullscreen"):
		Screen.toggle_fullscreen()
	elif event.is_action_pressed("winsize"):
		Screen.next_size()
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F9:
		_open_sound()
	else:
		return
	get_viewport().set_input_as_handled()


func _any_save() -> bool:
	for k in range(1, Util.SLOTS + 1):
		if not Util.load_game(k).is_empty():
			return true
	return false


func _show_main() -> void:
	_mode = "main"
	_title_box.visible = true
	var has := _any_save()
	_set_rows([
		{"text": "이어하기", "on": has, "act": func() -> void: _show_slots(false)},
		{"text": "새로 시작", "act": func() -> void: _show_slots(true)},
		{"text": "설정", "act": _show_settings},
		{"text": "끝내기", "act": func() -> void: get_tree().quit()},
	], 0 if has else 1, 120, 206)


## 저장 칸 셋. fresh면 새로 시작할 칸을, 아니면 이어 할 칸을 고른다.
func _show_slots(fresh: bool) -> void:
	_mode = "slots_new" if fresh else "slots_load"
	Sound.play("win_open", -8.0)
	var rows: Array = []
	var newest := 0
	var newest_at := ""
	for k in range(1, Util.SLOTS + 1):
		var d := Util.load_game(k)
		var on := fresh or not d.is_empty()
		var at: String = d.get("saved_at", "")
		if not d.is_empty() and at >= newest_at:
			newest_at = at
			newest = k - 1
		var kk := k
		var label := _slot_text(d) if not (d.is_empty() and Util.save_broken(k)) else "읽을 수 없는 기록(파일이 깨짐)"
		rows.append({"text": "%d번 칸   %s" % [k, label], "on": on, "size": 13, "align": HORIZONTAL_ALIGNMENT_LEFT,
			"act": func() -> void: _slot_chosen(kk, fresh)})
	rows.append({"text": "돌아가기", "size": 13, "act": _show_main})
	var first := newest
	if fresh:                       # 새로 시작은 빈 칸부터
		first = 0
		for k in range(1, Util.SLOTS + 1):
			if Util.load_game(k).is_empty() and not Util.save_broken(k):
				first = k - 1
				break
	_set_rows(rows, first, 330, 190)


func _slot_text(d: Dictionary) -> String:
	if d.is_empty():
		return "비어 있음"
	var flags: Dictionary = d.get("flags", {})
	var ch := _chapter(flags)
	var place: String = _areas.get(d.get("area", ""), {}).get("name", "")
	var when: String = d.get("saved_at", "")
	if when.length() >= 16:
		when = when.substr(5, 11).replace("-", "/").replace("T", " ")
	var head := "엔딩 뒤" if flags.get("c12_done", false) else "%d장" % ch
	if Util.is_demo() and Util.demo_over(flags):
		head = "체험판 끝"
	var played := ""
	if d.has("play_sec"):           # 플레이 시간을 세기 전의 저장에는 없다
		played = " · " + Util.play_time(float(d["play_sec"]))
	return "%s · %s · Lv %d%s   %s" % [head, place, int(d.get("level", 1)), played, when]


func _chapter(flags: Dictionary) -> int:
	return Util.chapter_of(flags)


func _slot_chosen(k: int, fresh: bool) -> void:
	if fresh and (not Util.load_game(k).is_empty() or Util.save_broken(k)):
		_mode = "confirm"
		_set_rows([
			{"text": "%d번 칸의 기록을 지우고 새로 시작할까요?" % k, "on": false, "size": 13},
			{"text": "예, 새로 시작", "act": func() -> void:
				Util.erase_save(k)
				_start(k, true)},
			{"text": "아니요", "act": func() -> void: _show_slots(true)},
		], 2, 300, 200)
		return
	_start(k, fresh)


func _start(k: int, fresh: bool) -> void:
	_busy = true
	Util.slot = k
	Util.fresh = fresh
	Util.from_title = true
	Sound.play("stamp_approve", -2.0, 0.0)
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", 1.0, 0.7)
	await tw.finished
	get_tree().change_scene_to_file(WORLD)


func _show_settings() -> void:
	_mode = "settings"
	Sound.play("win_open", -8.0)
	var full := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	var sz := DisplayServer.window_get_size()
	_set_rows([
		{"text": "소리 (전체·음악·효과음)   (F9)", "act": _open_sound},
		{"text": "화면: %s   (F11)" % ("전체 화면" if full else "창"), "act": func() -> void:
			Screen.toggle_fullscreen()
			_refresh_settings(1)},
		{"text": "창 크기: %d×%d   (F10)" % [sz.x, sz.y], "on": not full, "act": func() -> void:
			Screen.next_size()
			_refresh_settings(2)},
		{"text": "길 안내 화살표: %s   (F8)" % Screen.GUIDE_NAMES[Screen.guide_mode()], "act": func() -> void:
			Screen.toggle_guide()
			_refresh_settings(3)},
		{"text": "돌아가기", "act": _show_main},
	], 0, 240, 196)


var _sound: Control


func _open_sound() -> void:
	if _sound != null and is_instance_valid(_sound):
		return
	Sound.play("win_open", -8.0)
	var back := _mode
	_busy = true
	_panel.visible = false
	_sound = preload("res://ui/sound_panel.gd").new()
	add_child(_sound)
	move_child(_sound, _fade.get_index())
	_sound.closed.connect(func() -> void:
		_busy = false
		_panel.visible = true
		if back == "settings":
			_show_settings())
	_center_sound.call_deferred()


func _center_sound() -> void:
	_sound.reset_size()
	_sound.position = ((Vector2(640, 360) - _sound.size) / 2.0).round() + Vector2(0, 50)


func _refresh_settings(sel: int) -> void:
	await get_tree().process_frame          # 창 크기가 바뀐 뒤에 다시 적는다
	_show_settings()
	_sel = sel
	_paint()


# ---------------------------------------------------------------- 찍기(-- --title)
func _shots() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://../_shots"))
	await get_tree().create_timer(2.4).timeout
	await _snap("title-1-처음")
	_show_slots(false)
	await get_tree().create_timer(0.3).timeout
	await _snap("title-2-이어하기")
	_show_slots(true)
	_sel = 0
	_paint()
	await get_tree().create_timer(0.3).timeout
	await _snap("title-3-새로시작")
	_show_settings()
	await get_tree().create_timer(0.3).timeout
	await _snap("title-4-설정")
	_open_sound()
	await get_tree().create_timer(0.3).timeout
	await _snap("title-6-소리")
	get_tree().quit()


func _snap(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png(ProjectSettings.globalize_path("res://../_shots/%s.png" % name))
	print("찍음 ", name)


func _test_pick(v: String) -> void:
	await get_tree().create_timer(1.5).timeout
	var fresh := v.begins_with("new")
	var k := int(v.trim_prefix("new"))
	var tree := get_tree()
	tree.create_timer(20.0 if Util.is_demo() and k > 0 and not fresh else 9.0).timeout.connect(_snap_world.bind(tree, "title-5-들어감-" + v))
	_start(k, fresh)


static func _snap_world(tree: SceneTree, name: String) -> void:
	var w := tree.current_scene
	var fl = w.get("flags")
	print("들어감: 칸 %d, 새로 %s, 장면 %s, 구역 %s, 단계 %s, 음악 %s" % [Util.slot, Util.fresh, w.name, w.get("area_id"), (fl as Dictionary).get("step", "-") if fl is Dictionary else "-", Sound.music_name()])
	tree.root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../_shots/%s.png" % name))
	tree.quit()
