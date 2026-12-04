extends Node2D

const Sound := preload("res://core/sound.gd")
const SFX := {"charge": "thrust", "slash": "spin_slash", "recite": "paper_flip", "dying": "paper_collapse"}   ## 상태에 들어갈 때 내는 소리
## 근위대장 격식 (10-4). 루루의 방.
## 가문 방패: 방패를 든 쪽(앞)에서 친 것은 막힌다. 옆(위·아래)이나 뒤에서 쳐야 들어간다.
## 방패 돌진: 숨을 고른 뒤 한쪽으로 내달린다. 돌쇠가 같이 싸우면 world가 받아 내게 한다(stop_charge) → 자세를 고치는 동안 방패가 내려간다.
## 예법 낭독: 일행을 굳힌다(world가 주인공 움찔·동료 멈춤). 루루가 방 안에서 응원해 푼다.
## 가까이 붙으면 의장용 칼로 벤다.

signal defeated(kind: String)
signal missed(m: Node2D)
signal half
signal used(what: String)          ## "charge" 돌진 시작 · "stopped" 받아 냄 · "slam" 돌진에 맞음 · "recite" 낭독 · "block" 방패에 막힘
signal throw_ball(from: Vector2, to: Vector2, damage: int, size: float, ice: bool)

const F := 224
const MAX_HP := 4200
const DAMAGE := 40
const CHARGE_DAMAGE := 58
const CHARGE_SPEED := 430.0

var kind := "gyeoksik"
var hp := MAX_HP
var max_hp := MAX_HP
var radius := 56.0
var target: Node2D
var can_walk: Callable
var summon: Callable
var state := "sleep"               ## sleep · idle · charge_warn · charge · stopped · recite_warn · recite · slash_warn · slash · hit · dying · gone
var face := 1.0                    ## 옆을 볼 때 방패가 향한 쪽(1 오른쪽, -1 왼쪽)
var look := Vector2.RIGHT          ## 보는 쪽(오른·왼·아래·위). 방패는 이쪽을 막는다
var helped := false                ## 쓰러진 뒤 돌쇠가 일으켜 세웠다

var _a: Texture2D
var _b: Texture2D
var _c: Texture2D
var _d: Texture2D                  ## 앞·뒷모습 판(없으면 옆모습만)
var _e: Texture2D                  ## 뒷모습 공격·앞모습 보탬 판(없으면 판4로 대신)
var _sprite: Sprite2D
var _fx: Node2D
var _st := 0.0
var _t := 0.0
var _flash := 0.0
var _next := 2.0
var _turn := 0
var _half_said := false
var _dir := Vector2.RIGHT
var _hit_this := false
var _block_said := 0.0


func setup(at: Vector2) -> void:
	position = at
	_a = load("res://art/gyeoksik/gyeoksik_01.png")
	_b = load("res://art/gyeoksik/gyeoksik_02.png")
	_c = load("res://art/gyeoksik/gyeoksik_03.png")
	_d = load("res://art/gyeoksik/gyeoksik_04.png") if ResourceLoader.exists("res://art/gyeoksik/gyeoksik_04.png") else null
	_e = load("res://art/gyeoksik/gyeoksik_05.png") if _d != null and ResourceLoader.exists("res://art/gyeoksik/gyeoksik_05.png") else null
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
	return "근위대장 격식"


func note() -> String:
	if state == "stopped":
		return "자세를 고치는 중 · 지금이다!"
	return "가문 방패는 보는 쪽을 막는다 · 옆이나 뒤에서 치자"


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


## 돌쇠가 방패로 돌진을 받아 냈다: 한동안 자세를 고친다(방패가 내려감)
func stop_charge() -> void:
	if state != "charge":
		return
	used.emit("stopped")
	_enter("stopped")


func _process(delta: float) -> void:
	_st += delta
	_t += delta
	_flash = max(0.0, _flash - delta)
	_block_said = max(0.0, _block_said - delta)
	_sprite.modulate = Color(2.5, 2.5, 2.5) if _flash > 0.0 else Color.WHITE
	_sprite.position = Vector2.ZERO
	_sprite.flip_h = face < 0.0
	_fx.queue_redraw()
	var to := Vector2.ZERO
	if target and target.state != "dead":
		to = target.global_position - global_position
	match state:
		"sleep":
			_show(_a, 0, 0)
		"idle":
			_face_to(to)
			if hp <= MAX_HP / 2:
				_show(_b, 2, int(_t * 2.0) % 2)
			else:
				_show(_a, 0, int(_t * 3.0) % 3)
			if to.length() > 170.0:
				_step(to.normalized() * 34.0 * delta)
			_next -= delta
			if _next <= 0.0 and to != Vector2.ZERO:
				var k := _turn % 3          # 셋째 차례는 늘 낭독, 나머지는 가까우면 베기·멀면 돌진
				_turn += 1
				if k == 2:
					_enter("recite_warn")
				elif to.length() < 115.0:
					_enter("slash_warn")
				else:
					_dir = to.normalized()
					_face_to(to)
					_enter("charge_warn")
		"charge_warn":
			_show(_a, 1, 0)
			_sprite.position.x = sin(_st * 50.0) * 2.0
			if _st >= 0.8:
				_hit_this = false
				used.emit("charge")
				_enter("charge")
		"charge":
			_show(_a, 1, 1)
			var before := position
			_step(_dir * CHARGE_SPEED * delta)
			if not _hit_this and target and target.state != "dead" and target.global_position.distance_to(global_position) < 70.0:
				_hit_this = true
				target.hurt(CHARGE_DAMAGE, global_position - _dir * 40.0)
				used.emit("slam")
			if _st >= 0.7 or position.distance_to(before) < 1.0:
				_enter("charge_end")
		"charge_end":
			_show(_a, 1, 2)
			if _st >= 0.5:
				_next = 1.4
				_enter("idle")
		"stopped":
			_show(_a, 2, 2)
			_sprite.position.x = sin(_st * 30.0) * 1.5
			if _st >= 2.6:
				_next = 0.8
				_enter("idle")
		"recite_warn":
			_show(_b, 0, 0)
			if _st >= 1.0:
				used.emit("recite")
				_enter("recite")
		"recite":
			_show(_b, 0, 1 if int(_st * 4.0) % 2 == 0 else 2)
			if _st >= 1.4:
				_next = 1.6
				_enter("idle")
		"slash_warn":
			_show(_a, 2, 0)
			_sprite.position.x = sin(_st * 50.0) * 2.0
			if _st >= 0.5:
				if target and target.state != "dead" and to.length() < 135.0:
					target.hurt(DAMAGE, global_position)
				_enter("slash")
		"slash":
			_show(_a, 2, 1)
			if _st >= 0.35:
				_next = 1.3
				_enter("idle")
		"hit":
			_show(_b, 1, int(_st * 10.0) % 2)
			if _st >= 0.25:
				_enter("idle")
		"dying":
			_show(_c, 0, 0 if _st < 0.6 else (1 if _st < 1.2 else 2))
			if _st >= 1.8:
				_enter("gone")
				defeated.emit(kind)
		"gone":
			if helped:
				_show(_c, 2, 0)
			else:
				_show(_c, 0, 2)


## 방패가 앞(face 쪽)을 막는다. 돌진 뒤 자세를 고치는 동안·쓰러지는 중에는 막지 않는다
func _shielded(from: Vector2) -> bool:
	if state in ["stopped", "dying", "gone", "recite"]:
		return false
	var d := from - global_position
	if d.length() < 1.0:
		return false
	return d.normalized().dot(look) > 0.45


func _draw_fx() -> void:
	if state == "charge_warn":
		var w := 0.3 + 0.2 * sin(_st * 16.0)
		_fx.draw_set_transform(global_position, 0.0, Vector2.ONE)
		_fx.draw_line(Vector2.ZERO, _dir * CHARGE_SPEED * 0.7, Color(1.0, 0.9, 0.6, w + 0.2), 30.0)
	elif state in ["recite_warn", "recite"]:
		var r := 60.0 + _st * 160.0
		_fx.draw_set_transform(global_position + Vector2(0, -20), 0.0, Vector2(1.0, 0.6))
		_fx.draw_arc(Vector2.ZERO, r, 0, TAU, 48, Color(0.7, 0.85, 1.0, max(0.0, 0.8 - _st * 0.35)), 3.0)
	_fx.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func take_hit(damage: int, from: Vector2, _knock: float, source: String = "sword") -> bool:
	if state in ["sleep", "dying", "gone"]:
		return false
	Sound.play("hit", -2.0, 0.12, global_position)
	if _shielded(from) and source != "fire":
		_flash = max(_flash, 0.02)
		if _block_said <= 0.0:
			_block_said = 2.0
			used.emit("block")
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


## 보는 쪽을 정한다(위아래가 조금이라도 크면 앞·뒷모습). 판4가 없으면 옆만
func _face_to(to: Vector2) -> void:
	if to.length() < 8.0:
		return
	if _d != null and abs(to.y) > abs(to.x) * 1.1:
		look = Vector2.DOWN if to.y > 0.0 else Vector2.UP
	else:
		face = 1.0 if to.x >= 0.0 else -1.0
		look = Vector2(face, 0.0)


## 옆모습 칸을 위·아래를 볼 때의 칸으로 바꾼다: [판, 칸(줄, 칸)]. 바꿀 것이 없으면 빈 배열
func _front_back(tex: Texture2D, row: int, col: int) -> Array:
	var down := look.y > 0.5
	var pose := ""
	if tex == _a:
		pose = ["idle", "charge", "slash"][row]
		if row == 2 and col == 2:
			pose = "stopped"
	elif tex == _b:
		pose = ["recite", "hit", "idle"][row]
	else:
		return []                          # 쓰러짐·일어섬은 옆모습 그대로
	var e := _e != null
	match pose:
		"idle":
			return [_d, Vector2i(0, 0) if down else Vector2i(2, 0)]
		"charge":
			return [_d, Vector2i(0 if down else 2, min(col + 1, 2))]
		"slash":
			if col == 0:
				if e: return [_e, Vector2i(2, 0) if down else Vector2i(0, 0)]
				return [_d, Vector2i(0, 0) if down else Vector2i(2, 0)]
			if down: return [_d, Vector2i(1, 1)]
			return [_e, Vector2i(0, 1)] if e else [_d, Vector2i(2, 0)]
		"stopped":
			if e: return [_e, Vector2i(2, 1) if down else Vector2i(0, 2)]
			return [_d, Vector2i(0, 0) if down else Vector2i(2, 0)]
		"recite":
			if down: return [_d, Vector2i(1, 0)]
			return [_e, Vector2i(1, 0)] if e else [_d, Vector2i(2, 0)]
		"hit":
			if down: return [_d, Vector2i(1, 2)]
			return [_e, Vector2i(1, 1)] if e else [_d, Vector2i(2, 0)]
	return []


func _show(tex: Texture2D, row: int, col: int) -> void:
	if _d != null and abs(look.y) > 0.5:
		var fb := _front_back(tex, row, col)
		if not fb.is_empty():
			var rc: Vector2i = fb[1]
			_sprite.flip_h = false
			_sprite.texture = fb[0]
			_sprite.region_rect = Rect2(rc.y * F, rc.x * F, F, F)
			return
	_sprite.texture = tex
	_sprite.region_rect = Rect2(col * F, row * F, F, F)
