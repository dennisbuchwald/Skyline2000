shader_type canvas_item;
#include "res://licht.gdshaderinc"
// Terrain straight from the height data: colours measured on the Blender renders.
uniform sampler2D heights : filter_linear, repeat_disable; // 129 x 129 corners, x = b, y = a
uniform sampler2D wet : filter_linear, repeat_disable; // 128 x 128 cells
uniform sampler2D deep : filter_linear, repeat_disable; // 32 x 32, blurred
uniform float clock = 0.0;
instance uniform vec2 chunk;
varying vec2 pos;

float height(vec2 p) { return textureLod(heights, (p.yx + .5) / (size + 1.0), 0.0).r * 255.0; }
float smooth_at(sampler2D t, vec2 uv, float n) { // cubic B-spline from four linear taps
	vec2 p = uv * n - .5; vec2 f = fract(p); p -= f; vec2 g = 1.0 - f;
	vec2 w0 = g * g * g / 6.0; vec2 w1 = (4.0 - 6.0 * f * f + 3.0 * f * f * f) / 6.0; vec2 w3 = f * f * f / 6.0; vec2 w2 = 1.0 - w0 - w1 - w3;
	vec2 a = w0 + w1; vec2 b = w2 + w3; vec2 u = (p - .5 + w1 / a) / n; vec2 v = (p + 1.5 + w3 / b) / n;
	return a.y * (a.x * textureLod(t, u, 0.0).r + b.x * textureLod(t, vec2(v.x, u.y), 0.0).r) + b.y * (a.x * textureLod(t, vec2(u.x, v.y), 0.0).r + b.x * textureLod(t, v, 0.0).r);
}
void vertex() {
	pos = VERTEX + chunk;
	float bank = smoothstep(.34, .6, smooth_at(wet, pos.yx / size, size));
	VERTEX = vec2((pos.x - pos.y) * 64.0, (pos.x + pos.y) * 32.0 - (height(pos) - .13 * bank) * 48.0);
}
void fragment() {
	float near = smooth_at(wet, pos.yx / size, size);
	float blob = texture(noise, pos / 88.0).r; float fine = texture(noise, pos / 13.0).g; float grain = texture(noise, pos.yx / 11.0).b;
	vec3 c = mix(vec3(.352, .578, .235), vec3(.556, .574, .325), smoothstep(.36, .66, blob)) * (.86 + .28 * fine);
	vec2 e = vec2(.3, 0.0);
	vec2 g = vec2(height(pos + e) - height(pos - e), height(pos + e.yx) - height(pos - e.yx)) / .6;
	float light = 1.0 + .17 * g.x - .19 * g.y;
	float rock = smoothstep(.62, .98, length(g) + (grain - .5) * .9 + (fine - .5) * .5);
	c = mix(c * mix(1.0, light, .55), mix(vec3(.42, .29, .20), vec3(.69, .52, .40), smoothstep(.2, .85, grain)) * light, rock);
	c = mix(c, vec3(dot(c, vec3(.3, .6, .1))) * vec3(1.35, 1.05, .55), autumn * .32 * (1.0 - rock) * smoothstep(.3, .6, fine)); c = mix(c, c * vec3(.96, 1.1, .95), spring * .5);
	float bed = smoothstep(.70 - snow * .75, .98 - snow * .78, fine * .55 + grain * .45); c = mix(c, vec3(.845, .90, .975) * mix(1.0, light, .7) * (.93 + .1 * fine), bed * snow * .95 * (1.0 - .55 * rock) * (1.0 - smoothstep(.12, .3, near)));
	c = mix(c, vec3(.775, .705, .605) * (.93 + .14 * fine), smoothstep(.05, .2, near));
	float line = near + (fine - .5) * .05 + .012 * sin(clock * .8 + blob * 30.0);
	if (line > .38) {
		float far = smooth_at(deep, pos.yx / size, size / 4.0);
		vec3 w = mix(vec3(.52, .74, .80), vec3(.38, .62, .78), smoothstep(.2, .5, far)); w = mix(w, vec3(.245, .512, .737), smoothstep(.45, .85, far));
		w += (texture(noise, pos / 9.0 + vec2(clock * .006, clock * .004)).g - texture(noise, pos.yx / 8.0 - vec2(clock * .005, 0.0)).g) * .07;
		w = mix(w, vec3(.93, .98, .98), .8 * smoothstep(.38, .395, line) * (1.0 - smoothstep(.41, .43, line)) + .35 * smoothstep(.5, .515, line) * (1.0 - smoothstep(.525, .54, line)));
		c = mix(c, w, smoothstep(.38, .39, line));
	}
	COLOR = vec4(daylight(c * (1.0 - .1 * wetness), pos, 0.0, 1.0), 1.0);
}
