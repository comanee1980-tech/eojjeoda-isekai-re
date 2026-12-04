extends Node2D

const Sound := preload("res://core/sound.gd")
const SFX := {"slam": "fx_quake", "throw": "miss", "frost": "fx_stun", "dying": "fx_quake"}   ## 상태에 들어갈 때 내는 소리
## 얼음 골렘 꽁꽁이 (4-4). 얼음 동굴의 문지기.
## 서리 갑옷을 두르고 있어서 칼이 거의 안 든다 → 철수의 내리치기 세 번에 갑옷이 깨진다. 한참 뒤 다시 두른다.
## 얼음덩이를 들어 올려 던진다(떨어질 자리가 붉게 보임) → 돌쇠가 막아서면 받아 낸다. 돌쇠가 막는 동안 철수가 갑옷을 깨는 싸움.
## 두 주먹으로 땅을 내리찍으면 얼음 균열이 퍼진다(붉은 원 예고를 보고 구르기).

signal defeated(kind: String)
signal missed(m: Node2D)
signal half
signal used(what: String)          ## "throw" 얼음덩이 · "crack" 갑옷 깨짐 · "frost" 갑옷 다시 두름 · "slam" 내리찍기
signal throw_ball(from: Vector2, to: Vector2, damage: int, size: float, ice: bool)

const F := 224
const MAX_HP := 2200
const DAMAGE := 30
const SLAM_RADIUS := 110.0
const REFROST := 14.0              ## 갑옷이 깨지고 다시 두를 때까지

var kind := "golem"
var hp := MAX_HP
var max_hp := MAX_HP
var radius := 56.0
var shield := true                 ## 서리 갑옷
var target: Node2D
var can_walk: Callable
var summon: Callable
var state := "sleep"               ## sleep · idle · throw_warn · throw · slam_warn · slam · frost · dying · gone

var _a: Texture2D
var _b: Texture2D
var _sprite: Sprite2D
var _fx: Node2D
var _st := 0.0
var _t := 0.0
var _flash := 0.0
var _next := 2.0
var _turn := 0
var _struck := false
var _half_said := false
var _smash := 0
var _ring := 0.0
var _bare := 0.0                   ## 갑옷이 깨진 뒤 지난 시간
var _aim := Vector2.ZERO


func setup(at: Vector2) -> void:
	position = at
	_a = load("res://art/monster/golem_01.png")
	_b = load("res://art/monster/golem_02.png")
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
	return "얼음 골렘 꽁꽁이"


func note() -> String:
	if state == "throw_warn":
		return "얼음덩이! 3번 돌쇠의 막아서기"
	if shield:
		return "서리 갑옷이 단단하다 · 철수의 내리치기로 깨자 (%d/3)" % _smash
	return "갑옷이 깨졌다! 지금 때리자"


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


func _process(delta: float) -> void:
	_st += delta
	_t += delta
	_flash = max(0.0, _flash - delta)
	_ring = max(0.0, _ring - delta)
	_sprite.modulate = Color(2.5, 2.5, 2.5) if _flash > 0.0 else (Color(0.85, 0.95, 1.25) if shield else Color.WHITE)
	_sprite.position.x = 0.0
	_fx.queue_redraw()
	var to := Vector2.ZERO
	if target and target.state != "dead":
		to = target.global_position - global_position
	if not shield and state not in ["sleep", "dying", "gone"]:
		_bare += delta
	match state:
		"sleep":
			_show(_a, 0, 0)
		"idle":
			if shield:
				_show(_a, 0, int(_t * 2.0) % 3)
			else:
				_show(_b, 0, 1)
			if to.length() > 130.0:
				_step(to.normalized() * 18.0 * delta)
			_next -= delta
			if _next <= 0.0 and to != Vector2.ZERO:
				if not shield and _bare >= REFROST:
					_enter("frost")
					used.emit("frost")
				elif _turn % 3 != 2:
					_aim = target.global_position
					_enter("throw_warn")
				else:
					_enter("slam_warn")
				_turn += 1
		"throw_warn":
			# 얼음덩이를 머리 위로 든다(예고)
			_show(_a, 1, 0)
			_sprite.position.x = sin(_st * 50.0) * 1.5
			_sprite.flip_h = _aim.x < global_position.x
			if _st >= 0.9:
				_aim = target.global_position if target else _aim     # 던지는 순간의 자리로
				_enter("throw")
				throw_ball.emit(global_position + Vector2(0, -150), _aim, DAMAGE, 13.0, true)
				used.emit("throw")
		"throw":
			_show(_a, 1, 1 if _st < 0.3 else 2)
			if _st >= 0.7:
				_sprite.flip_h = false
				_next = 1.6
				_enter("idle")
		"slam_warn":
			_show(_b, 1, 0)
			_sprite.position.x = sin(_st * 50.0) * 2.0
			if _st >= 1.0:
				_struck = false
				_enter("slam")
				used.emit("slam")
		"slam":
			_show(_b, 1, 1 if _st < 0.4 else 2)
			if not _struck:
				_struck = true
				_ring = 0.5
				if to != Vector2.ZERO and to.length() < SLAM_RADIUS + 10.0:
					target.hurt(DAMAGE, global_position)
			if _st >= 0.9:
				_next = 1.8
				_enter("idle")
		"frost":
			# 서리 갑옷을 다시 두른다
			_show(_a, 2, min(2, int(_st * 2.5)))
			if _st >= 1.2:
				shield = true
				_smash = 0
				_bare = 0.0
				_next = 1.2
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
		_fx.draw_set_transform(c, 0.0, Vector2(1.0, 0.6))
		_fx.draw_circle(Vector2.ZERO, SLAM_RADIUS, Color(0.9, 0.3, 0.2, a * 0.35))
		_fx.draw_arc(Vector2.ZERO, SLAM_RADIUS, 0, TAU, 40, Color(1, 0.4, 0.3, a + 0.3), 2.0)
		_fx.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if _ring > 0.0:
		var pr := 1.0 - _ring / 0.5
		_fx.draw_set_transform(c, 0.0, Vector2(1.0, 0.6))
		_fx.draw_arc(Vector2.ZERO, SLAM_RADIUS * (0.3 + 0.8 * pr), 0, TAU, 40, Color(0.7, 0.9, 1.0, 0.8 * (1.0 - pr)), 4.0)
		_fx.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## 맞는다. source "smash"(철수의 내리치기)가 서리 갑옷을 깬다.
func take_hit(damage: int, _from: Vector2, _knock: float, source: String = "sword") -> bool:
	if state in ["sleep", "dying", "gone"]:
		return false
	Sound.play("hit", -2.0, 0.12, global_position)
	if shield and source == "smash":
		_smash += 1
		_flash = 0.12
		if _smash >= 3:
			shield = false
			_bare = 0.0
			used.emit("crack")
	if shield:
		damage = max(1, int(damage * 0.25))      # 서리 갑옷: 거의 안 들어간다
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
