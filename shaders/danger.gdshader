shader_type canvas_item;
// Bordas de sangue pulsando quando restam poucas almas.

uniform vec2 area = vec2(640.0, 360.0);

void fragment() {
	vec2 px = floor(UV * area);
	ivec2 q = ivec2(px) & ivec2(3);
	int m[16] = int[](0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5);
	float dither = float(m[q.y * 4 + q.x]) / 16.0;
	float d = distance(px / area, vec2(0.5)) * 1.41;
	float v = smoothstep(0.62, 1.05, d) * (0.75 + 0.25 * sin(TIME * 3.0));
	COLOR = vec4(0.59, 0.09, 0.08, v > dither ? 0.75 : 0.0);
}
