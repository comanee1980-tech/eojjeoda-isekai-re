extends Node2D

const Sound := preload("res://core/sound.gd")
## 덤벼들 때 내는 소리(없으면 조용히)
const VOICE := {"slime": "slime", "lakeslime": "slime", "fogclone": "slime", "rat": "rat", "bee": "bee", "cactus": "cactus_pop",
	"penguin": "penguin_slide", "icebat": "bat_flap", "paper": "paper_golem", "ticket": "ticket_flutter", "mimic": "mimic_rattle",
	"poison": "fx_poison", "roar": "fx_stun", "scorp": "fx_poison", "snow": "miss", "wisp": "fx_fire"}
## 작은 몬스터(슬라임, 들쥐, 꿀벌). 서성이다가 주인공이 가까이 오면 쫓아가고,
## 공격하기 전에 꼭 미리 보이는 동작(예고)을 한다. 그것을 보고 구르면 피할 수 있다.

signal defeated(kind: String)
signal missed(m: Node2D)      ## 날아다녀서 공격이 빗나감
signal burst(m: Node2D, what: String, at: Vector2, radius: float, hit_player: bool)   ## 둘레에 뿜었다(포자·고함)
signal shell_broken(m: Node2D)   ## 그루터기 정령의 껍질이 벗겨졌다(철수의 내리치기)
signal hard(m: Node2D)           ## 껍질에 막혀 거의 안 들어갔다
signal thrown(m: Node2D, from: Vector2, to: Vector2, damage: int)   ## 눈덩이를 던졌다(삐진 눈사람). world가 날아가는 눈덩이를 만든다
signal stole(m: Node2D)          ## 부딪혀 금화를 훔쳤다(펭귄 도둑)
signal split(m: Node2D)          ## 불이 아닌 것에 쓰러져 둘로 갈라진다(물방울 슬라임). world가 작은 둘을 낸다

## 종류별 수치와 그림 줄. 그림은 한 칸 64픽셀, 한 줄 6칸, 오른쪽을 보고 있다.
const KINDS := {
	"slime": {"name": "슬라임", "sheet": "res://art/monster/slime_01.png", "hp": 28, "damage": 8, "speed": 30.0,
		"see": 150.0, "reach": 58.0, "warn": 0.55, "lunge": 0.32, "lunge_speed": 190.0, "rest": 0.7, "fly": false,
		"rows": {"idle": 0, "move": 1, "attack": 2, "hit": 3}},
	"rat": {"name": "들쥐", "sheet": "res://art/monster/rat_01.png", "hp": 22, "damage": 7, "speed": 78.0,
		"see": 170.0, "reach": 84.0, "warn": 0.40, "lunge": 0.26, "lunge_speed": 330.0, "rest": 0.9, "fly": false,
		"rows": {"idle": 2, "move": 0, "attack": 1, "hit": 3}},
	"bee": {"name": "꿀벌", "sheet": "res://art/monster/bee_01.png", "hp": 18, "damage": 9, "speed": 56.0,
		"see": 190.0, "reach": 96.0, "warn": 0.50, "lunge": 0.30, "lunge_speed": 330.0, "rest": 1.0, "fly": true,
		"rows": {"idle": 0, "move": 4, "attack": 1, "hit": 3}},
	# 2장: 멈춰서 둘레에 뿜는 버섯 둘(style burst), 껍질이 단단한 그루터기 정령(shell)
	"poison": {"name": "독버섯", "sheet": "res://art/monster/poison_01.png", "hp": 46, "damage": 9, "speed": 26.0,
		"see": 150.0, "reach": 50.0, "warn": 0.75, "lunge": 0.6, "lunge_speed": 0.0, "rest": 1.1, "fly": false,
		"style": "burst", "fx": "poison", "fx_radius": 58.0, "poison": 7.0,
		"rows": {"idle": 0, "move": 1, "attack": 2, "hit": 3}},
	"roar": {"name": "버럭버섯", "sheet": "res://art/monster/roar_01.png", "hp": 52, "damage": 6, "speed": 34.0,
		"see": 170.0, "reach": 70.0, "warn": 0.8, "lunge": 0.6, "lunge_speed": 0.0, "rest": 1.3, "fly": false,
		"style": "burst", "fx": "roar", "fx_radius": 96.0, "fear": 1.8,
		"rows": {"idle": 0, "move": 1, "attack": 2, "hit": 3}},
	"treant": {"name": "그루터기 정령", "sheet": "res://art/monster/treant_01.png", "hp": 70, "damage": 14, "speed": 22.0,
		"see": 140.0, "reach": 46.0, "warn": 0.85, "lunge": 0.36, "lunge_speed": 90.0, "rest": 1.2, "fly": false,
		"shell": true, "rows": {"idle": 0, "move": 1, "attack": 2, "hit": 4, "peeled": 3}},
	# 3장: 땅속에 숨는 따끔선인장(burrow, 나나가 찾아냄), 껍데기와 독침의 모래전갈(shell + 독)
	"cactus": {"name": "따끔선인장", "sheet": "res://art/monster/cactus_01.png", "hp": 90, "damage": 16, "speed": 30.0,
		"see": 150.0, "reach": 60.0, "warn": 0.55, "lunge": 0.30, "lunge_speed": 210.0, "rest": 1.0, "fly": false,
		"burrow": true, "rows": {"idle": 0, "move": 1, "attack": 0, "hit": 3, "pop": 2, "dig": 4}},
	"scorp": {"name": "모래전갈", "sheet": "res://art/monster/scorp_01.png", "hp": 120, "damage": 18, "speed": 40.0,
		"see": 160.0, "reach": 70.0, "warn": 0.55, "lunge": 0.28, "lunge_speed": 260.0, "rest": 1.0, "fly": false,
		"shell": true, "sting": 6.0, "rows": {"idle": 0, "move": 1, "attack": 2, "hit": 4, "peeled": 3}},
	# 4장: 멀리서 눈덩이를 던지는 삐진 눈사람(throw, 돌쇠가 막음), 부딪혀 금화를 훔쳐 달아나는 펭귄 도둑(thief, 나나가 되훔침), 얼음 박쥐(fly, 봉구)
	"snow": {"name": "삐진 눈사람", "sheet": "res://art/monster/snow_01.png", "hp": 150, "damage": 22, "speed": 24.0,
		"see": 260.0, "reach": 210.0, "warn": 0.7, "lunge": 0.45, "lunge_speed": 0.0, "rest": 1.4, "fly": false,
		"style": "throw", "rows": {"idle": 0, "move": 1, "attack": 2, "hit": 3}},
	"penguin": {"name": "펭귄 도둑", "sheet": "res://art/monster/penguin_01.png", "hp": 140, "damage": 18, "speed": 46.0,
		"see": 190.0, "reach": 90.0, "warn": 0.5, "lunge": 0.34, "lunge_speed": 300.0, "rest": 0.8, "fly": false,
		"thief": true, "rows": {"idle": 0, "move": 1, "attack": 2, "hit": 3, "flee": 4}},
	"icebat": {"name": "얼음 박쥐", "sheet": "res://art/monster/icebat_01.png", "hp": 120, "damage": 21, "speed": 60.0,
		"see": 200.0, "reach": 100.0, "warn": 0.5, "lunge": 0.30, "lunge_speed": 330.0, "rest": 1.0, "fly": true,
		"rows": {"idle": 0, "move": 1, "attack": 2, "hit": 4, "down": 3}},
	# 5장: 맞아 쓰러지면 둘로 갈라지는 물방울 슬라임(split, 꾸벅의 화염구면 증발), 껍데기 꽃게(shell, 철수), 떠다니며 "왁!" 하는 도깨비불(fly + burst 겁주기)
	"lakeslime": {"name": "물방울 슬라임", "sheet": "res://art/monster/lakeslime_01.png", "hp": 180, "damage": 28, "speed": 32.0,
		"see": 160.0, "reach": 62.0, "warn": 0.55, "lunge": 0.32, "lunge_speed": 210.0, "rest": 0.8, "fly": false,
		"split": true, "rows": {"idle": 0, "move": 1, "attack": 2, "hit": 3, "evap": 4}},
	"crab": {"name": "집게 꽃게", "sheet": "res://art/monster/crab_01.png", "hp": 220, "damage": 30, "speed": 34.0,
		"see": 160.0, "reach": 66.0, "warn": 0.55, "lunge": 0.28, "lunge_speed": 240.0, "rest": 1.0, "fly": false,
		"shell": true, "rows": {"idle": 0, "move": 1, "attack": 2, "hit": 4, "peeled": 3}},
	"wisp": {"name": "도깨비불", "sheet": "res://art/monster/wisp_01.png", "hp": 170, "damage": 22, "speed": 40.0,
		"see": 190.0, "reach": 80.0, "warn": 0.7, "lunge": 0.6, "lunge_speed": 0.0, "rest": 1.2, "fly": true,
		"style": "burst", "fx": "roar", "fx_radius": 84.0, "fear": 1.6,
		"rows": {"idle": 0, "move": 1, "attack": 2, "hit": 4, "down": 3}},
	# 6장: 쓰러지면 종이 더미가 되었다가 다시 뭉치는 서류 골렘(paper, 볼펜으로 명령서를 고쳐 써야 끝), 돌진하는 알싸 멧돼지
	"paper": {"name": "서류 골렘", "sheet": "res://art/monster/paper_01.png", "hp": 240, "damage": 32, "speed": 30.0,
		"see": 170.0, "reach": 64.0, "warn": 0.6, "lunge": 0.3, "lunge_speed": 200.0, "rest": 1.0, "fly": false,
		"paper": true, "rows": {"idle": 0, "move": 1, "attack": 2, "hit": 3, "reform": 4, "items": 5}},
	"boar": {"name": "알싸 멧돼지", "sheet": "res://art/monster/boar_01.png", "hp": 230, "damage": 34, "speed": 36.0,
		"see": 190.0, "reach": 150.0, "warn": 0.7, "lunge": 0.45, "lunge_speed": 380.0, "rest": 1.2, "fly": false,
		"rows": {"idle": 0, "move": 1, "attack": 2, "hit": 3}},
	# 7장: 번호표 나비 떼(fly, 봉구), 서류함인 척 숨는 서류함 미믹(burrow, 나나가 찾아냄),
	#      스테이플이 쏘는 추가 서류 더미(still: 움직이지 않음, 불이면 한 번에 탐)
	"ticket": {"name": "번호표 나비", "sheet": "res://art/monster/ticket_01.png", "hp": 200, "damage": 30, "speed": 62.0,
		"see": 210.0, "reach": 100.0, "warn": 0.5, "lunge": 0.30, "lunge_speed": 330.0, "rest": 1.0, "fly": true,
		"rows": {"idle": 0, "move": 1, "attack": 2, "hit": 4, "down": 3}},
	"mimic": {"name": "서류함 미믹", "sheet": "res://art/monster/mimic_01.png", "hp": 300, "damage": 38, "speed": 34.0,
		"see": 160.0, "reach": 64.0, "warn": 0.5, "lunge": 0.30, "lunge_speed": 230.0, "rest": 1.0, "fly": false,
		"burrow": true, "rows": {"idle": 1, "move": 1, "attack": 2, "hit": 4, "pop": 0, "dig": 3}},
	"stack": {"name": "추가 서류", "sheet": "res://art/monster/paper_01.png", "hp": 90, "damage": 0, "speed": 0.0,
		"see": 0.0, "reach": 0.0, "warn": 1.0, "lunge": 0.3, "lunge_speed": 0.0, "rest": 1.0, "fly": false,
		"still": Vector2i(0, 5), "frail": ["fire"], "rows": {"idle": 5, "move": 5, "attack": 5, "hit": 3}},
	# 8장: 문서고의 좀벌레. 종이만 먹고 사람은 안 문다(쫓지도 때리지도 않는다)
	"silver": {"name": "좀벌레", "sheet": "res://art/monster/silver_01.png", "hp": 40, "damage": 0, "speed": 30.0,
		"see": 0.0, "reach": 0.0, "warn": 1.0, "lunge": 0.3, "lunge_speed": 0.0, "rest": 1.0, "fly": false,
		"rows": {"idle": 0, "move": 1, "attack": 3, "hit": 4}},
	# 뭉게의 분신: 불(꾸벅)이나 화살(봉구) 한 방에 사라진다
	"fogclone": {"name": "뭉게 분신", "sheet": "res://art/monster/lakeslime_01.png", "hp": 80, "damage": 20, "speed": 40.0,
		"see": 260.0, "reach": 70.0, "warn": 0.6, "lunge": 0.3, "lunge_speed": 220.0, "rest": 1.0, "fly": false,
		"frail": ["fire", "arrow"], "tint": Color(0.82, 0.82, 0.9), "scale": 1.5, "rows": {"idle": 0, "move": 1, "attack": 2, "hit": 3}},
}
const F := 64

var kind := "slime"
var radius := 0.0             ## 몸의 반지름(큰 몬스터만)
var hp := 1
var home := Vector2.ZERO
var target: Node2D            ## 주인공
var can_walk: Callable        ## 그 자리에 설 수 있는지 묻는 함수
var state := "idle"           ## idle 서성임 · chase 쫓음 · warn 예고 · lunge 달려듦 · rest 숨 고름 · hit 맞음 · dying 쓰러짐

var _k: Dictionary
var _sprite: Sprite2D
var _st := 0.0
var _t := 0.0
var _goal := Vector2.ZERO     ## 서성일 때 가는 곳, 달려들 때 노린 곳
var _dir := Vector2.RIGHT
var _struck := false          ## 이번 달려들기에서 이미 맞혔는가
var _knock := Vector2.ZERO
var _pause := 0.0
var _flash := 0.0
var _down := 0.0              ## 화살에 맞아 땅에 떨어져 있는 남은 시간(꿀벌)
var _stun := 0.0
var shelled := false          ## 껍질이 남아 있다(그루터기 정령, 모래전갈). 철수의 내리치기로만 벗겨진다
var buried := false           ## 땅속에 숨어 있다(따끔선인장). 칼이 안 닿는다. 나나가 찾아내면 튀어나온다
var _hide_t := 0.0            ## 다시 숨을 때까지
var _burst_done := false
var stolen := 0               ## 훔쳐 간 금화(펭귄 도둑). 쓰러뜨리거나 나나가 되훔치면 돌아온다
var _flee := 0.0              ## 훔치고 달아나는 남은 시간
var mini := false             ## 갈라져 나온 작은 물방울(다시 갈라지지 않는다)
var _last_src := ""           ## 마지막으로 맞은 것(불이면 갈라지지 않고 증발)
var write_t := 0.0            ## 서류 골렘: 명령서를 고쳐 쓴 정도(초). 맞아서 끊겨도 남는다
const PILE_TIME := 8.0        ## 서류 골렘이 종이 더미로 있다가 다시 뭉치기까지

signal piled(m: Node2D)       ## 서류 골렘이 종이 더미가 됐다(world가 싸움 대상에서 뺀다)
signal reformed(m: Node2D)    ## 고쳐 쓰지 않은 종이 더미가 다시 뭉쳤다


func setup(k: String, at: Vector2) -> void:
	kind = k
	_k = KINDS[k]
	hp = _k["hp"]
	shelled = _k.get("shell", false)
	buried = _k.get("burrow", false)
	home = at
	position = at
	_goal = at
	_pause = randf_range(0.5, 2.5)
	_sprite = Sprite2D.new()
	_sprite.texture = load(_k["sheet"])
	_sprite.centered = false
	_sprite.region_enabled = true
	# 꿀벌은 떠 있으므로 그림을 발밑보다 위에 그린다
	_sprite.offset = Vector2(-F / 2.0, -(F - 6) - (14.0 if _k["fly"] else 0.0))
	add_child(_sprite)
	if _k.has("tint"):
		_sprite.self_modulate = _k["tint"]
	if _k.has("scale"):
		_sprite.scale = Vector2.ONE * float(_k["scale"])
	_show(_k["rows"]["idle"], 0)


func _process(delta: float) -> void:
	_st += delta
	_t += delta
	_flash = max(0.0, _flash - delta)
	if _down > 0.0:
		# 땅에 떨어져 어지러워한다(그림의 "떨어짐" 줄). 끝나면 다시 날아오른다
		_down -= delta
		_sprite.offset.y = -(F - 6)
		_sprite.modulate = Color(3, 3, 3) if _flash > 0.0 else Color.WHITE
		_show(int(_k["rows"].get("down", 2)), 3 if _down > 0.8 else (4 if _down > 0.35 else 5))
		if _down <= 0.0:
			_sprite.offset.y = -(F - 6) - 14.0
			_enter("chase")
		if state != "dying":
			return
	if _stun > 0.0 and state != "dying":
		_stun -= delta
		_sprite.modulate = Color(3, 3, 3) if _flash > 0.0 else Color(1.0, 1.0, 0.75)
		_sprite.position.x = sin(_t * 30.0) * 1.0
		_show(_k["rows"]["hit"], int(_t * 8.0) % 2)
		if _stun <= 0.0:
			_sprite.position.x = 0.0
			_enter("chase")
		return
	_sprite.modulate = Color(3, 3, 3) if _flash > 0.0 else Color.WHITE
	var rows: Dictionary = _k["rows"]
	if _k.has("still") and state != "dying":
		var c: Vector2i = _k["still"]
		_show(c.y, c.x)
		return
	if _k.get("burrow", false) and state != "dying":
		if buried:
			# 땅속: 모래 둔덕만 보인다(줄 pop의 첫 칸). 가까이 오면 떨다가 튀어나와 찌른다
			var near: bool = target != null and target.state != "dead" and target.global_position.distance_to(global_position) < 46.0
			_show(rows["pop"], 1 if near and int(_t * 12.0) % 2 == 0 else 0)
			if near:
				_hide_t += delta
				if _hide_t >= 0.45:
					pop_out(true)
			else:
				_hide_t = 0.0
			return
		if state in ["idle", "chase"]:
			_hide_t += delta
			if _hide_t >= 6.0 and (target == null or target.global_position.distance_to(global_position) > 70.0):
				buried = true          # 한참 지나면 다시 숨는다
				_hide_t = 0.0
				_enter("idle")
				return
	var to_player := Vector2.INF
	if target and target.state != "dead":
		to_player = target.global_position - global_position
	if _flee > 0.0 and state in ["idle", "chase", "rest"]:
		# 훔치고 달아난다(그림의 "달아남" 줄)
		_flee -= delta
		var away: Vector2 = -to_player.normalized() if to_player != Vector2.INF else _dir
		_step(away * float(_k["speed"]) * 1.6 * delta)
		_show(int(rows.get("flee", rows["move"])), int(_t * 12.0) % 6)
		return

	match state:
		"idle":
			if to_player != Vector2.INF and to_player.length() < float(_k["see"]):
				_enter("chase")
				return
			_pause -= delta
			if _pause <= 0.0:
				var d := _goal - position
				if d.length() < 4.0:
					_goal = home + Vector2(randf_range(-70, 70), randf_range(-50, 50))
					_pause = randf_range(1.0, 3.0)
				else:
					_step(d.normalized() * float(_k["speed"]) * 0.5 * delta)
					_show(rows["move"], int(_t * 8.0) % 6)
					return
			_show(rows["idle"], int(_t * 6.0) % 6)
		"chase":
			if to_player == Vector2.INF or to_player.length() > float(_k["see"]) * 1.8:
				_goal = home
				_enter("idle")
				return
			if to_player.length() <= float(_k["reach"]):
				_goal = target.global_position      # 이때 본 자리를 노린다(예고 중에 비키면 빗나감)
				_dir = to_player.normalized()
				_enter("warn")
				return
			_step(to_player.normalized() * float(_k["speed"]) * delta)
			_show(rows["move"], int(_t * 9.0) % 6)
		"warn":
			# 예고: 그 자리에서 웅크려 떤다 (그림의 처음 두 칸)
			_show(rows["attack"], int(_st * 10.0) % 2)
			_sprite.position.x = sin(_st * 60.0) * 1.0
			if _st >= float(_k["warn"]):
				_sprite.position.x = 0.0
				_dir = (_goal - position).normalized()
				_struck = false
				_burst_done = false
				var style: String = _k.get("style", "")
				Sound.play(VOICE.get(kind, ""), -4.0, 0.08, global_position)
				_enter("burst" if style == "burst" else ("throw" if style == "throw" else "lunge"))
		"throw":
			# 눈덩이 던지기: 3칸 휘두름, 4칸 던짐(이때 눈덩이가 날아간다), 5–6칸 손 내림
			_show(rows["attack"], 2 if _st < 0.12 else (3 if _st < 0.3 else 5))
			if not _burst_done and _st >= 0.15:
				_burst_done = true
				thrown.emit(self, global_position + Vector2(_dir.x * 10.0, -22), _goal, int(_k["damage"]))
			if _st >= float(_k["lunge"]):
				_enter("rest")
		"burst":
			# 제자리에서 둘레로 뿜는다(그림의 3–6칸). 반지름 안에 주인공이 있으면 독·움찔
			_show(rows["attack"], min(5, 2 + int(_st / float(_k["lunge"]) * 4.0)))
			if not _burst_done and _st >= 0.18:
				_burst_done = true
				var r: float = _k["fx_radius"]
				var hit := to_player != Vector2.INF and to_player.length() < r
				if hit:
					target.hurt(int(_k["damage"]), global_position)
					if _k["fx"] == "poison":
						target.add_poison(float(_k["poison"]))
					elif _k["fx"] == "roar":
						target.add_fear(float(_k["fear"]))
				burst.emit(self, _k["fx"], global_position, r, hit)
			if _st >= float(_k["lunge"]):
				_enter("rest")
		"lunge":
			_step(_dir * float(_k["lunge_speed"]) * delta)
			var p: float = _st / float(_k["lunge"])
			_show(rows["attack"], 2 if p < 0.35 else (3 if p < 0.75 else 4))
			if not _struck and to_player != Vector2.INF and to_player.length() < 17.0:
				_struck = true
				var landed: bool = target.hurt(int(_k["damage"]), global_position)
				if landed and _k.has("sting"):
					target.add_poison(float(_k["sting"]))
				if landed and _k.get("thief", false) and stolen == 0:
					stole.emit(self)
					_flee = 3.0
			if _st >= float(_k["lunge"]):
				_enter("rest")
		"rest":
			_show(rows["attack"], 5)
			if _st >= float(_k["rest"]):
				_enter("chase")
		"hit":
			_step(_knock * delta)
			_knock = _knock.lerp(Vector2.ZERO, 9.0 * delta)
			_show(rows["hit"], int(_st * 12.0) % 2)
			if _st >= 0.28:
				_enter("chase")
		"pile":
			_show(rows["hit"], min(5, 2 + int(_st * 10.0)))
			if _st >= PILE_TIME:
				_enter("reform")
				Sound.play("paper_golem", -2.0, 0.05, global_position)
		"reform":
			_show(rows["reform"], min(5, int(_st * 7.5)))
			if _st >= 0.8:
				hp = int(_k["hp"])
				write_t = 0.0
				_enter("chase")
				reformed.emit(self)
		"written":
			_show(rows["items"], 1)
			_sprite.modulate.a = clampf(2.0 - _st, 0.0, 1.0)
			if _st >= 2.0:
				queue_free()
		"dying":
			if _last_src == "fire" and rows.has("evap"):
				_show(rows["evap"], min(5, int(_st * 10.0)))     # 불에 증발
			else:
				_show(rows["hit"], min(5, 2 + int(_st * 9.0)))
			if _st >= 0.5:
				queue_free()


## 서류 골렘의 명령서를 다 고쳐 썼다: 종이가 얌전히 쌓이고 쓰러뜨린 것으로 친다
func write_done() -> void:
	if state != "pile":
		return
	_enter("written")
	defeated.emit(kind)


## 날고 있는가(땅에 떨어져 있지 않은 꿀벌). 날고 있으면 화살이 아닌 공격은 절반이 빗나간다.
func airborne() -> bool:
	return _k["fly"] and _down <= 0.0


## 되훔친다(나나의 찾아내기): 훔친 금화를 내놓고 어지러워한다. 돌려준 금화 수
func take_back() -> int:
	var n := stolen
	stolen = 0
	_flee = 0.0
	if n > 0:
		stun(1.5)
	return n


## 땅에 떨어뜨린다(봉구의 겨눠 쏘기).
func ground(sec: float) -> void:
	if _k["fly"] and state != "dying":
		_down = sec
		_enter("down")


## 잠깐 어지럽게 만든다(철수의 내리치기).
func stun(sec: float) -> void:
	if state not in ["dying", "pile", "reform", "written"]:
		_stun = sec


## 맞는다. source는 "sword"(주인공), "blunt"(철수), "arrow"(봉구). 맞았으면 참, 빗나갔으면 거짓.
func take_hit(damage: int, from: Vector2, knock: float, source: String = "sword") -> bool:
	if state in ["dying", "pile", "reform", "written"]:
		return false
	if airborne() and source != "arrow" and randf() < 0.5:
		missed.emit(self)
		return false
	if buried:
		hard.emit(self)
		return false
	_last_src = source
	if source in _k.get("frail", []):
		damage = 9999
	if shelled:
		if source == "smash":
			shelled = false
			shell_broken.emit(self)
			damage = int(damage * 0.5)
		else:
			damage = max(1, int(damage * 0.2))
			hard.emit(self)
	hp -= damage
	Sound.play("hit", -3.0, 0.12, global_position)
	_flash = 0.08
	_sprite.position.x = 0.0
	_knock = (global_position - from).normalized() * knock
	if hp <= 0 and _k.get("paper", false):
		hp = 0
		_stun = 0.0
		_enter("pile")
		piled.emit(self)
		return true
	if hp <= 0:
		_down = 0.0
		_stun = 0.0
		_enter("dying")
		Sound.play("slime" if VOICE.get(kind, "") == "slime" else "die_beast", -2.0, 0.1, global_position)
		if _k.get("split", false) and not mini and source != "fire":
			split.emit(self)
		defeated.emit(kind)
	elif _down <= 0.0:
		_enter("hit")
	return true


func display_name() -> String:
	return _k["name"]


func _enter(s: String) -> void:
	state = s
	_st = 0.0


func _step(v: Vector2) -> void:
	var n := position + v
	if _k["fly"] or not can_walk.is_valid() or can_walk.call(n):
		position = n
	elif can_walk.call(position + Vector2(v.x, 0)):
		position.x += v.x
	elif can_walk.call(position + Vector2(0, v.y)):
		position.y += v.y
	if abs(v.x) > 0.01:
		_sprite.flip_h = v.x < 0


func _show(row: int, col: int) -> void:
	# 껍질이 벗겨진 그루터기 정령은 서 있거나 걸을 때 벗겨진 몸(껍질 줄의 4–6칸)으로 보인다
	if not shelled and _k.get("shell", false) and row in [int(_k["rows"]["idle"]), int(_k["rows"]["move"])]:
		row = int(_k["rows"]["peeled"])
		col = 3 + col % 3
	_sprite.region_rect = Rect2(col * F, row * F, F, F)
	if state == "warn" or state == "lunge":
		_sprite.flip_h = _dir.x < 0


## 땅속에서 튀어나온다(나나의 찾아내기, 또는 가까이 온 사람을 찌르러). 찌를 때는 둘레를 한 번 찌른다
func pop_out(sting: bool = false) -> void:
	if not buried or state == "dying":
		return
	buried = false
	_hide_t = 0.0
	_flash = 0.1
	if sting and target != null and target.global_position.distance_to(global_position) < 52.0:
		target.hurt(int(_k["damage"]), global_position)
	_enter("rest")
	Sound.play("cactus_pop", 0.0, 0.08, global_position)
	burst.emit(self, "pop", global_position, 40.0, sting)
