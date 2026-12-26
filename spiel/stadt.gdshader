shader_type canvas_item;
// Houses, trees, streets and cars. The normal texture of a sheet holds height, lights and the way a surface looks.
#include "res://licht.gdshaderinc"
uniform sampler2D heights : filter_linear, repeat_disable, hint_default_black;
uniform float shadows = 1.0; // 0 for things high above the ground
varying vec2 spot;
float ground(vec2 p) { return textureLod(heights, (p.yx + .5) / (size + 1.0), 0.0).r * 255.0; }
void vertex() { spot = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; }
void fragment() {
	bool sheet = textureSize(TEXTURE, 0).x > 1000;
	vec3 d = sheet ? texture(NORMAL_TEXTURE, UV).rgb : vec3(0.0, 0.0, .5); float z = d.r * 6.0; float y = spot.y + z * 78.38; float g = 4.0; vec2 p;
	for (int i = 0; i < 3; i++) { p = vec2(y + g * 48.0) / 64.0 + vec2(spot.x, -spot.x) / 128.0; g = ground(p); }
	vec3 c = COLOR.rgb; float l = dot(c, vec3(.3, .6, .1)); float flat_ = sheet ? smoothstep(.36, .46, d.b) : 0.0;
	if (sheet) {
		float green = smoothstep(1.03, 1.3, c.g / max(c.r, .01)) * smoothstep(1.25, 1.9, c.g / max(c.b, .01)); float high = smoothstep(.03, .09, z);
		c = leaves(c, p, green * high); c = mix(c, vec3(l) * vec3(1.12, 1.03, .78), green * (1.0 - high) * (autumn * .3 + snow * .35));
		if (snow > 0.0) {
			float tar = (1.0 - high) * step(.5, textureLod(lamps, (floor(p.yx) + .5) / size, 0.0).r) * (1.0 - smoothstep(.30, .52, l));
			float fall = textureLod(noise, p / 5.0, 0.0).g * .5 + textureLod(noise, p.yx / 1.3, 0.0).b * .5;
			float white = flat_ * smoothstep(.74 - snow * .72, .94 - snow * .66, fall + .22 * smoothstep(.55, 1.0, d.b)) * (1.0 - .9 * tar);
			c = mix(c, vec3(.88, .93, 1.0) * (.52 + .52 * sqrt(l)), white * .93);
		}
		c *= 1.0 - .16 * wetness * flat_;
	}
	bool fire = !sheet && c.r > .88 && c.b < .45;
	if (!fire) c = daylight(c, p, shadows > .5 ? z : 9.0, sheet ? max(max(flat_, smoothstep(.03, .3, d.b)), smoothstep(.42, .72, l)) : 1.0);
	if (sheet && night > 0.0) {
		float who = texture(NORMAL_TEXTURE, UV, -2.0).g; // sharper than the rest, or the windows drown in their walls from afar
		if (who > .965) c = mix(c, COLOR.rgb * 1.5 + .14, min(1.0, night * 3.0));
		else if (who > .05 && who < .09) c = mix(c, COLOR.rgb * vec3(1.12, .9, .62) + vec3(.05, .025, .0), smoothstep(.3, .8, night) * (.62 + .3 * smoothstep(3.5, .0, z))); // landmarks stand in floodlight
		else if (who > .1) {
			float on = textureLod(power, (floor(p.yx) + .5) / size, 0.0).r * (1.0 - flat_ * step(who, .9)); float warm = fract(who * 57.0);
			c = mix(c, mix(vec3(1.0, .76, .38), vec3(1.0, .93, .72), warm) * (.72 + .5 * l), smoothstep(.955 - night * .52, .985 - night * .52, who + .02) * on * .95);
		}
	}
	COLOR.rgb = c;
}
