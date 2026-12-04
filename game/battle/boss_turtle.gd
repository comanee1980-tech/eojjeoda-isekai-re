extends Node2D

const Sound := preload("res://core/sound.gd")
const SFX := {"sink": "turtle_dig", "out": "turtle_dig", "charge": "swing", "slam": "fx_quake", "dying": "die_beast"}   ## 상태에 들어갈 때 내는 소리
## 모래거북 대왕 (3-5). 샘 구멍을 깔고 엎드려 있다.
## 불리하면 모래 속으로 숨는다(칼이 안 닿음) → 나나(찾아내기)가 끌어낸다. 끌려 나오면 뒤집혀 어지러워한다.
## 등딱지가 단단해서 칼은 덜 들어간다 → 철수의 내리치기가 등딱지를 깬다(깨진 뒤엔 잘 들어간다).
## 일어서서 쿵 내리찍으면 모래 충격파가 퍼진다(붉은 원 예고를 보고 구르기).

signal defeated(kind: String)
signal missed(m: Node2D)
signal half
signal used(what: String)          ## "sink" 숨음 · "out" 끌려 나옴 · "slam" 내리찍기 · "crack" 등딱지 깨짐

const F := 224
const MAX_HP := 1700
const DAMAGE := 26
const SLAM_RADIUS := 120.0

var kind := "turtle"
var hp := MAX_HP
var max_hp := MAX_HP
var radius := 62.0
var shield := true                 ## 등딱지(깨지기 전)
var target: Node2D
var can_walk: Callable
var summon: Callable
var state := "sleep"               ## sleep · idle · slam_warn · slam · charge_warn · charge · sink · buried · out · dying · gone

var _a: Texture2D
var _b: Texture2D
var _sprite: Sprite2D
var _fx: Node2D
var _st := 0.0
var _t := 0.0
var _flash := 0.0
var _next := 2.5
var _turn := 0
var _dir := Vector2.DOWN
var _struck := false
var _half_said := false
var _smash := 0                    ## 철수의 내리치기 맞은 수
var _ring := 0.0
var _taken := 0                    ## 숨기 전까지 받은 피해


func setup(at: Vector2) -> void:
	position = at
	_a = load("res://art/monster/turtle_01.png")
	_b = load("res://art/monster/turtle_02.png")
	_sprite = Sprite2D.new()
	_sprite.centered = false
	_sprite.region_enabled = true
	_sprite.offset = Vector2(-F / 2.0, -(F - 24))
	add_child(_sprite)
	_fx = Node2D.new()
	_fx.top_level = true
	_fx.z_as_relative = false
	_fx.z_index = -5
	_fx.draw.connect(_draw_fx)
	add_child(_fx)
	_show(_a, 0, 0)


func display_name() -> String:
	return "모래거북 대왕"


func note() -> String:
	if state in ["sink", "buried"]:
		return "모래 속으로 숨었다! 나나의 찾아내기로 끌어내자"
	if shield:
		return "등딱지가 단단하다 · 1번 철수의 내리치기로 깨자 (%d/3)" % _smash
	return "등딱지가 깨졌다! 지금 때리자"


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
	if state in ["idle"]:
		_next = max(_next, sec)


func drag_out() -> bool:
	if state not in ["sink", "buried"]:
		return false
	_enter("out")
	used.emit("out")
	return true


func _process(delta: float) -> void:
	_st += delta
	_t += delta
	_flash = max(0.0, _flash - delta)
	_ring = max(0.0, _ring - delta)
	_sprite.modulate = Color(2.5, 2.5, 2.5) if _flash > 0.0 else Color.WHITE
	_sprite.position.x = 0.0
	_fx.queue_redraw()
	var to := Vector2.ZERO
	if target and target.state != "dead":
		to = target.global_position - global_position
	match state:
		"sleep":
			_show(_a, 0, int(_t * 1.5) % 3)
		"idle":
			_show(_a, 0, int(_t * 2.0) % 3)
			if to.length() > 100.0:
				_step(to.normalized() * 20.0 * delta)
			_next -= delta
			if _next <= 0.0 and to != Vector2.ZERO:
				if _taken >= 260:
					_taken = 0
					_enter("sink")
					used.emit("sink")
				elif _turn % 2 == 0:
					_enter("slam_warn")
				else:
					_dir = to.normalized()
					_enter("charge_warn")
				_turn += 1
		"slam_warn":
			_show(_b, 0, 0)
			_sprite.position.x = sin(_st * 50.0) * 2.0
			if _st >= 1.0:
				_struck = false
				_enter("slam")
				used.emit("slam")
		"slam":
			_show(_b, 0, 1 if _st < 0.4 else 2)
			if not _struck:
				_struck = true
				_ring = 0.5
				if to != Vector2.ZERO and to.length() < SLAM_RADIUS + 10.0:
					target.hurt(DAMAGE, global_position)
			if _st >= 1.0:
				_next = 2.2
				_enter("idle")
		"charge_warn":
			_show(_b, 1, 0)
			_sprite.flip_h = _dir.x < 0
			_sprite.position.x = sin(_st * 50.0) * 2.0
			if _st >= 0.8:
				_struck = false
				_enter("charge")
		"charge":
			_show(_b, 1, 2)
			_sprite.flip_h = _dir.x < 0
			_step(_dir * 220.0 * delta)
			if not _struck and to != Vector2.ZERO and to.length() < radius + 10.0:
				_struck = true
				target.hurt(DAMAGE, global_position)
			if _st >= 0.8:
				_sprite.flip_h = false
				_next = 2.0
				_enter("idle")
		"sink":
			_show(_a, 1, min(2, int(_st * 3.0)))
			if _st >= 1.0:
				_enter("buried")
		"buried":
			# 모래 속: 등딱지 꼭대기만 보인다. 칼이 안 닿고, 가끔 땅이 울린다
			_show(_a, 1, 2)
			if _st >= 3.5:
				_st = 0.0
				_ring = 0.5
				if to.length() < SLAM_RADIUS:
					target.hurt(DAMAGE / 2, global_position)
		"out":
			# 끌려 나와 뒤집혔다. 어지러울 때 잘 들어간다
			_show(_a, 2, 0 if _st < 0.4 else (1 if _st < 1.0 else 2))
			if _st >= 5.0:
				_next = 1.5
				_enter("idle")
		"dying":
			_show(_b, 2, 0 if _st < 0.6 else 1)
			if _st >= 1.6:
				_enter("gone")
				defeated.emit(kind)
		"gone":
			_show(_b, 2, 2)


func _draw_fx() -> void:
	var c := global_position
	if state == "slam_warn":
		var a := 0.3 + 0.2 * sin(_st * 14.0)
		_fx.draw_circle(c, SLAM_RADIUS, Color(0.9, 0.3, 0.2, a * 0.35))
		_fx.draw_arc(c, SLAM_RADIUS, 0, TAU, 40, Color(1, 0.4, 0.3, a + 0.3), 2.0)
	if state == "buried":
		_fx.draw_arc(c, 70.0 + sin(_t * 3.0) * 4.0, 0, TAU, 32, Color(1, 0.85, 0.4, 0.35), 2.0)
	if _ring > 0.0:
		var pr := 1.0 - _ring / 0.5
		_fx.draw_arc(c, SLAM_RADIUS * (0.3 + 0.8 * pr), 0, TAU, 40, Color(1, 0.9, 0.6, 0.7 * (1.0 - pr)), 4.0)


## 맞는다. source "smash"(철수의 내리치기)가 등딱지를 깬다.
func take_hit(damage: int, _from: Vector2, _knock: float, source: String = "sword") -> bool:
	if state in ["sleep", "dying", "gone", "sink", "buried"]:
		return false
	Sound.play("hit", -2.0, 0.12, global_position)
	if shield and source == "smash":
		_smash += 1
		_flash = 0.12
		if _smash >= 3:
			shield = false
			used.emit("crack")
	if shield and state != "out":
		damage = max(1, int(damage * 0.35))      # 등딱지: 거의 안 들어간다
	if state == "out":
		damage = int(damage * 1.5)
	hp -= damage
	_taken += damage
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
