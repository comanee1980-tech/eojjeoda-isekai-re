extends PanelContainer
## 소리 창: 전체·음악·효과음 크기를 따로(10%씩) 바꾸고 각각 끌 수 있다.
## ↑↓ 고르기, ←→ 줄이기·키우기, F/Enter 끄기·켜기, Esc(또는 F9) 닫기. 마우스로 ◀ ▶ · 끄기 글자를 눌러도 된다.
## 첫 화면 「설정」과 게임 중 F9에서 같이 쓴다. 닫히면 closed 신호.

signal closed

const Util := preload("res://core/util.gd")
const Sound := preload("res://core/sound.gd")
const NAMES := {"master": "전체", "music": "음악", "sfx": "효과음"}
const C_ON := Color(1.0, 0.86, 0.42)
const C_OFF := Color(0.95, 0.93, 0.88)
const C_DIM := Color(0.5, 0.5, 0.52)

var _rows: Array = []     ## {kind, name, bar, pct, mute}
var _sel := 0
var _done: Label


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS          # 게임을 멈춰 둔 동안에도 움직인다
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.09, 0.07, 0.12, 0.92)
	sb.border_color = Color(0.85, 0.72, 0.45, 0.95)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(3)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	add_theme_stylebox_override("panel", sb)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	add_child(v)
	var head := Util.label(14, C_ON)
	head.text = "소리"
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(head)
	for kind: String in Sound.KINDS:
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 6)
		v.add_child(h)
		var nm := _lab(13, 52)
		nm.text = NAMES[kind]
		h.add_child(nm)
		var left := _lab(13, 12)
		left.text = "◀"
		h.add_child(left)
		var bar := _lab(13, 104)
		h.add_child(bar)
		var right := _lab(13, 12)
		right.text = "▶"
		h.add_child(right)
		var pct := _lab(13, 40)
		pct.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		h.add_child(pct)
		var mute := _lab(12, 44)
		mute.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		h.add_child(mute)
		var k := _rows.size()
		_click(left, func() -> void: _select(k); _nudge(-1))
		_click(right, func() -> void: _select(k); _nudge(1))
		_click(mute, func() -> void: _select(k); _toggle())
		_click(nm, func() -> void: _select(k))
		_click(bar, func() -> void: _select(k))
		_rows.append({"kind": kind, "name": nm, "bar": bar, "pct": pct, "mute": mute, "left": left, "right": right})
	_done = _lab(13, 0)
	_done.text = "닫기"
	_done.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_done)
	_click(_done, func() -> void: close())
	var hint := Util.label(9, Color(0.75, 0.75, 0.72))
	hint.text = "↑↓ 고르기 · ←→ 크기 · F/Enter 끄기·켜기 · Esc 닫기"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(hint)
	_paint()


func _lab(sz: int, w: float) -> Label:
	var l := Util.label(sz, C_OFF)
	l.custom_minimum_size = Vector2(w, 0)
	l.mouse_filter = Control.MOUSE_FILTER_STOP
	return l


func _click(l: Label, f: Callable) -> void:
	l.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			f.call()
			accept_event())


func _select(k: int) -> void:
	_sel = k
	_paint()


func _paint() -> void:
	for i in _rows.size():
		var r: Dictionary = _rows[i]
		var kind: String = r["kind"]
		var v := Sound.volume_of(kind)
		var off := Sound.is_muted(kind)
		var n := int(round(v * 10))
		var on := i == _sel
		(r["bar"] as Label).text = "■".repeat(n) + "□".repeat(10 - n)
		(r["pct"] as Label).text = "%d%%" % int(round(v * 100))
		(r["mute"] as Label).text = "[꺼짐]" if off else "[켜짐]"
		var c := C_DIM if off else (C_ON if on else C_OFF)
		for key: String in ["bar", "pct", "left", "right"]:
			(r[key] as Label).add_theme_color_override("font_color", c)
		(r["name"] as Label).add_theme_color_override("font_color", C_ON if on else C_OFF)
		(r["name"] as Label).text = ("▶" if on else " ") + NAMES[kind]
		(r["mute"] as Label).add_theme_color_override("font_color", Color(1, 0.45, 0.4) if off else (C_ON if on else C_OFF))
	_done.add_theme_color_override("font_color", C_ON if _sel == _rows.size() else C_OFF)
	_done.text = "▶ 닫기" if _sel == _rows.size() else "닫기"


func _nudge(d: int) -> void:
	var kind: String = _rows[_sel]["kind"]
	Sound.set_volume(kind, Sound.volume_of(kind) + d * 0.1)
	_paint()
	_preview(kind)


func _toggle() -> void:
	var kind: String = _rows[_sel]["kind"]
	Sound.toggle_mute(kind)
	_paint()
	_preview(kind)


func _preview(kind: String) -> void:
	if kind != "music":
		Sound.play("click", 0.0, 0.0)          # 바뀐 크기로 한 번 들려준다


func close() -> void:
	Sound.play("win_close", -6.0)
	closed.emit()
	queue_free()


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	var key := event as InputEventKey
	if event.is_action_pressed("move_up"):
		_sel = posmod(_sel - 1, _rows.size() + 1)
		_paint()
	elif event.is_action_pressed("move_down"):
		_sel = posmod(_sel + 1, _rows.size() + 1)
		_paint()
	elif event.is_action_pressed("move_left") and _sel < _rows.size():
		_nudge(-1)
	elif event.is_action_pressed("move_right") and _sel < _rows.size():
		_nudge(1)
	elif event.is_action_pressed("interact") or (key and key.pressed and not key.echo and key.keycode == KEY_SPACE):
		if _sel < _rows.size():
			_toggle()
		else:
			close()
	elif event.is_action_pressed("close") or (key and key.pressed and not key.echo and key.keycode == KEY_F9):
		close()
	else:
		return
	get_viewport().set_input_as_handled()
