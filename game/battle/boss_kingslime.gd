extends Node2D

const Sound := preload("res://core/sound.gd")
const SFX := {"spit": "kingslime_spit", "rush": "slime", "splat": "slime", "dying": "slime"}   ## 상태에 들어갈 때 내는 소리
## 왕슬라임 (1-7). 젤리 방패를 두르고 있어서 웬만한 공격은 튕겨 나온다.
## 철수의 내리치기(지시)를 세 번 맞으면 방패가 깨지고, 그동안만 제대로 맞는다.
## 돌진하기 전에 뒤로 젖히며 김을 뿜는 예고를 한다. 체력이 2/3, 1/3이 되면 슬라임을 뱉는다.
## 작은 몬스터와 같은 함수(take_hit, stun, ground, airborne)를 가져서 주인공과 동료가 그대로 상대한다.

signal defeated(kind: String)
signal missed(m: Node2D)
signal shield_hit(count: int)      ## 철수가 방패를 쳤다(1, 2)
signal shield_broken
signal bounced(at: Vector2)        ## 방패에 튕겼다
signal half                        ## 체력이 절반이 됐다

const F := 224
const MAX_HP := 520
const SHIELD_HITS := 3             ## 대본: "철수 씨가 세 번 치면 깨진답니다"
const OPEN_TIME := 7.0             ## 방패가 깨져 있는 시간
const CHARGE_EVERY := 4.2
const WARN := 0.9
const RUSH := 0.6
const RUSH_SPEED := 300.0
const DAMAGE := 18

var kind := "kingslime"
var hp := MAX_HP
var max_hp := MAX_HP
var radius := 52.0                 ## 몸의 반지름(칼이 닿는 거리에 더한다)
var target: Node2D
var can_walk: Callable
var summon: Callable               ## 슬라임을 푸는 함수(kind, at)
var state := "sleep"               ## sleep 싸움 전 · idle 다가옴 · warn 예고 · rush 돌진 · splat 철퍽 · open 방패 깨짐 · spit 뱉기 · dying 쓰러짐 · gone 끝
var shield := true

var _a: Texture2D
var _b: Texture2D
var _sprite: Sprite2D
var _st := 0.0
var _t := 0.0
var _hits := 0.0
var _next_charge := 2.5
var _dir := Vector2.DOWN
var _struck := false
var _flash := 0.0
var _phase := 0                    ## 슬라임을 뱉은 횟수
var _half_said := false


func setup(at: Vector2) -> void:
	position = at
	_a = load("res://art/monster/kingslime_01.png")
	_b = load("res://art/monster/kingslime_02.png")
	_sprite = Sprite2D.new()
	_sprite.centered = false
	_sprite.region_enabled = true
	_sprite.offset = Vector2(-F / 2.0, -(F - 14))
	add_child(_sprite)
	_show(_a, 0, 0)


func display_name() -> String:
	return "왕슬라임"


func note() -> String:
	return "젤리 방패 · 1번 철수의 내리치기로 깨자" if shield else "방패가 깨졌다! 지금 때리자"


func wake() -> void:
	if state == "sleep":
		Sound.play("boss_appear")
		Sound.boss(true)
		_enter("idle")


func airborne() -> bool:
	return false


func ground(_sec: float) -> void:
	pass


func stun(_sec: float) -> void:
	pass


func _process(delta: float) -> void:
	_st += delta
	_t += delta
	_flash = max(0.0, _flash - delta)
	_sprite.modulate = Color(2.5, 2.5, 2.5) if _flash > 0.0 else Color.WHITE
	_sprite.position.x = 0.0
	var to := Vector2.ZERO
	if target and target.state != "dead":
		to = target.global_position - global_position

	match state:
		"sleep":
			_show(_a, 0, int(_t * 2.5) % 3)
		"idle":
			# 방패를 두른 채 천천히 다가온다
			_show(_a, 1, 2 if _hits >= 1.0 else 1) if shield else _show(_a, 0, int(_t * 3.0) % 3)
			if to.length() > 70.0:
				_step(to.normalized() * 24.0 * delta)
			_next_charge -= delta
			if _next_charge <= 0.0 and to != Vector2.ZERO:
				_dir = to.normalized()
				_enter("warn")
		"warn":
			# 예고: 뒤로 젖히고 부들부들 떤다
			_show(_a, 2, 0)
			_sprite.position.x = sin(_st * 55.0) * 2.0
			_sprite.flip_h = _dir.x < 0
			if _st >= WARN:
				_struck = false
				_enter("rush")
		"rush":
			_show(_a, 2, 1)
			_sprite.flip_h = _dir.x < 0
			_step(_dir * RUSH_SPEED * delta)
			if not _struck and to != Vector2.ZERO and to.length() < radius + 6.0:
				_struck = true
				target.hurt(DAMAGE, global_position)
			if _st >= RUSH:
				_enter("splat")
		"splat":
			_show(_a, 2, 2)
			if _st >= 1.1:
				_sprite.flip_h = false
				_next_charge = CHARGE_EVERY
				_enter("idle")
		"open":
			# 방패가 깨져 어지러워한다. 이때가 때릴 때다
			_show(_b, 0, 0 if _st < 0.35 else 2)
			if _st >= OPEN_TIME:
				shield = true
				_hits = 0.0
				_next_charge = 1.5
				_enter("idle")
		"spit":
			_show(_b, 1, 0 if _st < 0.5 else (1 if _st < 0.9 else 2))
			if _st >= 0.5 and not _struck:
				_struck = true
				for i in 3:
					summon.call("slime", global_position + Vector2(-60 + i * 60, 40))
			if _st >= 1.5:
				shield = true
				_hits = 0.0
				_next_charge = 2.0
				_enter("idle")
		"dying":
			_show(_b, 2, 0 if _st < 0.5 else (1 if _st < 1.1 else 2))
			if _st >= 1.6:
				_enter("gone")
				defeated.emit(kind)
		"gone":
			_show(_b, 2, 2)          # 녹은 자리에 왕관과 젖은 공문이 남는다


## 맞는다. source: "sword" 주인공 · "blunt" 철수의 평소 공격 · "smash" 철수의 내리치기 · "arrow" 봉구
func take_hit(damage: int, _from: Vector2, _knock: float, source: String = "sword") -> bool:
	if state in ["sleep", "dying", "gone"]:
		return false
	Sound.play("hit", -2.0, 0.12, global_position)
	if shield and state != "spit":
		if source == "smash":
			_hits += 1.0
		elif source == "blunt":
			_hits += 0.25        # 지시하지 않아도 철수가 조금씩은 깬다(느리게)
		if (source == "smash" or source == "blunt") and _hits >= float(SHIELD_HITS):
			shield = false
			_flash = 0.15
			_enter("open")
			shield_broken.emit()
			return true
		if source == "smash":
			_flash = 0.08
			shield_hit.emit(int(_hits))
			return true
		# 방패에 튕긴다: 피해가 거의 안 들어간다
		hp -= 1
		bounced.emit(global_position + Vector2(randf_range(-30, 30), -70))
		return false
	hp -= damage
	_flash = 0.08
	if not _half_said and hp <= MAX_HP / 2:
		_half_said = true
		half.emit()
	if hp <= 0:
		hp = 0
		_enter("dying")
		return true
	# 체력이 2/3, 1/3 아래로 내려가면 슬라임을 뱉고 방패를 다시 두른다
	if (_phase == 0 and hp <= MAX_HP * 2 / 3) or (_phase == 1 and hp <= MAX_HP / 3):
		_phase += 1
		_struck = false
		_enter("spit")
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
