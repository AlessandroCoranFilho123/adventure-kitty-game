shader_type spatial;
render_mode unshaded, cull_front;
// Passada de outline (contorno de tinta — G39) para usar como NEXT PASS do
// material toon: casca invertida deslocada ao longo das normais.

uniform float outline_width = 0.01;
uniform vec4 outline_color : source_color = vec4(0.165, 0.122, 0.11, 1.0);

void vertex() {
	VERTEX += NORMAL * outline_width;
}

void fragment() {
	ALBEDO = outline_color.rgb;
}
