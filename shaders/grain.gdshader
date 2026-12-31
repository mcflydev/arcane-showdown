shader_type canvas_item;
// Grão de filme: poeira fina e quase imóvel sobre a tela inteira.

uniform vec2 area = vec2(1280.0, 720.0);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	float frame = floor(mod(TIME, 60.0) * 12.0);
	float g = hash(floor(UV * area * 1.5) + frame * 7.31) - 0.5;
	COLOR = vec4(vec3(step(0.0, g)), abs(g) * 0.085);
}
