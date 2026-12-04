extends Node2D

const Sound := preload("res://core/sound.gd")
const SFX := {"stamp": "stamp_reject", "take": "paper_flip", "dying": "paper_collapse"}   ## 상태에 들어갈 때 내는 소리
## 검문소장 인주 (6-7). 검문소 앞 돌마당.
## 서류 세 겹 방패: 치는 것으로는 안 깨진다(피해 0). 나나가 문 옆 꽂이에서 빈 양식 세 장을 뽑아 오면
## 주인공이 F를 꾹 눌러 한 장씩 써서 낸다(submit). 한 장마다 방패가 한 겹씩 벗겨지고, 셋 다 내면 보통으로 맞는다.
## 그사이 도장 손으로 주인공이 선 자리를 내리찍는다(붉은 원 예고 → 쿵, 땅에 "반려" 자국). 가끔 세 번 연달아.

signal defeated(kind: String)
signal missed(m: Node2D)
signal half
signal used(what: String)          ## "slam" 내리찍기 · "triple" 세 번 · "shield" 방패에 막힘 · "submit1/2/3" 서류를 받음
signal throw_ball(from: Vector2, to: Vector2, damage: int, size: float, ice: bool)

const F := 224
const MAX_HP := 3000
const DAMAGE := 40
const STAMP_RADIUS := 64.0

var kind := "injoo"
var hp := MAX_HP
var max_hp := MAX_HP
var radius := 62.0
var shield := true
var layers := 3                    ## 남은 방패 겹(서류를 낼 때마다 하나씩)
var target: Node2D
var can_walk: Callable
var summon: Callable
var state := "sleep"               ## sleep · idle · stamp_warn · stamp · take · dying · gone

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
var _shield_said := 0.0
var _spot := Vector2.ZERO          ## 이번에 내리찍을 자리
var _left := 0                     ## 연달아 찍을 남은 수
var _chain := 0                    ## 이번 연달아 찍기에서 몇 번째인가(첫 번째만 예고가 길다)
var _marks: Array = []             ## 땅에 남은 "반려" 자국 {pos, t}
var _break := 0.0                  ## 방패 한 겹이 흩어지는 효과


func setup(at: Vector2) -> void:
	position = at
	_a = load("res://art/injoo/injoo_01.png")
	_b = load("res://art/injoo/injoo_02.png")
	_c = load("res://art/injoo/injoo_03.png")
	_sprite = Sprite2D.new()
	_sprite.centered = false
	_sprite.region_enabled = true
	_sprite.offset = Vector2(-F / 2.0, -(F - 22))
	add_child(_sprite)
	_fx = Node2D.new()
	_fx.top_level = true
	_fx.z_as_relative = false
	_fx.z_index = -5
	_fx.draw.connect(_draw_fx)
	add_child(_fx)
	_show(_a, 0, 0)


func display_name() -> String:
	return "검문소장 인주"


func note() -> String:
	if layers > 0:
		return "서류 방패 %d겹 · 양식을 F로 꾹 눌러 써서 내자" % layers
	return "방패가 풀렸다! 지금 치자"


func wake() -> void:
	if state == "sleep":
		Sound.play("boss_appear")
		Sound.boss(true)
		_enter("idle")


func airborne() -> bool:
	return false


func ground(_sec: float) -> void:
	pass


func stun(sec: float) -> void:
	if state == "idle":
		_next = max(_next, sec)


## 서류 한 장을 받는다: 방패가 한 겹 벗겨진다. 셋째 장이면 방패가 다 풀린다
func submit() -> void:
	if layers <= 0 or state in ["dying", "gone"]:
		return
	layers -= 1
	_break = 0.8
	used.emit("submit%d" % (3 - layers))
	if layers <= 0:
		shield = false
	_enter("take")


func _process(delta: float) -> void:
	_st += delta
	_t += delta
	_flash = max(0.0, _flash - delta)
	_break = max(0.0, _break - delta)
	_shield_said = max(0.0, _shield_said - delta)
	for m: Dictionary in _marks:
		m["t"] = float(m["t"]) - delta
	_marks = _marks.filter(func(m: Dictionary) -> bool: return float(m["t"]) > 0.0)
	_sprite.modulate = Color(2.5, 2.5, 2.5) if _flash > 0.0 else Color.WHITE
	_sprite.position = Vector2.ZERO
	_fx.queue_redraw()
	var to := Vector2.ZERO
	if target and target.state != "dead":
		to = target.global_position - global_position
	match state:
		"sleep":
			_show(_a, 0, int(_t * 1.2) % 2)
		"idle":
			if layers > 0:
				_show(_a, 2, 1 + int(_t * 2.0) % 2)          # 서류 방패를 두른 모습
			elif hp <= MAX_HP / 2:
				_show(_b, 2, int(_t * 3.0) % 2)              # 숨을 헐떡인다
			else:
				_show(_a, 0, int(_t * 2.0) % 3)
			if to.length() > 120.0:
				_step(to.normalized() * 22.0 * delta)
			_next -= delta
			if _next <= 0.0 and to != Vector2.ZERO:
				_left = 3 if _turn % 3 == 2 else 1
				_turn += 1
				_chain = 0
				used.emit("triple" if _left == 3 else "slam")
				_aim()
		"stamp_warn":
			_show(_a, 1, 0)
			_sprite.position.x = sin(_st * 50.0) * 2.0
			if _st >= (0.85 if _chain == 0 else 0.5):
				_enter("stamp")
				_marks.append({"pos": _spot, "t": 4.0})
				if target and target.state != "dead" and target.global_position.distance_to(_spot) < STAMP_RADIUS + 8.0:
					target.hurt(DAMAGE, _spot)
		"stamp":
			_show(_a, 1, 1 if _st < 0.15 else 2)
			if _st >= 0.45:
				_left -= 1
				_chain += 1
				if _left > 0:
					_aim()
				else:
					_next = 1.8 if layers > 0 else 1.4
					_enter("idle")
		"take":
			_show(_b, 1, 0 if _st < 0.4 else (1 if layers > 0 else 2))
			if _st >= 1.2:
				_next = 1.5
				_enter("idle")
		"hit":
			_show(_b, 0, int(_st * 10.0) % 2)
			if _st >= 0.25:
				_enter("idle")
		"dying":
			_show(_c, 0, 0 if _st < 0.6 else 1)
			if _st >= 1.6:
				_enter("gone")
				defeated.emit(kind)
		"gone":
			_show(_c, 0, 2)


## 주인공이 지금 선 자리를 노린다(예고하는 동안 비키면 빗나간다)
func _aim() -> void:
	_spot = target.global_position if target else global_position
	_enter("stamp_warn")


func _draw_fx() -> void:
	var f: Font = load("res://core/util.gd").font()
	for m: Dictionary in _marks:
		var a: float = clampf(float(m["t"]), 0.0, 1.0)
		_fx.draw_set_transform(m["pos"], 0.0, Vector2(1.0, 0.6))
		_fx.draw_circle(Vector2.ZERO, STAMP_RADIUS * 0.7, Color(0.75, 0.08, 0.1, 0.35 * a))
		_fx.draw_arc(Vector2.ZERO, STAMP_RADIUS * 0.7, 0, TAU, 36, Color(0.85, 0.1, 0.12, 0.8 * a), 3.0)
		_fx.draw_set_transform(m["pos"], 0.0, Vector2.ONE)
		_fx.draw_string(f, Vector2(-20, 6), "반려", HORIZONTAL_ALIGNMENT_CENTER, 40, 14, Color(0.9, 0.12, 0.14, 0.9 * a))
	if state == "stamp_warn":
		var w := 0.3 + 0.2 * sin(_st * 16.0)
		_fx.draw_set_transform(_spot, 0.0, Vector2(1.0, 0.6))
		_fx.draw_circle(Vector2.ZERO, STAMP_RADIUS, Color(0.9, 0.2, 0.2, w * 0.35))
		_fx.draw_arc(Vector2.ZERO, STAMP_RADIUS, 0, TAU, 36, Color(1, 0.3, 0.3, w + 0.3), 2.0)
	# 서류 방패: 몸 둘레를 도는 종이 겹
	_fx.draw_set_transform(global_position + Vector2(0, -90), 0.0, Vector2.ONE)
	if layers > 0 and state not in ["sleep", "dying", "gone"]:
		for k in layers * 4:
			var ang := _t * (1.2 + 0.3 * (k % layers)) + k * TAU / float(layers * 4)
			var r := 78.0 + 10.0 * (k % layers)
			var p := Vector2(cos(ang) * r, sin(ang) * r * 0.55)
			_fx.draw_rect(Rect2(p - Vector2(7, 9), Vector2(14, 18)), Color(0.96, 0.94, 0.86, 0.85))
			_fx.draw_rect(Rect2(p - Vector2(7, 9), Vector2(14, 18)), Color(0.75, 0.2, 0.2, 0.8), false, 1.0)
	if _break > 0.0:
		var pr := 1.0 - _break / 0.8
		for k in 10:
			var ang := k * TAU / 10.0
			var p := Vector2(cos(ang), sin(ang) * 0.6) * (80.0 + 120.0 * pr)
			_fx.draw_rect(Rect2(p - Vector2(5, 6), Vector2(10, 12)), Color(0.96, 0.94, 0.86, 1.0 - pr))
	_fx.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func take_hit(damage: int, _from: Vector2, _knock: float, _source: String = "sword") -> bool:
	if state in ["sleep", "dying", "gone"]:
		return false
	Sound.play("hit", -2.0, 0.12, global_position)
	if layers > 0:
		_flash = max(_flash, 0.03)
		if _shield_said <= 0.0:
			_shield_said = 2.5
			used.emit("shield")
		return true
	hp -= damage
	_flash = max(_flash, 0.06)
	if not _half_said and hp <= MAX_HP / 2:
		_half_said = true
		half.emit()
	if hp <= 0:
		hp = 0
		_enter("dying")
	return true


func _enter(s: String) -> void:
	state = s
	Sound.play(SFX.get(s, ""), 0.0, 0.05, global_position)
	if s in ["dying", "gone", "stopped"]:
		Sound.boss(false)
	_st = 0.0


func _step(v: Vector2) -> void:
	var n := position + v
	if not can_walk.is_valid() or can_walk.call(n):
		position = n
	elif can_walk.call(position + Vector2(v.x, 0)):
		position.x += v.x
	elif can_walk.call(position + Vector2(0, v.y)):
		position.y += v.y


func _show(tex: Texture2D, row: int, col: int) -> void:
	_sprite.texture = tex
	_sprite.region_rect = Rect2(col * F, row * F, F, F)
