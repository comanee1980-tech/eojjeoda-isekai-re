shader_type canvas_item;
// 5장 잿빛 안개: 주인공 둘레만 겨우 보이고 멀어질수록 짙어진다. 천천히 흐른다.
uniform vec2 hole = vec2(320.0, 190.0);   // 주인공의 화면 자리(640×360)
uniform float r0 = 60.0;
uniform float r1 = 200.0;
uniform float strength = 0.86;
uniform float fade = 1.0;                 // 0이면 걷힘

void fragment() {
	vec2 p = UV * vec2(640.0, 360.0);
	float d = distance(p * vec2(1.0, 1.25), hole * vec2(1.0, 1.25));
	float a = mix(0.16, strength, smoothstep(r0, r1, d));
	float n = sin(p.x * 0.031 + TIME * 0.35) * sin(p.y * 0.047 - TIME * 0.27) * 0.07
		+ sin(p.x * 0.011 - TIME * 0.2 + p.y * 0.017) * 0.05;
	COLOR = vec4(0.70, 0.72, 0.76, clamp(a + n, 0.0, 1.0) * fade);
}
