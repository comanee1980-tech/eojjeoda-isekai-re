extends Node2D
## 주인공. 8방향으로 걷고, 세 번 이어 베고, 구른다.
## 그림은 다섯 방향이고 왼쪽 셋은 뒤집는다.

signal swung(origin: Vector2, dir: Vector2, reach: float, arc: float, damage: int, knock: float)
signal died
signal skill_hit(kind: String, at: Vector2, dir: Vector2, damage: int)   ## 기술이 닿는 순간(world가 범위 안의 적을 친다)
signal skill_started(kind: String)

const Util := preload("res://core/util.gd")
const Sound := preload("res://core/sound.gd")
const SPEED := 95.0
const WALK_FPS := 7.0
const MAX_HP := 100
const MAX_SP := 100           ## 기력: 구르기·달리기에 든다
const MAX_MP := 60            ## 마나: 기술에 든다
const ROLL_COST := 25.0
const RUN_COST := 22.0        ## 달리는 동안 초당
const RUN_SPEED := 150.0
const SP_REGEN := 34.0        ## 초당(쓰지 않은 지 0.6초 뒤부터)
const MP_REGEN := 2.0         ## 초당

## 입력 방향(오른쪽부터 시계 방향) -> [그림 방향, 뒤집기]
const DIRS := [["R", false], ["DR", false], ["D", false], ["DR", true], ["R", true], ["UR", true], ["U", false], ["UR", false]]

## 베기 세 타: 칸마다 보여 주는 시간, 몇째 칸에서 맞는지, 피해, 닿는 거리, 밀어내는 힘
const SLASH := [
	{"anim": "slash1", "times": [0.07, 0.06, 0.10, 0.11], "hit": 1, "damage": 10, "reach": 46.0, "knock": 40.0},
	{"anim": "slash2", "times": [0.07, 0.06, 0.10, 0.11], "hit": 1, "damage": 10, "reach": 46.0, "knock": 40.0},
	{"anim": "slash3", "times": [0.12, 0.07, 0.12, 0.20], "hit": 2, "damage": 18, "reach": 52.0, "knock": 120.0},
]
const COMBO_GAP := 0.45       ## 이 안에 다시 누르면 다음 타로 이어진다
const ROLL_TIME := 0.40
const ROLL_SPEED := 235.0
const ROLL_SAFE := 0.30       ## 구르는 동안 안 맞는 시간
const ROLL_REST := 0.25
const HURT_SAFE := 0.7        ## 맞은 뒤 잠깐 안 맞는 시간

## 주인공 기술: 키, 이름, 배우는 레벨, 마나, 다시 쓸 때까지(초), 설명
const SKILLS := [
	{"id": "spin", "key": "Q", "name": "회전 베기", "teach": "철수가 합류할 때 가르쳐 준다", "mp": 15, "cool": 5.0,
		"desc": "제자리에서 한 바퀴 돌며 둘레의 적을 모두 벤다."},
	{"id": "thrust", "key": "E", "name": "돌진 찌르기", "teach": "나나가 합류할 때 가르쳐 준다 (3장)", "mp": 20, "cool": 6.0,
		"desc": "앞으로 내달리며 찌른다. 달리는 동안은 맞지 않는다."},
	{"id": "slam", "key": "R", "name": "대지 가르기", "teach": "돌쇠가 합류할 때 가르쳐 준다 (4장)", "mp": 35, "cool": 12.0,
		"desc": "뛰어올라 땅을 내리찍는다. 둘레의 적이 잠깐 기절한다."},
]

var frozen := false          ## 대화 중에는 못 움직인다
var writing := false         ## 볼펜으로 서류를 쓰는 중(6장): 쓰기 모습
var bounds := Rect2(0, 0, 1920, 1080)
var facing := 2              ## DIRS의 번호. 처음에는 아래를 본다
var moving := false
var step_sound := "step_grass"   ## 발소리(구역마다 world가 정함)
var walk_map: Image          ## 걸을 수 있는 곳 지도(흰색). 없으면 어디든 간다
var walk_cell := 4.0         ## 지도 한 칸의 픽셀 수
var armed := true            ## 거짓이면 검을 허리에 차고 빈손으로 다닌다(마을 안)
var hp := MAX_HP
var max_hp := MAX_HP          ## 레벨마다 15씩 는다
var level := 1
var exp := 0                  ## 지금 레벨에서 모은 경험치
var sp := float(MAX_SP)
var mp := float(MAX_MP)
var tired := 0.0              ## 기력이 바닥나 쉬어야 하는 남은 시간
var running := false
var guard := 0.0              ## 남은 막아 줌 시간(철수의 방패 들이밀기): 받는 피해 절반
var _sp_rest := 0.0           ## 기력을 쓴 뒤 흐른 시간
var state := "free"          ## free 걷기 · slash 베는 중 · roll 구르는 중 · hurt 맞음 · dead 쓰러짐
var use_mouse := true        ## 참이면 마우스로 누른 베기는 마우스 쪽으로 나간다(시험에서는 끈다)
var input_lock := 0.0        ## 이 시간 동안은 베기·구르기 입력을 받지 않는다(대화 끝난 직후)

var _anim: Dictionary
var _sheets := {}
var _sprite: Sprite2D
var _t := 0.0
var _idle_t := 0.0
var _behind: ShaderMaterial   ## 나무·지붕 뒤에 서면 가려지게 하는 셰이더
var _st := 0.0                ## 지금 상태에 들어선 뒤 흐른 시간
var _combo := 0               ## 지금 몇째 타인가(0–2)
var _combo_t := 99.0          ## 마지막 타가 끝난 뒤 흐른 시간
var _queued := false          ## 베는 중에 또 눌렀는가
var _hit_done := false
var _dir := Vector2.DOWN      ## 베거나 구르는 방향
var _safe := 0.0              ## 남은 무적 시간
var _roll_rest := 0.0
var _knock := Vector2.ZERO
var cool := [0.0, 0.0, 0.0]   ## 기술마다 남은 대기 시간
var walk_path := PackedVector2Array()   ## 사람을 눌렀을 때 그 앞까지 걸어갈 길(키를 누르면 그만)
var on_arrive: Callable                 ## 길 끝에 닿으면 부를 것(말 걸기)
var _path_stuck := 0.0
var _path_last := Vector2.ZERO
var ui_blocks_mouse: Callable ##마우스가 화면 틀의 단추 위에 있으면 참(그때는 클릭이 베기가 아님)
signal status_changed(what: String, on: bool)   ## 독·움찔이 걸리거나 풀렸다(말풍선·도움말)

## 2장 상태: 독(초마다 피해, 미나리가 풂), 움찔(고함을 듣고 느려지고 칼을 못 휘두름, 루루가 풂),
## 응원(루루: 그동안 고함이 안 통함), 박자(루루의 둘째 기술: 그동안 칼 피해가 늚)
var poison := 0.0             ## 남은 독 시간
var fear := 0.0               ## 남은 움찔 시간
var cheer := 0.0              ## 남은 응원 시간
var beat := 0.0               ## 남은 박자 시간
var _poison_tick := 0.0
var weapon_atk := 0           ## 찬 무기가 더하는 피해
var armor_cut := 0.0          ## 찬 옷이 줄이는 받는 피해(0–1)
var learned := {}             ## 배운 기술 id -> 참 (동료가 가르쳐 준다)
var _skill := -1              ## 쓰는 중인 기술 번호
var _skill_done := false


func _ready() -> void:
	_anim = Util.read_json("res://data/hero_anim.json")
	_sprite = Sprite2D.new()
	_sprite.centered = false
	_sprite.region_enabled = true
	_behind = ShaderMaterial.new()
	_behind.shader = load("res://world/behind.gdshader")
	_sprite.material = _behind
	add_child(_sprite)
	_show()


func _process(delta: float) -> void:
	_st += delta
	_combo_t += delta
	_safe = max(0.0, _safe - delta)
	_roll_rest = max(0.0, _roll_rest - delta)
	input_lock = max(0.0, input_lock - delta)
	tired = max(0.0, tired - delta)
	guard = max(0.0, guard - delta)
	cheer = max(0.0, cheer - delta)
	beat = max(0.0, beat - delta)
	if fear > 0.0:
		fear -= delta
		if fear <= 0.0:
			status_changed.emit("fear", false)
	if poison > 0.0 and state != "dead":
		poison -= delta
		_poison_tick += delta
		if _poison_tick >= 1.0:
			_poison_tick = 0.0
			hp = max(1, hp - max(2, int(max_hp * 0.02)))   # 독으로는 쓰러지지 않는다(체력 1에서 멈춤)
		if poison <= 0.0:
			status_changed.emit("poison", false)
	_sp_rest += delta
	if _sp_rest > 0.6:
		sp = min(float(MAX_SP), sp + SP_REGEN * delta)
	mp = min(float(MAX_MP), mp + MP_REGEN * delta)
	for i in cool.size():
		cool[i] = max(0.0, cool[i] - delta)
	# 맞은 뒤 깜빡임
	_sprite.modulate.a = 0.45 if _safe > 0.0 and state != "roll" and int(_safe * 20.0) % 2 == 0 else 1.0

	match state:
		"free": _do_free(delta)
		"slash": _do_slash(delta)
		"roll": _do_roll(delta)
		"hurt": _do_hurt(delta)
		"skill": _do_skill(delta)
		"dead": pass
	_show()


func _do_free(delta: float) -> void:
	var v := Vector2.ZERO
	if not frozen:
		v = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if frozen or v.length() > 0.1:
		walk_path = PackedVector2Array()      # 키보드로 움직이면(또는 대화가 시작되면) 마우스로 정한 길은 그만
	elif not walk_path.is_empty():
		v = _follow_path(delta)
	moving = v.length() > 0.1
	running = moving and armed and not frozen and Input.is_action_pressed("run") and tired <= 0.0 and sp > 0.0
	if moving:
		facing = _dir_index(v)
		_move(v.normalized() * (RUN_SPEED if running else SPEED) * (0.55 if fear > 0.0 else 1.0) * delta)
		var t0 := _t
		_t += delta * (1.6 if running else 1.0)
		if int(_t * 3.3) != int(t0 * 3.3) and step_sound != "":
			Sound.play(step_sound, -15.0 if not running else -12.0, 0.1)
		if running:
			use_sp(RUN_COST * delta)
	else:
		_t = 0.0
	if frozen or input_lock > 0.0:
		return
	if Input.is_action_just_pressed("roll") and _roll_rest <= 0.0 and tired <= 0.0 and sp >= ROLL_COST:
		use_sp(ROLL_COST)
		_dir = v.normalized() if moving else Vector2.from_angle(facing * PI / 4.0)
		facing = _dir_index(_dir)
		_enter("roll")
		Sound.play("miss", -6.0)
		_safe = max(_safe, ROLL_SAFE)
	elif armed and _skill_key() >= 0:
		try_skill(_skill_key())
	elif Input.is_action_just_pressed("attack") and armed and not _mouse_on_ui() and fear <= 0.0:
		_start_slash(0 if _combo_t > COMBO_GAP else (_combo + 1) % 3)


## 사람을 눌러 걸어가는 중: 다음 점 쪽 방향. 다 오면(또는 막혀 멈추면) on_arrive를 부른다
func _follow_path(delta: float) -> Vector2:
	# 구르거나 밀려나 길 점을 지나쳤으면 되돌아가지 않게: 가장 가까운 점(앞쪽 몇 개 중) 다음부터 간다
	var best := 0
	for i in mini(walk_path.size(), 24):
		if position.distance_to(walk_path[i]) < position.distance_to(walk_path[best]):
			best = i
	if best > 0:
		walk_path = walk_path.slice(best)
	while not walk_path.is_empty() and position.distance_to(walk_path[0]) < 6.0:
		walk_path.remove_at(0)
	if walk_path.size() > 1 and position.distance_to(walk_path[1]) <= walk_path[0].distance_to(walk_path[1]):
		walk_path.remove_at(0)            # 이미 그 점보다 다음 점에 더 가깝다(지나쳤다)
	_path_stuck = _path_stuck + delta if _path_last.distance_to(position) < 0.5 else 0.0
	_path_last = position
	if walk_path.is_empty() or _path_stuck > 0.4:
		walk_path = PackedVector2Array()
		_path_stuck = 0.0
		if on_arrive.is_valid():
			var f := on_arrive
			on_arrive = Callable()
			f.call_deferred()
		return Vector2.ZERO
	return (walk_path[0] - position).normalized()


func _mouse_on_ui() -> bool:
	return Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and ui_blocks_mouse.is_valid() and ui_blocks_mouse.call()


func _skill_key() -> int:
	for i in SKILLS.size():
		if Input.is_action_just_pressed("skill_%d" % (i + 1)):
			return i
	return -1


## 기술을 쓸 수 있는지. 쓸 수 있으면 "", 아니면 까닭.
func skill_block(i: int) -> String:
	var k: Dictionary = SKILLS[i]
	if not learned.get(k["id"], false):
		return "아직 못 배웠다"
	if not armed:
		return "마을 안에서는 쓸 수 없다"
	if cool[i] > 0.0:
		return "아직 쓸 수 없다"
	if mp < float(k["mp"]):
		return "마나가 모자라"
	return ""


## 기술을 쓴다(키나 화면 단추로). 못 쓰면 까닭을 돌려준다.
func try_skill(i: int) -> String:
	if state != "free" or frozen:
		return "지금은 못 쓴다"
	var why := skill_block(i)
	if why != "":
		return why
	var k: Dictionary = SKILLS[i]
	mp -= float(k["mp"])
	cool[i] = float(k["cool"])
	_skill = i
	_skill_done = false
	var v := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if use_mouse and k["id"] == "thrust" and not v.length() > 0.1:
		_dir = (get_global_mouse_position() - (global_position + Vector2(0, -22))).normalized()
	else:
		_dir = v.normalized() if v.length() > 0.1 else Vector2.from_angle(facing * PI / 4.0)
	facing = _dir_index(_dir)
	moving = false
	_enter("skill")
	if k["id"] == "thrust":
		_safe = max(_safe, 0.4)
	Sound.play({"spin": "spin_slash", "thrust": "thrust"}.get(k["id"], ""))
	skill_started.emit(k["id"])
	return ""


func _do_skill(delta: float) -> void:
	var id: String = SKILLS[_skill]["id"]
	match id:
		"spin":
			if not _skill_done and _st >= 0.18:
				_skill_done = true
				skill_hit.emit("spin", global_position, _dir, damage_of(10) * 2)
			if _st >= 0.55:
				_enter("free")
		"thrust":
			if _st < 0.28:
				_move(_dir * 330.0 * delta)
				skill_hit.emit("thrust", global_position, _dir, damage_of(10) * 2 + 6)
			if _st >= 0.5:
				_enter("free")
		"slam":
			if not _skill_done and _st >= 0.45:
				_skill_done = true
				Sound.play("fx_quake")
				skill_hit.emit("slam", global_position, _dir, int(damage_of(10) * 3.6))
			if _st >= 0.85:
				_enter("free")


func _start_slash(step: int) -> void:
	_combo = step
	if use_mouse and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_dir = (get_global_mouse_position() - (global_position + Vector2(0, -22))).normalized()
	else:
		var v := Input.get_vector("move_left", "move_right", "move_up", "move_down")
		_dir = v.normalized() if v.length() > 0.1 else Vector2.from_angle(facing * PI / 4.0)
	if _dir == Vector2.ZERO:
		_dir = Vector2.DOWN
	facing = _dir_index(_dir)
	_queued = false
	_hit_done = false
	moving = false
	Sound.play("swing", -2.0 + step)
	_enter("slash")


func _do_slash(delta: float) -> void:
	var s: Dictionary = SLASH[_combo]
	var times: Array = s["times"]
	if Input.is_action_just_pressed("attack"):
		_queued = true
	var k := _frame_at(times)
	# 베면서 한 걸음 나아간다
	if k <= int(s["hit"]):
		_move(_dir * 38.0 * delta)
	if not _hit_done and k >= int(s["hit"]):
		_hit_done = true
		swung.emit(global_position, _dir, s["reach"], 1.25, damage_of(int(s["damage"])), s["knock"])
	if _st >= _sum(times):
		_combo_t = 0.0
		if _queued and _combo < 2:
			_start_slash(_combo + 1)
		else:
			_enter("free")
			if _combo == 2:
				_combo_t = 99.0      # 셋째 타 다음은 다시 첫 타부터


func _do_roll(delta: float) -> void:
	# 처음에 빠르고 끝에 느려진다
	var f: float = 1.0 - (_st / ROLL_TIME) * 0.55
	_move(_dir * ROLL_SPEED * f * delta)
	if _st >= ROLL_TIME:
		_roll_rest = ROLL_REST
		_enter("free")


func _do_hurt(delta: float) -> void:
	_move(_knock * delta)
	_knock = _knock.lerp(Vector2.ZERO, 10.0 * delta)
	if _st >= 0.25:
		_enter("free")


## 맞는다. 구르는 중이거나 방금 맞았으면 안 맞는다. 맞았으면 참.
func hurt(damage: int, from: Vector2) -> bool:
	if _safe > 0.0 or state == "dead":
		return false
	if guard > 0.0:
		damage = int(ceil(damage * 0.5))
	if armor_cut > 0.0:
		damage = max(1, int(round(damage * (1.0 - armor_cut))))
	hp = max(0, hp - damage)
	_safe = HURT_SAFE
	_knock = (global_position - from).normalized() * 150.0
	if hp <= 0:
		_enter("dead")
		Sound.play("die_me")
		died.emit()
	else:
		Sound.play("hit", 0.0, 0.1)
		_enter("hurt")
	return true


## 다음 레벨까지 필요한 경험치(원래 게임과 같은 8 × 레벨²)
func exp_need() -> int:
	return 8 * level * level


## 레벨에 따른 칼 피해: 레벨마다 2씩
func damage_of(base: int) -> int:
	var d := base + (level - 1) * 2 + weapon_atk
	return int(round(d * 1.3)) if beat > 0.0 else d


## 독이 오른다(독버섯 포자, 버섯 대왕의 포자 폭탄). 미나리의 해독약으로 풀린다.
func add_poison(sec: float) -> void:
	if state == "dead":
		return
	var was := poison > 0.0
	poison = max(poison, sec)
	if not was:
		status_changed.emit("poison", true)


## 고함을 들었다(버럭버섯, 버섯 대왕). 루루의 응원이 남아 있으면 안 통한다. 통했으면 참.
func add_fear(sec: float) -> bool:
	if cheer > 0.0 or state == "dead":
		return false
	var was := fear > 0.0
	fear = max(fear, sec)
	if not was:
		status_changed.emit("fear", true)
	return true


func cure_poison() -> bool:
	if poison <= 0.0:
		return false
	poison = 0.0
	status_changed.emit("poison", false)
	return true


func cure_fear(cheer_sec: float) -> bool:
	var was := fear > 0.0
	fear = 0.0
	cheer = max(cheer, cheer_sec)
	if was:
		status_changed.emit("fear", false)
	return was


## 경험치를 얻는다. 오른 레벨 수를 돌려준다.
func add_exp(n: int) -> int:
	exp += n
	var up := 0
	while exp >= exp_need():
		exp -= exp_need()
		level += 1
		up += 1
	if up > 0:
		Sound.play("skill_up")
		set_level(level)
		hp = max_hp
		sp = MAX_SP
		mp = MAX_MP
	return up


func set_level(lv: int) -> void:
	level = max(1, lv)
	max_hp = MAX_HP + (level - 1) * 15
	hp = min(hp, max_hp)


## 기력을 쓴다. 바닥나면 1.2초 동안 구르기·달리기를 못 한다.
func use_sp(n: float) -> void:
	sp = max(0.0, sp - n)
	_sp_rest = 0.0
	if sp <= 0.0:
		tired = 1.2


## 마나를 쓴다. 모자라면 거짓(기술이 나가지 않는다).
func use_mp(n: float) -> bool:
	if mp < n:
		return false
	mp -= n
	return true


func revive() -> void:
	poison = 0.0
	fear = 0.0
	sp = MAX_SP
	mp = MAX_MP
	hp = max_hp
	_safe = 1.5
	_enter("free")


func _enter(s: String) -> void:
	state = s
	_st = 0.0


func _move(step: Vector2) -> void:
	# 막히면 가로·세로를 따로 시험해서 벽을 따라 미끄러진다
	if can_stand(position + step):
		position += step
	elif can_stand(position + Vector2(step.x, 0)):
		position.x += step.x
	elif can_stand(position + Vector2(0, step.y)):
		position.y += step.y
	position = position.clamp(bounds.position, bounds.end)


func _dir_index(v: Vector2) -> int:
	return int(round(v.angle() / (PI / 4.0))) & 7


func _frame_at(times: Array) -> int:
	var acc := 0.0
	for i in times.size():
		acc += float(times[i])
		if _st < acc:
			return i
	return times.size() - 1


func _sum(times: Array) -> float:
	var s := 0.0
	for x: float in times:
		s += x
	return s


## 가림 지도를 건다(없으면 가려지지 않는다).
func set_occlusion(tex: Texture2D) -> void:
	_behind.set_shader_parameter("enabled", tex != null)
	if tex:
		_behind.set_shader_parameter("occ_map", tex)


## 발밑(가운데와 좌우)이 모두 걸을 수 있는 곳인가
func can_stand(p: Vector2) -> bool:
	if walk_map == null:
		return true
	for off: Vector2 in [Vector2.ZERO, Vector2(-6, 0), Vector2(6, 0), Vector2(0, -3)]:   # 발 둘레가 물건에 겹치지 않게
		if not is_walkable(p + off):
			return false
	return true


func is_walkable(p: Vector2) -> bool:
	if walk_map == null:
		return true
	var x := int(p.x / walk_cell)
	var y := int(p.y / walk_cell)
	if x < 0 or y < 0 or x >= walk_map.get_width() or y >= walk_map.get_height():
		return false
	return walk_map.get_pixel(x, y).r > 0.5


## 장비 차림: "" 기본(정장·낡은 검), "vest", "sword2", "vest_sword2". 그 차림에 없는 판은 가까운 차림 것을 쓴다.
var outfit := ""


func set_outfit(o: String) -> void:
	if o == outfit:
		return
	outfit = o
	_sheets.clear()           # 다음 칸을 그릴 때 새 판을 불러온다


func _sheet(n: int) -> Texture2D:
	if not _sheets.has(n):
		var tries: Array = []
		if outfit != "":
			tries.append("res://art/hero/%s/hero_%02d.png" % [outfit, n])
			var armor: String = outfit.split("_")[0]
			if armor in ["vest", "desert", "dawn"]:
				tries.append("res://art/hero/%s/hero_%02d.png" % [armor, n])
		tries.append("res://art/hero/hero_%02d.png" % n)
		for t: String in tries:
			if ResourceLoader.exists(t):
				_sheets[n] = load(t)
				break
	return _sheets[n]


func _show() -> void:
	var d: Array = DIRS[facing]
	var key: String = d[0]
	var f: int = int(_anim["frame"])
	var sheet: int
	var row: int
	var col: int
	var tail := "" if armed else "_unarmed"
	var a: Array
	match state:
		"slash":
			a = _anim["dirs"][SLASH[_combo]["anim"]][key]
			sheet = int(a[0]); row = int(a[1]); col = _frame_at(SLASH[_combo]["times"])
		"roll":
			a = _anim["dirs"]["roll"][key]
			sheet = int(a[0]); row = int(a[1]); col = min(3, int(_st / ROLL_TIME * 4.0))
		"skill":
			var id: String = SKILLS[_skill]["id"]
			if id == "thrust":
				a = _anim["dirs"]["thrust"][key]
				sheet = int(a[0]); row = int(a[1]); col = min(3, int(_st / 0.5 * 4.0))
			else:
				a = _anim["single"][id]
				var tot: float = 0.55 if id == "spin" else 0.85
				sheet = int(a[0]); row = int(a[1]); col = min(3, int(_st / tot * 4.0))
		"hurt":
			a = _anim["single"]["misc"]
			sheet = int(a[0]); row = int(a[1]); col = 1
		"dead":
			a = _anim["single"]["misc"]
			sheet = int(a[0]); row = int(a[1]); col = 2
		_:
			if writing and not moving:
				a = _anim["single"]["write"]
				sheet = int(a[0]); row = int(a[1]); col = int(_t * 5.0) % 4
			elif moving:
				a = _anim["dirs"]["walk" + tail][key]
				sheet = int(a[0]); row = int(a[1]); col = int(_t * WALK_FPS) % 4
				_idle_t = 0.0
			else:
				# 서 있는 모습: 아래·오른쪽 아래·오른쪽·오른쪽 위는 한 줄에, 위는 그다음 줄 첫 칸에 있다
				_idle_t += get_process_delta_time()
				var order := ["D", "DR", "R", "UR"]
				var m: Array = _anim["single"]["misc" + tail]
				if key == "U":
					sheet = int(m[0]); row = int(m[1]); col = 0
				elif key == "D" and not armed and _idle_t > 1.2:
					# 빈손으로 아래를 보고 서 있으면 숨을 쉰다 (그 줄의 둘째–넷째 칸)
					sheet = int(m[0]); row = int(m[1]); col = [1, 2, 3, 2][int(_idle_t * 2.2) % 4]
				else:
					var s: Array = _anim["single"]["idle" + tail]
					sheet = int(s[0]); row = int(s[1]); col = order.find(key)
	_sprite.texture = _sheet(sheet)
	_sprite.region_rect = Rect2(col * f, row * f, f, f)
	_sprite.flip_h = d[1] and state != "hurt" and state != "dead" and not (state == "skill" and SKILLS[_skill]["id"] != "thrust")
	_sprite.offset = Vector2(-int(_anim["foot"][0]), -int(_anim["foot"][1]))
	_behind.set_shader_parameter("feet_y", global_position.y)
