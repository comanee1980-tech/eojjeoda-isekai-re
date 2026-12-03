shader_type canvas_item;
// 8장 문서고의 어둠: 꾸벅의 지팡이 불빛이 일행 둘레만 밝힌다. 불꽃처럼 조금 일렁인다.
uniform vec2 hole = vec2(320.0, 190.0);   // 주인공의 화면 자리(640×360)
uniform float r0 = 70.0;
uniform float r1 = 190.0;
uniform float strength = 0.9;
uniform float fade = 1.0;

void fragment() {
	vec2 p = UV * vec2(640.0, 360.0);
	float flick = 1.0 + sin(TIME * 7.0) * 0.025 + sin(TIME * 13.0) * 0.015;
	float d = distance(p * vec2(1.0, 1.25), hole * vec2(1.0, 1.25)) / flick;
	float a = mix(0.0, strength, smoothstep(r0, r1, d));
	vec3 c = mix(vec3(0.12, 0.07, 0.02), vec3(0.01, 0.01, 0.03), smoothstep(r0, r1 * 1.3, d));
	COLOR = vec4(c, a * fade);
}
