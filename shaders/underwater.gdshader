shader_type canvas_item;

uniform float water_y = 0.67;
uniform float strength = 0.002;
uniform float speed = 2.0;
uniform float frequency = 10.0;

void fragment() {
	vec2 uv = UV;
	if (uv.y > water_y) {
		uv.x += sin(uv.y * frequency - TIME * speed) * strength;
	}
	COLOR = texture(TEXTURE, uv);
}
