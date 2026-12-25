shader_type canvas_item;
render_mode unshaded;
// Rain, snowflakes and fog between the city and the panels. World coordinates keep them in place while the map moves.
uniform sampler2D noise : filter_linear_mipmap, repeat_enable;
uniform vec2 origin; uniform vec2 room; uniform float zoom = 1.0; uniform float t;
uniform float rain = 0.0; uniform float flakes = 0.0; uniform float fog = 0.0;
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
void fragment() {
	vec2 s = UV * room; vec2 w = origin + (s - room * .5) / zoom; vec4 c = vec4(0.0);
	if (fog > .01) {
		float n = texture(noise, w / 5200.0 + vec2(t * .004, t * .0015)).r * .6 + texture(noise, w / 2100.0 - vec2(t * .006, 0.0)).g * .4;
		c = vec4(.86, .90, .93, fog * smoothstep(.22, .78, n) * .62);
	}
	if (rain > .01) for (int k = 0; k < 3; k++) {
		float size = 1.0 + float(k) * .55; vec2 q = (s + origin * zoom * (.25 + .2 * float(k))) / size; q.x += q.y * .16; vec2 g = vec2(q.x / 15.0, q.y / 150.0 + 0.0); float col = floor(g.x); g.y -= t * (3.4 + hash(vec2(col, 3.0))) + hash(vec2(col, float(k))) * 9.0;
		float drop = step(hash(vec2(col, floor(g.y)) + float(k)), .34 * rain); vec2 f = vec2(fract(g.x) - .5, fract(g.y)); float line = smoothstep(.075, .0, abs(f.x)) * smoothstep(.0, .25, f.y) * smoothstep(.34, .25, f.y);
		c.rgb = mix(vec3(.82, .90, .98), c.rgb, c.a * .5); c.a = max(c.a, line * drop * .34);
	}
	if (flakes > .01) for (int k = 0; k < 3; k++) {
		float size = 26.0 + float(k) * 13.0; vec2 q = (s + origin * zoom * (.3 + .2 * float(k)) - vec2(sin(t * .7 + float(k)) * 14.0, t * (26.0 + 17.0 * float(k)))) / size; vec2 g = floor(q); float h = hash(g + float(k) * 7.0);
		vec2 f = fract(q) - vec2(.3 + .4 * h, .3 + .4 * hash(g.yx)); float d = smoothstep(.095, .03, length(f)) * step(h, .55 * flakes); c.rgb = mix(c.rgb, vec3(1.0), d); c.a = max(c.a, d * .85);
	}
	COLOR = c;
}
