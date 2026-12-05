extends PanelContainer
## 게임 중 Esc 메뉴: 저장하기 · 소리 · 설정 · 첫 화면으로 · 게임 끝내기 · 돌아가기.
## 열려 있는 동안 게임은 멈춘다(world가 멈추고 푼다). ↑↓ 고르기, F/Enter 정하기, Esc 닫기. 마우스로 눌러도 된다.
## 고른 것은 picked(이름) 신호로 world에 알린다. 설정은 이 안에서 바꾼다.

signal picked(what: String)
signal closed

const Util := preload("res://core/util.gd")
const Screen := preload("res://core/screen.gd")
const Sound := preload("res://core/sound.gd")
const C_ON := Color(1.0, 0.86, 0.42)
const C_OFF := Color(0.95, 0.93, 0.88)

var _list: VBoxContainer
var _rows: Array = []       ## {label, act}
var _sel := 0
var _mode := "main"
var _note: Label


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.09, 0.07, 0.12, 0.94)
	sb.border_color = Color(0.85, 0.72, 0.45, 0.95)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(3)
	sb.content_margin_left = 18
	sb.content_margin_right = 18
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	add_theme_stylebox_override("panel", sb)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 3)
	add_child(v)
	var head := Util.label(14, C_ON)
	head.text = "메뉴"
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(head)
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 2)
	v.add_child(_list)
	_note = Util.label(9, Color(0.75, 0.95, 0.7))
	_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_note)
	var hint := Util.label(9, Color(0.75, 0.75, 0.72))
	hint.text = "↑↓ 고르기 · F/Enter 정하기 · Esc 닫기"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(hint)
	show_main()


func note(t: String) -> void:
	_note.text = t


func show_main() -> void:
	_mode = "main"
	_set_rows([
		["저장하기", func() -> void: picked.emit("save")],
		["소리 (F9)", func() -> void: picked.emit("sound")],
		["설정", show_settings],
		["저장하고 첫 화면으로", func() -> void: picked.emit("title")],
		["저장하고 게임 끝내기", func() -> void: picked.emit("quit")],
		["돌아가기", close],
	], 0)


func show_settings(sel: int = 0) -> void:
	_mode = "settings"
	var full := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	var sz := DisplayServer.window_get_size()
	_set_rows([
		["화면: %s  (F11)" % ("전체 화면" if full else "창"), func() -> void:
			Screen.toggle_fullscreen()
			_later(0)],
		["창 크기: %d×%d  (F10)" % [sz.x, sz.y], func() -> void:
			Screen.next_size()
			_later(1)],
		["길 안내 화살표: %s  (F8)" % Screen.GUIDE_NAMES[Screen.guide_mode()], func() -> void:
			Screen.toggle_guide()
			show_settings(2)],
		["뒤로", show_main],
	], sel)


func _later(sel: int) -> void:
	await get_tree().process_frame          # 창 크기가 바뀐 뒤에 다시 적는다
	show_settings(sel)


func _set_rows(rows: Array, sel: int) -> void:
	for c in _list.get_children():
		_list.remove_child(c)
		c.queue_free()
	_rows.clear()
	for i in rows.size():
		var l := Util.label(13, C_OFF)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.mouse_filter = Control.MOUSE_FILTER_STOP
		var k := i
		l.gui_input.connect(func(e: InputEvent) -> void:
			if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
				_sel = k
				_paint()
				_do()
				accept_event()
			elif e is InputEventMouseMotion and _sel != k:
				_sel = k
				_paint())
		_list.add_child(l)
		_rows.append({"label": l, "text": rows[i][0], "act": rows[i][1]})
	_sel = clampi(sel, 0, _rows.size() - 1)
	_paint()
	(func() -> void:
		reset_size()
		position = ((Vector2(640, 360) - size) / 2.0).round()).call_deferred()


func _paint() -> void:
	for i in _rows.size():
		var l: Label = _rows[i]["label"]
		l.text = ("▶ " if i == _sel else "") + String(_rows[i]["text"])
		l.add_theme_color_override("font_color", C_ON if i == _sel else C_OFF)


func _do() -> void:
	Sound.play("click", -4.0)
	(_rows[_sel]["act"] as Callable).call()


func close() -> void:
	Sound.play("win_close", -6.0)
	closed.emit()
	queue_free()


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event.is_action_pressed("move_up"):
		_sel = posmod(_sel - 1, _rows.size())
		_paint()
	elif event.is_action_pressed("move_down"):
		_sel = posmod(_sel + 1, _rows.size())
		_paint()
	elif event.is_action_pressed("interact") or (event is InputEventKey and event.pressed and not event.echo and (event as InputEventKey).keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]):
		_do()
	elif event.is_action_pressed("close"):
		if _mode == "settings":
			show_main()
		else:
			close()
	else:
		return
	get_viewport().set_input_as_handled()
