extends Node2D
## 마을에 움직임을 넣는다: 굴뚝 연기, 가로등 불빛, 구름 그림자, 꽃잎, 나비.
## (나무·풀의 흔들림과 물결은 배경에 건 셰이더 wind.gdshader가 한다.)

const MAP := Vector2(1920, 1080)

var chimneys: Array = []   ## 굴뚝 꼭대기 자리 (구역 자료에서 받는다)
var lamps: Array = []      ## 등불 자리
const WIND := Vector2(14, 5)

var _glows: Array = []
var _clouds: Array = []
var _bugs: Array = []     ## 나비: {pos, home, target, phase, color}
var _t := 0.0
var _soft: GradientTexture2D


func _ready() -> void:
	_soft = _radial(Color(1, 1, 1, 1), Color(1, 1, 1, 0), 64)

	for p: Vector2 in chimneys:
		var s := CPUParticles2D.new()
		s.position = p
		s.z_index = 50
		s.texture = _soft
		s.amount = 12
		s.lifetime = 4.5
		s.preprocess = 4.0
		s.direction = Vector2(0.25, -1)
		s.spread = 12.0
		s.gravity = Vector2(6, -6)
		s.initial_velocity_min = 9.0
		s.initial_velocity_max = 14.0
		s.scale_amount_min = 0.3
		s.scale_amount_max = 0.55
		var fade := Gradient.new()
		fade.offsets = PackedFloat32Array([0.0, 0.2, 1.0])
		fade.colors = PackedColorArray([Color(1, 1, 1, 0.0), Color(1, 1, 1, 0.8), Color(0.95, 0.95, 1, 0.0)])
		s.color_ramp = fade
		add_child(s)

	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	for p: Vector2 in lamps:
		var g := Sprite2D.new()
		g.texture = _soft
		g.material = add
		g.position = p
		g.z_index = 40
		g.modulate = Color(1.0, 0.78, 0.35, 0.3)
		g.scale = Vector2(0.9, 0.9)
		add_child(g)
		_glows.append({"node": g, "phase": randf() * TAU})

	# 구름 그림자: 크고 흐린 얼룩이 바람 방향으로 천천히 지나간다
	var shade := _radial(Color(0, 0.02, 0.08, 0.2), Color(0, 0.02, 0.08, 0.0), 128)
	for i in 5:
		var c := Sprite2D.new()
		c.texture = shade
		c.z_index = 60
		c.scale = Vector2(randf_range(3.5, 6.0), randf_range(2.2, 3.4))
		c.position = Vector2(randf() * MAP.x, randf() * MAP.y)
		add_child(c)
		_clouds.append(c)

	# 꽃잎과 나뭇잎
	var petals := CPUParticles2D.new()
	petals.position = MAP / 2.0
	petals.z_index = 70
	petals.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	petals.emission_rect_extents = MAP / 2.0
	petals.amount = 70
	petals.lifetime = 9.0
	petals.preprocess = 9.0
	petals.direction = Vector2(1, 0.4)
	petals.spread = 25.0
	petals.gravity = Vector2(3, 5)
	petals.initial_velocity_min = 12.0
	petals.initial_velocity_max = 26.0
	petals.angular_velocity_min = -120.0
	petals.angular_velocity_max = 120.0
	petals.scale_amount_min = 2.0
	petals.scale_amount_max = 3.0
	petals.amount = 110
	var pc := Gradient.new()
	pc.offsets = PackedFloat32Array([0.0, 0.1, 0.85, 1.0])
	pc.colors = PackedColorArray([Color(1.0, 0.8, 0.86, 0.0), Color(1.0, 0.8, 0.86, 0.95), Color(1.0, 0.95, 0.8, 0.95), Color(1, 1, 1, 0.0)])
	petals.color_ramp = pc
	add_child(petals)

	var colors := [Color(1, 0.95, 0.5), Color(1, 1, 1), Color(0.7, 0.85, 1.0), Color(1.0, 0.7, 0.85)]
	for i in 14:
		var home := Vector2(randf_range(120, MAP.x - 120), randf_range(120, MAP.y - 120))
		_bugs.append({"pos": home, "home": home, "target": home, "phase": randf() * TAU, "color": colors[i % colors.size()]})
	z_index = 0


func _process(delta: float) -> void:
	_t += delta
	for g: Dictionary in _glows:
		var n: Sprite2D = g["node"]
		var f: float = 0.26 + 0.06 * sin(_t * 2.3 + g["phase"]) + 0.03 * sin(_t * 7.1 + g["phase"] * 3.0)
		n.modulate.a = f
	for c: Sprite2D in _clouds:
		c.position += WIND * delta
		if c.position.x > MAP.x + 500:
			c.position.x = -500
			c.position.y = randf() * MAP.y
		if c.position.y > MAP.y + 300:
			c.position.y = -300
	for b: Dictionary in _bugs:
		var to: Vector2 = b["target"] - b["pos"]
		if to.length() < 6.0:
			b["target"] = b["home"] + Vector2(randf_range(-90, 90), randf_range(-60, 60))
		else:
			b["pos"] += to.normalized() * 22.0 * delta + Vector2(0, sin(_t * 9.0 + b["phase"]) * 14.0 * delta)
	queue_redraw()


func _draw() -> void:
	# 나비: 날개 두 장이 접혔다 펴진다
	for b: Dictionary in _bugs:
		var p: Vector2 = b["pos"]
		var w: float = 1.0 + 2.0 * abs(sin(_t * 14.0 + b["phase"]))
		var col: Color = b["color"]
		draw_rect(Rect2(p.x - w, p.y - 2, w, 3), col)
		draw_rect(Rect2(p.x + 1, p.y - 2, w, 3), col)
		draw_rect(Rect2(p.x, p.y - 1, 1, 3), Color(0.2, 0.15, 0.1))


func _radial(inner: Color, outer: Color, size: int) -> GradientTexture2D:
	var g := Gradient.new()
	g.set_color(0, inner)
	g.set_color(1, outer)
	var t := GradientTexture2D.new()
	t.gradient = g
	t.width = size
	t.height = size
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	return t
