shader_type canvas_item;
render_mode unshaded, blend_disabled;
// Heights from above: red = height of what stands there, green = which building it is.
varying vec2 spot; varying float who;
void vertex() { spot = VERTEX; who = COLOR.r; }
void fragment() {
	if (textureSize(TEXTURE, 0).x < 100) { vec2 k = mod(floor(spot / 16.0), 16.0); COLOR = vec4(0.0, (k.x * 16.0 + k.y) / 255.0, 0.0, 1.0); }
	else COLOR = vec4(textureLod(TEXTURE, UV, 0.0).r, who, 0.0, 1.0);
}
