shader_type canvas_item;
// 사람 그림에 거는 셰이더. 나무 잎사귀·등불 머리·지붕 윗단 뒤에 서면 그 부분이 가려진다.
// occ_map: 가림 지도(tools/make_walk.py가 만든 occ.png). 칸마다 "이 물체의 발밑 세로 자리"가 적혀 있다.
// 사람의 발(feet_y)이 그 발밑보다 위에 있으면 물체 뒤에 있는 것이다.

uniform sampler2D occ_map : filter_nearest, repeat_disable;
uniform vec2 map_size = vec2(1920.0, 1080.0);
uniform float feet_y = 0.0;
uniform bool enabled = false;

varying vec2 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

bool hidden_at(vec2 wp) {
	vec4 o = texture(occ_map, wp / map_size);
	float base = floor(o.r * 255.0 + 0.5) * 256.0 + floor(o.g * 255.0 + 0.5);
	return o.b > 0.5 && base > feet_y + 1.0;
}

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	if (enabled && c.a > 0.0 && hidden_at(world_pos)) {
		// 가려진 곳: 윤곽(가장자리 픽셀)만 밝은 선으로, 안쪽은 아주 옅게
		vec2 px = TEXTURE_PIXEL_SIZE;
		float edge = 0.0;
		edge += step(texture(TEXTURE, UV + vec2(px.x, 0.0)).a, 0.0);
		edge += step(texture(TEXTURE, UV - vec2(px.x, 0.0)).a, 0.0);
		edge += step(texture(TEXTURE, UV + vec2(0.0, px.y)).a, 0.0);
		edge += step(texture(TEXTURE, UV - vec2(0.0, px.y)).a, 0.0);
		if (edge > 0.0) {
			c = vec4(1.0, 0.95, 0.75, 0.75);
		} else {
			c = vec4(0.04, 0.07, 0.16, c.a * 0.12);
		}
	}
	COLOR = c;
}
