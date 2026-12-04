extends Node2D

const Sound := preload("res://core/sound.gd")
const SFX := {"bite": "staple", "bind": "fx_stun", "paper": "paper_throw", "sign": "callboard_flip", "sign_down": "callboard_flip", "dying": "paper_collapse"}   ## 상태에 들어갈 때 내는 소리
## 창구 대리 스테이플 (7-6). 민원동 끝, 승강기 앞.
## 추가 서류: 주인공 둘레에 서류 더미 셋을 쏜다(떨어지는 자리에 서 있으면 맞는다). 더미는 몬스터 "stack"으로 남고,
##   7초 안에 없애지 못하면 스테이플이 빨아들여 체력을 채운다. 꾸벅의 불이면 한 번에 탄다.
## 묶음 처리: 동료 하나를 종이 끈으로 묶는다(world가 묶고, 나나가 있으면 풀어 준다).
## 점심시간 팻말: 체력 70%·35%에서 팻말을 세우면 공격 무효. 돌쇠가 방패로 치거나, 팻말을 여러 번 치면 넘어간다.
## 가까이 붙으면 제본기 머리로 철컥 문다.

signal defeated(kind: String)
signal missed(m: Node2D)
signal half
signal used(what: String)          ## "paper" 서류 쏨 · "bind" 묶기 · "sign" 팻말 세움 · "flip" 팻말 넘어감 · "absorb" 서류 빨아들임 · "blocked" 팻말에 막힘
signal throw_ball(from: Vector2, to: Vector2, damage: int, size: float, ice: bool)

const F := 224
const MAX_HP := 3600
const DAMAGE := 42
const PAPER_DAMAGE := 30
const STACK_TIME := 7.0
const SIGN_HITS := 8

var kind := "staple"
var hp := MAX_HP
var max_hp := MAX_HP
var radius := 58.0
var target: Node2D
var can_walk: Callable
var summon: Callable
var state := "sleep"               ## sleep · idle · paper_warn · paper · bind_warn · bind · bite_warn · bite · sign · hit · dying · gone
var sign_up := false               ## 점심시간 팻말이 서 있다(공격 무효)
var sign_hits := 0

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
var _signs_done := 0               ## 세운 팻말 수(70%, 35%)
var _spots: Array = []             ## 이번에 서류가 떨어질 자리
var _stacks: Array = []            ## [{m, t}]
var _blocked_said := 0.0


func setup(at: Vector2) -> void:
	position = at
	_a = load("res://art/staple/staple_01.png")
	_b = load("res://art/staple/staple_02.png")
	_c = load("res://art/staple/staple_03.png")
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
	return "창구 대리 스테이플"


func note() -> String:
	if sign_up:
		return "점심시간 팻말 · 공격 무효 (돌쇠가 방패로 치거나 팻말을 계속 치자)"
	var n := live_stacks()
	if n > 0:
		return "추가 서류 %d묶음 · 7초 안에 없애자 (불이면 한 번에)" % n
	return "철컥 · 묶음 처리 조심"


func live_stacks() -> int:
	var n := 0
	for s: Dictionary in _stacks:
		if is_instance_valid(s["m"]) and s["m"].state != "dying":
			n += 1
	return n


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


## 팻말이 넘어간다(돌쇠의 방패, 또는 여러 번 맞아서)
func flip_sign() -> void:
	if not sign_up:
		return
	sign_up = false
	sign_hits = 0
	used.emit("flip")
	_enter("sign_down")


func _process(delta: float) -> void:
	_st += delta
	_t += delta
	_flash = max(0.0, _flash - delta)
	_blocked_said = max(0.0, _blocked_said - delta)
	_sprite.modulate = Color(2.5, 2.5, 2.5) if _flash > 0.0 else Color.WHITE
	_sprite.position = Vector2.ZERO
	_fx.queue_redraw()
	_tick_stacks(delta)
	var to := Vector2.ZERO
	if target and target.state != "dead":
		to = target.global_position - global_position
	match state:
		"sleep":
			_show(_a, 0, int(_t * 1.5) % 2)
		"idle":
			if hp <= MAX_HP / 2:
				_show(_b, 2, int(_t * 3.0) % 2)
			else:
				_show(_a, 0, int(_t * 3.0) % 3)
			if to.length() > 150.0:
				_step(to.normalized() * 26.0 * delta)
			# 체력 70%·35%에서 점심시간 팻말
			if (_signs_done == 0 and hp <= MAX_HP * 0.7) or (_signs_done == 1 and hp <= MAX_HP * 0.35):
				_signs_done += 1
				sign_up = true
				sign_hits = 0
				used.emit("sign")
				_enter("sign")
				return
			_next -= delta
			if _next <= 0.0 and to != Vector2.ZERO:
				if to.length() < 120.0:
					_enter("bite_warn")
				else:
					var k := _turn % 3
					_turn += 1
					if k == 1:
						_enter("bind_warn")
					else:
						_aim_paper()
						_enter("paper_warn")
		"paper_warn":
			_show(_a, 1, 0)
			_sprite.position.x = sin(_st * 50.0) * 2.0
			if _st >= 0.8:
				used.emit("paper")
				_enter("paper")
		"paper":
			_show(_a, 1, 1 if _st < 0.25 else 2)
			if _st >= 0.35 and not _spots.is_empty():
				for p: Vector2 in _spots:
					if target and target.state != "dead" and target.global_position.distance_to(p) < 44.0:
						target.hurt(PAPER_DAMAGE, p)
					if summon.is_valid():
						var m: Node2D = summon.call("stack", p)
						if m != null:
							_stacks.append({"m": m, "t": 0.0})
				_spots.clear()
			if _st >= 0.8:
				_next = 2.0
				_enter("idle")
		"bind_warn":
			_show(_a, 2, 0)
			_sprite.position.x = sin(_st * 50.0) * 2.0
			if _st >= 0.7:
				used.emit("bind")
				_enter("bind")
		"bind":
			_show(_a, 2, 1 if _st < 0.3 else 2)
			if _st >= 0.8:
				_next = 1.8
				_enter("idle")
		"bite_warn":
			_show(_b, 1, 2)
			_sprite.position.x = sin(_st * 50.0) * 2.0
			if _st >= 0.5:
				if target and target.state != "dead" and to.length() < 140.0:
					target.hurt(DAMAGE, global_position)
				_enter("bite")
		"bite":
			_show(_a, 0, 1)
			if _st >= 0.4:
				_next = 1.4
				_enter("idle")
		"sign":
			_show(_b, 0, 0 if _st < 0.4 else 1)
		"sign_down":
			_show(_b, 0, 2)
			if _st >= 1.0:
				_next = 1.2
				_enter("idle")
		"hit":
			_show(_b, 1, int(_st * 10.0) % 2)
			if _st >= 0.25:
				_enter("idle")
		"dying":
			_show(_c, 0, 0 if _st < 0.6 else 1)
			if _st >= 1.6:
				_enter("gone")
				for s: Dictionary in _stacks:
					if is_instance_valid(s["m"]):
						s["m"].queue_free()
				_stacks.clear()
				defeated.emit(kind)
		"gone":
			_show(_c, 0, 2)


## 남은 서류 더미: 7초가 지나면 빨아들여 체력을 채운다
func _tick_stacks(delta: float) -> void:
	var keep: Array = []
	for s: Dictionary in _stacks:
		if not is_instance_valid(s["m"]) or s["m"].state == "dying":
			continue
		s["t"] = float(s["t"]) + delta
		if float(s["t"]) >= STACK_TIME and state not in ["dying", "gone"]:
			hp = min(MAX_HP, hp + 150)
			s["m"].queue_free()
			used.emit("absorb")
			continue
		keep.append(s)
	_stacks = keep


## 주인공 둘레 세 자리(하나는 주인공 발밑)
func _aim_paper() -> void:
	_spots.clear()
	var c: Vector2 = target.global_position if target else global_position + Vector2(0, 200)
	_spots.append(c)
	for k in 2:
		var ang := randf() * TAU
		var p := c + Vector2(cos(ang), sin(ang) * 0.7) * randf_range(70.0, 130.0)
		if not can_walk.is_valid() or can_walk.call(p):
			_spots.append(p)


func _draw_fx() -> void:
	if state == "paper_warn" or (state == "paper" and not _spots.is_empty()):
		var w := 0.3 + 0.2 * sin(_st * 16.0)
		for p: Vector2 in _spots:
			_fx.draw_set_transform(p, 0.0, Vector2(1.0, 0.6))
			_fx.draw_circle(Vector2.ZERO, 44.0, Color(0.95, 0.95, 0.85, w * 0.45))
			_fx.draw_arc(Vector2.ZERO, 44.0, 0, TAU, 32, Color(0.5, 0.45, 0.35, w + 0.3), 2.0)
	# 남은 서류 더미 위에 시간이 줄어드는 고리
	for s: Dictionary in _stacks:
		if is_instance_valid(s["m"]):
			var left: float = 1.0 - float(s["t"]) / STACK_TIME
			_fx.draw_set_transform(s["m"].global_position + Vector2(0, -52), 0.0, Vector2.ONE)
			_fx.draw_arc(Vector2.ZERO, 9.0, -PI / 2.0, -PI / 2.0 + TAU * left, 24, Color(1, 0.85, 0.4, 0.9), 3.0)
	if sign_up and state not in ["dying", "gone"]:
		_fx.draw_set_transform(global_position + Vector2(0, -100), 0.0, Vector2.ONE)
		var g := 0.25 + 0.15 * sin(_t * 6.0)
		_fx.draw_circle(Vector2.ZERO, 120.0, Color(1.0, 0.85, 0.4, g * 0.3))
		_fx.draw_arc(Vector2.ZERO, 120.0, 0, TAU, 48, Color(1.0, 0.85, 0.4, g + 0.3), 2.0)
		var f: Font = load("res://core/util.gd").font()
		_fx.draw_string(f, Vector2(-60, -100), "점심시간 %d/%d" % [sign_hits, SIGN_HITS], HORIZONTAL_ALIGNMENT_CENTER, 120, 12, Color(1, 0.95, 0.7))
	_fx.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func take_hit(damage: int, _from: Vector2, _knock: float, source: String = "sword") -> bool:
	if state in ["sleep", "dying", "gone"]:
		return false
	Sound.play("hit", -2.0, 0.12, global_position)
	if sign_up:
		_flash = max(_flash, 0.03)
		sign_hits += 3 if source in ["guard", "bash"] else 1
		if _blocked_said <= 0.0:
			_blocked_said = 2.5
			used.emit("blocked")
		if sign_hits >= SIGN_HITS:
			flip_sign()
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
