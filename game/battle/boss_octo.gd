extends Node2D

const Sound := preload("res://core/sound.gd")
const SFX := {"ink": "fx_poison", "slam": "fx_quake", "dying": "slime"}   ## 상태에 들어갈 때 내는 소리
## 문어 신관 먹물 (5-4). 가라앉은 신전의 큰 방.
## 세 수법을 번갈아 쓴다(세 상성이 한꺼번에 옴):
##   먹물 겁주기: 둘레가 먹물로 덮이며 움찔한다 → 루루의 응원이 있으면 안 통한다
##   물방울 분신: 물방울 슬라임을 둘 낸다(그냥 베면 갈라진다) → 꾸벅의 화염구로 증발
##   도깨비불 부르기: 떠다니는 도깨비불을 둘 부른다 → 봉구가 떨어뜨린다
## 그사이 다리로 바닥을 내리친다(붉은 원 예고를 보고 구르기).

signal defeated(kind: String)
signal missed(m: Node2D)
signal half
signal used(what: String)          ## "ink" 먹물 · "clones" 분신 · "wisps" 도깨비불 · "slam" 내리치기
signal throw_ball(from: Vector2, to: Vector2, damage: int, size: float, ice: bool)

const F := 224
const MAX_HP := 2600
const DAMAGE := 34
const SLAM_RADIUS := 110.0
const INK_RADIUS := 230.0

var kind := "octo"
var hp := MAX_HP
var max_hp := MAX_HP
var radius := 58.0
var shield := false
var target: Node2D
var can_walk: Callable
var summon: Callable
var state := "sleep"               ## sleep · idle · ink_warn · ink · clone_warn · call_warn · slam_warn · slam · dying · gone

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
var _ring := 0.0


func setup(at: Vector2) -> void:
	position = at
	_a = load("res://art/monster/octo_01.png")
	_b = load("res://art/monster/octo_02.png")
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
	return "문어 신관 먹물"


func note() -> String:
	match state:
		"ink_warn": return "먹물 겁주기! 루루의 응원"
		"clone_warn": return "물방울 분신 · 꾸벅의 화염구로 증발시키자"
		"call_warn": return "도깨비불을 부른다 · 봉구가 떨어뜨린다"
	return "먹물엔 응원, 분신엔 불, 도깨비불엔 화살"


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
	_sprite.modulate = Color(2.5, 2.5, 2.5) if _flash > 0.0 else Color.WHITE
	_sprite.position = Vector2(0, sin(_t * 2.0) * 3.0)
	_fx.queue_redraw()
	var to := Vector2.ZERO
	if target and target.state != "dead":
		to = target.global_position - global_position
	match state:
		"sleep":
			_show(_a, 0, int(_t * 1.5) % 3)
		"idle":
			_show(_a, 0, int(_t * 2.0) % 3)
			if to.length() > 150.0:
				_step(to.normalized() * 18.0 * delta)
			_next -= delta
			if _next <= 0.0 and to != Vector2.ZERO:
				_enter(["ink_warn", "clone_warn", "slam_warn", "call_warn", "slam_warn"][_turn % 5])
				_turn += 1
		"ink_warn":
			_show(_a, 1, 0)
			if _st >= 1.1:
				_enter("ink")
				_ring = 0.6
				used.emit("ink")
				if to != Vector2.ZERO and to.length() < INK_RADIUS and target.cheer <= 0.0:
					target.hurt(DAMAGE / 3, global_position)
					target.add_fear(2.0)
		"ink":
			_show(_a, 1, 1 if _st < 0.4 else 2)
			if _st >= 1.0:
				_next = 1.4
				_enter("idle")
		"clone_warn":
			_show(_a, 2, 0 if _st < 0.5 else 1)
			if _st >= 1.0:
				_show(_a, 2, 2)
				if summon.is_valid():
					for k in 2:
						summon.call("lakeslime", global_position + Vector2(-90 if k == 0 else 90, 40))
				used.emit("clones")
				_next = 1.6
				_enter("idle")
		"call_warn":
			_show(_b, 1, 0 if _st < 0.5 else 1)
			if _st >= 1.0:
				if summon.is_valid():
					for k in 2:
						summon.call("wisp", global_position + Vector2(-110 if k == 0 else 110, -30))
				used.emit("wisps")
				_next = 1.6
				_enter("idle")
		"slam_warn":
			_show(_b, 1, 0)
			_sprite.position.x = sin(_st * 50.0) * 2.0
			if _st >= 0.9:
				_struck = false
				_enter("slam")
				used.emit("slam")
		"slam":
			_show(_b, 1, 2)
			if not _struck:
				_struck = true
				_ring = 0.5
				if to != Vector2.ZERO and to.length() < SLAM_RADIUS + 10.0:
					target.hurt(DAMAGE, global_position)
			if _st >= 0.8:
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
	_fx.draw_set_transform(c, 0.0, Vector2(1.0, 0.6))
	if state == "slam_warn":
		var a := 0.3 + 0.2 * sin(_st * 14.0)
		_fx.draw_circle(Vector2.ZERO, SLAM_RADIUS, Color(0.9, 0.3, 0.2, a * 0.35))
		_fx.draw_arc(Vector2.ZERO, SLAM_RADIUS, 0, TAU, 40, Color(1, 0.4, 0.3, a + 0.3), 2.0)
	if state == "ink_warn":
		_fx.draw_arc(Vector2.ZERO, INK_RADIUS, 0, TAU, 48, Color(0.3, 0.2, 0.5, 0.5 + 0.3 * sin(_st * 12.0)), 3.0)
	if _ring > 0.0:
		var pr := 1.0 - _ring / 0.6
		var col := Color(0.15, 0.1, 0.25, 0.6 * (1.0 - pr)) if state == "ink" else Color(0.7, 0.9, 1.0, 0.8 * (1.0 - pr))
		var r := (INK_RADIUS if state == "ink" else SLAM_RADIUS) * (0.3 + 0.8 * pr)
		if state == "ink":
			_fx.draw_circle(Vector2.ZERO, r, col)
		else:
			_fx.draw_arc(Vector2.ZERO, r, 0, TAU, 40, col, 4.0)
	_fx.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func take_hit(damage: int, _from: Vector2, _knock: float, _source: String = "sword") -> bool:
	if state in ["sleep", "dying", "gone"]:
		return false
	Sound.play("hit", -2.0, 0.12, global_position)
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
