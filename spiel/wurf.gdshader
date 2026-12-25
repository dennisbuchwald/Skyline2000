shader_type canvas_item;
render_mode unshaded, blend_disabled;
// Walks from every spot towards the sun and keeps how high the shade reaches there. A building never shades itself, that is in its picture.
uniform sampler2D bed : filter_nearest, repeat_disable;
uniform sampler2D heights : filter_linear, repeat_disable;
uniform float size = 128.0;
varying vec2 spot;
const vec2 AWAY = vec2(.438, -.823); // where shadows fall, per unit of height
float ground(vec2 p) { return textureLod(heights, (p.yx + .5) / (size + 1.0), 0.0).r * 156.1; }
void vertex() { spot = VERTEX / 16.0; }
void fragment() {
	float own = textureLod(bed, spot / size, 0.0).g; float base = ground(spot); float best = 0.0;
	for (int i = 1; i < 72; i++) {
		float t = float(i) * .068; vec2 q = spot - AWAY * t;
		if (q.x < 0.0 || q.y < 0.0 || q.x >= size || q.y >= size) break;
		vec2 h = textureLod(bed, q / size, 0.0).rg; float z = ground(q) - base - t;
		if (abs(h.g - own) > .002) z += h.r * 6.0;
		best = max(best, z);
	}
	COLOR = vec4(best / 6.0, 0.0, 0.0, 1.0);
}
