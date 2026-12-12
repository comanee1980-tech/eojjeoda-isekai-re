extends RefCounted
## 여러 곳에서 쓰는 작은 것들: 글꼴, 입력 등록, 저장, 자료 읽기.

const SAVE_PATH := "user://save.json"     ## 예전 한 칸 저장(처음 켤 때 1번 칸으로 옮긴다)
const SLOTS := 3
const SAVE_VERSION := 1

static var _font: Font
static var slot := 1           ## 지금 쓰는 저장 칸(첫 화면에서 고름)
static var fresh := false      ## 첫 화면에서 「새로 시작」을 골랐다
static var from_title := false ## 첫 화면에서 칸을 골라 들어왔다(그러면 시험 인자 --new는 안 본다)
static var new_asked := false  ## 「처음부터실행」의 칸 고르기를 이미 열었다


## 한글 글꼴: 던파 비트비트체 v2(네오플, fonts/DNFBitBitv2.ttf). 없는 글자는 맑은 고딕으로.
## 처음 부를 때 모든 화면 부품의 기본 글꼴(ThemeDB.fallback_font)로도 정한다.
static func font() -> Font:
	if _font == null:
		var sys := SystemFont.new()
		sys.font_names = PackedStringArray(["Malgun Gothic", "맑은 고딕", "Noto Sans CJK KR", "sans-serif"])
		var f: Font = load("res://fonts/DNFBitBitv2.ttf") if ResourceLoader.exists("res://fonts/DNFBitBitv2.ttf") else null
		if f == null:
			_font = sys
		else:
			f.fallbacks = [sys]
			_font = f
		ThemeDB.fallback_font = _font
	return _font


static func label(size: int, color: Color = Color.WHITE) -> Label:
	var l := Label.new()
	l.add_theme_font_override("font", font())
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l


## 조작 키를 등록한다. 프로젝트 설정 파일 대신 여기서 한다.
static func register_input() -> void:
	font()                                   # 기본 글꼴도 여기서 정해 둔다(첫 화면·게임 둘 다 처음에 부름)
	var keys := {
		"move_left": [KEY_A, KEY_LEFT],
		"move_right": [KEY_D, KEY_RIGHT],
		"move_up": [KEY_W, KEY_UP],
		"move_down": [KEY_S, KEY_DOWN],
		"interact": [KEY_F, KEY_ENTER],
		"attack": [KEY_J],
		"roll": [KEY_SPACE],
		"run": [KEY_SHIFT],
		"show_walls": [KEY_F3],
		"skill_1": [KEY_Q],
		"skill_2": [KEY_E],
		"skill_3": [KEY_R],
		"help": [KEY_F1, KEY_H],
		"potion": [KEY_C],
		"order_3": [KEY_3],
		"lineup": [KEY_V],
		"quest": [KEY_L],
		"fullscreen": [KEY_F11],
		"winsize": [KEY_F10],
		"close": [KEY_ESCAPE],
		"bag": [KEY_I],
		"map": [KEY_M],
		"auto": [KEY_T],
		"order_1": [KEY_1],
		"order_2": [KEY_2],
		"order_4": [KEY_4],
		"order_5": [KEY_5],
		"order_6": [KEY_6],
		"order_7": [KEY_7],
	}
	for action: String in keys:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		for k: int in keys[action]:
			var ev := InputEventKey.new()
			ev.physical_keycode = k
			InputMap.action_add_event(action, ev)
	# 마우스 왼쪽도 베기
	var mb := InputEventMouseButton.new()
	mb.button_index = MOUSE_BUTTON_LEFT
	InputMap.action_add_event("attack", mb)


static func read_json(path: String) -> Variant:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		push_error("못 읽음: " + path)
		return null
	return JSON.parse_string(f.get_as_text())


## 체험판(1~2장): 내보낼 때 "demo" 기능을 켠 판, 또는 시험용 "-- --as-demo"
static func is_demo() -> bool:
	return OS.has_feature("demo") or "--as-demo" in OS.get_cmdline_user_args()


## 저장의 몇 장째인가(단계 이름 cN_… 또는 끝낸 장으로)
static func chapter_of(flags: Dictionary) -> int:
	var st: String = flags.get("step", "")
	if st.begins_with("c") and st.find("_") > 1 and st.substr(1, st.find("_") - 1).is_valid_int():
		return int(st.substr(1, st.find("_") - 1))
	var n := 1
	for k in range(1, 13):
		if flags.get("c%d_done" % k, false):
			n = mini(k + 1, 12)
	return n


## 체험판에서 더 갈 수 없는 저장인가(2장을 끝냈다)
static func demo_over(flags: Dictionary) -> bool:
	return flags.get("step", "") == "c2_end" or chapter_of(flags) >= 3


static func save_path(k: int = 0) -> String:
	return ("user://demo_save%d.json" if is_demo() else "user://save%d.json") % (k if k > 0 else slot)


## 예전 save.json이 있고 1번 칸이 정말 비었으면(본 파일·백업·임시 파일 모두 없음) 1번 칸으로 옮긴다(원래 파일은 그대로 둔다).
static func migrate_save() -> void:
	if is_demo() or not FileAccess.file_exists(SAVE_PATH):
		return
	var p := save_path(1)
	for q: String in [p, p + ".bak", p + ".tmp"]:
		if FileAccess.file_exists(q):
			return
	if save_valid(JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))):
		DirAccess.copy_absolute(SAVE_PATH, p)


## 저장: 임시 파일에 쓰고 다시 읽어 확인한 뒤 바꿔 넣는다. 예전 것은 .bak으로 남긴다. 실패하면 false.
static func save_game(data: Dictionary) -> bool:
	data["version"] = SAVE_VERSION
	data["saved_at"] = Time.get_datetime_string_from_system(false, true)
	var path := save_path()
	var tmp := path + ".tmp"
	var text := JSON.stringify(data)
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		push_error("저장 못 함(열기): %s %s" % [tmp, error_string(FileAccess.get_open_error())])
		return false
	f.store_string(text)
	f.close()
	var back: Variant = JSON.parse_string(FileAccess.get_file_as_string(tmp))
	if not save_valid(back):
		push_error("저장 못 함(확인): " + tmp)
		DirAccess.remove_absolute(tmp)
		return false
	if FileAccess.file_exists(path) and not save_valid(JSON.parse_string(FileAccess.get_file_as_string(path))):
		DirAccess.remove_absolute(path)     # 깨진 본 파일은 백업으로 옮기지 않는다(마지막 정상 백업을 지킨다)
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path + ".bak")
		if DirAccess.rename_absolute(path, path + ".bak") != OK:
			push_error("저장 못 함(백업): " + path)
			DirAccess.remove_absolute(tmp)
			return false
	if DirAccess.rename_absolute(tmp, path) != OK:
		push_error("저장 못 함(바꿔 넣기): " + path)
		if FileAccess.file_exists(path + ".bak") and not FileAccess.file_exists(path):
			DirAccess.rename_absolute(path + ".bak", path)
		return false
	return true


## 불러오기: 본 파일이 깨졌으면 바로 전 것(.bak)으로
static func load_game(k: int = 0) -> Dictionary:
	var path := save_path(k)
	for p: String in [path, path + ".bak"]:
		if FileAccess.file_exists(p):
			var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(p))
			if save_valid(d):
				return d
	return {}


## 쓸 수 있는 저장인가: 읽을 때와 저장 직후 확인에 같은 기준을 쓴다
static func save_valid(d: Variant) -> bool:
	if not d is Dictionary:
		return false
	var fl: Variant = (d as Dictionary).get("flags")
	if not fl is Dictionary or not (fl as Dictionary).get("step") is String:
		return false
	var st: String = (fl as Dictionary)["step"]
	if not (st in load("res://world/story.gd").STEPS or st == "free"):
		return false
	var dd: Dictionary = d
	# 꼭 있어야 하는 것: 구역·레벨·좌표 한 쌍(저장할 때 늘 같이 쓴다)
	if not dd.get("area") is String:
		return false
	for k: String in ["level", "x", "y"]:
		if not (dd.get(k) is float or dd.get(k) is int):
			return false
	# 있으면 모양이 맞아야 하는 것(불러오는 쪽이 그 모양으로 쓴다)
	for k: String in ["gold", "exp", "play_sec", "version"]:
		if dd.has(k) and not (dd[k] is float or dd[k] is int):
			return false
	for k: String in ["items", "learned", "kills", "talked"]:
		if dd.has(k) and not dd[k] is Dictionary:
			return false
	if dd.has("saved_at") and not dd["saved_at"] is String:
		return false
	return true


## 그 칸에 파일은 있는데 읽을 수 없다(빈 칸과 구별)
static func save_broken(k: int) -> bool:
	var path := save_path(k)
	return (FileAccess.file_exists(path) or FileAccess.file_exists(path + ".bak")) and load_game(k).is_empty()


static func erase_save(k: int) -> void:
	for p: String in [save_path(k), save_path(k) + ".bak", save_path(k) + ".tmp"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)


## 플레이 시간 글: 3725초 -> "1시간 2분", 300초 -> "5분"
static func play_time(sec: float) -> String:
	var m := int(sec / 60.0)
	if m < 60:
		return "%d분" % m
	return "%d시간 %d분" % [m / 60, m % 60]


## 앞말의 받침에 맞춰 조사를 붙인다. josa("회전 베기", "을", "를") -> "회전 베기를"
static func josa(word: String, with_batchim: String, without: String) -> String:
	if word.is_empty():
		return word + without
	var c := word.unicode_at(word.length() - 1)
	if c < 0xAC00 or c > 0xD7A3:
		return word + without
	return word + (with_batchim if (c - 0xAC00) % 28 != 0 else without)


## 물건 아이콘 판(art/item/items.png, 4×3 칸, 칸마다 32px)의 자리
const ITEM_ICON := {"pot": 0, "jelly": 1, "carrot": 2, "honey": 3, "ball": 4, "glasses": 5, "kite": 6, "sword": 7,
	"gold": 8, "bag": 9, "map": 10, "phone": 11}


## 장비 아이콘(art/item/gear.png, 32px 칸이 가로로)
const GEAR_ICON := {"sword2": 0, "vest": 1, "suit": 2, "sword3": 3, "desert": 4, "sword4": 5, "dawn": 6, "dawnsword": 7}


## 2장 물건은 몬스터 판 마지막 줄에 같이 그려 두었다(64px 칸): 그림, 열
const DROP_ICON := {"herb": 0, "spore": 1, "cap": 2, "collar": 3, "diary": 4, "hat": 5, "nose": 6, "feather": 7, "crystal": 8, "pearl": 9, "ember": 10,
	"garlic": 11, "tusk": 12, "sheet": 13, "ticket": 14, "lunch": 15, "lid": 16, "parcel": 17, "pen": 18,
	"reason": 19, "rstamp": 20, "receipt": 21, "files": 22, "flag": 23, "liftkey": 24, "wing": 25, "dkey": 26,
	"anyone": 27, "mform": 28, "scrap": 29, "idcard": 30, "cert": 31, "envelope": 32, "deadphone": 33, "bigstamp": 34,
	"cflower": 35, "compass": 36, "rod": 37, "sting": 38,
	"woodsword": 39, "ledger": 40, "coin9": 41, "kkongi": 42, "pothelm": 43, "mbottle": 44, "letter9": 45, "idback": 46}     ## art/item/drops.png(32px 칸, tools/make_drop_icons.py)


static func item_icon(id: String) -> AtlasTexture:
	if DROP_ICON.has(id):
		var d := AtlasTexture.new()
		d.atlas = load("res://art/item/drops.png")
		d.region = Rect2(int(DROP_ICON[id]) * 32, 0, 32, 32)
		return d
	if GEAR_ICON.has(id) and ResourceLoader.exists("res://art/item/gear.png"):
		var g := AtlasTexture.new()
		g.atlas = load("res://art/item/gear.png")
		g.region = Rect2(int(GEAR_ICON[id]) * 32, 0, 32, 32)
		return g
	if not ITEM_ICON.has(id) or not ResourceLoader.exists("res://art/item/items.png"):
		return null
	var at := AtlasTexture.new()
	at.atlas = load("res://art/item/items.png")
	var n: int = ITEM_ICON[id]
	at.region = Rect2((n % 4) * 32, (n / 4) * 32, 32, 32)
	return at


## 퇴치 의뢰에 붙이는 몬스터 아이콘(art/item/monsters.png, 32px 칸이 가로로)
const MON_ICON := {"slime": 0, "rat": 1, "bee": 2, "poison": 3, "roar": 4, "treant": 5,
	"cactus": 6, "scorp": 7, "snow": 8, "penguin": 9, "icebat": 10, "lakeslime": 11, "crab": 12, "wisp": 13,
	"boar": 14, "paper": 15, "ticket": 16, "mimic": 17, "silver": 18}
