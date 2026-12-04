extends RefCounted
## 화면 크기: F11 전체 화면 켜고 끄기, F10 창 크기 바꾸기(1280×720 → 1920×1080 → 2560×1440).
## 게임은 안에서 640×360으로 그리고 정수 배로만 키운다(도트가 뭉개지지 않게). 고른 것은 user://settings.json에 남는다.

const PATH := "user://settings.json"
const SIZES := [Vector2i(1280, 720), Vector2i(1920, 1080), Vector2i(2560, 1440)]


static func _load() -> Dictionary:
	if not FileAccess.file_exists(PATH):
		return {}
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	return d if d is Dictionary else {}


static func _store(d: Dictionary) -> void:
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(d))


## 길 안내(땅의 화살표): 켜고 끄기. settings.json의 "guide"에 남는다(처음엔 켜짐)
static var _guide := -1
static func guide_on() -> bool:
	if _guide < 0:
		_guide = 1 if _load().get("guide", true) else 0
	return _guide == 1


static func toggle_guide() -> String:
	_guide = 0 if guide_on() else 1
	var d := _load()
	d["guide"] = _guide == 1
	_store(d)
	return "길 안내 켬" if _guide == 1 else "길 안내 끔"


## 게임을 켤 때: 지난번 고른 크기와 전체 화면을 되살린다.
static func apply_saved() -> void:
	var d := _load()
	if d.get("fullscreen", false):
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		_set_size(int(d.get("size", best_size())))


## 모니터(작업 표시줄·창 제목줄 빼고)에 들어가는 가장 큰 창
static func best_size() -> int:
	var screen: Vector2i = DisplayServer.screen_get_usable_rect().size
	var k := 0
	for i in SIZES.size():
		if SIZES[i].x <= screen.x and SIZES[i].y + 40 <= screen.y:
			k = i
	return k


static func toggle_fullscreen() -> String:
	var d := _load()
	var on: bool = DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_FULLSCREEN
	if on:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		_set_size(int(d.get("size", best_size())))
	d["fullscreen"] = on
	_store(d)
	return "전체 화면" if on else "창 화면"


static func next_size() -> String:
	var d := _load()
	if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		d["fullscreen"] = false
	var k: int = (int(d.get("size", best_size())) + 1) % SIZES.size()
	# 모니터보다 큰 창은 건너뛴다
	var screen: Vector2i = DisplayServer.screen_get_usable_rect().size
	var tries := 0
	while (SIZES[k].x > screen.x or SIZES[k].y + 40 > screen.y) and tries < SIZES.size():
		k = (k + 1) % SIZES.size()
		tries += 1
	d["size"] = k
	_store(d)
	_set_size(k)
	return "창 %d×%d" % [SIZES[k].x, SIZES[k].y]


static func _set_size(k: int) -> void:
	k = clampi(k, 0, SIZES.size() - 1)
	var s: Vector2i = SIZES[k]
	var screen := DisplayServer.screen_get_usable_rect()
	if s.x > screen.size.x or s.y + 40 > screen.size.y:
		s = SIZES[best_size()]
	DisplayServer.window_set_size(s)
	DisplayServer.window_set_position(screen.position + (screen.size - s) / 2)
