shader_type canvas_item;
// 배경 그림 한 장에 거는 셰이더.
// 초록인 곳(나무, 풀, 덤불)은 바람결에 한 픽셀쯤 흔들리고, 파란 곳(연못, 강)은 물결친다.
// 지붕·길·돌담처럼 초록도 파랑도 아닌 곳은 그대로다.

uniform float wind_strength = 1.3;
uniform float water_strength = 1.6;
varying vec4 tint;     // 노드의 색(밤빛 등). fragment의 COLOR에는 그림 색이 이미 곱해져 있어서 따로 받아 둔다

void vertex() {
	tint = COLOR;
}

bool is_green(vec4 c) {
	return c.g > c.r * 1.10 && c.g > c.b * 1.25 && c.g > 0.25;
}

bool is_water(vec4 c) {
	return c.b > c.r * 1.30 && c.b > c.g * 1.02 && c.b > 0.35;
}

void fragment() {
	vec2 px = TEXTURE_PIXEL_SIZE;
	vec2 p = UV / px;
	vec4 c = texture(TEXTURE, UV);
	if (is_green(c)) {
		// 바람이 한쪽에서 밀려왔다 잦아드는 느낌: 넓은 물결에 잔물결을 얹는다
		float gust = 0.5 + 0.5 * sin(TIME * 0.55 - p.x * 0.006 - p.y * 0.004);
		float sway = sin(TIME * 2.1 + p.x * 0.045 + p.y * 0.07);
		vec2 off = vec2(sway * gust * wind_strength, 0.0);
		vec4 c2 = texture(TEXTURE, UV + off * px);
		if (is_green(c2)) {
			c = c2;
		}
		c.rgb *= 1.0 + 0.035 * gust * sway;
	} else if (is_water(c)) {
		vec2 off = vec2(sin(TIME * 1.7 + p.y * 0.35), cos(TIME * 1.3 + p.x * 0.22)) * water_strength;
		vec4 c2 = texture(TEXTURE, UV + off * px);
		if (is_water(c2)) {
			c = c2;
		}
		c.rgb += 0.05 * sin(TIME * 2.6 + p.x * 0.4 + p.y * 0.6);
	}
	COLOR = c * tint;
}
