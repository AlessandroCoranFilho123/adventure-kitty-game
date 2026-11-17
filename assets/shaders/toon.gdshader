shader_type spatial;
// Toon cel shading Wind Waker (G39) — ramp em 2 bandas, tinta quente.
// PROPOSED (STYLE_GUIDE.md §4) — base do material dos assets do pipeline.
// O albedo vem do material do glb (paleta do guia); o shader não inventa cor.

uniform vec3 shade_color : source_color = vec3(0.62, 0.60, 0.58);
uniform float band_split : hint_range(0.0, 1.0) = 0.12;
uniform float shadow_mix : hint_range(0.0, 1.0) = 0.55;

void light() {
	float nl = dot(NORMAL, LIGHT);
	float lit = smoothstep(band_split, band_split + 0.05, nl);
	vec3 base = ALBEDO;
	vec3 shaded = mix(ALBEDO * shade_color, ALBEDO, shadow_mix);
	DIFFUSE_LIGHT += mix(shaded, base, lit) * LIGHT_COLOR * ATTENUATION;
}
