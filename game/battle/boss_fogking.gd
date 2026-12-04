extends Node2D

const Sound := preload("res://core/sound.gd")
const SFX := {"fog": "fog_spread", "roar": "fog_spread", "orb": "fx_blink", "hidden": "fog_spread", "dying": "fog_spread"}   ## 상태에 들어갈 때 내는 소리
## 안개 마왕 뭉게 (5-5). 단계마다 수법이 바뀌어 일곱 동료의 상성을 모두 쓴다(쉬는 동료도 불러야 한다).
##   1단계(체력 100–75%) 안개 방패: 칼이 거의 안 든다 → 철수의 내리치기 세 번
##   2단계(75–50%) 안개 속으로 숨기 → 나나의 찾아내기 / 어둠 구슬(던짐) → 돌쇠의 막아서기
##   3단계(50–25%) 고함 → 루루의 응원 / 독안개 → 미나리의 해독약
##   4단계(25–0%) 분신 셋: 분신이 남아 있는 동안 본체는 거의 안 맞는다 → 봉구의 화살·꾸벅의 화염구가 한 방에 지운다

signal defeated(kind: String)
signal missed(m: Node2D)
signal half
signal used(what: String)          ## "shield" "crack" "hide" "out" "orb" "roar" "fog" "clones" "phase"
signal throw_ball(from: Vector2, to: Vector2, damage: int, size: float, ice: bool)

const F := 224
const MAX_HP := 3600
const DAMAGE := 34
const ROAR_RADIUS := 230.0
const FOG_RADIUS := 110.0

var kind := "fogking"
var hp := MAX_HP
var max_hp := MAX_HP
var radius := 66.0
var shield := true                 ## 1단계 안개 방패
var target: Node2D
var can_walk: Callable
var summon: Callable
var state := "sleep"
var phase := 1
var clones: Array = []             ## 4단계 분신(살아 있는 동안 본체가 거의 안 맞음)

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
var _smash := 0
var _ring := 0.0
var _fog_at := Vector2.ZERO
var _half_said := false


func setup(at: Vector2) -> void:
	position = at
	_a = load("res://art/monster/fogking_01.png")
	_b = load("res://art/monster/fogking_02.png")
	_c = load("res://art/monster/fogking_03.png")
	_sprite = Sprite2D.new()
	_sprite.centered = false
	_sprite.region_enabled = true
	_sprite.offset = Vector2(-F / 2.0, -(F - 20))
	add_child(_sprite)
	_fx = Node2D.new()
	_fx.top_level = true
	_fx.z_as_relative = false
	_fx.z_index = -5
	_fx.draw.connect(_draw_fx)
	add_child(_fx)
	_show(_a, 0, 0)


func display_name() -> String:
	return "안개 마왕 뭉게"


func note() -> String:
	match state:
		"hidden": return "안개 속으로 숨었다! 나나의 찾아내기"
		"orb_warn": return "어둠 구슬! 돌쇠의 막아서기"
		"roar_warn": return "고함이 온다! 루루의 응원"
		"fog_warn": return "독안개! 비키거나 미나리의 해독약"
	if shield:
		return "안개 방패 · 철수의 내리치기 (%d/3)" % _smash
	if phase == 4 and _alive_clones() > 0:
		return "분신 %d · 봉구의 화살이나 꾸벅의 화염구" % _alive_clones()
	return "%d단계 · 쉬는 동료도 4–7 키로 부를 수 있다" % phase


func wake() -> void:
	if state == "sleep":
		Sound.play("boss_appear")
		Sound.boss(true)
		_enter("idle")
		used.emit("shield")


func airborne() -> bool:
	return false


func ground(_sec: float) -> void:
	pass


func stun(sec: float) -> void:
	if state == "idle":
		_next = max(_next, sec)


func drag_out() -> bool:
	if state != "hidden":
		return false
	_enter("out")
	used.emit("out")
	return true


func _alive_clones() -> int:
	clones = clones.filter(func(m: Variant) -> bool: return is_instance_valid(m) and m.state != "dying")
	return clones.size()


func _process(delta: float) -> void:
	_st += delta
	_t += delta
	_flash = max(0.0, _flash - delta)
	_ring = max(0.0, _ring - delta)
	var a := 0.18 if state == "hidden" else 1.0
	_sprite.modulate = Color(2.5, 2.5, 2.5) if _flash > 0.0 else Color(1, 1, 1, a)
	_sprite.position = Vector2(0, sin(_t * 1.6) * 4.0)
	_fx.queue_redraw()
	var to := Vector2.ZERO
	if target and target.state != "dead":
		to = target.global_position - global_position
	var want := clampi(1 + int((1.0 - float(hp) / MAX_HP) * 4.0), 1, 4)
	if want != phase and state == "idle":
		phase = want
		shield = false
		used.emit("phase")
	match state:
		"sleep":
			_show(_a, 0, int(_t * 1.5) % 3)
		"idle":
			if shield:
				_show(_a, 1, 1 + int(_t * 2.0) % 2)
			else:
				_show(_a, 0, int(_t * 2.0) % 3)
			if to.length() > 170.0:
				_step(to.normalized() * 20.0 * delta)
			_next -= delta
			if _next <= 0.0 and to != Vector2.ZERO:
				var pick := ""
				match phase:
					1: pick = "orb_warn"
					2: pick = ["hide", "orb_warn", "orb_warn"][_turn % 3]
					3: pick = ["roar_warn", "fog_warn"][_turn % 2]
					4: pick = ["clone_warn", "roar_warn", "orb_warn"][_turn % 3] if _alive_clones() == 0 else ["orb_warn", "roar_warn"][_turn % 2]
				_turn += 1
				if pick == "hide":
					used.emit("hide")
				_enter(pick)
		"hide", "hidden":
			# 안개 속: 거의 안 보이고 칼이 안 닿는다. 한참 지나면 스스로 나와 구슬을 던진다
			_show(_a, 2, min(2, int(_st * 3.0)))
			if state == "hide" and _st >= 0.8:
				_enter("hidden")
			elif state == "hidden" and _st >= 7.0:
				_enter("orb_warn")
		"out":
			_show(_a, 2, 0)
			if _st >= 3.0:
				_next = 1.0
				_enter("idle")
		"orb_warn":
			_show(_b, 0, 0)
			if _st >= 0.9:
				throw_ball.emit(global_position + Vector2(0, -150), target.global_position, DAMAGE, 14.0, false)
				used.emit("orb")
				_enter("orb")
		"orb":
			_show(_b, 0, 1 if _st < 0.3 else 2)
			if _st >= 0.7:
				_next = 1.4
				_enter("idle")
		"roar_warn":
			_show(_b, 1, 0)
			if _st >= 1.1:
				_enter("roar")
				_ring = 0.6
				used.emit("roar")
				if to != Vector2.ZERO and to.length() < ROAR_RADIUS and target.cheer <= 0.0:
					target.hurt(DAMAGE / 3, global_position)
					target.add_fear(2.2)
		"roar":
			_show(_b, 1, 1 if _st < 0.5 else 2)
			if _st >= 1.0:
				_next = 1.4
				_enter("idle")
		"fog_warn":
			if _st < 0.05:
				_fog_at = target.global_position
			_show(_b, 2, 0 if _st < 0.5 else 1)
			if _st >= 1.2:
				used.emit("fog")
				_ring = 0.6
				if target.global_position.distance_to(_fog_at) < FOG_RADIUS:
					target.add_poison(9.0)
					target.hurt(DAMAGE / 3, _fog_at)
				_enter("fog")
		"fog":
			_show(_b, 2, 2)
			if _st >= 0.8:
				_next = 1.4
				_enter("idle")
		"clone_warn":
			_show(_c, 0, 0 if _st < 0.5 else 1)
			if _st >= 1.0:
				_show(_c, 0, 2)
				if summon.is_valid():
					for k in 3:
						var m: Node2D = summon.call("fogclone", global_position + Vector2.from_angle(TAU * k / 3.0) * 110.0)
						clones.append(m)
				used.emit("clones")
				_next = 2.0
				_enter("idle")
		"dying":
			_show(_c, 1, 0 if _st < 0.7 else 1)
			if _st >= 1.6:
				_enter("gone")
				defeated.emit(kind)
		"gone":
			_show(_c, 1, 1)
		"pose":
			pass


## 컷신에서 판 3의 칸을 보인다(5-6 종이를 내미는 모습 등)
func pose(row: int, col: int) -> void:
	_enter("pose")
	_show(_c, row, col)


func _draw_fx() -> void:
	if state == "fog_warn":
		_fx.draw_set_transform(_fog_at, 0.0, Vector2(1.0, 0.6))
		_fx.draw_circle(Vector2.ZERO, FOG_RADIUS, Color(0.5, 0.75, 0.4, 0.25 + 0.15 * sin(_st * 12.0)))
		_fx.draw_arc(Vector2.ZERO, FOG_RADIUS, 0, TAU, 40, Color(0.6, 0.9, 0.4, 0.7), 2.0)
		_fx.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if state == "roar_warn":
		_fx.draw_set_transform(global_position, 0.0, Vector2(1.0, 0.6))
		_fx.draw_arc(Vector2.ZERO, ROAR_RADIUS, 0, TAU, 48, Color(1, 1, 1, 0.4 + 0.2 * sin(_st * 14.0)), 2.0)
		_fx.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if _ring > 0.0:
		var pr := 1.0 - _ring / 0.6
		var at := _fog_at if state == "fog" else global_position
		var r := (FOG_RADIUS if state == "fog" else ROAR_RADIUS) * (0.3 + 0.8 * pr)
		_fx.draw_set_transform(at, 0.0, Vector2(1.0, 0.6))
		_fx.draw_arc(Vector2.ZERO, r, 0, TAU, 48, Color(0.7, 0.95, 0.6, 0.8 * (1.0 - pr)) if state == "fog" else Color(1, 1, 1, 0.8 * (1.0 - pr)), 3.0)
		_fx.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func take_hit(damage: int, _from: Vector2, _knock: float, source: String = "sword") -> bool:
	if state in ["sleep", "dying", "gone", "hide", "hidden", "pose"]:
		return false
	Sound.play("hit", -2.0, 0.12, global_position)
	if shield and source == "smash":
		_smash += 1
		_flash = 0.12
		if _smash >= 3:
			shield = false
			used.emit("crack")
	if shield:
		damage = max(1, int(damage * 0.2))
	elif phase == 4 and _alive_clones() > 0:
		damage = max(1, int(damage * 0.3))       # 분신이 막아 준다
	if state == "out":
		damage = int(damage * 1.4)
	hp -= damage
	_flash = max(_flash, 0.06)
	if not _half_said and hp <= MAX_HP / 2:
		_half_said = true
		half.emit()
	if hp <= 0:
		hp = 0
		for m: Variant in clones:
			if is_instance_valid(m):
				m.take_hit(9999, m.global_position, 0.0, "fire")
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
