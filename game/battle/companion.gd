extends Node2D
## 동료(철수, 봉구). 주인공을 따라다니고, 몬스터가 가까이 오면 알아서 싸운다.
## 주인공이 지시하면 "맡은 일"을 한다: 철수는 뛰어올라 내리치고, 봉구는 겨눠서 쏜다.
## 지금은 동료가 맞지 않는다(쓰러지는 것은 나중에).

## 그림: 한 칸 96픽셀, 한 줄 4칸. 줄 자리는 판 번호와 줄.
const WHO := {
	"chulsu": {"name": "철수", "sheet": "res://art/chulsu/chulsu_%02d.png", "slot": Vector2(-42, 8),
		"ranged": false, "range": 30.0, "damage": 6, "every": 0.9, "miss": 0.0,
		"act_time": 0.45, "act_hit": 0.20,
		"duty_time": 0.75, "duty_hit": 0.38, "duty_damage": 24, "duty_rest": 0.8, "duty_name": "내리치기",
		"hp": 120, "res": "sp", "res_max": 100.0, "cost": 33.0, "regen": 9.0,
		"skill2": "방패 들이밀기", "skill2_cost": 50.0, "ult": "기사의 돌격",
		"duty_desc": "달려가 뛰어올라 내리친다. 방패·껍질을 깨고 적을 어지럽게 한다.",
		"skill2_desc": "앞의 적들을 밀어내고, 3초 동안 주인공이 받는 피해를 절반으로.",
		"ult_desc": "곧게 달려 지나가며 길 위의 적을 모두 친다.",
		"walk": {"D": [1, 0], "DR": [1, 1], "R": [1, 2], "UR": [1, 3], "U": [2, 0]},
		"act": {"D": [3, 0], "DR": [3, 1], "R": [3, 2], "UR": [3, 3], "U": [4, 0]},
		"duty": {"D": [4, 1], "DR": [4, 2], "R": [4, 3], "UR": [5, 0], "U": [5, 1]},
		"idle": [2, 1], "idle_up": [2, 2]},
	"bonggu": {"name": "봉구", "sheet": "res://art/bonggu/bonggu_%02d.png", "slot": Vector2(38, 26),
		"ranged": true, "range": 150.0, "damage": 7, "every": 1.1, "miss": 0.30,
		"act_time": 0.60, "act_hit": 0.36,
		"duty_time": 1.00, "duty_hit": 0.58, "duty_damage": 14, "duty_rest": 0.8, "duty_name": "겨눠 쏘기",
		"hp": 90, "res": "sp", "res_max": 100.0, "cost": 40.0, "regen": 8.0,
		"skill2": "세 발 쏘기", "skill2_cost": 45.0, "ult": "유성 화살",
		"duty_desc": "무릎 꿇고 겨눠 쏜다. 빗나가지 않고 날아다니는 적을 떨어뜨린다.",
		"skill2_desc": "가까운 적 셋에게 한 발씩. 하나는 꼭 빗나간다.",
		"ult_desc": "둘레에 화살이 쏟아진다. 날아다니는 적도 모두 떨어진다.",
		"walk": {"D": [1, 0], "DR": [1, 1], "R": [1, 2], "UR": [1, 3], "U": [2, 0]},
		"act": {"D": [3, 0], "DR": [3, 1], "R": [3, 2], "UR": [3, 3], "U": [4, 0]},
		"duty": {"D": [4, 1], "DR": [4, 2], "R": [4, 3], "UR": [5, 0], "U": [5, 1]},
		"idle": [2, 1], "idle_up": [2, 2]},
	# 2장. 미나리: 물약병을 던지고, 맡은 일은 해독약(주인공의 독을 풀고 조금 낫게 함). 루루: 깃발로 콕, 맡은 일은 응원(움찔을 풀고 잠깐 고함이 안 통함)
	"minari": {"name": "미나리", "sheet": "res://art/minari/minari_%02d.png", "slot": Vector2(-26, 34),
		"ranged": true, "range": 120.0, "damage": 5, "every": 1.3, "miss": 0.15,
		"act_time": 0.6, "act_hit": 0.36,
		"duty_time": 0.8, "duty_hit": 0.45, "duty_damage": 0, "duty_rest": 2.0, "duty_name": "해독약", "self_duty": true,
		"hp": 85, "res": "mp", "res_max": 100.0, "cost": 30.0, "regen": 6.0,
		"skill2": "약초 비", "skill2_cost": 55.0, "ult": "부활의 꽃",
		"duty_desc": "주인공의 독을 푼다. 체력도 조금 돌아온다.",
		"skill2_desc": "둘레에 약초 비를 뿌려 주인공과 동료의 체력을 채운다.",
		"ult_desc": "꽃이 피며 일행 모두 체력이 가득 차고 독이 풀린다.",
		"walk": {"D": [1, 0], "DR": [1, 1], "R": [1, 2], "UR": [1, 3], "U": [2, 0]},
		"act": {"D": [3, 0], "DR": [3, 1], "R": [3, 2], "UR": [3, 3], "U": [4, 0]},
		"duty": {"D": [4, 1], "DR": [4, 2], "R": [4, 3], "UR": [5, 0], "U": [5, 1]},
		"idle": [2, 1], "idle_up": [2, 2]},
	# 3장. 나나: 단검으로 콕콕, 맡은 일은 찾아내기(둘레 숨은 적을 드러내고, 모래·관 속의 보스를 끌어냄)
	"nana": {"name": "나나", "sheet": "res://art/nana/nana_%02d.png", "slot": Vector2(-8, 40),
		"ranged": false, "range": 30.0, "damage": 7, "every": 0.7, "miss": 0.0,
		"act_time": 0.4, "act_hit": 0.18,
		"duty_time": 0.8, "duty_hit": 0.42, "duty_damage": 0, "duty_rest": 1.6, "duty_name": "찾아내기", "self_duty": true,
		"hp": 95, "res": "sp", "res_max": 100.0, "cost": 30.0, "regen": 9.0,
		"skill2": "슬쩍하기", "skill2_cost": 40.0, "ult": "그림자 습격",
		"duty_desc": "둘레에 숨은 적을 찾아내 끌어낸다. 땅속의 선인장, 모래 속의 거북, 관 속의 고양이.",
		"skill2_desc": "가까운 적에게서 금화를 슬쩍한다.",
		"ult_desc": "그림자가 되어 둘레의 적을 모두 벤다.",
		"walk": {"D": [1, 0], "DR": [1, 1], "R": [1, 2], "UR": [1, 3], "U": [2, 0]},
		"act": {"D": [3, 0], "DR": [3, 1], "R": [3, 2], "UR": [3, 3], "U": [4, 0]},
		"duty": {"D": [4, 1], "DR": [4, 2], "R": [4, 3], "UR": [5, 0], "U": [5, 1]},
		"idle": [2, 1], "idle_up": [2, 2]},
	# 4장. 돌쇠: 방패로 밀치고, 맡은 일은 막아서기(주인공 앞에 서서 날아오는 눈덩이·얼음덩이를 받아 냄)
	"dolsoe": {"name": "돌쇠", "sheet": "res://art/dolsoe/dolsoe_%02d.png", "slot": Vector2(-34, -16),
		"ranged": false, "range": 32.0, "damage": 9, "every": 1.0, "miss": 0.0,
		"act_time": 0.55, "act_hit": 0.28,
		"duty_time": 0.8, "duty_hit": 0.3, "duty_damage": 0, "duty_rest": 2.5, "duty_name": "막아서기",
		"hp": 170, "res": "sp", "res_max": 100.0, "cost": 30.0, "regen": 9.0,
		"skill2": "끌어당기기", "skill2_cost": 45.0, "ult": "수호의 맹세",
		"duty_desc": "주인공 앞을 막아선다. 4초 동안 날아오는 눈덩이·얼음덩이를 모두 받아 낸다.",
		"skill2_desc": "방패를 두드려 둘레 적의 눈길을 끈다. 적이 멈칫하고, 4초 동안 주인공이 받는 피해가 절반.",
		"ult_desc": "금빛 방패막. 8초 동안 날아오는 것을 모두 막고, 주인공이 받는 피해가 절반.",
		"walk": {"D": [1, 0], "DR": [1, 1], "R": [1, 2], "UR": [1, 3], "U": [2, 0]},
		"act": {"D": [3, 0], "DR": [3, 1], "R": [3, 2], "UR": [3, 3], "U": [4, 0]},
		"duty": {"D": [4, 1], "DR": [4, 2], "R": [4, 3], "UR": [5, 0], "U": [5, 1]},
		"idle": [2, 1], "idle_up": [2, 2]},
	# 5장. 꾸벅: 지팡이 끝에서 작은 불꽃, 맡은 일은 화염구(갈라지는 물방울을 증발시키고 분신을 지운다)
	"kkubeok": {"name": "꾸벅", "sheet": "res://art/kkubeok/kkubeok_%02d.png", "slot": Vector2(30, 34),
		"ranged": true, "range": 140.0, "damage": 7, "every": 1.4, "miss": 0.15,
		"act_time": 0.55, "act_hit": 0.3,
		"duty_time": 0.9, "duty_hit": 0.5, "duty_damage": 30, "duty_rest": 2.0, "duty_name": "화염구",
		"hp": 85, "res": "mp", "res_max": 100.0, "cost": 30.0, "regen": 6.0,
		"skill2": "잠의 안개", "skill2_cost": 50.0, "ult": "별똥별 비",
		"duty_desc": "화염구를 쏜다. 물방울 슬라임은 갈라지지 않고 증발하고, 분신은 한 방에 사라진다.",
		"skill2_desc": "주인공 둘레에 잠의 안개를 뿌려 적을 3초 동안 재운다.",
		"ult_desc": "별똥별이 쏟아져 둘레의 적을 모두 태운다(불).",
		"walk": {"D": [1, 0], "DR": [1, 1], "R": [1, 2], "UR": [1, 3], "U": [2, 0]},
		"act": {"D": [3, 0], "DR": [3, 1], "R": [3, 2], "UR": [3, 3], "U": [4, 0]},
		"duty": {"D": [4, 1], "DR": [4, 2], "R": [4, 3], "UR": [5, 0], "U": [5, 1]},
		"idle": [2, 1], "idle_up": [2, 2]},
	"lulu": {"name": "루루", "sheet": "res://art/lulu/lulu_%02d.png", "slot": Vector2(26, -6),
		"ranged": false, "range": 30.0, "damage": 4, "every": 1.2, "miss": 0.0,
		"act_time": 0.5, "act_hit": 0.24,
		"duty_time": 0.8, "duty_hit": 0.4, "duty_damage": 0, "duty_rest": 2.0, "duty_name": "응원", "self_duty": true,
		"hp": 80, "res": "mp", "res_max": 100.0, "cost": 30.0, "regen": 6.0,
		"skill2": "박자 맞추기", "skill2_cost": 50.0, "ult": "왕실 행진곡",
		"duty_desc": "고함에 움찔한 것을 풀고, 6초 동안 고함이 안 통한다. 둘레의 버럭버섯이 움츠러든다.",
		"skill2_desc": "박수로 박자를 맞춘다. 6초 동안 주인공의 칼이 세진다.",
		"ult_desc": "둘레의 적이 모두 굳고, 오래 응원과 박자가 함께 붙는다.",
		"walk": {"D": [1, 0], "DR": [1, 1], "R": [1, 2], "UR": [1, 3], "U": [2, 0]},
		"act": {"D": [3, 0], "DR": [3, 1], "R": [3, 2], "UR": [3, 3], "U": [4, 0]},
		"duty": {"D": [4, 1], "DR": [4, 2], "R": [4, 3], "UR": [5, 0], "U": [5, 1]},
		"idle": [2, 1], "idle_up": [2, 2]},
}
const DIRS := [["R", false], ["DR", false], ["D", false], ["DR", true], ["R", true], ["UR", true], ["U", false], ["UR", false]]
const F := 96
const Sound := preload("res://core/sound.gd")
const SPEED := 108.0
const BASIC_CUT := 0.5        ## 평소 공격 피해 배율(기술·지시는 그대로). 동료만으로 다 잡혀 주인공이 할 일이 없어서 줄임

signal event(who: String, what: String)     ## 말풍선을 띄울 일: "빗나감", "맞음", "지시"
signal skill_used(who: String, skill: String, ult: bool)   ## 둘째 기술·필살기를 썼다(화면에 이름을 띄움)
signal skill_hit(kind: String, at: Vector2, dir: Vector2) ## 기술이 터지는 순간(world가 범위 안의 적에게 피해를 준다)

var id := "chulsu"
var leader: Node2D            ## 주인공
var can_walk: Callable
var get_monsters: Callable    ## 지금 구역의 몬스터 목록을 돌려주는 함수
var shoot: Callable           ## 화살을 쏘는 함수(from, target, damage, sure)
var say_damage: Callable      ## 피해 숫자를 띄우는 함수(text, at, color)
var state := "follow"         ## follow 따라감 · act 평소 공격 · duty 지시받은 일
var duty_left := 0.0          ## 지시를 다시 받을 수 있을 때까지 남은 시간(짧은 틈)
var hp := 100
var hp_max := 100
var res := 100.0              ## 기력 또는 마나 (맡은 일에 든다)
var res_max := 100.0
var res_kind := "sp"          ## "sp" 기력 · "mp" 마나
var level := 1                ## 주인공과 같이 오른다
var ult := 0.0                ## 필살기 게이지 0–100. 싸우면 찬다
var join_level := 1           ## 합류할 때 주인공 레벨. 함께 오른 만큼 기술이 열린다
var guard_t := 0.0            ## 돌쇠가 막아서는 남은 시간(이 동안 날아오는 것을 받아 낸다)
var _guard_dir := Vector2.RIGHT   ## 막아서는 쪽(위협이 오는 쪽)
var _chase := false           ## 자리로 따라가는 중(멈출 때와 다시 걸을 때 거리를 달리 둔다)
const SKILL2_AT := 2          ## 둘째 기술: 함께 레벨 2 오르면
const ULT_AT := 5             ## 필살기: 함께 레벨 5 오르면


func grown() -> int:
	return level - join_level


func knows_skill2() -> bool:
	return grown() >= SKILL2_AT


func knows_ult() -> bool:
	return grown() >= ULT_AT
var _skill := ""              ## 지금 쓰는 기술: "skill2" 또는 "ult"
var _dash_from := Vector2.ZERO
var _dash_to := Vector2.ZERO

var _w: Dictionary
var _sheets := {}
var _sprite: Sprite2D
var _facing := 2
var _moving := false
var _t := 0.0
var _st := 0.0
var _rest := 0.0              ## 평소 공격을 다시 할 때까지 남은 시간
var _foe: Node2D
var _done := false
var _behind: ShaderMaterial


func setup(who: String) -> void:
	id = who
	_w = WHO[who]
	hp_max = int(_w.get("hp", 100))
	hp = hp_max
	res_kind = _w.get("res", "sp")
	res_max = float(_w.get("res_max", 100.0))
	res = res_max
	_sprite = Sprite2D.new()
	_sprite.centered = false
	_sprite.region_enabled = true
	_sprite.offset = Vector2(-F / 2.0, -(F - 6))
	_behind = ShaderMaterial.new()
	_behind.shader = load("res://world/behind.gdshader")
	_sprite.material = _behind
	add_child(_sprite)


func set_occlusion(tex: Texture2D) -> void:
	_behind.set_shader_parameter("enabled", tex != null)
	if tex:
		_behind.set_shader_parameter("occ_map", tex)


func display_name() -> String:
	return _w["name"]


func duty_name() -> String:
	return _w["duty_name"]


func duty_rest() -> float:
	return _w["duty_rest"]


## 주인공 곁으로 바로 옮긴다(구역을 넘어갈 때).
func snap_to_leader() -> void:
	position = leader.position + _w["slot"]
	if can_walk.is_valid() and not can_walk.call(position):
		position = leader.position
	state = "follow"
	_foe = null


## 레벨: 체력 +12, 피해 +1, 기력·마나 +5씩
func set_level(lv: int) -> void:
	level = max(1, lv)
	hp_max = int(_w.get("hp", 100)) + (level - 1) * 12
	res_max = float(_w.get("res_max", 100.0)) + (level - 1) * 5.0
	hp = hp_max
	res = min(res, res_max)


func bonus() -> int:
	return level - 1


func skill2_name() -> String:
	return _w.get("skill2", "")


func desc(k: String) -> String:
	return _w.get(k, "")


func ult_name() -> String:
	return _w.get("ult", "")


func skill2_cost() -> float:
	return float(_w.get("skill2_cost", 50.0))


## 길게 누른 지시: 필살기 게이지가 다 찼으면 필살기, 아니면 둘째 기술. 못 쓰면 이유를 돌려준다("" = 씀).
func order_skill(foe: Node2D) -> String:
	if self_duty():
		foe = leader
	if state in ["duty", "skill"] or foe == null:
		return "아직…"
	var is_ult := knows_ult() and ult >= 100.0
	if not is_ult:
		if not knows_skill2():
			return "아직 못 익혔다 (함께 Lv %d 더)" % (SKILL2_AT - grown())
		if res < skill2_cost():
			return "기력이 모자라" if res_kind == "sp" else "마나가 모자라"
		res -= skill2_cost()
	else:
		ult = 0.0
	_skill = "ult" if is_ult else "skill2"
	_foe = foe
	_done = false
	var d: Vector2 = foe.global_position - global_position
	if self_duty():
		d = Vector2.DOWN
	_face(d)
	_dash_from = position
	_dash_to = position + d.normalized() * min(170.0, d.length() + 40.0)
	_enter("skill")
	skill_used.emit(id, ult_name() if is_ult else skill2_name(), is_ult)
	return ""


func add_ult(n: float) -> void:
	if not knows_ult():
		return
	ult = min(100.0, ult + n)


## 지시에 드는 기력·마나
func cost() -> float:
	return float(_w.get("cost", 0.0))


## 지시: 그 몬스터에게 맡은 일을 한다. 받을 수 없으면 거짓(기력·마나가 모자라면 "모자람").
func self_duty() -> bool:
	return _w.get("self_duty", false)


func order(foe: Node2D) -> bool:
	if self_duty():
		foe = leader
	if duty_left > 0.0 or state == "duty" or foe == null:
		return false
	if res < cost():
		return false
	res -= cost()
	_foe = foe
	_done = false
	_enter("duty")
	duty_left = float(_w["duty_rest"])
	event.emit(id, "지시")
	return true


func _process(delta: float) -> void:
	_t += delta
	_st += delta
	_rest = max(0.0, _rest - delta)
	duty_left = max(0.0, duty_left - delta)
	guard_t = max(0.0, guard_t - delta)
	if state != "duty" and state != "skill":
		res = min(res_max, res + float(_w.get("regen", 8.0)) * delta)
	_behind.set_shader_parameter("feet_y", global_position.y)
	if leader == null:
		return
	# 너무 멀어지면(막혀서 못 따라오면) 곁으로 옮긴다
	if position.distance_to(leader.position) > 330.0:
		snap_to_leader()
	match state:
		"follow": _do_follow(delta)
		"act": _do_act(delta, false)
		"duty": _do_act(delta, true)
		"skill": _do_skill(delta)
	_show()


func _do_follow(delta: float) -> void:
	_moving = false
	if guard_t > 0.0:
		var spot: Vector2 = leader.position + _guard_dir * 30.0
		var to_spot := spot - position
		if to_spot.length() > 6.0:
			_walk(to_spot.normalized() * SPEED * 2.2 * delta)
		_face(_guard_dir)
		return
	var foe := _nearest_foe()
	if foe and _rest <= 0.0:
		var d: Vector2 = foe.global_position - global_position
		if d.length() <= float(_w["range"]) + foe.radius:
			_foe = foe
			_done = false
			_face(d)
			_enter("act")
			return
		if not _w["ranged"]:
			_walk(d.normalized() * SPEED * 1.15 * delta)
			return
	var goal: Vector2 = leader.position + _w["slot"]
	var to := goal - position
	var dist := to.length()
	if dist > (6.0 if _chase else 16.0):
		_chase = true
		# 멀수록 빨리 걷는다(24픽셀이면 제 걸음). 주인공과 같은 빠르기가 되는 거리에서 나란히 걸어서
		# 따라붙었다 멈췄다를 되풀이하지 않는다(걷는 그림과 선 그림이 번갈아 깜빡이면 흐려 보인다)
		var sp: float = SPEED * clampf(dist / 24.0, 0.35, 1.6)
		_walk(to.normalized() * minf(sp * delta, dist))
	else:
		_chase = false
		if leader.get("facing") != null and not _moving:
			_facing = leader.facing


func _do_act(delta: float, duty: bool) -> void:
	_moving = false
	var total: float = _w["duty_time"] if duty else _w["act_time"]
	var hit_at: float = _w["duty_hit"] if duty else _w["act_hit"]
	if self_duty() and duty:
		# 미나리·루루: 제자리에서 주인공에게 한다
		_face(Vector2.DOWN)
		if not _done and _st >= hit_at:
			_done = true
			_strike(true)
		if _st >= total:
			_rest = float(_w["every"])
			_enter("follow")
		return
	var alive: bool = is_instance_valid(_foe) and _foe.state != "dying"
	if duty and id == "dolsoe":
		if alive:
			_guard_dir = (_foe.global_position - leader.position).normalized()
		var spot: Vector2 = leader.position + _guard_dir * 30.0
		if position.distance_to(spot) > 6.0:
			_walk((spot - position).normalized() * SPEED * 2.6 * delta)
			_moving = false
		_face(_guard_dir)
		if not _done and _st >= hit_at:
			_done = true
			guard(4.0, _guard_dir)
		if _st >= total:
			_rest = float(_w["every"])
			_enter("follow")
		return
	if alive:
		var d: Vector2 = _foe.global_position - global_position
		# 철수는 지시를 받으면 먼저 달려가서 붙는다
		var near: float = 30.0 + _foe.radius
		if duty and not _w["ranged"] and d.length() > near and _st < 1.2 and not _done:
			_walk(d.normalized() * SPEED * 2.0 * delta)
			_moving = false
			_st = 0.0 if d.length() > near + 4.0 else _st
			if d.length() > near + 4.0:
				_show_run()
				return
		if _st < hit_at:
			_face(d)
	if not _done and _st >= hit_at:
		_done = true
		if alive:
			_strike(duty)
	if _st >= total:
		_rest = float(_w["every"])
		_enter("follow")


## 둘째 기술과 필살기
func _do_skill(delta: float) -> void:
	_moving = false
	var hit_at := 0.35
	var total := 0.8
	if id == "chulsu" and _skill == "ult":
		# 기사의 돌격: 노린 쪽으로 곧게 달려 지나가며 길 위의 적을 모두 친다
		hit_at = 0.05
		total = 0.75
		var f: float = clamp(_st / 0.45, 0.0, 1.0)
		var n: Vector2 = _dash_from.lerp(_dash_to, f)
		if not can_walk.is_valid() or can_walk.call(n):
			position = n
		if f < 1.0:
			skill_hit.emit("charge", global_position, (_dash_to - _dash_from).normalized())
			_show_run()
			return
	# 방패 들이밀기: 먼저 적에게 달려가 붙는다
	if id == "chulsu" and _skill == "skill2" and not _done and is_instance_valid(_foe) and _foe != leader:
		var d: Vector2 = _foe.global_position - global_position
		var near: float = 32.0 + _foe.radius
		if d.length() > near and _st < 1.5:
			_walk(d.normalized() * SPEED * 2.2 * delta)
			_moving = false
			_face(d)
			if d.length() > near + 4.0:
				_st = min(_st, 0.0)
				_show_run()
				return
	if not _done and _st >= hit_at:
		_done = true
		var dir: Vector2 = Vector2.from_angle(_facing * PI / 4.0)
		if is_instance_valid(_foe):
			dir = (_foe.global_position - global_position).normalized()
		match [id, _skill]:
			["chulsu", "skill2"]: skill_hit.emit("shove", global_position, dir)
			["bonggu", "skill2"]:
				# 세 발 쏘기: 가까운 적 셋에게(모자라면 같은 적에게) 한 발씩. 하나는 꼭 빗나간다
				var foes: Array = []
				for m: Variant in get_monsters.call():
					if is_instance_valid(m) and m.state != "dying" and m.global_position.distance_to(global_position) < 200.0:
						foes.append(m)
				foes.sort_custom(func(a: Node2D, b: Node2D) -> bool: return a.global_position.distance_to(global_position) < b.global_position.distance_to(global_position))
				if foes.is_empty() and is_instance_valid(_foe):
					foes = [_foe]
				var miss_at := randi() % 3
				for k in 3:
					if foes.is_empty():
						break
					shoot.call(global_position + Vector2(0, -24), foes[k % foes.size()], 12, k != miss_at, false, id)
			["bonggu", "ult"]: skill_hit.emit("meteor", leader.global_position, dir)
			["minari", "skill2"]: skill_hit.emit("herb_rain", leader.global_position, dir)
			["minari", "ult"]: skill_hit.emit("bloom", leader.global_position, dir)
			["lulu", "skill2"]: skill_hit.emit("beat", leader.global_position, dir)
			["nana", "skill2"]: skill_hit.emit("swipe", leader.global_position, dir)
			["nana", "ult"]: skill_hit.emit("shadow", leader.global_position, dir)
			["lulu", "ult"]: skill_hit.emit("march", leader.global_position, dir)
			["dolsoe", "skill2"]: skill_hit.emit("taunt", global_position, dir)
			["kkubeok", "skill2"]: skill_hit.emit("sleepmist", leader.global_position, dir)
			["kkubeok", "ult"]: skill_hit.emit("starfall", leader.global_position, dir)
			["dolsoe", "ult"]:
				guard(8.0, dir)
				skill_hit.emit("oath", global_position, dir)
	if _st >= total:
		_rest = 0.4
		_skill = ""
		_enter("follow")


func _strike(duty: bool) -> void:
	add_ult(9.0 if duty else 5.0)
	if duty and self_duty():
		Sound.play({"minari": "fx_heal", "lulu": "cheer"}.get(id, ""), -3.0, 0.05, global_position)
		skill_hit.emit({"minari": "cure", "lulu": "cheer", "nana": "find"}[id], leader.global_position, Vector2.ZERO)
		return
	var dmg: int = (int(_w["duty_damage"]) if duty else int(_w["damage"])) + bonus()
	if not duty:
		dmg = maxi(1, int(round(dmg * BASIC_CUT)))    # 평소 공격은 거들기만: 잡는 건 주인공 몫
	if _w["ranged"]:
		var sure: bool = duty or randf() >= float(_w["miss"])
		shoot.call(global_position + Vector2(0, -24), _foe, dmg, sure, duty, id)
		return
	if _foe.global_position.distance_to(global_position) > 46.0 + _foe.radius:
		return
	Sound.play("swing", -6.0, 0.1, global_position)
	if _foe.take_hit(dmg, global_position, 150.0 if duty else 30.0, "smash" if duty else "blunt"):
		say_damage.call(str(dmg), _foe.global_position + Vector2(0, -26), Color(1, 0.8, 0.5))
		if duty:
			_foe.stun(1.4)       # 내리치기에 맞으면 잠깐 어지러워한다


## 막아서기: 그쪽을 보고 sec초 동안 날아오는 것을 받아 낸다(world가 guard_t를 본다)
func guard(sec: float, dir: Vector2) -> void:
	guard_t = max(guard_t, sec)
	if dir.length() > 0.01:
		_guard_dir = dir.normalized()
	add_ult(4.0)


## 날아오던 것을 막았다: 막는 그림을 잠깐 보인다
func blocked_one() -> void:
	Sound.play("parry", -2.0, 0.08, global_position)
	add_ult(6.0)
	if state == "follow":
		_enter("duty")
		_done = true
		duty_left = max(duty_left, 0.3)
	event.emit(id, "막음")


func _nearest_foe() -> Node2D:
	var best: Node2D = null
	var best_d := 170.0           # 주인공에게서 이 안에 있는 몬스터만 상대한다
	for m: Variant in get_monsters.call():
		if not is_instance_valid(m) or m.state == "dying":
			continue
		var d: float = m.global_position.distance_to(leader.global_position)
		if d < best_d:
			best_d = d
			best = m
	return best


func _walk(v: Vector2) -> void:
	var n := position + v
	if not can_walk.is_valid() or can_walk.call(n):
		position = n
	elif can_walk.call(position + Vector2(v.x, 0)):
		position.x += v.x
	elif can_walk.call(position + Vector2(0, v.y)):
		position.y += v.y
	_face(v)
	_moving = true


func _face(v: Vector2) -> void:
	if v.length() > 0.01:
		_facing = int(round(v.angle() / (PI / 4.0))) & 7


func _enter(s: String) -> void:
	state = s
	_st = 0.0


func _sheet(n: int) -> Texture2D:
	if not _sheets.has(n):
		_sheets[n] = load(String(_w["sheet"]) % n)
	return _sheets[n]


func _show_run() -> void:
	var d: Array = DIRS[_facing]
	var a: Array = _w["walk"][d[0]]
	_put(a[0], a[1], int(_t * 12.0) % 4, d[1])


func _show() -> void:
	var d: Array = DIRS[_facing]
	var key: String = d[0]
	if state == "act" or state == "duty" or state == "skill":
		var table: Dictionary = _w["act"] if state == "act" else _w["duty"]
		var total: float = _w["act_time"] if state == "act" else (0.8 if state == "skill" else _w["duty_time"])
		var a: Array = table[key]
		_put(a[0], a[1], min(3, int(_st / total * 4.0)), d[1])
	elif _moving:
		var a: Array = _w["walk"][key]
		_put(a[0], a[1], int(_t * 8.0) % 4, d[1])
	elif key == "U":
		_put(_w["idle_up"][0], _w["idle_up"][1], 0, false)
	else:
		_put(_w["idle"][0], _w["idle"][1], ["D", "DR", "R", "UR"].find(key), d[1])


func _put(sheet: int, row: int, col: int, flip: bool) -> void:
	_sprite.texture = _sheet(sheet)
	_sprite.region_rect = Rect2(col * F, row * F, F, F)
	_sprite.flip_h = flip
