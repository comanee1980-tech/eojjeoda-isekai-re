extends Node2D

const Sound := preload("res://core/sound.gd")
const SFX := {"stamp": "rejected_boom", "throw": "paper_throw"}   ## 상태에 들어갈 때 내는 소리
## 국장 (11-5·11-6). 국장실 책상 앞에 앉아 있다.
## 1단계: "반려" 도장 — 주인공 발밑에 붉은 예고 원 → 잠시 뒤 쿵(stamped 신호, world가 처리된 서류로 받아내거나 피해를 준다).
##        서류 날리기 — 종이 셋을 부채꼴로 던진다(throw_ball).
##        체력이 다하면 쓰러지지 않고 멈춘다(defeated "gukjang1") → world가 2단계(기각, 이야기로 진행)를 연다.
## 2단계: world가 pose()로 자세만 바꾼다(state "script").

signal defeated(kind: String)
signal missed(m: Node2D)
signal half
signal used(what: String)          ## "stamp" 도장 예고 · "throw" 서류 날리기
signal throw_ball(from: Vector2, to: Vector2, damage: int, size: float, ice: bool)
signal stamped(at: Vector2)

const F := 96
const MAX_HP := 3600
const PAPER_DAMAGE := 26
const STAMP_R := 46.0

var kind := "gukjang"
var hp := MAX_HP
var max_hp := MAX_HP
var radius := 34.0
var target: Node2D
var can_walk: Callable
var summon: Callable
var state := "sleep"               ## sleep · idle · stamp_warn · stamp · throw · hit · stopped · script · dying
var slow := 1.0                    ## 도장 든 팔이 느려지면(철수의 침) 2보다 커진다

var _a: Texture2D
var _b: Texture2D
var _c: Texture2D
var _sprite: Sprite2D
var _fx: Node2D
var _st := 0.0
var _t := 0.0
var _flash := 0.0
var _next := 2.0
var _turn := 0
var _half_said := false
var _marks: Array = []             ## [{pos, t, warn}]
var _pose := Vector3i(1, 0, 0)     ## 2단계 자세: (판, 줄, 칸)


func setup(at: Vector2) -> void:
	position = at
	_a = load("res://art/gukjang/gukjang_01.png")
	_b = load("res://art/gukjang/gukjang_02.png")
	_c = load("res://art/gukjang/gukjang_03.png") if ResourceLoader.exists("res://art/gukjang/gukjang_03.png") else _b
	_sprite = Sprite2D.new()
	_sprite.centered = false
	_sprite.region_enabled = true
	_sprite.offset = Vector2(-F / 2.0, -(F - 6))
	_sprite.scale = Vector2(1.35, 1.35)
	add_child(_sprite)
	_fx = Node2D.new()
	_fx.top_level = true
	_fx.z_as_relative = false
	_fx.z_index = -5
	_fx.draw.connect(_draw_fx)
	add_child(_fx)
	_show(_b, 0, 0)


func display_name() -> String:
	return "국장"


func note() -> String:
	if state == "script":
		return "기각 · 사만 백십삼 건"
	return "반려 도장은 처리된 서류가 받아낸다 · 붉은 원을 피하자"


func wake() -> void:
	if state == "sleep":
		Sound.play("boss_appear")
		Sound.boss(true, true)
		_enter("idle")


func airborne() -> bool:
	return false


func ground(_sec: float) -> void:
	pass


func stun(sec: float) -> void:
	if state == "idle":
		_next = max(_next, sec)


## 2단계: 이야기가 자세를 정한다. sheet 1·2·3 = gukjang_01·02·03
func pose(sheet: int, row: int, col: int) -> void:
	state = "script"
	_marks.clear()
	_pose = Vector3i(sheet, row, col)


func _process(delta: float) -> void:
	_st += delta
	_t += delta
	_flash = max(0.0, _flash - delta)
	_sprite.modulate = Color(2.2, 2.2, 2.2) if _flash > 0.0 else Color.WHITE
	_sprite.position = Vector2.ZERO
	_fx.queue_redraw()
	_tick_marks(delta)
	match state:
		"sleep":
			_show(_b, 0, 0)
		"idle":
			_show(_b, 0, int(_t * 2.0) % 2 * 3)          # 앉아서 서류를 집었다 내려놓는다
			_next -= delta
			if _next <= 0.0 and target and target.state != "dead":
				_turn += 1
				if _turn % 3 == 0:
					used.emit("throw")
					_enter("throw")
				else:
					used.emit("stamp")
					_enter("stamp_warn")
		"stamp_warn":
			_show(_b, 0, 1)
			if _st >= 0.15 and _marks.size() < 1 + int(_turn / 4):
				var p: Vector2 = target.global_position if target else position + Vector2(0, 200)
				_marks.append({"pos": p + Vector2(randf_range(-10, 10), randf_range(-6, 6)) * (_marks.size()), "t": 0.0, "warn": 1.1 * slow})
			if _st >= 0.5:
				_enter("stamp")
		"stamp":
			_show(_b, 0, 2)
			if _st >= 0.4:
				_next = 1.6 * slow
				_enter("idle")
		"throw":
			var col: int = min(3, int(_st * 6.0))
			_show(_c, 2, col)
			if _st >= 0.35 and _st - delta < 0.35 and target:
				var d: Vector2 = (target.global_position - global_position)
				for k in [-0.3, 0.0, 0.3]:
					throw_ball.emit(global_position + Vector2(0, -50), global_position + d.rotated(k), PAPER_DAMAGE, 0.6, false)
			if _st >= 0.8:
				_next = 1.4 * slow
				_enter("idle")
		"hit":
			_show(_b, 0, 0)
			_sprite.position.x = sin(_st * 60.0) * 2.0
			if _st >= 0.2:
				_enter("idle")
		"stopped":
			_show(_a, 1, 2)                         # 서서 서류를 받아 든다(앉은 자세는 손님 의자 위라 의자에 앉은 것처럼 보였다)
		"script":
			var tex: Texture2D = [_a, _a, _b, _c][clamp(_pose.x, 1, 3)]
			_show(tex, _pose.y, _pose.z)
			if _pose == Vector3i(3, 1, 2):          # 손이 떨린다
				_sprite.position.x = sin(_t * 40.0) * 1.2


func _tick_marks(delta: float) -> void:
	for m: Dictionary in _marks.duplicate():
		m["t"] += delta
		if m["t"] >= m["warn"]:
			_marks.erase(m)
			stamped.emit(m["pos"])


func _draw_fx() -> void:
	for m: Dictionary in _marks:
		var k: float = clamp(m["t"] / m["warn"], 0.0, 1.0)
		_fx.draw_set_transform(m["pos"], 0.0, Vector2(1.0, 0.6))
		_fx.draw_circle(Vector2.ZERO, STAMP_R, Color(0.9, 0.1, 0.1, 0.12 + 0.18 * k))
		_fx.draw_arc(Vector2.ZERO, STAMP_R, 0, TAU, 40, Color(0.95, 0.15, 0.1, 0.5 + 0.4 * k), 2.0)
		_fx.draw_arc(Vector2.ZERO, STAMP_R * (1.0 - k), 0, TAU, 40, Color(1, 0.4, 0.3, 0.8), 2.0)
	_fx.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func take_hit(damage: int, _from: Vector2, _knock: float, _source: String = "sword") -> bool:
	if state in ["sleep", "dying", "script", "stopped"]:
		return false
	Sound.play("hit", -2.0, 0.12, global_position)
	hp -= damage
	_flash = max(_flash, 0.06)
	if state == "idle":
		_enter("hit")
	if not _half_said and hp <= MAX_HP / 2:
		_half_said = true
		half.emit()
	if hp <= 0:
		hp = 0
		_marks.clear()
		_enter("stopped")
		defeated.emit("gukjang1")
	return true


func _enter(s: String) -> void:
	state = s
	Sound.play(SFX.get(s, ""), 0.0, 0.05, global_position)
	if s in ["dying", "gone", "stopped"]:
		Sound.boss(false)
	_st = 0.0


func _show(tex: Texture2D, row: int, col: int) -> void:
	_sprite.texture = tex
	_sprite.region_rect = Rect2(col * F, row * F, F, F)
