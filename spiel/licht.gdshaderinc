// Shared by the terrain and everything that stands on it: shadows, clouds, seasons, the light of the hour.
uniform sampler2D cast : filter_linear, repeat_disable, hint_default_black; // height of the shade over the ground, x = a, y = b, 6 is full
uniform sampler2D power : filter_nearest, repeat_disable, hint_default_black; // cells with electricity, x = b, y = a
uniform sampler2D lamps : filter_linear, repeat_disable, hint_default_black; // cells with street lamps
uniform sampler2D noise : filter_linear_mipmap, repeat_enable;
uniform float size = 128.0;
uniform vec3 tone = vec3(1.0); // light of the hour
uniform float sun = 1.0; // how strong shadows are
uniform float night = 0.0; // 0 day, 1 all windows that are ever lit
uniform float snow = 0.0;
uniform float autumn = 0.0;
uniform float spring = 0.0;
uniform float clouds = 0.0;
uniform float wetness = 0.0;
uniform vec2 drift = vec2(0.0);
const vec3 SHADE = vec3(.53, .60, .74);
const vec2 RING[8] = vec2[8](vec2(.06, .02), vec2(-.05, .04), vec2(.02, -.07), vec2(-.03, -.03), vec2(.11, -.05), vec2(-.10, -.07), vec2(.04, .11), vec2(-.07, .10));

float lit_at(vec2 p, float z) { // 1 in the sun, 0 in the shade of a neighbour
	float s = 0.0;
	for (int i = 0; i < 8; i++) s += smoothstep(.045, .15, textureLod(cast, (p + RING[i] * 1.5) / size, 0.0).r * 6.0 - z);
	return 1.0 - s / 8.0;
}
float cloud_at(vec2 p) { return clouds * smoothstep(.42, .68, textureLod(noise, p / 96.0 + drift, 1.0).r); }
vec3 daylight(vec3 c, vec2 p, float z, float face) { // face: 1 looks into the sun, 0 is in its own shade already
	float lit = min(lit_at(p, z), 1.0 - .62 * cloud_at(p));
	c *= mix(vec3(1.0), SHADE, (1.0 - lit) * sun * face);
	vec2 q = (p.yx) / size; float lamp = night * textureLod(lamps, q, 0.0).r * exp(-z * 2.2);
	return c * tone + c * vec3(1.0, .72, .38) * lamp * 1.25;
}
vec3 leaves(vec3 c, vec2 p, float leaf) { // green turns red and gold, some trees bloom
	float tree = textureLod(noise, floor(p * 1.6) / 37.0 + .013, 0.0).b; float l = dot(c, vec3(.3, .6, .1));
	vec3 gold = mix(vec3(1.75, .72, .16), vec3(1.55, 1.12, .20), smoothstep(.35, .65, tree)) * l * 1.18;
	c = mix(c, gold, leaf * autumn * (.35 + .6 * smoothstep(.2, .5, tree)));
	return mix(c, vec3(1.22, .92, 1.02) * (.42 + l), leaf * spring * smoothstep(.56, .62, tree) * .85);
}
