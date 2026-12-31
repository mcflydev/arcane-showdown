shader_type canvas_item;
// Transforma o modelo 3D em pixel art: poucos tons, pontilhado e contorno.

void fragment() {
	ivec2 q = ivec2(UV / TEXTURE_PIXEL_SIZE) & ivec2(3);
	int m[16] = int[](0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5);
	float d = (float(m[q.y * 4 + q.x]) + 0.5) / 16.0 - 0.5;
	vec4 c = texture(TEXTURE, UV);
	if (c.a > 0.5) {
		c = vec4(floor(c.rgb / c.a * 7.0 + 0.5 + d * 0.8) / 7.0, 1.0);
	} else {
		float near = texture(TEXTURE, UV + vec2(TEXTURE_PIXEL_SIZE.x, 0.0)).a
			+ texture(TEXTURE, UV - vec2(TEXTURE_PIXEL_SIZE.x, 0.0)).a
			+ texture(TEXTURE, UV + vec2(0.0, TEXTURE_PIXEL_SIZE.y)).a
			+ texture(TEXTURE, UV - vec2(0.0, TEXTURE_PIXEL_SIZE.y)).a;
		c = near > 0.5 ? vec4(0.043, 0.027, 0.047, 1.0) : vec4(0.0);
	}
	COLOR = c;
}
