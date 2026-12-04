extends Node2D

const Sound := preload("res://core/sound.gd")
const SFX := {"roar": "fx_stun", "spore": "fx_poison", "rush": "swing", "dying": "die_beast"}   ## 상태에 들어갈 때 내는 소리
## 버섯 대왕 (2-6). 포자 폭탄(독)과 고함(움찔)을 번갈아 쓴다.
## 포자 폭탄은 먼저 땅에 보라색 원이 생기고 잠시 뒤 그 자리에 독 구름이 핀다. 구름 안에 있으면 독이 오른다 → 미나리(해독).
## 고함은 크게 숨을 들이쉬는 예고 뒤에 둘레 넓게 울린다. 들으면 움찔해서 느려지고 칼을 못 휘두른다 → 루루(응원).
## 가끔 쿵쿵 돌진한다. 작은 몬스터와 같은 함수(take_hit, stun, ground, airborne)를 가진다.

signal defeated(kind: String)
signal missed(m: Node2D)
signal half                        ## 체력이 절반이 됐다
signal used(what: String)          ## "spore" 포자 폭탄 · "roar" 고함 (말풍선)
signal burst(what: String, at: Vector2, radius: float, hit_player: bool)

const F := 224
const MAX_HP := 1400
const DAMAGE := 20
const SPORE_RADIUS := 74.0
const ROAR_RADIUS := 280.0

var kind := "shroomking"
var hp := MAX_HP
var max_hp := MAX_HP
var radius := 56.0
var shield := false                ## 왕슬라임과 같은 이름(없음)
var target: Node2D
var can_walk: Callable
var summon: Callable
var state := "sleep"               ## sleep · idle · spore_warn · spore · roar_warn · roar · warn · rush · rest · dying · gone

var _a: Texture2D
var _b: Texture2D
var _sprite: Sprite2D
var _fx: Node2D                    ## 땅에 그리는 것(포자 원, 독 구름, 고함 고리)
var _st := 0.0
var _t := 0.0
var _flash := 0.0
var _next := 2.2
var _turn := 0                     ## 0 포자, 1 고함, 2 돌진 차례
var _dir := Vector2.DOWN
var _struck := false
var _half_said := false
var _mark := Vector2.ZERO          ## 포자 폭탄이 떨어질 곳
var clouds: Array = []             ## [{at, t}] 남아 있는 독 구름
var _ring := 0.0                   ## 고함 고리 그리기용


func setup(at: Vector2) -> void:
	position = at
	_a = load("res://art/monster/shroomking_01.png")
	_b = load("res://art/monster/shroomking_02.png")
	_sprite = Sprite2D.new()
	_sprite.centered = false
	_sprite.region_enabled = true
	_sprite.offset = Vector2(-F / 2.0, -(F - 14))
	add_child(_sprite)
	_fx = Node2D.new()
	_fx.z_as_relative = false
	_fx.z_index = -5
	_fx.top_level = true
	_fx.draw.connect(_draw_fx)
	add_child(_fx)
	_show(_a, 0, 0)


func display_name() -> String:
	return "버섯 대왕"


func note() -> String:
	return "포자 폭탄 → 미나리의 해독약 · 고함 → 루루의 응원"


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
	# 루루의 행진곡 같은 것: 잠깐 멈춘다(돌진 중에는 안 통함)
	if state in ["idle", "rest"]:
		_next = max(_next, sec)


func _process(delta: float) -> void:
	_st += delta
	_t += delta
	_flash = max(0.0, _flash - delta)
	_ring = max(0.0, _ring - delta)
	_sprite.modulate = Color(2.5, 2.5, 2.5) if _flash > 0.0 else Color.WHITE
	_sprite.position.x = 0.0
	var to := Vector2.ZERO
	if target and target.state != "dead":
		to = target.global_position - global_position
	# 독 구름: 4초 동안 남고, 안에 들어오면 독이 오른다
	for c: Dictionary in clouds:
		c["t"] -= delta
		if target and target.state != "dead" and target.global_position.distance_to(c["at"]) < SPORE_RADIUS:
			target.add_poison(6.0)
	clouds = clouds.filter(func(c: Dictionary) -> bool: return c["t"] > 0.0)
	_fx.queue_redraw()

	match state:
		"sleep":
			_show(_a, 0, int(_t * 2.0) % 3)
		"idle":
			_show(_a, 0, int(_t * 3.0) % 3)
			if to.length() > 90.0:
				_step(to.normalized() * 30.0 * delta)
			_next -= delta
			if _next <= 0.0 and to != Vector2.ZERO:
				match _turn % 3:
					0:
						_mark = target.global_position
						_enter("spore_warn")
					1:
						_enter("roar_warn")
					2:
						_dir = to.normalized()
						_enter("warn")
				_turn += 1
		"spore_warn":
			# 갓을 흔들며 보라 기운을 모은다. 떨어질 자리에 원이 보인다
			_show(_a, 1, 0)
			_sprite.position.x = sin(_st * 50.0) * 2.0
			if _st >= 1.0:
				_struck = false
				_enter("spore")
				used.emit("spore")
		"spore":
			_show(_a, 1, 1 if _st < 0.35 else 2)
			if not _struck and _st >= 0.35:
				_struck = true
				var hit: bool = target != null and target.global_position.distance_to(_mark) < SPORE_RADIUS
				if hit:
					target.hurt(DAMAGE / 2, _mark)
					target.add_poison(8.0)
				clouds.append({"at": _mark, "t": 4.0})
				burst.emit("poison", _mark, SPORE_RADIUS, hit)
			if _st >= 1.0:
				_next = 2.4
				_enter("idle")
		"roar_warn":
			# 크게 숨을 들이쉰다
			_show(_a, 2, 0)
			_sprite.scale = Vector2.ONE * (1.0 + 0.04 * sin(_st * 20.0))
			if _st >= 0.9:
				_sprite.scale = Vector2.ONE
				_struck = false
				_enter("roar")
				used.emit("roar")
		"roar":
			_show(_a, 2, 1 if _st < 0.5 else 2)
			if not _struck:
				_struck = true
				_ring = 0.6
				var heard: bool = to != Vector2.ZERO and to.length() < ROAR_RADIUS
				var hit := false
				if heard:
					hit = target.add_fear(2.4)
					if hit:
						target.hurt(6, global_position)
				burst.emit("roar", global_position, ROAR_RADIUS, hit)
			if _st >= 0.9:
				_next = 2.0
				_enter("idle")
		"warn":
			_show(_b, 0, 1)
			_sprite.position.x = sin(_st * 55.0) * 2.0
			_sprite.flip_h = _dir.x < 0
			if _st >= 0.8:
				_struck = false
				_enter("rush")
		"rush":
			_show(_b, 0, 1)
			_sprite.flip_h = _dir.x < 0
			_step(_dir * 260.0 * delta)
			if not _struck and to != Vector2.ZERO and to.length() < radius + 8.0:
				_struck = true
				target.hurt(DAMAGE, global_position)
			if _st >= 0.6:
				_enter("rest")
		"rest":
			_show(_b, 0, 2)
			if _st >= 1.0:
				_sprite.flip_h = false
				_next = 2.2
				_enter("idle")
		"hit":
			_show(_b, 0, 0)
			if _st >= 0.25:
				_enter("idle")
		"dying":
			_show(_b, 2, 0 if _st < 0.6 else 1)
			if _st >= 1.4:
				_enter("gone")
				defeated.emit(kind)
		"gone":
			_show(_b, 2, 2)              # 왕관을 떨어뜨리고 주저앉아 운다
			clouds.clear()


## 땅 위: 포자가 떨어질 원(예고), 독 구름, 고함 고리
func _draw_fx() -> void:
	if state == "spore_warn":
		var a := 0.35 + 0.25 * sin(_st * 14.0)
		_fx.draw_circle(_mark, SPORE_RADIUS, Color(0.55, 0.2, 0.7, a * 0.5))
		_fx.draw_arc(_mark, SPORE_RADIUS, 0, TAU, 40, Color(0.8, 0.4, 1.0, a + 0.3), 2.0)
	for c: Dictionary in clouds:
		var k: float = clamp(float(c["t"]) / 4.0, 0.0, 1.0)
		for i in 6:
			var ang := _t * 0.6 + i * TAU / 6.0
			_fx.draw_circle(c["at"] + Vector2.from_angle(ang) * SPORE_RADIUS * 0.45, SPORE_RADIUS * 0.5, Color(0.5, 0.2, 0.6, 0.16 * k))
		_fx.draw_arc(c["at"], SPORE_RADIUS, 0, TAU, 40, Color(0.75, 0.4, 0.95, 0.4 * k), 1.5)
	if _ring > 0.0:
		var p := 1.0 - _ring / 0.6
		for i in 3:
			_fx.draw_arc(global_position + Vector2(0, -40), ROAR_RADIUS * (0.3 + 0.7 * p) - i * 18.0, 0, TAU, 48, Color(1, 1, 1, 0.6 * (1.0 - p)), 3.0)


## 맞는다.
func take_hit(damage: int, _from: Vector2, _knock: float, _source: String = "sword") -> bool:
	if state in ["sleep", "dying", "gone"]:
		return false
	Sound.play("hit", -2.0, 0.12, global_position)
	hp -= damage
	_flash = 0.08
	if not _half_said and hp <= MAX_HP / 2:
		_half_said = true
		half.emit()
	if hp <= 0:
		hp = 0
		clouds.clear()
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
