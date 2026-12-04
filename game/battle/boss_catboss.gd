extends Node2D

const Sound := preload("res://core/sound.gd")
const SFX := {"yowl": "fx_stun", "pounce": "swing", "hiding": "door_close", "out": "door_open", "dying": "die_beast"}   ## 상태에 들어갈 때 내는 소리
## 냥라오 (3-4, 모래 유적). 관 여럿 가운데 하나에 숨는다 → 나나(찾아내기)가 어느 관인지 찾아 끌어낸다.
## 숨어 있는 동안은 칼이 닿지 않고, 저주 울음을 운다(움찔) → 루루(응원)로 막는다.
## 끌려 나오면 잠깐 어지러워하고, 그동안 때린다. 조금 뒤 다시 다른 관으로 숨는다.

signal defeated(kind: String)
signal missed(m: Node2D)
signal half
signal used(what: String)          ## "yowl" 울음 · "hide" 숨음 · "out" 끌려 나옴

const F := 224
const MAX_HP := 1100
const DAMAGE := 22

var kind := "catboss"
var hp := MAX_HP
var max_hp := MAX_HP
var radius := 46.0
var shield := false
var target: Node2D
var can_walk: Callable
var summon: Callable
var state := "sleep"               ## sleep · idle · warn · pounce · yowl_warn · yowl · hiding · out · dying · gone
var coffins: Array = []            ## 관 자리들(구역 자료)
var _in := -1                      ## 지금 숨은 관 번호(-1이면 밖)

var _a: Texture2D
var _b: Texture2D
var _sprite: Sprite2D
var _fx: Node2D
var _st := 0.0
var _t := 0.0
var _flash := 0.0
var _next := 2.0
var _hits := 0                     ## 숨기 전까지 맞은 횟수
var _dir := Vector2.DOWN
var _struck := false
var _half_said := false
var _ring := 0.0


func setup(at: Vector2) -> void:
	position = at
	_a = load("res://art/monster/catboss_01.png")
	_b = load("res://art/monster/catboss_02.png")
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
	return "냥라오"


func note() -> String:
	if state == "hiding":
		return "관 속에 숨었다! 3번 나나의 찾아내기로 끌어내자"
	return "저주 울음 → 루루의 응원 · 관에 숨으면 → 나나"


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
	if state in ["idle", "out"]:
		_next = max(_next, sec)


## 나나가 찾아냈다: 숨은 관에서 끌어낸다. 끌어냈으면 참.
func drag_out() -> bool:
	if state != "hiding":
		return false
	position = coffins[_in] + Vector2(0, 46)
	_in = -1
	_sprite.visible = true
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
			_show(_a, 0, int(_t * 2.0) % 3)
		"idle":
			_show(_a, 0, int(_t * 3.0) % 3)
			if to.length() > 80.0:
				_step(to.normalized() * 46.0 * delta)
			_next -= delta
			if _next <= 0.0 and to != Vector2.ZERO:
				if _hits >= 4 and not coffins.is_empty():
					_enter("hiding_go")
				elif randf() < 0.45:
					_enter("yowl_warn")
				else:
					_dir = to.normalized()
					_enter("warn")
		"warn":
			_show(_b, 1, 0)
			_sprite.position.x = sin(_st * 50.0) * 2.0
			_sprite.flip_h = _dir.x < 0
			if _st >= 0.6:
				_struck = false
				_enter("pounce")
		"pounce":
			_show(_b, 1, 2 if _st < 0.3 else 1)
			_step(_dir * 280.0 * delta)
			if not _struck and to != Vector2.ZERO and to.length() < radius + 10.0:
				_struck = true
				target.hurt(DAMAGE, global_position)
			if _st >= 0.5:
				_sprite.flip_h = false
				_next = 1.8
				_enter("idle")
		"yowl_warn":
			_show(_a, 1, 0)
			_sprite.position.x = sin(_st * 40.0) * 1.5
			if _st >= 0.8:
				_struck = false
				_enter("yowl")
				used.emit("yowl")
		"yowl":
			_show(_a, 1, 1 if _st < 0.5 else 2)
			if not _struck:
				_struck = true
				_ring = 0.6
				if to != Vector2.ZERO and to.length() < 320.0 and target.add_fear(2.6):
					target.hurt(8, global_position)
			if _st >= 0.9:
				_next = 1.6
				_enter("idle")
		"hiding_go":
			# 아무 관으로 뛰어든다
			_show(_a, 2, 0)
			if _st >= 0.5:
				_in = randi() % coffins.size()
				position = coffins[_in]
				_sprite.visible = false
				_hits = 0
				_next = 3.2
				_enter("hiding")
				used.emit("hide")
		"hiding":
			# 관 속: 칼이 안 닿는다. 가끔 관 속에서 저주 울음
			_next -= delta
			if _next <= 0.0:
				_next = 4.0
				_ring = 0.6
				used.emit("yowl")
				if to.length() < 360.0 and target.add_fear(2.4):
					target.hurt(6, global_position)
		"out":
			# 끌려 나와 어지러워한다. 때릴 때다
			_show(_b, 0, 0 if _st < 0.5 else 1)
			if _st >= 4.0:
				_next = 1.0
				_enter("idle")
		"hit":
			_show(_b, 0, 2)
			if _st >= 0.2:
				_enter("idle")
		"dying":
			_sprite.visible = true
			_show(_b, 2, 0 if _st < 0.6 else 1)
			if _st >= 1.4:
				_enter("gone")
				defeated.emit(kind)
		"gone":
			_show(_b, 2, 2)


## 관 표시(숨은 동안 관이 모두 희미하게 빛난다)와 울음 고리
func _draw_fx() -> void:
	if state == "hiding":
		for k in coffins.size():
			var p: Vector2 = coffins[k]
			var a := 0.18 + 0.12 * sin(_t * 4.0 + k)
			_fx.draw_arc(p, 30.0, 0, TAU, 24, Color(0.4, 1.0, 0.6, a), 2.0)
	if _ring > 0.0:
		var c: Vector2 = coffins[_in] if state == "hiding" and _in >= 0 else global_position + Vector2(0, -40)
		var pr := 1.0 - _ring / 0.6
		for i in 3:
			_fx.draw_arc(c, 300.0 * (0.3 + 0.7 * pr) - i * 18.0, 0, TAU, 48, Color(0.4, 1, 0.5, 0.5 * (1.0 - pr)), 3.0)


func take_hit(damage: int, _from: Vector2, _knock: float, _source: String = "sword") -> bool:
	if state in ["sleep", "dying", "gone", "hiding", "hiding_go"]:
		return false
	Sound.play("hit", -2.0, 0.12, global_position)
	if state == "out":
		damage = int(damage * 1.5)        # 어지러울 때 더 아프다
	hp -= damage
	_flash = 0.08
	_hits += 1
	if not _half_said and hp <= MAX_HP / 2:
		_half_said = true
		half.emit()
	if hp <= 0:
		hp = 0
		_enter("dying")
		return true
	if state == "idle" and damage >= 20:
		_enter("hit")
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
