extends Node2D
## 구역(마을, 들판)을 걸어 다니며 사람에게 말을 걸고, 문을 지나 옆 구역으로 넘어간다.
## 장면 파일은 이 스크립트 하나만 달고, 나머지는 여기서 코드로 만든다.

const Util := preload("res://core/util.gd")
const Player := preload("res://world/player.gd")
const Npc := preload("res://world/npc.gd")
const DialogueBox := preload("res://talk/dialogue_box.gd")
const Ambient := preload("res://world/ambient.gd")
const Areas := preload("res://world/areas.gd")
const Monster := preload("res://battle/monster.gd")
const Companion := preload("res://battle/companion.gd")
const Arrow := preload("res://battle/arrow.gd")
const KingSlime := preload("res://battle/boss_kingslime.gd")
const ShroomKing := preload("res://battle/boss_shroomking.gd")
const CatBoss := preload("res://battle/boss_catboss.gd")
const Turtle := preload("res://battle/boss_turtle.gd")
const Story3 := preload("res://world/story3.gd")
const Story4 := preload("res://world/story4.gd")
const Story5 := preload("res://world/story5.gd")
const Story6 := preload("res://world/story6.gd")
const Injoo := preload("res://battle/boss_injoo.gd")
const Story7 := preload("res://world/story7.gd")
const Story8 := preload("res://world/story8.gd")
const Story9 := preload("res://world/story9.gd")
const Story10 := preload("res://world/story10.gd")
const Gyeoksik := preload("res://battle/boss_gyeoksik.gd")
const PalaceGuard := preload("res://world/palace_guard.gd")
const Story11 := preload("res://world/story11.gd")
const Story12 := preload("res://world/story12.gd")
const Gukjang := preload("res://battle/boss_gukjang.gd")
const Staple := preload("res://battle/boss_staple.gd")
const Octo := preload("res://battle/boss_octo.gd")
const FogKing := preload("res://battle/boss_fogking.gd")
const FOG_AREAS := ["fogroad", "nebel", "sandbar", "wispmarsh", "fognest"]    ## 5-5 전까지 잿빛 안개
const Golem := preload("res://battle/boss_golem.gd")
const Yeti := preload("res://battle/boss_yeti.gd")
const Snowball := preload("res://battle/snowball.gd")
## 동료 얼굴 번호(얼굴 판: 0–9 첫 판, 10– 2장, 20– 3장, 30– 4장)
const FACE := {"chulsu": 1, "bonggu": 2, "minari": 10, "lulu": 11, "nana": 20, "dolsoe": 30, "kkubeok": 40}
const Story2 := preload("res://world/story2.gd")
const Story := preload("res://world/story.gd")
const Hud := preload("res://ui/hud.gd")
const Quests := preload("res://world/quests.gd")
const Shop := preload("res://world/shop.gd")
const Screen := preload("res://core/screen.gd")
const Sound := preload("res://core/sound.gd")
## 구역마다 발소리와 음악(앞에서부터 있는 곡). 음악 파일은 sound/bgm/<이름>.mp3(수노)
const AREA_SOUND := {
	"town": ["step_dirt", ["03_elmheim"]], "west": ["step_grass", ["04_field"]], "north": ["step_grass", ["04_field"]], "east": ["step_grass", ["04_field"]],
	"morel": ["step_dirt", ["05_morel", "03_elmheim"]], "forest": ["step_forest", ["06_forest", "04_field"]], "valley": ["step_forest", ["06_forest", "04_field"]],
	"shroomnest": ["step_forest", ["06_forest", "04_field"]],
	"oasis": ["step_dirt", ["07_oasis", "03_elmheim"]], "dunes": ["step_dirt", ["08_desert", "04_field"]], "canyon": ["step_dirt", ["08_desert", "04_field"]],
	"ruin": ["step_stone", ["08_desert", "04_field"]], "turtlenest": ["step_dirt", ["08_desert", "04_field"]],
	"termen": ["step_snow", ["09_termen", "03_elmheim"]], "snowfield": ["step_snow", ["10_snow", "04_field"]], "penguinice": ["step_snow", ["10_snow", "04_field"]],
	"bathill": ["step_snow", ["10_snow", "04_field"]], "yetinest": ["step_snow", ["10_snow", "04_field"]], "icecave": ["step_stone", ["10_snow", "04_field"]],
	"nebel": ["step_wood", ["11_nebel", "03_elmheim"]], "fogroad": ["step_dirt", ["12_lake", "04_field"]], "sandbar": ["step_dirt", ["12_lake", "04_field"]],
	"wispmarsh": ["step_wet", ["12_lake", "04_field"]], "temple": ["step_wet", ["13_temple", "12_lake", "04_field"]], "fognest": ["step_grass", ["13_temple", "12_lake", "04_field"]],
	"waitshore": ["step_grass", ["14_waitvil", "04_field"]], "waitvil": ["step_dirt", ["14_waitvil", "03_elmheim"]], "garlic": ["step_grass", ["04_field"]],
	"highway": ["step_stone", ["04_field"]], "checkpoint": ["step_stone", ["14_waitvil", "04_field"]],
	"capital": ["step_stone", ["15_capital", "03_elmheim"]], "hall": ["step_stone", ["16_bureau", "15_capital"]],
	"archive": ["step_wood", ["16_bureau"]], "archive11": ["step_wood", ["16_bureau"]], "archive12": ["step_wood", ["16_bureau"]],
	"office8": ["step_wood", ["16_bureau"]], "office11": ["step_wood", ["16_bureau"]],
	"office": ["step_wood", ["02_office", "16_bureau"]],
	"palace": ["step_stone", ["17_palace", "15_capital"]], "palhall": ["step_wood", ["17_palace", "15_capital"]], "luluroom": ["step_wood", ["17_palace", "15_capital"]],
}
## 한 장 그림이 뜰 때 내는 소리
const PIC_SOUND := {"subway": "subway_depart", "elevator_down": "elevator_down", "approve12": "band_release", "callboard12": "callboard_flip",
	"farewell12": "steel_door", "opendoor12": "steel_door", "onsen_night": "onsen_splash", "bonfire_night": "campfire", "home12": "phone_on"}
const BOARD_AT := Vector2(1042, 588)      ## 게시판 앞

const MAP_SIZE := Vector2(1920, 1080)
const TALK_RANGE := 46.0

var player: Node2D
var box: Control
var npcs: Array = []
var chapter: Dictionary
var talked := {}              ## 말을 건 사람 (저장됨)
var area_id := ""             ## 지금 있는 구역
var monsters: Array = []
var kills := {}               ## 종류별로 쓰러뜨린 수 (저장됨)
var gold := 0
var play_sec := 0.0          ## 이 저장으로 논 시간(초). 메뉴로 멈춘 동안은 세지 않는다
var items := {"pot": 3}       ## 물건 id -> 개수 (물약 "pot" 포함)
var pickups: Array = []       ## 지금 구역에 놓인 주울 물건
var board_open := false
var _near_board := false
var _depart_warned := false
var flags := {}               ## 이야기 표시 (저장됨): 쓰러뜨린 보스 등
var boss: Node2D              ## 이 구역의 보스(없으면 null)
var party: Array = []         ## 같이 다니는 동료(지시 번호 순서). 합류한 사람만 든다
var crew: Array = []          ## 동료 전부(합류 전에는 숨어 있다)

var _areas: Dictionary
var _bg: Sprite2D
var _actors: Node2D
var _ambient: Node2D
var _cam: Camera2D
var _fade: ColorRect
var _title: Label
var _near: Node2D
var _prompt: Label
var _info: Label
var _moving_area := false
var _hp_fill: ColorRect
var _hp_text: Label
var _kill_text: Label
var _float_layer: Node2D
var _slots: Array = []        ## 화면의 동료 칸: {fill, text}
var _boss_info: Dictionary = {}
var _right_held := false       ## 오른쪽 단추를 누른 채인가(끌면 따라간다)
var _repath := 0.0
var _walk_goal := Vector2.INF
var _hand_cursor := false      ## 마우스가 사람 위에 있어 손가락 모양인가
var _guide: Node2D             ## 길 안내 점(guide_trail.gd)
var _boss_back: ColorRect
var _boss_fill: ColorRect
var _boss_name: Label
var _after_talk: Callable     ## 지금 대화가 끝나면 할 일
var _hold := {}               ## 지시 키를 누른 시각: 번호 -> {t, fired}
var _said := {}               ## 이 구역에서 이미 띄운 말풍선
var _battle_lines := {}       ## 대본의 싸우는 중 말풍선: "봉구/빗나감" -> 대사
var _battle_lines2 := {}      ## 2-6 버섯 대왕과 싸우는 중 말풍선
var _battle_lines3 := {}      ## 3-4 냥라오, 3-5 거북과 싸우는 중 말풍선
var _battle_lines4 := {}      ## 4-4 꽁꽁이, 4-6 설인 대장과 싸우는 중 말풍선
var _balls: Array = []        ## 날아가는 눈덩이·얼음덩이
var _battle_lines5 := {}      ## 5-4 먹물, 5-5 뭉게와 싸우는 중 말풍선
var _fog: ColorRect           ## 5장 안개 덮개
var _battle_lines6 := {}      ## 6-7 인주와 싸우는 중 말풍선
var _piles: Array = []        ## 6장: 쓰러져 종이 더미가 된 서류 골렘(볼펜으로 고쳐 쓴다)
var _write_t := 0.0           ## 6장: 지금 쓰고 있는 서류(인주 양식)를 쓴 정도
var _writing_on: Node2D       ## 6장: 지금 고쳐 쓰는 종이 더미
var _write_label: Label       ## 6장: 쓰는 글자가 한 자씩 보이는 곳
var _form_text := ""          ## 6장: 지금 쓰는 글
var _mungge: Sprite2D         ## 5-8부터 주인공 어깨 위의 작은 뭉게
var _road_lines: Array = []   ## 2-5 둥지 가는 길 말풍선
var _night: CanvasModulate    ## 밤(2-8 축제, 2-9 모닥불)
var _near_stone := false      ## 이동석 앞
var _hard_said := 0.0         ## "단단하다"를 너무 자주 띄우지 않게
var _test := false
var _goal: Label              ## 지금 할 일
var _cover: TextureRect       ## 한 장짜리 배경(사무실)
var _intro: Sprite2D          ## 첫 장면의 주인공(앉아서 도장 찍기·졸기)
var _dim: ColorRect           ## 불을 끄면 어두워지는 막
var _intro_tw: Tween          ## 불 끄고 엎드리기(막차로 넘어가면 취소)
var _end_text: Label
var hud: Control
var _walls: Sprite2D          ## F3: 막힌 곳을 붉게 보여 준다(확인용)


func _ready() -> void:
	get_tree().set_auto_accept_quit(false)     # 창 닫기: 저장 결과를 보고 끝낸다(_notification)
	Util.register_input()
	if not ("--test" in OS.get_cmdline_user_args() or "--story" in OS.get_cmdline_user_args() or "--story2" in OS.get_cmdline_user_args() 			or "--story3" in OS.get_cmdline_user_args() or "--story4" in OS.get_cmdline_user_args() or "--story5" in OS.get_cmdline_user_args() or "--story6" in OS.get_cmdline_user_args() or "--story7" in OS.get_cmdline_user_args() or "".join(OS.get_cmdline_user_args()).contains("--clip=")):
		Screen.apply_saved()
	chapter = Util.read_json("res://data/ch01.json")
	chapter["scenes"].append_array(Util.read_json("res://data/ch02.json")["scenes"])     # 장면 번호가 달라서 한 목록에 둔다
	chapter["scenes"].append_array(Util.read_json("res://data/ch03.json")["scenes"])
	chapter["scenes"].append_array(Util.read_json("res://data/ch04.json")["scenes"])
	chapter["scenes"].append_array(Util.read_json("res://data/ch05.json")["scenes"])
	chapter["scenes"].append_array(Util.read_json("res://data/ch06.json")["scenes"])
	chapter["scenes"].append_array(Util.read_json("res://data/ch07.json")["scenes"])
	chapter["scenes"].append_array(Util.read_json("res://data/ch08.json")["scenes"])
	chapter["scenes"].append_array(Util.read_json("res://data/ch09.json")["scenes"])
	chapter["scenes"].append_array(Util.read_json("res://data/ch10.json")["scenes"])
	chapter["scenes"].append_array(Util.read_json("res://data/ch11.json")["scenes"])
	chapter["scenes"].append_array(Util.read_json("res://data/ch12.json")["scenes"])
	_areas = Areas.all()
	var args := OS.get_cmdline_user_args()
	_test = "--test" in args

	_bg = Sprite2D.new()
	_bg.centered = false
	_bg.z_index = -10
	var wind := ShaderMaterial.new()
	wind.shader = load("res://world/wind.gdshader")
	_bg.material = wind
	add_child(_bg)

	_walls = Sprite2D.new()
	_walls.centered = false
	_walls.scale = Vector2(4, 4)
	_walls.z_index = -9
	_walls.visible = false
	add_child(_walls)

	# 사람들은 아래쪽에 있을수록 앞에 그려진다
	_actors = Node2D.new()
	_actors.y_sort_enabled = true
	add_child(_actors)

	player = Player.new()
	player.bounds = Rect2(Vector2(24, 40), MAP_SIZE - Vector2(48, 50))
	_actors.add_child(player)
	player.swung.connect(_on_swung)
	player.skill_hit.connect(_on_player_skill)
	player.skill_started.connect(func(_k: String) -> void:
		for m: Variant in monsters:
			if is_instance_valid(m):
				m.remove_meta("phit"))
	player.died.connect(_on_died)

	for pid: String in ["chulsu", "bonggu", "minari", "lulu", "nana", "dolsoe", "kkubeok"]:
		var c: Node2D = Companion.new()
		_actors.add_child(c)
		c.setup(pid)
		c.leader = player
		c.can_walk = func(q: Vector2) -> bool: return player.can_stand(q)
		c.get_monsters = func() -> Array: return monsters
		c.shoot = _shoot_arrow
		c.say_damage = _float_text
		c.event.connect(_on_companion_event)
		c.skill_used.connect(_on_skill_used)
		c.skill_hit.connect(_on_skill_hit)
		crew.append(c)
	player.status_changed.connect(_on_status)

	# 대본 1-7의 조건 붙은 줄을 말풍선으로 쓴다
	for s: Dictionary in chapter["scenes"]:
		if s["id"] == "1-7":
			for b: Dictionary in s["blocks"]:
				for l: Dictionary in b["lines"]:
					if l["t"] == "say" and l.has("cond"):
						_battle_lines["%s/%s" % [l["who"], l["cond"]]] = l["text"]
	for b: Dictionary in find_scene_blocks("2-6"):
		if String(b["name"]).begins_with("싸우는 중"):
			for l: Dictionary in b["lines"]:
				if l["t"] == "say":
					_battle_lines2["%s/%s" % [l["who"], l.get("cond", "싸움")]] = l["text"]
	for sid: String in ["3-4", "3-5"]:
		for b: Dictionary in find_scene_blocks(sid):
			if String(b["name"]).begins_with("싸우는 중") or String(b["name"]).begins_with("냥라오"):
				for l: Dictionary in b["lines"]:
					if l["t"] == "say" and l.has("cond"):
						_battle_lines3["%s/%s" % [l["who"], l["cond"]]] = l["text"]
	for sid: String in ["5-4", "5-5"]:
		for b: Dictionary in find_scene_blocks(sid):
			for l: Dictionary in b["lines"]:
				if l["t"] == "say" and l.has("cond"):
					_battle_lines5["%s/%s" % [l["who"], l["cond"]]] = l["text"]
	for b: Dictionary in find_scene_blocks("6-7"):
		if String(b["name"]).begins_with("싸우는 중"):
			for l: Dictionary in b["lines"]:
				if l["t"] == "say" and l.has("cond"):
					_battle_lines6["%s/%s" % [l["who"], l["cond"]]] = l["text"]
	for sid: String in ["4-4", "4-6"]:
		for b: Dictionary in find_scene_blocks(sid):
			for l: Dictionary in b["lines"]:
				if l["t"] == "say" and l.has("cond"):
					_battle_lines4["%s/%s" % [l["who"], l["cond"]]] = l["text"]
	_battle_lines3["모래거북 대왕/모래 속으로 숨음"] = _battle_lines3.get("모래거북 대왕/모래 속으로 숨음", "나는… 자리를… 지킨다…")
	for b: Dictionary in find_scene_blocks("2-5"):
		if String(b["name"]).begins_with("둥지 가는 길"):
			for l: Dictionary in b["lines"]:
				if l["t"] == "say":
					_road_lines.append(l)

	_guide = load("res://world/guide_trail.gd").new()     # 목표까지 땅에 빛나는 점
	_guide.w = self
	_guide.z_index = -8
	add_child(_guide)

	_float_layer = Node2D.new()      # 피해 숫자가 뜨는 곳
	_float_layer.z_index = 90
	add_child(_float_layer)

	_cam = Camera2D.new()
	_cam.limit_left = 0
	_cam.limit_top = 0
	_cam.limit_right = int(MAP_SIZE.x)
	_cam.limit_bottom = int(MAP_SIZE.y)
	_cam.position = Vector2(0, -28)
	_cam.position_smoothing_enabled = true
	_cam.position_smoothing_speed = 8.0
	player.add_child(_cam)
	_cam.make_current()

	_prompt = Util.label(11, Color(1, 0.95, 0.7))
	_prompt.add_theme_color_override("font_outline_color", Color.BLACK)
	_prompt.add_theme_constant_override("outline_size", 4)
	_prompt.z_index = 100
	_prompt.visible = false
	add_child(_prompt)

	var ui: Node = CanvasLayer.new()
	add_child(ui)
	box = DialogueBox.new()
	box.z_index = 10             # 동료 칸과 조작 안내 위에 그린다
	ui.add_child(box)
	box.finished.connect(_on_talk_finished)
	box.page_shown.connect(_on_page2)

	_info = Util.label(10, Color(1, 1, 1, 0.85))
	_info.add_theme_color_override("font_outline_color", Color.BLACK)
	_info.add_theme_constant_override("outline_size", 4)
	_info.position = Vector2(8, 6)
	_info.position = Vector2(8, 342)
	_info.text = "걷기 WASD · 베기 마우스 왼쪽/J · 구르기 Space · 지시 1·2 · 말 걸기 F · 막힌 곳 보기 F3"
	ui.add_child(_info)

	# 체력
	var hp_back := ColorRect.new()
	hp_back.color = Color(0.08, 0.07, 0.1, 0.85)
	hp_back.position = Vector2(8, 8)
	hp_back.size = Vector2(124, 12)
	ui.add_child(hp_back)
	_hp_fill = ColorRect.new()
	_hp_fill.color = Color(0.86, 0.26, 0.24)
	_hp_fill.position = Vector2(10, 10)
	_hp_fill.size = Vector2(120, 8)
	ui.add_child(_hp_fill)
	_hp_text = Util.label(9, Color.WHITE)
	_hp_text.add_theme_color_override("font_outline_color", Color.BLACK)
	_hp_text.add_theme_constant_override("outline_size", 3)
	_hp_text.position = Vector2(136, 5)
	ui.add_child(_hp_text)
	_kill_text = Util.label(9, Color(1, 0.95, 0.75))
	_kill_text.add_theme_color_override("font_outline_color", Color.BLACK)
	_kill_text.add_theme_constant_override("outline_size", 3)
	_kill_text.position = Vector2(8, 22)
	ui.add_child(_kill_text)

	# 보스 체력(보스와 싸울 때만 보인다)
	_boss_back = ColorRect.new()
	_boss_back.color = Color(0.08, 0.07, 0.1, 0.85)
	_boss_back.position = Vector2(170, 30)
	_boss_back.size = Vector2(300, 10)
	ui.add_child(_boss_back)
	_boss_fill = ColorRect.new()
	_boss_fill.color = Color(0.45, 0.8, 0.3)
	_boss_fill.position = Vector2(172, 32)
	_boss_fill.size = Vector2(296, 6)
	ui.add_child(_boss_fill)
	_boss_name = Util.label(10, Color(0.9, 1.0, 0.8))
	_boss_name.add_theme_color_override("font_outline_color", Color.BLACK)
	_boss_name.add_theme_constant_override("outline_size", 4)
	_boss_name.position = Vector2(170, 14)
	_boss_name.size = Vector2(300, 14)
	_boss_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ui.add_child(_boss_name)

	# 동료 칸: 얼굴, 지시 번호와 이름, 다시 지시할 수 있을 때까지의 막대
	var faces: Texture2D = load("res://art/portrait/portrait_01.png")
	for i in crew.size():
		var c: Node2D = crew[i]
		var root := Control.new()        # 칸 하나. 합류하면 보이고 자리는 refresh_cast가 정한다
		root.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ui.add_child(root)
		ui = root
		var x := 0.0
		var back := ColorRect.new()
		back.color = Color(0.08, 0.07, 0.1, 0.8)
		back.position = Vector2(x, 296)
		back.size = Vector2(90, 38)
		ui.add_child(back)
		var face := TextureRect.new()
		var at := AtlasTexture.new()
		at.atlas = faces
		var n: int = 1 if c.id == "chulsu" else 2
		at.region = Rect2((n % 3) * 96, (n / 3) * 96 + 8, 96, 80)
		face.texture = at
		face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		face.position = Vector2(x + 2, 298)
		face.size = Vector2(36, 34)
		ui.add_child(face)
		var nm := Util.label(9, Color.WHITE)
		nm.text = c.display_name()
		nm.position = Vector2(x + 40, 297)
		ui.add_child(nm)
		var dn := Util.label(8, Color(1, 0.9, 0.6))
		dn.text = c.duty_name()
		dn.position = Vector2(x + 40, 310)
		ui.add_child(dn)
		var bar := ColorRect.new()
		bar.color = Color(0.25, 0.25, 0.3)
		bar.position = Vector2(x + 40, 325)
		bar.size = Vector2(46, 4)
		ui.add_child(bar)
		var fill := ColorRect.new()
		fill.color = Color(0.5, 0.9, 0.5)
		fill.position = Vector2(x + 40, 325)
		fill.size = Vector2(46, 4)
		ui.add_child(fill)
		_slots.append({"fill": fill, "root": root, "name": nm, "who": c})
		ui = root.get_parent()

	_goal = Util.label(10, Color(1, 0.96, 0.75))
	_goal.add_theme_color_override("font_outline_color", Color.BLACK)
	_goal.add_theme_constant_override("outline_size", 4)
	_goal.position = Vector2(330, 6)
	_goal.size = Vector2(302, 14)
	_goal.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ui.add_child(_goal)

	_cover = TextureRect.new()
	_cover.size = Vector2(640, 360)
	_cover.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_cover.z_index = 5
	_cover.visible = false
	_cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(_cover)

	_end_text = Util.label(22, Color(1, 0.97, 0.85))
	_end_text.add_theme_color_override("font_outline_color", Color(0.1, 0.08, 0.05))
	_end_text.add_theme_constant_override("outline_size", 8)
	_end_text.position = Vector2(0, 130)
	_end_text.size = Vector2(640, 40)
	_end_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_end_text.text = "1장. 막차의 종점. 끝."
	_end_text.modulate.a = 0.0
	ui.add_child(_end_text)

	# 구역 이름: 들어설 때 잠깐 떴다 사라진다
	_title = Util.label(18, Color(1, 0.97, 0.85))
	_title.add_theme_color_override("font_outline_color", Color(0.1, 0.08, 0.05))
	_title.add_theme_constant_override("outline_size", 6)
	_title.position = Vector2(0, 60)
	_title.size = Vector2(640, 30)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.modulate.a = 0.0
	ui.add_child(_title)

	# 예전 화면 틀은 감추고(값은 계속 넣어도 안 보임) 새 화면 틀을 얹는다
	for old: CanvasItem in [_info, _hp_fill, _hp_text, _kill_text, _boss_back, _boss_fill, _boss_name, _goal, _title]:
		old.modulate.a = 0.0
		old.set_meta("hidden_old", true)
	for s: Dictionary in _slots:
		s["root"].modulate.a = 0.0
	hud = Hud.new()
	ui.add_child(hud)
	player.ui_blocks_mouse = func() -> bool: return hud.mouse_on_button() or npc_under_mouse() != null    # 사람을 누르면 베지 않고 말을 건다
	box.get_parent().move_child(box, -1)

	_fade = ColorRect.new()
	_fade.color = Color(0, 0, 0, 0)
	_fade.size = Vector2(640, 360)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.z_index = 20
	ui.add_child(_fade)

	var start_area := "town"
	var start_pos := Vector2.INF
	var story_run := "--story" in args or "--play" in args or "--story2" in args or "--story3" in args or "--story4" in args or "--story5" in args or "--story6" in args or "--story7" in args or "--story8" in args or "--story9" in args or "--story10" in args or "--story11" in args or "--story12" in args or "".join(args).contains("--clip=")
	if _test:
		flags = {"step": "free", "chulsu": true, "bonggu": true}    # 시험: 이야기와 상관없이 다 열어 둔다
		player.learned = {"spin": true, "thrust": true, "slam": true}
		flags["join_lv_chulsu"] = -10
		flags["join_lv_bonggu"] = -10
	elif not story_run:
		var s := Util.load_game()
		if s.get("flags", {}).has("step") and ("--new" not in args or Util.from_title) and not Util.fresh:
			talked = s.get("talked", {})
			kills = s.get("kills", {})
			flags = s.get("flags", {})
			if flags.get("pet9") is Array:
				var pet9: Array = []                # 9장 연명 서명: 저장에서 실수로 읽힌 번호를 정수로, 겹친 것은 빼고(불러올 때마다 쌓이던 것)
				for v: Variant in flags["pet9"]:
					if (v is int or v is float) and int(v) >= 0 and int(v) <= 5 and not int(v) in pet9:
						pet9.append(int(v))
				flags["pet9"] = pet9
			if flags.get("c3_done", false) and flags.get("step", "") == "c3_end":
				flags["step"] = "c4_road"          # 4장 전에 3장을 끝낸 저장: 동쪽 설원 길을 연다
			if flags.get("c4_done", false) and flags.get("step", "") == "c4_end":
				flags["step"] = "c5_road"          # 5장 전에 4장을 끝낸 저장: 얼음벽의 문을 연다
			if flags.get("c5_done", false) and flags.get("step", "") == "c5_end":
				flags["step"] = "c6_road"          # 6장 전에 5장을 끝낸 저장: 뱃사공이 동쪽 기슭으로 건네준다
			if flags.get("c6_done", false) and flags.get("step", "") == "c6_end":
				_open_ch7()                         # 7장 전에 6장을 끝낸 저장: 검문소 쇠창살 문이 열린다
			if flags.get("c7_done", false) and flags.get("step", "") == "c7_end":
				_open_ch8()                         # 8장 전에 7장을 끝낸 저장: 승강기가 문서고로 내려간다
			if flags.get("c8_done", false) and flags.get("step", "") == "c8_end":
				_ch9_pending = true                 # 9장 전에 8장을 끝낸 저장: 여관 「꿀잠」에서 깨어난다
			if flags.get("c9_done", false) and flags.get("step", "") == "c10_sneak" and s.get("area", "") != "town":
				flags["c10_intro_done"] = true      # 예전 판에서 이미 잠입하던 저장(왕도·왕궁 뜰 등): 10-1은 본 것
			if flags.get("c9_done", false) and flags.get("step", "") == "c10_sneak" and s.get("area", "") == "town" and not flags.get("c10_intro_done", false):
				flags["step"] = "c9_end"            # 예전 판: 10-1 도입부 도중 마을에 저장됨 → 10장 도입부부터(왕도로)
			if flags.get("c9_done", false) and flags.get("step", "") == "c9_end":
				_ch10_pending = true                # 10장 전에 9장을 끝낸 저장: 사흘 걸어 왕도의 밤
			if flags.get("c10_done", false) and flags.get("step", "") == "c10_end":
				_ch11_pending = true                # 11장 전에 10장을 끝낸 저장: 관리국 정문 앞 줄
			if flags.get("c11_done", false) and flags.get("step", "") == "c11_end":
				_ch12_pending = true                # 12장 전에 11장을 끝낸 저장: 처리 완료
			if flags.get("step", "") in ["c12_stamp", "c12_farewell"]:
				_ch12_pending = true                # 12-1·12-2 컷신 도중의 저장: 처음부터
			if flags.get("step", "") in ["c12_last", "c12_ending"]:
				flags["step"] = "c12_desk"          # 마지막 한 장·엔딩 도중의 저장: 창구로
			# 예전 저장: 보스를 쓰러뜨린 뒤 승리 대화 중에 꺼서 다음 단계로 못 넘어간 것
			for old: Array in [["boss", "boss_kingslime", "kingslime"], ["c2_boss", "boss_shroomking", "shroomking"], ["c10_boss", "boss_gyeoksik", "gyeoksik"],
					["c3_ruin", "boss_catboss", "catboss"], ["c3_boss", "boss_turtle", "turtle"], ["c4_cave", "boss_golem", "golem"], ["c4_boss", "boss_yeti", "yeti"],
					["c5_temple", "boss_octo", "octo"], ["c5_boss", "boss_fogking", "fogking"], ["c6_highway", "boss_injoo", "injoo"], ["c7_boss", "boss_staple", "staple"]]:
				if flags.get("step", "") == old[0] and flags.get(old[1], false) and not flags.has("boss_win"):
					if old[2] == "staple" and flags.get("c7_guards", false):
						continue                     # 7-7 근위대 장면이 이미 시작됐다(아래에서 그 장면부터)
					flags["boss_win"] = old[2]
			player.exp = int(s.get("exp", 0))
			player.learned = s.get("learned", {})
			gold = int(s.get("gold", 0))
			play_sec = float(s.get("play_sec", 0.0))
			items = s.get("items", {"pot": 3})
			player.set_level(int(s.get("level", 1)))
			player.hp = player.max_hp
			if s.has("x") and _areas.has(s.get("area", "town")):
				start_area = s.get("area", "town")
				start_pos = Vector2(s["x"], s["y"])
			if flags.get("step", "") == "c8_archive" and start_area == "hall":
				start_area = "archive"
				start_pos = _areas["archive"]["start"]
			if flags.get("step", "") == "c10_sneak" and start_area == "town" and flags.get("c10_intro_done", false):
				start_area = "capital"              # 잠입 중 마을 저장(예전 가도 패배): 배편을 찾지 않게 왕도 골목에서
				start_pos = CAP10_START
			if flags.get("c12_done", false) and start_area == "archive12":
				start_area = "town"                 # 엔딩 크레딧 도중의 저장: 끝난 뒤처럼 마을에서
				start_pos = Vector2.INF
			# 보스 승리 장면을 이어 갈 기록: 그 보스가 있던 구역에서 연다(다른 곳에서 저장됐어도)
			if flags.has("boss_win"):
				for aid: String in _areas.keys():
					if String(_areas[aid].get("boss", {}).get("kind", "")) == String(flags["boss_win"]):
						if start_area != aid:
							start_area = aid
							start_pos = _areas[aid]["start"]
						break
			# 다른 장의 컷신 도중 저장(예전 판에서 생김): 그 컷신 첫머리부터 다시
			match String(flags.get("step", "")):
				"c6_end":
					if not flags.get("c6_done", false):
						_resume_scene = "ledger6"        # 6-8 검문소 명부부터
				"c7_boss":
					if flags.get("c7_guards", false) and not flags.get("c7_done", false):
						_resume_scene = "guards7"        # 7-7 근위대부터(열쇠·루루 떠남은 장면 안에서 한 번만 정해진다)
				"c8_end":
					if not flags.get("c8_done", false):
						start_area = "west"
						start_pos = Vector2(560, 540)
						_resume_scene = "meadow8"        # 8-9 풀밭부터
				"c9_end":
					if not flags.get("c9_done", false):
						_resume_scene = "tie9"           # 9-8 넥타이부터
				"c10_room":
					_resume_scene = "room10"             # 10-2 루루의 방부터
				"c10_end":
					if not flags.get("c10_done", false):
						_resume_scene = "close10"        # 10-7 영구 폐쇄부터
				"c2_fest":
					_resume_scene = "fest"           # 축제(2-8)부터. _festival이 모렐 무대 앞으로 옮긴다
				"c8_office":
					if flags.get("c8_met", false):
						flags.erase("c8_met")        # 국장실에 다시 들어서면 8-3부터
						if start_area == "office":
							start_pos = _areas["office"]["start"]
				"c9_inn":
					_ch9_pending = true              # 9-1 여관부터
				"c10_sign", "c10_king":
					_resume_scene = "sign10"         # 10-5 계약서부터
				"c11_line":
					_ch11_pending = true             # 11-1 정문 줄부터
			# 11장 장면 도중의 저장: 이어 갈 수 있는 곳에서 다시 시작한다
			match String(flags.get("step", "")):
				"c11_desk":
					if start_area == "hall":
						start_area = "archive11"
						start_pos = _areas["archive11"]["start"]
				"c11_mungge":
					start_area = "archive11"
					start_pos = _areas["archive11"]["start"]
					_resume11 = "mungge"
				"c11_boss1":
					if start_area != "office11":
						start_area = "archive11"
						start_pos = DOOR11
				"c11_boss2":
					flags["step"] = "c11_boss1"      # 2단계 도중: 국장실 문 앞에서 국장전 처음부터(지고 다시 하는 것과 같다)
					flags["bench"] = BENCH11.duplicate()   # 연계 중 한 명만 나와 있던 편성을 국장전 셋으로
					start_area = "archive11"
					start_pos = DOOR11
				"c11_drawer":
					start_area = "office11"
					start_pos = _areas["office11"]["start"]
					_resume11 = "drawer"
				"c11_end":
					if not flags.get("c11_done", false):
						start_area = "office11"
						start_pos = _areas["office11"]["start"]
						_resume11 = "dawn"
	if "--story2" in args:
		# 2장 시험: 1장을 끝낸 상태(철수·봉구, Lv 5)로 엘름 평원 동쪽 다리 끝에서 시작한다
		flags = {"step": "end", "chulsu": true, "bonggu": true, "bridge": true, "boss_kingslime": true}
		player.learned = {"spin": true}
		player.set_level(5)
		player.hp = player.max_hp
		start_area = "east"
		start_pos = Vector2(1820, 543)
	if "--story3" in args:
		# 3장 시험: 2장을 끝낸 상태(동료 넷, Lv 9)로 모렐 마을 동쪽 끝에서 시작한다
		flags = {"step": "c2_end", "chulsu": true, "bonggu": true, "minari": true, "lulu": true, "bench": ["bonggu"],
			"bridge": true, "boss_kingslime": true, "boss_shroomking": true, "mushroom_gone": true, "stamp_morel": true}
		player.learned = {"spin": true}
		player.set_level(9)
		player.hp = player.max_hp
		start_area = "morel"
		start_pos = Vector2(1800, 570)
	if "--story4" in args:
		# 4장 시험: 3장을 끝낸 상태(동료 다섯, Lv 13)로 오아시스 동쪽 끝에서 시작한다
		flags = {"step": "c4_road", "chulsu": true, "bonggu": true, "minari": true, "lulu": true, "nana": true, "bench": ["bonggu", "lulu"],
			"bridge": true, "boss_kingslime": true, "boss_shroomking": true, "mushroom_gone": true, "stamp_morel": true,
			"stamp_oasis": true, "boss_catboss": true, "boss_turtle": true, "sandstorm_gone": true, "c3_done": true,
			"gear": {"weapon": "sword3", "armor": "desert"}, "owned": ["sword", "suit", "sword3", "desert"]}
		player.learned = {"spin": true, "thrust": true}
		player.set_level(13)
		player.hp = player.max_hp
		start_area = "oasis"
		start_pos = Vector2(1820, 520)
	if "--story5" in args:
		# 5장 시험: 4장을 끝낸 상태(동료 여섯, Lv 18, 새벽빛 갑옷)로 설인 둥지 얼음벽의 문 앞에서 시작한다
		flags = {"step": "c5_road", "chulsu": true, "bonggu": true, "minari": true, "lulu": true, "nana": true, "dolsoe": true,
			"bench": ["bonggu", "lulu", "nana"], "bridge": true, "boss_kingslime": true, "boss_shroomking": true, "mushroom_gone": true,
			"stamp_morel": true, "stamp_oasis": true, "stamp_termen": true, "boss_catboss": true, "boss_turtle": true, "sandstorm_gone": true,
			"c3_done": true, "boss_golem": true, "boss_yeti": true, "dawn_armor": true, "termen_warm": true, "yeti_door": true, "c4_done": true,
			"gear": {"weapon": "sword4", "armor": "dawn"}, "owned": ["sword", "suit", "sword3", "desert", "sword4", "dawn"]}
		player.learned = {"spin": true, "thrust": true, "slam": true}
		player.set_level(18)
		player.hp = player.max_hp
		start_area = "yetinest"
		start_pos = Vector2(1500, 700)
	if "--story6" in args:
		# 6장 시험: 5장을 끝낸 상태(동료 일곱, Lv 22, 새벽빛 검·갑옷, 어깨의 뭉게)로 네벨 나루터 뱃사공 앞에서 시작한다
		flags = {"step": "c6_road", "chulsu": true, "bonggu": true, "minari": true, "lulu": true, "nana": true, "dolsoe": true, "kkubeok": true,
			"bench": ["bonggu", "lulu", "nana", "kkubeok"], "bridge": true, "boss_kingslime": true, "boss_shroomking": true, "mushroom_gone": true,
			"stamp_morel": true, "stamp_oasis": true, "stamp_termen": true, "stamp_nebel": true, "boss_catboss": true, "boss_turtle": true,
			"sandstorm_gone": true, "c3_done": true, "boss_golem": true, "boss_yeti": true, "dawn_armor": true, "termen_warm": true, "yeti_door": true,
			"c4_done": true, "boss_octo": true, "dawn_sword": true, "boss_fogking": true, "fog_gone": true, "c5_done": true, "mungge": true,
			"temple_told": true, "fog_told": true, "kku_wake": 3,
			"gear": {"weapon": "dawnsword", "armor": "dawn"}, "owned": ["sword", "suit", "sword3", "desert", "sword4", "dawn", "dawnsword"]}
		player.learned = {"spin": true, "thrust": true, "slam": true}
		player.set_level(22)
		player.hp = player.max_hp
		start_area = "nebel"
		start_pos = Vector2(1190, 640)
	if "--story7" in args:
		# 7장 시험: 6장을 끝낸 상태(동료 일곱, Lv 22, 볼펜)로 검문소 쇠창살 문 앞에서 시작한다
		flags = {"step": "c7_road", "c7_gate": true, "chulsu": true, "bonggu": true, "minari": true, "lulu": true, "nana": true, "dolsoe": true, "kkubeok": true,
			"bench": ["minari", "lulu", "kkubeok", "chulsu"], "bridge": true, "boss_kingslime": true, "boss_shroomking": true, "mushroom_gone": true,
			"stamp_morel": true, "stamp_oasis": true, "stamp_termen": true, "stamp_nebel": true, "boss_catboss": true, "boss_turtle": true,
			"sandstorm_gone": true, "c3_done": true, "boss_golem": true, "boss_yeti": true, "dawn_armor": true, "termen_warm": true, "yeti_door": true,
			"c4_done": true, "boss_octo": true, "dawn_sword": true, "boss_fogking": true, "fog_gone": true, "c5_done": true, "mungge": true,
			"temple_told": true, "fog_told": true, "kku_wake": 3, "gu_met": true, "hwang_quest": true, "hwang_done": true, "hg_quest": true, "hg_done": true,
			"bonfire": true, "pen": true, "golem_met": true, "capital_seen": true, "boss_injoo": true, "c6_done": true, "c6_hello": true, "c6_road_said": true,
			"gear": {"weapon": "dawnsword", "armor": "dawn"}, "owned": ["sword", "suit", "sword3", "desert", "sword4", "dawn", "dawnsword"]}
		items = {"pot": 8, "ticket": 1, "pen": 1, "lunch": 1, "lid": 1, "parcel": 1}
		gold = 900
		player.learned = {"spin": true, "thrust": true, "slam": true}
		player.set_level(22)
		player.hp = player.max_hp
		start_area = "checkpoint"
		start_pos = Vector2(1480, 745)
	if "--story8" in args:
		# 8장 시험: 7장을 끝낸 상태(동료 여섯, 루루 떠남, Lv 23)로 문서고 승강기 앞에서 시작한다
		flags = {"step": "c8_archive", "c8_lift": true, "c7_done": true, "lulu": false, "lulu_left": true, "chulsu": true, "bonggu": true, "minari": true,
			"nana": true, "dolsoe": true, "kkubeok": true, "bench": ["minari", "kkubeok", "chulsu"], "bridge": true, "boss_kingslime": true,
			"boss_shroomking": true, "mushroom_gone": true, "stamp_morel": true, "stamp_oasis": true, "stamp_termen": true, "stamp_nebel": true,
			"boss_catboss": true, "boss_turtle": true, "sandstorm_gone": true, "c3_done": true, "boss_golem": true, "boss_yeti": true, "dawn_armor": true,
			"termen_warm": true, "yeti_door": true, "c4_done": true, "boss_octo": true, "dawn_sword": true, "boss_fogking": true, "fog_gone": true,
			"c5_done": true, "mungge": true, "kku_wake": 3, "pen": true, "boss_injoo": true, "c6_done": true, "c7_gate": true, "c7_hello": true,
			"c7_hall_in": true, "c7_reason": true, "c7_q": 7, "boss_staple": true,
			"gear": {"weapon": "dawnsword", "armor": "dawn"}, "owned": ["sword", "suit", "sword3", "desert", "sword4", "dawn", "dawnsword"]}
		items = {"pot": 8, "pen": 1, "lunch": 1, "lid": 1, "parcel": 1, "receipt": 1, "files": 1, "flag": 1, "liftkey": 1}
		gold = 2300
		player.learned = {"spin": true, "thrust": true, "slam": true}
		player.set_level(23)
		player.hp = player.max_hp
		start_area = "archive"
		start_pos = Vector2(250, 320)
	if "--story9" in args:
		# 9장 시험: 8장을 끝낸 상태(풀밭에 혼자, 동료 흩어짐, 검 회수, Lv 23)
		flags = {"step": "c8_end", "c8_done": true, "c7_done": true, "lulu": false, "lulu_left": true, "chulsu": false, "bonggu": false, "minari": false,
			"nana": false, "dolsoe": false, "kkubeok": false, "bench": [], "gone8": ["chulsu", "bonggu", "minari", "nana", "dolsoe", "kkubeok"],
			"join_lv_chulsu": 1, "join_lv_bonggu": 2, "join_lv_minari": 6, "join_lv_nana": 9, "join_lv_dolsoe": 13, "join_lv_kkubeok": 16,
			"bridge": true, "boss_kingslime": true, "boss_shroomking": true, "mushroom_gone": true, "stamp_morel": true, "stamp_oasis": true,
			"boss_catboss": true, "boss_turtle": true, "sandstorm_gone": true, "c3_done": true, "boss_golem": true, "boss_yeti": true, "dawn_armor": true,
			"termen_warm": true, "yeti_door": true, "c4_done": true, "boss_octo": true, "dawn_sword": true, "boss_fogking": true, "fog_gone": true,
			"c5_done": true, "mungge": false, "kku_wake": 3, "pen": true, "boss_injoo": true, "c6_done": true, "c7_gate": true, "boss_staple": true,
			"no_sword": true, "phone_dead": true, "c8_done_v": true,
			"gear": {"weapon": "dawnsword", "armor": "dawn"}, "owned": ["sword", "suit", "sword3", "desert", "sword4", "dawn", "dawnsword"]}
		items = {"pot": 8, "pen": 1, "lunch": 1, "lid": 1, "parcel": 1, "flag": 1, "anyone": 1, "mform": 1}
		gold = 2300
		player.learned = {"spin": true, "thrust": true, "slam": true}
		player.set_level(23)
		player.hp = player.max_hp
		start_area = "west"
		start_pos = Vector2(560, 540)
	if "--story10" in args:
		# 10장 시험: 9장을 끝낸 상태(엘름하임, 동료 여섯 + 뭉게, 나무 검, 새벽빛 갑옷, Lv 23)
		flags = {"step": "c9_end", "c9_done": true, "c8_done": true, "c7_done": true, "lulu": false, "lulu_left": true, "chulsu": true, "bonggu": true, "minari": true,
			"nana": true, "dolsoe": true, "kkubeok": true, "bench": ["minari", "nana", "dolsoe"],
			"join_lv_chulsu": 1, "join_lv_bonggu": 2, "join_lv_minari": 6, "join_lv_nana": 9, "join_lv_dolsoe": 13, "join_lv_kkubeok": 16, "join_lv_lulu": 4,
			"bridge": true, "boss_kingslime": true, "boss_shroomking": true, "mushroom_gone": true, "stamp_morel": true, "stamp_oasis": true,
			"stamp_termen": true, "stamp_nebel": true,
			"boss_catboss": true, "boss_turtle": true, "sandstorm_gone": true, "c3_done": true, "boss_golem": true, "boss_yeti": true, "dawn_armor": true,
			"termen_warm": true, "yeti_door": true, "c4_done": true, "boss_octo": true, "dawn_sword": true, "boss_fogking": true, "fog_gone": true,
			"c5_done": true, "mungge": true, "kku_wake": 3, "pen": true, "boss_injoo": true, "c6_done": true, "c7_gate": true, "boss_staple": true,
			"no_sword": false, "wood_sword": true, "phone_dead": true, "pet9": [0, 1, 2, 3, 4, 5],
			"gear": {"weapon": "woodsword", "armor": "dawn"}, "owned": ["sword", "suit", "sword3", "desert", "sword4", "dawn", "dawnsword", "woodsword"]}
		items = {"pot": 8, "pen": 1, "lunch": 1, "lid": 1, "parcel": 1, "flag": 1, "files": 1, "ledger": 1, "woodsword": 1}
		gold = 2300
		player.learned = {"spin": true, "thrust": true, "slam": true}
		player.set_level(23)
		player.hp = player.max_hp
		start_area = "town"
		start_pos = Vector2(540, 530)
	if "--story11" in args:
		# 11장 시험: 10장을 끝낸 상태(왕도 새벽 전, 동료 일곱 + 뭉게)
		flags = {"step": "c10_end", "c10_done": true, "c9_done": true, "boss_gyeoksik": true, "c8_done": true, "c7_done": true, "lulu": true, "chulsu": true, "bonggu": true, "minari": true,
			"nana": true, "dolsoe": true, "kkubeok": true, "bench": ["minari", "nana", "dolsoe"],
			"join_lv_chulsu": 1, "join_lv_bonggu": 2, "join_lv_minari": 6, "join_lv_nana": 9, "join_lv_dolsoe": 13, "join_lv_kkubeok": 16, "join_lv_lulu": 4,
			"bridge": true, "boss_kingslime": true, "boss_shroomking": true, "mushroom_gone": true, "stamp_morel": true, "stamp_oasis": true,
			"stamp_termen": true, "stamp_nebel": true,
			"boss_catboss": true, "boss_turtle": true, "sandstorm_gone": true, "c3_done": true, "boss_golem": true, "boss_yeti": true, "dawn_armor": true,
			"termen_warm": true, "yeti_door": true, "c4_done": true, "boss_octo": true, "dawn_sword": true, "boss_fogking": true, "fog_gone": true,
			"c5_done": true, "mungge": true, "kku_wake": 3, "pen": true, "boss_injoo": true, "c6_done": true, "c7_gate": true, "boss_staple": true,
			"no_sword": false, "wood_sword": true, "phone_dead": true, "pet9": [0, 1, 2, 3, 4, 5],
			"gear": {"weapon": "woodsword", "armor": "dawn"}, "owned": ["sword", "suit", "sword3", "desert", "sword4", "dawn", "dawnsword", "woodsword"]}
		items = {"pot": 8, "pen": 1, "lunch": 1, "lid": 1, "parcel": 1, "flag": 1, "files": 1, "ledger": 1, "woodsword": 1}
		gold = 2300
		player.learned = {"spin": true, "thrust": true, "slam": true}
		player.set_level(23)
		player.hp = player.max_hp
		start_area = "capital"
		start_pos = Vector2(1050, 200)
	if "--story12" in args:
		# 11장 시험: 10장을 끝낸 상태(왕도 새벽 전, 동료 일곱 + 뭉게)
		flags = {"step": "c11_end", "c11_done": true, "c10_done": true, "c9_done": true, "boss_gyeoksik": true, "c8_done": true, "c7_done": true, "lulu": true, "chulsu": true, "bonggu": true, "minari": true,
			"nana": true, "dolsoe": true, "kkubeok": true, "bench": ["minari", "nana", "dolsoe"],
			"join_lv_chulsu": 1, "join_lv_bonggu": 2, "join_lv_minari": 6, "join_lv_nana": 9, "join_lv_dolsoe": 13, "join_lv_kkubeok": 16, "join_lv_lulu": 4,
			"bridge": true, "boss_kingslime": true, "boss_shroomking": true, "mushroom_gone": true, "stamp_morel": true, "stamp_oasis": true,
			"stamp_termen": true, "stamp_nebel": true,
			"boss_catboss": true, "boss_turtle": true, "sandstorm_gone": true, "c3_done": true, "boss_golem": true, "boss_yeti": true, "dawn_armor": true,
			"termen_warm": true, "yeti_door": true, "c4_done": true, "boss_octo": true, "dawn_sword": true, "boss_fogking": true, "fog_gone": true,
			"c5_done": true, "mungge": true, "kku_wake": 3, "pen": true, "boss_injoo": true, "c6_done": true, "c7_gate": true, "boss_staple": true,
			"no_sword": false, "wood_sword": true, "phone_dead": true, "pet9": [0, 1, 2, 3, 4, 5],
			"gear": {"weapon": "woodsword", "armor": "dawn"}, "owned": ["sword", "suit", "sword3", "desert", "sword4", "dawn", "dawnsword", "woodsword"]}
		items = {"pot": 8, "pen": 1, "lunch": 1, "lid": 1, "parcel": 1, "flag": 1, "files": 1, "ledger": 1, "woodsword": 1}
		gold = 2300
		player.learned = {"spin": true, "thrust": true, "slam": true}
		player.set_level(23)
		player.hp = player.max_hp
		start_area = "office11"
		start_pos = Vector2(959, 900)
	if "".join(args).contains("--clip=") and not "--clip=intro" in args:
		flags["step"] = "free"         # 매드무비 장면: 첫 장면(사무실)을 건너뛴다
	if not flags.has("step"):
		start_area = "west"
	Shop.apply(self)
	load_area(start_area, start_pos)
	if not flags.has("step"):
		start_intro()
	if Util.is_demo() and Util.demo_over(flags) and not _test:
		_demo_end.call_deferred()              # 체험판: 2장을 끝낸 저장은 더 못 간다
	elif _ch9_pending and not _test:
		_start_ch9.call_deferred()
	if _ch10_pending and not _test:
		_start_ch10.call_deferred()
	if _ch11_pending and not _test:
		_start_ch11.call_deferred()
	if _ch12_pending and not _test:
		_start_ch12.call_deferred()
	if _resume11 != "" and not _test:
		_do_resume11.call_deferred()
	if _resume_scene != "" and not _test:
		_do_resume_scene.call_deferred()
	if flags.has("boss_win") and not _test and not _boss_info.is_empty() and flags.get(_boss_info["flag"], false):
		_resume_boss_win.call_deferred()

	var clip_on := false
	for a_: String in args:
		if a_.begins_with("--clip="):
			clip_on = true
	if clip_on:
		_test = true                 # 매드무비 장면 녹화: 저장하지 않는다
		var mt: Node = load("res://world/montage.gd").new()
		add_child(mt)
		mt.start(self)
	elif "--play" in args:
		_test = true                 # 녹화: 저장하지 않는다
		var ap: Node = load("res://world/autoplay.gd").new()
		add_child(ap)
		ap.start(self)
	elif "--story2" in args:
		_test = true
		_run_story2()
	elif "--story3" in args:
		_test = true
		_run_story3()
	elif "--story4" in args:
		_test = true
		_run_story4()
	elif "--story5" in args:
		_test = true
		_run_story5()
	elif "--story6" in args:
		_test = true
		_run_story6()
	elif "--story7" in args:
		_test = true
		_run_story7()
	elif "--story8" in args:
		_test = true
		_run_story8()
	elif "--story9" in args:
		_test = true
		_run_story9()
	elif "--story10" in args:
		_test = true
		_run_story10()
	elif "--story11" in args:
		_test = true
		_run_story11()
	elif "--story12" in args:
		_test = true
		_run_story12()
	elif "--credits" in args:
		_test = true
		_run_credits()
	elif story_run:
		_test = true
		_run_story()
	elif _test:
		_run_test()
	if "--demo" in args:
		_run_demo()
	for a: String in args:
		if a.begins_with("--shot="):
			_run_shot(a.trim_prefix("--shot="))


## 구역을 연다. at이 없거나 막힌 곳이면 그 구역의 처음 자리에 선다.
func load_area(id: String, at: Vector2 = Vector2.INF, face: int = -1) -> void:
	var a: Dictionary = _areas[id]
	if Util.is_demo() and not ResourceLoader.exists(a["bg"]):
		_demo_end()                        # 체험판에 없는 구역(3장부터)
		return
	area_id = id
	for n: Node2D in npcs:
		n.queue_free()
	npcs.clear()
	for m: Variant in monsters:
		if is_instance_valid(m):
			m.queue_free()
	monsters.clear()
	if _ambient:
		_ambient.queue_free()

	var fixed: String = String(a["bg"]).replace(".png", "_fixed.png")
	var bridge_done: bool = id == "east" and flags.get("bridge", false)
	var morel_open: bool = (id == "morel" and flags.get("mushroom_gone", false)) or (id == "oasis" and flags.get("sandstorm_gone", false)) or (id == "yetinest" and flags.get("yeti_door", false))
	_bg.texture = load(fixed if (bridge_done or morel_open) and ResourceLoader.exists(fixed) else a["bg"])
	if id == "yetinest" and Story.at_least(self, "c9_inn") and Story.step(self) != "free" and ResourceLoader.exists("res://art/bg/yetinest_wall9.png"):
		_bg.texture = load("res://art/bg/yetinest_wall9.png")     # 9-6: 돌쇠와 설인이 얼음벽을 반쯤 허물었다
	player.walk_map = load(a["walk"]).get_image()
	if bridge_done:
		# 고친 다리 위를 걸을 수 있게 지도를 뚫는다
		player.walk_map.fill_rect(Rect2i(1280 / 4, 520 / 4, 640 / 4, 48 / 4), Color.WHITE)
	if morel_open:
		# 거대 버섯이 치워진 동쪽 길(2-8)
		for r: Rect2i in a.get("open_after", []):
			player.walk_map.fill_rect(Rect2i(r.position / 4, r.size / 4), Color.WHITE)
	_show_walls()
	var occ: String = String(a["walk"]).replace("_walk.png", "_occ.png")
	var occ_tex: Texture2D = load(occ) if ResourceLoader.exists(occ) else null
	if bridge_done and occ_tex:
		# 가림 지도는 부서진 다리 그림으로 만든 것이라, 고친 다리 위에서는 가림을 지운다
		var oi: Image = occ_tex.get_image()
		oi.fill_rect(Rect2i(1250 / 2, 440 / 2, 670 / 2, 170 / 2), Color(0, 0, 0, 1))
		occ_tex = ImageTexture.create_from_image(oi)
	player.set_occlusion(occ_tex)
	var snd: Array = AREA_SOUND.get(id, ["step_grass", ["04_field"]])
	player.step_sound = snd[0]
	Sound.area(snd[1])
	player.armed = a["armed"] and not flags.get("no_sword", false)
	player.position = at if at != Vector2.INF and player.can_stand(at) else a["start"]
	if face >= 0:
		player.facing = face
	_cam_base = Vector2.ZERO               # 장면이 옮겨 둔 카메라는 구역을 바꾸면 제자리로
	_cam.offset = Vector2.ZERO
	_cam.reset_smoothing()

	_build_npcs()

	_respawns.clear()
	for d: Dictionary in a.get("monsters", []):
		spawn_monster(d["kind"], d["pos"]).set_meta("respawn", d["pos"])
	for b: Variant in _balls:
		if is_instance_valid(b):
			b.queue_free()
	_balls.clear()
	if boss != null and is_instance_valid(boss):
		boss.queue_free()          # 쓰러뜨린 왕슬라임(녹은 자리)이 다른 구역에 남지 않게
	boss = null
	_boss_info = a.get("boss", {})
	if not _boss_info.is_empty() and not flags.get(_boss_info["flag"], false) and _boss_info["kind"] in ["catboss", "turtle"]:
		boss = CatBoss.new() if _boss_info["kind"] == "catboss" else Turtle.new()
		_actors.add_child(boss)
		boss.setup(_boss_info["pos"])
		if _boss_info["kind"] == "catboss":
			boss.coffins = _boss_info.get("coffins", [])
		boss.target = player
		boss.can_walk = func(q: Vector2) -> bool: return player.can_stand(q)
		boss.summon = spawn_monster
		boss.defeated.connect(_on_boss_defeated)
		boss.half.connect(func() -> void: _say3(boss, boss.display_name() + "/체력이 절반"))
		boss.used.connect(_on_boss3_used)
		monsters.append(boss)
	elif not _boss_info.is_empty() and not flags.get(_boss_info["flag"], false) and _boss_info["kind"] in ["golem", "yeti", "octo", "fogking"]:
		boss = {"golem": Golem, "yeti": Yeti, "octo": Octo, "fogking": FogKing}[_boss_info["kind"]].new()
		_actors.add_child(boss)
		boss.setup(_boss_info["pos"])
		boss.target = player
		boss.can_walk = func(q: Vector2) -> bool: return player.can_stand(q)
		boss.summon = spawn_monster
		boss.defeated.connect(_on_boss_defeated)
		boss.half.connect(func() -> void: _say4(boss, boss.display_name() + "/체력이 절반"))
		boss.used.connect(_on_boss4_used if _boss_info["kind"] in ["golem", "yeti"] else _on_boss5_used)
		boss.throw_ball.connect(func(from: Vector2, to: Vector2, dmg: int, size: float, ice: bool) -> void:
			_spawn_ball(from, to, dmg, size, ice, boss))
		monsters.append(boss)
	elif not _boss_info.is_empty() and not flags.get(_boss_info["flag"], false) and _boss_info["kind"] == "injoo":
		boss = Injoo.new()
		_actors.add_child(boss)
		boss.setup(_boss_info["pos"])
		boss.target = player
		boss.can_walk = func(q: Vector2) -> bool: return player.can_stand(q)
		boss.summon = spawn_monster
		boss.defeated.connect(_on_boss_defeated)
		boss.half.connect(func() -> void: _say6(boss, "검문소장 인주/체력이 절반"))
		boss.used.connect(_on_boss6_used)
		monsters.append(boss)
	elif not _boss_info.is_empty() and not flags.get(_boss_info["flag"], false) and _boss_info["kind"] == "gyeoksik":
		boss = Gyeoksik.new()
		_actors.add_child(boss)
		boss.setup(_boss_info["pos"])
		boss.target = player
		boss.can_walk = func(q: Vector2) -> bool: return player.can_stand(q)
		boss.summon = spawn_monster
		boss.defeated.connect(_on_boss_defeated)
		boss.half.connect(func() -> void: _say_lines10(_lines10_from("체력이 절반") + (_lines10_from("맞힘") if _party_has("bonggu") != null else [])))
		boss.used.connect(_on_boss10_used)
		monsters.append(boss)
	elif not _boss_info.is_empty() and not flags.get(_boss_info["flag"], false) and _boss_info["kind"] == "staple":
		boss = Staple.new()
		_actors.add_child(boss)
		boss.setup(_boss_info["pos"])
		boss.target = player
		boss.can_walk = func(q: Vector2) -> bool: return player.can_stand(q)
		boss.summon = spawn_monster
		boss.defeated.connect(_on_boss_defeated)
		boss.half.connect(func() -> void: _say_lines7(_lines7_from("체력이 절반") + _lines7_from("침")))
		boss.used.connect(_on_boss7_used)
		monsters.append(boss)
	elif not _boss_info.is_empty() and not flags.get(_boss_info["flag"], false) and _boss_info["kind"] == "shroomking":
		boss = ShroomKing.new()
		_actors.add_child(boss)
		boss.setup(_boss_info["pos"])
		boss.target = player
		boss.can_walk = func(q: Vector2) -> bool: return player.can_stand(q)
		boss.summon = spawn_monster
		boss.defeated.connect(_on_boss_defeated)
		boss.used.connect(func(what: String) -> void:
			_say2(boss, "버섯 대왕/" + ("포자 폭탄" if what == "spore" else "고함")))
		boss.half.connect(func() -> void: _say2(boss, "버섯 대왕/체력이 절반"))
		boss.burst.connect(func(what: String, at: Vector2, r: float, hit: bool) -> void:
			_ring_fx(at, r, Color(0.75, 0.4, 0.95) if what == "poison" else Color(1, 1, 1))
			if what == "roar" and not hit and player.cheer > 0.0:
				_say2_who("루루", "루루/고함을 막음"))
		monsters.append(boss)
	elif not _boss_info.is_empty() and not flags.get(_boss_info["flag"], false):
		boss = KingSlime.new()
		_actors.add_child(boss)
		boss.setup(_boss_info["pos"])
		boss.target = player
		boss.can_walk = func(q: Vector2) -> bool: return player.can_stand(q)
		boss.summon = spawn_monster
		boss.defeated.connect(_on_boss_defeated)
		boss.shield_hit.connect(func(n: int) -> void: _say_once(crew[0], "철수/%s" % ("첫 타격" if n == 1 else "둘째 타격")))
		boss.shield_broken.connect(func() -> void:
			_said.erase("철수/방패가 깨짐")
			_say_once(crew[0], "철수/방패가 깨짐")
			_float_text("방패가 깨졌다!", boss.global_position + Vector2(-34, -150), Color(1, 1, 0.6)))
		boss.bounced.connect(func(at: Vector2) -> void: _float_text("튕김", at, Color(0.75, 0.95, 0.75)))
		monsters.append(boss)
	_said.clear()
	for c: Node2D in crew:
		c.set_occlusion(occ_tex)
	refresh_cast(false)
	for c: Node2D in party:
		c.snap_to_leader()

	refresh_pickups()

	_ambient = Ambient.new()
	_ambient.chimneys = a["chimneys"]
	_ambient.lamps = a["lamps"]
	add_child(_ambient)

	hud.show_area(a["name"], "마을" if not a["armed"] else "")
	hud.set_map(_bg.texture, a["name"])
	set_night(false)
	_road_said = false
	if id == "morel" and Story.step(self) == "end" and not _test:
		_arrive_morel()
	if id == "oasis" and Story.step(self) == "c2_end" and not _test:
		_arrive_oasis()
	if id == "termen" and Story.step(self) == "c4_road" and not _test:
		_arrive_termen()
	if id == "nebel" and Story.step(self) == "c5_road" and not _test:
		_arrive_nebel()
	_piles.clear()
	_writing_on = null
	if id == "waitshore" and Story.step(self) == "c6_road" and not _test:
		_arrive_waitshore()
	if id == "waitvil" and not flags.get("c6_hello", false) and Story.at_least(self, "c6_town") and not _test:
		_enter_waitvil()
	if id == "waitvil" and Story.step(self) == "c6_night":
		set_night(true)
	_bound.clear()
	if id == "capital" and Story.step(self) == "c7_road" and not _test:
		_arrive_capital()
	if id == "hall" and not flags.get("c7_hall_in", false) and Story.step(self) == "c7_hall" and not _test:
		_enter_hall()
	if id == "archive" and not flags.get("c8_in", false) and Story.step(self) == "c8_archive" and not _test:
		_enter_archive()
	if id == "office" and not flags.get("c8_met", false) and Story.step(self) == "c8_office" and not _test:
		_office_scene()
	if id == "highway" and not flags.get("c6_road_said", false) and not _test:
		flags["c6_road_said"] = true
		player.frozen = true
		box.play(find_block("6-6", ""))
	_update_fog()
	_update_dark()
	_update_mungge()
	_petition9_enter()
	_road9_enter()
	_place_props9()
	_ch10_enter()
	_ch11_enter()
	_ch12_enter()


## 막힌 곳 그림을 지금 구역의 지도로 다시 만든다.
func _show_walls() -> void:
	var src: Image = player.walk_map
	var img := Image.create(src.get_width(), src.get_height(), false, Image.FORMAT_RGBA8)
	for y in src.get_height():
		for x in src.get_width():
			if src.get_pixel(x, y).r < 0.5:
				img.set_pixel(x, y, Color(1, 0, 0, 0.5))
	_walls.texture = ImageTexture.create_from_image(img)


func _build_npcs() -> void:
	for n: Node2D in npcs:
		n.queue_free()
	npcs.clear()
	for d: Dictionary in _areas[area_id]["npcs"] + Story.extra_npcs(self, area_id):
		var n: Node2D = Npc.new()
		_actors.add_child(n)
		n.setup(d)
		n.can_walk = func(p: Vector2) -> bool: return player.can_stand(p)
		npcs.append(n)
	if area_id == "hall":
		_counter_signs()


## 이야기가 한 단계 나아갔을 때: 같이 다니는 동료와 서 있는 사람을 다시 맞춘다.
func refresh_cast(rebuild_npcs: bool = true) -> void:
	var before := party.size()
	party.clear()
	for c: Node2D in crew:
		if c.level != player.level:
			c.set_level(player.level)
		var joined: bool = flags.get(c.id, false) and not c.id in _bench()
		if flags.get(c.id, false) and not flags.has("join_lv_" + c.id):
			flags["join_lv_" + c.id] = player.level
		c.join_level = int(flags.get("join_lv_" + c.id, player.level))
		c.visible = joined
		c.set_process(joined)
		if joined:
			party.append(c)
	for s: Dictionary in _slots:
		var k: int = party.find(s["who"])
		s["root"].visible = k >= 0
		if k >= 0:
			s["root"].position.x = 8.0 + k * 96.0
			s["name"].text = "%d %s" % [k + 1, s["who"].display_name()]
	if party.size() > before:
		party[party.size() - 1].snap_to_leader()
	if rebuild_npcs:
		_build_npcs()
		# 장면이 이어지는 중(대화·묶임·구역 이동)이면 저장하지 않는다. 장면이 끝날 때 대화 끝 처리가 저장한다
		if _scene_free():
			_save()


## 대본의 한 장면을 통째로(모든 토막) 줄로 돌려준다.
func scene_lines(scene_id: String) -> Array:
	var out: Array = []
	for s: Dictionary in chapter["scenes"]:
		if s["id"] == scene_id:
			for b: Dictionary in s["blocks"]:
				out.append_array(b["lines"])
	return out


## 새로 시작: 1-1 사무실, 이어서 1-2 들판.
func start_intro() -> void:
	player.frozen = true
	player.position = Vector2(560, 540)
	player.facing = 2
	_cam.reset_smoothing()
	_cover.texture = load("res://art/bg/office.png")
	_cover.visible = true
	Sound.scene(["02_office"])
	# 손 아래 책상 위에 펼쳐 둔 서류 한 장(도장이 찍히는 곳)
	var sheet := ColorRect.new()
	sheet.color = Color(0.95, 0.92, 0.84)
	sheet.size = Vector2(14, 10)
	sheet.position = INTRO_PAPER + Vector2(-8, -6)
	sheet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cover.add_child(sheet)
	_intro = IntroActor.new()
	_intro.position = INTRO_DESK
	_cover.add_child(_intro)
	# 의자 등받이를 몸 앞에 다시 그린다(뒤에서 보면 등받이가 아랫몸을 가린다)
	var back := TextureRect.new()
	var at := AtlasTexture.new()
	at.atlas = load("res://art/bg/office.png")
	at.region = Rect2(524, 175, 28, 23)
	back.texture = at
	back.position = Vector2(524, 175)
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	back.name = "ChairBack"
	_cover.add_child(back)
	_intro.stamped.connect(func() -> void: _thud())
	_dim = ColorRect.new()
	_dim.size = Vector2(640, 360)
	_dim.color = Color(0.02, 0.03, 0.08, 0.0)
	_dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cover.add_child(_dim)
	_cover.move_child(_dim, 0)
	box.page_shown.connect(_on_intro_page)
	_after_talk = func() -> void:
		var tw := create_tween()
		tw.tween_property(_fade, "color:a", 1.0, 0.6)
		await tw.finished
		box.page_shown.disconnect(_on_intro_page)
		_intro.queue_free()
		_dim.queue_free()
		_cover.visible = false
		Sound.scene([])
		var tw2 := create_tween()
		tw2.tween_property(_fade, "color:a", 0.0, 0.9)
		await tw2.finished
		player.frozen = true
		_after_talk = func() -> void:
			flags["step"] = "hello"
			_save()
		box.play(scene_lines("1-2"))
	box.play(scene_lines("1-1"))


const INTRO_DESK := Vector2(538, 194)    ## 사무실 그림에서 스탠드 켜진 책상 의자 자리(발)
const INTRO_PAPER := Vector2(526, 166)   ## 도장이 찍히는 서류 자리
const INTRO_TRAIN := Vector2(259, 175)   ## 막차 그림에서 앉을 자리


## 1-1 연출: 대본의 연출 줄을 보고 주인공을 움직인다.
func _on_intro_page(p: Dictionary) -> void:
	if p["kind"] != "stage":
		return
	var t: String = p["text"]
	if "막차 안" in t:
		if _intro_tw and _intro_tw.is_valid():
			_intro_tw.kill()
		_intro.flip_h = false
		_intro.scale = Vector2(1.0, 1.0)
		var tw := create_tween()
		tw.tween_property(_fade, "color:a", 1.0, 0.35)
		tw.tween_callback(func() -> void:
			_cover.texture = load("res://art/bg/subway.png")
			Sound.play("subway_depart")
			for ch: Node in _cover.get_children():
				if (ch is ColorRect and ch != _dim) or ch.name == "ChairBack":
					ch.queue_free()
			_dim.color.a = 0.0
			_intro.position = INTRO_TRAIN
			_intro.play("doze"))
		tw.tween_property(_fade, "color:a", 0.0, 0.5)
	elif "마지막 한 장" in t:
		_intro.play("stamp_once")
		_intro_tw = create_tween()
		_intro_tw.tween_interval(0.9)
		_intro_tw.tween_property(_dim, "color:a", 0.55, 0.5)      # 불을 끈다
		_intro_tw.tween_callback(func() -> void: _intro.play("slump"))
	elif "휴대폰" in t:
		_intro.play("phone")
	elif "도장" in t or "다음 장" in t:
		_intro.play("stamp")


## 도장 소리 대신: "쿵" 글자가 책상 위로 튀고 화면이 살짝 흔들린다.
func _thud() -> void:
	var l := Util.label(12, Color(1, 0.9, 0.7))
	l.add_theme_color_override("font_outline_color", Color(0.1, 0.05, 0.02))
	l.add_theme_constant_override("outline_size", 4)
	l.text = "쿵"
	l.position = INTRO_PAPER + Vector2(-6, -24)
	_cover.add_child(l)
	# 서류 위에 붉은 도장 자국
	var mark := ColorRect.new()
	mark.color = Color(0.85, 0.12, 0.12, 0.9)
	mark.size = Vector2(4, 3)
	mark.position = INTRO_PAPER + Vector2(randf_range(-5, 1), randf_range(-4, 0))
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cover.add_child(mark)
	_cover.move_child(mark, _intro.get_index())
	var tm := create_tween()
	tm.tween_interval(0.6)
	tm.tween_property(mark, "modulate:a", 0.0, 0.8)
	tm.tween_callback(mark.queue_free)
	var tw := create_tween()
	tw.tween_property(l, "position:y", l.position.y - 12, 0.4)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 0.4).set_delay(0.15)
	tw.tween_callback(l.queue_free)
	var t2 := create_tween()
	t2.tween_property(_cover, "position", Vector2(0, 1.5), 0.03)
	t2.tween_property(_cover, "position", Vector2.ZERO, 0.05)


## 1-9: 하룻밤 사이에 다리가 고쳐진다. 화면이 어두워졌다가 다리 앞에서 밝아진다.
func fix_bridge() -> void:
	_moving_area = true
	player.frozen = true
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", 1.0, 0.6)
	await tw.finished
	flags["bridge"] = true
	flags["step"] = "depart"
	load_area("east", Vector2(1130, 548), 0)
	await _wait(0.6)
	var tw2 := create_tween()
	tw2.tween_property(_fade, "color:a", 0.0, 0.8)
	await tw2.finished
	player.frozen = false
	_moving_area = false
	_save()


## 몬스터를 푼다. 자리가 막힌 곳이면 가까운 빈 곳으로 옮긴다.
func spawn_monster(kind: String, at: Vector2) -> Node2D:
	var p := at
	var tries := 0
	while not player.can_stand(p) and tries < 40:
		p = at + Vector2(randf_range(-60, 60), randf_range(-60, 60))
		tries += 1
	var m: Node2D = Monster.new()
	_actors.add_child(m)
	m.setup(kind, p)
	m.target = player
	m.can_walk = func(q: Vector2) -> bool: return player.can_stand(q)
	m.defeated.connect(_on_monster_defeated)
	m.defeated.connect(func(_k: String) -> void:
		if m.has_meta("respawn"):
			_respawns.append({"kind": kind, "pos": m.get_meta("respawn"), "t": RESPAWN, "area": area_id}))
	m.missed.connect(func(mm: Node2D) -> void: _float_text("빗나감", mm.global_position + Vector2(-8, -34), Color(0.8, 0.85, 1.0)))
	m.burst.connect(func(mm: Node2D, what: String, at2: Vector2, r: float, _hit: bool) -> void:
		_ring_fx(at2, r, Color(0.75, 0.4, 0.95) if what == "poison" else Color(1, 1, 1)))
	m.thrown.connect(func(mm: Node2D, from: Vector2, to: Vector2, dmg: int) -> void: _spawn_ball(from, to, dmg, 7.0, false, mm))
	m.split.connect(_on_split)
	m.piled.connect(_on_piled)
	m.reformed.connect(func(mm: Node2D) -> void:
		_piles.erase(mm)
		if not mm in monsters:
			monsters.append(mm))
	m.stole.connect(func(mm: Node2D) -> void:
		var n: int = min(gold, 5 + randi() % 8)
		gold -= n
		mm.stolen = n
		_float_text("-%d골드 훔쳐 감!" % n, player.global_position + Vector2(-40, -84), Color(1, 0.6, 0.4))
		_first_penguin())
	m.shell_broken.connect(func(mm: Node2D) -> void:
		_float_text("껍질이 벗겨졌다!", mm.global_position + Vector2(-40, -50), Color(1, 0.9, 0.6)))
	m.hard.connect(func(mm: Node2D) -> void:
		if _hard_said <= 0.0:
			_hard_said = 1.5
			_float_text("단단하다 · 철수의 내리치기", mm.global_position + Vector2(-60, -50), Color(0.85, 0.8, 0.7)))
	monsters.append(m)
	return m


## 주인공이 검을 휘둘렀다: 닿는 거리와 각도 안에 있는 몬스터가 맞는다.
func _on_swung(origin: Vector2, dir: Vector2, reach: float, arc: float, damage: int, knock: float) -> void:
	for m: Variant in monsters:
		if not is_instance_valid(m):
			continue
		var d: Vector2 = m.global_position - origin
		if d.length() > reach + 8.0 + m.radius:
			continue
		if d.length() > 14.0 and abs(dir.angle_to(d)) > arc:
			continue
		if m.take_hit(damage, origin, knock):
			_float_text(str(damage), m.global_position + Vector2(0, -26), Color(1, 0.95, 0.6))


## 지시: n번 동료에게 맡은 일을 시킨다. 대상은 주인공 가까이의 몬스터(봉구는 날아다니는 것을 먼저).
func give_order(n: int) -> void:
	if n >= party.size() or box.active or player.state == "dead":
		return
	var c: Node2D = party[n]
	if c.self_duty():          # 미나리·루루는 주인공에게 한다(적이 없어도 된다)
		if not c.order(player):
			_float_text("마나가 모자라" if c.res < c.cost() else "아직…", c.global_position + Vector2(-22, -58), Color(0.85, 0.85, 0.85))
		return
	var best: Node2D = null
	var best_score := 99999.0
	for m: Variant in monsters:
		if not is_instance_valid(m) or m.state == "dying":
			continue
		var d: float = m.global_position.distance_to(player.global_position)
		if d > 230.0:
			continue
		var score := d - (400.0 if c.id == "bonggu" and m.airborne() else 0.0)
		if score < best_score:
			best_score = score
			best = m
	if best == null:
		_float_text("지시할 상대가 없다", player.global_position + Vector2(-34, -62), Color(0.85, 0.85, 0.85))
	elif not c.order(best):
		var why: String = ("기력이 모자라" if c.res_kind == "sp" else "마나가 모자라") if c.res < c.cost() else "아직…"
		_float_text(why, c.global_position + Vector2(-22, -58), Color(0.85, 0.85, 0.85))


## 동료 기술 자동/수동(T 키 또는 동료 칸 옆 단추). 자동이어도 숫자 키로 직접 시킬 수 있다.
func _toggle_auto() -> void:
	var on: bool = not flags.get("auto_skill", true)
	flags["auto_skill"] = on
	_float_text("동료 기술: " + ("자동" if on else "수동"), player.global_position + Vector2(-40, -84), Color(1, 0.95, 0.6))
	_save()


var _auto_t := 0.0


## 보스 앞에서 나오는 대사
func _boss_before() -> Array:
	if _boss_info.get("kind", "") == "golem":
		return [{"t": "say", "who": "꽁꽁이", "text": _battle_lines4.get("꽁꽁이/등장", "못… 지나간다…")}]
	if _boss_info.get("kind", "") == "octo":
		return [{"t": "say", "who": "문어 신관 먹물", "text": _battle_lines5.get("문어 신관 먹물/등장", "신전은 닫혔다.")}]
	return find_block(_boss_info["scene"], _boss_info["before"])


## 자동: 때가 맞으면 동료가 스스로 맡은 일·둘째 기술·필살기를 쓴다.
func _auto_skills(delta: float) -> void:
	if not flags.get("auto_skill", true) or party.is_empty():
		return
	if _test and not "--auto" in OS.get_cmdline_user_args() and not "--play" in OS.get_cmdline_user_args():
		return                 # 시험은 지시를 직접 확인한다
	_auto_t -= delta
	if _auto_t > 0.0:
		return
	_auto_t = 0.3
	if box.active or player.frozen or player.state == "dead" or not player.armed or _moving_area:
		return
	var foes: Array = []
	for m: Variant in monsters:
		if is_instance_valid(m) and m.state not in ["dying", "sleep", "gone"] and m.visible:
			foes.append(m)
	if foes.is_empty():
		return
	var near := func(r: float) -> Array:
		return foes.filter(func(m: Node2D) -> bool: return m.global_position.distance_to(player.global_position) < r)
	for c: Node2D in party:
		if c.state in ["duty", "skill"]:
			continue
		var close: Array = near.call(200.0)
		if close.is_empty():
			continue
		close.sort_custom(func(a: Node2D, b: Node2D) -> bool:
			return a.global_position.distance_to(player.global_position) < b.global_position.distance_to(player.global_position))
		# 미나리·루루: 주인공에게 하는 일이라 적과 상관없이 때를 본다
		if c.id == "minari":
			if c.knows_ult() and c.ult >= 100.0 and player.hp < player.max_hp * 0.4:
				c.order_skill(player)
			elif player.poison > 0.0 and c.res >= c.cost() and c.duty_left <= 0.0:
				c.order(player)
			elif c.knows_skill2() and c.res >= c.skill2_cost() + 10.0 and player.hp < player.max_hp * 0.5:
				c.order_skill(player)
			continue
		if c.id == "lulu":
			var roaring := false
			for m: Variant in foes:
				if m.kind in ["roar", "shroomking"] and m.state in ["warn", "roar_warn"] and m.global_position.distance_to(player.global_position) < 300.0:
					roaring = true
			if c.knows_ult() and c.ult >= 100.0:
				c.order_skill(player)
			elif (player.fear > 0.0 or (roaring and player.cheer <= 0.0)) and c.res >= c.cost() and c.duty_left <= 0.0:
				c.order(player)
			elif c.knows_skill2() and c.res >= c.skill2_cost() + 10.0 and player.beat <= 0.0 and close.size() >= 2:
				c.order_skill(player)
			continue
		if c.id == "kkubeok" and c.res >= c.cost() and c.duty_left <= 0.0:
			var tgt: Node2D = null
			for m: Node2D in close:
				if m.kind in ["lakeslime", "fogclone"]:
					tgt = m
					break
			if tgt != null:
				c.order(tgt)
				continue
		if c.id == "dolsoe":
			var threat: Node2D = null
			for m: Variant in foes:
				if m.global_position.distance_to(player.global_position) < 340.0 and \
						((m.kind == "snow" and m.state == "warn") or m.state in ["throw_warn", "ball_warn"]):
					threat = m
			if threat != null and c.guard_t <= 0.0:
				if c.knows_ult() and c.ult >= 100.0 and boss != null and threat == boss:
					c.order_skill(threat)
				elif c.res >= c.cost() and c.duty_left <= 0.0:
					c.order(threat)
				continue
			if c.knows_skill2() and c.res >= c.skill2_cost() + 10.0 and near.call(90.0).size() >= 2 and c.order_skill(close[0]) == "":
				continue
			continue
		# 필살기: 게이지가 찼으면
		if c.knows_ult() and c.ult >= 100.0:
			c.order_skill(close[0])
			continue
		# 둘째 기술: 철수는 적이 주인공 곁에 붙었을 때, 봉구는 적이 둘 넘을 때. 기력을 조금 남겨 둔다
		if c.knows_skill2() and c.res >= c.skill2_cost() + 10.0:
			var want := false
			if c.id == "chulsu":
				want = not near.call(70.0).is_empty() and boss == null
			elif c.id == "bonggu":
				want = close.size() >= 2
			if want and c.order_skill(close[0]) == "":
				continue
		# 맡은 일: 철수는 방패 두른 왕슬라임을 먼저, 봉구는 날아다니는 적을 먼저
		if c.res >= c.cost() and c.duty_left <= 0.0:
			var target: Node2D = close[0]
			if c.id == "chulsu" and boss != null and is_instance_valid(boss) and "shield" in boss and boss.shield and boss in close:
				target = boss
			elif c.id == "bonggu":
				for m: Node2D in close:
					if m.has_method("airborne") and m.airborne():
						target = m
						break
			elif c.id == "chulsu" and target.global_position.distance_to(player.global_position) > 130.0:
				continue
			if c.order(target) and _test:
				print("  자동: %s %s -> %s" % [c.display_name(), c.duty_name(), target.kind])


## 길게 누른 지시: n번 동료의 둘째 기술 또는 필살기.
func give_skill(n: int) -> void:
	if n >= party.size() or box.active or player.state == "dead":
		return
	var c: Node2D = party[n]
	if c.self_duty():
		var why0: String = c.order_skill(player)
		if why0 != "":
			_float_text(why0, c.global_position + Vector2(-22, -58), Color(0.85, 0.85, 0.85))
		return
	var best: Node2D = null
	var best_d := 260.0
	for m: Variant in monsters:
		if is_instance_valid(m) and m.state != "dying":
			var d: float = m.global_position.distance_to(player.global_position)
			if d < best_d:
				best_d = d
				best = m
	if area_id == "office11" and Story.step(self) == "c11_boss2" and not _ult11.is_empty() and boss != null and is_instance_valid(boss):
		best = boss                         # 국장전 연계: 국장은 책상 뒤에 앉아 멀어도 이 차례의 상대다
	if best == null:
		_float_text("지시할 상대가 없다", player.global_position + Vector2(-34, -62), Color(0.85, 0.85, 0.85))
		return
	var why: String = c.order_skill(best)
	if _test:
		print("  기술 지시 %s -> [%s], 상태 %s, 기력 %d" % [c.display_name(), why, c.state, int(c.res)])
	if why != "":
		_float_text(why, c.global_position + Vector2(-22, -58), Color(0.85, 0.85, 0.85))


## 동료가 기술을 가르쳐 준다: 대사를 틀고, 끝나면 배운다.
func teach_skill(id: String, lines: Array) -> void:
	var name := ""
	var key := ""
	for k: Dictionary in Player.SKILLS:
		if k["id"] == id:
			name = k["name"]
			key = k["key"]
	var full := lines.duplicate()
	full.append({"t": "say", "who": "", "text": "%s 배웠다! [%s]" % [Util.josa(name, "을", "를"), key]})
	player.frozen = true
	_after_talk = func() -> void:
		player.learned[id] = true
		_float_text("%s 배움!" % name, player.global_position + Vector2(-30, -80), Color(1, 0.92, 0.5))
		_save()
	box.play(full)


## 물약: 체력 40 + 레벨×8, 동료도 30% 회복
func drink_potion() -> void:
	if int(items.get("pot", 0)) <= 0:
		_float_text("물약이 없다", player.global_position + Vector2(-24, -70), Color(0.85, 0.85, 0.85))
		return
	if player.hp >= player.max_hp:
		_float_text("체력이 가득하다", player.global_position + Vector2(-30, -70), Color(0.85, 0.85, 0.85))
		return
	items["pot"] = int(items["pot"]) - 1
	Sound.play("fx_heal")
	var heal: int = 40 + player.level * 8
	player.hp = min(player.max_hp, player.hp + heal)
	for c: Node2D in party:
		c.hp = min(c.hp_max, c.hp + int(c.hp_max * 0.3))
	_float_text("+%d" % heal, player.global_position + Vector2(-10, -74), Color(0.5, 1, 0.5))


## 이 구역에 주울 물건을 놓는다(그 의뢰를 받았고 아직 안 주웠을 때만).
func refresh_pickups() -> void:
	for p: Variant in pickups:
		if is_instance_valid(p):
			p.queue_free()
	pickups.clear()
	for it: String in Quests.SPOTS:
		var spot: Array = Quests.SPOTS[it]
		if spot[0] != area_id or int(items.get(it, 0)) > 0:
			continue
		var want := false
		for d: Dictionary in Quests.LIST:
			if d["kind"] == "fetch" and d["tgt"] == it and Quests.state(self, d["id"]) == "on":
				want = true
		if not want:
			continue
		var p := Pickup.new()
		p.item = it
		p.label = Quests.NAMES[it]
		p.position = spot[1]
		_actors.add_child(p)
		pickups.append(p)


## 가방·큰 지도: 여는 동안 주인공은 멈춘다.
func _open_bag() -> void:
	_close_panels()
	Sound.play("win_open", -4.0)
	player.frozen = true
	hud.show_bag(_bag_data())


func _open_map() -> void:
	_close_panels()
	Sound.play("win_open", -4.0)
	player.frozen = true
	hud.set_big_map(true)


## 가방에서 휴대폰을 꺼낸다. 1장: 배터리 1%, 통신 없음, 부장의 문자가 잠금 화면에 남아 있다.
func _open_phone() -> void:
	if flags.get("phone_dead", false):
		_float_text("켜지지 않는다. 검은 유리.", player.global_position + Vector2(-60, -84), Color(0.8, 0.8, 0.85))
		return
	var said := ["1퍼센트. 통신 없음.", "부장님, 저 지금 연락이 안 되는 곳에 있습니다. 진짜로요.", "믿는다는 말이 이렇게 무서운 말이었나."]
	var n: int = int(flags.get("phone_looks", 0))
	flags["phone_looks"] = n + 1
	hud.show_phone({"notes": [{"from": "부장님", "lines": ["내일 아침 9시까지. 믿는다.", "👍"]}],
		"inner": said[n % said.size()]})


func _close_panels() -> void:
	if hud.bag_open() or hud.big_map_open():
		Sound.play("win_close", -4.0)
		player.frozen = false
		player.input_lock = 0.25
	hud.hide_bag()
	hud.show_phone({})
	hud.set_big_map(false)


## 가방에 보이는 물건: 물약이 맨 앞, 사원증은 늘 맨 끝.
func _bag_items() -> Array:
	var out: Array = [{"id": "pot", "n": int(items.get("pot", 0))}]
	# 가진 것은 모두: 예전 가방 물건 → 몬스터 재료 → 나머지(이야기 물건) 차례. 장비는 아래에서 따로
	var order: Array = ["jelly", "carrot", "honey", "ball", "glasses", "kite", "herb", "spore", "cap", "collar", "diary", "hat"]
	for d: Array in Quests.DROPS.values():
		if not d[0] in order:
			order.append(d[0])
	for id: String in Quests.NAMES.keys():
		if not id in order:
			order.append(id)
	for id: String in items.keys():
		if not id in order:
			order.append(id)
	for id: String in order:
		if id in ["pot", "phone"] or Shop.GEAR.has(id):
			continue
		if int(items.get(id, 0)) > 0:
			out.append({"id": id, "n": int(items[id])})
	var g := Shop.gear(self)
	var gear_items: Array = []
	for id: String in Shop.owned(self):
		if g[Shop.GEAR[id]["slot"]] != id:
			gear_items.append({"id": id, "n": 1, "gear": true})
	out.append_array(gear_items)
	out.append({"id": "phone", "n": 1})
	for it: Dictionary in out:
		it["name"] = Shop.name_of(it["id"])
		it["desc"] = Shop.desc_of(it["id"]) + ("\n누르면 바꿔 찬다" if it.get("gear", false) else "")
	return out


func _bag_data() -> Dictionary:
	var sk: Array = []
	for k: Dictionary in Player.SKILLS:
		sk.append({"key": k["key"], "name": k["name"], "ok": player.learned.get(k["id"], false), "desc": k["desc"],
			"mp": k["mp"], "teach": k["teach"]})
	var g := Shop.gear(self)
	var eq: Array = []
	for pair: Array in [["weapon", "무기"], ["armor", "옷"]]:
		var id: String = g[pair[0]]
		eq.append({"id": id, "slot": pair[1], "name": Shop.name_of(id), "desc": Shop.desc_of(id)})
	return {"items": _bag_items(), "gold": gold, "skills": sk, "equip": eq,
		"stats": {"lv": player.level, "exp": player.exp, "need": player.exp_need(), "hp": player.hp, "hp_max": player.max_hp,
			"sp_max": Player.MAX_SP, "mp_max": Player.MAX_MP, "atk": player.damage_of(10), "def": int(round(player.armor_cut * 100))}}


## 작은 지도의 점들: 사람, 동료, 몬스터, 찾을 물건, 나가는 길, 게시판.
func _update_map() -> void:
	var dots: Array = []
	var a: Dictionary = _areas[area_id]
	var tg: Dictionary = Story.targets(self)
	for e: Dictionary in a["exits"]:
		var r: Rect2 = e["rect"]
		var c: Vector2 = r.get_center()
		var out := Vector2(-1 if c.x < 200 else (1 if c.x > 1720 else 0), -1 if c.y < 200 else (1 if c.y > 880 else 0))
		var locked: bool = (e.has("need") and not Story.at_least(self, e["need"])) or (e.has("flag") and not flags.get(e["flag"], false))
		dots.append({"p": c, "kind": "exit", "label": String(_areas[e["to"]]["name"]), "dir": out, "locked": locked,
			"goal": e["to"] in tg.get("area", []) and e["to"] != area_id and not locked})
	if Quests.BOARDS.has(area_id):
		dots.append({"p": _board_at(), "kind": "board", "label": "게시판"})
	for n: Node2D in npcs:
		dots.append({"p": n.position, "kind": "npc", "label": n.who, "mark": n.mark, "goal": n.who in tg.get("who", [])})
	for p: Variant in pickups:
		if is_instance_valid(p):
			dots.append({"p": p.global_position, "kind": "item", "label": p.label, "item": p.item})
	for m: Variant in monsters:
		if is_instance_valid(m) and m.visible:
			dots.append({"p": m.global_position, "kind": "boss" if m == boss else "mon", "label": ""})
	for c: Node2D in party:
		if c.visible:
			dots.append({"p": c.global_position, "kind": "ally", "label": c.display_name()})
	var dirs := [Vector2.RIGHT, Vector2(1, 1), Vector2.DOWN, Vector2(-1, 1), Vector2.LEFT, Vector2(-1, -1), Vector2.UP, Vector2(1, -1)]
	hud.set_map_dots(player.position, dirs[player.facing], dots)


## 상인의 가판대
var _shop_tab := "buy"
var _shop_who := "상인"          ## 연 가판대의 주인(Shop.SHOPS의 이름)


func _open_shop(who: String = "상인") -> void:
	_shop_who = who
	_shop_tab = "buy"
	player.frozen = true
	Sound.play("win_open", -4.0)
	_update_shop()


func _update_shop() -> void:
	var sh: Dictionary = Shop.shop(self)
	hud.show_shop({"tab": _shop_tab, "rows": Shop.rows(self, _shop_tab), "gold": gold, "title": sh["title"], "greet": sh["greet"]})


func _shop_pick(i: int) -> void:
	var g0 := gold
	var msg: String = Shop.buy(self, i) if _shop_tab == "buy" else Shop.sell(self, i)
	_update_shop()
	Sound.play("gold" if gold != g0 else "error", -2.0)
	if msg != "":
		hud.shop_say(msg)
	_save()


func _close_shop() -> void:
	Sound.play("win_close", -4.0)
	hud.show_shop({})
	player.frozen = false
	player.input_lock = 0.25
	_save()


## 여관 "꿀잠" 주인에게 말을 걸면 쉬어 가는가(처음 인사와 의뢰 이야기가 먼저다)
func _inn_ready(n: Node2D) -> bool:
	if n.who == "천막 여관 주인":
		return Story.at_least(self, "c3_ruin")
	if n.who == "온천 여관 주인":
		return Story.at_least(self, "c4_case")
	if n.who == "나루터 여관 주인":
		return Story.at_least(self, "c5_temple")
	if n.who == "앞치마 두른 노인":
		return Story.at_least(self, "c6_town")
	if n.who == "왕도 여관 주인":
		return Story.at_least(self, "c7_hall")
	if n.who == "여관 주인 언니":
		return Story2.active(self) and Story2.clues(self) >= 3 or Story.at_least(self, "c2_hunt")
	if n.who != "여관 주인":
		return false
	var s: String = Story.step(self)
	return s != "hello" and not (s == "greet" and not flags.get("greet_여관 주인", false))


## 여관에서 쉰다: 화면이 어두워졌다 밝아지고, 주인공과 동료가 모두 회복하고 저장한다. 돈은 받지 않는다.
func _rest(n: Node2D) -> void:
	var lines := ["푹 쉬다 가요!", "다치면 언제든 쉬러 와요.", "꿀잠 자고 가요!"]
	var k: int = int(flags.get("rests", 0))
	flags["rests"] = k + 1
	_float_text("여관 주인: " + lines[k % lines.size()], n.global_position + Vector2(-50, -84), Color(1, 0.95, 0.75))
	player.frozen = true
	var tw := create_tween()
	tw.tween_interval(0.6)
	tw.tween_property(_fade, "color:a", 1.0, 0.6)
	await tw.finished
	player.revive()
	for c: Node2D in party:
		c.hp = c.hp_max
		c.res = c.res_max
	_save()
	var l := Util.label(14, Color(1, 0.95, 0.8))
	l.text = "여관 「꿀잠」에서 푹 쉬었다"
	l.size = Vector2(640, 20)
	l.position = Vector2(0, 160)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.z_index = 21
	_fade.get_parent().add_child(l)
	await _wait(1.0)
	var tw2 := create_tween()
	tw2.tween_property(_fade, "color:a", 0.0, 0.6)
	tw2.parallel().tween_property(l, "modulate:a", 0.0, 0.6)
	await tw2.finished
	l.queue_free()
	player.frozen = false
	player.input_lock = 0.25
	_float_text("체력·기력·마나가 모두 찼다", player.global_position + Vector2(-60, -84), Color(0.6, 1, 0.6))


## 상인에게 말을 걸면 가판대가 열리는가(처음 인사와 의뢰 이야기가 먼저다)
func _shop_ready(n: Node2D) -> bool:
	if n.who in ["모렐 상인", "오아시스 상인", "온천마을 상인", "나루터 상인", "작업복 입은 여자", "왕도 상인"]:
		return true
	if n.who != "상인":
		return false
	var s: String = Story.step(self)
	return s != "hello" and not (s == "greet" and not flags.get("greet_상인", false))


func _open_board() -> void:
	Sound.play("paper_flip", -2.0)
	board_open = true
	player.frozen = true
	_update_board()


func _close_board() -> void:
	Sound.play("win_close", -4.0)
	board_open = false
	player.frozen = false
	player.input_lock = 0.25
	hud.hide_board()


func _update_board() -> void:
	var rows: Array = []
	for b: Dictionary in Quests.board(self):
		rows.append({"title": Quests.board_title(b), "prog": Quests.board_prog(self, b), "need": int(b["need"]),
			"gold": int(b["gold"]), "exp": int(b["exp"]), "item": b["tgt"]})
	hud.show_board(rows, Quests.rep_name(self), Quests.rep(self), Quests.board_cfg(self)["name"])


func _board_pick(i: int) -> void:
	if not Quests.board_turn_in(self, i):
		_float_text("아직 다 못 했다", _board_at() + Vector2(-30, -60), Color(0.85, 0.85, 0.85))


## 주인공 기술이 닿았다.
func _on_player_skill(kind: String, at: Vector2, dir: Vector2, damage: int) -> void:
	var reach: float = {"spin": 58.0, "thrust": 26.0, "slam": 84.0}[kind]
	for m: Variant in monsters:
		if not is_instance_valid(m) or m.state == "dying":
			continue
		if m.has_meta("phit"):
			continue
		var d: Vector2 = m.global_position - (at + (dir * 14.0 if kind == "thrust" else Vector2.ZERO))
		if d.length() - m.radius > reach:
			continue
		m.set_meta("phit", true)
		if kind == "slam":
			m.ground(2.0)
		if m.take_hit(damage, at, 170.0 if kind != "thrust" else 120.0, "sword"):
			_float_text(str(damage), m.global_position + Vector2(0, -26), Color(1, 0.95, 0.6))
			if kind == "slam":
				m.stun(1.6)
	if kind == "spin":
		_ring_fx(at + Vector2(0, -14), 58.0, Color(1, 1, 0.9))
	elif kind == "slam":
		_ring_fx(at, 84.0, Color(1, 0.85, 0.5))
		_shake(5.0)
	if kind != "thrust":
		for m: Variant in monsters:
			if is_instance_valid(m):
				m.remove_meta("phit")


func _ring_fx(at: Vector2, radius: float, col: Color) -> void:
	var l := Line2D.new()
	var pts := PackedVector2Array()
	for i in 33:
		pts.append(Vector2.from_angle(TAU * i / 32.0) * Vector2(1.0, 0.55))
	l.points = pts
	l.width = 0.06
	l.default_color = col
	l.position = at
	l.scale = Vector2(radius * 0.4, radius * 0.4)
	l.z_index = 80
	add_child(l)
	var tw := create_tween()
	tw.tween_property(l, "scale", Vector2(radius, radius), 0.22)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 0.3)
	tw.tween_callback(l.queue_free)


var _cam_base := Vector2.ZERO           ## 흔들기가 돌아올 카메라 자리(8-7 둥근 방에서는 위로)
func _shake(power: float) -> void:
	var tw := create_tween()
	for i in 6:
		tw.tween_property(_cam, "offset", _cam_base + Vector2(randf_range(-power, power), randf_range(-power, power)), 0.03)
	tw.tween_property(_cam, "offset", _cam_base, 0.03)


func _help_text() -> String:
	var t := "■ 기본\n이동 WASD · 달리기 Shift(기력) · 구르기 Space(기력 25)\n베기 마우스 왼쪽 또는 J (세 번 이어짐) · 말 걸기 F\n"
	t += "■ 주인공 기술 (마나)\n"
	for k: Dictionary in Player.SKILLS:
		t += "%s  %s (마나 %d)%s\n" % [k["key"], k["name"], int(k["mp"]), "" if player.learned.get(k["id"], false) else "  · " + String(k["teach"])]
	if not party.is_empty():
		t += "■ 동료에게 지시 (숫자 키, 또는 동료 칸 위 단추를 누름)\n"
		for i in party.size():
			var c: Node2D = party[i]
			t += "%d 짧게: %s의 %s · %d 꾹: %s\n" % [i + 1, c.display_name(), c.duty_name(), i + 1,
				c.skill2_name() if c.knows_skill2() else "(함께 Lv %d 더 오르면 %s)" % [c.SKILL2_AT - c.grown(), c.skill2_name()]]
		t += "필살기 게이지(동료 칸 위 금색 줄)가 차면 꾹 누를 때 필살기\n"
	t += "■ 그 밖\nI 가방 · M 지도 · C 물약 · 단추 위에 마우스를 올리면 설명이 나온다 · F3 막힌 곳 보기
F11 전체 화면 · F10 창 크기 · F9 소리(전체·음악·효과음) · Esc 메뉴(저장·설정·첫 화면) · F8 길 안내(누를 때만·늘·끔) · 할 일·마을 의뢰를 누르면 길 안내 · V 쉬는 동료 바꾸기 · L 할 일 칸 접기"
	return t


## 처음 해 보는 사람에게 한 번씩 도움말 카드를 띄운다.
func _check_tips() -> void:
	if _test or box.active or _moving_area:
		return
	var tips: Dictionary = flags.get("tips", {})
	var show := func(id: String, title: String, text: String) -> bool:
		if tips.has(id):
			return false
		tips[id] = true
		flags["tips"] = tips
		hud.show_tip(title, text)
		return true
	if player.armed and show.call("fight", "싸움", "마우스 왼쪽(또는 J)  베기, 누를수록 세 번까지 이어진다\nSpace  구르기, 구르는 동안은 맞지 않는다 (기력)\n아래 가운데 기술 칸은 동료에게 배우면 열린다 · F1 도움말"):
		return
	for i in party.size():
		var c: Node2D = party[i]
		if show.call("join_" + c.id, "%s에게 지시하기" % c.display_name(),
				"%d 키  %s — %s\n왼쪽 아래 %s 칸 위의 단추를 마우스로 눌러도 된다\n함께 성장하면 기술이 더 열린다" % [
				i + 1, c.duty_name(), c.desc("duty_desc"), c.display_name()]):
			return
	for i in party.size():
		var c: Node2D = party[i]
		if c.knows_skill2() and show.call("s2_" + c.id, "%s가 새 기술을 익혔다" % c.display_name(),
				"%s  —  %d 키를 꾹 누르기\n%s" % [c.skill2_name(), i + 1, c.desc("skill2_desc")]):
			return
		if c.knows_ult() and show.call("ultlearn_" + c.id, "%s의 필살기가 열렸다" % c.display_name(),
				"[%s]  —  싸우면 칸 위 금색 줄이 찬다. 다 차면 %d 키를 꾹\n%s" % [c.ult_name(), i + 1, c.desc("ult_desc")]):
			return
		if c.ult >= 100.0 and show.call("ult_" + c.id, "필살기 준비!", "%d 키를 꾹 눌러 %s의 [%s]\n%s" % [i + 1, c.display_name(), c.ult_name(), c.desc("ult_desc")]):
			return
	for k: Dictionary in Player.SKILLS:
		if player.learned.get(k["id"], false) and show.call("learn_" + k["id"], "새 기술: %s  [%s]" % [k["name"], k["key"]], "%s\n마나 %d" % [k["desc"], int(k["mp"])]):
			return


func _on_skill_used(who: String, skill: String, is_ult: bool) -> void:
	if is_ult and not _ult11.is_empty() and ULT11[int(_ult11["i"])] == who:
		_ult11["used"] = true               # 국장전 연계: 그 차례의 동료가 정말 필살기를 썼다
	var c: Node2D = null
	for p: Node2D in party:
		if p.id == who:
			c = p
	if c == null:
		return
	if is_ult:
		hud.show_skill("%s의 [%s]!" % [c.display_name(), skill])
	else:
		_float_text(skill, c.global_position + Vector2(-20, -64), Color(1, 0.92, 0.55))


## 기술이 터졌다: 범위 안의 적에게 피해를 준다.
func _on_skill_hit(kind: String, at: Vector2, dir: Vector2) -> void:
	for m: Variant in monsters:
		if not is_instance_valid(m) or m.state == "dying":
			continue
		var d: Vector2 = m.global_position - at
		var dist: float = d.length() - m.radius
		match kind:
			"shove":       # 방패 들이밀기: 앞쪽 60픽셀 부채꼴의 적을 크게 밀어내고 어지럽게, 주인공은 3초 동안 피해 절반
				if dist < 60.0 and (d.length() < 12.0 or abs(dir.angle_to(d)) < 1.1):
					if m.take_hit(8, at, 280.0, "blunt"):
						m.stun(1.0)
						_float_text("8", m.global_position + Vector2(0, -26), Color(1, 0.8, 0.5))
			"charge":      # 기사의 돌격: 지나가는 길 30픽셀 안의 적(한 번씩)
				if dist < 30.0 and not m.has_meta("charged"):
					m.set_meta("charged", true)
					if m.take_hit(40, at, 200.0, "smash"):
						_float_text("40", m.global_position + Vector2(0, -26), Color(1, 0.6, 0.4))
			"meteor":      # 유성 화살: 주인공 둘레 170픽셀 안의 모든 적, 나는 것은 떨어진다
				if dist < 170.0:
					m.ground(4.0)
					if m.take_hit(30, m.global_position + Vector2(0, -30), 40.0, "arrow"):
						_float_text("30", m.global_position + Vector2(0, -26), Color(0.75, 1.0, 0.7))
	match kind:
		"find":        # 나나의 찾아내기: 둘레 숨은 적을 드러내고, 숨은 보스를 끌어낸다
			var found := 0
			for m: Variant in monsters:
				if not is_instance_valid(m):
					continue
				if m.get("buried") == true and m.global_position.distance_to(at) < 220.0:
					m.pop_out(false)
					found += 1
				elif m.has_method("drag_out") and m.drag_out():
					found += 1
				elif m.get("stolen") != null and int(m.stolen) > 0 and m.global_position.distance_to(at) < 260.0:
					var back: int = m.take_back()
					gold += back
					found += 1
					_float_text("+%d골드 되훔침" % back, m.global_position + Vector2(-30, -50), Color(1, 0.85, 0.4))
			_ring_fx(at, 220.0, Color(1, 0.85, 0.4))
			_float_text("찾았다!" if found > 0 else "숨은 게 없다", player.global_position + Vector2(-20, -96), Color(1, 0.9, 0.5))
			if found > 0:
				_say3_who("나나", "나나/찾아냄")
		"swipe":       # 슬쩍하기: 둘레 적 하나에게서 금화
			var g := 0
			for m: Variant in monsters:
				if is_instance_valid(m) and m.global_position.distance_to(at) < 140.0 and m.state != "dying":
					g = 4 + randi() % 6
					break
			gold += g
			_float_text("+%d골드 슬쩍" % g if g > 0 else "슬쩍할 게 없다", player.global_position + Vector2(-30, -96), Color(1, 0.85, 0.4))
		"shadow":      # 그림자 습격: 둘레 적 모두 큰 피해
			for m: Variant in monsters:
				if is_instance_valid(m) and m.global_position.distance_to(at) < 200.0 and m.state != "dying":
					if m.take_hit(48, at, 60.0, "sword"):
						_float_text("48", m.global_position + Vector2(0, -26), Color(0.8, 0.6, 1.0))
			_ring_fx(at, 200.0, Color(0.6, 0.3, 0.9))
		"cure":        # 미나리의 해독약: 독을 풀고 체력을 조금
			var cured: bool = player.cure_poison()
			_heal_player(int(player.max_hp * 0.08))
			_ring_fx(at, 50.0, Color(0.5, 1.0, 0.5))
			_float_text("해독!" if cured else "괜찮아", player.global_position + Vector2(-16, -96), Color(0.6, 1, 0.6))
			if cured:
				_say2_who("미나리", "미나리/해독")
		"cheer":       # 루루의 응원: 움찔을 풀고 6초 동안 고함이 안 통함. 둘레 버럭버섯이 움츠러든다
			var calmed: bool = player.cure_fear(6.0)
			_ring_fx(at, 90.0, Color(1, 0.85, 0.4))
			_float_text("응원!", player.global_position + Vector2(-16, -96), Color(1, 0.9, 0.5))
			for m: Variant in monsters:
				if is_instance_valid(m) and m.kind == "roar" and m.global_position.distance_to(at) < 160.0:
					m.stun(1.6)
			if calmed:
				_say2_who("루루", "루루/고함을 막음")
		"herb_rain":   # 약초 비: 주인공 25%, 동료 30%
			_heal_player(int(player.max_hp * 0.25))
			for c: Node2D in party:
				c.hp = min(c.hp_max, c.hp + int(c.hp_max * 0.3))
			_ring_fx(at, 120.0, Color(0.55, 1.0, 0.55))
		"bloom":       # 부활의 꽃: 모두 가득, 독도 풀림
			player.cure_poison()
			_heal_player(player.max_hp)
			for c: Node2D in party:
				c.hp = c.hp_max
			_ring_fx(at, 160.0, Color(1, 1, 0.8))
		"beat":        # 박자 맞추기: 6초 동안 칼 피해 30% 더
			player.beat = 6.0
			_float_text("박자!", player.global_position + Vector2(-16, -96), Color(1, 0.85, 0.5))
		"taunt":       # 끌어당기기: 둘레 150 안의 적이 멈칫하고, 4초 동안 주인공이 받는 피해 절반
			for m: Variant in monsters:
				if is_instance_valid(m) and m.global_position.distance_to(at) < 150.0 and m.state != "dying":
					m.stun(1.2)
			player.guard = max(player.guard, 4.0)
			_ring_fx(at, 150.0, Color(1, 0.45, 0.35))
			_float_text("이쪽이다!", at + Vector2(-20, -84), Color(1, 0.7, 0.5))
		"sleepmist":   # 잠의 안개: 둘레 150 안의 적이 3초 잠든다
			for m: Variant in monsters:
				if is_instance_valid(m) and m.global_position.distance_to(at) < 150.0 and m.state != "dying":
					m.stun(3.0)
			_ring_fx(at, 150.0, Color(0.75, 0.65, 1.0))
			_float_text("쿨…", at + Vector2(-10, -96), Color(0.8, 0.75, 1.0))
		"starfall":    # 별똥별 비: 둘레 200 안의 적 모두 불 피해
			for m: Variant in monsters:
				if is_instance_valid(m) and m.global_position.distance_to(at) < 200.0 and m.state != "dying":
					if m.take_hit(45, m.global_position + Vector2(0, -30), 40.0, "fire"):
						_float_text("45", m.global_position + Vector2(0, -26), Color(1, 0.75, 0.4))
			_meteor_fx(at)
			_ring_fx(at, 200.0, Color(1, 0.85, 0.45))
		"oath":        # 수호의 맹세: 8초 동안 날아오는 것을 모두 막고 피해 절반
			player.guard = max(player.guard, 8.0)
			_ring_fx(player.global_position, 70.0, Color(1, 0.9, 0.45))
		"march":       # 왕실 행진곡: 둘레 적이 굳고, 응원·박자가 오래
			player.cure_fear(12.0)
			player.beat = 10.0
			for m: Variant in monsters:
				if is_instance_valid(m) and m.global_position.distance_to(at) < 220.0:
					m.stun(2.5)
			_ring_fx(at, 220.0, Color(1, 0.8, 0.3))
	if kind == "shove":
		player.guard = 3.0
		_float_text("막아 줌", player.global_position + Vector2(-16, -70), Color(0.7, 0.85, 1.0))
	if kind == "meteor":
		_meteor_fx(at)
	if kind != "charge":
		for m: Variant in monsters:
			if is_instance_valid(m):
				m.remove_meta("charged")


## 유성 화살: 하늘에서 화살 빛줄기가 쏟아진다(그림 대신 선으로).
func _meteor_fx(at: Vector2) -> void:
	for i in 18:
		var l := Line2D.new()
		l.width = 2.0
		l.default_color = Color(0.85, 1.0, 0.7, 0.9)
		var p := at + Vector2(randf_range(-160, 160), randf_range(-110, 110))
		l.points = PackedVector2Array([p + Vector2(-18, -70), p])
		l.z_index = 80
		add_child(l)
		var tw := create_tween()
		tw.tween_interval(randf() * 0.3)
		tw.tween_property(l, "modulate:a", 0.0, 0.35)
		tw.tween_callback(l.queue_free)


func _shoot_arrow(from: Vector2, foe: Node2D, damage: int, sure: bool, duty: bool, shooter: String) -> void:
	var a: Node2D = Arrow.new()
	a.foe = foe
	a.damage = damage
	a.sure = sure
	a.duty = duty
	a.shooter = shooter
	a.fire = shooter == "kkubeok" and duty         # 꾸벅의 화염구
	a.say_damage = _float_text
	a.position = from
	a.landed.connect(func(hit: bool, who: String) -> void:
		_on_companion_event(who, "맞음" if hit else "빗나감")
		if hit:
			for p: Node2D in party:
				if p.id == who:
					p.add_ult(6.0))
	add_child(a)


## 동료에게 일이 생겼다: 대본에 그 조건의 대사가 있으면 말풍선으로 한 번 띄운다.
func _on_companion_event(who: String, what: String) -> void:
	for p: Node2D in party:
		if p.id == who:
			_say_once(p, "%s/%s" % [p.display_name(), what])


## 대본의 싸우는 중 말풍선("이름/조건")을 그 사람 머리 위에 한 번만 띄운다.
func _say_once(over: Node2D, key: String) -> void:
	if _battle_lines.has(key) and not _said.has(key):
		_said[key] = true
		_bubble(over, _battle_lines[key])


func _on_boss_defeated(_kind: String) -> void:
	gain_exp(int(EXP.get(_kind, 60)))
	if Quests.GOLD.has(_kind):
		gold += int(Quests.GOLD[_kind][0])
	flags[_boss_info["flag"]] = true
	flags["boss_win"] = _kind            # 승리 장면을 다 보기 전에 꺼도 불러오면 여기서 이어 간다(보상은 다시 안 줌)
	monsters.erase(boss)
	for m: Variant in monsters:          # 남은 슬라임은 흩어진다
		if is_instance_valid(m):
			m.take_hit(999, m.global_position, 0.0, "arrow")
	_save()
	await _wait(0.8)
	_boss_after(_kind)


func _resume_boss_win() -> void:
	player.frozen = true
	await _wait(0.6)
	_boss_after(String(flags["boss_win"]))


## 보스를 쓰러뜨린 뒤의 대사와 다음 장면. 승리 대화 중 저장을 불러왔을 때도 여기서 시작한다.
func _boss_after(_kind: String) -> void:
	var lines: Array = find_block(_boss_info["scene"], _boss_info["after"]).duplicate() if _boss_info.get("after", "") != "" else []
	if _kind == "octo":
		lines = [{"t": "say", "who": "문어 신관 먹물", "text": _battle_lines5.get("문어 신관 먹물/쓰러지며", "그 끈… 가져가라…")}]
	if _kind == "fogking":
		flags["fog_gone"] = true
		_update_fog()
	if _kind == "golem":
		# 4-4 끝: 꽁꽁이가 흩어지고 돌쇠가 조각을 챙긴다. 이어서 4-5(얼음 벽화)
		lines = []
		var after := false
		for l: Dictionary in find_block("4-4", "얼음 골렘 꽁꽁이 (보스)"):
			if l.get("cond", "") == "쓰러지며":
				after = true
			if after:
				lines.append(l)
	if _kind == "catboss":
		lines = [{"t": "say", "who": "냥라오", "text": "저주는 내가 건 게 아니다냥… 나는 계약서에 발도장만 찍었다냥…"},
			{"t": "stage", "text": "냥라오가 연기가 되어 사라진다."},
			{"t": "say", "who": "루루", "text": "발도장…? 계약서?"},
			{"t": "say", "who": "나", "text": "계약서. 도장. 또 서류다.", "inner": true}]
	for s: Dictionary in chapter["scenes"]:      # 이어지는 장면(1-8)을 통째로 붙인다
		if s["id"] == _boss_info.get("then", ""):
			for b: Dictionary in s["blocks"]:
				lines.append_array(b["lines"])
	player.frozen = true
	if _kind == "shroomking":
		_after_talk = func() -> void: _festival()
	elif _kind == "catboss":
		_after_talk = func() -> void:
			Story3.set_step(self, "c3_boss")
			_save()
	elif _kind == "turtle":
		_after_talk = func() -> void:
			player.frozen = true
			_after_talk = func() -> void: _three_papers()
			box.play(scene_lines("3-7"))
	elif _kind == "golem":
		_after_talk = func() -> void: _ice_mural()
	elif _kind == "octo":
		_after_talk = func() -> void: _sword_altar()
	elif _kind == "fogking":
		_after_talk = func() -> void:
			player.frozen = true
			_after_talk = func() -> void: _fog_after()
			box.play(scene_lines("5-7"))
	elif _kind == "injoo":
		_after_talk = func() -> void: _ledger_hall()
	elif _kind == "staple":
		_after_talk = func() -> void: _guards_arrive()
	elif _kind == "gyeoksik":
		_after_talk = func() -> void: _sign10()
	elif _kind == "yeti":
		_after_talk = func() -> void:
			player.frozen = true
			_after_talk = func() -> void: _yeti_after()
			box.play(scene_lines("4-8"))
	else:
		_after_talk = func() -> void: Story.set_step(self, "jelly")
	var nxt: Callable = _after_talk
	_after_talk = func() -> void:
		flags.erase("boss_win")
		nxt.call()
	box.play(lines)


func _bubble(over: Node2D, text: String) -> void:
	var l := Util.label(10, Color(0.1, 0.1, 0.12))
	l.text = text
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(1, 1, 0.96, 0.95)
	sb.set_corner_radius_all(4)
	sb.set_content_margin_all(3)
	sb.content_margin_left = 6
	sb.content_margin_right = 6
	l.add_theme_stylebox_override("normal", sb)
	l.z_index = 95
	over.add_child(l)
	l.position = Vector2(-l.get_minimum_size().x / 2.0, -78)
	var tw := create_tween()
	tw.tween_interval(2.2)
	tw.tween_property(l, "modulate:a", 0.0, 0.4)
	tw.tween_callback(l.queue_free)


const EXP := {"slime": 4, "rat": 5, "bee": 5, "kingslime": 60, "poison": 8, "roar": 9, "treant": 11, "shroomking": 180,
	"cactus": 14, "scorp": 16, "catboss": 420, "turtle": 520,
	"snow": 18, "penguin": 17, "icebat": 17, "golem": 700, "yeti": 900,
	"lakeslime": 26, "crab": 28, "wisp": 27, "fogclone": 0, "octo": 1100, "fogking": 1500,
	"boar": 34, "paper": 40, "injoo": 2000,
	"ticket": 44, "mimic": 48, "stack": 0, "staple": 2500, "silver": 6, "gyeoksik": 2800}


func gain_exp(n: int) -> void:
	_float_text("+%d" % n, player.global_position + Vector2(-8, -74), Color(1, 0.85, 0.4))
	if player.add_exp(n) > 0:
		_float_text("레벨 업!", player.global_position + Vector2(-22, -88), Color(1, 0.95, 0.5))
		for c: Node2D in crew:
			c.set_level(player.level)
			c.res = c.res_max


func _story_obj_check() -> void:
	flags["step"] = "c2_case"
	flags["minari_q"] = true
	flags["lulu_q"] = true
	flags["clue_cook"] = true
	print("할 일 칸: [%s]" % Story.objective(self).replace("
", " / "))
	await _wait(0.3)
	print("할 일 글: %s, 줄 %d, 크기 %s, 줄높이 %d" % [JSON.stringify(hud._quest_text.text), hud._quest_text.get_line_count(), hud._quest_text.size, hud._quest_text.get_line_height()])


## 몬스터 다시 나오기: 구역 자료에 적힌 몬스터는 쓰러지고 RESPAWN초 뒤 제자리에 다시 나온다(주인공이 가까이 있으면 조금 더 기다린다).
const RESPAWN := 12.0
var _respawns: Array = []      ## [{kind, pos, t, area}]


func _tick_respawn(delta: float) -> void:
	for r: Dictionary in _respawns:
		if r["area"] != area_id:
			continue
		r["t"] -= delta
		if r["t"] <= 0.0 and not box.active and not _moving_area:
			if player.position.distance_to(r["pos"]) < 220.0:
				r["t"] = 2.0
				continue
			var m: Node2D = spawn_monster(r["kind"], r["pos"])
			m.set_meta("respawn", r["pos"])
			m.modulate.a = 0.0
			create_tween().tween_property(m, "modulate:a", 1.0, 0.6)
			r["done"] = true
	_respawns = _respawns.filter(func(r: Dictionary) -> bool: return not r.get("done", false) and r["area"] == area_id)


func _on_monster_defeated(kind: String) -> void:
	gain_exp(int(EXP.get(kind, 3)))
	if Quests.GOLD.has(kind):
		gold += Quests.GOLD[kind][0] + randi() % (Quests.GOLD[kind][1] - Quests.GOLD[kind][0] + 1)
	if Quests.DROPS.has(kind) and randf() < float(Quests.DROPS[kind][1]):
		var it: String = Quests.DROPS[kind][0]
		items[it] = int(items.get(it, 0)) + 1
		Sound.play("pickup", -4.0)
		_float_text("+" + Quests.NAMES[it], player.global_position + Vector2(-30, -84), Color(0.8, 1.0, 0.7), it)
	kills[kind] = int(kills.get(kind, 0)) + 1
	if _scene_free():
		_save()                             # 장면 도중(대화·묶임·구역 이동)에는 장면이 끝날 때 저장된다


## 보스전에서 쓰러졌을 때 다시 일어나는 곳: 싸운 구역 → [그때 단계, 일어날 구역, 자리]
const RETRY_AT := {
	"checkpoint": ["c6_highway", "highway", Vector2(1860, 545)],
	"hall": ["c7_boss", "capital", Vector2(1525, 610)],
	"luluroom": ["c10_boss", "palhall", Vector2(1745, 330)],
}


func _on_died() -> void:
	_moving_area = true
	await _wait(1.6)
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", 1.0, 0.5)
	await tw.finished
	if Story.step(self) in ["c11_boss1", "c11_boss2"]:
		# 국장전: 마을이 아니라 문서고 국장실 문 앞에서(창구 일곱 처리 기록·일행은 그대로, 국장은 1단계부터)
		Story11.set_step(self, "c11_boss1")
		_papers11 = 2 * Story11.ORDER.size()
		_ult11 = {}
		flags["bench"] = BENCH11.duplicate()
		refresh_cast(false)
		load_area("archive11", DOOR11)
	elif Story.step(self) == "c10_sneak" and area_id != "town":
		load_area("capital", CAP10_START)   # 잠입 중(가도 등에서) 쓰러짐: 마을이 아니라 왕도 골목에서 다시
	elif RETRY_AT.has(area_id) and Story.step(self) == RETRY_AT[area_id][0]:
		# 멀리 떨어진 장의 보스전: 마을까지 돌려보내지 않고 그 보스 입구 앞에서(배편·이동석을 다시 찾지 않게)
		load_area(RETRY_AT[area_id][1], RETRY_AT[area_id][2])
	else:
		load_area("town")            # 쓰러지면 마을 광장에서 다시 일어난다(돈은 줄지 않는다)
	player.revive()
	var tw2 := create_tween()
	tw2.tween_property(_fade, "color:a", 0.0, 0.6)
	await tw2.finished
	_moving_area = false
	_save()


func _float_text(text: String, at: Vector2, color: Color, icon: String = "") -> void:
	var l := Util.label(11, color)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 4)
	l.text = text
	l.position = at + Vector2(-6, 0)
	_float_layer.add_child(l)
	var tex := Util.item_icon(icon) if icon != "" else null
	if tex != null:
		# 물건 그림을 글씨 왼쪽에 붙여 같이 떠오르게 한다
		var tr := TextureRect.new()
		tr.texture = tex
		tr.size = Vector2(20, 20)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.position = Vector2(-22, -3)
		l.add_child(tr)
		l.position.x += 12
		var pop := create_tween()
		tr.scale = Vector2(0.3, 0.3)
		tr.pivot_offset = Vector2(10, 10)
		pop.tween_property(tr, "scale", Vector2(1.2, 1.2), 0.12)
		pop.tween_property(tr, "scale", Vector2.ONE, 0.1)
		var tw0 := create_tween()
		tw0.tween_property(l, "position:y", at.y - 22.0, 0.9)
		tw0.parallel().tween_property(l, "modulate:a", 0.0, 0.5).set_delay(0.5)
		tw0.tween_callback(l.queue_free)
		return
	var tw := create_tween()
	tw.tween_property(l, "position:y", at.y - 18.0, 0.5)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 0.5).set_delay(0.2)
	tw.tween_callback(l.queue_free)


## 화면을 어둡게 했다가 옆 구역에서 밝힌다.
func go_to(exit: Dictionary) -> void:
	if _moving_area:
		return
	_moving_area = true
	player.frozen = true
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", 1.0, 0.25)
	await tw.finished
	player.frozen = false               # 들어서자마자 시작하는 장면이 다시 묶는지 본다
	load_area(exit["to"], exit["at"], exit.get("face", -1))
	await get_tree().process_frame
	var scene_on: bool = player.frozen or box.active
	if not scene_on:
		player.frozen = true
	var tw2 := create_tween()
	tw2.tween_property(_fade, "color:a", 0.0, 0.3)
	await tw2.finished
	if box.active:
		player.frozen = true            # 들어서자마자 대화가 열렸다: 대화가 끝날 때(_on_talk_finished) 풀린다
	elif not scene_on:
		player.frozen = false           # 장면이 묶어 둔 것은 그 장면이 푼다
	_moving_area = false
	if not scene_on:
		_save()                         # 들어서자마자 장면이 시작됐으면 저장하지 않는다(장면 도중 저장 막기)


func _process(_delta: float) -> void:
	_seat11_sync()
	play_sec += _delta
	for k: int in _hold.keys():
		_hold[k]["t"] += _delta
		if not _hold[k]["fired"] and _hold[k]["t"] >= 0.35:
			_hold[k]["fired"] = true
			give_skill(k)
	# 보스: 둥지에 들어서면 대화 뒤에 싸움이 시작된다
	var fighting: bool = boss != null and is_instance_valid(boss) and not boss.state in ["sleep", "gone"] \
		and not (_seat11 != null and is_instance_valid(_seat11))     # 국장이 책상 뒤에 앉은 대본 장면에서는 체력 줄을 숨긴다
	_boss_back.visible = fighting
	_boss_fill.visible = fighting
	_boss_name.visible = fighting
	if fighting:
		_boss_fill.size.x = 296.0 * float(boss.hp) / float(boss.max_hp)
		_boss_name.text = boss.display_name() + (("  (젤리 방패)" if boss.shield else "  (방패 깨짐!)") if boss.kind == "kingslime" else "")
	if fighting:
		hud.set_boss(true, boss.display_name(), float(boss.hp) / float(boss.max_hp), boss.note())
	else:
		hud.set_boss(false)
		if player.hp <= 30:
			_say_once(player, "나/체력이 낮을 때")
	_goal.text = Story.objective(self) if flags.has("step") and flags["step"] != "free" else ""
	var mark_test := ""
	for a_: String in OS.get_cmdline_user_args():
		if a_.begins_with("--mark="):
			mark_test = a_.trim_prefix("--mark=")      # 시험: 모든 사람 머리 위에 같은 표시
	for n: Node2D in npcs:
		n.mark = mark_test if mark_test != "" else (Quests.mark(self, n.who) if not box.active else "")
	hud.set_side(Quests.active_lines(self))
	hud.set_wallet(gold, int(items.get("pot", 0)))
	_auto_skills(_delta)
	_ch6_tick(_delta)
	_ch7_tick(_delta)
	_ch10_tick()
	_ch11_tick(_delta)
	_ch8_tick(_delta)
	_check_balls()
	_fog_follow()
	hud.set_lineup_can(_joined().size() > 3)
	_tick_respawn(_delta)
	hud.set_auto(flags.get("auto_skill", true), not party.is_empty())
	_update_map()
	_guide.tick(_delta)
	if _right_held:                       # 오른쪽을 누른 채 끄는 중: 마우스 자리로 길을 다시 잡는다
		_repath -= _delta
		if not Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) or box.active or player.frozen:
			_right_held = false
		elif _repath <= 0.0 and get_global_mouse_position().distance_to(_walk_goal) > 12.0:
			walk_to(get_global_mouse_position(), false)
	var hand: bool = not box.active and not player.frozen and hud.button_at(hud.get_local_mouse_position()).is_empty() and npc_under_mouse() != null
	if hand != _hand_cursor:            # 사람 위에서는 손가락 모양(누르면 말을 건다)
		_hand_cursor = hand
		Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if hand else Input.CURSOR_ARROW)
	if hud.bag_open():
		hud.show_bag(_bag_data())
	for p: Variant in pickups:
		if is_instance_valid(p) and p.global_position.distance_to(player.global_position) < 22.0:
			items[p.item] = int(items.get(p.item, 0)) + 1
			Sound.play("pickup")
			_float_text("%s 찾았다!" % Quests.NAMES[p.item], p.global_position + Vector2(-30, -40), Color(1, 0.95, 0.5), p.item)
			p.queue_free()
			_save()
	pickups = pickups.filter(func(p: Variant) -> bool: return is_instance_valid(p))
	_near_board = Quests.BOARDS.has(area_id) and player.position.distance_to(_board_at()) < 72.0 and not box.active
	var stone: Variant = _areas[area_id].get("spots", {}).get("stone")
	var stone_at: Variant = _areas[area_id].get("spots", {}).get("stone_at")
	_near_stone = stone != null and not box.active and (player.position.distance_to(stone + Vector2(0, 40)) < 60.0 		or (stone_at != null and player.position.distance_to(stone_at) < 40.0))
	if _near_stone and _near == null:
		_prompt.visible = true
		_prompt.text = _f_hint("이동석")
		_prompt.position = stone + Vector2(-_prompt.size.x / 2.0, -96)
	_first_meetings()
	if board_open:
		_update_board()
	# 1-9 끝: 고친 다리 앞에 서면 배웅 장면이 나오고 1장이 끝난다
	var left: Array = Quests.required_left(self)
	if Story.step(self) == "depart" and area_id == "east" and not left.is_empty() and Rect2(1235, 470, 90, 150).has_point(player.position):
		if not _depart_warned:
			_depart_warned = true
			var names: Array = []
			for d: Dictionary in left:
				names.append("%s(%s)" % [d["title"], d["giver"]])
			hud.show_tip("떠나기 전에", "마을 사람들 부탁이 남았다.\n" + "\n".join(names))
	elif Story.step(self) == "depart" and area_id == "east" and not box.active and not _moving_area \
			and Rect2(1235, 470, 90, 150).has_point(player.position):
		player.frozen = true
		_after_talk = func() -> void:
			Story.set_step(self, "end")
			var tw := create_tween()
			tw.tween_property(_end_text, "modulate:a", 1.0, 0.8)
			tw.tween_interval(3.0)
			tw.tween_property(_end_text, "modulate:a", 0.0, 1.2)
		box.play(find_block("1-9", "다리 앞"))
	_exit_signs()
	if boss != null and is_instance_valid(boss) and boss.state == "sleep" and not box.active and not _moving_area \
			and Story.at_least(self, _boss_info.get("need", "boss")) \
			and (_boss_info["trigger"] as Rect2).has_point(player.position):
		player.frozen = true
		_after_talk = func() -> void:
			boss.wake()
			if _boss_info.get("kind", "") == "fogking" and not flags.get("tip_bench", false):
				flags["tip_bench"] = true
				hud.show_tip("쉬는 동료 부르기", "뭉게는 단계마다 수법이 바뀝니다. 같이 싸우지 않는 동료도\n4·5·6·7 키로 불러 맡은 일을 시킬 수 있습니다.")
		box.play(_boss_before())
	hud.set_player(player.hp, player.max_hp)
	hud.set_level(player.level, float(player.exp) / float(player.exp_need()))
	hud.set_stamina(player.sp, Player.MAX_SP, player.mp, Player.MAX_MP, player.tired > 0.0)
	var sts: Array = []
	for pair: Array in [["poison", player.poison], ["fear", player.fear], ["cheer", player.cheer], ["beat", player.beat]]:
		if float(pair[1]) > 0.0:
			sts.append({"id": pair[0], "left": pair[1]})
	hud.set_status(sts)
	_hard_said = max(0.0, _hard_said - _delta)
	hud.set_quest(_goal.text)
	hud.set_hint_visible(not box.active)
	var plist: Array = []
	for i in party.size():
		var c: Node2D = party[i]
		plist.append({"name": "%s %d" % [c.display_name(), c.level], "face": FACE[c.id], "duty": c.duty_name(),
			"ready": 1.0 if c.res >= c.cost() and c.duty_left <= 0.0 else 0.0, "key": i + 1,
			"ult": c.ult / 100.0 if c.knows_ult() else 0.0, "skill2": c.skill2_name(), "ult_name": c.ult_name(),
			"s2known": c.knows_skill2(), "s2left": c.SKILL2_AT - c.grown(), "ultknown": c.knows_ult(), "ultleft": c.ULT_AT - c.grown(),
			"duty_desc": c.desc("duty_desc"), "skill2_desc": c.desc("skill2_desc"), "ult_desc": c.desc("ult_desc"),
			"cost_txt": "%d" % int(c.cost()), "s2cost_txt": "%d" % int(c.skill2_cost()), "s2ok": c.res >= c.skill2_cost() and c.state != "skill",
			"hold": (_hold[i]["t"] / 0.35) if _hold.has(i) and not _hold[i]["fired"] else 0.0,
			"hp": float(c.hp) / float(c.hp_max), "res": c.res / c.res_max, "res_kind": c.res_kind,
			"cost": c.cost() / c.res_max})
	hud.set_party(plist)
	var sk: Array = []
	for i in Player.SKILLS.size():
		var k: Dictionary = Player.SKILLS[i]
		var why: String = player.skill_block(i)
		sk.append({"id": k["id"], "name": k["name"], "key": k["key"], "mp": k["mp"], "teach": k["teach"], "desc": k["desc"],
			"locked": not player.learned.get(k["id"], false), "ok": why == "", "mp_ok": player.mp >= float(k["mp"]),
			"cool": player.cool[i] / float(k["cool"]), "cool_s": player.cool[i], "cool_max": k["cool"]})
	hud.set_skills(sk if player.armed else [])
	_check_tips()
	_hp_fill.size.x = 120.0 * float(player.hp) / float(player.max_hp)
	_hp_text.text = "%d / %d" % [player.hp, player.max_hp]
	var parts: Array = []
	for k: String in kills:
		parts.append("%s %d" % [Monster.KINDS[k]["name"], kills[k]])
	_kill_text.text = "잡은 수  " + "  ".join(parts) if not parts.is_empty() else ""
	monsters = monsters.filter(func(m: Variant) -> bool: return is_instance_valid(m))
	for i in party.size():
		var c: Node2D = party[i]
		var ready_f: float = c.res / c.res_max
		_slots[i]["fill"].size.x = 46.0 * ready_f
		_slots[i]["fill"].color = Color(0.5, 0.9, 0.5) if ready_f >= 1.0 else Color(0.9, 0.7, 0.3)
	if not _moving_area and not box.active:
		for e: Dictionary in _areas[area_id]["exits"]:
			if (e["rect"] as Rect2).has_point(player.position):
				if (e.has("need") and not Story.at_least(self, e["need"])) or (e.has("flag") and not flags.get(e["flag"], false)):
					# 아직 갈 때가 아니다: 한 걸음 물리고 까닭을 띄운다
					var r: Rect2 = e["rect"]
					player.position += (player.position - r.get_center()).normalized() * 14.0
					var by_mouse: bool = not player.walk_path.is_empty()
					if by_mouse:              # 마우스로 걸어오던 길이면 거기서 멈춘다(밀려났다 다시 들어가며 떨지 않게)
						player.walk_path = PackedVector2Array()
						player.on_arrive = Callable()
						_right_held = false
					if by_mouse or not _said.has("need_" + e["to"]):
						_said["need_" + e["to"]] = true
						_float_text(e.get("why", "아직은…"), player.global_position + Vector2(-60, -84), Color(0.9, 0.9, 0.9))
					continue
				go_to(e)
				break
	_near = null
	if not box.active:
		var best := TALK_RANGE
		for n: Node2D in npcs:
			var d: float = (n.get_meta("talk_at") as Vector2 if n.has_meta("talk_at") else n.position).distance_to(player.position)
			if d < best:
				best = d
				_near = n
	if _near == null and _near_board:
		_prompt.visible = true
		_prompt.text = _f_hint("게시판")
		_prompt.position = _board_at() + Vector2(-_prompt.size.x / 2.0, -90)
		return
	if _near == null and _near_stone:
		var st: Vector2 = _areas[area_id]["spots"]["stone"]
		_prompt.visible = true
		_prompt.text = _f_hint("이동석")
		_prompt.position = st + Vector2(-_prompt.size.x / 2.0, -96)
		return
	_prompt.visible = _near != null
	if _near:
		_prompt.text = _f_hint(_near.who + (" · 가게" if _shop_ready(_near) else " · 쉬기" if _inn_ready(_near) else ""))
		_prompt.position = _near.position + Vector2(-_prompt.size.x / 2.0, -78)


## F9: 소리 창(전체·음악·효과음). 열려 있는 동안 게임을 멈춘다.
func open_sound_panel() -> void:
	if get_tree().paused:
		return
	Sound.play("win_open", -8.0)
	var p: Control = preload("res://ui/sound_panel.gd").new()
	hud.get_parent().add_child(p)
	_sound_panel = p
	get_tree().paused = true
	p.closed.connect(func() -> void: get_tree().paused = false)
	(func() -> void:
		p.reset_size()
		p.position = ((Vector2(640, 360) - p.size) / 2.0).round()).call_deferred()


## 가까이 가면 뜨는 안내: "F" 글자는 F로 한 번 말을 걸어 보기 전까지만 붙인다
func _f_hint(name: String) -> String:
	return name if flags.get("f_known", false) else "F  " + name


func _unhandled_input(event: InputEvent) -> void:
	if _credits_on:
		if (event is InputEventKey and event.pressed and not event.echo) or (event is InputEventMouseButton and event.pressed):
			_credits_skip = true
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("interact") and _prompt.visible and not flags.get("f_known", false):
		flags["f_known"] = true            # F를 알았다: 다음부터는 이름만
	# 화면 크기는 창이 열려 있든 대화 중이든 늘 바꿀 수 있다
	if event.is_action_pressed("fullscreen"):
		hud.show_skill(Screen.toggle_fullscreen())
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("winsize"):
		hud.show_skill(Screen.next_size())
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo and (event as InputEventKey).keycode == KEY_F8:
		hud.show_skill(Screen.toggle_guide())
		Sound.play("click", -6.0)
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo and (event as InputEventKey).keycode == KEY_F9:
		open_sound_panel()
		get_viewport().set_input_as_handled()
		return
	if _choice12 != null and is_instance_valid(_choice12):
		var opts := choice12_options()
		for k in opts.size():
			if event.is_action_pressed("order_%d" % (k + 1)):
				pick12(opts[k][0])
				get_viewport().set_input_as_handled()
				return
	if board_open:
		for k in 3:
			if event.is_action_pressed("order_%d" % (k + 1)):
				_board_pick(k)
				get_viewport().set_input_as_handled()
				return
		if event.is_action_pressed("interact") or event.is_action_pressed("close"):
			_close_board()
			get_viewport().set_input_as_handled()
			return
	if hud.lineup_open():
		if event.is_action_pressed("close") or event.is_action_pressed("lineup") or event.is_action_pressed("interact"):
			_close_lineup()
			get_viewport().set_input_as_handled()
			return
	if hud.phone_open() and not box.active:      # 대화(컷신) 중의 휴대폰은 대사를 넘기는 키에 닫히지 않는다
		var put_away: bool = event.is_action_pressed("close") or event.is_action_pressed("bag") or event.is_action_pressed("interact") \
			or (event is InputEventMouseButton and event.pressed)
		if put_away:
			hud.show_phone({})
		if put_away or event is InputEventKey:
			get_viewport().set_input_as_handled()
		return
	if hud.shop_open():
		for k in 3:
			if event.is_action_pressed("order_%d" % (k + 1)):
				_shop_pick(k)
				get_viewport().set_input_as_handled()
				return
		if event.is_action_pressed("move_left") or event.is_action_pressed("move_right"):
			_shop_tab = "sell" if _shop_tab == "buy" else "buy"
			_update_shop()
			get_viewport().set_input_as_handled()
			return
		if event.is_action_pressed("interact") or event.is_action_pressed("close"):
			_close_shop()
			get_viewport().set_input_as_handled()
			return
	if hud.bag_open() or hud.big_map_open():
		var closing: bool = event.is_action_pressed("close") or (hud.bag_open() and event.is_action_pressed("bag")) \
			or (hud.big_map_open() and event.is_action_pressed("map"))
		if closing:
			_close_panels()
			get_viewport().set_input_as_handled()
			return
	if not box.active and not board_open and not _moving_area and not hud.shop_open():
		if event.is_action_pressed("bag"):
			_open_bag()
			get_viewport().set_input_as_handled()
			return
		if event.is_action_pressed("map"):
			_open_map()
			get_viewport().set_input_as_handled()
			return
		if event.is_action_pressed("close") and not hud._help and can_save():
			open_game_menu()                  # 아무 창도 없을 때 Esc: 게임 메뉴
			get_viewport().set_input_as_handled()
			return
	if event.is_action_pressed("interact") and _near == null and _near_board and not box.active:
		_open_board()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("potion") and not box.active:
		drink_potion()
	if event.is_action_pressed("help"):
		hud.toggle_help(_help_text())
	# 오른쪽 클릭: 그 자리까지 걸어간다(누른 채 끌면 계속 따라간다). 사람 위면 말을 건다
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		_right_held = event.pressed
		if event.pressed and not box.active and not player.frozen and not get_tree().paused \
				and hud.button_at(hud.get_local_mouse_position()).is_empty():
			var who2: Node2D = npc_under_mouse()
			if who2 != null:
				_right_held = false
				_click_talk(who2)
			else:
				walk_to(get_global_mouse_position(), true)
			get_viewport().set_input_as_handled()
			return
	# 사람을 마우스로 눌렀다: 가까우면 바로 말을 걸고, 멀면 걸어가서 건다
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and not box.active \
			and hud.button_at(hud.get_local_mouse_position()).is_empty() and not player.frozen and not get_tree().paused:
		var who: Node2D = npc_under_mouse()
		if who != null:
			_click_talk(who)
			get_viewport().set_input_as_handled()
			return
	# 화면 틀의 단추를 마우스로 눌렀다
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and not box.active:
		var b: Dictionary = hud.button_at(hud.get_local_mouse_position())
		if not b.is_empty():
			match b["kind"]:
				"me":
					var why: String = player.try_skill(b["idx"])
					if why != "":
						_float_text(why, player.global_position + Vector2(-30, -70), Color(0.85, 0.85, 0.85))
				"duty": give_order(b["idx"])
				"board": _board_pick(b["idx"])
				"board_close": _close_board()
				"auto": _toggle_auto()
				"quest_fold": hud.toggle_quest()
				"quest_goal", "side_goal":
					var tg: Dictionary = {} if b["kind"] == "quest_goal" else Quests.goal_of(self, String(b.get("id", "")))
					if Screen.guide_mode() == "off":
						_float_text("길 안내가 꺼져 있다 (F8)", player.global_position + Vector2(-50, -84), Color(0.85, 0.85, 0.85))
					elif _guide.flash(tg):
						Sound.play("click", -6.0)
					else:
						_float_text("이 근처에서 하면 된다" if not tg.is_empty() else "지금은 안내할 길이 없다", player.global_position + Vector2(-50, -84), Color(0.85, 0.85, 0.85))
				"lineup_open": _open_lineup()
				"lineup_close": _close_lineup()
				"lineup_pick": _lineup_pick(b["idx"])
				"shop_tab":
					_shop_tab = "buy" if b["idx"] == 0 else "sell"
					_update_shop()
				"shop_buy", "shop_sell": _shop_pick(b["idx"])
				"shop_sell_all":
					var m2: String = Shop.sell_all(self, b["idx"])
					_update_shop()
					hud.shop_say(m2)
					_save()
				"bag":
					if hud.bag_open(): _close_panels()
					else: _open_bag()
				"map":
					if hud.big_map_open(): _close_panels()
					else: _open_map()
				"bag_page":
					hud.bag_page += 1
					Sound.play("click", -6.0)
					hud.queue_redraw()
				"item":
					var its: Array = _bag_items()
					if b["idx"] < its.size() and its[b["idx"]]["id"] == "pot":
						drink_potion()
					elif b["idx"] < its.size() and its[b["idx"]]["id"] == "phone":
						_open_phone()
					elif b["idx"] < its.size() and its[b["idx"]].get("gear", false):
						if Shop.equip(self, its[b["idx"]]["id"]):
							Sound.play("equip")
							_float_text("%s 찼다" % Util.josa(Shop.name_of(its[b["idx"]]["id"]), "을", "를"), player.global_position + Vector2(-30, -70), Color(1, 0.95, 0.6))
						hud.show_bag(_bag_data())
				"skill": give_skill(b["idx"])
			get_viewport().set_input_as_handled()
			return
	if event.is_action_pressed("quest") and not box.active:
		hud.toggle_quest()
	if event.is_action_pressed("lineup") and not box.active and not _moving_area:
		cycle_bench()
	if event.is_action_pressed("interact") and _near == null and _near_stone and not box.active:
		_touch_stone()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("auto") and not box.active and not party.is_empty():
		_toggle_auto()
	if event.is_action_pressed("show_walls"):
		_walls.visible = not _walls.visible
	for k in 4:
		if event.is_action_pressed("order_%d" % (k + 4)) and not event.is_echo() and not box.active:
			call_bench(k)
	# 지시: 짧게 누르면 맡은 일, 길게(0.35초) 누르면 둘째 기술(필살기 게이지가 차 있으면 필살기)
	for k in 3:
		var act := "order_%d" % (k + 1)
		if event.is_action_pressed(act) and not event.is_echo():
			_hold[k] = {"t": 0.0, "fired": false}
		elif event.is_action_released(act) and _hold.has(k):
			if not _hold[k]["fired"]:
				give_order(k)
			_hold.erase(k)
	if event.is_action_pressed("interact") and _near and not box.active:
		talk_to(_near)
		get_viewport().set_input_as_handled()


## 마우스 오른쪽으로 누른 자리까지 걸어간다(벽은 길찾기로 돌아간다). mark면 누른 자리에 고리를 잠깐 띄운다
func walk_to(p: Vector2, mark: bool) -> void:
	_walk_goal = p
	_repath = 0.15
	var path: PackedVector2Array = _guide._find_path(player.position, p)
	if path.size() > 1:
		path.remove_at(0)
	player.on_arrive = Callable()
	player.walk_path = path
	if mark:
		var m := ClickMark.new()
		m.position = path[path.size() - 1] if not path.is_empty() else p
		m.z_index = -8
		add_child(m)


## 누른 자리 표시: 작아지며 사라지는 고리
class ClickMark extends Node2D:
	var t := 0.0
	func _process(delta: float) -> void:
		t += delta
		if t >= 0.45:
			queue_free()
		queue_redraw()
	func _draw() -> void:
		var k := t / 0.45
		var r := lerpf(14.0, 4.0, k)
		var a := 1.0 - k
		draw_arc(Vector2.ZERO, r, 0.0, TAU, 24, Color(0, 0, 0, 0.55 * a), 4.0)
		draw_arc(Vector2.ZERO, r, 0.0, TAU, 24, Color(1, 0.95, 0.7, a), 2.0)


## 마우스 아래의 사람(그림 둘레). 없으면 null
func npc_under_mouse() -> Node2D:
	var m := get_global_mouse_position()
	var best: Node2D = null
	for n: Node2D in npcs:
		if not is_instance_valid(n) or not n.visible:
			continue
		var r := Rect2(n.position + Vector2(-18, -66), Vector2(36, 72))
		if r.has_point(m) and (best == null or n.position.y > best.position.y):    # 겹치면 앞(아래)에 선 사람
			best = n
	return best


func _talk_spot(n: Node2D) -> Vector2:
	return n.get_meta("talk_at") as Vector2 if n.has_meta("talk_at") else n.position


func _click_talk(n: Node2D) -> void:
	if _talk_spot(n).distance_to(player.position) < TALK_RANGE:
		player.walk_path = PackedVector2Array()
		talk_to(n)
		return
	# 걸어갈 길: 길 안내와 같은 길찾기로, 그 사람 앞(말 걸 수 있는 거리 안)까지
	var path: PackedVector2Array = _guide._find_path(player.position, _talk_spot(n) + Vector2(0, 26))
	if path.size() > 1:
		path.remove_at(0)
	player.walk_path = path
	player.on_arrive = func() -> void:
		if is_instance_valid(n) and not box.active and _talk_spot(n).distance_to(player.position) < TALK_RANGE + 8.0:
			talk_to(n)


func talk_to(n: Node2D) -> void:
	var t: Dictionary = Story.talk(self, n.who)
	if t.has("event"):
		_event9(t["event"])          # 9장: 그림과 함께 시작하는 이야기(우물가, 광장)
		return
	var story_first: bool = Story.step(self) in ["hello", "greet"] or (t.has("then") and n.who in ["촌장", "뚝딱", "철수", "봉구"]) \
		or t.get("first", false)
	if n.who == "뱃사공 노젓개" and t.has("then") and not story_first:
		# 배편이 의뢰에 묻히지 않게: 기슭에서는 늘 배부터, 네벨에서는 의뢰 받기·끝내기만 먼저(진행 안내 대신 배)
		var bq: Dictionary = Quests.talk(self, n.who)
		story_first = area_id == "waitshore" or not bq.has("then")
	if not story_first:
		var sq: Dictionary = Quests.talk(self, n.who)
		if not sq.is_empty():
			if sq.has("then"):
				_after_talk = sq["then"]
			player.frozen = true
			n.talking = true
			box.play(sq["lines"])
			return
	var story_now: bool = t.get("first", false) and not t.is_empty()     # 이야기 차례(4-3 상인 등)면 가판대·여관보다 먼저
	if _shop_ready(n) and not story_now:
		_open_shop(n.who)
		return
	if _inn_ready(n) and not story_now:
		_rest(n)
		return
	if t.is_empty():
		_float_text("…", n.global_position + Vector2(-4, -70), Color.WHITE)
		return
	var lines: Array = t["lines"] if t.has("lines") else find_block(t["scene"], t["block"])
	if lines.is_empty():
		return
	if t.has("then"):
		_after_talk = t["then"]
	player.frozen = true
	n.talking = true
	talked[n.who] = true
	box.play(lines)


## 대본에서 장면 번호와 토막 이름으로 줄들을 찾는다. 이름이 똑같은 토막이 먼저고, 없으면 그 이름으로 시작하는 토막.
func find_block(scene_id: String, prefix: String) -> Array:
	for s: Dictionary in chapter["scenes"]:
		if s["id"] == scene_id:
			for b: Dictionary in s["blocks"]:
				if String(b["name"]) == prefix:
					return b["lines"]
			for b: Dictionary in s["blocks"]:
				if String(b["name"]).begins_with(prefix):
					return b["lines"]
	push_warning("대본에 없음: %s / %s" % [scene_id, prefix])
	return []


func _on_talk_finished() -> void:
	player.frozen = false
	if _after_talk.is_valid():
		var f := _after_talk
		_after_talk = Callable()
		f.call()
	player.input_lock = 0.25     # 대화를 넘긴 누름이 베기로 이어지지 않게
	for n: Node2D in npcs:
		n.talking = false
	# 다음 장면이 이어지는 중(대화가 또 열렸거나 다시 묶였다)이면 저장하지 않는다.
	# 장면 도중의 저장은 불러올 때 장면 첫머리로 돌아갈 수 없어 진행이 끊긴다
	if not box.active and not player.frozen and not _moving_area:
		_save()


## 장면 도중이 아니다: 자동 저장해도 이어 하기가 막히지 않는 때
func _scene_free() -> bool:
	return not box.active and not player.frozen and not _moving_area


func _save() -> bool:
	if _test:
		return true
	if not flags.has("step"):
		flags["step"] = "hello"                 # 이야기는 step이 없으면 처음으로 본다(저장 검사에 걸리지 않게)
	var ok := Util.save_game({"area": area_id, "x": player.position.x, "y": player.position.y, "talked": talked, "kills": kills, "flags": flags,
		"level": player.level, "exp": player.exp, "learned": player.learned,
		"gold": gold, "items": items, "play_sec": play_sec})
	if ok:
		_saved_toast()
	else:
		_toast_at = -99.0
		_saved_toast("✖ 저장하지 못했습니다", Color(1.0, 0.6, 0.55))
	return ok


## 화면 오른쪽 아래에 「저장됨」을 잠깐 띄운다(자주 저장돼도 4초에 한 번만)
var _toast: Label
var _toast_at := -99.0
func _saved_toast(msg: String = "", col: Color = Color(0.8, 1.0, 0.75)) -> void:
	var now := Time.get_ticks_msec() / 1000.0
	if now - _toast_at < 4.0 or hud == null:
		return
	_toast_at = now
	if _toast == null:
		_toast = Util.label(9, Color(0.8, 1.0, 0.75))
		_toast.add_theme_color_override("font_outline_color", Color(0.05, 0.05, 0.05))
		_toast.add_theme_constant_override("outline_size", 4)
		_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		_toast.size = Vector2(120, 14)
		_toast.position = Vector2(640 - 124, 360 - 30)
		_toast.z_index = 30
		_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hud.get_parent().add_child(_toast)
	_toast.text = msg if msg != "" else "✔ 저장됨"
	_toast.add_theme_color_override("font_color", col)
	_toast.size = Vector2(160, 14)
	_toast.position = Vector2(640 - 164, 360 - 30)
	_toast.modulate.a = 1.0
	var tw := _toast.create_tween()
	tw.tween_interval(1.2)
	tw.tween_property(_toast, "modulate:a", 0.0, 0.6)


## 지금 저장해도 되는 때인가(대화·장면 전환·한 장 그림 도중이 아닐 때)
func can_save() -> bool:
	return not _test and not box.active and not player.frozen and not _moving_area and not _cover.visible \
		and flags.has("step")


## 창을 닫을 때: 저장해도 되는 때면 저장하고 끝낸다
func _notification(what: int) -> void:
	if what == NOTIFICATION_EXIT_TREE:
		get_tree().set_auto_accept_quit(true)     # 첫 화면 등 다른 장면은 바로 닫힌다
		return
	if what != NOTIFICATION_WM_CLOSE_REQUEST:
		return
	if not is_node_ready() or not can_save() or _save() or _save_fail_ok == "quit":
		get_tree().quit()                   # 장면 도중(예전처럼 저장 없이)·저장 성공·이미 경고를 봤다
		return
	# 저장 실패: 바로 끄지 않고 메뉴에서 알린다. 한 번 더 닫거나 「끝내기」를 누르면 저장 없이 끝낸다
	if _sound_panel != null and is_instance_valid(_sound_panel):
		_sound_panel.close()                # 소리 창이 메뉴(경고)를 가리지 않게 먼저 닫는다
	if _menu == null or not is_instance_valid(_menu):
		open_game_menu()
	if _menu != null and is_instance_valid(_menu) and _menu.visible:
		_menu.note("저장하지 못했습니다. 한 번 더 닫거나 「끝내기」를 누르면 저장 없이 끝냅니다")
		_save_fail_ok = "quit"              # 경고가 실제로 보였을 때만 다음 닫기를 저장 없이 끝내기로


## Esc: 게임 메뉴(저장하기·소리·설정·첫 화면으로·끝내기). 열려 있는 동안 게임을 멈춘다
var _menu: Control
func open_game_menu() -> void:
	if get_tree().paused or (_menu != null and is_instance_valid(_menu)) or not can_save():
		return
	Sound.play("win_open", -8.0)
	_menu = preload("res://ui/game_menu.gd").new()
	hud.get_parent().add_child(_menu)
	_menu.note("플레이 시간 " + Util.play_time(play_sec))
	get_tree().paused = true
	_save_fail_ok = ""                      # 메뉴를 새로 열면 나가기 경고도 처음부터
	_menu.closed.connect(func() -> void:
		get_tree().paused = false
		_save_fail_ok = "")
	_menu.picked.connect(_menu_pick)


func _menu_pick(what: String) -> void:
	if what != _save_fail_ok:
		_save_fail_ok = ""                  # 같은 경고를 본 바로 다음에 같은 것을 눌렀을 때만 저장 없이 나간다
	match what:
		"save":
			_toast_at = -99.0
			if _save():
				_save_fail_ok = ""
				_menu.note("저장했습니다 (%d번 칸)" % Util.slot)
			else:
				_menu.note("저장하지 못했습니다. 다시 눌러 보세요")
		"sound":
			_menu.visible = false
			var p: Control = preload("res://ui/sound_panel.gd").new()
			hud.get_parent().add_child(p)
			_sound_panel = p
			_center_later(p)
			p.closed.connect(_menu_back)
		"title":
			if not _save() and _save_fail_ok != "title":
				_save_fail_ok = "title"
				_menu.note("저장하지 못했습니다. 한 번 더 누르면 저장 없이 나갑니다")
				return
			get_tree().paused = false
			get_tree().change_scene_to_file("res://main.tscn")
		"quit":
			if not _save() and _save_fail_ok != "quit":
				_save_fail_ok = "quit"
				_menu.note("저장하지 못했습니다. 한 번 더 누르면 저장 없이 끝냅니다")
				return
			get_tree().quit()


var _sound_panel: Control                  ## 열려 있는 소리 창(창 닫기 경고를 가리지 않게)
var _save_fail_ok := ""                    ## 저장이 안 됐는데도 나가겠다고 한 번 더 눌렀다


func _menu_back() -> void:
	if _menu != null and is_instance_valid(_menu):
		_menu.visible = true


func _center_later(p: Control) -> void:
	await get_tree().process_frame
	p.reset_size()
	p.position = ((Vector2(640, 360) - p.size) / 2.0).round()


# ---------------------------------------------------------------- 시험과 확인용
## "-- --shot=x,y,구역": 주인공을 그 자리에 놓고 화면 한 장을 찍고 끝낸다.
func _run_shot(arg: String) -> void:
	_test = true
	var xy := arg.split(",")
	if xy.size() > 2:
		load_area(xy[2])
	player.position = Vector2(float(xy[0]), float(xy[1]))
	_walls.visible = "--walls" in OS.get_cmdline_user_args()
	if "--bag" in OS.get_cmdline_user_args():
		items["jelly"] = 4
		items["honey"] = 2
		items["ball"] = 1
		items["herb"] = 3
		items["spore"] = 2
		player.learned = {"spin": true}
		_open_bag()
	if "--map" in OS.get_cmdline_user_args():
		_open_map()
	if "--sound" in OS.get_cmdline_user_args():
		open_sound_panel()
	if "--side" in OS.get_cmdline_user_args():
		# 시험: 마을 의뢰 셋을 받아 두고 첫 줄에 마우스를 올려 상세 창을 본다
		flags["q"] = {"z0_jelly": {"s": "on"}, "z0_rats": {"s": "on"}, "z0_letter": {"s": "on"}}
		var sc: float = get_window().size.x / 640.0
		Input.warp_mouse(Vector2(60, 161) * sc)
	if "--depart" in OS.get_cmdline_user_args():
		# 시험: 1장 떠나기 전(필수 부탁 넷 중 둘은 진행 중) + 젤리 베개 의뢰를 눌러 길 안내
		flags["step"] = "depart"
		flags["q"] = {"z0_jelly": {"s": "on"}, "z0_glasses": {"s": "on"}}
		items["jelly"] = 2
		print("떠나기 할 일: ", Story.objective(self).replace("\n", " / "))
		print("젤리 의뢰 길: ", Quests.goal_of(self, "z0_jelly"), " 보임 ", _guide.flash(Quests.goal_of(self, "z0_jelly")))
	if "--items" in OS.get_cmdline_user_args():
		# 찾을 물건·떨굼 그림 보기
		for k in 3:
			var pk := Pickup.new()
			pk.item = ["ball", "glasses", "kite"][k]
			pk.label = Quests.NAMES[pk.item]
			pk.position = player.position + Vector2(-90 + k * 90, 60)
			_actors.add_child(pk)
		_float_text("+" + Quests.NAMES["jelly"], player.global_position + Vector2(-30, -84), Color(0.8, 1.0, 0.7), "jelly")
		items["jelly"] = 3
		flags["q"] = {"z0_jelly": {"s": "on", "base": 0, "got": []}, "z0_ball": {"s": "on", "base": 0, "got": []},
			"z0_rats": {"s": "on", "base": int(kills.get("rat", 0)), "got": []}, "z0_bees": {"s": "on", "base": int(kills.get("bee", 0)), "got": []}}
	for a_: String in OS.get_cmdline_user_args():
		if a_.begins_with("--gear="):
			# 시험: 장비 차림 보기(예: --gear=sword2,vest)
			for id: String in a_.substr(7).split(","):
				if not id in Shop.owned(self):
					Shop.owned(self).append(id)
				Shop.equip(self, id)
	if "--auto" in OS.get_cmdline_user_args():
		flags["auto_skill"] = true
		var k0: int = monsters.size()
		await _wait(8.0)
		monsters = monsters.filter(func(m: Variant) -> bool: return is_instance_valid(m))
		print("자동 시험: 몬스터 %d -> %d, 동료 기력 %s" % [k0, monsters.size(), str(party.map(func(c: Node2D) -> int: return int(c.res)))])
	if "--rest" in OS.get_cmdline_user_args():
		player.hp = 10
		player.mp = 0.0
		for n: Node2D in npcs:
			if n.who == "여관 주인":
				talk_to(n)
		await _wait(2.8)
		print("여관 시험: 체력 %d/%d, 마나 %d" % [player.hp, player.max_hp, int(player.mp)])
	if "--bossview" in OS.get_cmdline_user_args() and boss != null:
		boss.wake()
		await _wait(0.4)
	if "--festview" in OS.get_cmdline_user_args():
		var king := Sprite2D.new()
		king.texture = load("res://art/monster/shroomking_03.png")
		king.region_enabled = true
		king.centered = false
		king.offset = Vector2(-112, -210)
		king.region_rect = Rect2(0, 448, 224, 224)
		king.position = _areas["morel"]["spots"]["king_seat"]
		_actors.add_child(king)
		king.self_modulate = Color(1.55, 1.45, 1.2)
		set_night(true)
	if "--screen" in OS.get_cmdline_user_args():
		print("화면 시작: %s, 모드 %d" % [DisplayServer.window_get_size(), DisplayServer.window_get_mode()])
		print("F10: %s -> %s" % [Screen.next_size(), DisplayServer.window_get_size()])
		await _wait(0.5)
		var out2 := ProjectSettings.globalize_path("res://").path_join("../_shots")
		await _shot(out2, "screen-1080")
		print("F11: %s -> 모드 %d, %s" % [Screen.toggle_fullscreen(), DisplayServer.window_get_mode(), DisplayServer.window_get_size()])
		await _wait(0.5)
		print("F11: %s -> 모드 %d" % [Screen.toggle_fullscreen(), DisplayServer.window_get_mode()])
		print("F10: %s" % Screen.next_size())
		print("F10: %s" % Screen.next_size())
		print("끝 크기 %s" % DisplayServer.window_get_size())
	if "--shop2" in OS.get_cmdline_user_args():
		gold = 400
		items["spore"] = 19
		items["herb"] = 2
		for n: Node2D in npcs:
			if n.who == "모렐 상인":
				talk_to(n)
		var atk0: int = player.damage_of(10)
		_shop_pick(1)
		if "--sell" in OS.get_cmdline_user_args():
			_shop_tab = "sell"
			_update_shop()
		print("2장 가판대: 열림 %s, 주인 %s, 돈 %d, 무기 %s, 공격 %d -> %d, 차림 %s" % [hud.shop_open(), _shop_who, gold, Shop.gear(self)["weapon"], atk0, player.damage_of(10), player.outfit])
	if "--respawn" in OS.get_cmdline_user_args():
		var n0: int = monsters.size()
		for m: Variant in monsters.duplicate():
			if is_instance_valid(m) and m.global_position.distance_to(player.position) > 250.0:
				m.take_hit(9999, m.global_position, 0.0, "arrow")
		await _wait(1.0)
		var n1: int = monsters.filter(func(m: Variant) -> bool: return is_instance_valid(m)).size()
		await _wait(RESPAWN + 1.5)
		var n2: int = monsters.filter(func(m: Variant) -> bool: return is_instance_valid(m)).size()
		print("다시 나오기: 처음 %d, 잡은 뒤 %d, %d초 뒤 %d" % [n0, n1, int(RESPAWN + 1.5), n2])
		_story_obj_check()
	if "--walkup" in OS.get_cmdline_user_args():
		Input.action_press("move_up")
		await _wait(2.5)
		Input.action_release("move_up")
		await _wait(0.8)
		print("위로 걸은 뒤 구역: %s" % area_id)
	if "--fold" in OS.get_cmdline_user_args():
		hud.toggle_quest()
	if "--sidelist" in OS.get_cmdline_user_args():
		flags["step"] = "c2_boss"
		flags["q"] = {"z1_hat": {"s": "on", "base": 0, "got": []}, "z1_dog": {"s": "on", "base": 0, "got": []},
			"z1_diary": {"s": "on", "base": 0, "got": []}, "z1_herb2": {"s": "on", "base": 0, "got": []}, "z1_poison": {"s": "on", "base": 0, "got": []}}
		items["hat"] = 1
		items["herb"] = 3
	if "--finditems" in OS.get_cmdline_user_args():
		flags["step"] = "c2_boss"
		flags["q"] = {"z1_dog": {"s": "on", "base": 0, "got": []}, "z1_hat": {"s": "on", "base": 0, "got": []}}
		items.erase("collar")
		items.erase("hat")
		refresh_pickups()
		player.position = Vector2(1600, 300)
	if "--lineup" in OS.get_cmdline_user_args():
		flags["minari"] = true
		flags["lulu"] = true
		flags["bench"] = ["bonggu"]
		refresh_cast()
		_open_lineup()
		_lineup_pick(3)
		print("동료 바꾸기: 쉬는 사람 %s, 같이 %s" % [flags["bench"], str(party.map(func(c: Node2D) -> String: return c.display_name()))])
	if "--board2" in OS.get_cmdline_user_args():
		print("게시판 앞: %s, 가까움 %s" % [_board_at(), player.position.distance_to(_board_at()) < 40.0])
		_open_board()
		print("모렐 게시판: %s" % str(Quests.board(self).map(func(b: Dictionary) -> String: return Quests.board_title(b))))
	if "--papers" in OS.get_cmdline_user_args():
		_papers = Control.new()
		_papers.set_script(load("res://ui/three_papers.gd"))
		hud.add_child(_papers)
		_papers.mode = 4
	if "--mural" in OS.get_cmdline_user_args():
		_show_mural()
	if "--shop3" in OS.get_cmdline_user_args():
		gold = 900
		for n: Node2D in npcs:
			if n.who == "오아시스 상인":
				talk_to(n)
		_shop_pick(2)
		print("3장 가판대: 주인 %s, 옷 %s, 받는 피해 %d%%, 차림 %s" % [_shop_who, Shop.gear(self)["armor"], int(player.armor_cut * 100), player.outfit])
	if "--boardt" in OS.get_cmdline_user_args():      # 오아시스 게시판
		load_area("oasis")
		await _wait(0.8)
		player.position = Vector2(960, 966)      # 게시판 정면 아래
		await _wait(0.3)
		print("오아시스 게시판: 가까움 %s, near %s, 안내 %s [%s]" % [_near_board, _near.who if _near else "없음", _prompt.visible, _prompt.text])
		_press("interact")
		await _wait(0.5)
		print("  열림 %s, 의뢰 %s" % [board_open, str(Quests.board(self).map(func(b: Dictionary) -> String: return Quests.board_title(b)))])
		await _shot(ProjectSettings.globalize_path("res://").path_join("../_shots"), "oasis-board")
	if "--stonet" in OS.get_cmdline_user_args():      # 테르멘 이동석
		flags["step"] = "c4_cave"
		flags["stamp_morel"] = true
		flags["stamp_oasis"] = true
		for at: Vector2 in [Vector2(128, 550), Vector2(100, 552), Vector2(160, 552), Vector2(70, 560)]:
			if area_id != "termen":
				load_area("termen")
				await _wait(0.8)
			player.position = at
			await _wait(0.3)
			print("테르멘 %s→%s: 설 수 있음 %s, near %s, near_stone %s, 안내 %s [%s]" % [at, player.position.round(), player.can_stand(player.position), _near.who if _near else "없음", _near_stone, _prompt.visible, _prompt.text])
		player.position = Vector2(128, 550)
		await _wait(0.3)
		_press("interact")
		await _wait(1.5)
		print("F 뒤 구역: %s" % area_id)
	if "--stonef" in OS.get_cmdline_user_args():
		await _wait(0.5)
		print("이동석 앞: near %s, near_stone %s, near_board %s" % [_near.who if _near else "없음", _near_stone, _near_board])
		_press("interact")
		await _wait(0.5)
		print("F 뒤: 대화 %s, 첫 줄 %s" % [box.active, str(box._pages[0]) if box.active else "-"])
		await _wait(1.5)
		print("이동석 뒤 구역(모렐): %s, 자리 %s, 설 수 있음 %s" % [area_id, player.position.round(), player.can_stand(player.position)])
		player.position = Vector2(240, 515)
		await _wait(0.3)
		_press("interact")
		await _wait(1.5)
		print("되돌아감: %s, 자리 %s" % [area_id, player.position.round()])
	if "--talkshop" in OS.get_cmdline_user_args():
		for n: Node2D in npcs:
			if n.who == "상인":
				talk_to(n)
		print("상인에게 말 걸기: 가판대 %s" % hud.shop_open())
	if "--shop" in OS.get_cmdline_user_args():
		gold = 300
		items["jelly"] = 4
		var atk0: int = player.damage_of(10)
		_open_shop()
		_shop_pick(0)
		_shop_pick(1)
		print("상점 시험: 돈 %d, 장비 %s, 공격 %d -> %d, 가진 것 %s" % [gold, str(Shop.gear(self)), atk0, player.damage_of(10), str(Shop.owned(self))])
		if "--sell" in OS.get_cmdline_user_args():
			_shop_tab = "sell"
			_update_shop()
			_shop_pick(0)
			print("팔기 시험: 젤리 %d, 돈 %d" % [int(items.get("jelly", 0)), gold])
	if "--board" in OS.get_cmdline_user_args():
		flags["board"] = [{"kind": "collect", "tgt": "honey", "need": 4, "gold": 30, "exp": 20, "base": 0}] + flags.get("board", []).slice(1)
		_open_board()
	if "--phone" in OS.get_cmdline_user_args():
		_open_bag()
		_open_phone()
	if "--menu" in OS.get_cmdline_user_args():
		_test = false                    # 시험: 게임 메뉴 모습(열기만, 저장은 안 한다)
		open_game_menu()
		_test = true
		get_tree().paused = false
		_saved_toast()
	for a_: String in OS.get_cmdline_user_args():
		if a_.begins_with("--rightwalk="):
			# 시험: 오른쪽 클릭으로 그 자리까지 걷기 "--rightwalk=x,y"
			var xy2 := a_.trim_prefix("--rightwalk=").split(",")
			var goal := Vector2(float(xy2[0]), float(xy2[1]))
			if "--early" in OS.get_cmdline_user_args():
				flags["step"] = "c2_hunt"          # 시험: 둥지 입구가 아직 잠긴 때
			walk_to(goal, true)
			print("오른쪽 걷기: 길 점 %d개" % player.walk_path.size())
			var worst := 0.0           # 구른 뒤 목표에서 멀어진 가장 큰 거리(되돌아가면 커진다)
			var best_d := INF
			for i in 200:
				await _wait(0.1)
				if i == 8 and "--roll" in OS.get_cmdline_user_args():
					Input.action_press("roll")      # 시험: 걸어가다 한 바퀴 구르기
					await get_tree().physics_frame
					await get_tree().physics_frame
					Input.action_release("roll")
					print("오른쪽 걷기: 구름 (상태 %s)" % player.state)
				var d := player.position.distance_to(goal)
				best_d = minf(best_d, d)
				worst = maxf(worst, d - best_d)
				if player.walk_path.is_empty():
					break
			print("오른쪽 걷기: 가장 많이 되돌아간 거리 %d" % int(worst))
			print("오른쪽 걷기: 도착 %s, 자리 %s, 목표까지 %d" % [player.walk_path.is_empty(), player.position.round(), int(player.position.distance_to(goal))])
	if "--clicktalk" in OS.get_cmdline_user_args():
		# 시험: 멀리서 촌장을 마우스로 누른 것처럼: 걸어가서 말을 거는가
		for n: Node2D in npcs:
			if n.who == "촌장":
				var sc: float = get_window().size.x / 640.0
				Input.warp_mouse(get_viewport().get_canvas_transform() * (n.position + Vector2(0, -30)) * sc)
				await _wait(0.2)
				print("누름 시험: 마우스 아래 %s (마우스 %s, 촌장 %s)" % [npc_under_mouse().who if npc_under_mouse() else "없음", get_global_mouse_position().round(), n.position])
				_click_talk(n)
				print("누름 시험: 길 점 %d개, 거리 %d" % [player.walk_path.size(), int(player.position.distance_to(n.position))])
				for i in 60:
					await _wait(0.1)
					if box.active:
						break
				print("누름 시험: 대화 %s, 자리 %s, 거리 %d, 가까운 사람 %s, 이야기 %s" % [box.active, player.position.round(), int(player.position.distance_to(n.position)), _near.who if _near else "없음", Story.talk(self, n.who)])
	await _wait(1.5)
	var out := ProjectSettings.globalize_path("res://").path_join("../_shots")
	DirAccess.make_dir_recursive_absolute(out)
	var tag: String = ("-" + player.outfit if player.outfit != "" else "") + ("-lineup" if hud.lineup_open() else "-shop" if hud.shop_open() else "-board" if board_open else "-items" if "--items" in OS.get_cmdline_user_args() else "-phone" if hud.phone_open() else "-bag" if hud.bag_open() else ("-map" if hud.big_map_open() else ""))
	await _shot(out, "shot-%s-%s-%s%s" % [area_id, xy[0], xy[1], tag])
	get_tree().quit()


## "-- --demo": 영상으로 찍기 좋게 마을에서 동문을 나가 들판을 걷는다("--write-movie"와 같이 쓴다).
func _run_demo() -> void:
	_test = true
	_info.visible = false
	player.position = Vector2(1700, 524)
	await _wait(1.0)
	Input.action_press("move_right")
	await _wait(6.5)
	Input.action_release("move_right")
	await _wait(1.0)


## "-- --story": 1장을 처음부터 끝까지 혼자 진행한다(몬스터 잡기와 보스는 수를 직접 넣는다).
func _run_story() -> void:
	var out := ProjectSettings.globalize_path("res://").path_join("../_shots")
	DirAccess.make_dir_recursive_absolute(out)
	await _wait(0.5)
	await _shot(out, "s01-사무실")
	var n0 := 0
	while box.active and n0 < 30:
		_press("interact")
		await _wait(0.12)
		_press("interact")
		await _wait(0.5)
		n0 += 1
		if is_instance_valid(_intro) and _intro.mode == "stamp" and not _intro.has_meta("shot0"):
			_intro.set_meta("shot0", true)
			await _wait(0.5)
			await _shot(out, "s01-도장")
			await _wait(0.2)
			await _shot(out, "s01-도장2")
		if is_instance_valid(_intro) and _intro.mode == "stamp_once" and not _intro.has_meta("shot"):
			_intro.set_meta("shot", true)
			await _wait(3.2)
			await _shot(out, "s01-엎드림")
		if is_instance_valid(_intro) and _intro.mode == "doze" and not _intro.has_meta("shot2"):
			_intro.set_meta("shot2", true)
			await _wait(1.2)
			await _shot(out, "s01-막차1")
			await _wait(3.5)
			await _shot(out, "s01-막차2")
	await _skip()
	await _shot(out, "s02-들판")
	print("첫 장면 뒤: 단계 %s, 구역 %s, 목표 [%s]" % [Story.step(self), area_id, Story.objective(self)])
	load_area("town")
	for who: String in ["촌장", "여관 주인", "상인", "촌장", "농부 할머니", "촌장"]:
		await _talk(who)
		print("  %s 뒤: 단계 %s, 목표 [%s]" % [who, Story.step(self), Story.objective(self)])
	load_area("east")
	await _talk("철수")
	await _talk("철수")
	print("철수 의뢰 받음: 단계 %s, 목표 [%s], 동료 %d" % [Story.step(self), Story.objective(self), party.size()])
	await _shot(out, "s03-철수")
	for i in 5:
		_on_monster_defeated("slime")
	print("  슬라임 다섯 뒤 목표 [%s]" % Story.objective(self))
	await _talk("철수")
	print("철수 합류: 단계 %s, 동료 %d, 서 있는 사람 %d, 배운 기술 %s" % [Story.step(self), party.size(), npcs.size(), player.learned])
	await _shot(out, "s03b-철수가-가르침")
	load_area("north")
	await _talk("봉구")
	for i in 8:
		_on_monster_defeated("rat")
	await _talk("봉구")
	print("봉구 합류: 단계 %s, 동료 %d, 목표 [%s], 레벨 %d (경험치 %d/%d)" % [Story.step(self), party.size(), Story.objective(self), player.level, player.exp, player.exp_need()])
	await _shot(out, "s04-둘다-합류")
	# 곁가지 의뢰: 받기 → 물건·잡은 수 채우기 → 끝내기
	load_area("town")
	await _wait(0.3)
	print("마을 사람 머리 위 표시: %s" % ", ".join(npcs.map(func(n: Node2D) -> String: return "%s[%s]" % [n.who, n.mark])))
	await _shot(out, "s04b-느낌표")
	var g0 := gold
	for who: String in ["여관 주인", "상인", "농부 할머니", "꼬마 동동", "촌장"]:
		await _talk(who)
	print("곁가지 받음: " + str(Quests.active_lines(self).map(func(x: Dictionary) -> String: return x["text"])))
	await _shot(out, "s04c-곁가지-목록")
	items["jelly"] = 6
	items["honey"] = 4
	kills["rat"] = int(kills.get("rat", 0)) + 8
	for who: String in ["여관 주인", "상인", "농부 할머니"]:
		await _talk(who)
	await _talk("농부 할머니")          # 당근 의뢰 받기
	items["carrot"] = 6
	await _talk("농부 할머니")          # 당근 끝
	await _talk("농부 할머니")          # 돋보기 받기
	load_area("west")
	await _wait(0.3)
	print("서쪽 들판 주울 것: " + str(pickups.map(func(p: Node2D) -> String: return p.item)))
	for p: Variant in pickups.duplicate():
		player.position = p.position + Vector2(-4, 0)
		await _wait(0.2)
	await _shot(out, "s04d-주움")
	print("주운 뒤: 돋보기 %d, 공 %d" % [int(items.get("glasses", 0)), int(items.get("ball", 0))])
	load_area("town")
	await _talk("농부 할머니")
	await _talk("꼬마 동동")            # 공은 아직 안 주웠으면 기다림 말
	items["ball"] = 1
	await _talk("꼬마 동동")            # 공 끝
	await _talk("꼬마 동동")            # 연 받기
	items["kite"] = 1
	await _talk("꼬마 동동")            # 연 끝
	print("곁가지 끝: 필수 남음 %d, 돈 %d -> %d, 물약 %d, 레벨 %d" % [Quests.required_left(self).size(), g0, gold, int(items.get("pot", 0)), player.level])
	# 게시판
	player.position = _board_at()
	await _wait(0.2)
	_open_board()
	await _wait(0.2)
	await _shot(out, "s04e-게시판")
	var b0: Dictionary = Quests.board(self)[0]
	if b0["kind"] == "kill":
		kills[b0["tgt"]] = int(kills.get(b0["tgt"], 0)) + int(b0["need"])
	else:
		items[b0["tgt"]] = int(items.get(b0["tgt"], 0)) + int(b0["need"])
	_board_pick(0)
	print("게시판 1번 끝: 명성 %d (%s), 새 의뢰 %s" % [int(flags.get("rep", 0)), Quests.rep_name(self), Quests.board_title(Quests.board(self)[0])])
	_close_board()
	for who: String in ["촌장", "뚝딱", "촌장", "뚝딱"]:
		await _talk(who)
		print("  %s 뒤: 단계 %s" % [who, Story.step(self)])
	load_area("north")
	player.position = Vector2(960, 330)
	await _skip()
	print("둥지: 왕슬라임 상태 %s" % boss.state)
	boss.shield = false
	boss.take_hit(9999, player.position, 0.0, "sword")
	await _wait(3.0)
	await _skip()
	for c: Node2D in party:
		print("  %s: 합류 Lv %d, 지금 Lv %d, 둘째 기술 %s, 필살기 %s" % [c.display_name(), c.join_level, c.level, c.knows_skill2(), c.knows_ult()])
	print("왕슬라임 뒤: 단계 %s, 목표 [%s], 레벨 %d, 최대 체력 %d, 철수 레벨 %d 체력 %d" % [Story.step(self), Story.objective(self), player.level, player.max_hp, crew[0].level, crew[0].hp_max])
	await _shot(out, "s05b-레벨")
	load_area("town")
	await _talk("뚝딱")
	await _wait(2.6)
	print("다리: 단계 %s, 구역 %s, 고쳐짐 %s, 자리 %s" % [Story.step(self), area_id, flags.get("bridge", false), player.position.round()])
	await _shot(out, "s05-고친-다리")
	Input.action_press("move_right")
	await _wait(1.6)
	Input.action_release("move_right")
	await _wait(0.4)
	await _shot(out, "s06-배웅")
	await _skip()
	print("배웅 뒤: 단계 %s" % Story.step(self))
	await _wait(1.0)
	await _shot(out, "s07-1장-끝")
	Input.action_press("move_right")
	await _wait(5.0)
	Input.action_release("move_right")
	print("다리를 건넘: 자리 %s (강 건너는 1750쯤부터)" % player.position.round())
	await _shot(out, "s08-강-건너")
	print("이야기 끝")
	get_tree().quit()


## "-- --story3": 3장을 처음부터 끝까지 혼자 진행한다.
func _run_story3() -> void:
	var out := ProjectSettings.globalize_path("res://").path_join("../_shots")
	await _wait(0.6)
	print("시작: 구역 %s, 자리 %s, 걸을 수 있음 %s" % [area_id, player.position.round(), player.can_stand(player.position)])
	Input.action_press("move_right")
	await _wait(1.8)
	Input.action_release("move_right")
	await _wait(0.6)
	print("모렐 동쪽 길: 구역 %s" % area_id)
	await _shot(out, "u01-모래언덕")
	load_area("oasis")
	_test = false
	_arrive_oasis()
	_test = true
	await _skip()
	print("도착 뒤: 단계 %s, 목표 [%s]" % [Story.step(self), Story.objective(self)])
	await _talk("족장 꼬불수염")
	print("3-1 뒤: 단계 %s, 목표 [%s]" % [Story.step(self), Story.objective(self).replace("\n", " / ")])
	await _shot(out, "u02-오아시스")
	await _talk("나나")
	for who: String in ["모래점 할멈", "낙타 터벅이", "천막 여관 주인"]:
		await _talk(who)
	await _talk("족장 꼬불수염")
	print("수사 뒤: 단계 %s" % Story.step(self))
	for k in 8:
		_on_monster_defeated("cactus")
	await _talk("나나")
	await _skip()
	print("나나 합류: %s, 같이 %s, 쉬는 %s, 배운 기술 %s" % [flags.get("nana", false),
		str(party.map(func(c: Node2D) -> String: return c.display_name())), str(_bench()), player.learned])
	await _shot(out, "u03-나나")
	await _talk("모래점 할멈")
	print("유적 이야기: %s, 목표 [%s]" % [flags.get("ruin_told", false), Story.objective(self)])
	# 길 안내: 오아시스에서 유적 쪽 출구까지, 유적 입구에서 냥라오 자리까지 빛나는 점
	load_area("oasis", Vector2(600, 760))
	await _wait(0.6)
	print("길 안내(오아시스): 보임 %s, 점 %d개, 목표 %s" % [_guide.visible, _guide._path.size(), _guide._goal.round()])
	await _shot(out, "u03b-길안내-오아시스")
	load_area("ruin")
	await _wait(0.6)
	print("길 안내(유적): 보임 %s, 점 %d개, 목표 %s" % [_guide.visible, _guide._path.size(), _guide._goal.round()])
	await _shot(out, "u03c-길안내-유적")
	# 따끔선인장: 숨기·찾아내기
	load_area("dunes")
	await _wait(0.3)
	var cac: Node2D = null
	for m: Variant in monsters:
		if is_instance_valid(m) and m.kind == "cactus":
			cac = m
			break
	var hit0: bool = cac.take_hit(30, player.position, 0.0, "sword")
	player.position = cac.global_position + Vector2(-60, 0)
	_on_skill_hit("find", player.global_position, Vector2.ZERO)
	print("선인장: 숨었을 때 칼 %s, 찾아낸 뒤 숨음 %s" % [hit0, cac.buried])
	print("모래언덕 주울 것: %s" % str(pickups.map(func(p: Node2D) -> String: return p.item)))
	# 유적: 냥라오
	load_area("ruin")
	await _wait(0.3)
	player.position = Vector2(1140, 720)
	await _wait(0.3)
	await _skip()
	print("유적: 벽화 그림 %s, 냥라오 상태 %s, 관 %d" % [_areas["ruin"]["bg"], boss.state, boss.coffins.size()])
	await _shot(out, "u04-냥라오")
	boss._hits = 9
	boss._next = 0.0
	await _wait(1.2)
	print("  숨음: %s" % boss.state)
	_on_skill_hit("find", player.global_position, Vector2.ZERO)
	print("  나나 찾아냄 뒤: %s" % boss.state)
	boss.take_hit(9999, player.position, 0.0, "sword")
	await _wait(2.0)
	await _skip()
	print("냥라오 뒤: 단계 %s" % Story.step(self))
	load_area("oasis")
	await _talk("족장 꼬불수염")
	print("거북 의뢰: %s, 목표 [%s]" % [flags.get("turtle_told", false), Story.objective(self)])
	# 둥지: 거북
	load_area("turtlenest")
	await _wait(0.3)
	player.position = Vector2(960, 420)
	await _skip()
	print("둥지: 거북 상태 %s" % boss.state)
	await _shot(out, "u05-거북")
	for k in 3:
		boss.take_hit(20, player.position, 0.0, "smash")
	print("  등딱지 %s" % boss.shield)
	boss.take_hit(9999, player.position, 0.0, "sword")
	await _wait(2.5)
	var n := 0
	while n < 400 and Story.step(self) != "c3_end":
		if box.active:
			_press("interact")
		await _wait(0.08)
		n += 1
		if n == 45:
			await _shot(out, "u06-세-장")
	await _skip()
	print("3-7 뒤: 단계 %s, 모래폭풍 %s" % [Story.step(self), flags.get("sandstorm_gone", false)])
	load_area("oasis")
	await _talk("모래점 할멈")
	await _wait(1.0)
	await _shot(out, "u07-3장-끝")
	print("3장 끝: %s, 레벨 %d, 돈 %d" % [flags.get("c3_done", false), player.level, gold])
	print("이야기3 끝")
	get_tree().quit()


## "-- --story4": 4장을 처음부터 끝까지 혼자 진행한다(몬스터 잡기와 보스는 수를 직접 넣는다).
func _run_story4() -> void:
	var out := ProjectSettings.globalize_path("res://").path_join("../_shots")
	await _wait(0.6)
	print("시작: 구역 %s, 단계 %s, 자리 %s, 걸을 수 있음 %s" % [area_id, Story.step(self), player.position.round(), player.can_stand(player.position)])
	Input.action_press("move_right")
	await _wait(1.6)
	Input.action_release("move_right")
	await _wait(0.6)
	print("오아시스 동쪽: 구역 %s" % area_id)
	await _shot(out, "v01-눈사람벌판")
	load_area("termen")
	_test = false
	_arrive_termen()
	_test = true
	await _skip()
	print("도착 뒤: 단계 %s, 목표 [%s], 손도장 %s" % [Story.step(self), Story.objective(self), flags.get("stamp_termen", false)])
	await _talk("온천 할멈")
	print("4-1 뒤: 단계 %s, 목표 [%s]" % [Story.step(self), Story.objective(self).replace("\n", " / ")])
	await _shot(out, "v02-테르멘")
	await _talk("돌쇠")
	for who: String in ["얼음낚시 아저씨", "꼬마 눈송이", "온천마을 상인"]:
		await _talk(who)
	for k in 8:
		_on_monster_defeated("snow")
	await _talk("돌쇠")
	await _skip()
	print("돌쇠 합류: %s, 같이 %s, 쉬는 %s, 배운 기술 %s" % [flags.get("dolsoe", false),
		str(party.map(func(c: Node2D) -> String: return c.display_name())), str(_bench()), player.learned])
	await _shot(out, "v03-돌쇠")
	await _talk("온천 할멈")
	print("보고 뒤: 단계 %s, 목표 [%s]" % [Story.step(self), Story.objective(self)])
	await _talk("얼음낚시 아저씨")
	_close_shop()
	print("동굴 이야기: %s, 목표 [%s]" % [flags.get("cave_told", false), Story.objective(self)])
	# 설원: 눈덩이를 돌쇠가 막는가, 펭귄이 훔친 금화를 나나가 되훔치는가
	load_area("snowfield")
	await _wait(0.3)
	player.position = Vector2(700, 520)
	for c: Node2D in party:
		c.snap_to_leader()
	var hp0: int = player.hp
	_spawn_ball(player.position + Vector2(220, -60), player.position, 22, 7.0, false, null)
	await _wait(1.2)
	print("눈덩이(막지 않음): 체력 %d -> %d" % [hp0, player.hp])
	var d := _dolsoe()
	if d != null:
		d.guard(4.0, Vector2.RIGHT)
	hp0 = player.hp
	_spawn_ball(player.position + Vector2(220, -60), player.position, 22, 7.0, false, null)
	await _wait(1.2)
	print("눈덩이(돌쇠가 막아섬): 체력 %d -> %d, 돌쇠 %s" % [hp0, player.hp, d != null])
	await _skip()
	var pg: Node2D = spawn_monster("penguin", player.position + Vector2(80, 0))
	var g0 := gold
	pg.stolen = 9
	gold -= 9
	_on_skill_hit("find", player.global_position, Vector2.ZERO)
	await _skip()
	print("펭귄: 훔쳐 간 9골드, 되훔친 뒤 돈 %d -> %d" % [g0, gold])
	# 얼음 동굴: 꽁꽁이 → 4-5
	load_area("icecave")
	await _wait(0.3)
	player.position = Vector2(640, 760)
	await _wait(0.3)
	await _skip()
	print("동굴: 꽁꽁이 상태 %s, 갑옷 %s" % [boss.state if boss else "없음", boss.shield if boss else false])
	await _shot(out, "v04-꽁꽁이")
	for k in 3:
		boss.take_hit(20, player.position, 0.0, "smash")
	print("  서리 갑옷 %s" % boss.shield)
	boss.take_hit(9999, player.position, 0.0, "sword")
	await _wait(2.5)
	var n := 0
	while n < 400 and Story.step(self) != "c4_boss":
		if box.active:
			_press("interact")
		await _wait(0.08)
		n += 1
		if n == 90:
			await _shot(out, "v05-얼음벽화")
	await _skip()
	print("4-5 뒤: 단계 %s, 갑옷 %s, 차림 %s" % [Story.step(self), flags.get("gear", {}), player.outfit])
	await _shot(out, "v06-새벽빛갑옷")
	load_area("termen")
	await _talk("온천 할멈")
	print("설인 의뢰: %s, 목표 [%s]" % [flags.get("yeti_told", false), Story.objective(self)])
	# 설인 둥지
	load_area("yetinest")
	await _wait(0.3)
	player.position = Vector2(800, 700)
	await _wait(0.3)
	await _skip()
	print("둥지: 설인 상태 %s" % (boss.state if boss else "없음"))
	await _shot(out, "v07-설인")
	boss.take_hit(9999, player.position, 0.0, "sword")
	await _wait(2.5)
	n = 0
	while n < 600 and Story.step(self) != "c4_end":
		if box.active:
			_press("interact")
		await _wait(0.08)
		n += 1
		if _papers != null and is_instance_valid(_papers) and _papers.mode == 7 and not flags.has("_shot_papers"):
			flags["_shot_papers"] = true
			await _shot(out, "v08-공문-네-장")
	await _skip()
	print("4-8 뒤: 단계 %s, 온천 %s" % [Story.step(self), flags.get("termen_warm", false)])
	load_area("termen")
	_close_shop()
	for nn: Node2D in npcs:
		if nn.who == "온천 할멈":
			player.position = nn.position + Vector2(-30, 16)
			await _wait(0.2)
			talk_to(nn)
			print("  할멈 말 걸기: 대화 %s, 가판대 %s, 자리 %s, 단계 %s" % [box.active, hud.shop_open(), player.position.round(), Story.step(self)])
	n = 0
	while n < 600 and not flags.get("c4_done", false):
		if box.active:
			_press("interact")
		await _wait(0.08)
		n += 1
		if n == 45:
			print("  140: 대화 %s, 가판대 %s, 끝 %s" % [box.active, hud.shop_open(), flags.get("c4_done", false)])
			await _shot(out, "v09-밤온천")
	await _wait(1.0)
	print("4장 끝: %s, 레벨 %d, 돈 %d, 넥타이 %s" % [flags.get("c4_done", false), player.level, gold, flags.get("tie_loose", false)])
	print("이야기4 끝")
	get_tree().quit()


## "-- --story5": 5장을 처음부터 끝까지 혼자 진행한다(몬스터 잡기와 보스는 수를 직접 넣는다).
func _run_story5() -> void:
	var out := ProjectSettings.globalize_path("res://").path_join("../_shots")
	await _wait(0.6)
	print("시작: 구역 %s, 단계 %s, 자리 %s, 걸을 수 있음 %s" % [area_id, Story.step(self), player.position.round(), player.can_stand(player.position)])
	Input.action_press("move_right")
	await _wait(1.6)
	Input.action_release("move_right")
	await _wait(0.6)
	print("얼음벽의 문: 구역 %s" % area_id)
	await _shot(out, "w01-안개호숫길")
	load_area("nebel")
	_test = false
	_arrive_nebel()
	_test = true
	await _skip()
	print("도착 뒤: 단계 %s, 목표 [%s], 손도장 %s, 안개 %s" % [Story.step(self), Story.objective(self), flags.get("stamp_nebel", false), _fog.visible])
	await _talk("뱃사공 노젓개")
	print("5-1 뒤: 단계 %s, 목표 [%s]" % [Story.step(self), Story.objective(self).replace("\n", " / ")])
	await _shot(out, "w02-나루터")
	for who: String in ["등대지기 할멈", "개구리 우체부", "나루터 여관 주인"]:
		await _talk(who)
		_close_shop()
	for k in 3:
		await _talk("꾸벅")
	await _skip()
	print("꾸벅 합류: %s, 깨운 수 %d, 같이 %s, 쉬는 %s" % [flags.get("kkubeok", false), int(flags.get("kku_wake", 0)),
		str(party.map(func(c: Node2D) -> String: return c.display_name())), str(_bench())])
	await _talk("뱃사공 노젓개")
	print("보고 뒤: 단계 %s, 목표 [%s]" % [Story.step(self), Story.objective(self)])
	await _talk("등대지기 할멈")
	print("신전 이야기: %s, 목표 [%s]" % [flags.get("temple_told", false), Story.objective(self)])
	# 물방울 슬라임: 칼이면 갈라지고, 화염구면 증발
	load_area("fogroad")
	await _wait(0.3)
	var ls: Node2D = spawn_monster("lakeslime", player.position + Vector2(80, 0))
	var n0 := monsters.size()
	ls.take_hit(9999, player.position, 0.0, "sword")
	await _wait(0.2)
	var n1 := monsters.size()
	var ls2: Node2D = spawn_monster("lakeslime", player.position + Vector2(-80, 0))
	ls2.take_hit(9999, player.position, 0.0, "fire")
	await _wait(0.2)
	print("물방울: 칼 -> 몬스터 %d -> %d(갈라짐), 불 -> %d(증발)" % [n0, n1, monsters.size() - 1])
	# 쉬는 동료 부르기
	var b0: Array = _bench()
	var w: Node2D = spawn_monster("wisp", player.position + Vector2(60, -20))
	call_bench(0)
	await _wait(0.3)
	print("쉬는 동료 부르기: %s, 같이 수 %d" % [b0[0] if not b0.is_empty() else "없음", party.size()])
	await _wait(2.0)
	print("  빠진 뒤 같이 수 %d" % party.size())
	await _skip()
	# 가라앉은 신전: 먹물 → 새벽빛 검
	load_area("temple")
	await _wait(0.3)
	player.position = Vector2(667, 800)
	await _wait(0.3)
	await _skip()
	print("신전: 먹물 상태 %s" % (boss.state if boss else "없음"))
	await _shot(out, "w03-먹물")
	boss.take_hit(9999, player.position, 0.0, "sword")
	await _wait(2.5)
	var n := 0
	while n < 400 and Story.step(self) != "c5_boss":
		if box.active:
			_press("interact")
		await _wait(0.08)
		n += 1
		if n == 50:
			await _shot(out, "w04-쪽지")
	await _skip()
	print("5-4 뒤: 단계 %s, 장비 %s, 차림 %s" % [Story.step(self), flags.get("gear", {}), player.outfit])
	load_area("nebel")
	await _talk("뱃사공 노젓개")
	print("뭉게 의뢰: %s, 목표 [%s]" % [flags.get("fog_told", false), Story.objective(self)])
	load_area("fognest")
	await _wait(0.3)
	player.position = Vector2(700, 500)
	await _wait(0.3)
	await _skip()
	print("둥지: 뭉게 상태 %s, 방패 %s" % [boss.state if boss else "없음", boss.shield if boss else false])
	await _shot(out, "w05-뭉게")
	for k in 3:
		boss.take_hit(20, player.position, 0.0, "smash")
	print("  안개 방패 %s" % boss.shield)
	boss.take_hit(9999, player.position, 0.0, "sword")
	await _wait(2.5)
	n = 0
	while n < 800 and Story.step(self) != "c5_end":
		if box.active:
			_press("interact")
		await _wait(0.08)
		n += 1
		if _papers != null and is_instance_valid(_papers) and _papers.count == 5 and not flags.has("_shot5"):
			flags["_shot5"] = true
			await _wait(1.0)
			await _shot(out, "w06-공문-다섯-장")
	await _skip()
	print("5-7 뒤: 단계 %s, 안개 걷힘 %s" % [Story.step(self), flags.get("fog_gone", false)])
	load_area("nebel")
	await _shot(out, "w07-걷힌나루터")
	for nn: Node2D in npcs:
		if nn.who == "뱃사공 노젓개":
			player.position = nn.position + Vector2(-30, 16)
			await _wait(0.2)
			talk_to(nn)
	n = 0
	while n < 800 and not flags.get("c5_done", false):
		if box.active:
			_press("interact")
		await _wait(0.08)
		n += 1
		if flags.get("mungge", false) and not flags.has("_shot8"):
			flags["_shot8"] = true
			await _wait(2.5)
			await _shot(out, "w08-배위")
	await _wait(1.0)
	print("5장 끝: %s, 레벨 %d, 돈 %d, 어깨 뭉게 %s" % [flags.get("c5_done", false), player.level, gold, flags.get("mungge", false)])
	print("이야기5 끝")
	get_tree().quit()


## "-- --story8": 8장을 처음부터 끝까지 혼자 진행한다.
func _run_story8() -> void:
	var out := ProjectSettings.globalize_path("res://").path_join("../_shots")
	await _wait(0.6)
	print("시작: 구역 %s, 단계 %s, 목표 [%s], 같이 %s" % [area_id, Story.step(self), Story.objective(self), str(party.map(func(c: Node2D) -> String: return c.id))])
	_test = false
	_enter_archive()
	_test = true
	await _skip()
	print("8-1 뒤: 걸을 수 있음 %s, 어둠 %s, 좀벌레 %d마리, 목표 [%s]" % [player.can_stand(player.position), _dark != null and _dark.visible,
		monsters.filter(func(m: Variant) -> bool: return is_instance_valid(m) and m.kind == "silver").size(), Story.objective(self)])
	await _shot(out, "z01-문서고")
	# 좀벌레: 쫓지도 때리지도 않는다
	var bug: Node2D = null
	for m: Variant in monsters:
		if is_instance_valid(m) and m.kind == "silver":
			bug = m
			break
	if bug != null:
		var hp0: int = player.hp
		player.position = bug.position + Vector2(-60, 0)
		await _wait(2.5)
		print("좀벌레 곁: 처음 봄 %s, 다침 %d" % [flags.get("c8_bug", false), hp0 - player.hp])
		await _shot(out, "z02-좀벌레")
	# 가운데 서가
	var r: Rect2 = _areas["archive"]["spots"]["shelf_rect"]
	player.position = r.get_center()
	var n := 0
	while n < 900 and Story.step(self) == "c8_archive":
		if box.active:
			_press("interact")
		await _wait(0.08)
		n += 1
		if _form8 != null and is_instance_valid(_form8) and _form8._lines.size() >= 3 and _form8.style == "print" and not flags.has("_z3"):
			flags["_z3"] = true
			await _shot(out, "z03-신청서")
		if _form8 != null and is_instance_valid(_form8) and _form8._lines.size() >= 3 and _form8.style == "note" and not flags.has("_z4"):
			flags["_z4"] = true
			await _shot(out, "z04-뭉게신청서")
	await _skip()
	print("8-2 뒤: 단계 %s, 아무나 %d, 뭉게 신청서 %d, 목표 [%s]" % [Story.step(self), int(items.get("anyone", 0)), int(items.get("mform", 0)), Story.objective(self)])
	# 골짜기 끝 문
	var door: Dictionary = _areas["archive"]["exits"][0]
	print("문: 잠김 %s, 문 앞 설 수 있음 %s" % [not Story.at_least(self, door["need"]), player.can_stand((door["rect"] as Rect2).get_center())])
	load_area("office")
	await _wait(0.3)
	print("국장실: 자리 %s, 걸을 수 있음 %s" % [player.position.round(), player.can_stand(player.position)])
	_office_scene()
	n = 0
	while n < 4000 and not flags.get("c8_done", false):
		player.hp = player.max_hp
		if box.active:
			_press("interact")
		await _wait(0.08)
		n += 1
		if _pic8 != null and is_instance_valid(_pic8) and area_id == "office" and not flags.has("_z5"):
			flags["_z5"] = true
			await _wait(0.5)
			await _shot(out, "z05-국장실")
		if hud.phone_open() and not _chat8.is_empty() and ((_chat8[0] as Dictionary)["lines"] as Array).size() >= 4 and not flags.has("_z6"):
			flags["_z6"] = true
			await _shot(out, "z06-단체방")
		if _chief != null and is_instance_valid(_chief) and not flags.has("_z7"):
			flags["_z7"] = true
			print("  둥근 방: 같이 선 동료 %s" % str(party.map(func(c: Node2D) -> String: return c.id)))
			await _wait(0.4)
			await _shot(out, "z07-반려")
		if _chief != null and is_instance_valid(_chief) and party.filter(func(c: Node2D) -> bool: return not c.visible).size() >= 3 and not flags.has("_z8"):
			flags["_z8"] = true
			await _shot(out, "z08-셋남음")
		if _form8 != null and is_instance_valid(_form8) and _form8.style == "gold" and _form8._lines.size() >= 3 and not flags.has("_z9"):
			flags["_z9"] = true
			await _wait(0.4)
			await _shot(out, "z09-인정서")
		if area_id == "west" and _pic8 != null and is_instance_valid(_pic8) and box.active and not flags.has("_z10"):
			flags["_z10"] = true
			await _wait(0.5)
			await _shot(out, "z10-풀밭")
	await _wait(9.0)
	await _shot(out, "z11-혼자")
	print("8장 끝: %s, 단계 %s, 구역 %s, 같이 %s, 쉬는 사람 %s, 뭉게 %s, 검 없음 %s, 칼 듦 %s, 휴대폰 꺼짐 %s, 흩어진 동료 %s, 짐 %s" % [
		flags.get("c8_done", false), Story.step(self), area_id, str(party.map(func(c: Node2D) -> String: return c.id)), str(_bench()),
		flags.get("mungge", false), flags.get("no_sword", false), player.armed, flags.get("phone_dead", false), str(flags.get("gone8", [])),
		str(["anyone", "mform", "receipt", "files"].map(func(i: String) -> int: return int(items.get(i, 0))))])
	print("이야기8 끝")
	get_tree().quit()


## 말만 걸고 넘기지는 않는다(그림이 깔리는 장면을 찍으려고)
func _talk_open(who: String) -> void:
	for x: Node2D in npcs:
		if x.who == who:
			player.position = x.get_meta("talk_at") if x.has_meta("talk_at") else x.position + Vector2(-30, 16)
			await _wait(0.15)
			talk_to(x)
			return
	print("  !! %s 가 이 구역에 없음" % who)


## "-- --story9": 9장을 처음부터 끝까지 혼자 진행한다(구역은 load_area로 건너뛴다).
func _run_story9() -> void:
	var out := ProjectSettings.globalize_path("res://").path_join("../_shots")
	await _wait(0.6)
	print("시작: 구역 %s, 단계 %s, 같이 %s, 검 없음 %s" % [area_id, Story.step(self), str(party.map(func(c: Node2D) -> String: return c.id)), flags.get("no_sword", false)])
	_start_ch9()
	var n := 0
	while n < 600 and Story.step(self) != "c9_town":
		if box.active:
			_press("interact")
		await _wait(0.08)
		n += 1
		if _pic9 != null and is_instance_valid(_pic9) and not flags.has("_n1"):
			flags["_n1"] = true
			await _wait(0.6)
			await _shot(out, "n01-여관")
		if _pic9 != null and is_instance_valid(_pic9) and box.active and "할머니" in str(box._pages[0]) and not flags.has("_n2"):
			pass
	await _skip()
	print("9-1 뒤: 구역 %s, 자리 %s 설 수 있음 %s, 단계 %s, 갑옷 %s, 목표 [%s]" % [area_id, player.position.round(), player.can_stand(player.position), Story.step(self), Shop.gear(self)["armor"], Story.objective(self)])
	await _shot(out, "n02-혼자")
	for who: String in ["여관 주인", "상인", "뚝딱", "꼬마 동동"]:
		await _talk(who)
	await _skip()
	print("9-2 뒤: 단계 %s, 무기 %s, 칼 없음 %s, 목표 [%s]" % [Story.step(self), Shop.gear(self)["weapon"], flags.get("no_sword", false), Story.objective(self)])
	await _talk_open("촌장")
	n = 0
	while n < 900 and Story.step(self) == "c9_well":
		if box.active:
			_press("interact")
		await _wait(0.08)
		n += 1
		if _pic9 != null and is_instance_valid(_pic9) and not flags.has("_n3"):
			flags["_n3"] = true
			await _wait(0.6)
			await _shot(out, "n03-우물가")
		if _form8 != null and is_instance_valid(_form8) and _form8._lines.size() >= 2 and not flags.has("_n4"):
			flags["_n4"] = true
			await _shot(out, "n04-연명민원서")
	await _skip()
	print("9-3 뒤: 단계 %s, 장부 %d, 목표 [%s]" % [Story.step(self), int(items.get("ledger", 0)), Story.objective(self)])
	load_area("east")
	await _wait(0.4)
	await _talk("철수")
	await _wait(1.0)
	await _skip()
	print("9-4 뒤: 단계 %s, 같이 %s, 민원서 %s, 목표 [%s]" % [Story.step(self), str(party.map(func(c: Node2D) -> String: return c.id)), str(Story9.petition(self)), Story.objective(self).replace("\n", " / ")])
	await _shot(out, "n05-철수")
	for pair: Array in [["north", "봉구"], ["morel", "미나리"], ["oasis", "나나"], ["yetinest", "돌쇠"]]:
		load_area(pair[0])
		await _wait(0.5)
		var who_here: Array = npcs.map(func(x: Node2D) -> String: return x.who)
		print("  %s: 있는 사람 %s" % [pair[0], str(who_here.filter(func(x: String) -> bool: return x in ["봉구", "미나리", "나나", "돌쇠", "버섯 대왕", "모래거북 대왕", "설인 대장"]))])
		for x: Node2D in npcs:
			if x.who == pair[1]:
				print("    %s 자리 %s 설 수 있음 %s" % [pair[1], x.position.round(), player.can_stand(x.position + Vector2(-30, 16))])
		await _wait(1.6)
		await _shot(out, "n06-" + String(pair[0]))
		await _talk(pair[1])
		await _wait(0.3)
		await _skip()
		print("  %s 뒤: 같이 %s, 쉬는 %s" % [pair[1], str(party.map(func(c: Node2D) -> String: return c.id)), str(_bench())])
	load_area("termen")
	await _wait(2.0)
	load_area("nebel")
	await _wait(0.6)
	await _shot(out, "n07-나루터")
	await _talk("꾸벅")
	await _wait(0.3)
	await _skip()
	await _wait(6.0)
	print("9-6 뒤: 단계 %s, 뭉게 %s, 민원서 %s, 같이 %s, 쉬는 %s, 목표 [%s]" % [Story.step(self), flags.get("mungge", false), str(Story9.petition(self)), str(party.map(func(c: Node2D) -> String: return c.id)), str(_bench()), Story.objective(self)])
	load_area("town")
	await _wait(0.4)
	await _talk_open("촌장")
	n = 0
	while n < 2500 and not flags.get("c9_done", false):
		if box.active:
			_press("interact")
		await _wait(0.08)
		n += 1
		if flags.get("c9_guests", false) and not flags.has("_n8"):
			flags["_n8"] = true
			await _wait(0.5)
			await _shot(out, "n08-보스들")
		if _form8 != null and is_instance_valid(_form8) and _form8.style == "print" and _form8._lines.size() >= 4 and not flags.has("_n9"):
			flags["_n9"] = true
			await _shot(out, "n09-사유칸")
		if _pic9 != null and is_instance_valid(_pic9) and Story.step(self) == "c9_end" and not flags.has("_n10"):
			flags["_n10"] = true
			await _wait(0.6)
			await _shot(out, "n10-넥타이")
		if Story.step(self) == "c9_end" and (_pic9 == null or not is_instance_valid(_pic9)) and box.active and not flags.has("_n11"):
			flags["_n11"] = true
			await _wait(0.5)
			await _shot(out, "n11-문밖")
	await _wait(8.0)
	print("9장 끝: %s, 단계 %s, 구역 %s, 같이 %s, 쉬는 %s, 뭉게 %s, 무기 %s, 갑옷 %s, 밤 %s" % [flags.get("c9_done", false), Story.step(self), area_id,
		str(party.map(func(c: Node2D) -> String: return c.id)), str(_bench()), flags.get("mungge", false), Shop.gear(self)["weapon"], Shop.gear(self)["armor"], _night != null and _night.visible])
	print("이야기9 끝")
	get_tree().quit()


## "-- --story7": 7장을 처음부터 끝까지 혼자 진행한다(몬스터와 보스는 수를 직접 넣는다).
func _run_story7() -> void:
	var out := ProjectSettings.globalize_path("res://").path_join("../_shots")
	await _wait(0.6)
	print("시작: 구역 %s, 단계 %s, 목표 [%s]" % [area_id, Story.step(self), Story.objective(self)])
	var gate: Dictionary = {}
	for e: Dictionary in _areas["checkpoint"]["exits"]:
		if e.get("flag", "") == "c7_gate":
			gate = e
	print("검문소 문: 갈 곳 %s, 열림 %s" % [gate.get("to", "없음"), flags.get("c7_gate", false)])
	load_area("capital")
	await _wait(0.3)
	print("왕도: 자리 %s, 걸을 수 있음 %s" % [player.position.round(), player.can_stand(player.position)])
	_arrive_capital()
	var n := 0
	while n < 600 and Story.step(self) == "c7_road":
		if box.active:
			_press("interact")
		await _wait(0.08)
		n += 1
		if _board7 != null and is_instance_valid(_board7) and not flags.has("_shot1"):
			flags["_shot1"] = true
			await _wait(0.6)
			await _shot(out, "y01-호명판")
	await _skip()
	print("7-1 뒤: 단계 %s, 목표 [%s]" % [Story.step(self), Story.objective(self)])
	await _shot(out, "y02-왕도")
	for who: String in ["빵집 주인", "번호표 할아버지", "공원 아가씨", "왕도 여관 주인", "왕도 상인"]:
		await _talk(who)
		_close_shop()
	print("의뢰 받음: %s" % str(flags.get("q", {}).keys().filter(func(k: String) -> bool: return k.begins_with("z6_"))))
	# 민원동
	load_area("hall")
	_test = false
	_enter_hall()
	_test = true
	await _skip()
	await _shot(out, "y03-민원동")
	await _talk("1번 창구")
	await _talk("3번 창구")
	await _talk("2번 창구")
	print("고리: 1 %s, 3 %s, 2 %s, 목표 [%s]" % [flags.get("c7_seen1", false), flags.get("c7_seen3", false), flags.get("c7_loop", false), Story.objective(self)])
	await _talk("8번 창구")
	await _skip()
	var c1: Vector2 = _areas["hall"]["spots"]["c1"]
	print("8번(폐쇄): 1번 앞으로 %s(%s), 순서 틀림 봄 %s" % [player.position.distance_to(c1) < 4.0, player.position.round(), flags.get("c7_slid", false)])
	var rr: Rect2 = _areas["hall"]["spots"]["rules_rect"]
	player.position = rr.get_center()
	await _wait(0.4)
	await _skip()
	print("규정집: 사유서 %s, 가방 %d, 목표 [%s]" % [flags.get("c7_reason", false), int(items.get("reason", 0)), Story.objective(self)])
	await _talk("4번 창구")
	await _skip()
	await _wait(1.0)
	print("사유서 뒤 4번 먼저: 진행 %d, 1번 앞 %s" % [Story7.q(self), player.position.distance_to(c1) < 4.0])
	var g0 := gold
	for c: String in Story7.ORDER:
		await _talk(c + "번 창구")
		await _wait(0.3)
		if c == "18":
			await _shot(out, "y04-창구")
	print("창구 끝: 단계 %s, 진행 %d, 접수증 %d, 수입 인지 냄 %s, 돈 %d -> %d, 18번 팻말 %s" % [Story.step(self), Story7.q(self),
		int(items.get("receipt", 0)), not items.has("rstamp"), g0, gold, flags.get("c7_sign18", false)])
	# 심사과
	var er: Rect2 = _areas["hall"]["spots"]["exam_rect"]
	player.position = er.get_center()
	n = 0
	while n < 900 and Story.step(self) == "c7_exam":
		if box.active:
			_press("interact")
		await _wait(0.08)
		n += 1
		if _pic7 != null and is_instance_valid(_pic7) and not flags.has("_shot5"):
			flags["_shot5"] = true
			await _wait(0.8)
			await _shot(out, "y05-심사과")
	await _skip()
	print("심사과 뒤: 단계 %s, 서류철 %d, 목표 [%s]" % [Story.step(self), int(items.get("files", 0)), Story.objective(self)])
	# 몬스터: 번호표 나비, 서류함 미믹, 추가 서류
	for m: Variant in monsters.duplicate():
		if is_instance_valid(m) and m != boss:
			m.queue_free()
	monsters = [boss] if boss != null else []
	await _wait(0.1)
	var mi: Node2D = spawn_monster("mimic", player.position + Vector2(200, 0))
	var tk: Node2D = spawn_monster("ticket", player.position + Vector2(-160, 0))
	await _wait(0.3)
	var hit_hidden: bool = mi.take_hit(50, player.position, 0.0, "sword")
	mi.pop_out(false)
	await _wait(0.1)
	var k0 := int(kills.get("mimic", 0))
	mi.take_hit(9999, player.position, 0.0, "sword")
	tk.take_hit(9999, player.position, 0.0, "arrow")
	await _wait(0.6)
	await _shot(out, "y06-몬스터")
	var st: Node2D = spawn_monster("stack", player.position + Vector2(100, 60))
	await _wait(0.3)
	var still: Vector2 = st.position
	await _wait(0.6)
	var burnt: bool = st.take_hit(1, player.position, 0.0, "fire")
	await _wait(0.6)
	print("미믹: 숨었을 때 맞음 %s, 잡은 수 +%d / 추가 서류: 안 움직임 %s, 불에 탐 %s(남음 %s)" % [hit_hidden, int(kills.get("mimic", 0)) - k0,
		still == st.position if is_instance_valid(st) else true, burnt, is_instance_valid(st)])
	# 스테이플
	player.position = (_boss_info["trigger"] as Rect2).get_center() + Vector2(0, 80)
	await _wait(0.3)
	await _skip()
	print("승강기 앞: 스테이플 상태 %s, 같이 싸움 %s" % [boss.state if boss else "없음", str(party.map(func(c: Node2D) -> String: return c.id))])
	var saw_stack := 0
	var saw_bind := false
	n = 0
	while n < 300 and (saw_stack == 0 or not saw_bind):
		player.hp = player.max_hp
		saw_stack = max(saw_stack, boss.live_stacks())
		saw_bind = saw_bind or not _bound.is_empty()
		await _wait(0.05)
		n += 1
	print("  추가 서류 %d묶음, 묶음 처리 %s(%s)" % [saw_stack, saw_bind, str(_bound.keys())])
	await _shot(out, "y07-스테이플")
	n = 0
	while n < 100 and not _bound.is_empty():
		await _wait(0.05)
		n += 1
	print("  나나가 풂: 남은 묶임 %d, %.1f초" % [_bound.size(), n * 0.05])
	boss.take_hit(int(boss.hp - boss.MAX_HP * 0.69), player.position, 0.0, "sword")
	await _wait(0.4)
	var h1: int = boss.hp
	boss.take_hit(300, player.position, 0.0, "sword")
	print("  팻말: 섬 %s, 체력 %d -> %d(그대로)" % [boss.sign_up, h1, boss.hp])
	await _shot(out, "y08-점심시간")
	n = 0
	while n < 120 and boss.sign_up:
		player.hp = player.max_hp
		await _wait(0.05)
		n += 1
	print("  돌쇠가 넘김: 팻말 %s, %.1f초" % [boss.sign_up, n * 0.05])
	await _wait(1.2)
	h1 = boss.hp
	boss.take_hit(300, player.position, 0.0, "sword")
	print("  팻말 뒤: 체력 %d -> %d" % [h1, boss.hp])
	boss.take_hit(99999, player.position, 0.0, "sword")
	await _wait(2.5)
	n = 0
	while n < 2000 and not flags.get("c7_done", false):
		player.hp = player.max_hp
		if box.active:
			_press("interact")
		await _wait(0.08)
		n += 1
		if _pic7 != null and is_instance_valid(_pic7) and flags.get("c7_guards", false) and not flags.has("_shot9"):
			flags["_shot9"] = true
			await _shot(out, "y09-근위대")
		if _scroll7 != null and is_instance_valid(_scroll7) and _scroll7._lines.size() >= 4 and not flags.has("_shot10"):
			flags["_shot10"] = true
			await _wait(0.6)
			await _shot(out, "y10-계약서")
		if not flags.get("lulu", true) and flags.get("c7_guards", false) == false and box.active and not flags.has("_shot11"):
			flags["_shot11"] = true
			await _shot(out, "y11-루루떠남")
		if _pic7 != null and is_instance_valid(_pic7) and not flags.get("c7_guards", false) and not flags.has("_shot12"):
			flags["_shot12"] = true
			await _wait(0.6)
			await _shot(out, "y12-승강기")
	await _wait(1.0)
	print("7장 끝: %s, 단계 %s, 레벨 %d, 돈 %d, 루루 %s, 쉬는 사람 %s, 같이 %s, 짐 %s" % [flags.get("c7_done", false), Story.step(self), player.level, gold,
		flags.get("lulu", false), str(_bench()), str(party.map(func(c: Node2D) -> String: return c.id)),
		str(["receipt", "files", "flag", "liftkey"].map(func(i: String) -> int: return int(items.get(i, 0))))])
	print("이야기7 끝")
	get_tree().quit()


## "-- --story6": 6장을 처음부터 끝까지 혼자 진행한다(몬스터 잡기와 보스는 수를 직접 넣는다).
func _run_story6() -> void:
	var out := ProjectSettings.globalize_path("res://").path_join("../_shots")
	await _wait(0.6)
	print("시작: 구역 %s, 단계 %s, 목표 [%s]" % [area_id, Story.step(self), Story.objective(self)])
	await _talk("뱃사공 노젓개")
	await _wait(2.0)
	print("배: 구역 %s, 자리 %s, 걸을 수 있음 %s" % [area_id, player.position.round(), player.can_stand(player.position)])
	_arrive_waitshore()
	var n := 0
	while n < 600 and Story.step(self) == "c6_road":
		if box.active:
			_press("interact")
		await _wait(0.08)
		n += 1
		if _sign != null and is_instance_valid(_sign) and not flags.has("_shot1"):
			flags["_shot1"] = true
			await _wait(0.8)
			await _shot(out, "x01-대기소표지판")
	await _skip()
	print("6-1 뒤: 단계 %s, 번호표 %d, 목표 [%s]" % [Story.step(self), int(items.get("ticket", 0)), Story.objective(self).replace("\n", " / ")])
	await _shot(out, "x02-대기소기슭")
	load_area("waitvil")
	_test = false
	_enter_waitvil()
	_test = true
	await _skip()
	await _shot(out, "x03-기다림마을")
	await _talk("구 반장")
	await _talk("황 사장")
	await _talk("한결")
	print("마을 일 받음: 반장 %s, 황 사장 의뢰 %s, 한결 %s, 목표 [%s]" % [flags.get("gu_met", false), flags.get("hwang_quest", false),
		flags.get("hg_quest", false), Story.objective(self).replace("\n", " / ")])
	for who: String in ["넥타이 맨 남자", "작업복 입은 여자", "앞치마 두른 노인", "택배 기사"]:
		await _talk(who)
		_close_shop()
	# 알싸한 풀밭: 멧돼지를 잡아 마늘
	load_area("garlic")
	await _wait(0.3)
	var g0 := int(items.get("garlic", 0))
	var k0 := int(kills.get("boar", 0))
	for i in 6:
		var b: Node2D = spawn_monster("boar", player.position + Vector2(90, 40 * i - 100))
		b.take_hit(9999, player.position, 0.0, "sword")
	await _wait(0.4)
	await _shot(out, "x04-알싸풀밭")
	print("멧돼지: 잡은 수 %d, 마늘 %d -> %d" % [int(kills.get("boar", 0)) - k0, g0, int(items.get("garlic", 0))])
	items["garlic"] = max(int(items.get("garlic", 0)), Story6.GARLIC)
	load_area("waitvil")
	await _wait(0.3)
	await _talk("황 사장")
	await _talk("한결")
	print("마을 끝: 단계 %s, 마늘 남은 %d, 목표 [%s]" % [Story.step(self), int(items.get("garlic", 0)), Story.objective(self)])
	# 모닥불 밤
	var r: Rect2 = _areas["waitvil"]["spots"]["bonfire_rect"]
	player.position = r.get_center()
	await _wait(1.2)
	await _shot(out, "x05-모닥불밤")
	n = 0
	while n < 900 and Story.step(self) == "c6_night":
		if box.active:
			_press("interact")
		await _wait(0.08)
		n += 1
	await _skip()
	print("6-5 뒤: 단계 %s, 밤 %s, 목표 [%s]" % [Story.step(self), _night.visible if _night else false, Story.objective(self)])
	# 동쪽 가도: 서류 골렘과 볼펜
	load_area("highway")
	await _wait(0.3)
	for m: Variant in monsters.duplicate():
		if is_instance_valid(m):
			m.queue_free()
	monsters.clear()
	await _wait(0.1)
	var gm: Node2D = spawn_monster("paper", player.position + Vector2(120, 0))
	await _wait(0.6)
	print("첫 골렘: 대화 %s" % box.active)
	await _skip()
	print("  볼펜 %s, 가방 볼펜 %d" % [flags.get("pen", false), int(items.get("pen", 0))])
	gm.take_hit(9999, player.position, 0.0, "sword")
	await _wait(0.6)
	print("골렘 쓰러짐: 상태 %s, 싸움 대상에 있음 %s, 더미 %d, 다시 맞음 %s" % [gm.state, gm in monsters, _piles.size(), gm.take_hit(10, player.position, 0.0)])
	player.position = gm.position + Vector2(-30, 0)
	await _wait(0.2)
	var pk := int(kills.get("paper", 0))
	_test_write = true
	await _wait(0.5)
	await _shot(out, "x06-볼펜쓰기")
	player.hurt(1, player.position + Vector2(20, 0))
	await _wait(0.05)
	var w1: float = gm.write_t
	var wr: bool = player.writing
	await _wait(0.15)
	print("쓰다 맞음: 맞은 순간 쓰기 모습 %s, 쓴 정도 %.2f -> 0.15초 뒤 %.2f(그대로 남음)" % [wr, w1, gm.write_t])
	n = 0
	while n < 80 and is_instance_valid(gm) and gm.state == "pile":
		await _wait(0.05)
		n += 1
	print("고쳐 씀: 상태 %s, 잡은 수 +%d" % [gm.state if is_instance_valid(gm) else "사라짐", int(kills.get("paper", 0)) - pk])
	_test_write = false
	# 고쳐 쓰지 않은 더미는 다시 뭉친다
	var gm2: Node2D = spawn_monster("paper", player.position + Vector2(200, 60))
	gm2.take_hit(9999, player.position, 0.0, "sword")
	player.position += Vector2(-200, 0)
	await _wait(9.6)
	print("다시 뭉침: 상태 %s, 체력 %d, 싸움 대상에 있음 %s" % [gm2.state, gm2.hp, gm2 in monsters])
	# 언덕에서 왕도
	var hill: Rect2 = _areas["highway"]["spots"]["hill"]
	player.position = hill.get_center()
	await _wait(1.2)
	await _shot(out, "x07-왕도")
	await _skip()
	print("언덕: 왕도 봄 %s" % flags.get("capital_seen", false))
	# 검문소장 인주
	load_area("checkpoint")
	await _wait(0.3)
	player.position = (_boss_info["trigger"] as Rect2).position + Vector2(60, 300)
	await _wait(0.3)
	await _skip()
	print("검문소: 인주 상태 %s, 방패 %d겹" % [boss.state if boss else "없음", boss.layers if boss else -1])
	player.position = boss.position + Vector2(-170, 40)
	await _wait(0.6)
	await _shot(out, "x08-인주")
	var h0: int = boss.hp
	for i in 3:
		boss.take_hit(200, player.position, 0.0, "sword")
		await _wait(0.1)
	print("  방패에 셋 침: 체력 %d -> %d(그대로), 막힘 %d번" % [h0, boss.hp, _shield_hits])
	n = 0
	while n < 400 and int(flags.get("forms", 0)) == 0:
		player.hp = player.max_hp
		await _wait(0.08)
		n += 1
	print("  양식 받음: %d장" % int(flags.get("forms", 0)))
	_test_write = true
	n = 0
	var cut := 0
	while n < 900 and boss.layers > 0:
		player.hp = player.max_hp
		if player.state == "hurt":
			cut += 1
		await _wait(0.05)
		n += 1
		if boss.layers == 2 and not flags.has("_shot9"):
			flags["_shot9"] = true
			await _shot(out, "x09-양식냄")
	_test_write = false
	print("  양식 다 냄: 방패 %d겹, 방패 %s, 쓰다 맞은 틈 %d" % [boss.layers, boss.shield, cut])
	h0 = boss.hp
	boss.take_hit(300, player.position, 0.0, "sword")
	print("  방패 풀린 뒤: 체력 %d -> %d" % [h0, boss.hp])
	boss.take_hit(99999, player.position, 0.0, "sword")
	await _wait(2.5)
	n = 0
	while n < 1500 and not flags.get("c6_done", false):
		player.hp = player.max_hp
		if box.active:
			_press("interact")
		await _wait(0.08)
		n += 1
		if _pic6 != null and is_instance_valid(_pic6) and Story.step(self) == "c6_end" and not flags.has("_shot10"):
			flags["_shot10"] = true
			await _shot(out, "x10-명부")
		if area_id == "waitvil" and Story.step(self) == "c6_end" and box.active and not flags.has("_shot11"):
			flags["_shot11"] = true
			await _shot(out, "x11-떠나는아침")
	await _wait(1.0)
	print("6장 끝: %s, 단계 %s, 레벨 %d, 돈 %d, 짐 %s" % [flags.get("c6_done", false), Story.step(self), player.level, gold,
		str(["lunch", "lid", "parcel", "ticket", "pen"].map(func(i: String) -> int: return int(items.get(i, 0))))])
	print("이야기6 끝")
	get_tree().quit()


## "-- --story2": 2장을 처음부터 끝까지 혼자 진행한다(몬스터 잡기와 보스는 수를 직접 넣는다).
func _run_story2() -> void:
	var out := ProjectSettings.globalize_path("res://").path_join("../_shots")
	await _wait(0.6)
	# 다리 끝으로 걸어가 모렐 마을로
	Input.action_press("move_right")
	await _wait(1.2)
	Input.action_release("move_right")
	await _wait(0.6)
	print("2장 도착: 구역 %s, 대화 %s" % [area_id, box.active])
	await _shot(out, "t01-모렐-도착")
	_test = false                     # 도착 장면은 시험에서도 튼다
	_arrive_morel()
	_test = true
	await _skip()
	print("2-1 뒤: 단계 %s, 손도장 %s, 목표 [%s]" % [Story.step(self), flags.get("stamp_morel", false), Story.objective(self)])
	await _shot(out, "t02-이동석")
	# 미나리: 만나고, 약초 다섯
	await _talk("미나리")
	print("미나리 만남: 의뢰 %s, 목표 [%s]" % [flags.get("minari_q", false), Story.objective(self)])
	# 수사 셋
	for who: String in ["요리사 국자", "멍멍 할아버지", "여관 주인 언니"]:
		await _talk(who)
	print("수사 뒤: 단서 %d, 목표 [%s]" % [Story2.clues(self), Story.objective(self)])
	await _talk("이장 버섯수염")
	print("이장 보고 뒤: 단계 %s" % Story.step(self))
	# 루루: 만나고, 버럭버섯 다섯
	await _talk("루루")
	for k in 5:
		_on_monster_defeated("roar")
	items["herb"] = int(items.get("herb", 0)) + 5
	await _talk("미나리")
	await _talk("루루")
	print("합류: 미나리 %s, 루루 %s, 같이 싸움 %s, 쉬는 사람 %s" % [flags.get("minari", false), flags.get("lulu", false),
		str(party.map(func(c: Node2D) -> String: return c.display_name())), flags.get("bench", "")])
	await _shot(out, "t03-동료-넷")
	cycle_bench()
	print("V 한 번: 같이 싸움 %s" % str(party.map(func(c: Node2D) -> String: return c.display_name())))
	# 마을 의뢰 받기
	var g0 := gold
	for who: String in ["요리사 국자", "여관 주인 언니", "멍멍 할아버지"]:
		await _talk(who)
	print("마을 의뢰: %s" % str(Quests.active_lines(self).map(func(x: Dictionary) -> String: return x["text"])))
	await _talk("이장 버섯수염")       # 그루터기 의뢰가 먼저 나올 수 있다
	await _talk("이장 버섯수염")
	print("이장 둥지 이야기 뒤: 단계 %s, 목표 [%s]" % [Story.step(self), Story.objective(self)])
	# 숲: 그루터기 껍질
	load_area("forest")
	await _wait(0.4)
	var t: Node2D = null
	for m: Variant in monsters:
		if is_instance_valid(m) and m.kind == "treant":
			t = m
			break
	var hp0: int = t.hp
	t.take_hit(20, player.position, 0.0, "sword")
	var hp1: int = t.hp
	t.take_hit(24, player.position, 0.0, "smash")
	print("그루터기: 칼 %d -> %d (껍질), 내리치기 뒤 껍질 %s, 체력 %d" % [hp0, hp1, t.shelled, t.hp])
	print("숲 주울 것: %s" % str(pickups.map(func(p: Node2D) -> String: return p.item)))
	# 골짜기: 독과 움찔
	load_area("valley")
	await _wait(0.4)
	player.add_poison(5.0)
	await _skip()
	print("독: 남은 %.1f (처음이면 미나리가 해독해 줌)" % player.poison)
	player.add_poison(5.0)
	give_order(party.find(crew[2]))
	await _wait(1.5)
	print("해독약 지시 뒤 독 %.1f" % player.poison)
	var feared: bool = player.add_fear(2.0)
	var lu: int = -1
	for k in party.size():
		if party[k].id == "lulu":
			lu = k
	if lu >= 0:
		give_order(lu)
		await _wait(1.2)
	print("고함: 걸림 %s, 응원 뒤 움찔 %.1f, 응원 %.1f" % [feared, player.fear, player.cheer])
	await _shot(out, "t04-골짜기")
	# 둥지
	load_area("shroomnest")
	await _wait(0.3)
	player.position = Vector2(960, 330)
	await _skip()
	print("둥지: 버섯 대왕 상태 %s, 체력 %d" % [boss.state, boss.hp])
	await _wait(3.5)
	print("  싸움 중 상태 %s, 독 구름 %d" % [boss.state, boss.clouds.size()])
	await _shot(out, "t05-버섯대왕")
	boss.take_hit(9999, player.position, 0.0, "sword")
	await _wait(2.0)
	var n := 0
	while n < 400 and Story.step(self) != "c2_end":
		if box.active:
			_press("interact")
			if n % 40 == 0 and box.active:
				pass
		await _wait(0.08)
		n += 1
		if n == 60:
			await _shot(out, "t06-문양-또는-축제")
	await _wait(1.0)
	await _shot(out, "t07-2장-끝")
	print("2장 끝: 단계 %s, 레벨 %d, 돈 %d -> %d, 버섯 치움 %s" % [Story.step(self), player.level, g0, gold, flags.get("mushroom_gone", false)])
	print("이야기2 끝")
	get_tree().quit()


## 그 이름의 사람 앞으로 가서 말을 걸고 끝까지 넘긴다.
func _talk(who: String) -> void:
	for n: Node2D in npcs:
		if n.who == who:
			player.position = n.get_meta("talk_at") if n.has_meta("talk_at") else n.position + Vector2(-30, 16)
			await _wait(0.15)
			talk_to(n)
			await _skip()
			return
	print("  !! %s 가 이 구역에 없음" % who)


## 떠 있는 대화를 끝까지 넘긴다(이어지는 대화까지).
func _skip() -> void:
	await _wait(0.3)
	var idle := 0
	while idle < 14:
		if box.active:
			_press("interact")
			idle = 0
		elif _fade.color.a > 0.01 or _moving_area or _cover.visible:
			idle = 0                 # 화면이 넘어가는 중이면 더 기다린다
		else:
			idle += 1
		await _wait(0.08)


## "-- --test": 혼자 걸어 보고, 말을 걸고, 구역을 넘나들고, 화면을 찍고 끝낸다.
func _run_test() -> void:
	var out := ProjectSettings.globalize_path("res://").path_join("../_shots")
	DirAccess.make_dir_recursive_absolute(out)
	await _wait(0.4)
	await _shot(out, "01-시작")

	# 막힘: 막힌 쪽으로 2초 걸어가 본다
	for t: Array in [["우물(막힘)", Vector2(880, 640), "move_up"], ["여관 벽(막힘)", Vector2(620, 500), "move_up"]]:
		player.position = t[1]
		Input.action_press(t[2])
		await _wait(2.0)
		Input.action_release(t[2])
		print("막힘 시험 %s: 움직인 거리 %d" % [t[0], int(player.position.distance_to(t[1]))])

	# 촌장에게 말을 건다
	var chief: Node2D = npcs[0]
	player.position = chief.position + Vector2(-34, 22)
	player.facing = 7
	await _wait(0.5)
	_press("interact")
	await _wait(1.0)
	await _shot(out, "02-대화")
	var n := 0
	while box.active and n < 200:
		_press("interact")
		await _wait(0.1)
		n += 1
	print("대화 끝남 ", not box.active, " / 움직일 수 있음 ", not player.frozen)

	# 문 세 곳: 문 앞에서 바깥쪽으로 걸어 나갔다가, 들판에서 돌아서 다시 들어온다
	var k := 3
	for t: Array in [["서문", Vector2(120, 524), "move_left", "move_right", "west"],
			["북문", Vector2(958, 130), "move_up", "move_down", "north"],
			["동문", Vector2(1800, 524), "move_right", "move_left", "east"]]:
		player.position = t[1]
		Input.action_press(t[2])
		await _wait(2.6)
		print("%s 나감 -> 구역 %s (바라던 곳 %s), 자리 %s, 검 듦 %s" % [t[0], area_id, t[4], player.position.round(), player.armed])
		await _wait(1.2)
		Input.action_release(t[2])
		print("  들판에서 더 걸은 뒤 자리 %s" % player.position.round())
		await _shot(out, "%02d-%s-들판" % [k, t[0]])
		k += 1
		Input.action_press(t[3])
		await _wait(4.5)
		Input.action_release(t[3])
		print("  돌아옴 -> 구역 %s, 자리 %s, 검 듦 %s" % [area_id, player.position.round(), player.armed])
		if area_id != "town":
			load_area("town")
	await _wait(0.6)
	await _shot(out, "%02d-돌아온-마을" % k)

	# 싸움: 동쪽 들판에서 슬라임 하나를 벤다
	player.use_mouse = false
	load_area("east")
	for c: Node2D in party:
		c.set_process(false)             # 혼자 싸우는 시험 동안 동료는 세워 둔다
	await _wait(0.3)
	var s: Node2D = monsters[0]
	for m: Node2D in monsters:
		m.set_process(false)             # 한 마리씩 보려고 나머지는 세워 둔다
	print("동쪽 들판 몬스터 %d마리" % monsters.size())
	player.position = s.position + Vector2(-34, 0)
	player.facing = 0
	var hp0: int = s.hp
	for i in 3:
		await _tap("attack")
		await _wait(0.12)
		if i == 2:
			await _shot(out, "20-베기")
		await _wait(0.26)
		print("  베기 %d타 뒤 슬라임 체력 %s" % [i + 1, str(s.hp) if is_instance_valid(s) else "쓰러짐"])
	for m: Variant in monsters:
		if is_instance_valid(m):
			m.set_process(m.state == "dying")   # 쓰러지는 것만 마저 움직이게
	await _wait(0.8)
	print("슬라임 체력 %d에서 시작, 쓰러졌나 %s, 잡은 수 %s" % [hp0, not is_instance_valid(s), kills])

	# 맞기: 가만히 서서 슬라임의 예고와 덮치기를 받는다
	monsters = monsters.filter(func(m: Variant) -> bool: return is_instance_valid(m))
	var s2: Node2D = spawn_monster("slime", Vector2(420, 543))   # 탁 트인 길 위
	player.position = s2.position + Vector2(-50, 0)
	var seen := {}
	for i in 60:
		await _wait(0.05)
		if not seen.has(s2.state):
			seen[s2.state] = true
			if s2.state == "warn":
				await _shot(out, "21-예고")
		if player.hp < player.max_hp:
			break
	await _shot(out, "22-맞음")
	print("가만히 서 있으면: 슬라임이 거친 상태 %s, 주인공 체력 %d" % [seen.keys(), player.hp])

	# 피하기: 예고가 보이면 옆으로 구른다
	await _wait(1.2)
	var hp1: int = player.hp
	player.position = s2.position + Vector2(-50, 0)
	var rolled := false
	for i in 80:
		await _wait(0.05)
		if s2.state == "warn" and not rolled:
			await _wait(0.3)
			Input.action_press("move_up")
			await _tap("roll")
			await _wait(0.1)
			Input.action_release("move_up")
			await _shot(out, "23-구르기")
			rolled = true
		if rolled and s2.state == "rest":
			break
	print("예고를 보고 굴렀을 때: 굴렀나 %s, 체력 %d -> %d" % [rolled, hp1, player.hp])

	# 동료: 꿀벌은 칼이 절반쯤 빗나가고, 봉구에게 지시하면 떨어진다
	s2.queue_free()
	await _wait(0.2)
	player.revive()
	player.position = Vector2(300, 543)
	for c: Node2D in party:
		c.set_process(true)
		c.snap_to_leader()
	var bee: Node2D = spawn_monster("bee", Vector2(380, 543))
	bee.set_process(false)
	bee.hp = 999
	var miss := 0
	for i in 40:
		if not bee.take_hit(1, player.position, 0.0, "sword"):
			miss += 1
	print("날고 있는 꿀벌에게 칼 40번: 빗나감 %d번" % miss)
	bee.set_process(true)
	give_order(1)
	await _wait(0.5)
	await _shot(out, "24-봉구-겨눠쏘기")
	await _wait(0.9)
	print("봉구에게 지시한 뒤: 꿀벌 상태 %s, 날고 있나 %s, 체력 %d" % [bee.state, bee.airborne(), bee.hp])
	await _shot(out, "25-떨어진-꿀벌")
	var miss2 := 0
	for i in 40:
		if not bee.take_hit(1, player.position, 0.0, "sword"):
			miss2 += 1
	print("떨어진 꿀벌에게 칼 40번: 빗나감 %d번" % miss2)
	bee.queue_free()
	await _wait(0.2)

	# 철수에게 지시: 슬라임에게 달려가 내리친다
	var s3: Node2D = spawn_monster("slime", Vector2(400, 543))
	s3.hp = 200
	s3.set_process(false)
	give_order(0)
	await _wait(0.45)
	await _shot(out, "26-철수-내리치기")
	await _wait(1.0)
	print("철수에게 지시한 뒤: 슬라임 체력 200 -> %d, 철수 다시 지시까지 %.1f초" % [s3.hp, party[0].duty_left])

	# 알아서 싸우기: 6초 동안 둘이 얼마나 깎는지, 봉구가 몇 번 빗나가는지
	var before: int = s3.hp
	var shots := [0, 0]
	var count := func(who: String, what: String) -> void:
		if who == "bonggu" and what == "맞음": shots[0] += 1
		if who == "bonggu" and what == "빗나감": shots[1] += 1
	party[1].event.connect(count)
	await _wait(6.0)
	print("6초 동안 동료 둘이 깎은 체력 %d, 말풍선으로 나간 대사 %s" % [before - s3.hp, _said.keys()])
	await _shot(out, "27-같이-싸움")
	s3.queue_free()
	s2 = spawn_monster("slime", Vector2(420, 543))

	# 왕슬라임: 둥지에 들어서면 대화가 나오고 싸움이 시작된다
	s2.queue_free()
	flags.erase("boss_kingslime")
	load_area("north")
	await _wait(0.3)
	for m: Variant in monsters:
		if m != boss:
			m.queue_free()
	player.position = Vector2(960, 330)
	for c: Node2D in party:
		c.set_process(true)
		c.snap_to_leader()
	await _wait(0.6)
	print("둥지에 들어섬: 대화 뜸 %s, 왕슬라임 상태 %s" % [box.active, boss.state])
	await _shot(out, "30-둥지앞-대화")
	var n2 := 0
	while box.active and n2 < 60:
		_press("interact")
		await _wait(0.1)
		n2 += 1
	await _wait(0.3)
	print("대화 뒤: 왕슬라임 상태 %s, 방패 %s, 체력 %d" % [boss.state, boss.shield, boss.hp])
	# 방패가 있을 때 칼로 치면 튕긴다
	var hp_b: int = boss.hp
	boss.take_hit(10, player.position, 0.0, "sword")
	print("방패에 칼: 체력 %d -> %d" % [hp_b, boss.hp])
	await _shot(out, "31-방패")
	# 철수에게 세 번 지시
	for i in 3:
		while party[0].duty_left > 0.0 or party[0].state == "duty":
			await _wait(0.1)
		give_order(0)
		await _wait(1.3)
		print("  철수 지시 %d번째 뒤: 방패 %s, 상태 %s" % [i + 1, boss.shield, boss.state])
		if i == 0:
			await _shot(out, "32-철수-첫타격")
	await _shot(out, "33-방패깨짐")
	# 방패가 깨진 동안 벤다
	hp_b = boss.hp
	boss.take_hit(18, player.position, 0.0, "sword")
	print("깨진 뒤 칼: 체력 %d -> %d, 말풍선 %s" % [hp_b, boss.hp, _said.keys()])
	# 돌진을 받는다: 다시 방패를 두를 때까지 기다린 뒤 예고와 돌진을 본다
	var seen_b := {}
	var hp_p: int = player.hp
	for i in 300:
		await _wait(0.05)
		if not seen_b.has(boss.state):
			seen_b[boss.state] = true
			if boss.state == "warn":
				await _shot(out, "34-돌진-예고")
		if seen_b.has("splat"):
			break
	print("왕슬라임이 거친 상태 %s, 주인공 체력 %d -> %d" % [seen_b.keys(), hp_p, player.hp])
	# 체력을 깎아 슬라임을 뱉게 하고, 끝까지 간다
	boss.shield = false
	boss.take_hit(KingSlime.MAX_HP / 3 + 20, player.position, 0.0, "sword")
	await _wait(1.2)
	await _shot(out, "35-슬라임-뱉기")
	print("체력 2/3 아래: 상태 %s, 몬스터 수 %d" % [boss.state, monsters.size()])
	await _wait(1.0)
	boss.shield = false
	boss.take_hit(9999, player.position, 0.0, "sword")
	await _wait(2.8)
	await _shot(out, "36-쓰러뜨린-뒤")
	print("쓰러뜨림: 표시 %s, 대화 뜸 %s" % [flags, box.active])
	n2 = 0
	while box.active and n2 < 120:
		_press("interact")
		await _wait(0.08)
		n2 += 1
		if n2 == 14:
			await _shot(out, "37-1-8-장면")
	print("뒤 대화와 1-8 장면: 넘긴 횟수 %d, 끝남 %s" % [n2, not box.active])
	load_area("east")
	s2 = spawn_monster("slime", Vector2(420, 543))
	for c: Node2D in party:
		c.set_process(false)

	# 동료 기술: 둘째 기술 둘과 필살기 둘
	load_area("east")
	await _wait(0.3)
	for m: Variant in monsters:
		if is_instance_valid(m):
			m.queue_free()
	await _wait(0.1)
	monsters.clear()
	player.revive()
	player.position = Vector2(300, 543)
	for c: Node2D in party:
		c.set_process(true)
		c.snap_to_leader()
		c.res = c.res_max
		c.ult = 0.0
	var ms: Array = []
	for j in 4:
		var mm: Node2D = spawn_monster("slime", Vector2(360 + j * 14, 520 + j * 14))
		mm.hp = 300
		mm.set_process(false)
		ms.append(mm)
	var hp_sum := func() -> int:
		var t := 0
		for x: Variant in ms:
			if is_instance_valid(x): t += x.hp
		return t
	var h0: int = hp_sum.call()
	give_skill(0)
	await _wait(0.9)
	print("철수 방패 들이밀기: 슬라임 넷 체력 합 %d -> %d, 철수 기력 %d, 주인공 막아 줌 %.1f초" % [h0, hp_sum.call(), int(party[0].res), player.guard])
	await _shot(out, "40-방패-들이밀기")
	h0 = hp_sum.call()
	give_skill(1)
	await _wait(0.6)
	await _shot(out, "41-세발-쏘기")
	await _wait(1.0)
	print("봉구 세 발 쏘기: 체력 합 %d -> %d, 봉구 기력 %d" % [h0, hp_sum.call(), int(party[1].res)])
	for c: Node2D in party:
		c.ult = 100.0
	await _wait(0.2)
	await _shot(out, "42-필살기-준비")
	h0 = hp_sum.call()
	give_skill(0)
	await _wait(0.3)
	await _shot(out, "43-기사의-돌격")
	await _wait(0.8)
	print("철수 기사의 돌격: 체력 합 %d -> %d, 게이지 %d" % [h0, hp_sum.call(), int(party[0].ult)])
	h0 = hp_sum.call()
	give_skill(1)
	await _wait(0.45)
	await _shot(out, "44-유성-화살")
	await _wait(0.8)
	print("봉구 유성 화살: 체력 합 %d -> %d, 게이지 %d" % [h0, hp_sum.call(), int(party[1].ult)])
	# 주인공 기술 셋
	player.set_level(6)
	player.mp = Player.MAX_MP
	player.cool = [0.0, 0.0, 0.0]
	for c: Node2D in party:
		c.set_process(false)
	for j in ms.size():
		if is_instance_valid(ms[j]):
			ms[j].position = player.position + Vector2(30 + j * 6, -10 + j * 8)
			ms[j].hp = 300
	for i in 3:
		player.cool = [0.0, 0.0, 0.0]
		player.mp = Player.MAX_MP
		player.facing = 0
		for j in ms.size():
			if is_instance_valid(ms[j]):
				ms[j].position = player.position + Vector2(34 + j * 10, -6 + j * 4)
		await _wait(0.1)
		var b0: int = hp_sum.call()
		var why: String = player.try_skill(i)
		await _wait(0.25)
		await _shot(out, "45-기술-%s" % Player.SKILLS[i]["id"])
		await _wait(0.7)
		print("주인공 %s: [%s] 체력 합 %d -> %d, 마나 %d" % [Player.SKILLS[i]["name"], why, b0, hp_sum.call(), int(player.mp)])
	player.mp = 5.0
	print("마나 5일 때 회전 베기: [%s]" % player.try_skill(0))
	player.set_level(1)
	player.learned.erase("slam")
	print("안 배웠을 때 대지 가르기: [%s]" % player.skill_block(2))
	player.learned["slam"] = true
	player.set_level(4)
	player.mp = Player.MAX_MP
	# 화면 틀: 도움말 카드와 도움말 판
	for c: Node2D in party:
		c.set_process(true)
	party[0].ult = 100.0
	hud.show_tip("철수에게 지시하기", "1 짧게 누르기  내리치기 — 방패·껍질을 깬다
1 꾹 누르기  방패 들이밀기
왼쪽 아래 철수 칸 위의 단추를 마우스로 눌러도 된다")
	await _wait(0.3)
	await _shot(out, "46-도움말-카드")
	hud.toggle_help(_help_text())
	await _wait(0.2)
	await _shot(out, "47-도움말-판")
	hud.toggle_help("")
	party[0].ult = 0.0
	# 기력이 모자라면
	party[0].res = 10.0
	print("기력 10일 때 둘째 기술: [%s]" % party[0].order_skill(ms[0]))
	for x: Variant in ms:
		if is_instance_valid(x): x.queue_free()
	await _wait(0.2)
	s2 = spawn_monster("slime", Vector2(420, 543))
	for c: Node2D in party:
		c.set_process(false)

	# 쓰러짐: 체력을 1로 두고 맞는다
	player.hp = 1
	player.position = s2.position + Vector2(-40, 0)
	for i in 120:
		await _wait(0.05)
		if player.state == "dead":
			break
	print("체력 1에서 맞으면: 상태 %s" % player.state)
	await _wait(3.4)
	print("다시 일어남: 구역 %s, 체력 %d, 상태 %s" % [area_id, player.hp, player.state])
	for c: Node2D in party:
		c.set_process(true)
	print("시험 끝")
	get_tree().quit()


func _press(action: String) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = true
	Input.parse_input_event(ev)


## 눌렀다 뗀다(베기·구르기처럼 "방금 눌렀나"를 보는 조작용).
func _tap(action: String) -> void:
	_press(action)
	await get_tree().process_frame
	await get_tree().process_frame
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = false
	Input.parse_input_event(ev)


func _wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout


func _shot(dir: String, name: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(dir.path_join(name + ".png"))


## 출구 표지: 출구 가까이 가면 땅 위에 갈 곳 이름과 화살표가 뜬다(아직 못 가는 곳은 회색 자물쇠).
var _signs: Array = []


func _exit_signs() -> void:
	if _signs.size() != _areas[area_id]["exits"].size() or (not _signs.is_empty() and _signs[0].get_meta("area") != area_id):
		for l: Node in _signs:
			l.queue_free()
		_signs.clear()
		for e: Dictionary in _areas[area_id]["exits"]:
			var l := Util.label(10, Color(1, 0.92, 0.6))
			l.add_theme_color_override("font_outline_color", Color(0.1, 0.07, 0.04))
			l.add_theme_constant_override("outline_size", 4)
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			l.size = Vector2(160, 14)
			l.z_index = 60
			l.set_meta("area", area_id)
			l.set_meta("exit", e)
			_float_layer.add_child(l)
			_signs.append(l)
	var tg: Dictionary = Story.targets(self)
	for l: Label in _signs:
		var e: Dictionary = l.get_meta("exit")
		var r: Rect2 = e["rect"]
		var c: Vector2 = r.get_center()
		var dir := Vector2(-1 if c.x < 200 else (1 if c.x > 1720 else 0), -1 if c.y < 200 else (1 if c.y > 880 else 0))
		var locked: bool = (e.has("need") and not Story.at_least(self, e["need"])) or (e.has("flag") and not flags.get(e["flag"], false))
		var arrow: String = {Vector2(-1, 0): "◀ ", Vector2(1, 0): "", Vector2(0, -1): "▲ ", Vector2(0, 1): "▼ "}.get(dir, "")
		var tail: String = " ▶" if dir == Vector2(1, 0) else ""
		l.text = ("🔒 " if locked else arrow) + String(_areas[e["to"]]["name"]) + tail
		# 출구 안쪽 80픽셀에 띄운다(화면 끝에 잘리지 않게)
		var at: Vector2 = c - dir * 80.0 + Vector2(0, -40 if dir.y == 0 else 0)
		l.position = at - Vector2(80, 7)
		var near: float = player.position.distance_to(c)
		var goal: bool = e["to"] in tg.get("area", []) and not locked
		var a: float = clamp((420.0 - near) / 200.0, 0.0, 1.0)
		if goal:
			a = max(a, 0.55 + 0.35 * sin(Time.get_ticks_msec() / 250.0))
		l.modulate = Color(0.75, 0.75, 0.75, a) if locked else Color(1, 1, 1, a)
		l.visible = a > 0.01 and not box.active


## 지금 구역의 게시판 앞 자리
func _board_at() -> Vector2:
	return Quests.BOARDS.get(area_id, Quests.BOARDS["town"])["at"]


## 냥라오·거북이 무언가를 했다(숨음, 끌려 나옴, 등딱지 깨짐, 울음)
func _on_boss3_used(what: String) -> void:
	if boss == null or not is_instance_valid(boss):
		return
	match what:
		"hide", "sink":
			_say3(boss, boss.display_name() + "/모래 속으로 숨음")
			_float_text("숨었다! 나나의 찾아내기", boss.global_position + Vector2(-60, -130), Color(1, 0.9, 0.6))
		"out":
			_say3_who("나나", "나나/" + ("관에서 끌어냄" if boss.kind == "catboss" else "끌어냄"))
			_ring_fx(boss.global_position, 70.0, Color(1, 0.85, 0.4))
		"crack":
			_say3_who("철수", "철수/등딱지를 침")
			_float_text("등딱지가 깨졌다!", boss.global_position + Vector2(-50, -150), Color(1, 1, 0.6))
		"yowl":
			if player.cheer > 0.0:
				_say3_who("루루", "루루/저주의 울음을 막음")


## 3장 싸우는 중 말풍선(3-4 냥라오, 3-5 거북)
func _say3(over: Node2D, key: String) -> void:
	if _battle_lines3.has(key) and not _said.has(key):
		_said[key] = true
		_bubble(over, _battle_lines3[key])


func _say3_who(who: String, key: String) -> void:
	for c: Node2D in party:
		if c.display_name() == who:
			_say3(c, key)


## 3-4: 유적 벽화를 크게 보여 준다(그림의 벽 부분을 잘라 키움)
func _show_mural() -> void:
	var a: Dictionary = _areas.get("ruin", {})
	var rect: Rect2 = a.get("spots", {}).get("mural_rect", Rect2(160, 40, 840, 260))
	var t := AtlasTexture.new()
	t.atlas = load(a.get("bg", "res://art/bg/ruin.png"))
	t.region = rect
	var tr := TextureRect.new()
	tr.texture = t
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tr.position = Vector2(20, 20)
	tr.size = Vector2(600, 230)
	tr.modulate.a = 0.0
	hud.add_child(tr)
	var tw := create_tween()
	tw.tween_property(tr, "modulate:a", 1.0, 0.5)
	tw.tween_interval(5.5)
	tw.tween_property(tr, "modulate:a", 0.0, 0.6)
	tw.tween_callback(tr.queue_free)


## 3-5 뒤: 3-6(등딱지 틈의 종이)·3-7(세 장)이 이어지고, 3-8은 족장·할멈에게 말을 걸어 본다
func _three_papers() -> void:
	Story3.set_step(self, "c3_end")
	flags["sandstorm_gone"] = true
	_save()


## 3-8 모래점 할멈의 점괘가 끝나면 3장 끝
func chapter3_end() -> void:
	flags["c3_done"] = true
	flags["step"] = "c4_road"          # 걷힌 모래 폭풍 너머 설원으로(4장)
	_save()                                 # 장 끝 글자를 띄우는 동안 꺼도 장을 끝낸 기록은 남게
	_end_text.text = "3장. 말라 가는 오아시스. 끝."
	var tw := create_tween()
	tw.tween_property(_end_text, "modulate:a", 1.0, 0.8)
	tw.tween_interval(3.0)
	tw.tween_property(_end_text, "modulate:a", 0.0, 1.2)
	_save()


## 대본 장면의 토막들
func find_scene_blocks(scene_id: String) -> Array:
	for s: Dictionary in chapter["scenes"]:
		if s["id"] == scene_id:
			return s["blocks"]
	return []


var _road_said := false


## 2-1: 모렐 마을 도착. 대본을 다 튼 뒤 이동석에 손도장을 찍은 것으로 한다.
func _arrive_morel() -> void:
	player.frozen = true
	await _wait(0.8)
	_after_talk = func() -> void:
		flags["stamp_morel"] = true
		Story2.set_step(self, "c2_case")
		hud.show_tip("이동석", "손도장을 찍은 마을끼리는 이동석으로 한 번에 오갈 수 있다.\n엘름하임에는 이동석이 없다.")
	box.play(scene_lines("2-1"))


## 3-1: 오아시스 도착. 대본을 다 튼 뒤 이동석에 손도장.
func _arrive_oasis() -> void:
	player.frozen = true
	await _wait(0.6)
	_after_talk = func() -> void:
		flags["stamp_oasis"] = true
		Story3.set_step(self, "c3_arrive")
	box.play(scene_lines("3-1").slice(0, Story3.ARRIVE_SPLIT))


## 이동석을 만진다. 손도장을 찍은 다른 마을이 생기면 그리로 간다(지금은 모렐 마을뿐).
const STONES := {"morel": "stamp_morel", "oasis": "stamp_oasis", "termen": "stamp_termen", "nebel": "stamp_nebel"}     ## 이동석이 있는 마을 → 손도장 표시


func _touch_stone() -> void:
	if STONES.has(area_id):
		flags[STONES[area_id]] = true
	var stone: Vector2 = _areas[area_id]["spots"]["stone"]
	_ring_fx(stone + Vector2(0, -20), 36.0, Color(0.5, 0.8, 1.0))
	Sound.play("fx_blink")
	var dests: Array = []
	for id: String in STONES:
		if id != area_id and flags.get(STONES[id], false):
			dests.append(id)
	if dests.is_empty():
		_float_text("손도장을 찍은 다른 마을이 아직 없다", stone + Vector2(-90, -110), Color(0.75, 0.9, 1.0))
		return
	# 갈 곳이 하나면 바로, 여럿이면 차례로 고른다(누를 때마다 다음 마을)
	var k: int = int(flags.get("stone_pick", 0)) % dests.size()
	flags["stone_pick"] = k + 1
	var to: String = dests[k]
	var at: Vector2 = _areas[to].get("spots", {}).get("stone_at", _areas[to]["spots"]["stone"] + Vector2(0, 48))
	_float_text("%s 손도장으로…" % _areas[to]["name"], stone + Vector2(-60, -110), Color(0.75, 0.9, 1.0))
	go_to({"to": to, "at": at, "face": 2})


## 2-5의 "처음 만났을 때" 토막과 둥지 가는 길 말풍선
func _first_meetings() -> void:
	if box.active or _moving_area or not player.armed:
		return
	if flags.get("lulu", false) and not flags.get("tip_roar", false):
		for m: Variant in monsters:
			if is_instance_valid(m) and m.kind == "roar" and m.global_position.distance_to(player.global_position) < 150.0:
				flags["tip_roar"] = true
				player.frozen = true
				_after_talk = func() -> void: player.cure_fear(6.0)
				box.play(find_block("2-5", "루루와 함께 버럭버섯을 처음 만날 때"))
				return
	if flags.get("chulsu", false) and not flags.get("tip_treant", false):
		for m: Variant in monsters:
			if is_instance_valid(m) and m.kind == "treant" and m.global_position.distance_to(player.global_position) < 140.0:
				flags["tip_treant"] = true
				player.frozen = true
				var tm: Node2D = m
				_after_talk = func() -> void:
					if is_instance_valid(tm) and tm.shelled:
						tm.take_hit(1, player.global_position, 0.0, "smash")
				box.play(find_block("2-5", "그루터기 정령을 처음 만났을 때"))
				return
	if area_id == "valley" and Story.at_least(self, "c2_boss") and not _road_said and not _road_lines.is_empty():
		_road_said = true
		for k in _road_lines.size():
			var l: Dictionary = _road_lines[k]
			get_tree().create_timer(1.0 + k * 2.6).timeout.connect(func() -> void: _say_road(l))


func _say_road(l: Dictionary) -> void:
	for c: Node2D in party:
		if c.display_name() == l["who"]:
			_bubble(c, l["text"])
			return
	if l["who"] in ["봉구", "철수", "미나리", "루루"]:
		_bubble(player, "%s: %s" % [l["who"], l["text"]])


## 2장 싸우는 중 말풍선(2-6)을 그 사람 머리 위에 한 번만
func _say2(over: Node2D, key: String) -> void:
	if _battle_lines2.has(key) and not _said.has(key):
		_said[key] = true
		_bubble(over, _battle_lines2[key])


func _say2_who(who: String, key: String) -> void:
	for c: Node2D in party:
		if c.display_name() == who:
			_say2(c, key)


func _heal_player(n: int) -> void:
	if n <= 0 or player.state == "dead":
		return
	var before: int = player.hp
	player.hp = min(player.max_hp, player.hp + n)
	if player.hp > before:
		_float_text("+%d" % (player.hp - before), player.global_position + Vector2(-10, -74), Color(0.5, 1, 0.5))


## 독·움찔이 걸렸을 때: 처음이면 2-5의 그 토막(미나리가 해독을 가르쳐 줌)
func _on_status(what: String, on: bool) -> void:
	if not on:
		return
	if what == "poison":
		_float_text("독이 올랐다!", player.global_position + Vector2(-30, -96), Color(0.8, 0.5, 1.0))
		if flags.get("minari", false) and not flags.get("tip_poison", false) and not box.active:
			flags["tip_poison"] = true
			player.frozen = true
			_after_talk = func() -> void: player.cure_poison()
			box.play(find_block("2-5", "독버섯에게 처음 맞았을 때"))
	elif what == "fear":
		_float_text("움찔!", player.global_position + Vector2(-16, -96), Color(1, 1, 1))


## 동료가 들어온 뒤: 넷이 되면 하나는 쉰다(같이 싸우는 것은 셋)
func after_join(id: String) -> void:
	if id == "lulu" and _bench().is_empty():
		flags["bench"] = ["bonggu"]
		refresh_cast()
		hud.show_tip("동료가 넷", "같이 싸우는 동료는 셋입니다. 지금은 봉구가 쉽니다.\n동료 칸을 누르거나 V 키로 바꿀 수 있습니다.")
	if id == "nana":
		var b: Array = _bench()
		if not "lulu" in b and _joined().size() - b.size() > 3:
			b.append("lulu")
		flags["bench"] = b
		refresh_cast()
		hud.show_tip("동료가 다섯", "같이 싸우는 동료는 셋, 둘은 쉽니다.\n동료 칸을 누르면 바꾸는 창이 열립니다.")
		teach_skill("thrust", Story3.TEACH_THRUST)
	if id == "kkubeok":
		# 꾸벅도 같이 싸운다. 같이 싸우던 셋 가운데 맨 뒤가 쉰다
		var bk: Array = _bench()
		var fs: Array = _joined().filter(func(x: Node2D) -> bool: return not x.id in bk and x.id != "kkubeok")
		if fs.size() >= 3:
			bk.append(fs[fs.size() - 1].id)
		flags["bench"] = bk
		refresh_cast()
		hud.show_tip("일곱 명", "같이 싸우는 동료는 셋입니다. 쉬는 동료도 4·5·6·7 키로 불러낼 수 있습니다.\n뛰어들어 맡은 일만 하고 빠지며, 다시 쓰기까지 두 배로 걸립니다.")
	if id == "dolsoe":
		# 돌쇠는 같이 싸운다(4장의 싸움은 돌쇠 없이는 어렵다). 같이 싸우던 셋 가운데 맨 뒤가 쉰다
		var b: Array = _bench()
		var fighters: Array = _joined().filter(func(x: Node2D) -> bool: return not x.id in b and x.id != "dolsoe")
		if fighters.size() >= 3:
			b.append(fighters[fighters.size() - 1].id)
		flags["bench"] = b
		refresh_cast()
		hud.show_tip("동료가 여섯", "같이 싸우는 동료는 셋입니다. 돌쇠가 들어오고 %s 쉽니다.\n동료 칸을 누르면 바꾸는 창이 열립니다." % Util.josa(crew.filter(func(c: Node2D) -> bool: return c.id == b[b.size() - 1])[0].display_name(), "이", "가"))
		teach_skill("slam", Story4.TEACH_SLAM)
	_save()


## 쉬는 동료들(예전 저장은 글자 하나였다)
func _bench() -> Array:
	var b: Variant = flags.get("bench", [])
	if b is String:
		b = [] if b == "" else [b]
		flags["bench"] = b
	return b


## 동료 바꾸기 창(동료 칸을 누르면 열린다)
func _joined() -> Array:
	return crew.filter(func(c: Node2D) -> bool: return flags.get(c.id, false))


func _lineup_data() -> Dictionary:
	var ms: Array = []
	for c: Node2D in _joined():
		var rest: bool = c.id in _bench()
		ms.append({"id": c.id, "name": c.display_name(), "face": FACE[c.id],
			"lv": c.level, "duty": c.duty_name(), "rest": rest, "slot": party.find(c) + 1})
	return {"members": ms}


func _open_lineup() -> void:
	if _lineup_locked():
		return
	if _joined().size() <= 3:
		_float_text("모두 같이 싸운다", player.global_position + Vector2(-40, -84), Color(0.9, 0.9, 0.9))
		return
	player.frozen = true
	Sound.play("win_open", -4.0)
	hud.show_lineup(_lineup_data())


func _close_lineup() -> void:
	hud.show_lineup({})
	player.frozen = false
	player.input_lock = 0.25


func _lineup_pick(i: int) -> void:
	if _lineup_locked():
		return
	var js: Array = _joined()
	if i < 0 or i >= js.size():
		return
	var c: Node2D = js[i]
	var b: Array = _bench()
	if c.id in b:
		# 쉬는 사람을 누르면: 같이 싸우는 사람 가운데 맨 뒤와 바꾼다
		var fighters: Array = js.filter(func(x: Node2D) -> bool: return not x.id in b)
		b.erase(c.id)
		if fighters.size() >= 3:
			b.append(fighters[fighters.size() - 1].id)
			_float_text("%s 같이 싸운다" % Util.josa(c.display_name(), "이", "가"), player.global_position + Vector2(-30, -84), Color(1, 0.95, 0.6))
		flags["bench"] = b
		refresh_cast()
		for p: Node2D in party:
			p.snap_to_leader()
		hud.show_lineup(_lineup_data())
		_save()
		return
	if js.size() - b.size() <= 3:
		# 같이 싸우는 사람을 누르면: 쉬던 사람(맨 앞)이 대신 들어온다
		b.pop_front()
	b.append(c.id)
	flags["bench"] = b
	refresh_cast()
	for p: Node2D in party:
		p.snap_to_leader()
	_float_text("%s 쉰다" % Util.josa(c.display_name(), "은", "는"), player.global_position + Vector2(-30, -84), Color(1, 0.95, 0.6))
	hud.show_lineup(_lineup_data())
	_save()


## V: 쉬는 동료를 차례로 바꾼다
func cycle_bench() -> void:
	if _lineup_locked():
		return
	var joined: Array = crew.filter(func(c: Node2D) -> bool: return flags.get(c.id, false))
	if joined.size() <= 3:
		_float_text("모두 같이 싸운다", player.global_position + Vector2(-40, -84), Color(0.9, 0.9, 0.9))
		return
	var ids: Array = joined.map(func(c: Node2D) -> String: return c.id)
	var b: Array = _bench()
	var k: int = ids.find(b[b.size() - 1]) if not b.is_empty() else -1
	var nb: Array = []
	for j in ids.size() - 3:
		nb.append(ids[(k + 1 + j) % ids.size()])
	flags["bench"] = nb
	refresh_cast()
	var resting: String = " · ".join(nb.map(func(id: String) -> String: return crew.filter(func(c: Node2D) -> bool: return c.id == id)[0].display_name()))
	_float_text("%s 쉰다" % Util.josa(resting, "은", "는"), player.global_position + Vector2(-30, -84), Color(1, 0.95, 0.6))


## 2-6 뒤: 2-7(둥지)이 끝나면 밤의 축제(2-8)와 모닥불(2-9), 그리고 2장 끝
func _festival() -> void:
	_moving_area = true
	player.frozen = true
	Story2.set_step(self, "c2_fest")
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", 1.0, 0.8)
	await tw.finished
	var a: Dictionary = _areas["morel"]
	var spots: Dictionary = a.get("spots", {})
	load_area("morel", spots.get("stage_front", a["start"]), 6)
	set_night(true)
	Sound.scene(["22_festival"])
	var king := Sprite2D.new()           # 무대 옆자리의 버섯 대왕(춤)
	king.texture = load("res://art/monster/shroomking_03.png")
	king.region_enabled = true
	king.centered = false
	king.offset = Vector2(-112, -210)
	king.position = spots.get("king_seat", spots.get("stage_front", a["start"]) + Vector2(140, -20))
	_actors.add_child(king)
	king.self_modulate = Color(1.55, 1.45, 1.2)    # 초롱 불빛을 받아 밤에도 잘 보이게
	var dance := create_tween().set_loops()
	for k in 3:
		dance.tween_callback(func() -> void: king.region_rect = Rect2(k * 224, 2 * 224, 224, 224))
		dance.tween_interval(0.3)
	await _wait(0.5)
	var tw2 := create_tween()
	tw2.tween_property(_fade, "color:a", 0.0, 0.8)
	await tw2.finished
	_moving_area = false
	_after_talk = func() -> void: _campfire(king, dance)
	box.play(scene_lines("2-8"))


func _campfire(king: Sprite2D, dance: Tween) -> void:
	player.frozen = true
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", 1.0, 0.8)
	await tw.finished
	dance.kill()
	king.queue_free()
	Sound.scene(["21_warm"])
	var spots: Dictionary = _areas["morel"].get("spots", {})
	var fire: Vector2 = spots.get("campfire", _areas["morel"]["start"])
	player.position = fire + Vector2(-30, 10)
	player.facing = 0
	for c: Node2D in party:
		c.snap_to_leader()
	var f := Node2D.new()                 # 모닥불(그림 대신 그린 불꽃)
	f.position = fire
	f.set_script(load("res://world/campfire.gd"))
	_actors.add_child(f)
	await _wait(0.4)
	var tw2 := create_tween()
	tw2.tween_property(_fade, "color:a", 0.0, 0.8)
	await tw2.finished
	_after_talk = func() -> void: _chapter2_end(f)
	box.play(scene_lines("2-9"))


func _chapter2_end(fire: Node2D) -> void:
	Story2.set_step(self, "c2_end")
	flags["mushroom_gone"] = true          # 동쪽 길을 막던 거대 버섯은 대왕이 치웠다(2-8)
	_save()
	_end_text.text = "2장. 사라진 축제. 끝."
	var tw := create_tween()
	tw.tween_property(_end_text, "modulate:a", 1.0, 0.8)
	tw.tween_interval(3.0)
	tw.tween_property(_end_text, "modulate:a", 0.0, 1.2)
	await tw.finished
	fire.queue_free()
	set_night(false)
	_save()
	if Util.is_demo():
		_demo_end()


## 체험판 끝: 까맣게 덮고 인사한 뒤 첫 화면으로 돌아간다(아무 키나 누르거나 8초 뒤)
func _demo_end() -> void:
	set_process_input(false)
	player.set_physics_process(false)
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", 1.0, 1.0)
	await tw.finished
	_end_text.position = Vector2(0, 0)
	_end_text.size = Vector2(640, 360)
	_end_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_end_text.add_theme_font_size_override("font_size", 16)
	_end_text.add_theme_constant_override("line_spacing", -6)
	_end_text.text = "체험판은 여기까지입니다.
함께해 주셔서 고맙습니다!

3장부터는 정식판에서 이어집니다."
	_end_text.z_index = 21                 # 까만 덮개(20) 위
	var t2 := create_tween()
	t2.tween_property(_end_text, "modulate:a", 1.0, 1.0)
	await t2.finished
	var left := 8.0
	while left > 0.0 and not (Input.is_action_pressed("interact") or Input.is_action_pressed("close") or Input.is_key_pressed(KEY_SPACE)):
		await get_tree().process_frame
		left -= get_process_delta_time()
	var t3 := create_tween()
	t3.tween_property(_end_text, "modulate:a", 0.0, 0.8)
	await t3.finished
	print("체험판 끝: 첫 화면으로")
	get_tree().change_scene_to_file("res://main.tscn")


func set_night(on: bool) -> void:
	if _night == null:
		_night = CanvasModulate.new()
		add_child(_night)
	_night.color = Color(0.45, 0.48, 0.72) if on else Color.WHITE
	if not on and _night.visible:
		Sound.scene([])            # 축제·모닥불 밤이 끝나면 구역 음악으로
	_night.visible = on


## 2장 대본의 연출 줄을 보고 화면을 움직인다(공문 구석 문양 크게 보기 등).
var _papers: Control             ## 3-7 공문 세 장


func _on_page2(p: Dictionary) -> void:
	_on_page6(p)
	_on_page7(p)
	_on_page9(p)
	_on_page10(p)
	_on_page11(p)
	_on_page12(p)
	_on_page8(p)
	if _papers != null and is_instance_valid(_papers) and p["kind"] != "stage":
		var tx: String = p["text"]
		if tx.begins_with("첫 번째"):
			_papers.mode = 1
		elif tx.begins_with("두 번째"):
			_papers.mode = 2
		elif tx.begins_with("세 번째"):
			_papers.mode = 3
		elif "도장은 찍혀 있습니다" in tx:
			_papers.mode = 5
		elif "제가 매일 하던 짓" in tx:
			_papers.queue_free()
		elif tx.begins_with("거주 불허. 참가 허가 취소"):
			_papers.mode = 6
		elif "무언가를 막는 서류" in tx:
			_papers.mode = 7
		elif "그리고 나는 지나가야 한다" in tx:
			_papers.queue_free()
	if p["kind"] != "stage":
		return
	var t: String = p["text"]
	if "문양" in t and "크게" in t:
		_show_emblem()
	elif t.begins_with("그림 속.") and area_id == "icecave":
		_show_ice_mural()
	elif "쪽지를 편다" in t:
		_show_note()
	elif "공문 다섯 장을 꺼낸다" in t:
		_papers = Control.new()
		_papers.set_script(load("res://ui/three_papers.gd"))
		_papers.count = 5
		hud.add_child(_papers)
		_papers.mode = 5
	elif "호수 건너를 가리킨다" in t:
		if _papers != null and is_instance_valid(_papers):
			_papers.queue_free()
		_show_towers()
	elif area_id == "fognest" and boss != null and is_instance_valid(boss) and boss.kind == "fogking":
		if "구겨진 종이를 꺼낸다" in t:
			boss.pose(1, 2)
		elif "훌쩍이며 일어났다" in t:
			boss.pose(1, 1)
	elif "공문 네 장을 꺼내" in t:
		_papers = Control.new()
		_papers.set_script(load("res://ui/three_papers.gd"))
		_papers.count = 4
		hud.add_child(_papers)
	elif area_id == "yetinest" and boss != null and is_instance_valid(boss) and boss.kind == "yeti":
		if "종이를 꺼낸다" in t:
			boss.pose(0, 1)
		elif "벽 너머를 가리킨다" in t:
			boss.pose(0, 2)
		elif "얼음덩이 하나를 뺀다" in t:
			boss.pose(1, 0)
			_ring_fx(boss.global_position + Vector2(120, 0), 60.0, Color(1, 0.85, 0.6))
		elif "목도리를 풀어" in t:
			boss.pose(1, 2)
		elif "얼음벽 한쪽을 밀어" in t:
			boss.pose(2, 0)
			_shake(4.0)
		elif "방패를 내려놓는다" in t:
			boss.pose(2, 2)
	elif "긴 벽에 그림이 새겨져" in t:
		_show_mural()
	elif "공문 세 장을 나란히" in t:
		_papers = Control.new()
		_papers.set_script(load("res://ui/three_papers.gd"))
		hud.add_child(_papers)
	elif _papers != null and is_instance_valid(_papers):
		if "한 장씩 짚는다" in t:
			_papers.mode = 1
		elif "같은 자리를 차례로 짚는다" in t:
			_papers.mode = 4
	elif "돌이 잠깐 푸르게" in t:
		_ring_fx(_areas["morel"].get("spots", {}).get("stone", player.global_position), 40.0, Color(0.5, 0.8, 1.0))


## 2-7: 공문을 크게 보여 준다. 사유 칸은 비어 있고, 붉은 "처리 완료" 도장 구석에 작은 문양.
func _show_emblem() -> void:
	var paper := Control.new()
	paper.set_script(load("res://ui/notice_paper.gd"))
	hud.add_child(paper)
	var tw := create_tween()
	tw.tween_interval(3.0)
	tw.tween_property(paper, "modulate:a", 0.0, 0.5)
	tw.tween_callback(paper.queue_free)


# ------------------------------------------------------------------ 4장
## 눈덩이·얼음덩이를 던졌다. 돌쇠가 스스로 막아설 수도 있다(지시보다 굼뜨게, 셋에 하나쯤)
func _spawn_ball(from: Vector2, to: Vector2, dmg: int, size: float, ice: bool, who: Node2D) -> void:
	var b: Node2D = Snowball.new()
	b.from = from
	b.to = to
	b.damage = dmg
	b.size = size
	b.ice = ice
	b.splash = 22.0 + size * 1.6
	b.speed = 260.0 if size < 10.0 else 210.0
	b.thrower = who
	b.landed.connect(_on_ball_landed)
	add_child(b)
	_balls.append(b)
	var d := _dolsoe()
	if d != null and d.guard_t <= 0.0 and d.state == "follow" and randf() < 0.33 and to.distance_to(player.position) < 90.0:
		d.guard(1.6, (from - player.position).normalized())


func _dolsoe() -> Node2D:
	for c: Node2D in party:
		if c.id == "dolsoe":
			return c
	return null


## 돌쇠가 막아서는 중이면, 주인공 둘레에 떨어지려는 것을 받아 낸다
func _check_balls() -> void:
	_balls = _balls.filter(func(b: Variant) -> bool: return is_instance_valid(b))
	var d := _dolsoe()
	if d == null or d.guard_t <= 0.0:
		return
	for b: Node2D in _balls:
		if b.blocked or b.progress() < 0.55:
			continue
		if b.to.distance_to(player.position) < b.splash + 70.0:
			b.position = d.global_position + Vector2(0, -10)
			b.block()
			d.blocked_one()
			_float_text("막음!", d.global_position + Vector2(-14, -70), Color(0.75, 0.9, 1.0))
			if boss != null and is_instance_valid(boss) and b.thrower == boss:
				_say4_who("돌쇠", "돌쇠/" + ("얼음덩이를 막음" if boss.kind == "golem" else "막음"))
			_first_block()


func _on_ball_landed(b: Node2D) -> void:
	_ring_fx(b.to, b.splash, Color(0.85, 0.95, 1.0))
	if b.to.distance_to(player.position) < b.splash and player.state != "dead":
		player.hurt(b.damage, b.to)


## 4-3 "눈덩이를 처음 막을 때"
func _first_block() -> void:
	if flags.get("tip_block", false) or box.active:
		return
	flags["tip_block"] = true
	_bubble_lines(find_block("4-3", "눈덩이를 처음 막을 때"))


func _first_penguin() -> void:
	if flags.get("tip_penguin", false) or box.active or not flags.get("nana", false):
		return
	flags["tip_penguin"] = true
	player.frozen = true
	box.play(find_block("4-3", "펭귄 도둑을 처음 만날 때"))


## 싸움을 멈추지 않고 대사 몇 줄을 말풍선으로 차례로 띄운다
func _bubble_lines(lines: Array) -> void:
	var k := 0
	for l: Dictionary in lines:
		if l["t"] != "say":
			continue
		var line: Dictionary = l
		get_tree().create_timer(0.2 + k * 2.4).timeout.connect(func() -> void:
			if line["who"] == "나":
				_bubble(player, line["text"])
			else:
				_say_road(line))
		k += 1


## 꽁꽁이·설인이 무언가를 했다
func _on_boss4_used(what: String) -> void:
	if boss == null or not is_instance_valid(boss):
		return
	match what:
		"crack":
			_say4_who("철수", "철수/서리 갑옷을 깸")
			_float_text("서리 갑옷이 깨졌다!", boss.global_position + Vector2(-60, -170), Color(1, 1, 0.6))
		"frost":
			_float_text("서리 갑옷을 다시 두른다", boss.global_position + Vector2(-60, -170), Color(0.75, 0.9, 1.0))
		"ball":
			_say4(boss, "설인 대장/눈덩이")
		"roar":
			_ring_fx(boss.global_position, 230.0, Color(1, 1, 1))
			if player.cheer > 0.0:
				_say4_who("루루", "루루/고함을 막음")
		"look":
			if hp_frac(boss) < 0.6:
				_say_road({"who": "나나", "text": "쟤 자꾸 뒤를 봐. 우리가 아니라 벽 너머를 보고 있어."})


func hp_frac(b: Node2D) -> float:
	return float(b.hp) / float(b.max_hp)


func _say4(over: Node2D, key: String) -> void:
	if _battle_lines4.has(key) and not _said.has(key):
		_said[key] = true
		_bubble(over, _battle_lines4[key])


func _say4_who(who: String, key: String) -> void:
	for c: Node2D in party:
		if c.display_name() == who:
			_say4(c, key)


## 4-1: 테르멘 도착. 일행의 대사까지 저절로 나오고, 온천 할멈에게 말을 걸면 나머지
func _arrive_termen() -> void:
	player.frozen = true
	await _wait(0.6)
	_after_talk = func() -> void:
		flags["stamp_termen"] = true
		Story4.set_step(self, "c4_arrive")
		hud.show_tip("이동석", "테르멘에도 이동석이 있다. 손도장을 찍은 마을끼리 오갈 수 있다.")
	box.play(scene_lines("4-1").slice(0, Story4.ARRIVE_SPLIT))


## 4-5: 꽁꽁이 뒤, 동굴 가장 깊은 곳의 얼음 기둥과 벽화. 끝나면 새벽빛 갑옷을 입는다
func _ice_mural() -> void:
	player.frozen = true
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", 1.0, 0.6)
	await tw.finished
	var spots: Dictionary = _areas["icecave"].get("spots", {})
	player.position = spots.get("pillar_front", player.position)
	player.facing = 6
	for c: Node2D in party:
		c.snap_to_leader()
	await _wait(0.3)
	var tw2 := create_tween()
	tw2.tween_property(_fade, "color:a", 0.0, 0.6)
	await tw2.finished
	_after_talk = func() -> void:
		flags["dawn_armor"] = true
		var g: Dictionary = flags.get("gear", {"weapon": "sword", "armor": "suit"})
		g["armor"] = "dawn"
		flags["gear"] = g
		var owned: Array = flags.get("owned", ["sword", "suit"])
		if not "dawn" in owned:
			owned.append("dawn")
		flags["owned"] = owned
		Shop.apply(self)
		Story4.set_step(self, "c4_boss")
		_float_text("새벽빛 갑옷을 입었다!", player.global_position + Vector2(-50, -96), Color(1, 0.9, 0.55))
		_save()
	box.play(scene_lines("4-5"))


## 4-5: 얼음 벽화를 크게 보여 준다(동굴 그림의 벽 부분을 잘라 키움)
func _show_ice_mural() -> void:
	var a: Dictionary = _areas.get("icecave", {})
	var rect: Rect2 = a.get("spots", {}).get("mural_rect", Rect2(1340, 50, 520, 250))
	var t := AtlasTexture.new()
	var big := "res://art/bg/ice_mural.png"
	if ResourceLoader.exists(big):
		t.atlas = load(big)
		t.region = Rect2(Vector2.ZERO, t.atlas.get_size())
	else:
		t.atlas = load(a.get("bg", "res://art/bg/icecave.png"))
		t.region = rect
	var tr := TextureRect.new()
	tr.texture = t
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tr.position = Vector2(20, 14)
	tr.size = Vector2(600, 240)
	tr.modulate.a = 0.0
	hud.add_child(tr)
	var tw := create_tween()
	tw.tween_property(tr, "modulate:a", 1.0, 0.5)
	tw.tween_interval(7.0)
	tw.tween_property(tr, "modulate:a", 0.0, 0.6)
	tw.tween_callback(tr.queue_free)


## 4-8 끝: 바람구멍이 나고 온천이 데워졌다. 4-9는 온천 할멈에게 말을 걸면
func _yeti_after() -> void:
	flags["termen_warm"] = true
	flags["yeti_door"] = true
	Story4.set_step(self, "c4_end")
	_save()


## 4-9 "그날 밤, 온천": 밤의 온천에 몸을 담근 일행(그림 한 장) → 4장 끝
func onsen_night() -> void:
	player.frozen = true
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", 1.0, 0.8)
	await tw.finished
	var pic := TextureRect.new()
	pic.texture = load("res://art/bg/onsen_night.png") if ResourceLoader.exists("res://art/bg/onsen_night.png") else null
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	pic.size = Vector2(640, 360)
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.get_parent().add_child(pic)               # 화면 틀 위, 대화창 아래
	box.get_parent().move_child(pic, box.get_index())
	if pic.texture == null:
		set_night(true)
	var tw2 := create_tween()
	tw2.tween_property(_fade, "color:a", 0.0, 0.8)
	await tw2.finished
	_after_talk = func() -> void: _chapter4_end(pic)
	box.play(find_block("4-9", "그날 밤, 온천"))


func _chapter4_end(pic: Control) -> void:
	flags["c4_done"] = true
	_save()                                 # 장 끝 글자를 띄우는 동안 꺼도 장을 끝낸 기록은 남게
	flags["step"] = "c5_road"          # 설인이 낸 얼음벽의 문 너머 호수로(5장)
	flags["tie_loose"] = true          # 넥타이를 한 뼘 느슨하게(4-9). 9-1·12-5에서 다시
	_end_text.text = "4장. 식어 가는 온천. 끝."
	var tw := create_tween()
	tw.tween_property(_end_text, "modulate:a", 1.0, 0.8)
	tw.tween_interval(3.0)
	tw.tween_property(_end_text, "modulate:a", 0.0, 1.2)
	tw.tween_property(pic, "modulate:a", 0.0, 0.8)
	await tw.finished
	pic.queue_free()
	set_night(false)
	player.frozen = false
	_save()


# ------------------------------------------------------------------ 5장
## 쉬는 동료를 부른다(4–7 키 = 쉬는 순서). 뛰어들어 맡은 일만 하고 빠진다. 다시 쓰기까지 두 배
## 국장전 2단계(동료 일곱이 차례로 필살기)에는 편성을 못 바꾼다: 차례의 동료가 첫 자리에 있어야 한다
func _lineup_locked() -> bool:
	if area_id == "office11" and Story.step(self) == "c11_boss2":
		_float_text("지금은 편성을 바꿀 수 없다", player.global_position + Vector2(-56, -84), Color(0.9, 0.9, 0.9))
		return true
	return false


func call_bench(k: int) -> void:
	if _lineup_locked():
		return
	var b: Array = _bench()
	if k >= b.size() or player.state == "dead" or not player.armed:
		return
	var c: Node2D = null
	for x: Node2D in crew:
		if x.id == b[k]:
			c = x
	if c == null:
		return
	if c.duty_left > 0.0 or c.res < c.cost():
		_float_text("%s: 아직…" % c.display_name(), player.global_position + Vector2(-40, -84), Color(0.85, 0.85, 0.85))
		return
	c.visible = true
	c.set_process(true)
	c.snap_to_leader()
	party.append(c)
	give_order(party.size() - 1)
	c.duty_left *= 2.0
	_float_text("%s 뛰어든다!" % c.display_name(), c.global_position + Vector2(-30, -70), Color(1, 0.95, 0.6))
	get_tree().create_timer(1.8).timeout.connect(func() -> void:
		if c.id in _bench():
			party.erase(c)
			c.visible = false
			c.set_process(false))


## 물방울 슬라임이 갈라졌다: 작은 둘
func _on_split(m: Node2D) -> void:
	for k in 2:
		var s: Node2D = spawn_monster("lakeslime", m.global_position + Vector2(-18 if k == 0 else 18, 4))
		s.mini = true
		s.hp = 70
		s._sprite.scale = Vector2(0.75, 0.75)
	if not flags.get("tip_split", false) and flags.get("kkubeok", false):
		flags["tip_split"] = true
		_bubble_lines(find_block("5-3", "물방울 슬라임이 처음 갈라질 때"))


## 5장 안개 덮개: 5장 구역이고 뭉게를 쓰러뜨리기 전이면 켠다
func _update_fog() -> void:
	var on: bool = area_id in FOG_AREAS and not flags.get("fog_gone", false)
	if _fog == null:
		_fog = ColorRect.new()
		_fog.size = Vector2(640, 360)
		_fog.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var mat := ShaderMaterial.new()
		mat.shader = load("res://world/fog.gdshader")
		_fog.material = mat
		var ui: Node = box.get_parent()
		ui.add_child(_fog)
		ui.move_child(_fog, 0)
	if _fog.visible and not on and flags.get("fog_gone", false):
		var tw := create_tween()       # 걷힌다
		tw.tween_method(func(v: float) -> void: (_fog.material as ShaderMaterial).set_shader_parameter("fade", v), 1.0, 0.0, 2.5)
		tw.tween_callback(func() -> void: _fog.visible = false)
		return
	_fog.visible = on
	(_fog.material as ShaderMaterial).set_shader_parameter("fade", 1.0)


func _fog_follow() -> void:
	if _fog != null and _fog.visible:
		var p: Vector2 = player.get_global_transform_with_canvas().origin
		(_fog.material as ShaderMaterial).set_shader_parameter("hole", p + Vector2(0, -20))


## 5-8부터 어깨 위의 작은 뭉게
func _update_mungge() -> void:
	if not flags.get("mungge", false):
		if _mungge != null:
			_mungge.visible = false
		return
	if _mungge == null:
		_mungge = Sprite2D.new()
		_mungge.texture = load("res://art/npc/villagers_16.png")
		_mungge.region_enabled = true
		_mungge.region_rect = Rect2(2 * 96, 2 * 96, 96, 96)
		_mungge.scale = Vector2(0.55, 0.55)
		_mungge.position = Vector2(-12, -74)
		_mungge.z_index = 2
		player.add_child(_mungge)
	_mungge.visible = true
	var tw := create_tween().set_loops()
	tw.tween_property(_mungge, "position:y", -78.0, 0.8)
	tw.tween_property(_mungge, "position:y", -74.0, 0.8)


func _say5(over: Node2D, key: String) -> void:
	if _battle_lines5.has(key) and not _said.has(key):
		_said[key] = true
		_bubble(over, _battle_lines5[key])


func _say5_who(who: String, key: String) -> void:
	for c: Node2D in party:
		if c.display_name() == who:
			_say5(c, key)


## 먹물·뭉게가 무언가를 했다
func _on_boss5_used(what: String) -> void:
	if boss == null or not is_instance_valid(boss):
		return
	var n: String = boss.display_name()
	match what:
		"ink":
			_ring_fx(boss.global_position, 230.0, Color(0.25, 0.15, 0.4))
			if player.cheer > 0.0:
				_say5_who("루루", "루루/먹물 겁주기를 막음")
		"clones":
			_say5(boss, n + "/분신")
			_float_text("분신!", boss.global_position + Vector2(-20, -170), Color(0.8, 0.9, 1.0))
		"wisps":
			_float_text("도깨비불을 부른다!", boss.global_position + Vector2(-50, -170), Color(0.6, 1.0, 0.9))
		"shield":
			_say5(boss, n + "/안개 방패")
		"crack":
			_say5_who("철수", "철수/방패를 깸")
			_float_text("안개 방패가 깨졌다!", boss.global_position + Vector2(-60, -170), Color(1, 1, 0.6))
		"hide":
			_say5(boss, n + "/안개 속으로 숨음")
			_float_text("숨었다! 나나의 찾아내기", boss.global_position + Vector2(-60, -150), Color(1, 0.9, 0.6))
		"out":
			_say5_who("나나", "나나/찾아냄")
			_ring_fx(boss.global_position, 70.0, Color(1, 0.85, 0.4))
		"orb":
			_say5(boss, n + "/어둠 구슬")
		"roar":
			_say5(boss, n + "/고함")
			_ring_fx(boss.global_position, 230.0, Color(1, 1, 1))
			if player.cheer > 0.0:
				_say5_who("루루", "루루/응원")
		"fog":
			_say5(boss, n + "/독안개")
		"phase":
			_float_text("%d단계!" % boss.phase, boss.global_position + Vector2(-20, -170), Color(1, 0.85, 0.5))


## 5-1: 안개 속 나루터 도착. 일행의 대사까지 저절로, 뱃사공에게 말을 걸면 나머지
func _arrive_nebel() -> void:
	player.frozen = true
	await _wait(0.6)
	_after_talk = func() -> void:
		flags["stamp_nebel"] = true
		Story5.set_step(self, "c5_arrive")
		hud.show_tip("이동석", "네벨 나루터에도 이동석이 있다. 손도장을 찍은 마을끼리 오갈 수 있다.")
	box.play(Array(find_scene_blocks("5-1")[0]["lines"]).slice(0, Story5.ARRIVE_SPLIT))


## 5-4 가장 깊은 곳: 물에 잠긴 제단의 새벽빛 검과 쪽지. 끝나면 새벽빛 검을 든다(출근용 검은 허리에)
func _sword_altar() -> void:
	player.frozen = true
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", 1.0, 0.6)
	await tw.finished
	player.position = _areas["temple"].get("spots", {}).get("altar_front", player.position)
	player.facing = 6
	for c: Node2D in party:
		c.snap_to_leader()
	await _wait(0.3)
	var tw2 := create_tween()
	tw2.tween_property(_fade, "color:a", 0.0, 0.6)
	await tw2.finished
	_after_talk = func() -> void:
		flags["dawn_sword"] = true
		var g: Dictionary = flags.get("gear", {"weapon": "sword", "armor": "suit"})
		g["weapon"] = "dawnsword"
		flags["gear"] = g
		var owned: Array = flags.get("owned", ["sword", "suit"])
		if not "dawnsword" in owned:
			owned.append("dawnsword")
		flags["owned"] = owned
		Shop.apply(self)
		Story5.set_step(self, "c5_boss")
		_float_text("새벽빛 검을 들었다!", player.global_position + Vector2(-50, -96), Color(1, 0.9, 0.55))
		_save()
	box.play(find_block("5-4", "가장 깊은 곳"))


## 5-4: 검 손잡이에 묶인 쪽지를 크게
func _show_note() -> void:
	var p := Control.new()
	p.set_script(load("res://ui/sword_note.gd"))
	hud.add_child(p)
	var tw := create_tween()
	tw.tween_interval(6.0)
	tw.tween_property(p, "modulate:a", 0.0, 0.5)
	tw.tween_callback(p.queue_free)


## 5-7: 호수 건너 노을에 붉게 물든 왕도의 탑(그림 한 장)
func _show_towers() -> void:
	if not ResourceLoader.exists("res://art/bg/royal_towers.png"):
		return
	var tr := TextureRect.new()
	tr.texture = load("res://art/bg/royal_towers.png")
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.position = Vector2(20, 12)
	tr.size = Vector2(600, 250)
	tr.modulate.a = 0.0
	hud.add_child(tr)
	var tw := create_tween()
	tw.tween_property(tr, "modulate:a", 1.0, 0.6)
	tw.tween_interval(7.0)
	tw.tween_property(tr, "modulate:a", 0.0, 0.6)
	tw.tween_callback(tr.queue_free)


## 5-7 끝: 문은 열리지 않았다. 5-8은 부두의 뱃사공에게 가면
func _fog_after() -> void:
	flags["fog_gone"] = true
	Story5.set_step(self, "c5_end")
	_update_fog()
	_save()


## 5-8 짐 → 5-9 노을 진 배 위(그림 한 장) → 5장 끝
func boat_night() -> void:
	flags["mungge"] = true
	_update_mungge()
	player.frozen = true
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", 1.0, 0.8)
	await tw.finished
	var pic := TextureRect.new()
	pic.texture = load("res://art/bg/boat_sunset.png") if ResourceLoader.exists("res://art/bg/boat_sunset.png") else null
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	pic.size = Vector2(640, 360)
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.get_parent().add_child(pic)
	box.get_parent().move_child(pic, box.get_index())
	var tw2 := create_tween()
	tw2.tween_property(_fade, "color:a", 0.0, 0.8)
	await tw2.finished
	_after_talk = func() -> void: _chapter5_end(pic)
	box.play(scene_lines("5-9"))


func _chapter5_end(pic: Control) -> void:
	flags["c5_done"] = true
	_save()                                 # 장 끝 글자를 띄우는 동안 꺼도 장을 끝낸 기록은 남게
	flags["step"] = "c6_road"          # 6장: 뱃사공이 호수 동쪽 기슭으로 건네준다
	_end_text.text = "5장. 안개 마왕 뭉게. 끝."
	var tw := create_tween()
	tw.tween_property(_end_text, "modulate:a", 1.0, 0.8)
	tw.tween_interval(3.0)
	tw.tween_property(_end_text, "modulate:a", 0.0, 1.2)
	tw.tween_property(pic, "modulate:a", 0.0, 0.8)
	await tw.finished
	pic.queue_free()
	player.frozen = false
	_save()


# ───────────────────────────── 6장: 왕도 가는 길 ─────────────────────────────
const PILE_WRITE := 1.6       ## 종이 더미 하나를 고쳐 쓰는 데 F를 누르고 있는 시간
const FORM_WRITE := 2.4       ## 인주 양식 한 장을 쓰는 데
const PILE_TEXT := "사유 불명. 재검토 요망."
var _sign: Control            ## 6-1 대기소 표지판
var _pic6: Control            ## 6장 한 장짜리 그림(모닥불 밤·왕도·명부)
var _forms_t := 0.0           ## 인주 싸움이 시작된 뒤 흐른 시간(나나가 양식을 가져올 때까지)
var _shield_hits := 0


## 배로 호수를 건넌다(네벨 ↔ 대기소 기슭)
func ferry(to: String) -> void:
	player.frozen = true
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", 1.0, 0.8)
	await tw.finished
	var at: Vector2 = _areas[to].get("spots", {}).get("boat", _areas[to]["start"]) if to == "nebel" else _areas[to]["start"]
	load_area(to, at)
	await get_tree().process_frame
	var tw2 := create_tween()
	tw2.tween_property(_fade, "color:a", 0.0, 0.8)
	await tw2.finished
	if not box.active:
		player.frozen = false
	_save()


## 6-1: 대기소 기슭에 배가 닿는다. 표지판과 번호표
func _arrive_waitshore() -> void:
	player.frozen = true
	await _wait(0.6)
	_after_talk = func() -> void:
		items["ticket"] = 1
		Story6.set_step(self, "c6_town")
		if _sign != null and is_instance_valid(_sign):
			_sign.queue_free()
		_float_text("+번호표", player.global_position + Vector2(-30, -84), Color(1, 0.95, 0.7), "ticket")
		_save()
	box.play(scene_lines("6-1"))


## 6-2 첫머리: 언덕 너머 번호 순서대로 늘어선 천막들
func _enter_waitvil() -> void:
	flags["c6_hello"] = true
	player.frozen = true
	await _wait(0.4)
	_after_talk = func() -> void: _bubble_lines(find_block("6-2", "마을 사람들").slice(0, 3))
	box.play(find_block("6-2", ""))


## 마을의 셋이 다 끝났다: 밤이 된다
func night_village() -> void:
	if area_id == "waitvil":
		set_night(true)
	_float_text("밤이 되었다", player.global_position + Vector2(-30, -90), Color(0.8, 0.85, 1.0))


## 한 장짜리 그림을 화면 가득(대화창 뒤에) 깐다
func _cover_pic(path: String) -> Control:
	Sound.play(PIC_SOUND.get(path.get_file().get_basename(), ""))
	var pic := TextureRect.new()
	pic.texture = load(path) if ResourceLoader.exists(path) else null
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	pic.size = Vector2(640, 360)
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.get_parent().add_child(pic)
	box.get_parent().move_child(pic, box.get_index())
	return pic


func _fade_to(a: float, sec: float = 0.8) -> void:
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", a, sec)
	await tw.finished


## 6-5: 모닥불 밤(그림 한 장). 끝나면 아침, 동쪽 가도가 열린다
func bonfire_night() -> void:
	flags["bonfire"] = true
	player.frozen = true
	await _fade_to(1.0)
	_pic6 = _cover_pic("res://art/bg/bonfire_night.png")
	Sound.scene(["21_warm"])
	await _fade_to(0.0)
	_after_talk = func() -> void: _bonfire_after()
	box.play(scene_lines("6-5"))


func _bonfire_after() -> void:
	player.frozen = true
	await _fade_to(1.0)
	if _pic6 != null and is_instance_valid(_pic6):
		_pic6.queue_free()
	set_night(false)
	Sound.scene([])
	Story6.set_step(self, "c6_highway")
	await _fade_to(0.0)
	player.frozen = false
	hud.show_tip("동쪽 가도", "아침이 되었다. 마을 동쪽 문으로 나가면 왕도로 가는 가도다.")
	_save()


## 6-6: 서류 골렘을 처음 만났다. 볼펜을 꺼낸다
func _first_golem() -> void:
	flags["golem_met"] = true
	player.frozen = true
	_after_talk = func() -> void:
		flags["pen"] = true
		items["pen"] = 1
		hud.show_tip("볼펜", "서류 골렘은 쓰러뜨려도 종이 더미가 되었다가 다시 뭉친다.\n더미 옆에 서서 F를 꾹 누르면 명령서를 고쳐 쓴다. 맞으면 끊기지만 쓴 데까지는 남는다.")
		_save()
	box.play(find_block("6-6", "서류 골렘을 처음 만날 때"))


## 6-6: 언덕 위에서 왕도가 처음 보인다(그림 한 장)
func _capital_view() -> void:
	flags["capital_seen"] = true
	player.frozen = true
	await _fade_to(1.0, 0.5)
	_pic6 = _cover_pic("res://art/bg/capital_near.png")
	await _fade_to(0.0, 0.5)
	_after_talk = func() -> void: _capital_after()
	box.play(find_block("6-6", "가도에서 왕도가 처음 보일 때"))


func _capital_after() -> void:
	player.frozen = true
	await _fade_to(1.0, 0.5)
	if _pic6 != null and is_instance_valid(_pic6):
		_pic6.queue_free()
	await _fade_to(0.0, 0.5)
	player.frozen = false
	_save()


## 서류 골렘이 종이 더미가 됐다: 싸움 대상에서 빼고 고쳐 쓸 것에 넣는다
func _on_piled(m: Node2D) -> void:
	monsters.erase(m)
	if not m in _piles:
		_piles.append(m)
	if not flags.get("pen", false) and not box.active:
		_first_golem()


## 인주 싸움 중 말풍선(6-7 "싸우는 중")
func _say6(over: Node2D, key: String) -> void:
	if _battle_lines6.has(key) and not _said.has(key):
		_said[key] = true
		_bubble(over, _battle_lines6[key])


## 6-7 "싸우는 중" 토막에서 cond가 붙은 줄부터 다음 cond 줄 앞까지
func _lines6_from(cond: String) -> Array:
	var out: Array = []
	var on := false
	for l: Dictionary in find_block("6-7", "싸우는 중"):
		if l.has("cond"):
			if on:
				break
			on = l["cond"] == cond
		if on:
			out.append(l)
	return out


## 대사 한 줄을 그 사람 머리 위에(동료가 아니면 주인공 머리 위에 이름을 붙여)
func _say_line6(l: Dictionary) -> void:
	if l.get("t", "") != "say":
		return
	var who: String = l.get("who", "")
	if who == "나":
		_bubble(player, l["text"])
		return
	if who == "검문소장 인주" and boss != null and is_instance_valid(boss):
		_bubble(boss, l["text"])
		return
	for c: Node2D in party:
		if c.display_name() == who:
			_bubble(c, l["text"])
			return
	_bubble(player, "%s: %s" % [who, l["text"]])


func _say_lines6(lines: Array) -> void:
	var k := 0
	var at := area_id
	for l: Dictionary in lines:
		if l.get("t", "") != "say":
			continue
		var line: Dictionary = l
		get_tree().create_timer(0.2 + k * 2.2).timeout.connect(func() -> void:
			if area_id == at and not box.active:
				_say_line6(line))
		k += 1


## 인주가 무언가를 했다
func _on_boss6_used(what: String) -> void:
	if boss == null or not is_instance_valid(boss):
		return
	match what:
		"slam", "triple":
			if randf() < 0.5:
				_said.erase("검문소장 인주/내리찍기")
			_say6(boss, "검문소장 인주/내리찍기")
		"shield":
			_shield_hits += 1
			_said.erase("검문소장 인주/방패")
			_say6(boss, "검문소장 인주/방패")
			_float_text("공격 무효 · 서류 미비", boss.global_position + Vector2(-50, -170), Color(1, 0.7, 0.7))
		"submit1":
			_say_lines6(_lines6_from("첫째 장을 냄"))
		"submit2":
			_say_lines6(_lines6_from("둘째 장을 냄"))
		"submit3":
			_say_lines6(_lines6_from("셋째 장을 냄"))
			_float_text("방패 전면 해제!", boss.global_position + Vector2(-40, -170), Color(1, 1, 0.6))


## 나나가 문 옆 꽂이에서 빈 양식 세 장을 뽑아 온다
func _fetch_forms() -> void:
	flags["forms"] = 3
	var lead: Array = []
	for l: Dictionary in find_block("6-7", "싸우는 중"):
		if l.has("cond"):
			continue
		if l.get("t", "") == "stage":
			break
		lead.append(l)
	_say_lines6(lead)
	await _wait(0.2 + lead.size() * 2.2)
	if area_id != "checkpoint":
		return
	var rack: Vector2 = _areas["checkpoint"].get("spots", {}).get("rack", player.position)
	var nana: Node2D = null
	for c: Node2D in party:
		if c.display_name() == "나나":
			nana = c
	if nana != null:
		var back: Vector2 = nana.position
		var tw := create_tween()
		tw.tween_property(nana, "position", rack, 0.5)
		tw.tween_interval(0.3)
		tw.tween_property(nana, "position", back, 0.5)
		await tw.finished
	_float_text("나나가 빈 양식 세 장을 뽑아 왔다!", player.global_position + Vector2(-80, -96), Color(1, 0.95, 0.7))
	hud.show_tip("양식 쓰기", "F를 꾹 누르고 있으면 양식을 한 장씩 써서 낸다(멈춰 서야 써진다).\n맞으면 끊기지만 쓴 데까지는 남는다. 세 장을 다 내면 방패가 풀린다.")


## 지금 쓸 수 있는 것: {kind: "pile"|"form", target, need, text}. 없으면 빈 것
func _write_target() -> Dictionary:
	if not flags.get("pen", false):
		return {}
	var best: Node2D = null
	var bd := 52.0
	for m: Variant in _piles:
		if is_instance_valid(m) and m.state == "pile":
			var d: float = m.global_position.distance_to(player.global_position)
			if d < bd:
				bd = d
				best = m
	if best != null:
		return {"kind": "pile", "target": best, "need": PILE_WRITE, "text": PILE_TEXT}
	if area_id == "checkpoint" and boss != null and is_instance_valid(boss) and boss.kind == "injoo" \
			and int(flags.get("forms", 0)) > 0 and boss.layers > 0 and boss.state not in ["sleep", "dying", "gone"]:
		var k: int = 3 - int(flags.get("forms", 0))
		var key: String = ["나/첫째 장을 냄", "나/둘째 장을 냄", "나/셋째 장을 냄"][k]
		return {"kind": "form", "target": boss, "need": FORM_WRITE, "text": _battle_lines6.get(key, "양식 %d" % (k + 1))}
	return {}


## 6장 매 순간: 모닥불·언덕·첫 골렘·인주 양식·볼펜 쓰기
func _ch6_tick(delta: float) -> void:
	if not Story6.active(self) and not flags.get("pen", false):
		return
	var free: bool = not box.active and not _moving_area and not player.frozen
	if area_id == "waitvil" and Story.step(self) == "c6_night" and free and not flags.get("bonfire", false):
		var r: Rect2 = _areas["waitvil"].get("spots", {}).get("bonfire_rect", Rect2())
		if r.has_point(player.position):
			bonfire_night()
			return
	if area_id == "highway" and free and not flags.get("capital_seen", false):
		var h: Rect2 = _areas["highway"].get("spots", {}).get("hill", Rect2())
		if h.has_point(player.position):
			_capital_view()
			return
	if area_id == "highway" and free and not flags.get("golem_met", false):
		for m: Variant in monsters:
			if is_instance_valid(m) and m.kind == "paper" and m.global_position.distance_to(player.global_position) < 230.0:
				_first_golem()
				return
	if area_id == "checkpoint" and boss != null and is_instance_valid(boss) and boss.kind == "injoo" and boss.state not in ["sleep", "dying", "gone"]:
		_forms_t += delta
		if not flags.has("forms") and (_shield_hits >= 2 or _forms_t > 8.0):
			_fetch_forms()
	# 볼펜으로 쓰기: F를 꾹(멈춰 서서). 맞으면 끊기지만 쓴 데까지는 남는다
	var tg: Dictionary = _write_target() if free else {}
	var holding: bool = not tg.is_empty() and (Input.is_action_pressed("interact") or _test_write) and not player.moving and player.state == "free"
	player.writing = holding
	if tg.is_empty():
		_show_write("", 0.0, false)
		return
	var done: float = float(tg["target"].write_t) if tg["kind"] == "pile" else _write_t
	if holding:
		done += delta
		if not flags.get("tip_write_said", false):
			flags["tip_write_said"] = true
			_bubble_lines(find_block("6-6", "가도에서 (말풍선)").slice(0, 2))
	if tg["kind"] == "pile":
		tg["target"].write_t = done
	else:
		_write_t = done
	_show_write(tg["text"], done / float(tg["need"]), holding)
	if done >= float(tg["need"]):
		player.writing = false
		if tg["kind"] == "pile":
			_piles.erase(tg["target"])
			tg["target"].write_done()
			_float_text("반려!", tg["target"].global_position + Vector2(-14, -40), Color(0.6, 0.85, 1.0))
		else:
			_write_t = 0.0
			flags["forms"] = int(flags.get("forms", 0)) - 1
			boss.submit()
		_show_write("", 0.0, false)


var _test_write := false      ## 시험: F를 누르고 있는 것으로 친다


## 쓰는 글자를 주인공 머리 위에 한 자씩(안 쓰고 있으면 "F 꾹" 안내)
func _show_write(text: String, frac: float, holding: bool) -> void:
	if _write_label == null:
		_write_label = Util.label(10, Color(0.15, 0.15, 0.25))
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.97, 0.95, 0.88, 0.95)
		sb.set_content_margin_all(3)
		sb.border_color = Color(0.4, 0.35, 0.3)
		sb.set_border_width_all(1)
		_write_label.add_theme_stylebox_override("normal", sb)
		_write_label.z_index = 95
		add_child(_write_label)
	if text == "":
		_write_label.visible = false
		return
	_write_label.visible = true
	var n: int = int(round(clampf(frac, 0.0, 1.0) * text.length()))
	if n > 0 or holding:
		_write_label.text = text.substr(0, n) + ("|" if holding else "")
	else:
		_write_label.text = "F 꾹 · 볼펜으로 쓰기"
	_write_label.reset_size()
	_write_label.position = player.global_position + Vector2(-_write_label.size.x / 2.0, -112)


## 6-8: 검문소 안 명부(그림 한 장) → 6-9 떠나는 아침
func _ledger_hall() -> void:
	Story6.set_step(self, "c6_end")
	player.frozen = true
	await _fade_to(1.0)
	_pic6 = _cover_pic("res://art/bg/ledger_hall.png")
	await _fade_to(0.0)
	_after_talk = func() -> void: _leave_morning()
	box.play(scene_lines("6-8"))


func _leave_morning() -> void:
	player.frozen = true
	await _fade_to(1.0)
	if _pic6 != null and is_instance_valid(_pic6):
		_pic6.queue_free()
	load_area("waitvil", _areas["waitvil"].get("spots", {}).get("gate", _areas["waitvil"]["start"]))
	set_night(false)
	await get_tree().process_frame
	player.frozen = true
	await _fade_to(0.0)
	var lines: Array = []
	for l: Dictionary in scene_lines("6-9"):
		var t: String = l.get("text", "")
		if (l.get("t", "") == "stage" and t.begins_with("화면에 글자")) or (t.begins_with("6장.") and t.ends_with("끝.")):
			continue
		lines.append(l)
	_after_talk = func() -> void: _chapter6_end()
	box.play(lines)


func _chapter6_end() -> void:
	for it: String in ["lunch", "lid", "parcel"]:
		items[it] = 1
	flags["c6_done"] = true
	_save()                                 # 장 끝 글자를 띄우는 동안 꺼도 장을 끝낸 기록은 남게
	_open_ch7()
	player.frozen = true
	_end_text.text = "6장. 왕도 가는 길. 끝."
	var tw := create_tween()
	tw.tween_property(_end_text, "modulate:a", 1.0, 0.8)
	tw.tween_interval(3.0)
	tw.tween_property(_end_text, "modulate:a", 0.0, 1.2)
	await tw.finished
	player.frozen = false
	_save()


## 6장 대본의 연출 줄: 6-1 표지판 숫자판
func _on_page6(p: Dictionary) -> void:
	if p["kind"] != "stage":
		return
	var t: String = p["text"]
	if "숫자판이 달려 있다" in t:
		if _sign == null or not is_instance_valid(_sign):
			_sign = Control.new()
			_sign.set_script(load("res://ui/wait_sign.gd"))
			hud.add_child(_sign)
	elif "숫자판이 달칵 넘어간다" in t and _sign != null and is_instance_valid(_sign):
		_sign.flip()
	elif "언덕 너머에서 연기" in t and _sign != null and is_instance_valid(_sign):
		var tw := create_tween()
		tw.tween_property(_sign, "modulate:a", 0.0, 0.6)
		tw.tween_callback(_sign.queue_free)


# ───────────────────────────── 7장: 번호표 4만 번 ─────────────────────────────
var _board7: Control          ## 7-1 호명판
var _scroll7: Control         ## 7-8 계약서 두루마리
var _pic7: Control            ## 7장 한 장짜리 그림(심사과·근위대·승강기)
var _sign_t := 0.0            ## 점심시간 팻말이 선 뒤 흐른 시간
var _bound := {}              ## 묶인 동료 id -> 묶인 뒤 흐른 시간
var _battle_lines7 := {}      ## 7-6 싸우는 중 "이름/조건" -> 대사
## 창구를 하나 처리할 때마다 나오는 말풍선(7-3 "창구를 도는 중")
const COUNTER_TALK := {"3": [0, 2], "11": [2, 4], "18": [4, 6]}


## 6장이 끝난 저장으로 7장을 연다
func _open_ch7() -> void:
	flags["step"] = "c7_road"
	flags["c7_gate"] = true


## 7-1: 검문소 쇠창살 문을 지나 왕도에 들어선다
func _arrive_capital() -> void:
	flags["c7_hello"] = true
	player.frozen = true
	await _wait(0.6)
	_after_talk = func() -> void:
		_hide_board7()
		Story7.set_step(self, "c7_hall")
		hud.show_tip("전입 관리국", "광장 동쪽, 호명판이 달린 탑이 전입 관리국이다.\n문으로 들어가면 민원동이다.")
		_save()
	box.play(scene_lines("7-1"))


func _hide_board7() -> void:
	if _board7 != null and is_instance_valid(_board7):
		var tw := create_tween()
		tw.tween_property(_board7, "modulate:a", 0.0, 0.5)
		tw.tween_callback(_board7.queue_free)
	_board7 = null


## 7-2 첫머리: 끝이 안 보이는 홀과 입구 안내판
func _enter_hall() -> void:
	flags["c7_hall_in"] = true
	player.frozen = true
	await _wait(0.4)
	_after_talk = func() -> void: _save()
	box.play(find_block("7-2", ""))


## 창구 순서를 틀렸다: 바닥이 미끄러져 1번 창구 앞으로
func counter_slide() -> void:
	player.frozen = true
	await _wait(0.2)
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", 0.85, 0.35)
	await tw.finished
	var at: Vector2 = _areas["hall"].get("spots", {}).get("c1", player.position)
	player.position = at
	for c: Node2D in party:
		c.snap_to_leader()
	await _fade_to(0.0, 0.35)
	if not flags.get("c7_slid", false):
		flags["c7_slid"] = true
		_after_talk = func() -> void: _save()
		box.play(find_block("7-2", "순서를 틀렸을 때"))
	else:
		_float_text("1번 창구로 돌아왔다", player.global_position + Vector2(-50, -84), Color(0.85, 0.85, 1.0))
		player.frozen = false


## 창구 하나를 처리했다: 도장 소리와 다음 창구 안내
func counter_done(n: String) -> void:
	flags["c7_q"] = int(flags.get("c7_q", 0)) + 1
	_shake(2.0)
	_float_text("쿵! %s번 처리" % n, player.global_position + Vector2(-40, -90), Color(1, 0.75, 0.6))
	if COUNTER_TALK.has(n):
		var r: Array = COUNTER_TALK[n]
		_say_lines6(find_block("7-3", "창구를 도는 중").slice(r[0], r[1]))
	refresh_cast()
	_save()


## 민원동 창구 머리 위의 번호판과 팻말("부재중"·"점심시간"·"폐쇄"·"처리")
func _counter_signs() -> void:
	var k := Story7.q(self)
	for n: Node2D in npcs:
		if not String(n.who).ends_with("번 창구"):
			continue
		var num: String = String(n.who).trim_suffix("번 창구")
		# 직원은 창구 창 뒤에 앉아 있고, 말은 통로(기둥 옆)에서 건다
		n.set_meta("talk_at", Vector2(566 if n.position.x < 960 else 1354, n.position.y + 12))
		var tag := "부재중"
		var col := Color(0.55, 0.5, 0.45)
		if num in Story7.CLOSED:
			tag = "폐쇄"
			col = Color(0.5, 0.3, 0.3)
		elif Story7.ORDER.find(num) >= 0 and Story7.ORDER.find(num) < k:
			tag = "처리"
			col = Color(0.25, 0.5, 0.3)
		elif num == "18" and not flags.get("c7_sign18", false):
			tag = "점심시간"
			col = Color(0.6, 0.45, 0.2)
		elif num == "1":
			tag = "접수"
			col = Color(0.3, 0.4, 0.6)
		var l := Util.label(9, Color(1, 1, 0.95))
		l.text = "%s · %s" % [num, tag]
		var sb := StyleBoxFlat.new()
		sb.bg_color = col
		sb.set_corner_radius_all(2)
		sb.set_content_margin_all(1)
		sb.content_margin_left = 3
		sb.content_margin_right = 3
		l.add_theme_stylebox_override("normal", sb)
		l.z_index = 60
		n.add_child(l)
		l.position = Vector2(-l.get_minimum_size().x / 2.0, -70)


## 7-3: 왼쪽 벽의 규정집을 끝까지 읽는다 → 사유서
func _read_rules() -> void:
	flags["c7_reason"] = true
	player.frozen = true
	_after_talk = func() -> void:
		items["reason"] = 1
		_float_text("+사유서", player.global_position + Vector2(-30, -84), Color(1, 0.95, 0.7), "reason")
		refresh_cast()
		_save()
	box.play(find_block("7-3", ""))


## 7-4 용사 자격 심사과 → 7-5 냄비 투구(그림 한 장)
func _exam_room() -> void:
	flags["c7_exam_seen"] = true
	player.frozen = true
	_after_talk = func() -> void: _pot_helmet()
	box.play(scene_lines("7-4"))


func _pot_helmet() -> void:
	player.frozen = true
	await _fade_to(1.0)
	_pic7 = _cover_pic("res://art/bg/exam_room.png")
	await _fade_to(0.0)
	_after_talk = func() -> void:
		player.frozen = true
		await _fade_to(1.0)
		if _pic7 != null and is_instance_valid(_pic7):
			_pic7.queue_free()
		items["files"] = 1
		Story7.set_step(self, "c7_boss")
		await _fade_to(0.0)
		player.frozen = false
		hud.show_tip("승강기 앞", "철수가 서류 아홉 권을 끌어안았다.\n홀 끝, 승강기 앞 높은 책상으로 가자.")
		_save()
	box.play(scene_lines("7-5"))


## 7-6 "싸우는 중" 토막에서 cond가 붙은 줄부터 다음 cond 줄 앞까지
func _lines7_from(cond: String) -> Array:
	var out: Array = []
	var on := false
	for l: Dictionary in find_block("7-6", "싸우는 중"):
		if l.has("cond"):
			if on:
				break
			on = l["cond"] == cond
		if on:
			out.append(l)
	return out


func _say_line7(l: Dictionary) -> void:
	if l.get("t", "") != "say":
		return
	if l.get("who", "") == "창구 대리 스테이플" and boss != null and is_instance_valid(boss):
		_bubble(boss, l["text"])
		return
	_say_line6(l)


func _say_lines7(lines: Array) -> void:
	var k := 0
	var at := area_id
	for l: Dictionary in lines:
		if l.get("t", "") != "say":
			continue
		var line: Dictionary = l
		get_tree().create_timer(0.2 + k * 2.2).timeout.connect(func() -> void:
			if area_id == at and not box.active:
				_say_line7(line))
		k += 1


func _party_has(id: String) -> Node2D:
	for c: Node2D in party:
		if c.id == id:
			return c
	return null


## 스테이플이 무언가를 했다
func _on_boss7_used(what: String) -> void:
	if boss == null or not is_instance_valid(boss):
		return
	match what:
		"paper":
			if not _said.has("7/paper"):
				_said["7/paper"] = true
				_say_lines7(_lines7_from("서류 더미를 쏨").slice(0, 1))
		"absorb":
			_float_text("추가 서류 접수 · 체력 +150", boss.global_position + Vector2(-70, -170), Color(1, 0.8, 0.6))
		"bind":
			_bind_one()
		"sign":
			_sign_t = 0.0
			_say_lines7(_lines7_from("점심시간 팻말을 세움"))
			if not flags.get("tip_lunch", false):
				flags["tip_lunch"] = true
				hud.show_tip("점심시간 팻말", "팻말이 서 있는 동안은 공격이 안 들어간다.\n돌쇠가 같이 싸우면 방패로 넘어뜨린다. 아니면 팻말을 여러 번 치자.")
		"blocked":
			_float_text("공격 무효 · 점심시간", boss.global_position + Vector2(-50, -170), Color(1, 0.9, 0.6))
		"flip":
			_float_text("팻말이 넘어갔다!", boss.global_position + Vector2(-40, -170), Color(1, 1, 0.6))


## 묶음 처리: 동료 하나(봉구가 같이 싸우면 봉구)를 종이 끈으로 묶는다
func _bind_one() -> void:
	var c: Node2D = _party_has("bonggu")
	if c == null or _bound.has(c.id):
		var free: Array = party.filter(func(p: Node2D) -> bool: return not _bound.has(p.id))
		if free.is_empty():
			return
		c = free[randi() % free.size()]
	_bound[c.id] = 0.0
	c.set_process(false)
	c.modulate = Color(1.0, 0.95, 0.8)
	_ring_fx(c.global_position, 30.0, Color(1, 1, 0.95))
	_float_text("묶음 처리!", c.global_position + Vector2(-30, -70), Color(1, 0.95, 0.85))
	var lines: Array = _lines7_from("묶기")
	if c.id != "bonggu":
		lines = lines.slice(0, 1)
	_say_lines7(lines)


func _unbind(id: String) -> void:
	_bound.erase(id)
	for c: Node2D in crew:
		if c.id == id:
			c.modulate = Color.WHITE
			c.set_process(c in party)
			_float_text("풀렸다!", c.global_position + Vector2(-20, -70), Color(0.8, 1.0, 0.8))
			if id == "bonggu" and not _said.has("7/bong_free"):
				_said["7/bong_free"] = true
				get_tree().create_timer(1.2).timeout.connect(func() -> void: _say_lines7(_lines7_from("풀려나 맞힘")))


## 7장 매 순간: 규정집·심사과·스테이플(팻말, 묶임)
func _ch7_tick(delta: float) -> void:
	if not Story7.active(self):
		return
	var free: bool = not box.active and not _moving_area and not player.frozen
	var sp: Dictionary = _areas.get(area_id, {}).get("spots", {})
	if area_id == "hall" and free and flags.get("c7_loop", false) and not flags.get("c7_reason", false):
		if (sp.get("rules_rect", Rect2()) as Rect2).has_point(player.position):
			_read_rules()
			return
	if area_id == "hall" and free and Story.step(self) == "c7_exam" and not flags.get("c7_exam_seen", false):
		if (sp.get("exam_rect", Rect2()) as Rect2).has_point(player.position):
			_exam_room()
			return
	# 묶인 동료: 나나가 같이 싸우면 2초 만에 풀어 준다. 아니면 6초 뒤 스스로 푼다
	for id: String in _bound.keys():
		_bound[id] = float(_bound[id]) + delta
		var nana: Node2D = _party_has("nana")
		if nana != null and float(_bound[id]) > 2.0:
			if not _said.has("7/untie"):
				_said["7/untie"] = true
				_say_lines7(_lines7_from("끈을 풂"))
			_unbind(id)
		elif float(_bound[id]) > 6.0:
			_unbind(id)
	if area_id == "hall" and boss != null and is_instance_valid(boss) and boss.kind == "staple" and boss.sign_up:
		_sign_t += delta
		var dol: Node2D = _party_has("dolsoe")
		if dol != null and _sign_t > 2.5:
			_sign_t = -99.0
			var back: Vector2 = dol.position
			var tw := create_tween()
			tw.tween_property(dol, "position", boss.position + Vector2(-60, 30), 0.35)
			tw.tween_callback(func() -> void:
				if boss != null and is_instance_valid(boss):
					boss.flip_sign()
					_say_lines7(_lines7_from("방패로 팻말을 침")))
			tw.tween_property(dol, "position", back, 0.35)


## 7-7: 근위대가 들어온다(무릎 꿇는 그림) → 7-8 계약 → 7-9 열쇠
func _guards_arrive() -> void:
	flags["c7_guards"] = true
	player.frozen = true                    # 장면 시작: 등장인물 갱신이 장면 도중 저장을 하지 않게 먼저 묶는다
	for id: String in _bound.keys():
		_unbind(id)
	refresh_cast()
	await _wait(0.6)
	_after_talk = func() -> void: _contract()
	box.play(scene_lines("7-7"))


func _contract() -> void:
	player.frozen = true
	if _pic7 != null and is_instance_valid(_pic7):
		_pic7.queue_free()
	_after_talk = func() -> void: _key_scene()
	box.play(scene_lines("7-8"))


func _key_scene() -> void:
	player.frozen = true
	if _scroll7 != null and is_instance_valid(_scroll7):
		var tw := create_tween()
		tw.tween_property(_scroll7, "modulate:a", 0.0, 0.5)
		tw.tween_callback(_scroll7.queue_free)
	_scroll7 = null
	var lines: Array = []
	for l: Dictionary in scene_lines("7-9"):
		var t: String = l.get("text", "")
		if (l.get("t", "") == "stage" and t.begins_with("화면에 글자")) or (t.begins_with("7장.") and t.ends_with("끝.")):
			continue
		lines.append(l)
	_after_talk = func() -> void: _chapter7_end()
	box.play(lines)


## 루루가 일행을 떠난다(7-9). 같이 싸우는 자리가 비면 쉬던 동료가 들어온다
func _lulu_leaves() -> void:
	flags["lulu"] = false
	flags["lulu_left"] = true
	var b: Array = _bench()
	b.erase("lulu")
	while _joined().size() - b.size() < 3 and not b.is_empty():
		b.pop_front()
	flags["bench"] = b
	refresh_cast()


func _chapter7_end() -> void:
	for it: String in ["flag", "liftkey"]:
		items[it] = 1
	flags["c7_done"] = true
	flags["c7_guards"] = false
	Story7.set_step(self, "c7_end")
	_save()                                 # 장 끝 글자를 띄우는 동안 꺼도 장을 끝낸 기록은 남게
	player.frozen = true
	_end_text.text = "7장. 번호표 4만 번. 끝."
	var tw := create_tween()
	tw.tween_property(_end_text, "modulate:a", 1.0, 0.8)
	tw.tween_interval(3.0)
	tw.tween_property(_end_text, "modulate:a", 0.0, 1.2)
	await tw.finished
	await _fade_to(1.0, 0.6)
	if _pic7 != null and is_instance_valid(_pic7):
		_pic7.queue_free()
	await _fade_to(0.0, 0.6)
	player.frozen = false
	_save()
	if not _test:
		_go_archive()


## 7장 대본의 연출 줄: 호명판, 근위대, 두루마리, 루루가 떠남, 승강기
func _on_page7(p: Dictionary) -> void:
	var t: String = p["text"]
	if p["kind"] != "stage":
		if _scroll7 != null and is_instance_valid(_scroll7) and p["who"] == "" and t.trim_prefix("\"").begins_with("제") and "조." in t:
			_scroll7.add(t)
		return
	if "커다란 판에 숫자 하나" in t:
		if _board7 == null or not is_instance_valid(_board7):
			_board7 = Control.new()
			_board7.set_script(load("res://ui/call_board.gd"))
			hud.add_child(_board7)
	elif "놋쇠 명판" in t and _board7 != null and is_instance_valid(_board7):
		_board7.plaque()
	elif "탑 꼭대기를 올려다본다" in t:
		_hide_board7()
	elif "한쪽 무릎을 꿇는다" in t and ResourceLoader.exists("res://art/bg/guards_kneel.png"):
		_pic7 = _cover_pic("res://art/bg/guards_kneel.png")
	elif "루루가 머리띠에 손을 올린다" in t and _pic7 != null and is_instance_valid(_pic7):
		_pic7.queue_free()
	elif "두루마리를 꺼내 펼친다" in t:
		if _papers != null and is_instance_valid(_papers):
			_papers.queue_free()       # 7-7에서 꺼낸 공문 다섯 장은 계약서가 펼쳐지면 치운다
		_scroll7 = Control.new()
		_scroll7.set_script(load("res://ui/contract_scroll.gd"))
		hud.add_child(_scroll7)
	elif "주인공이 계약서를 다시 읽는다" in t and _scroll7 != null and is_instance_valid(_scroll7):
		var tw := create_tween()
		tw.tween_property(_scroll7, "modulate:a", 0.0, 0.5)
		tw.tween_callback(_scroll7.queue_free)
		_scroll7 = null
	elif "루루가 근위대 사이로 걸어간다" in t:
		_lulu_leaves()
	elif "문이 닫힌다" in t:
		flags["c7_guards"] = false
		refresh_cast()
	elif "승강기가 내려간다" in t:
		_pic7 = _cover_pic("res://art/bg/elevator_down.png")


# ------------------------------------------------------------------ 8장: 국장
var _dark: ColorRect                ## 문서고의 어둠(꾸벅의 불빛만)
var _pic8: Control                  ## 8장 한 장 그림(국장실, 봉투, 풀밭)
var _form8: Control                 ## 8-2 신청서·8-8 인정서
var _chief: Node2D                  ## 8-7 둥근 방의 국장
var _mist8: ColorRect               ## 8-7 뭉게의 안개
var _arch_t := 0.0                  ## 문서고에 들어와 걸은 시간(말풍선)
var _arch_said := 0
var _chat8: Array = []              ## 8-6 단체방에 열린 줄
var _chat8_seen: Array = []
const CREW8 := ["chulsu", "bonggu", "minari", "nana", "dolsoe", "kkubeok"]


## 8장의 도장 소리: 국장 머리 위(없으면 주인공 위)에 "쿵" 글자가 튄다
func _thud8() -> void:
	var at: Vector2 = _chief.global_position + Vector2(-8, -110) if _chief != null and is_instance_valid(_chief) else player.global_position + Vector2(-8, -100)
	_float_text("쿵", at, Color(1, 0.85, 0.7))


## 7장 끝: 승강기가 문서고까지 내려간다
func _open_ch8() -> void:
	flags["step"] = "c8_archive"
	flags["c8_lift"] = true


func _go_archive() -> void:
	_open_ch8()
	await _fade_to(1.0, 0.5)
	load_area("archive")
	await _fade_to(0.0, 0.8)


## 8-1 첫머리: 승강기가 멈추고 꾸벅이 불을 켠다
func _enter_archive() -> void:
	flags["c8_in"] = true
	player.frozen = true
	await _wait(0.5)
	_after_talk = func() -> void:
		hud.show_tip("문서고", "종이 골짜기를 따라 내려가자.\n좀벌레는 종이만 먹는다. 싸울 것은 없다.")
		_save()
	box.play(find_block("8-1", ""))


## 문서고 어둠 덮개: 8장 동안 문서고에서 켠다
func _update_dark() -> void:
	var on: bool = area_id == "archive"
	if _dark == null:
		_dark = ColorRect.new()
		_dark.size = Vector2(640, 360)
		_dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var mat := ShaderMaterial.new()
		mat.shader = load("res://world/dark.gdshader")
		_dark.material = mat
		var ui: Node = box.get_parent()
		ui.add_child(_dark)
		ui.move_child(_dark, 0)
	_dark.visible = on


func _dark_follow() -> void:
	if _dark != null and _dark.visible:
		var p: Vector2 = player.get_global_transform_with_canvas().origin
		(_dark.material as ShaderMaterial).set_shader_parameter("hole", p + Vector2(0, -20))


func _ch8_tick(delta: float) -> void:
	_dark_follow()
	if area_id != "archive" or box.active or _moving_area or player.frozen:
		return
	var s := Story.step(self)
	# 내려가는 길: 드물게 말풍선
	_arch_t += delta
	var talk: Array = find_block("8-1", "내려가는 길")
	var says: Array = talk.filter(func(l: Dictionary) -> bool: return l["t"] == "say")
	var when := [14.0, 34.0, 56.0]
	var groups := [[0], [1], [2, 3, 4]]
	if _arch_said < when.size() and _arch_t > when[_arch_said]:
		var ls: Array = []
		for k: int in groups[_arch_said]:
			if k < says.size():
				ls.append(says[k])
		_bubble_lines(ls)
		_arch_said += 1
	# 좀벌레를 처음 보면
	if not flags.get("c8_bug", false):
		for m: Variant in monsters:
			if is_instance_valid(m) and m.kind == "silver" and m.position.distance_to(player.position) < 170.0:
				flags["c8_bug"] = true
				_bubble_lines(find_block("8-1", "서류 좀"))
				break
	# 가운데 서가: 8-2
	if s == "c8_archive":
		var r: Rect2 = _areas["archive"]["spots"]["shelf_rect"]
		if r.has_point(player.position):
			_forms_scene()


## 8-2: 소환 신청 원본 서가
func _forms_scene() -> void:
	player.frozen = true
	_after_talk = func() -> void:
		_hide_form8()
		items["anyone"] = 1
		items["mform"] = 1
		flags["c8_forms"] = true
		Story8.set_step(self, "c8_office")
		hud.show_tip("골짜기의 끝", "오른쪽 아래, 문패 없는 문.\n문틈으로 쿵, 쿵 소리가 샌다.")
		_save()
	box.play(scene_lines("8-2"))


func _show_form8(title: String, style: String) -> void:
	_hide_form8()
	_form8 = Control.new()
	_form8.set_script(load("res://ui/form_sheet.gd"))
	_form8.title = title
	_form8.style = style
	# 한 장 그림(_cover_pic) 위, 대화창 아래에 둔다(hud에 두면 그림에 가려진다)
	var ui: Node = box.get_parent()
	ui.add_child(_form8)
	ui.move_child(_form8, box.get_index())


func _hide_form8() -> void:
	if _form8 != null and is_instance_valid(_form8):
		var f := _form8
		var tw := create_tween()
		tw.tween_property(f, "modulate:a", 0.0, 0.4)
		tw.tween_callback(f.queue_free)
	_form8 = null


## 8-3 ~ 8-7 첫머리: 국장실(작은 방 그림)에서 이야기, "방이 넓어진다"부터 둥근 방
func _office_scene() -> void:
	flags["c8_met"] = true
	player.frozen = true
	player.position = _areas["office"]["spots"]["chair"]
	player.facing = 3
	for c: Node2D in party:
		c.snap_to_leader()
	_pic8 = _cover_pic("res://art/bg/director_room.png")
	await _wait(0.4)
	var lines: Array = []
	for sc: String in ["8-3", "8-4", "8-5", "8-6"]:
		for l: Dictionary in scene_lines(sc):
			# 대본의 "부장 (단체방):" 줄은 변환기가 조건 줄로 읽었다. 단체방 글로 보이게 되돌린다
			if l.get("cond", "") == "단체방":
				lines.append({"t": "say", "who": "부장 (단체방)", "text": l["text"]})
			else:
				lines.append(l)
	lines.append_array(find_block("8-7", ""))
	_after_talk = func() -> void: _reject_fight()
	box.play(lines)


## 8-7: 둥근 방이 된 국장실. 국장이 서서 한 명씩 반려한다
func _arena8() -> void:
	if _pic8 != null and is_instance_valid(_pic8):
		_pic8.queue_free()
	_pic8 = null
	hud.show_phone({})
	# 쉬던 동료까지 모두 나와 주인공 둘레에 선다
	flags["bench8"] = _bench().duplicate()
	flags["bench"] = []
	refresh_cast(false)
	var spots := [Vector2(-80, -10), Vector2(80, -10), Vector2(-150, 10), Vector2(150, 10), Vector2(-220, 30), Vector2(220, 30)]
	var k := 0
	for c: Node2D in party:
		c.position = player.position + spots[k % spots.size()]
		c.set_process(false)
		c.modulate = Color(1, 1, 1, 1)
		k += 1
	if _chief == null or not is_instance_valid(_chief):
		_chief = Chief.new()
		_actors.add_child(_chief)
	_chief.position = _areas["office"]["spots"]["desk"] + Vector2(150, 70)      # 책상 오른쪽 옆에 일어선다
	_chief.pose(0, 0)
	_cam_base = Vector2(0, -60)           # 책상 뒤에 선 국장과 일행이 한 화면에 들게
	_cam.offset = _cam_base
	_shake(4.0)
	_thud8()


func _reject_fight() -> void:
	_after_talk = func() -> void: _condition_scene()
	box.play(find_block("8-7", "싸움"))


## 붉은 도장 자국을 그 자리에 남기고 그 동료를 빛으로 지운다
func _vanish(id: String) -> void:
	var c: Node2D = null
	for m: Node2D in party:
		if m.id == id:
			c = m
	_chief.pose(2, 2)
	get_tree().create_timer(0.6).timeout.connect(func() -> void:
		if _chief != null and is_instance_valid(_chief):
			_chief.pose(0, 0))
	_thud8()
	_shake(3.0)
	if c == null:
		return
	var mark := StampMark.new()
	mark.position = c.position
	_actors.add_child(mark)
	var tw := create_tween()
	tw.tween_property(c, "modulate", Color(1.6, 0.6, 0.5, 1.0), 0.25)
	tw.tween_property(c, "modulate", Color(1, 1, 1, 0.0), 0.6)
	tw.tween_callback(func() -> void: c.visible = false)


## 8-8: 용사 자격 인정서. "반려"와 함께 화면이 희어진다
func _condition_scene() -> void:
	_after_talk = func() -> void: _meadow8()
	box.play(scene_lines("8-8"))


## 8-9: 엘름 평원 풀밭에 혼자. 일행·검·뭉게가 없다
func _meadow8() -> void:
	var tw := create_tween()
	tw.tween_property(_fade, "color", Color(1, 1, 1, 1), 0.8)
	await tw.finished
	_hide_form8()
	if _chief != null and is_instance_valid(_chief):
		_chief.queue_free()
	_chief = null
	_cam_base = Vector2.ZERO
	_cam.offset = Vector2.ZERO
	if _mist8 != null and is_instance_valid(_mist8):
		_mist8.queue_free()
	# 동료는 저마다 처음 만난 곳으로 돌려보내졌다(9장에서 다시 찾는다)
	flags["gone8"] = CREW8.filter(func(id: String) -> bool: return flags.get(id, false))
	for id: String in CREW8:
		flags[id] = false
	flags["bench"] = []
	for c: Node2D in crew:
		c.modulate = Color(1, 1, 1, 1)
	flags["mungge"] = false
	flags["no_sword"] = true
	items.erase("receipt")
	Story8.set_step(self, "c8_end")
	load_area("west")
	player.position = Vector2(560, 540)     # 1-2에서 처음 깨어난 그 풀밭
	player.facing = 0
	_cam.reset_smoothing()
	player.frozen = true
	_pic8 = _cover_pic("res://art/bg/meadow_alone.png")
	await _wait(0.3)
	var tw2 := create_tween()
	tw2.tween_property(_fade, "color", Color(1, 1, 1, 0), 1.6)
	await tw2.finished
	_fade.color = Color(0, 0, 0, 0)
	var lines: Array = scene_lines("8-9")
	lines = lines.filter(func(l: Dictionary) -> bool: return not (l.get("who", "") == "" and l["t"] == "say" and ("8장. 국장. 끝" in String(l["text"]) or "2막 끝" in String(l["text"]))))
	_after_talk = func() -> void: _chapter8_end()
	box.play(lines)


## 8-9 도중의 저장을 불러왔을 때: 풀밭에서 8-9를 다시(동료 명단 gone8은 있으면 그대로)
func _meadow8_resume() -> void:
	player.frozen = true
	if not flags.has("gone8") or (flags["gone8"] as Array).is_empty():
		var g: Array = CREW8.filter(func(id: String) -> bool: return flags.get(id, false))
		if not g.is_empty():
			flags["gone8"] = g
	for id: String in CREW8:
		flags[id] = false
	flags["bench"] = []
	flags["mungge"] = false
	flags["no_sword"] = true
	refresh_cast(false)
	_pic8 = _cover_pic("res://art/bg/meadow_alone.png")
	var lines: Array = scene_lines("8-9")
	lines = lines.filter(func(l: Dictionary) -> bool: return not (l.get("who", "") == "" and l["t"] == "say" and ("8장. 국장. 끝" in String(l["text"]) or "2막 끝" in String(l["text"]))))
	_after_talk = func() -> void: _chapter8_end()
	box.play(lines)


func _chapter8_end() -> void:
	flags["c8_done"] = true
	_save()                                 # 장 끝 글자를 띄우는 동안 꺼도 장을 끝낸 기록은 남게
	Sound.scene(["20_sad"])
	player.frozen = true
	_end_text.text = "8장. 국장. 끝.\n2막 끝. 일행 없음. 검 없음."
	var tw := create_tween()
	tw.tween_property(_end_text, "modulate:a", 1.0, 1.0)
	tw.tween_interval(3.5)
	tw.tween_property(_end_text, "modulate:a", 0.0, 1.4)
	await tw.finished
	await _fade_to(1.0, 0.8)
	if _pic8 != null and is_instance_valid(_pic8):
		_pic8.queue_free()
	_pic8 = null
	await _fade_to(0.0, 0.8)
	player.frozen = false
	_save()
	if not _test:
		_start_ch9()


# ------------------------------------------------------------------ 9장: 혼자 남은 회사원
const INN9_DOOR := Vector2(540, 530)     ## 엘름하임 여관 「꿀잠」 문 앞
var _pic9: Control                       ## 9장 한 장 그림(여관 방, 우물가, 거울 앞)
var _road9 := false                      ## 9-5 "길 위에서" 말풍선을 아직 안 했다
var _ch9_pending := false                ## 8장을 끝낸 저장을 불러왔다 → 9-1부터


## 8장 끝 → 9-1. 여관 방에서 사흘
func _start_ch9() -> void:
	player.frozen = true
	await _fade_to(1.0, 0.8)
	flags["step"] = "c9_inn"
	flags["mungge"] = false
	_update_mungge()
	Shop.gear(self)["armor"] = "suit"     # 갑옷은 방 구석에 벗어 두었다
	Shop.apply(self)
	set_night(false)
	load_area("town")
	player.position = INN9_DOOR
	player.facing = 2
	_cam.reset_smoothing()
	player.frozen = true
	_pic9 = _cover_pic("res://art/bg/inn_lying.png")
	await _fade_to(0.0, 1.2)
	_after_talk = func() -> void: _inn9_out()
	box.play(scene_lines("9-1"))


## 9-1 끝 → 9-2: 여관을 나선다. 뒤따르는 사람이 없다
func _inn9_out() -> void:
	player.frozen = true
	await _fade_to(1.0, 0.6)
	_drop_pic9()
	Story9.set_step(self, "c9_town")
	player.position = INN9_DOOR
	player.facing = 2
	_cam.reset_smoothing()
	await _fade_to(0.0, 0.8)
	player.frozen = true
	box.play(find_block("9-2", ""))


func _drop_papers9() -> void:
	if _papers != null and is_instance_valid(_papers):
		_papers.queue_free()         # 9-3에서 무릎에 꺼내 놓은 공문 다섯 장
	_papers = null


func _drop_pic9() -> void:
	if _pic9 != null and is_instance_valid(_pic9):
		_pic9.queue_free()
	_pic9 = null


func _set_pic9(path: String) -> void:
	if _pic9 != null and is_instance_valid(_pic9) and ResourceLoader.exists(path):
		(_pic9 as TextureRect).texture = load(path)


## 9-2에서 한 사람을 만났다(story9.talk의 then)
func town9_met(who: String) -> void:
	flags["t9_" + who] = true
	if who == "꼬마 동동":
		_give_wood_sword()
	var met: int = Story9.TOWN.keys().filter(func(k: String) -> bool: return flags.get("t9_" + k, false)).size()
	if met == 2 and not flags.get("t9_walk", false):
		flags["t9_walk"] = true
		_bubble_lines(find_block("9-2", "마을을 도는 중"))
	if met >= Story9.TOWN.size():
		Story9.set_step(self, "c9_well")
		_float_text("해가 진다", player.global_position + Vector2(-24, -90), Color(1.0, 0.8, 0.6))
	_save()


## 9-2: 동동의 나무 검. 다시 칼을 든다(공격은 낮다)
func _give_wood_sword() -> void:
	flags["no_sword"] = false
	flags["wood_sword"] = true
	var own: Array = Shop.owned(self)
	if not "woodsword" in own:
		own.append("woodsword")
	Shop.gear(self)["weapon"] = "woodsword"
	Shop.apply(self)
	player.armed = _areas[area_id]["armed"]
	_float_text("나무 검 \"동동 꺼\"를 빌렸다", player.global_position + Vector2(-60, -96), Color(1, 0.95, 0.6), "woodsword")


## 촌장(9-3)·광장(9-7)처럼 그림과 함께 시작하는 이야기
func _event9(ev: String) -> void:
	match ev:
		"well": _well9()
		"plaza": _plaza9()


## 9-3: 저녁 우물가. 곡식 장부 뒷장에 연명 민원서를 시작한다
func _well9() -> void:
	player.frozen = true
	await _fade_to(1.0, 0.6)
	_pic9 = _cover_pic("res://art/bg/well_dusk.png")
	Sound.scene(["21_warm"])
	await _fade_to(0.0, 0.8)
	_after_talk = func() -> void: _well9_after()
	box.play(scene_lines("9-3"))


func _well9_after() -> void:
	player.frozen = true
	await _fade_to(1.0, 0.6)
	_hide_form8()
	_drop_papers9()
	_drop_pic9()
	Sound.scene([])
	items["ledger"] = 1
	Story9.set_step(self, "c9_chulsu")
	await _fade_to(0.0, 0.8)
	player.frozen = false
	_float_text("다음 날 새벽", player.global_position + Vector2(-30, -90), Color(0.85, 0.9, 1.0))


## 9-4·9-6: 동료가 돌아온다. 같이 싸우는 사람이 셋을 넘으면 맨 뒤가 쉰다
func rejoin9(id: String) -> void:
	flags[id] = true
	var bk: Array = _bench().filter(func(x: String) -> bool: return x != id)
	var fs: Array = _joined().filter(func(c: Node2D) -> bool: return not c.id in bk and c.id != id)
	if fs.size() >= 3:
		bk.append(fs[fs.size() - 1].id)
	flags["bench"] = bk
	if id == "kkubeok":
		flags["mungge"] = true
		_update_mungge()
	refresh_cast()
	_place_props9()
	match id:
		"chulsu":
			# 9-5: 손도장을 찍어 둔 마을 이동석으로 오간다
			for k: String in STONES:
				flags[STONES[k]] = true
			Story9.set_step(self, "c9_gather")
			_road9 = true
			_add_petition9(0)
			hud.show_tip("흩어진 동료 찾기", "봉구·미나리·나나·돌쇠는 차례가 자유입니다. 넷을 찾으면 네벨 나루터로.\n모렐 마을부터는 이동석으로 손도장 찍은 마을을 오갈 수 있습니다.")
		"kkubeok":
			Story9.set_step(self, "c9_plaza")
			hud.show_tip("다 모였다", "여섯 동료와 뭉게가 모였습니다.\n엘름하임 광장으로 돌아가 촌장을 만나세요.")
		_:
			var gift: String = {"nana": "coin9", "dolsoe": "kkongi", "minari": "mbottle"}.get(id, "")
			if gift != "":
				items[gift] = 1
				_float_text("%s 받았다" % Quests.NAMES[gift], player.global_position + Vector2(-40, -96), Color(1, 0.95, 0.6), gift)
			if Story9.found(self) >= Story9.CREW.size():
				hud.show_tip("넷을 찾았다", "남은 건 꾸벅과 뭉게. 네벨 나루터 부두로.")
	_save()


## 9-6 소품: 봉구의 과녁과 그루터기 책상, 미나리의 보자기 노점
var _props9: Array = []


func _place_props9() -> void:
	for p: Variant in _props9:
		if is_instance_valid(p):
			p.queue_free()
	_props9.clear()
	if Story9.step(self) != "c9_gather":
		return
	if area_id == "north" and not flags.get("bonggu", false):
		_prop9("target9", Vector2(1100, 880))
		_prop9("stump9", Vector2(930, 915))
	if area_id == "morel" and not flags.get("minari", false):
		var at: Vector2 = _areas["morel"].get("spots", {}).get("minari", Vector2(268, 500))
		_prop9("stall9", at + Vector2(-6, 52))


func _prop9(name: String, at: Vector2) -> void:
	var path := "res://art/prop/%s.png" % name
	if not ResourceLoader.exists(path):
		return
	var sp := Sprite2D.new()
	sp.texture = load(path)
	sp.centered = false
	sp.offset = Vector2(-sp.texture.get_width() / 2.0, -sp.texture.get_height() + 6)
	sp.position = at
	_actors.add_child(sp)
	_props9.append(sp)


## 9-5: 마을을 지날 때 연명 민원서에 한 줄씩 쌓인다
func _petition9_enter() -> void:
	if not Story9.step(self) in ["c9_gather", "c9_plaza"]:
		return
	for i in Story9.PETITION_AREA.size():
		if Story9.PETITION_AREA[i] == area_id and not i in Story9.petition(self):
			_add_petition9(i)
			return                               # 나루터처럼 두 줄이면 _pet9_tip이 이어서 쌓는다


func _add_petition9(i: int) -> void:
	var pet: Array = Story9.petition(self).duplicate()
	if i in pet:
		return
	pet.append(i)
	flags["pet9"] = pet
	var ls: Array = find_block("9-5", "연명 민원서")
	var text: String = ls[i]["text"] if i < ls.size() else ""
	get_tree().create_timer(1.4).timeout.connect(_pet9_tip.bind(pet.size(), text))


func _pet9_tip(n: int, text: String) -> void:
	hud.show_tip("연명 민원서 %d / %d" % [n, Story9.PETITION_AREA.size()], text)
	# 같은 구역에 줄이 더 있으면(나루터) 조금 뒤 이어서 쌓는다
	for j in Story9.PETITION_AREA.size():
		if Story9.PETITION_AREA[j] == area_id and not j in Story9.petition(self):
			get_tree().create_timer(2.6).timeout.connect(_add_petition9.bind(j))
			return


## 9-5 "길 위에서": 철수와 둘이 걷는 첫 들판
func _road9_enter() -> void:
	if not _road9 or area_id == "town" or not flags.get("chulsu", false):
		return
	_road9 = false
	get_tree().create_timer(1.0).timeout.connect(func() -> void: _bubble_lines(find_block("9-5", "길 위에서")))


## 9-7: 광장. 연명 민원서를 펴 놓자 땅이 울린다
func _plaza9() -> void:
	player.frozen = true
	await _fade_to(1.0, 0.6)
	set_night(false)
	player.position = Vector2(960, 560)
	player.facing = 6
	_cam.reset_smoothing()
	for c: Node2D in party:
		c.snap_to_leader()
	await _fade_to(0.0, 0.8)
	_after_talk = func() -> void: _tie9()
	box.play(scene_lines("9-7"))


## 9-8: 밤. 여관 방, 거울 앞 넥타이
func _tie9() -> void:
	player.frozen = true
	await _fade_to(1.0, 0.8)
	_hide_form8()
	_drop_papers9()
	Story9.set_step(self, "c9_end")
	_pic9 = _cover_pic("res://art/bg/tie_mirror.png")
	await _fade_to(0.0, 1.0)
	var lines: Array = scene_lines("9-8").filter(func(l: Dictionary) -> bool: return not ("혼자 남은 회사원. 끝" in String(l.get("text", ""))))
	_after_talk = func() -> void: _chapter9_end()
	box.play(lines)


## 9-8 "문을 연다": 계단 아래 일행, 밖에는 보스 넷
func _tie9_door() -> void:
	_drop_pic9()
	_hide_form8()
	set_night(true)
	player.position = INN9_DOOR
	player.facing = 2
	_cam.reset_smoothing()
	for c: Node2D in party:
		c.snap_to_leader()


func _chapter9_end() -> void:
	flags["c9_done"] = true
	_save()                                 # 장 끝 글자를 띄우는 동안 꺼도 장을 끝낸 기록은 남게
	player.frozen = true
	_end_text.text = "9장. 혼자 남은 회사원. 끝."
	var tw := create_tween()
	tw.tween_property(_end_text, "modulate:a", 1.0, 1.0)
	tw.tween_interval(3.0)
	tw.tween_property(_end_text, "modulate:a", 0.0, 1.4)
	await tw.finished
	await _fade_to(1.0, 0.8)
	set_night(false)
	await _fade_to(0.0, 0.8)
	player.frozen = false
	_save()
	if not _test:
		_start_ch10()


## 9장 대본의 연출 줄
func _on_page9(p: Dictionary) -> void:
	if not Story9.active(self):
		return
	var t: String = p["text"]
	if p["kind"] != "stage":
		if p["who"] == "" and t.begins_with("\"연명 민원서"):
			_show_form8("엘름하임 곡식 장부 · 뒷장", "note")
		elif p["who"] == "" and t.begins_with("\"당사자") and (_form8 == null or not is_instance_valid(_form8)):
			_show_form8("공문 다섯 장 · 사유 칸", "print")
		elif p["who"] == "" and t.begins_with("\"소속: 미정"):
			_show_form8("사원증 뒷면", "note")
			items.erase("idcard")
			items["idback"] = 1
		return
	# 9-1
	if "나흘째 아침" in t:
		_set_pic9("res://art/bg/inn_meal.png")
	# 9-7: 보스 넷이 다리와 북쪽 길로 들어온다
	elif "동쪽 다리 위" in t:
		flags["c9_guests"] = true
		_build_npcs()
		_shake(1.5)
	elif t.begins_with("땅이 울린다"):
		_shake(2.0)
	# 9-8
	elif "주머니에서 구겨진 넥타이를 꺼낸다" in t:
		_hide_form8()
	elif "주인공이 갑옷을 걸친다" in t:
		Shop.gear(self)["armor"] = "dawn"
		Shop.apply(self)
	elif t.begins_with("문을 연다"):
		_tie9_door()
	elif "일행이 다리를 건넌다" in t:
		_shake(1.0)


## 8-6 단체방 줄을 휴대폰 화면 너비로 자른다
func _phone_wrap(text: String) -> Array:
	var out: Array = []
	var cur := ""
	for ch: String in text.split(""):
		cur += ch
		if cur.length() >= 15:
			out.append(cur)
			cur = ""
	if cur != "":
		out.append(cur)
	return out


func _phone8(extra: Array) -> void:
	var notes: Array = [{"from": "부장님", "lines": ["내일 아침 9시까지. 믿는다.", "👍"]}]
	if not _chat8.is_empty():
		notes = []                     # 단체방을 열면 그 글만 보인다
	notes.append_array(extra)
	hud.show_phone({"notes": notes})


## 8장 대본의 연출 줄
func _on_page8(p: Dictionary) -> void:
	var t: String = p["text"]
	if p["kind"] != "stage":
		# 서류에 적힌 해설 줄은 종이 위에도 적는다
		if _form8 != null and is_instance_valid(_form8) and p["who"] == "" and t.begins_with("\""):
			_form8.add(t)
		if p["who"] == "부장 (단체방)" and not _chat8.is_empty() and not t in _chat8_seen:
			_chat8_seen.append(t)
			var ls: Array = (_chat8[0] as Dictionary)["lines"]
			ls.append_array(_phone_wrap(t))
			_phone8(_chat8)
		return
	if t.begins_with("쿵"):
		_thud8()
		_shake(2.5)
	# 8-2
	if "사만 번대. 한 장을 뽑는다" in t:
		_show_form8("소환 신청서", "print")
	elif "주인공이 그 한 장을 접어 가방에 넣는다" in t:
		_hide_form8()
	elif "공책을 찢은 것이다" in t:
		_show_form8("소환 신청서", "note")
	elif "신청서를 접어 가슴 주머니에 넣는다" in t:
		_hide_form8()
	# 8-5 봉투
	elif "누런 봉투 하나" in t and _pic8 != null and is_instance_valid(_pic8):
		(_pic8 as TextureRect).texture = load("res://art/bg/retire_envelope.png") if ResourceLoader.exists("res://art/bg/retire_envelope.png") else (_pic8 as TextureRect).texture
	elif "주인공이 말이 없다" in t and _pic8 != null and is_instance_valid(_pic8) and area_id == "office":
		(_pic8 as TextureRect).texture = load("res://art/bg/director_room.png") if ResourceLoader.exists("res://art/bg/director_room.png") else (_pic8 as TextureRect).texture
	# 8-6 휴대폰
	elif "주머니에서 진동이 울린다" in t:
		_shake(2.0)
		_float_text("드르르…", player.global_position + Vector2(-20, -84), Color(0.9, 0.9, 1.0))
	elif "잠금 화면. 배터리 1%" in t:
		_chat8 = []
		if _pic8 != null and is_instance_valid(_pic8):
			_pic8.visible = false           # 그림이 화면 틀 위에 있어 휴대폰을 가린다
		_phone8([])
	elif "가려져 있던 알림 하나" in t:
		_phone8([{"from": "팀 단체방", "lines": ["읽지 않은 메시지 3"]}])
	elif "단체방이 열린다" in t:
		_chat8 = [{"from": "팀 단체방 · 오후 11:40", "lines": []}]
		_phone8(_chat8)
	elif "배터리 0%" in t:
		hud.show_phone({})
		if _pic8 != null and is_instance_valid(_pic8):
			_pic8.visible = true
		flags["phone_dead"] = true
		_chat8 = []
	# 8-7
	elif "방이 넓어진다" in t:
		_arena8()
	elif "화염구" in t:
		_float_text("화기 반입 금지", player.global_position + Vector2(-40, -150), Color(1, 0.6, 0.4))
	elif "화살이 국장의 넥타이 옆을 스친다" in t and _chief != null and is_instance_valid(_chief):
		_chief.pose(3, 1)
	elif "방 안에 안개가 찬다" in t:
		_mist8 = ColorRect.new()
		_mist8.size = Vector2(640, 360)
		_mist8.color = Color(0.72, 0.74, 0.78, 0.0)
		_mist8.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.get_parent().add_child(_mist8)
		box.get_parent().move_child(_mist8, 0)
		create_tween().tween_property(_mist8, "color:a", 0.7, 1.2)
	elif "뭉게가 없다" in t:
		_thud8()
		flags["mungge"] = false
		_update_mungge()
		if _mist8 != null and is_instance_valid(_mist8):
			var m := _mist8
			var tw := create_tween()
			tw.tween_property(m, "color:a", 0.0, 0.8)
			tw.tween_callback(m.queue_free)
		_mist8 = null
	elif "검이 주인공의 손에서 빠져" in t:
		flags["no_sword"] = true
		player.armed = false
		if _chief != null and is_instance_valid(_chief):
			_chief.pose(3, 2)
	elif "국장이 넥타이 매듭을 한 번 고쳐 맨다" in t and _chief != null and is_instance_valid(_chief):
		_chief.pose(3, 0)
	# 8-8
	elif "천천히 무언가를 써넣는다" in t and _chief != null and is_instance_valid(_chief):
		_chief.pose(3, 3)
	elif "서류가 공중으로 떠서 철수 앞에 내려온다" in t:
		_show_form8("용사 자격 인정서", "gold")
	elif "주인공의 접수증을 집는다" in t:
		_hide_form8()
		if _chief != null and is_instance_valid(_chief):
			_chief.pose(2, 0)
	elif "화면이 희어진다" in t:
		create_tween().tween_property(_fade, "color", Color(1, 1, 1, 0.9), 0.6)
	else:
		for v: Array in Story8.VANISH:
			if v[1] in t:
				_vanish(v[0])
				break


## 8-7의 국장: 움직이지 않고 서서 도장을 찍는다(art/gukjang/gukjang_01.png, 4×4 칸 96)
class Chief extends Node2D:
	var _sp: Sprite2D

	func _ready() -> void:
		_sp = Sprite2D.new()
		var p := "res://art/gukjang/gukjang_01.png"
		if ResourceLoader.exists(p):
			_sp.texture = load(p)
			_sp.hframes = 4
			_sp.vframes = 4
		_sp.offset = Vector2(0, -40)
		add_child(_sp)

	func pose(row: int, col: int) -> void:
		if _sp != null and _sp.texture != null:
			_sp.frame = row * 4 + col


## "반려" 도장 자국: 붉은 둥근 도장이 바닥에 찍혔다가 천천히 바랜다
class StampMark extends Node2D:
	var _t := 0.0

	func _ready() -> void:
		preload("res://core/sound.gd").play("stamp_reject")

	func _process(delta: float) -> void:
		_t += delta
		if _t > 4.0:
			queue_free()
		queue_redraw()

	func _draw() -> void:
		var a: float = clamp(1.0 - (_t - 2.5) / 1.5, 0.0, 1.0)
		var r: float = 26.0 + min(_t, 0.2) * 40.0
		draw_arc(Vector2.ZERO, r, 0.0, TAU, 40, Color(0.85, 0.12, 0.1, 0.85 * a), 4.0)
		draw_arc(Vector2.ZERO, r - 7.0, 0.0, TAU, 40, Color(0.85, 0.12, 0.1, 0.6 * a), 2.0)
		draw_string(load("res://core/util.gd").font(), Vector2(-16, 5), "반려", HORIZONTAL_ALIGNMENT_CENTER, 32, 12, Color(0.85, 0.12, 0.1, 0.85 * a))

## 주울 물건: 반짝이고, 가까이 가면 이름이 보인다.
class Pickup extends Node2D:
	var item := ""
	var label := ""
	var _t := 0.0

	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()

	var _tex: Texture2D

	func _draw() -> void:
		if _tex == null:
			_tex = load("res://core/util.gd").item_icon(item)
		var y := -12.0 + sin(_t * 3.0) * 2.0
		var a := 0.6 + 0.4 * sin(_t * 6.0)
		draw_circle(Vector2(0, 2), 9.0, Color(0, 0, 0, 0.28))
		for k in 4:
			var ang := _t * 1.5 + k * PI / 2.0
			draw_line(Vector2(0, y) + Vector2.from_angle(ang) * 11.0, Vector2(0, y) + Vector2.from_angle(ang) * (14.0 + 3.0 * a), Color(1, 0.95, 0.6, a), 1.0)
		if _tex != null:
			draw_circle(Vector2(0, y), 11.0, Color(1, 0.95, 0.6, 0.18 * a))
			draw_texture_rect(_tex, Rect2(Vector2(-12, y - 12), Vector2(24, 24)), false)
		else:
			draw_circle(Vector2(0, y), 3.0, Color(1, 1, 0.8))
		y -= 8.0
		var f: Font = load("res://core/util.gd").font()
		draw_string_outline(f, Vector2(-40, y - 12), label, HORIZONTAL_ALIGNMENT_CENTER, 80, 9, 3, Color(0, 0, 0, 0.8))
		draw_string(f, Vector2(-40, y - 12), label, HORIZONTAL_ALIGNMENT_CENTER, 80, 9, Color(1, 0.95, 0.7))


## 첫 장면의 주인공: 판 14(앉은 모습). 줄 0 도장, 1 졸다 엎드림, 2 휴대폰, 3 막차에서 졸기(앞모습)
class IntroActor extends Sprite2D:
	signal stamped
	var mode := "stamp"
	var _t := 0.0
	var _last := -1

	func _ready() -> void:
		texture = load("res://art/hero/hero_14.png")
		centered = false
		region_enabled = true
		offset = Vector2(-48, -90)
		scale = Vector2(0.8, 0.8)      # 앉은 키를 의자에 맞춘다
		flip_h = true                  # 도장 든 손이 서류 더미 쪽(왼쪽)으로
		_put(0, 0)

	func play(m: String) -> void:
		mode = m
		_t = 0.0
		_last = -1

	func _process(delta: float) -> void:
		_t += delta
		match mode:
			"stamp", "stamp_once":
				var k := int(_t * 5.0)
				if mode == "stamp_once" and k >= 4:
					k = 3
				var f := k % 4
				if f == 2 and _last != k:
					stamped.emit()
				_last = k
				_put(0, f)
			"phone":
				_put(2, int(_t * 2.0) % 2)
			"slump":
				_put(1, min(3, int(_t * 2.2)))
			"doze":
				# 꾸벅꾸벅 하다가 끝내 고개가 떨어진다
				var seq := [0, 1, 0, 1, 2, 1, 2, 3]
				_put(3, seq[min(seq.size() - 1, int(_t * 1.6))])

	func _put(row: int, col: int) -> void:
		region_rect = Rect2(col * 96, row * 96, 96, 96)


# ------------------------------------------------------------------ 10장: 공주 퇴사
const CAP10_START := Vector2(620, 210)      ## 왕도 밤, 왕궁 담장 밖 골목(덩굴 구멍 앞)
const PALACE10_IN := Vector2(110, 540)      ## 왕궁 뜰, 덩굴 구멍 안쪽
const PORTRAIT10 := Vector2(1540, 520)      ## 초상화 복도 맨 끝, 어린 루루 초상화 앞
const ROOM10_FIGHT := Vector2(960, 640)     ## 루루의 방 가운데 깔개
## 왕궁 뜰 근위병 셋이 오가는 점들
const GUARDS10 := [
	[Vector2(420, 560), Vector2(800, 560)],
	[Vector2(1150, 545), Vector2(1650, 545)],
	[Vector2(1120, 650), Vector2(1120, 940)]]
var _pic10: Control
var _guards10: Array = []
var _ch10_pending := false               ## 9장을 끝낸 저장을 불러왔다 → 10-1부터
var _frozen10: Array = []                ## 예법 낭독에 굳은 동료
var _lulu10_said := false


## 9장 끝 → 10-1: 사흘을 걸어 왕도. 밤, 왕궁 담장 밖 골목
func _start_ch10() -> void:
	player.frozen = true
	await _fade_to(1.0, 0.8)
	Story10.set_step(self, "c10_sneak")
	flags["mungge"] = true
	_update_mungge()
	# 잠입: 나나가 앞장서고 돌쇠가 방패, 철수가 같이 간다
	for id: String in ["chulsu", "bonggu", "minari", "nana", "dolsoe", "kkubeok"]:
		flags[id] = true
	flags["bench"] = ["bonggu", "minari", "kkubeok"]
	refresh_cast()
	load_area("capital")
	player.position = CAP10_START
	player.facing = 6
	_cam.reset_smoothing()
	for c: Node2D in party:
		c.snap_to_leader()
	player.frozen = true
	await _fade_to(0.0, 1.0)
	_after_talk = func() -> void:
		player.frozen = false
		flags["c10_intro_done"] = true      # 10-1을 다 봤다(예전 판의 도입부 도중 저장과 구별)
		_save()
	box.play(find_block("10-1", ""))


## 구역에 들 때(load_area 끝)
func _ch10_enter() -> void:
	for g: Node2D in _guards10:
		if is_instance_valid(g):
			g.queue_free()
	_guards10.clear()
	if not Story10.active(self):
		return
	if area_id in Story10.NIGHT and not flags.get("c10_done", false):
		set_night(true)
	var s := Story10.step(self)
	if area_id == "palace" and s == "c10_sneak":
		for pts: Array in GUARDS10:
			var g: Node2D = PalaceGuard.new()
			_actors.add_child(g)
			g.setup(pts, player)
			g.spotted.connect(_guard10_spotted)
			_guards10.append(g)
		if not flags.get("c10_in", false):
			flags["c10_in"] = true
			if not flags.get("tip_sneak", false):
				flags["tip_sneak"] = true
				hud.show_tip("왕궁 잠입", "근위병 앞의 옅은 부채꼴이 보는 곳입니다. 들어가지 말고 돌아가세요.\n가까이서 뛰면 발소리에 돌아봅니다. 옆문은 오른쪽 끝.")
			get_tree().create_timer(1.0).timeout.connect(func() -> void: _bubble_lines(find_block("10-1", "담장 안")))
	if area_id == "palhall" and s == "c10_sneak":
		Story10.set_step(self, "c10_hall")
		get_tree().create_timer(0.8).timeout.connect(func() -> void: _bubble_lines(find_block("10-1", "왕궁 복도").slice(0, 3)))
	if area_id == "luluroom" and s == "c10_hall" and not _test:
		_room10.call_deferred()


## 매 순간: 복도 끝 어린 루루 초상화
func _ch10_tick() -> void:
	if area_id != "palhall" or flags.get("c10_portrait", false) or box.active or player.frozen:
		return
	if player.position.distance_to(PORTRAIT10) < 130.0:
		flags["c10_portrait"] = true
		var ls: Array = find_block("10-1", "왕궁 복도")
		_bubble_lines(ls.slice(3))
		for l: Dictionary in ls:
			if l["t"] == "stage":
				_float_text("맨 끝 초상화. 어린 루루. 창밖을 보고 있다.", PORTRAIT10 + Vector2(-150, -120), Color(1, 0.95, 0.8))


## 근위병에게 들켰다
func _guard10_spotted(g: Node2D) -> void:
	if box.active or player.frozen or _moving_area:
		return
	if not flags.get("c10_caught", false):
		# 처음: 연명 민원서를 펴 든다. 이 근위병은 규정을 읽고 비켜선다
		flags["c10_caught"] = true
		g.calm = 99999.0
		player.frozen = true
		_after_talk = func() -> void:
			_hide_form8()
			player.frozen = false
		box.play(find_block("10-1", "근위병에게 들켰을 때"))
		return
	# 그다음부터: 재접수 중이라 반려는 못 하지만 밖으로 내보낸다
	player.frozen = true
	_bubble(g, "정지! …재접수 중? 그래도 밤에는 안 된다. 나가라!")
	await _wait(1.2)
	await _fade_to(1.0, 0.4)
	player.position = PALACE10_IN
	_cam.reset_smoothing()
	for c: Node2D in party:
		c.snap_to_leader()
	for x: Node2D in _guards10:
		if is_instance_valid(x):
			x.calm = max(x.calm, 2.0)
	await _fade_to(0.0, 0.4)
	player.frozen = false


## 10-2·10-3: 루루의 방. 한 장 그림 둘
func _room10() -> void:
	player.frozen = true
	await _fade_to(1.0, 0.6)
	Story10.set_step(self, "c10_room")
	_pic10 = _cover_pic("res://art/bg/lulu_room10.png")
	await _fade_to(0.0, 0.8)
	_after_talk = func() -> void: _royals10()
	box.play(scene_lines("10-2"))


func _royals10() -> void:
	player.frozen = true
	if _pic10 != null and is_instance_valid(_pic10) and ResourceLoader.exists("res://art/bg/royals10.png"):
		(_pic10 as TextureRect).texture = load("res://art/bg/royals10.png")
	_after_talk = func() -> void: _boss10_ready()
	box.play(scene_lines("10-3"))


## 10-4 앞: 그림을 걷고 방 가운데로. 보스 자리에 들어서면 싸움이 시작된다
func _boss10_ready() -> void:
	player.frozen = true
	await _fade_to(1.0, 0.5)
	_drop_pic10()
	Story10.set_step(self, "c10_boss")
	player.position = ROOM10_FIGHT
	player.facing = 2
	_cam.reset_smoothing()
	for c: Node2D in party:
		c.snap_to_leader()
	await _fade_to(0.0, 0.6)
	player.frozen = false
	_save()


func _drop_pic10() -> void:
	if _pic10 != null and is_instance_valid(_pic10):
		_pic10.queue_free()
	_pic10 = null


func _set_pic10(path: String) -> void:
	if _pic10 != null and is_instance_valid(_pic10) and ResourceLoader.exists(path):
		(_pic10 as TextureRect).texture = load(path)


func _lulu10() -> Node2D:
	for x: Node2D in npcs:
		if x.who == "루루":
			return x
	return null


func _say_line10(l: Dictionary) -> void:
	if l.get("t", "") != "say":
		return
	var who: String = l.get("who", "")
	if who == "근위대장 격식" and boss != null and is_instance_valid(boss):
		_bubble(boss, l["text"])
		return
	if who == "루루" and _lulu10() != null:
		_bubble(_lulu10(), l["text"])
		return
	_say_line6(l)


func _say_lines10(lines: Array) -> void:
	var k := 0
	var at := area_id
	for l: Dictionary in lines:
		if l.get("t", "") != "say":
			continue
		var line: Dictionary = l
		get_tree().create_timer(0.2 + k * 2.2).timeout.connect(func() -> void:
			if area_id == at and not box.active:
				_say_line10(line))
		k += 1


## 10-4 "싸우는 중"에서 cond가 붙은 줄부터 다음 cond 앞까지
func _lines10_from(cond: String) -> Array:
	var out: Array = []
	var on := false
	for l: Dictionary in find_block("10-4", "싸우는 중"):
		if l.has("cond"):
			if on:
				break
			on = l["cond"] == cond
		if on:
			out.append(l)
	return out


## 격식이 무언가를 했다
func _on_boss10_used(what: String) -> void:
	if boss == null or not is_instance_valid(boss):
		return
	match what:
		"charge":
			if not _said.has("10/charge"):
				_said["10/charge"] = true
				_say_lines10(_lines10_from("방패 돌진"))
			var d: Node2D = _party_has("dolsoe")
			if d != null and d.state != "dead":
				get_tree().create_timer(0.22).timeout.connect(func() -> void:
					if boss != null and is_instance_valid(boss) and boss.state == "charge":
						boss.stop_charge())
		"stopped":
			_ring_fx(boss.global_position, 60.0, Color(1, 0.95, 0.7))
			_float_text("돌쇠가 받아 냈다! · 지금이다", boss.global_position + Vector2(-70, -180), Color(1, 1, 0.6))
			if not _said.has("10/stopped"):
				_said["10/stopped"] = true
				_say_lines10(_lines10_from("받아 냄") + _lines10_from("자세를 고침"))
			elif _party_has("chulsu") != null and not _said.has("10/chulsu"):
				_said["10/chulsu"] = true
				_say_lines10(_lines10_from("침"))
		"recite":
			_recite10()
		"block":
			_float_text("방패에 막혔다 · 옆이나 뒤로", boss.global_position + Vector2(-70, -180), Color(0.85, 0.9, 1.0))
			if not flags.get("tip_shield10", false):
				flags["tip_shield10"] = true
				hud.show_tip("가문 방패", "격식이 보는 쪽(방패를 든 쪽)에서 친 것은 막힙니다. 옆이나 뒤로 돌아가 치세요.\n돌쇠가 같이 싸우면 방패 돌진을 받아 내고, 그동안은 방패가 내려갑니다.")


## 예법 낭독: 일행이 굳는다. 조금 뒤 루루가 응원으로 푼다
func _recite10() -> void:
	player.add_fear(3.0)
	_frozen10.clear()
	for c: Node2D in party:
		if c.state != "dead":
			c.set_process(false)
			c.modulate = Color(0.75, 0.82, 1.0)
			_frozen10.append(c)
	_float_text("예법 낭독! 몸이 굳는다", player.global_position + Vector2(-60, -90), Color(0.75, 0.85, 1.0))
	if not _lulu10_said:
		_say_lines10(_lines10_from("예법 낭독으로 일행을 굳힘").slice(0, 1))
	get_tree().create_timer(1.8).timeout.connect(_cheer10)


func _cheer10() -> void:
	for c: Node2D in _frozen10:
		if is_instance_valid(c):
			c.modulate = Color.WHITE
			c.set_process(c in party)
	_frozen10.clear()
	player.cure_fear(3.0)
	var lu: Node2D = _lulu10()
	if lu != null:
		_ring_fx(lu.global_position, 50.0, Color(1, 0.8, 0.9))
	_ring_fx(player.global_position, 40.0, Color(1, 0.8, 0.9))
	if not _lulu10_said:
		_lulu10_said = true
		var ls: Array = _lines10_from("예법 낭독으로 일행을 굳힘").slice(1)
		_say_lines10(ls)
	elif lu != null:
		_bubble(lu, ["짝짝짝! 우리 편 힘내라!", "제0조! 응원한다!", "굳지 마! 움직여!"][randi() % 3])


## 10-4 끝 → 10-5: 계약서를 끝까지 읽는다
func _sign10() -> void:
	player.frozen = true
	await _fade_to(1.0, 0.8)
	Story10.set_step(self, "c10_sign")
	_pic10 = _cover_pic("res://art/bg/sign10.png")
	await _fade_to(0.0, 0.8)
	_after_talk = func() -> void: _king10()
	box.play(scene_lines("10-5"))


## 10-5 끝에 루루가 돌아온다. 같이 싸우는 사람이 셋을 넘으면 맨 뒤가 쉰다
func _join10(id: String) -> void:
	flags[id] = true
	flags.erase("lulu_left")
	var bk: Array = _bench().filter(func(x: String) -> bool: return x != id)
	var fs: Array = _joined().filter(func(c: Node2D) -> bool: return not c.id in bk and c.id != id)
	if fs.size() >= 3:
		bk.append(fs[fs.size() - 1].id)
	flags["bench"] = bk
	refresh_cast()


## 10-6: 철수와 국왕
func _king10() -> void:
	player.frozen = true
	_hide_form8()
	Story10.set_step(self, "c10_king")
	_set_pic10("res://art/bg/books10.png")
	_after_talk = func() -> void: _close10()
	box.play(scene_lines("10-6"))


## 10-7: 영구 폐쇄. 국장의 방송("방송" 줄은 cond라 대화창이 건너뛰므로 되살린다)
func _close10() -> void:
	player.frozen = true
	_hide_form8()
	Story10.set_step(self, "c10_end")
	_set_pic10("res://art/bg/tower10.png")
	var lines: Array = []
	for l: Dictionary in scene_lines("10-7"):
		if "공주 퇴사. 끝" in String(l.get("text", "")):
			continue
		if l.get("cond", "") == "방송":
			var m: Dictionary = l.duplicate()
			m.erase("cond")
			lines.append(m)
		else:
			lines.append(l)
	_after_talk = func() -> void: _chapter10_end()
	box.play(lines)


func _chapter10_end() -> void:
	flags["c10_done"] = true
	_save()                                 # 장 끝 글자를 띄우는 동안 꺼도 장을 끝낸 기록은 남게
	player.frozen = true
	_drop_pic10()
	_hide_form8()
	load_area("capital")
	player.position = Vector2(1050, 200)
	player.facing = 2
	_cam.reset_smoothing()
	for c: Node2D in party:
		c.snap_to_leader()
	_end_text.text = "10장. 공주 퇴사. 끝."
	var tw := create_tween()
	tw.tween_property(_end_text, "modulate:a", 1.0, 1.0)
	tw.tween_interval(3.0)
	tw.tween_property(_end_text, "modulate:a", 0.0, 1.4)
	await tw.finished
	await _fade_to(1.0, 0.8)
	set_night(false)
	await _fade_to(0.0, 0.8)
	player.frozen = false
	_save()
	if not _test:
		_start_ch11()


## 10장 대본의 연출 줄
func _on_page10(p: Dictionary) -> void:
	if not Story10.active(self):
		return
	var t: String = p["text"]
	if p["kind"] != "stage":
		if p["who"] == "" and t.begins_with("\"제6조"):
			_show_form8("계약서 · 금박 테두리에 접혀 있던 곳", "note")
		elif p["who"] == "" and t.begins_with("\"해지. 루루디아"):
			if _form8 == null or not is_instance_valid(_form8):
				_show_form8("계약서 · 서명 칸", "note")
			_shake(1.0)
		elif p["who"] == "" and t.begins_with("루루가 돌아왔다"):
			_float_text("루루가 돌아왔다!", player.global_position + Vector2(-40, -96), Color(1, 0.85, 0.9))
		elif p["who"] == "" and t.begins_with("\"삭제. 사유"):
			if _form8 == null or not is_instance_valid(_form8):
				_show_form8("아홉 번째 권 · 규정 사본 제7조", "print")
		elif p["who"] == "" and t.begins_with("\"접수 마감"):
			_shake(1.5)
		return
	# 10-1
	if "근위병이 도장 달린 창을 내지른다" in t:
		_show_form8("연명 민원서 · 재접수 중", "note")
		_shake(0.8)
	# 10-4
	elif "돌쇠가 손을 내민다" in t or "잡는다. 일어선다" in t:
		if boss != null and is_instance_valid(boss):
			boss.helped = true
	# 10-5
	elif "냥라오가 연기로 흩어진다" in t:
		_hide_form8()
	elif "루루가 진짜 왕관을 벗는다" in t:
		_join10("lulu")
	elif "고양이 발자국에서 연기가" in t or "종이에 찍는다. 꾹" in t:
		_shake(0.8)
	# 10-6
	elif "제7조에 줄을 긋는다" in t:
		_show_form8("아홉 번째 권 · 규정 사본 제7조", "print")
	# 10-7
	elif "창밖이 붉어진다" in t:
		_shake(1.0)
	elif t.begins_with("종소리"):
		_shake(1.5)
	elif "붉은 띠가 저절로 감긴다" in t:
		_shake(2.0)
	elif t.begins_with("성문. 열린다"):
		_set_pic10("res://art/bg/torches10.png")


## "-- --story10": 10장을 처음부터 끝까지 혼자 진행한다(구역은 load_area로 건너뛴다).
func _run_story10() -> void:
	var out := ProjectSettings.globalize_path("res://").path_join("../_shots")
	await _wait(0.6)
	_start_ch10()
	await _wait(1.0)
	var n := 0
	while n < 600 and (box.active or player.frozen):
		if box.active:
			_press("interact")
		await _wait(0.08)
		n += 1
	await _skip()
	print("10-1 앞 뒤: 구역 %s, 자리 %s 설 수 있음 %s, 단계 %s, 밤 %s, 같이 %s, 쉬는 %s, 목표 [%s]" % [area_id, player.position.round(), player.can_stand(player.position), Story.step(self), _night != null and _night.visible, str(party.map(func(c: Node2D) -> String: return c.id)), str(_bench()), Story.objective(self).replace("\n", " / ")])
	await _shot(out, "o01-왕도밤")
	load_area("palace")
	await _wait(1.5)
	print("왕궁 뜰: 근위병 %d, 설 수 있음(들어온 곳) %s, 목표 [%s]" % [_guards10.size(), player.can_stand(player.position), Story.objective(self).replace("\n", " / ")])
	for g: Node2D in _guards10:
		for q: Vector2 in g.path:
			if not player.can_stand(q):
				print("  !! 근위병 길 %s 에 설 수 없음" % q)
	await _shot(out, "o02-왕궁뜰")
	_guard10_spotted(_guards10[0])
	n = 0
	while n < 400 and (box.active or player.frozen):
		if box.active:
			_press("interact")
		await _wait(0.08)
		n += 1
		if _form8 != null and is_instance_valid(_form8) and not flags.has("_o3"):
			flags["_o3"] = true
			await _shot(out, "o03-재접수")
	await _skip()
	print("처음 들킴 뒤: 들킴 %s, 그 근위병 조용 %s" % [flags.get("c10_caught", false), _guards10[0].calm > 1000.0])
	player.position = Vector2(700, 560)
	_guard10_spotted(_guards10[1])
	await _wait(2.6)
	print("두 번째 들킴 뒤: 자리 %s (들어온 곳 %s)" % [player.position.round(), PALACE10_IN])
	load_area("palhall")
	await _wait(1.0)
	print("복도: 단계 %s, 설 수 있음 %s" % [Story.step(self), player.can_stand(player.position)])
	player.position = PORTRAIT10 + Vector2(0, 40)
	print("  초상화 앞 설 수 있음 %s" % player.can_stand(player.position))
	await _wait(1.0)
	await _shot(out, "o04-초상화")
	load_area("luluroom")
	await _wait(0.5)
	print("루루의 방: 설 수 있음 %s, 싸움 자리 %s, 보스 %s" % [player.can_stand(player.position), player.can_stand(ROOM10_FIGHT), boss.state if boss else "없음"])
	_room10()
	n = 0
	while n < 2000 and Story.step(self) != "c10_boss":
		if box.active:
			_press("interact")
		await _wait(0.08)
		n += 1
		if _pic10 != null and is_instance_valid(_pic10) and not flags.has("_o5"):
			flags["_o5"] = true
			await _wait(0.6)
			await _shot(out, "o05-루루방")
		if _pic10 != null and is_instance_valid(_pic10) and box.active and "국왕" in str(box._pages) and not flags.has("_o6"):
			flags["_o6"] = true
			await _wait(0.4)
			await _shot(out, "o06-국왕왕비")
	await _wait(1.5)
	n = 0
	while n < 400 and (box.active or boss.state == "sleep"):
		if box.active:
			_press("interact")
		await _wait(0.08)
		n += 1
	print("10-4 시작: 보스 %s, 같이 %s" % [boss.state, str(party.map(func(c: Node2D) -> String: return c.id))])
	var h0: int = boss.hp
	boss.take_hit(300, boss.global_position + boss.look * 80.0, 0.0, "sword")
	var h1: int = boss.hp
	boss.take_hit(300, boss.global_position + Vector2(boss.look.y, boss.look.x) * 90.0, 0.0, "sword")
	print("  방패(보는 쪽 %s): 앞에서 %d -> %d(그대로), 옆에서 %d -> %d" % [boss.look, h0, h1, h1, boss.hp])
	# 앞·뒷모습 사진: 카메라를 격식 쪽으로 옮겨 찍는다
	hud._tip_t = 0.0
	boss._next = 9.0
	player.position = boss.position + Vector2(0, -200)
	_cam.position = Vector2(0, 120)
	await _wait(0.8)
	print("  위에 서면 보는 쪽 %s" % boss.look)
	await _shot(out, "o07a-뒷모습")
	player.position = boss.position + Vector2(0, 140)
	_cam.position = Vector2(0, -200)
	await _wait(0.8)
	print("  아래에 서면 보는 쪽 %s" % boss.look)
	await _shot(out, "o07b-앞모습")
	_cam.position = Vector2(0, -28)
	boss._next = 1.0
	player.position = ROOM10_FIGHT
	var saw := {}
	n = 0
	while n < 300:
		player.hp = player.max_hp
		saw[boss.state] = true
		if boss.state == "recite" and not flags.has("_o8"):
			flags["_o8"] = true
			await _wait(0.3)
			await _shot(out, "o08-낭독")
		if boss.state == "stopped" and not flags.has("_o7"):
			flags["_o7"] = true
			await _shot(out, "o07-받아냄")
		await _wait(0.05)
		n += 1
	print("  본 상태 %s, 루루 응원 %s" % [str(saw.keys()), _lulu10_said])
	boss.take_hit(99999, boss.global_position - boss.look * 90.0, 0.0, "sword")
	n = 0
	while n < 3000 and not flags.get("c10_done", false):
		if box.active:
			_press("interact")
		await _wait(0.08)
		n += 1
		if _form8 != null and is_instance_valid(_form8) and Story.step(self) == "c10_sign" and _form8._lines.size() >= 2 and not flags.has("_o9"):
			flags["_o9"] = true
			await _shot(out, "o09-해지")
		if Story.step(self) == "c10_king" and _form8 != null and is_instance_valid(_form8) and _form8._lines.size() >= 1 and not flags.has("_o10"):
			flags["_o10"] = true
			await _shot(out, "o10-제7조")
		if Story.step(self) == "c10_end" and box.active and box._i < box._pages.size() and "국장" == str(box._pages[box._i].get("who", "")) and not flags.has("_o11"):
			flags["_o11"] = true
			await _shot(out, "o11-방송")
		if Story.step(self) == "c10_end" and box.active and box._i < box._pages.size() and "성문. 열린다" in str(box._pages[box._i].get("text", "")) and not flags.has("_o12"):
			flags["_o12"] = true
			await _shot(out, "o12-횃불")
	await _skip()
	await _wait(1.0)
	await _shot(out, "o13-끝")
	print("10장 끝: %s, 단계 %s, 구역 %s, 같이 %s, 쉬는 %s, 루루 %s, 밤 %s, 저장 이어받기 시험 %s" % [flags.get("c10_done", false), Story.step(self), area_id, str(party.map(func(c: Node2D) -> String: return c.id)), str(_bench()), flags.get("lulu", false), _night != null and _night.visible, flags.get("boss_gyeoksik", false)])
	print("이야기10 끝")


# ───────────────────────── 11장. 도장 전쟁 ─────────────────────────
const CAP11 := Vector2(1525, 640)            ## 관리국 정문 앞(줄을 내려다본다)
const GATE11 := Vector2(1525, 590)           ## 모래거북이 낀 문
const HALL11_BACK := Vector2(960, 860)       ## 얼음벽 구멍을 막 지난 자리(반려되면 여기로)
const HALL11_WALL_Y := 900.0
const SPORE11 := Vector2(900, 620)           ## 버섯 대왕 포자: 도장이 느려진다
const JELLY11 := Vector2(1070, 420)          ## 왕슬라임 젤리: 도장이 붙어 멈춘다
const SPORE11_R := 190.0
const JELLY11_R := 170.0
const ULT11 := ["chulsu", "bonggu", "minari", "nana", "dolsoe", "kkubeok", "lulu"]
## 처리된 서류가 반려를 받아낼 때 뜨는 글(대본 11-5)
const PAPERS11 := ["\"아이는 집에 왔음.\"", "양치기, 쉰 살, 실기 합격", "미나리가 보낸 약", "나나가 돌려준 반지", "답장 열두 통 발송",
	"대장장이 딸, 실기 합격", "민원 칠백십이 번 처리 완료", "민원 삼천사 번 처리 완료"]
var _pic11: Control
var _ch11_pending := false               ## 10장을 끝낸 저장을 불러왔다 → 11-1부터
var _props11: Array = []
var _fx11: Node2D
var _stamps11: Array = []                ## 민원동 도장 비: [{pos, t, warn}]
var _stamp11_t := 0.0
var _stuck11: Array = []                 ## 젤리에 붙은 도장 자리
var _papers11 := 0                       ## 국장 반려를 받아낼 처리된 서류
var _paper11_i := 0
var _curtain11: Sprite2D
var _ult11 := {}                         ## 궁극기 잇기: {i, t, done}
var _ult11_chunks: Array = []


## 10장 끝 → 11-1: 관리국 정문 앞에 줄이 선다
func _start_ch11() -> void:
	player.frozen = true
	await _fade_to(1.0, 0.8)
	for id: String in ["chulsu", "bonggu", "minari", "nana", "dolsoe", "kkubeok", "lulu"]:
		flags[id] = true
	flags["bench"] = ["bonggu", "minari", "dolsoe", "kkubeok"]
	flags["mungge"] = true
	_update_mungge()
	Story11.set_step(self, "c11_line")
	load_area("capital")
	player.position = CAP11
	player.facing = 2
	_cam.reset_smoothing()
	for c: Node2D in party:
		c.snap_to_leader()
	player.frozen = true
	_pic11 = _cover_pic("res://art/bg/line11.png")
	await _fade_to(0.0, 1.0)
	_after_talk = func() -> void:
		_drop_pic11()
		_hide_form8()
		Story11.set_step(self, "c11_gate")
		player.frozen = false
		if not flags.get("tip_gate11", false):
			flags["tip_gate11"] = true
			hud.show_tip("본청 돌파", "해가 뜨면 모든 문이 봉인됩니다. 관리국 정문으로.")
		_save()
	box.play(find_block("11-1", ""))


func _drop_pic11() -> void:
	if _pic11 != null and is_instance_valid(_pic11):
		_pic11.queue_free()
	_pic11 = null


func _set_pic11(path: String) -> void:
	if _pic11 == null or not is_instance_valid(_pic11):
		_pic11 = _cover_pic(path)
	elif ResourceLoader.exists(path):
		(_pic11 as TextureRect).texture = load(path)


func _prop11(path: String, at: Vector2, sc: float = 1.0) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load(path) if ResourceLoader.exists(path) else null
	s.centered = false
	if s.texture != null:
		s.offset = Vector2(-s.texture.get_width() / 2.0, -s.texture.get_height())
	s.scale = Vector2(sc, sc)
	s.position = at
	_actors.add_child(s)
	_props11.append(s)
	return s


## 구역에 들 때(load_area 끝)
func _ch11_enter() -> void:
	for p: Variant in _props11:
		if is_instance_valid(p):
			(p as Node).queue_free()
	_props11.clear()
	_stamps11.clear()
	_stuck11.clear()
	_curtain11 = null
	_cam.position = Vector2(0, -100) if area_id == "office11" else Vector2(0, -28)   # 국장실: 책상 앞 국장이 보이게
	if _fx11 != null and is_instance_valid(_fx11):
		_fx11.queue_free()
	_fx11 = null
	if not Story11.active(self):
		return
	if area_id in Story11.NIGHT and not flags.get("c11_done", false):
		set_night(true)
	elif area_id == "office11":
		set_night(false)          # 국장실은 등불이 켜진 방
	var s := Story11.step(self)
	if area_id == "hall" and s == "c11_gate":
		# 원래 민원동 괴물(번호표 나비·미믹·서류 골렘)은 걷고, 쏟아져 나온 골렘 떼를 세운다
		for m: Variant in monsters.duplicate():
			if is_instance_valid(m) and m != boss:
				m.queue_free()
		monsters.clear()
		_fx11 = Node2D.new()
		_fx11.z_as_relative = false
		_fx11.z_index = -5
		_fx11.draw.connect(_draw11)
		_actors.add_child(_fx11)
		if flags.get("c11_yeti", false):
			_ice11(false)
		elif not _test:
			_hall11_in.call_deferred()
	if area_id == "archive11" and s == "c11_desk":
		for id: String in Story11.ORDER:
			var at: Vector2 = Story11.DESKS[id][2]
			_prop11("res://art/prop/counter11.png", at + Vector2(0, -26), 0.8)
		_curtain11 = _prop11("res://art/prop/curtain11.png", Vector2(1676, 975), 0.75)
		_curtain11_update()
		if not flags.get("c11_arch", false) and not _test:
			_desk11_in.call_deferred()
	if area_id == "office11" and s == "c11_boss1":
		_boss11_setup()
		if not _test:
			_boss11_in.call_deferred()
	if area_id == "office11" and s in ["c11_drawer", "c11_end"] and not flags.get("c11_done", false):
		# 서랍·새벽 장면을 다시 열 때: 싸우지 않는 국장을 책상 뒤 의자에 앉혀 둔다
		_boss11_setup()
		monsters.erase(boss)
		boss.hp = 0
		boss.pose(3, 3, 0)
		_gukjang_sit(false)


## 매 순간
func _ch11_tick(delta: float) -> void:
	if not Story11.active(self):
		return
	if _fx11 != null and is_instance_valid(_fx11):
		_fx11.queue_redraw()
	var s := Story11.step(self)
	if box.active or _moving_area:
		return
	# 정문: 모래거북이 닫히는 문을 등딱지로 버틴다
	if area_id == "capital" and s == "c11_gate" and not flags.get("c11_turtle", false) and not player.frozen:
		if player.position.distance_to(GATE11) < 170.0:
			flags["c11_turtle"] = true
			player.frozen = true
			_shake(1.5)
			_after_talk = func() -> void: player.frozen = false
			box.play(find_block("11-2", "정문"))
	if area_id == "hall" and s == "c11_gate" and flags.get("c11_yeti", false):
		_hall11_tick(delta)
	if area_id == "office11" and s == "c11_boss2" and not _ult11.is_empty():
		_ult11_tick(delta)


## 민원동 입구: 골렘이 쏟아지고, 설인이 얼음벽을 세운다
func _hall11_in() -> void:
	player.frozen = true
	for x: float in [640.0, 740.0, 840.0, 1080.0, 1180.0, 1280.0]:
		var g: Node2D = spawn_monster("paper", Vector2(x, 840 + randf_range(-20, 20)))
		if g != null:
			monsters.erase(g)
			g.set_process(false)
			_props11.append(g)
	await _wait(0.6)
	_after_talk = func() -> void:
		flags["c11_yeti"] = true
		player.frozen = false
		if not flags.get("tip_hall11", false):
			flags["tip_hall11"] = true
			hud.show_tip("반려 도장 비", "천장에서 반려 도장이 떨어집니다. 붉은 원이 줄어들면 쿵, 맞으면 얼음벽 앞으로 돌려보내집니다.\n버섯 대왕의 포자(보라) 속에서는 느리게, 왕슬라임의 젤리(초록) 위에서는 붙어 버립니다.")
		_save()
	box.play(find_block("11-2", "민원동 입구"))


## 얼음벽(구멍 하나): 그림을 세우고, 막힘 표에 벽을 그린다. 골렘은 얼음에 갇힌다
func _ice11(fx: bool) -> void:
	for k in range(-3, 4):
		_prop11("res://art/prop/icewall11.png", Vector2(960 + k * 140, HALL11_WALL_Y + 18), 1.0)
	var wm: Image = player.walk_map
	if wm != null:
		var cell: float = player.walk_cell
		var y := HALL11_WALL_Y - 22.0
		while y <= HALL11_WALL_Y + 14.0:
			var x := 520.0
			while x <= 1440.0:
				if abs(x - 960.0) > 26.0:
					var px := int(x / cell)
					var py := int(y / cell)
					if px >= 0 and py >= 0 and px < wm.get_width() and py < wm.get_height():
						wm.set_pixel(px, py, Color.BLACK)
				x += cell
			y += cell
	for g: Variant in _props11:
		if g is Node2D and is_instance_valid(g) and not g is Sprite2D:
			(g as Node2D).modulate = Color(0.7, 0.85, 1.25)
	if fx:
		_shake(2.0)
		_ring_fx(Vector2(960, HALL11_WALL_Y), 120.0, Color(0.7, 0.9, 1.0))


## 민원동 홀: 도장 비
func _hall11_tick(delta: float) -> void:
	if player.frozen:
		return
	var y := player.position.y
	if y < 700.0 and not flags.get("c11_hallway", false):
		flags["c11_hallway"] = true
		_say_lines11(find_block("11-2", "민원동 홀").filter(func(l: Dictionary) -> bool: return l["t"] == "say") + find_block("11-2", "홀을 지나며"))
	# 떨어지는 도장
	for st: Dictionary in _stamps11.duplicate():
		st["t"] += delta
		if st["t"] >= st["warn"]:
			_stamps11.erase(st)
			_stamp11_land(st["pos"])
	if y > HALL11_WALL_Y - 30.0 or y < 360.0:
		return
	_stamp11_t -= delta
	if _stamp11_t <= 0.0:
		_stamp11_t = 0.85
		var p: Vector2 = player.position + Vector2(randf_range(-14, 14), randf_range(-10, 10))
		var warn := 0.75
		if p.distance_to(SPORE11) < SPORE11_R:
			warn = 1.7
		_stamps11.append({"pos": p, "t": 0.0, "warn": warn})


func _stamp11_land(p: Vector2) -> void:
	var s := _prop11("res://art/prop/stamp11.png", p + Vector2(0, -120), 0.9)
	var tw := create_tween()
	tw.tween_property(s, "position", p + Vector2(0, 8), 0.12)
	if p.distance_to(JELLY11) < JELLY11_R:
		_stuck11.append(p)
		tw.tween_callback(func() -> void: s.modulate = Color(0.75, 1.0, 0.75))
		return
	tw.tween_interval(0.5)
	tw.tween_property(s, "modulate:a", 0.0, 0.4)
	tw.tween_callback(s.queue_free)
	var mk := StampMark.new()
	mk.position = p
	mk.z_index = -4
	_actors.add_child(mk)
	_props11.append(mk)
	if player.position.distance_to(p) < 34.0 and not player.frozen:
		_returned11()


## 반려 도장에 맞음: 얼음벽 앞으로 돌려보내진다
func _returned11() -> void:
	player.frozen = true
	_float_text("반려!", player.global_position + Vector2(-16, -80), Color(1, 0.35, 0.3))
	_shake(1.0)
	_stamps11.clear()
	await _wait(0.6)
	await _fade_to(1.0, 0.3)
	player.position = HALL11_BACK
	_cam.reset_smoothing()
	for c: Node2D in party:
		c.snap_to_leader()
	await _fade_to(0.0, 0.3)
	_stamp11_t = 1.2
	player.frozen = false


func _draw11() -> void:
	if area_id != "hall":
		return
	var t := Time.get_ticks_msec() / 1000.0
	_fx11.draw_set_transform(SPORE11, 0.0, Vector2(1.0, 0.62))
	_fx11.draw_circle(Vector2.ZERO, SPORE11_R, Color(0.75, 0.55, 0.95, 0.16 + 0.03 * sin(t * 2.0)))
	_fx11.draw_set_transform(JELLY11, 0.0, Vector2(1.0, 0.62))
	_fx11.draw_circle(Vector2.ZERO, JELLY11_R, Color(0.45, 0.95, 0.5, 0.2))
	for st: Dictionary in _stamps11:
		var k: float = clamp(st["t"] / st["warn"], 0.0, 1.0)
		_fx11.draw_set_transform(st["pos"], 0.0, Vector2(1.0, 0.6))
		_fx11.draw_circle(Vector2.ZERO, 34.0, Color(0.9, 0.1, 0.1, 0.12 + 0.2 * k))
		_fx11.draw_arc(Vector2.ZERO, 34.0 * (1.0 - k) + 4.0, 0, TAU, 32, Color(1, 0.35, 0.3, 0.9), 2.0)
	_fx11.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## 승강기 앞: 스테이플·인주의 민원을 받고 문서고로
func lift11() -> void:
	player.frozen = true
	await _fade_to(1.0, 0.8)
	Story11.set_step(self, "c11_desk")
	flags["bench"] = Story11.ORDER.duplicate()        # 동료는 모두 창구에 앉는다
	refresh_cast(false)
	load_area("archive11")
	player.position = _areas["archive11"]["start"]
	player.facing = 2
	_cam.reset_smoothing()
	player.frozen = true
	await _fade_to(0.0, 0.8)
	player.frozen = false


## 11-3 첫머리: 창구마다 앉은 동료들
func _desk11_in() -> void:
	flags["c11_arch"] = true
	player.frozen = true
	_pic11 = _cover_pic("res://art/bg/counters11.png")
	_after_talk = func() -> void:
		_drop_pic11()
		player.frozen = false
		if not flags.get("tip_desk11", false):
			flags["tip_desk11"] = true
			hud.show_tip("민원 처리", "창구마다 앉은 동료에게 가서 말을 거세요. 한 건 처리할 때마다 국장실 문 앞의 붉은 막이 얇아집니다.\n다 돌면 가운데 책상에서 전부 읽습니다.")
		_save()
	box.play(find_block("11-3", ""))


## 그 동료 창구의 대본 줄("창구 배치" 안에서 이름 머리줄부터 다음 머리줄 앞까지)
func desk11_lines(id: String) -> Array:
	var name: String = Story11.DESKS[id][0]
	var out: Array = []
	var on := false
	for l: Dictionary in find_block("11-3", "창구 배치"):
		if l["t"] == "choice":
			if on:
				break
			on = String(l["text"]).begins_with(name)
			continue
		if on:
			out.append(l)
	return out


func desk11_done(id: String) -> void:
	_hide_form8()
	flags["d11_" + id] = true
	_papers11 = Story11.done_desks(self) * 2
	_curtain11_update()
	var n := Story11.done_desks(self)
	_float_text("처리 완료! 붉은 막이 얇아졌다 (%d / %d)" % [n, Story11.ORDER.size()], player.global_position + Vector2(-90, -90), Color(1, 0.9, 0.6))
	var says: Array = find_block("11-3", "처리하는 중").filter(func(l: Dictionary) -> bool: return l["t"] == "say")
	if n - 1 < says.size():
		_say_lines11([says[n - 1]])
	refresh_cast()
	_save()


func _curtain11_update() -> void:
	if _curtain11 == null or not is_instance_valid(_curtain11):
		return
	var k: float = 1.0 - float(Story11.done_desks(self)) / float(Story11.ORDER.size() + 1)
	_curtain11.modulate = Color(1, 1, 1, 0.35 + 0.65 * k)
	_curtain11.scale = Vector2(0.75, 0.45 + 0.3 * k)


## 가운데 책상 → 11-4 뭉게
func center11_done() -> void:
	player.frozen = true
	Story11.set_step(self, "c11_mungge")
	_pic11 = _cover_pic("res://art/bg/mungge11.png")
	var lines: Array = []
	for l: Dictionary in scene_lines("11-4"):
		var m: Dictionary = l.duplicate()
		m.erase("cond")          # "막 너머" 줄도 보인다
		lines.append(m)
	_after_talk = func() -> void: _open11()
	box.play(lines)


## 막이 찢어진다: 국장실 문이 열린다. 국장 앞에는 셋이 같이 선다
const BENCH11 := ["minari", "nana", "kkubeok", "lulu"]    ## 국장전: 철수·봉구·돌쇠가 나서고 나머지는 쉰다
func _open11() -> void:
	_drop_pic11()
	_hide_form8()
	_papers11 = 2 * Story11.ORDER.size()
	flags["bench"] = BENCH11.duplicate()
	Story11.set_step(self, "c11_boss1")
	if _curtain11 != null and is_instance_valid(_curtain11):
		var tw := create_tween()
		tw.tween_property(_curtain11, "modulate:a", 0.0, 0.8)
	for c: Node2D in party:
		c.snap_to_leader()
	player.frozen = false
	hud.show_tip("국장실", "붉은 막이 찢어졌다. 골짜기 끝 문으로.")
	_save()


var _resume_scene := ""                     ## 불러온 저장이 2·10장 컷신 도중이었다


func _do_resume_scene() -> void:
	player.frozen = true
	await _wait(0.5)
	match _resume_scene:
		"fest":
			_festival()
		"sign10":
			_sign10()
		"ledger6":
			_ledger_hall()
		"guards7":
			_guards_arrive()
		"meadow8":
			_meadow8_resume()
		"tie9":
			_tie9()
		"room10":
			_room10()
		"close10":
			_close10()
	_resume_scene = ""


const DOOR11 := Vector2(1676, 985)          ## 문서고 국장실 문 앞(archive11 spots.door). 지면 여기서 다시 일어난다
var _resume11 := ""                         ## 불러온 저장이 11장 장면 도중이었다


func _do_resume11() -> void:
	player.frozen = true
	await _wait(0.5)
	match _resume11:
		"mungge":
			center11_done()
		"drawer":
			_gukjang_sit(false)
			_drawer11()                  # 국장은 책상 뒤 의자에(서랍 그림이 화면을 덮는다)
		"dawn":
			_gukjang_sit(false)
			_drawer11_pic_only()
			_dawn11()
	_resume11 = ""


## 11-6 뒤 국장은 책상 뒤 가죽 의자에 앉아 있다: 싸우는 그림(의자 없음)을 숨기고 의자째 그린 그림을 띄운다
const SEAT11_POSE := {                         ## 대본 자세(판, 줄, 칸) → 가죽 의자 그림
	Vector3i(3, 1, 0): "seat_read", Vector3i(3, 1, 1): "seat_read",
	Vector3i(3, 1, 2): "seat_last", Vector3i(3, 1, 3): "seat_drop",
	Vector3i(3, 3, 0): "seat_away", Vector3i(3, 3, 1): "seat_face",
}
var _desk11: Sprite2D
var _seat11: Sprite2D


## 책상 가림판(배경 책상을 가림 지도 모양대로 오린 것): 책상 뒤에 있는 것을 덮는다
func _desk11_put() -> Sprite2D:
	if _desk11 != null and is_instance_valid(_desk11):
		return _desk11
	_desk11 = Sprite2D.new()
	_desk11.texture = load("res://art/gukjang/desk11_cover.png")
	_desk11.centered = false
	_desk11.offset = Vector2(0, -DESK11.size.y)
	_desk11.position = Vector2(DESK11.position.x, DESK11.end.y)    # 아래 끝으로 줄 세우기(책상 뒤 국장보다 앞)
	_actors.add_child(_desk11)
	_props11.append(_desk11)
	return _desk11


## 국장이 책상 뒤 가죽 의자로 가서 앉는다. walk면 책상 옆으로 돌아 걸어간다
func _gukjang_sit(walk: bool) -> void:
	if boss == null or not is_instance_valid(boss):
		return
	_desk11_put()
	_cam_base = Vector2(0, -110)              # 책상 뒤 국장과 일행이 한 화면에 들게
	create_tween().tween_property(_cam, "offset", _cam_base, 0.8)
	if walk and boss.position.distance_to(SEAT11) > 4.0 and (_seat11 == null or not is_instance_valid(_seat11)):
		var sit_pose: Vector3i = boss._pose
		boss.visible = true
		boss.pose(2, 2, 2)                    # 뒷모습으로 걸어간다
		var side := Vector2(SEAT11.x + 150, boss.position.y)
		var tw := create_tween()
		tw.tween_property(boss, "position", side, 0.3)
		tw.tween_property(boss, "position", Vector2(side.x, SEAT11.y), 0.4)
		tw.tween_property(boss, "position", SEAT11, 0.3)
		await tw.finished
		if boss == null or not is_instance_valid(boss):
			return
		if boss._pose == Vector3i(2, 2, 2):
			boss.pose(sit_pose.x, sit_pose.y, sit_pose.z)     # 걷는 동안 대본이 다른 자세를 정하지 않았으면 원래 자세로
	boss.position = SEAT11
	if _seat11 == null or not is_instance_valid(_seat11):
		_seat11 = Sprite2D.new()
		_seat11.centered = false
		_seat11.position = SEAT11_AT
		_actors.add_child(_seat11)
		_props11.append(_seat11)
		_seat11_sync()
		if walk and boss.visible:
			# 걸어온 작은 그림이 의자 그림으로 확 바뀌지 않게 잠깐 겹쳐 흐린다
			_seat11.modulate.a = 0.0
			var tf := create_tween().set_parallel()
			tf.tween_property(_seat11, "modulate:a", 1.0, 0.3)
			tf.tween_property(boss, "modulate:a", 0.0, 0.3)
			await tf.finished
			if boss == null or not is_instance_valid(boss):
				return
			boss.modulate.a = 1.0
	boss.visible = false
	_seat11_sync()


## 앉아 있는 동안: 대본이 정한 자세에 맞는 의자 그림으로
func _seat11_sync() -> void:
	if _seat11 == null or not is_instance_valid(_seat11) or boss == null or not is_instance_valid(boss):
		return
	var p := "res://art/gukjang/%s.png" % SEAT11_POSE.get(boss._pose, "gukjang_seat")
	if not ResourceLoader.exists(p):
		p = SEAT11_PIC
	if _seat11.texture == null or _seat11.texture.resource_path != p:
		_seat11.texture = load(p)
		_seat11.offset = Vector2(-_seat11.texture.get_width() / 2.0, -_seat11.texture.get_height())


## 서랍 장면 그림만(11-8을 다시 틀 때 바탕)
func _drawer11_pic_only() -> void:
	if boss != null and is_instance_valid(boss):
		boss.pose(3, 3, 0)
		boss.hp = 0
		monsters.erase(boss)
	_set_pic11("res://art/bg/drawer11.png")


## 국장실: 국장을 세운다(1단계)
func _boss11_setup() -> void:
	if boss != null and is_instance_valid(boss):
		boss.queue_free()
	boss = Gukjang.new()
	_boss_info = {"kind": "gukjang", "need": "c11_boss1", "trigger": Rect2(), "flag": "boss_gukjang", "scene": "11-5", "before": "", "after": "", "then": ""}
	_actors.add_child(boss)
	boss.setup(_areas["office11"]["spots"]["boss"])
	boss.target = player
	boss.can_walk = func(q: Vector2) -> bool: return player.can_stand(q)
	boss.summon = spawn_monster
	boss.defeated.connect(func(_k: String) -> void: _boss11_phase1_end())
	boss.half.connect(func() -> void: _say_lines11(_lines11_from("체력이 절반")))
	boss.used.connect(_on_boss11_used)
	boss.stamped.connect(_on_boss11_stamped)
	boss.throw_ball.connect(func(from: Vector2, to: Vector2, dmg: int, size: float, ice: bool) -> void:
		_spawn_ball(from, to, dmg, size, ice, boss))
	monsters.append(boss)
	if _papers11 <= 0:
		_papers11 = 2 * Story11.ORDER.size()


const SEAT11 := Vector2(960, 458)           ## 국장실 책상 뒤 가죽 의자(배경 그림 office8)
const SEAT11_PIC := "res://art/gukjang/gukjang_seat.png"   ## 가죽 의자에 앉은 국장(의자째, 배경 의자와 같은 자리)
const SEAT11_AT := Vector2(960, 510)        ## 그 그림의 아래 가운데가 놓일 곳(의자 바닥, 책상 앞판이 덮는다)
const DESK11 := Rect2(852, 452, 218, 122)    ## 책상(서류 더미 포함) 자리: desk11_cover.png가 덮는다


func _boss11_in() -> void:
	player.frozen = true
	player.position = _areas["office11"]["spots"]["fight"]
	player.facing = 6
	_cam.reset_smoothing()
	for c: Node2D in party:
		c.snap_to_leader()
	# 대화 동안 국장은 책상 뒤 자기 의자에 앉아 있다. 배경의 책상 앞판을 잘라 국장 위에 덮는다
	var front: Vector2 = boss.position if boss != null and is_instance_valid(boss) else _areas["office11"]["spots"]["boss"]
	var desk: Sprite2D = null
	var seat: Sprite2D = null
	if boss != null and is_instance_valid(boss):
		boss.position = SEAT11
		# 가죽 의자에 깊이 앉은 그림(의자째)이 있으면 배경 의자 자리에 덮고, 싸우는 국장은 숨긴다
		if ResourceLoader.exists(SEAT11_PIC):
			seat = Sprite2D.new()
			seat.texture = load(SEAT11_PIC)
			seat.centered = false
			seat.offset = Vector2(-seat.texture.get_width() / 2.0, -seat.texture.get_height())
			seat.position = SEAT11_AT
			_actors.add_child(seat)
			_props11.append(seat)
			boss.visible = false
		desk = Sprite2D.new()
		desk.texture = load("res://art/gukjang/desk11_cover.png")   # 배경 책상을 가림 지도 모양대로 오린 것
		desk.centered = false
		desk.offset = Vector2(0, -DESK11.size.y)
		desk.position = Vector2(DESK11.position.x, DESK11.end.y)    # 아래 끝으로 줄 세우기(국장보다 앞)
		_actors.add_child(desk)
		_props11.append(desk)
		_cam_base = Vector2(0, -110)          # 책상 뒤 국장과 일행이 한 화면에 들게
		_cam.offset = _cam_base
	_after_talk = func() -> void:
		player.frozen = false
		if boss != null and is_instance_valid(boss):
			# 의자에서 일어나 책상을 돌아 앞으로 나온다
			boss.pose(2, 2, 0)
			boss.visible = true
			if seat != null and is_instance_valid(seat):
				seat.queue_free()
			var tw := create_tween()
			tw.tween_property(boss, "position", Vector2(SEAT11.x + 150, SEAT11.y), 0.35)
			tw.tween_callback(func() -> void:
				if desk != null and is_instance_valid(desk):
					desk.queue_free())
			tw.tween_property(boss, "position", Vector2(SEAT11.x + 150, front.y), 0.5)
			tw.tween_property(boss, "position", front, 0.35)
			var tc := create_tween()
			tc.tween_property(_cam, "offset", Vector2.ZERO, 1.0)
			_cam_base = Vector2.ZERO
			await tw.finished
			if boss != null and is_instance_valid(boss):
				boss.state = "sleep"
				boss.wake()
		hud.show_tip("반려", "국장이 반려 도장을 찍습니다. 붉은 원이 줄어들면 쿵.\n처리한 서류가 남아 있는 동안은 한 장이 반려 한 번을 받아냅니다. 다 쓰면 그대로 맞습니다.")
	box.play(find_block("11-5", ""))


## 11-5 "싸우는 중"에서 cond가 붙은 줄부터 다음 cond 앞까지
func _lines11_from(cond: String) -> Array:
	var out: Array = []
	var on := false
	for l: Dictionary in find_block("11-5", "싸우는 중"):
		if l.has("cond"):
			if on:
				break
			on = l["cond"] == cond
		if on:
			out.append(l)
	return out


func _say_line11(l: Dictionary) -> void:
	if l.get("t", "") != "say":
		return
	if l.get("who", "") == "국장" and boss != null and is_instance_valid(boss):
		_bubble(boss, l["text"])
		return
	for n: Node2D in npcs:
		if n.who == l.get("who", ""):
			_bubble(n, l["text"])
			return
	_say_line6(l)


func _say_lines11(lines: Array) -> void:
	var k := 0
	var at := area_id
	for l: Dictionary in lines:
		if l.get("t", "") != "say":
			continue
		var line: Dictionary = l
		get_tree().create_timer(0.2 + k * 2.2).timeout.connect(func() -> void:
			if area_id == at and not box.active:
				_say_line11(line))
		k += 1


func _on_boss11_used(what: String) -> void:
	if boss == null or not is_instance_valid(boss):
		return
	match what:
		"stamp":
			if not _said.has("11/stamp"):
				_said["11/stamp"] = true
				_say_lines11(find_block("11-5", "싸움").slice(0, 1))
			if boss.hp < boss.max_hp * 3 / 4 and _party_has("chulsu") != null and not _said.has("11/chulsu"):
				_said["11/chulsu"] = true
				boss.slow = 1.5
				_say_lines11(_lines11_from("침"))
		"throw":
			if not _said.has("11/throw"):
				_said["11/throw"] = true
				_say_lines11(_lines11_from("서류를 날림") + _lines11_from("솥뚜껑으로 막음") + (_lines11_from("옆에서 막음") if _party_has("dolsoe") != null else []))
			elif _party_has("bonggu") != null and not _said.has("11/bonggu"):
				_said["11/bonggu"] = true
				_say_lines11(_lines11_from("맞힘"))


## 반려 도장이 떨어졌다: 처리된 서류가 받아내거나, 그대로 맞는다
func _on_boss11_stamped(at: Vector2) -> void:
	var mk := StampMark.new()
	mk.position = at
	mk.z_index = -4
	_actors.add_child(mk)
	_thud8()
	var d := player.position - at
	if Vector2(d.x, d.y / 0.6).length() > Gukjang.STAMP_R or player.state == "dead":
		return
	if _papers11 > 0:
		_papers11 -= 1
		var s := _prop11("res://art/prop/paper11.png", at + Vector2(0, -60), 1.0)
		var tw := create_tween()
		tw.tween_property(s, "position", at + Vector2(0, 4), 0.35)
		tw.tween_interval(1.2)
		tw.tween_property(s, "modulate:a", 0.0, 0.5)
		tw.tween_callback(s.queue_free)
		_float_text("%s (남은 서류 %d)" % [PAPERS11[_paper11_i % PAPERS11.size()], _papers11], at + Vector2(-90, -80), Color(1, 0.95, 0.75))
		_paper11_i += 1
		if not _said.has("11/kku"):
			_said["11/kku"] = true
			_say_lines11(find_block("11-5", "싸움").filter(func(l: Dictionary) -> bool: return l.get("who", "") == "꾸벅"))
		elif _paper11_i % 4 == 0:
			_say_lines11(find_block("11-5", "싸우는 중").slice(0, 1))
		return
	player.hurt(70, at)


## 1단계 끝: 도장이 멈춘다
func _boss11_phase1_end() -> void:
	player.frozen = true
	for b: Node2D in _balls:
		if is_instance_valid(b):
			b.queue_free()
	_balls.clear()
	await _wait(0.6)
	_after_talk = func() -> void: _boss11_phase2()
	box.play(find_block("11-5", "1단계 끝"))


## 11-6: 기각. 관리국 건물이 일어선다
func _boss11_phase2() -> void:
	player.frozen = true
	Story11.set_step(self, "c11_boss2")
	if boss != null and is_instance_valid(boss):
		boss.pose(3, 0, 1)
		boss.hp = boss.max_hp
	_after_talk = func() -> void: _ult11_next(0)
	box.play(find_block("11-6", ""))


## 궁극기 잇기: 국장이 동료 서류를 읽을 때마다 그 동료가 나선다
func _ult11_split() -> void:
	_ult11_chunks.clear()
	var cur: Array = []
	for l: Dictionary in find_block("11-6", "궁극기 잇기"):
		cur.append(l)
		if l.get("who", "x") == "" and "의 [" in String(l.get("text", "")):
			_ult11_chunks.append(cur)
			cur = []
	_ult11_chunks.append(cur)                 # 마지막: 주인공의 전출 사유와 쓰러뜨림


func _ult11_next(i: int) -> void:
	if _ult11_chunks.is_empty():
		_ult11_split()
	_drop_pic11()
	_hide_form8()
	if i >= ULT11.size() or i >= _ult11_chunks.size() - 1:
		_ult11 = {}
		flags["bench"] = ["bonggu", "minari", "dolsoe", "kkubeok"]
		refresh_cast(false)
		_after_talk = func() -> void: _drawer11()
		box.play(_ult11_chunks[_ult11_chunks.size() - 1])
		return
	var id: String = ULT11[i]
	# 그 동료 혼자 앞에 선다(필살기를 아직 못 익혔어도 이번엔 쓴다)
	flags["bench"] = ULT11.filter(func(x: String) -> bool: return x != id)
	flags["join_lv_" + id] = min(int(flags.get("join_lv_" + id, player.level)), player.level - 5)
	refresh_cast(false)
	for c: Node2D in party:
		c.snap_to_leader()
		c.ult = 100.0
	var chunk: Array = _ult11_chunks[i]
	var talk: Array = chunk.slice(0, chunk.size() - 1)
	_after_talk = func() -> void:
		player.frozen = false
		_ult11 = {"i": i, "t": 0.0, "fired": false, "line": chunk[chunk.size() - 1]["text"]}
		if party.size() > 0:
			_float_text("1번 꾹: %s의 [%s]!" % [party[0].display_name(), party[0].ult_name()], player.global_position + Vector2(-90, -96), Color(1, 0.92, 0.5))
	player.frozen = true
	box.play(talk)


func _ult11_tick(delta: float) -> void:
	_ult11["t"] += delta
	var c: Node2D = party[0] if party.size() > 0 else null
	if not _ult11["fired"]:
		if c != null and c.ult < 50.0 and _ult11.get("used", false):
			_ult11["fired"] = true
			_ult11["t"] = 0.0
		elif _ult11["t"] > 9.0 and c != null:
			give_skill(0)                     # 한참 안 누르면 스스로 나선다
		return
	if _ult11["t"] < 1.0:
		return
	var i: int = _ult11["i"]
	var line: String = _ult11["line"]
	_ult11 = {}
	_float_text(line, player.global_position + Vector2(-80, -110), Color(1, 0.95, 0.6))
	_shake(2.0)
	if boss != null and is_instance_valid(boss):
		_ring_fx(boss.global_position + Vector2(0, -40), 140.0, Color(1, 0.9, 0.6))
		boss.hp = int(boss.max_hp * (1.0 - float(i + 1) / float(ULT11.size() + 1)))
	player.frozen = true
	await _wait(1.4)
	_ult11_next(i + 1)


## 11-7: 맨 아래 서랍
func _drawer11() -> void:
	player.frozen = true
	Story11.set_step(self, "c11_drawer")
	if boss != null and is_instance_valid(boss):
		boss.pose(3, 3, 0)
		boss.hp = 0
		monsters.erase(boss)
	_set_pic11("res://art/bg/drawer11.png")
	_after_talk = func() -> void: _dawn11()
	box.play(find_block("11-7", ""))


## 11-8: 낭독. 해가 뜬다
func _dawn11() -> void:
	player.frozen = true
	Story11.set_step(self, "c11_end")
	var lines: Array = []
	for l: Dictionary in scene_lines("11-8"):
		if "도장 전쟁. 끝" in String(l.get("text", "")):
			continue
		lines.append(l)
	_after_talk = func() -> void: _chapter11_end()
	box.play(lines)


func _chapter11_end() -> void:
	flags["c11_done"] = true
	_save()                                 # 장 끝 글자를 띄우는 동안 꺼도 장을 끝낸 기록은 남게
	player.frozen = true
	_drop_pic11()
	_hide_form8()
	if boss != null and is_instance_valid(boss):
		boss.pose(3, 3, 3)
	_end_text.text = "11장. 도장 전쟁. 끝."
	var tw := create_tween()
	tw.tween_property(_end_text, "modulate:a", 1.0, 1.0)
	tw.tween_interval(3.0)
	tw.tween_property(_end_text, "modulate:a", 0.0, 1.4)
	await tw.finished
	await _fade_to(1.0, 0.8)
	set_night(false)
	await _fade_to(0.0, 0.8)
	player.frozen = false
	_save()
	if not _test:
		_start_ch12()


## 11장 대본의 연출 줄
func _on_page11(p: Dictionary) -> void:
	if not Story11.active(self):
		return
	var t: String = p["text"]
	if p["kind"] != "stage":
		if p["who"] == "" and t.begins_with("\"당사자 진술"):
			if _form8 == null or not is_instance_valid(_form8):
				_show_form8("소환 신청서 · 여백", "print")
		elif p["who"] == "" and t.begins_with("\"처리 결과"):
			_show_form8("보호 요청 · 사유 칸", "note")
		elif p["who"] == "" and t.begins_with("\"전출 신청서"):
			_show_form8("전출 신청서 · 맨 아래 서랍", "print")
		elif p["who"] == "나" and "선배님이 만드신 양식입니다" in t:
			_show_form8("관리국 양식 · 맨 아래 칸", "print")
			_form8.add("\"기각 시에는 건별로 사유를 기재한다.\"")
		elif p["who"] == "국장" and t == "기각.":
			_shake(2.0)
		return
	# 11-1
	if "주인공이 가방에서 서류 한 장을 꺼낸다" in t:
		_show_form8("소환 신청서 · 8-2에서 뽑아 온 것", "print")
		_form8.add("\"신청인: 왕실. 신청 내용: 용사 1명.\"")
		_form8.add("\"비고: 아무나.\"")
	elif "택배 기사가 주인공의 가방을 본다" in t:
		_hide_form8()
	elif "붉은 띠가 한 바퀴 더 감긴다" in t:
		_shake(1.0)
	# 11-2
	elif "문이 등딱지에 걸려 멈춘다" in t:
		_shake(1.5)
	elif "설인이 광장의 분수 물을" in t:
		_ice11(true)
	# 11-3
	elif "돌쇠가 서류를 내려다본다" in t:
		pass
	elif t.begins_with("화염구. 종이 삼만 장"):
		_shake(1.2)
		for n: Node2D in npcs:
			if n.who == "꾸벅":
				_ring_fx(n.global_position, 80.0, Color(1, 0.6, 0.3))
	# 11-4
	elif "뭉게가 뜬다" in t:
		_shake(1.0)
	elif "공책 찢은 종이를 꺼내 높이 든다" in t:
		_show_form8("소환 신청서 · 공책 찢은 종이(원본)", "note")
		_form8.add("\"철회 서명: (없음)\"")
	elif t.begins_with("도장들이 멈춘다"):
		_hide_form8()
	# 11-6
	elif "골짜기가 움직인다" in t:
		_set_pic11("res://art/bg/giant11.png")
		_shake(2.5)
	elif "국장이 책상 위의 서류를 내려다본다" in t:
		_drop_pic11()
		_hide_form8()
		if boss != null and is_instance_valid(boss):
			boss.pose(3, 1, 0)
			_gukjang_sit(true)                  # 대본대로 책상 뒤 가죽 의자로 돌아가 앉는다(손님 의자에 앉지 않게)
	elif "국장이 읽는다. 삼십 년 만에" in t:
		if boss != null and is_instance_valid(boss):
			boss.pose(3, 1, 1)
	elif "건물이 흔들린다" in t:
		_shake(2.5)
	elif "국장이 마지막 한 장을 든다" in t:
		if boss != null and is_instance_valid(boss):
			boss.pose(3, 1, 2)
	elif "국장의 손에서 도장이 떨어진다" in t:
		if boss != null and is_instance_valid(boss):
			boss.pose(3, 1, 3)
		_shake(1.5)
	# 11-7
	elif "국장이 그 종이를 보지 않으려고" in t:
		if boss != null and is_instance_valid(boss):
			boss.pose(3, 3, 0)
	# 11-8
	elif "국장이 손으로 얼굴을 가린다" in t:
		if boss != null and is_instance_valid(boss):
			boss.pose(3, 3, 1)
	elif "높은 창으로 첫 빛이 든다" in t:
		_set_pic11("res://art/bg/dawn11.png")
		_hide_form8()


## 시험: 대화가 끝날 때까지 넘긴다
func _pump11(limit: int = 600) -> void:
	var n := 0
	while n < limit and (box.active or player.frozen):
		if box.active:
			_press("interact")
		await _wait(0.08)
		n += 1


## 시험: 그 자리 둘레에서 설 수 있는 곳
func _near11(at: Vector2) -> Vector2:
	for o: Vector2 in [Vector2(0, 40), Vector2(-50, 0), Vector2(50, 0), Vector2(0, -40), Vector2(-40, 40), Vector2(40, 40)]:
		if player.can_stand(at + o):
			return at + o
	return Vector2.INF


func _run_story11() -> void:
	var out := ProjectSettings.globalize_path("res://").path_join("../_shots")
	await _wait(0.6)
	_start_ch11()
	await _wait(1.6)
	await _shot(out, "p01-줄")
	var n := 0
	while n < 600 and (box.active or player.frozen):
		if box.active:
			_press("interact")
		await _wait(0.08)
		n += 1
		if _form8 != null and is_instance_valid(_form8) and _form8._lines.size() >= 2 and not flags.has("_p2"):
			flags["_p2"] = true
			await _shot(out, "p02-아무나")
	await _skip()
	print("11-1 뒤: 구역 %s, 자리 %s 설 수 있음 %s, 단계 %s, 밤 %s, 같이 %s, 쉬는 %s, 목표 [%s]" % [area_id, player.position.round(), player.can_stand(player.position), Story.step(self), _night != null and _night.visible, str(party.map(func(c: Node2D) -> String: return c.id)), str(_bench()), Story.objective(self).replace("\n", " / ")])
	# 정문: 모래거북
	player.position = GATE11 + Vector2(0, 120)
	await _wait(0.5)
	await _shot(out, "p03-거북")
	await _pump11()
	print("정문 거북 %s" % flags.get("c11_turtle", false))
	load_area("hall")
	await _wait(0.5)
	_hall11_in()
	await _wait(1.0)
	await _pump11()
	await _wait(0.5)
	await _shot(out, "p04-얼음벽")
	print("민원동: 얼음벽 %s, 구멍 설 수 있음 %s, 벽 설 수 있음 %s, 몬스터 %d" % [flags.get("c11_yeti", false), player.can_stand(Vector2(960, HALL11_WALL_Y)), player.can_stand(Vector2(800, HALL11_WALL_Y)), monsters.size()])
	for q: Vector2 in [HALL11_BACK, Vector2(960, 700), SPORE11, JELLY11, Vector2(660, 300), Vector2(1260, 300)]:
		if not player.can_stand(q):
			print("  !! 민원동 %s 에 설 수 없음" % q)
	# 도장 비: 바깥에서 맞으면 돌려보내진다
	player.position = Vector2(1300, 700)
	await _wait(1.2)
	await _shot(out, "p05-도장비")
	await _wait(1.5)
	print("  도장 맞은 뒤 자리 %s (돌아갈 곳 %s)" % [player.position.round(), HALL11_BACK])
	player.position = JELLY11
	await _wait(2.5)
	print("  젤리 위 자리 %s, 붙은 도장 %d" % [player.position.round(), _stuck11.size()])
	await _shot(out, "p06-젤리")
	# 승강기 앞
	for x: Node2D in npcs:
		if x.who == "창구 대리 스테이플":
			player.position = x.position + Vector2(0, 50)
			talk_to(x)
	await _pump11()
	await _wait(1.2)
	await _pump11()
	print("문서고: 구역 %s, 단계 %s, 같이 %d, 목표 [%s]" % [area_id, Story.step(self), party.size(), Story.objective(self).replace("\n", " / ")])
	_desk11_in()
	await _wait(0.8)
	await _shot(out, "p07-창구들")
	await _pump11()
	for id: String in Story11.ORDER:
		var at: Vector2 = Story11.DESKS[id][2]
		if _near11(at) == Vector2.INF:
			print("  !! 창구 %s 둘레에 설 곳이 없음" % id)
	await _shot(out, "p08-문서고")
	for id: String in Story11.ORDER:
		for x: Node2D in npcs:
			if x.who == Story11.DESKS[id][0]:
				player.position = _near11(x.position)
				talk_to(x)
				break
		await _pump11()
		await _wait(0.3)
	print("창구 처리 %d / %d, 서류 %d, 목표 [%s]" % [Story11.done_desks(self), Story11.ORDER.size(), _papers11, Story.objective(self).replace("\n", " / ")])
	await _shot(out, "p09-처리끝")
	for x: Node2D in npcs:
		if x.who == "가운데 책상":
			player.position = x.position + Vector2(0, 50)
			talk_to(x)
	n = 0
	while n < 900 and (box.active or player.frozen):
		if box.active:
			_press("interact")
		await _wait(0.08)
		n += 1
		if _pic11 != null and is_instance_valid(_pic11) and Story.step(self) == "c11_mungge" and not flags.has("_p10"):
			flags["_p10"] = true
			await _wait(0.4)
			await _shot(out, "p10-뭉게")
	print("뭉게 뒤: 단계 %s, 같이 %s" % [Story.step(self), str(party.map(func(c: Node2D) -> String: return c.id))])
	# 국장실
	load_area("office11")
	await _wait(0.3)
	_boss11_in()
	await _pump11()
	await _wait(0.5)
	print("국장 1단계: 보스 %s, 상태 %s, 설 수 있음(싸움 자리) %s, 서류 %d" % [boss != null, boss.state if boss else "-", player.can_stand(player.position), _papers11])
	var saw := {}
	var p0 := _papers11
	n = 0
	while n < 260:
		player.hp = player.max_hp
		saw[boss.state] = true
		if boss.state == "stamp_warn" and not flags.has("_p11"):
			flags["_p11"] = true
			await _wait(0.4)
			await _shot(out, "p11-반려")
		await _wait(0.05)
		n += 1
	print("  본 상태 %s, 받아낸 서류 %d" % [str(saw.keys()), p0 - _papers11])
	boss.take_hit(99999, boss.global_position + Vector2(0, 60), 0.0, "sword")
	n = 0
	while n < 3000 and not flags.get("c11_done", false):
		if box.active:
			_press("interact")
		elif not _ult11.is_empty() and not _ult11["fired"] and party.size() > 0:
			if not flags.has("_p12"):
				flags["_p12"] = true
				await _shot(out, "p12-궁극기차례")
			give_skill(0)
		await _wait(0.08)
		n += 1
		if Story.step(self) == "c11_boss2" and _pic11 != null and is_instance_valid(_pic11) and not flags.has("_p13"):
			flags["_p13"] = true
			await _wait(0.3)
			await _shot(out, "p13-거인")
		if Story.step(self) == "c11_drawer" and _form8 != null and is_instance_valid(_form8) and _form8._lines.size() >= 4 and not flags.has("_p14"):
			flags["_p14"] = true
			await _shot(out, "p14-전출신청서")
		if Story.step(self) == "c11_end" and _pic11 != null and is_instance_valid(_pic11) and "dawn11" in str((_pic11 as TextureRect).texture.resource_path) and not flags.has("_p15"):
			flags["_p15"] = true
			await _shot(out, "p15-해")
	await _skip()
	await _wait(1.0)
	await _shot(out, "p16-끝")
	print("11장 끝: %s, 단계 %s, 구역 %s, 같이 %s, 쉬는 %s, 밤 %s, 궁극기 다 씀 %s" % [flags.get("c11_done", false), Story.step(self), area_id, str(party.map(func(c: Node2D) -> String: return c.id)), str(_bench()), _night != null and _night.visible, _ult11.is_empty()])
	if not flags.get("c11_done", false) or not _ult11.is_empty():
		print("이야기11 실패: 11장을 끝내지 못했다")    # 반복 횟수를 다 써도 끝 줄을 찍던 것: 실패로 알린다
		get_tree().quit(1)
		return
	print("이야기11 끝")
	get_tree().quit()


# ───────────────────────────── 12장. 퇴근 ─────────────────────────────
var _pic12: Control
var _ch12_pending := false               ## 11장을 끝낸 저장을 불러왔다 → 12-1부터
var _props12: Array = []
var _choice12: Control
var _end12 := ""                         ## 고른 엔딩의 이름 줄("THE END. …")


## 11장 끝 → 12-1: 처리 완료
func _start_ch12() -> void:
	player.frozen = true
	await _fade_to(1.0, 0.8)
	for id: String in Story12.ORDER:
		flags[id] = true
	flags["bench"] = Story12.ORDER.duplicate()      # 동료는 모두 문서고에 서 있다
	flags["mungge"] = true
	_update_mungge()
	Story12.set_step(self, "c12_stamp")
	load_area("archive12")
	player.position = Story12.START
	player.facing = 2
	_cam.reset_smoothing()
	player.frozen = true
	_pic12 = _cover_pic("res://art/bg/approve12.png")
	await _fade_to(0.0, 1.0)
	_after_talk = func() -> void: _farewell12()
	box.play(scene_lines("12-1"))


func _drop_pic12() -> void:
	if _pic12 != null and is_instance_valid(_pic12):
		_pic12.queue_free()
	_pic12 = null


func _set_pic12(path: String) -> void:
	hud.show_phone({})
	if _pic12 == null or not is_instance_valid(_pic12):
		_pic12 = _cover_pic(path)
	elif ResourceLoader.exists(path):
		if (_pic12 as TextureRect).texture == null or (_pic12 as TextureRect).texture.resource_path != path:
			Sound.play(PIC_SOUND.get(path.get_file().get_basename(), ""))
		(_pic12 as TextureRect).texture = load(path)
	_pic12.visible = true
	_pic12.modulate = Color.WHITE
	box.get_parent().move_child(_pic12, box.get_index())


## 휴대폰(화면 틀 안)이 보이게 그림을 화면 틀 아래로 내리고 어둡게
func _pic_under_phone12() -> void:
	if _pic12 == null or not is_instance_valid(_pic12):
		return
	_pic12.visible = true
	(_pic12 as TextureRect).texture = load("res://art/bg/home12.png")     # 집에 와서 충전기를 꽂은 밤
	_pic12.modulate = Color(0.45, 0.45, 0.5)
	if _pic12.get_index() > hud.get_index():          # 이미 아래면 그대로(다시 옮기면 한 칸 밀려 위로 간다)
		box.get_parent().move_child(_pic12, hud.get_index())


## 석 달 묵은 단체방 세 줄(8장 대본의 부장 글)
func _chat12() -> Dictionary:
	var ls: Array = []
	for l: Dictionary in scene_lines("8-6"):
		if l.get("cond", "") == "단체방":
			ls.append_array(_phone_wrap(l["text"]))
	return {"from": "팀 단체방 · 석 달 전", "lines": ls if not ls.is_empty() else ["(읽지 않은 메시지 3)"]}


## 구역에 들 때(load_area 끝)
func _ch12_enter() -> void:
	for p: Variant in _props12:
		if is_instance_valid(p):
			(p as Node).queue_free()
	_props12.clear()
	if not Story12.active(self):
		return
	set_night(false)
	if area_id == "archive12" and flags.get("c12_door", false):
		_door12()


func _door12() -> void:
	_props12.append(_prop11("res://art/prop/exitdoor12.png", Story12.DOOR + Vector2(0, 14), 0.9))


## 12-2: 촌장·등대지기 할멈이 온다. 국장이 먼저 문을 지난다
func _farewell12() -> void:
	player.frozen = true
	_drop_pic12()
	_hide_form8()
	Story12.set_step(self, "c12_farewell")
	_after_talk = func() -> void: _desk12_in()
	box.play(scene_lines("12-2"))


## 갑옷을 돌려준다: 출근용 양복으로
func _unarmor12() -> void:
	var g: Dictionary = Shop.gear(self)
	g["armor"] = "suit"
	flags["dawn_armor"] = false
	flags["owned"] = (flags.get("owned", []) as Array).filter(func(x: String) -> bool: return x != "dawn")
	Shop.apply(self)


## 검을 다 돌려준다(새벽빛 검은 철수에게, 나무 검은 동동에게)
func _unsword12() -> void:
	flags["dawn_sword"] = false
	var own: Array = (flags.get("owned", []) as Array).filter(func(x: String) -> bool: return not x in ["dawnsword", "woodsword"])
	flags["owned"] = own
	var g: Dictionary = Shop.gear(self)
	if g["weapon"] in ["dawnsword", "woodsword"]:
		g["weapon"] = "sword4" if "sword4" in own else ("sword3" if "sword3" in own else "sword")
	Shop.apply(self)


## 12-3 첫머리: 주인공이 창구를 차린다
func _desk12_in() -> void:
	player.frozen = true
	_drop_pic12()
	Story12.set_step(self, "c12_desk")
	player.position = Story12.MYDESK + Vector2(0, 30)
	var lines: Array = find_block("12-3", "호명").filter(func(l: Dictionary) -> bool: return not String(l.get("text", "")).begins_with("사만 백십이 건"))
	_after_talk = func() -> void:
		_hide_form8()
		player.frozen = false
		if not flags.get("tip_desk12", false):
			flags["tip_desk12"] = true
			hud.show_tip("문 앞에서", "줄 선 사람에게 말을 걸어 한 건씩 처리하세요. 맡은 물건은 주인에게 돌려줍니다.\n문 앞의 동료 일곱과도 이야기할 수 있습니다(골라서).")
		_save()
	box.play(lines)


func queue12_done(who: String) -> void:
	_hide_form8()
	flags["q12_" + who] = true
	match who:
		"황 사장": items.erase("lid")
		"택배 기사": items.erase("parcel")
		"꼬마 동동":
			items.erase("woodsword")
			_unsword12()
	_float_text("처리 완료", player.global_position + Vector2(-30, -90), Color(1, 0.9, 0.6))
	refresh_cast()
	if who == Story12.LAST:
		var nine: Array = find_block("12-3", "호명").filter(func(l: Dictionary) -> bool: return String(l.get("text", "")).begins_with("사만 백십이 건"))
		player.frozen = true
		_after_talk = func() -> void:
			player.frozen = false
			_save()
		box.play(nine)
	elif Story12.first_done(self) == Story12.FIRST.size():
		_float_text("구 반장이 장부를 들고 돌아왔다", player.global_position + Vector2(-90, -120), Color(0.9, 0.95, 1))
	_save()


func mate12_done(id: String) -> void:
	flags["t12_" + id] = true
	var n := Story12.talked(self)
	_float_text("이야기했다 (%d / 7)" % n, player.global_position + Vector2(-50, -90), Color(0.9, 0.95, 1))
	if n == Story12.ORDER.size():
		_float_text("양식에 칸을 하나 더 그려도 될 것 같다", player.global_position + Vector2(-110, -120), Color(1, 0.9, 0.6))
	_save()


## 12-3 마지막 한 장: 철수가 읽는다
func last12() -> void:
	player.frozen = true
	Story12.set_step(self, "c12_last")
	_after_talk = func() -> void: _choose12()
	box.play(find_block("12-3", "마지막 한 장"))


## 12-4: 어느 칸
func _choose12() -> void:
	player.frozen = true
	var lines: Array = scene_lines("12-4")
	_after_talk = func() -> void: _show_choice12()
	box.play([lines[0]])


func choice12_options() -> Array:
	var out: Array = [["a", "전출 · 원래 세계로 돌아간다"], ["b", "잔류 · 이세계에 남는다"]]
	if Story12.talked(self) >= Story12.ORDER.size():
		out.append(["c", "칸을 하나 더 그린다 · 출퇴근"])
	return out


func _show_choice12() -> void:
	player.frozen = true
	if _choice12 != null and is_instance_valid(_choice12):
		_choice12.queue_free()
	var opts := choice12_options()
	var panel := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.1, 0.08, 0.07, 0.92)
	sb.border_color = Color(0.85, 0.72, 0.45)
	sb.set_border_width_all(2)
	sb.set_content_margin_all(10)
	panel.add_theme_stylebox_override("panel", sb)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	panel.add_child(vb)
	var head := Util.label(14, Color(1, 0.95, 0.8))
	head.text = "어느 칸에 찍을까?"
	vb.add_child(head)
	for k in opts.size():
		var b := Button.new()
		b.text = "%d   %s" % [k + 1, opts[k][1]]
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_override("font", Util.font())
		b.add_theme_font_size_override("font_size", 13)
		var e: String = opts[k][0]
		b.pressed.connect(func() -> void: pick12(e))
		vb.add_child(b)
	var ui: Node = box.get_parent()
	ui.add_child(panel)
	ui.move_child(panel, box.get_index())
	panel.position = Vector2(180, 110)
	panel.custom_minimum_size = Vector2(280, 0)
	_choice12 = panel


func pick12(e: String) -> void:
	if _choice12 != null and is_instance_valid(_choice12):
		_choice12.queue_free()
	_choice12 = null
	_hide_form8()
	flags["ending"] = e
	if e == "c":
		var lines: Array = scene_lines("12-4").filter(func(l: Dictionary) -> bool: return l["t"] == "say" and l["who"] != "")
		_after_talk = func() -> void: _ending12(e)
		box.play(lines)
	else:
		_ending12(e)


## 12-5: 고른 칸의 엔딩
func _ending12(e: String) -> void:
	player.frozen = true
	Sound.scene({"a": ["23_end_return", "20_sad"], "b": ["24_end_stay", "03_elmheim"], "c": ["25_end_commute", "01_theme"]}.get(e, ["01_theme"]))
	Story12.set_step(self, "c12_ending")
	var lines: Array = []
	for l: Dictionary in scene_lines("12-5" + e):
		if String(l.get("text", "")).begins_with("THE END"):
			_end12 = l["text"]
			continue
		if l.get("cond", "") == "단체방":
			var m: Dictionary = l.duplicate()      # "나 (단체방):" 줄은 조건이 아니라 휴대폰에 쓰는 답장
			m.erase("cond")
			m["who"] = "나 (단체방)"
			lines.append(m)
			continue
		lines.append(l)
	_after_talk = func() -> void: _epilogue12()
	box.play(lines)


## 12-6: 맺음 그림
func _epilogue12() -> void:
	player.frozen = true
	_hide_form8()
	_set_pic12("res://art/bg/sign12.png")
	_after_talk = func() -> void: _the_end12()
	box.play(scene_lines("12-6").filter(func(l: Dictionary) -> bool: return not String(l.get("text", "")).begins_with("세 갈래 공통")))


func _the_end12() -> void:
	player.frozen = true
	Sound.scene(["27_ending_song", "26_credits", "01_theme"])
	_hide_form8()
	var parts := _end12.split("\"")
	var name := ("「%s」 엔딩" % parts[1]) if parts.size() >= 3 else ""
	_end_text.text = "THE END\n%s" % name
	var tw := create_tween()
	tw.tween_property(_end_text, "modulate:a", 1.0, 1.2)
	tw.tween_interval(4.0)
	tw.tween_property(_end_text, "modulate:a", 0.0, 1.4)
	await tw.finished
	_end_text.text = "어쩌다 이세계. 끝까지 읽어 주셔서 고맙습니다."
	tw = create_tween()
	tw.tween_property(_end_text, "modulate:a", 1.0, 1.0)
	tw.tween_interval(3.0)
	tw.tween_property(_end_text, "modulate:a", 0.0, 1.2)
	await tw.finished
	await _credits12()
	await _fade_to(1.0, 0.8)
	_drop_pic12()
	hud.show_phone({})
	flags["c12_done"] = true
	flags["bench"] = ["bonggu", "minari", "dolsoe", "kkubeok"]
	Story12.set_step(self, "c12_end")
	load_area("town")
	player.position = _areas["town"].get("start", Vector2(540, 530))
	_cam.reset_smoothing()
	for c: Node2D in party:
		c.snap_to_leader()
	_save()                                 # 마을에 닿자마자: 밝아지는 동안 꺼도 엔딩을 본 기록이 남게
	await _fade_to(0.0, 1.0)
	player.frozen = false
	hud.show_tip("엔딩 뒤에도", "엔딩을 봤습니다. 이세계는 그대로 남아 있어 계속 돌아다닐 수 있습니다.")
	_save()


## 크레딧: 엔딩곡이 끝날 때까지 아래에서 위로 올라간다. 아무 키나 마우스로 건너뛴다.
const CREDITS12 := """어쩌다 이세계 Re


만든 곳
IsekaiCompany


함께 걸은 사람들
철수 · 봉구 · 미나리 · 루루
나나 · 돌쇠 · 꾸벅
그리고 뭉게


엔딩곡
「다녀오겠습니다」
(Suno로 만듦)


배경음악
Suno로 만듦


효과음
ElevenLabs로 만듦
OpenGameArt CC0
artisticdude · rubberduck · Kenney
JaggedStone · TinyWorlds · thimras


글꼴
던파 비트비트체 v2 (네오플)


엔진
Godot Engine
© Juan Linietsky, Ariel Manzur
and contributors (MIT)




그리고

끝까지 읽어 준 당신




다녀와!"""

var _credits_skip := false
var _credits_on := false


func _credits12() -> void:
	var ui: Node = _end_text.get_parent()
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.0)
	dim.size = Vector2(640, 360)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dim.z_index = 22             # 한 장 그림(_cover 5)·검은 막(_fade 20) 위
	ui.add_child(dim)
	var lab := Util.label(14, Color(1, 0.97, 0.85))
	lab.add_theme_color_override("font_outline_color", Color(0.1, 0.08, 0.05))
	lab.add_theme_constant_override("outline_size", 6)
	lab.add_theme_constant_override("line_spacing", -2)
	lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lab.size = Vector2(640, 10)
	lab.text = CREDITS12
	lab.z_index = 23
	ui.add_child(lab)
	lab.reset_size()
	lab.size.x = 640
	var h := lab.get_combined_minimum_size().y
	lab.position = Vector2(0, 360)
	var dur := Sound.music_length() - 18.0 if Sound.music_name() == "27_ending_song" else 0.0
	if dur < 60.0:
		dur = 90.0
	if _test and not "--credits" in OS.get_cmdline_user_args():
		dur = 4.0                    # 장 시험(--story12)에서는 짧게(크레딧만 볼 때는 --credits)
	create_tween().tween_property(dim, "color:a", 0.55, 1.5)
	_credits_skip = false
	_credits_on = true
	var tw := create_tween()
	tw.tween_property(lab, "position:y", 180.0 - h + 8.0, dur)     # 마지막 줄 「다녀와!」가 화면 가운데에서 멈춘다
	tw.tween_interval(4.0)
	while tw.is_running() and not _credits_skip:
		await get_tree().process_frame
	tw.kill()
	_credits_on = false
	var out := create_tween().set_parallel(true)
	out.tween_property(lab, "modulate:a", 0.0, 1.0)
	out.tween_property(dim, "color:a", 0.0, 1.0)
	await out.finished
	lab.queue_free()
	dim.queue_free()


## 시험: 크레딧만 돌려 보고 몇 장 찍는다(-- --credits)
func _run_credits() -> void:
	await get_tree().create_timer(1.0).timeout
	Sound.scene(["27_ending_song", "26_credits"])
	await get_tree().create_timer(1.5).timeout
	print("크레딧 곡: ", Sound.music_name(), " 길이 ", Sound.music_length())
	_credits12()
	for i in 6:
		await get_tree().create_timer(4.0 if i == 0 else 30.0).timeout
		_shot("res://../_shots", "credits_%d" % i)
	_credits_skip = true
	await get_tree().create_timer(2.0).timeout
	print("크레딧 끝: ", _credits_on)
	get_tree().quit()


## 12장 대본의 연출 줄
func _on_page12(p: Dictionary) -> void:
	if not Story12.active(self):
		return
	var t: String = p["text"]
	if p["kind"] != "stage":
		if p["who"] == "철수" and t.begins_with("\"") and _form8 != null and is_instance_valid(_form8):
			_form8.add(t)
		elif p["who"] == "나 (단체방)":
			_pic_under_phone12()
			hud.show_phone({"notes": [{"from": "팀 단체방 · 답장 보냄", "lines": _phone_wrap(t)}]})   # 답장만(길어서 대화창에 가리지 않게)
		elif p["who"] == "" and t.begins_with("\"산재 처리 신청서"):
			if _form8 == null or not is_instance_valid(_form8):
				_show_form8("산재 처리 신청서", "print")     # 이 줄은 _on_page8이 종이 위에 적는다
		elif p["who"] == "나" and t.begins_with("접수했습니다. 그리고 승인합니다") and _form8 != null and is_instance_valid(_form8):
			_form8.add("신청인: 촌장 (엘름하임)")
			_form8.add("내용: 밭에서 일하다 허리를 삐끗함")
			_form8.add("승인 사유: 일하다 다쳤음. 누가 책임져야 함.")
		return
	# 12-1
	if "볼펜으로 먼저 쓴다" in t:
		_show_form8("전출 신청서 · 윤정호 · 승인 칸", "print")
	elif t.begins_with("쿵"):
		_shake(1.6)
		if _form8 != null and is_instance_valid(_form8) and "산재" in str(_form8.title):
			_form8.add("처리 완료.")
	elif t.begins_with("문서고 전체가 울린다"):
		_shake(2.0)
	elif t.begins_with("광장의 호명판"):
		_hide_form8()
		_set_pic12("res://art/bg/callboard12.png")
	elif "문서고 맨 안쪽 벽이 갈라진다" in t:
		_drop_pic12()
		_shake(2.0)
		if not flags.get("c12_door", false):
			flags["c12_door"] = true
			_door12()
	# 12-2
	elif "낡은 곡식 장부를 꺼내" in t:
		items.erase("ledger")
	elif "주인공이 갑옷을 벗는다" in t:
		_unarmor12()
	elif "새벽빛이 냄비 투구에 비친다" in t:
		flags["dawn_sword"] = false
	elif t.begins_with("돌아선다. 모두에게 허리를 숙인다"):
		_set_pic12("res://art/bg/farewell12.png")
	elif t.begins_with("책상 조각 위에 사원증 하나가 남았다"):
		_drop_pic12()
		flags["c12_gone"] = true
		refresh_cast()
	# 12-3
	elif "주인공이 전출 신청서 양식을 든다" in t:
		_show_form8("전출 신청서 양식 · 결재란", "print")
	elif t.begins_with("철수가 창구 안쪽에 앉는다"):
		for n: Node2D in npcs:
			if n.who == "철수":
				n.position = Story12.MYDESK + Vector2(0, -6)
		_show_form8("전출 신청서 · 40,113", "print")
	elif t.begins_with("철수가 양식의 세 칸을"):
		if _form8 != null and is_instance_valid(_form8):
			_form8.add("전출 / 잔류 / 보류")
	# 12-5a·12-5c
	elif t.begins_with("막차") and not "답장을 쓴다" in t:     # 출퇴근 엔딩의 "막차. 종점. … 답장을 쓴다."는 단체방부터
		_hide_form8()
		_set_pic12("res://art/bg/subway.png")
	elif t.begins_with("빈집"):
		_set_pic12("res://art/bg/home12.png")
	elif t.begins_with("단체방. 세 줄") or "답장을 쓴다" in t:
		_pic_under_phone12()
		hud.show_phone({"notes": [_chat12()]})
	elif t.begins_with("전송"):
		_set_pic12("res://art/bg/home12.png")
	elif t.begins_with("아침. 유리문 앞") or t.begins_with("아침. 회사 앞"):
		_set_pic12("res://art/bg/office_front12.png")
	elif t.begins_with("금요일 저녁. 편의점"):
		_set_pic12("res://art/bg/chicken12.png")
	elif "제 몸에서 작고 반짝이는 것을 떼어" in t:
		_float_text("안개 핵을 받았다", player.global_position + Vector2(-50, -90), Color(0.85, 0.9, 1))
	# 12-5b
	elif t.begins_with("엘름하임. 게시판 앞"):
		_set_pic12("res://art/bg/board12.png")
	elif t.begins_with("하늘에 무지개"):
		_set_pic12("res://art/bg/rainbow12.png")
	# 12-5c
	elif t.begins_with("주인공이 문을 연다. 닫지 않는다") or t.begins_with("월요일 새벽"):
		_hide_form8()
		_set_pic12("res://art/bg/opendoor12.png")
	elif t.begins_with("문서고. 종이의 골짜기는"):
		_set_pic12("res://art/bg/friday12.png")


## 시험: 대화가 끝날 때까지 넘기며, 처음 보는 그림마다 한 장씩 찍는다
func _pump12(out: String, shots: Dictionary, limit: int = 1500) -> void:
	var n := 0
	while n < limit and (box.active or player.frozen) and (_choice12 == null or not is_instance_valid(_choice12)):
		if box.active and box._i < box._pages.size():
			var pt: String = str(box._pages[box._i].get("text", ""))
			for key: String in ["산재 처리, 제가 만들겠습니다", "산재 처리는 여전히 안 되네"]:
				if pt.begins_with(key) and not flags.has("_s_" + key):
					flags["_s_" + key] = true
					await _wait(0.9)
					await _shot(out, "q-" + key.substr(0, 9).replace(" ", "").replace(",", ""))
		if _form8 != null and is_instance_valid(_form8) and "산재" in str(_form8.title) and not flags.has("_s_form" + str(flags.get("ending", ""))):
			flags["_s_form" + str(flags.get("ending", ""))] = true
			await _wait(0.4)
			await _shot(out, "q-산재" + str(flags.get("ending", "")))
		if _form8 != null and is_instance_valid(_form8) and "산재" in str(_form8.title) and _form8._lines.size() >= 5 and not flags.has("_s_form2" + str(flags.get("ending", ""))):
			flags["_s_form2" + str(flags.get("ending", ""))] = true
			await _wait(0.5)
			await _shot(out, "q-산재승인" + str(flags.get("ending", "")))
		if hud.phone_open() and box.active and box._i < box._pages.size() and str(box._pages[box._i].get("who", "")) == "나 (단체방)" and not flags.has("_s_reply" + str(flags.get("ending", ""))):
			flags["_s_reply" + str(flags.get("ending", ""))] = true
			await _wait(0.5)                      # 답장이 써지는 동안(넘기지 않고)
			await _shot(out, "q-답장" + str(flags.get("ending", "")))
		if box.active:
			_press("interact")
		await _wait(0.08)
		n += 1
		if _pic12 != null and is_instance_valid(_pic12) and _pic12.visible:
			var path: String = str((_pic12 as TextureRect).texture.resource_path).get_file().get_basename()
			if shots.has(path) and not flags.has("_s_" + path + str(flags.get("ending", ""))):
				flags["_s_" + path + str(flags.get("ending", ""))] = true
				await _wait(0.3)
				await _shot(out, shots[path] + str(flags.get("ending", "")))
		if hud.phone_open() and not flags.has("_s_phone" + str(flags.get("ending", ""))):
			flags["_s_phone" + str(flags.get("ending", ""))] = true
			await _wait(0.3)
			await _shot(out, "q-폰" + str(flags.get("ending", "")))


func _run_story12() -> void:
	var out := ProjectSettings.globalize_path("res://").path_join("../_shots")
	await _wait(0.6)
	_start_ch12()
	await _wait(1.6)
	var shots := {"approve12": "q01-처리완료", "callboard12": "q02-호명판", "farewell12": "q04-작별",
		"subway": "q10-막차", "home12": "q11-빈집", "office_front12": "q12-회사앞", "chicken12": "q13-치킨",
		"board12": "q14-게시판", "rainbow12": "q15-무지개", "opendoor12": "q16-열어둔문", "friday12": "q17-금요일", "sign12": "q18-안내소"}
	await _pump12(out, shots)
	await _skip()
	print("12-2 뒤: 구역 %s, 단계 %s, 문 %s, 국장 떠남 %s, 갑옷 %s, 검 %s, 짐 %s, 목표 [%s]" % [area_id, Story.step(self), flags.get("c12_door", false), flags.get("c12_gone", false),
		Shop.gear(self)["armor"], Shop.gear(self)["weapon"], str(items.keys()), Story.objective(self).replace("\n", " / ")])
	await _shot(out, "q03-문앞")
	for who: String in Story12.FIRST + [Story12.LAST]:
		var found := false
		for x: Node2D in npcs:
			if x.who == who:
				found = true
				var at := _near11(x.position)
				if at == Vector2.INF:
					print("  !! %s 둘레에 설 곳이 없음 %s" % [who, x.position])
					at = x.position + Vector2(0, 30)
				player.position = at
				talk_to(x)
				break
		if not found:
			print("  !! 줄에 %s 없음" % who)
		await _pump11()
		await _wait(0.3)
		if who == "한결":
			await _shot(out, "q05-줄")
	print("줄 처리: %d / %d, 구 반장 %s, 짐 %s, 검 %s, 목표 [%s]" % [Story12.first_done(self), Story12.FIRST.size(), flags.get("q12_구 반장", false), str(items.keys()), Shop.gear(self)["weapon"], Story.objective(self).replace("\n", " / ")])
	for id: String in Story12.ORDER:
		for x: Node2D in npcs:
			if x.who == Story12.MATES[id][0]:
				var at := _near11(x.position)
				if at == Vector2.INF:
					print("  !! %s 둘레에 설 곳이 없음" % id)
					at = x.position + Vector2(0, 30)
				player.position = at
				talk_to(x)
				break
		await _pump11()
		await _wait(0.2)
	print("동료 이야기 %d / 7" % Story12.talked(self))
	await _shot(out, "q06-동료끝")
	for x: Node2D in npcs:
		if x.who == "내 창구":
			player.position = _near11(x.position) if _near11(x.position) != Vector2.INF else x.position + Vector2(0, 30)
			talk_to(x)
	var n := 0
	while n < 900 and (_choice12 == null or not is_instance_valid(_choice12)):
		if box.active:
			_press("interact")
		await _wait(0.08)
		n += 1
		if _form8 != null and is_instance_valid(_form8) and _form8._lines.size() >= 5 and not flags.has("_q07"):
			flags["_q07"] = true
			await _shot(out, "q07-철수낭독")
	await _wait(0.4)
	await _shot(out, "q08-고르기")
	print("고르기: 칸 %s" % str(choice12_options().map(func(o: Array) -> String: return o[0])))
	var keep_flags: Dictionary = flags.duplicate(true)
	var keep_items: Dictionary = items.duplicate(true)
	var ends: Array = ["a", "b", "c"]
	for e0: String in ["a", "b", "c"]:
		if ("--ending=" + e0) in OS.get_cmdline_user_args():
			ends = [e0]
	for e: String in ends:
		if e != ends[0]:
			flags = keep_flags.duplicate(true)
			items = keep_items.duplicate(true)
			_end12 = ""
			refresh_cast(false)
			load_area("archive12")
			player.position = Story12.START
			_show_choice12()
			await _wait(0.3)
		pick12(e)
		await _pump12(out, shots, 3000)
		var m := 0
		while m < 300 and not flags.get("c12_done", false):
			await _wait(0.1)
			m += 1
		await _wait(0.5)
		await _shot(out, "q19-끝" + e)
		print("엔딩 %s: 끝 %s, 이름 [%s], 단계 %s, 구역 %s, 같이 %s, 밤 %s" % [e, flags.get("c12_done", false), _end12, Story.step(self), area_id,
			str(party.map(func(c: Node2D) -> String: return c.id)), _night != null and _night.visible])
	print("이야기12 끝")
