shader_type spatial;
render_mode unshaded, cull_front;
// Contorno de nanquim: a mesma peça, inflada e virada do avesso.

uniform float thick = 0.035;

void vertex() {
	VERTEX += NORMAL * thick;
}

void fragment() {
	ALBEDO = vec3(0.02, 0.015, 0.025);
}
