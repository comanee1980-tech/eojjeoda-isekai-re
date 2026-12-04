extends Node2D

const Sound := preload("res://core/sound.gd")
const SFX := {"roar": "yeti_roar", "ball": "miss", "charge": "fx_quake", "dying": "die_beast"}   ## 상태에 들어갈 때 내는 소리
## 설인 대장 (4-6). 얼음벽 앞에서 얼음덩이를 쌓다가 일행을 쫓아내려 한다.
## 거대 눈덩이를 던진다. 일행을 맞히려는 게 아니라 "더 오지 마라"고 앞에 던진다(떨어질 자리가 크고 붉게 보임) → 돌쇠가 막아선다.
## 고함을 지르면 겁먹어 움찔한다 → 루루의 응원이 있으면 안 통한다. 고함은 사실 겁먹은 소리다.
## 자꾸 뒤(얼음벽 너머)를 돌아본다. 체력이 절반이 되면 더 자주 돌아본다(그때가 때릴 틈).

signal defeated(kind: String)
signal missed(m: Node2D)
signal half
signal used(what: String)          ## "ball" 거대 눈덩이 · "roar" 고함 · "look" 뒤를 봄 · "charge" 돌진
signal throw_ball(from: Vector2, to: Vector2, damage: int, size: float, ice: bool)

const F := 224
const MAX_HP := 2800
const DAMAGE := 38
const ROAR_RADIUS := 230.0

var kind := "yeti"
var hp := MAX_HP
var max_hp := MAX_HP
var radius := 64.0
var shield := false
var target: Node2D
var can_walk: Callable
var summon: Callable
var state := "sleep"               ## sleep · idle · ball_warn · ball · roar_warn · roar · look · charge_warn · charge · dying · gone · pose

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
var _dir := Vector2.LEFT
var _struck := false
var _half_said := false
var _ring := 0.0
var _aim := Vector2.ZERO


func setup(at: Vector2) -> void:
	position = at
	_a = load("res://art/monster/yeti_01.png")
	_b = load("res://art/monster/yeti_02.png")
	_c = load("res://art/monster/yeti_03.png")
	_sprite = Sprite2D.new()
	_sprite.centered = false
	_sprite.region_enabled = true
	_sprite.offset = Vector2(-F / 2.0, -(F - 18))
	add_child(_sprite)
	_fx = Node2D.new()
	_fx.top_level = true
	_fx.z_as_relative = false
	_fx.z_index = -5
	_fx.draw.connect(_draw_fx)
	add_child(_fx)
	_show(_a, 0, 0)


func display_name() -> String:
	return "설인 대장"


func note() -> String:
	match state:
		"ball_warn": return "거대 눈덩이! 돌쇠의 막아서기"
		"roar_warn": return "고함이 온다! 루루의 응원"
		"look": return "뒤를 돌아본다 · 지금이 틈"
	return "눈덩이는 돌쇠, 고함은 루루"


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


## 컷신에서 판 3(차분해진 설인)의 칸을 보인다
func pose(row: int, col: int) -> void:
	_enter("pose")
	_show(_c, row, col)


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
			if to.length() > 170.0:
				_step(to.normalized() * 22.0 * delta)
			_next -= delta
			if _next <= 0.0 and to != Vector2.ZERO:
				var cycle := ["ball", "roar", "ball", "charge", "look"] if hp > MAX_HP / 2 else ["ball", "look", "roar", "ball", "look", "charge"]
				var pick: String = cycle[_turn % cycle.size()]
				_turn += 1
				match pick:
					"ball":
						# 일행 바로 앞, 마을 쪽(아래)으로 조금 비켜 던진다
						_aim = target.global_position + Vector2(-to.normalized().x * 30.0, 26.0)
						_enter("ball_warn")
					"roar": _enter("roar_warn")
					"charge":
						_dir = to.normalized()
						_enter("charge_warn")
					"look":
						_enter("look")
						used.emit("look")
		"ball_warn":
			_show(_a, 1, 0)
			_sprite.flip_h = _aim.x < global_position.x
			_sprite.position.x = sin(_st * 50.0) * 1.5
			if _st >= 1.0:
				_enter("ball")
				throw_ball.emit(global_position + Vector2(0, -190), _aim, DAMAGE, 18.0, false)
				used.emit("ball")
		"ball":
			_show(_a, 1, 1 if _st < 0.3 else 2)
			if _st >= 0.8:
				_sprite.flip_h = false
				_next = 1.6
				_enter("idle")
		"roar_warn":
			_show(_a, 2, 0)
			_sprite.position.x = sin(_st * 40.0) * 1.5
			if _st >= 1.1:
				_enter("roar")
				_ring = 0.6
				used.emit("roar")
				if to != Vector2.ZERO and to.length() < ROAR_RADIUS and target.cheer <= 0.0:
					target.hurt(DAMAGE / 3, global_position)
					target.add_fear(2.2)
		"roar":
			_show(_a, 2, 1 if _st < 0.5 else 2)
			if _st >= 1.0:
				_next = 1.6
				_enter("idle")
		"look":
			# 뒤(얼음벽 쪽)를 돌아본다. 이 동안은 아무것도 하지 않는다
			_show(_b, 0, 2)
			if _st >= (2.2 if hp > MAX_HP / 2 else 3.0):
				_next = 0.8
				_enter("idle")
		"charge_warn":
			_show(_b, 1, 0)
			_sprite.flip_h = _dir.x < 0
			_sprite.position.x = sin(_st * 50.0) * 2.0
			if _st >= 0.8:
				_struck = false
				_enter("charge")
				used.emit("charge")
		"charge":
			_show(_b, 1, 1)
			_sprite.flip_h = _dir.x < 0
			_step(_dir * 240.0 * delta)
			if not _struck and to != Vector2.ZERO and to.length() < radius + 10.0:
				_struck = true
				target.hurt(DAMAGE, global_position)
			if _st >= 0.8:
				_show(_b, 1, 2)
				_sprite.flip_h = false
				_next = 1.8
				_enter("idle")
		"dying":
			_show(_b, 2, 0 if _st < 0.7 else 1)
			if _st >= 1.6:
				_enter("gone")
				defeated.emit(kind)
		"gone":
			_show(_b, 2, 1)
		"pose":
			pass


func _draw_fx() -> void:
	var c := global_position
	if state == "roar_warn":
		var a := 0.25 + 0.2 * sin(_st * 14.0)
		_fx.draw_set_transform(c, 0.0, Vector2(1.0, 0.6))
		_fx.draw_arc(Vector2.ZERO, ROAR_RADIUS, 0, TAU, 48, Color(1, 1, 1, a + 0.2), 2.0)
		_fx.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if _ring > 0.0:
		var pr := 1.0 - _ring / 0.6
		_fx.draw_set_transform(c, 0.0, Vector2(1.0, 0.6))
		for k in 2:
			_fx.draw_arc(Vector2.ZERO, ROAR_RADIUS * (0.3 + 0.75 * pr) - k * 26.0, 0, TAU, 48, Color(1, 1, 1, 0.75 * (1.0 - pr)), 3.0)
		_fx.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func take_hit(damage: int, _from: Vector2, _knock: float, _source: String = "sword") -> bool:
	if state in ["sleep", "dying", "gone", "pose"]:
		return false
	Sound.play("hit", -2.0, 0.12, global_position)
	if state == "look":
		damage = int(damage * 1.5)            # 뒤를 볼 때는 무방비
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
