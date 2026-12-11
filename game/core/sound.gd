extends RefCounted
## 소리 장치. 어디서든 Sound.play("이름")으로 효과음, Sound.music("이름")으로 배경음악.
## 효과음 이름은 파일 이름에서 끝 숫자를 뗀 것: sound/sfx/swing1~3.mp3 → "swing"(셋 중 하나를 고름), sound/gen/slime.mp3 → "slime".
## 음악은 sound/bgm/<이름>.ogg(수노 WAV를 tools/import_bgm.py로 바꾼 것, _a·_b 두 버전이면 번갈아). 파일이 없으면 조용히 넘어간다.
## 크기는 전체·음악·효과음 셋을 따로(0~100%, 10%씩) 정하고 각각 끌 수도 있다(ui/sound_panel.gd, 게임 중 F9).
## user://settings.json의 "vol_master"·"vol_music"·"vol_sfx"와 "mute_…"에 남는다.

const DIRS := ["res://sound/sfx", "res://sound/gen"]
const BGM := "res://sound/bgm"
const KINDS := ["master", "music", "sfx"]
const ONCE := ["27_ending_song"]          ## 되풀이하지 않고 한 번만 트는 곡(노래 엔딩곡)
const POOL := 12

static var _node: Node
static var _index := {}        # 이름 → [경로, ...]
static var _cache := {}        # 경로 → AudioStream
static var _last := {}         # 이름 → 마지막으로 낸 때(같은 소리가 한 틱에 겹치지 않게)
static var _players: Array = []
static var _next := 0
static var _bgm: Array = []    # 음악 플레이어 둘(번갈아 겹쳐 바꿈)
static var _bgm_on := 0
static var _fades: Array = []    # 지금 겹쳐 바꾸는 중인 트윈들
static var _bgm_name := ""
static var _vol := {}           # 종류 → 0.0~1.0
static var _mute := {}          # 종류 → 끔
static var _pending := ""      # 장치가 아직 나무에 안 붙었을 때 틀 음악
static var _area_music := ""
static var _boss_on := false


static func _ensure() -> bool:
	if _node and is_instance_valid(_node):
		return true
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or tree.root == null:
		return false
	_node = Node.new()
	_node.name = "Sound"
	_node.process_mode = Node.PROCESS_MODE_ALWAYS
	tree.root.add_child.call_deferred(_node)
	_node.ready.connect(func() -> void:
		if _pending != "":
			var n := _pending
			_pending = ""
			_bgm_name = ""
			music(n))
	_players.clear()
	for i in POOL:
		var p := AudioStreamPlayer.new()
		_node.add_child(p)
		_players.append(p)
	_bgm.clear()
	for i in 2:
		var m := AudioStreamPlayer.new()
		m.volume_db = -80.0
		_node.add_child(m)
		_bgm.append(m)
	_build_index()
	if _vol.is_empty():
		_load_volume()
	return true


static func _build_index() -> void:
	_index.clear()
	for d: String in DIRS:
		var da := DirAccess.open(d)
		if da == null:
			continue
		for f: String in da.get_files():
			f = f.trim_suffix(".import").trim_suffix(".remap")
			if not f.ends_with(".mp3") and not f.ends_with(".ogg") and not f.ends_with(".wav"):
				continue
			var stem := f.get_basename()
			var key := stem
			while key.length() > 1 and key[key.length() - 1].is_valid_int():
				key = key.substr(0, key.length() - 1)
			var path := d.path_join(f)
			if not _index.has(key):
				_index[key] = []
			if not path in _index[key]:
				_index[key].append(path)


static func _stream(path: String) -> AudioStream:
	if not _cache.has(path):
		_cache[path] = load(path)
	return _cache[path]


static func _load_volume() -> void:
	var d := _load()
	var old := [1.0, 0.7, 0.4, 0.0]           # 예전 F9 단계(volume 0~3)
	var m: float = old[clampi(int(d.get("volume", 0)), 0, 3)]
	for k: String in KINDS:
		_vol[k] = clampf(float(d.get("vol_" + k, m if k == "master" else 1.0)), 0.0, 1.0)
		_mute[k] = bool(d.get("mute_" + k, false))


## 그 종류의 크기 그대로(끈 것과 상관없이)
static func volume_of(kind: String) -> float:
	if _vol.is_empty():
		_load_volume()
	return float(_vol.get(kind, 1.0))


static func is_muted(kind: String) -> bool:
	if _vol.is_empty():
		_load_volume()
	return bool(_mute.get(kind, false))


static func level_of(kind: String) -> float:
	return 0.0 if is_muted(kind) else volume_of(kind)


## 효과음 크기(전체×효과음)
static func gain() -> float:
	return level_of("master") * level_of("sfx")


static func music_gain() -> float:
	return level_of("master") * level_of("music")


static func set_volume(kind: String, v: float) -> void:
	volume_of(kind)
	_vol[kind] = clampf(snappedf(v, 0.1), 0.0, 1.0)
	if _vol[kind] > 0.0:
		_mute[kind] = false
	_save_volume()


static func toggle_mute(kind: String) -> void:
	_mute[kind] = not is_muted(kind)
	_save_volume()


static func _save_volume() -> void:
	var d := _load()
	d.erase("volume")
	for k: String in KINDS:
		d["vol_" + k] = _vol.get(k, 1.0)
		d["mute_" + k] = _mute.get(k, false)
	var f := FileAccess.open("user://settings.json", FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(d))
	if _bgm.size() == 2:                      # 지금 나오는 음악에 바로
		var cur: AudioStreamPlayer = _bgm[_bgm_on]
		if cur.playing:
			cur.volume_db = float(cur.get_meta("vol", -6.0)) + linear_to_db(maxf(music_gain(), 0.0001))


## 효과음. vol은 dB 보탬, pitch는 높낮이 흔들기 폭. at을 주면 화면 가운데에서 멀수록 작게(너무 멀면 안 냄).
static func play(name: String, vol: float = 0.0, pitch: float = 0.06, at: Vector2 = Vector2.INF) -> void:
	if not _ensure() or gain() <= 0.0 or not _node.is_inside_tree():
		return
	var list: Array = _index.get(name, [])
	if list.is_empty():
		return
	var now := Time.get_ticks_msec()
	if now - int(_last.get(name, -1000)) < (300 if name.begins_with("stamp") else 45):
		return
	_last[name] = now
	if at != Vector2.INF:
		var vp := _node.get_viewport()
		var cam := vp.get_camera_2d() if vp else null
		if cam:
			var d := cam.get_screen_center_position().distance_to(at)
			if d > 700.0:
				return
			vol -= d / 700.0 * 14.0
	var p: AudioStreamPlayer = _players[_next]
	_next = (_next + 1) % _players.size()
	p.stream = _stream(list[randi() % list.size()])
	p.volume_db = vol + linear_to_db(gain())
	p.pitch_scale = 1.0 + randf_range(-pitch, pitch)
	p.play()


static func has(name: String) -> bool:
	return _ensure() and _index.has(name)


## 배경음악 바꾸기(같은 곡이면 그대로). 빈 이름이면 끈다. 1.2초 동안 겹쳐 바꾼다.
static func music(name: String, vol: float = -6.0) -> void:
	if not _ensure() or name == _bgm_name:
		return
	if not _node.is_inside_tree():
		_pending = name
		return
	_bgm_name = name
	var old: AudioStreamPlayer = _bgm[_bgm_on]
	_bgm_on = 1 - _bgm_on
	var cur: AudioStreamPlayer = _bgm[_bgm_on]
	for t: Tween in _fades:                 # 앞서 바꾸던 것이 남아 있으면 끊는다(1.2초 안에 또 바꾸면 새 곡이 꺼지던 것)
		if t != null and t.is_valid():
			t.kill()
	_fades.clear()
	var tw := _node.create_tween().set_parallel(true)
	tw.tween_property(old, "volume_db", -80.0, 1.2)
	tw.chain().tween_callback(func() -> void:
		if _bgm[_bgm_on] != old:
			old.stop())
	_fades.append(tw)
	if name == "":
		return
	var paths := _bgm_paths(name)
	if paths.is_empty():
		return
	var path: String = paths[randi() % paths.size()]
	var s: AudioStream = _stream(path)
	var loop := not name in ONCE
	if s is AudioStreamMP3:
		(s as AudioStreamMP3).loop = loop
	elif s is AudioStreamOggVorbis:
		(s as AudioStreamOggVorbis).loop = loop
	cur.stream = s
	cur.volume_db = -40.0
	cur.play()
	cur.set_meta("vol", vol)
	var up := _node.create_tween()
	up.tween_property(cur, "volume_db", vol + linear_to_db(maxf(music_gain(), 0.0001)), 1.2)
	_fades.append(up)


## 처음 있는 곡 이름(없으면 "").
static func first(names: Array) -> String:
	for n: String in names:
		if not _bgm_paths(n).is_empty():
			return n
	return ""


## 그 곡의 파일들: 이름.ogg 또는 이름_a.ogg·이름_b.ogg(두 버전이면 번갈아)
static func _bgm_paths(name: String) -> Array:
	var out: Array = []
	for suf: String in ["", "_a", "_b", "_c"]:
		for ext: String in [".ogg", ".mp3"]:
			var p := BGM.path_join(name + suf + ext)
			if ResourceLoader.exists(p):
				out.append(p)
	return out


## 구역 음악: 보스 싸움 중이면 기억만 해 두고 끝나면 돌아간다.
static func area(names: Array) -> void:
	_area_music = first(names)
	if not _boss_on:
		music(_area_music)


static func boss(on: bool, last: bool = false) -> void:
	if on == _boss_on:
		return
	_boss_on = on
	if on:
		var n := first(["19_lastboss", "18_boss"] if last else ["18_boss"])
		if n != "":
			music(n)
	else:
		music(_area_music)


## 장면 음악(슬픔·축제·엔딩 같은 것). 빈 배열이면 구역 음악으로 돌아간다.
static func scene(names: Array) -> void:
	if names.is_empty():
		music(_area_music)
		return
	var n := first(names)
	if n != "":
		music(n)


static func music_name() -> String:
	return _bgm_name


## 지금 트는 곡의 길이(초). 없으면 0.
static func music_length() -> float:
	if not _ensure():
		return 0.0
	var cur: AudioStreamPlayer = _bgm[_bgm_on]
	return cur.stream.get_length() if cur.stream != null else 0.0


static func _load() -> Dictionary:
	if not FileAccess.file_exists("user://settings.json"):
		return {}
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string("user://settings.json"))
	return d if d is Dictionary else {}
