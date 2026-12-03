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


## 게임을 켤 때: 지난번 고른 크기와 전체 화면을 되살린다.
static func apply_saved() -> void:
	var d := _load()
	if d.get("fullscreen", false):
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		_set_size(int(d.get("size", 0)))


static func toggle_fullscreen() -> String:
	var d := _load()
	var on: bool = DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_FULLSCREEN
	if on:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		_set_size(int(d.get("size", 0)))
	d["fullscreen"] = on
	_store(d)
	return "전체 화면" if on else "창 화면"


static func next_size() -> String:
	var d := _load()
	if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		d["fullscreen"] = false
	var k: int = (int(d.get("size", 0)) + 1) % SIZES.size()
	# 모니터보다 큰 창은 건너뛴다
	var screen: Vector2i = DisplayServer.screen_get_usable_rect().size
	var tries := 0
	while (SIZES[k].x > screen.x or SIZES[k].y > screen.y) and tries < SIZES.size():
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
	if s.x > screen.size.x or s.y > screen.size.y:
		s = SIZES[0]
	DisplayServer.window_set_size(s)
	DisplayServer.window_set_position(screen.position + (screen.size - s) / 2)
