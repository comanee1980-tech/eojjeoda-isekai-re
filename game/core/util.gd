extends RefCounted
## 여러 곳에서 쓰는 작은 것들: 글꼴, 입력 등록, 저장, 자료 읽기.

const SAVE_PATH := "user://save.json"
const SAVE_VERSION := 1

static var _font: Font


## 한글 글꼴. 지금은 윈도우의 맑은 고딕을 쓴다(나중에 게임에 넣을 글꼴로 바꿀 곳).
static func font() -> Font:
	if _font == null:
		var f := SystemFont.new()
		f.font_names = PackedStringArray(["Malgun Gothic", "맑은 고딕", "Noto Sans CJK KR", "sans-serif"])
		_font = f
	return _font


static func label(size: int, color: Color = Color.WHITE) -> Label:
	var l := Label.new()
	l.add_theme_font_override("font", font())
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l


## 조작 키를 등록한다. 프로젝트 설정 파일 대신 여기서 한다.
static func register_input() -> void:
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


static func save_game(data: Dictionary) -> void:
	data["version"] = SAVE_VERSION
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))


static func load_game() -> Dictionary:
	if not FileAccess.file_exists(SAVE_PATH):
		return {}
	var d: Variant = read_json(SAVE_PATH)
	return d if d is Dictionary else {}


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
