shader_type spatial;
// Toon cel shading Wind Waker (G39) — ramp em 2 bandas, tinta quente.
// STYLE_GUIDE.md §4 — base do material dos assets do pipeline.
// G47 (montanhas): primeiro uso no mundo — albedo_color explícito para
// ShaderMaterial (o import OBJ/MTL não alimenta o albedo do shader).
uniform vec3 albedo_color : source_color = vec3(0.8, 0.8, 0.8);
uniform vec3 shade_color : source_color = vec3(0.62, 0.60, 0.58);
uniform float band_split : hint_range(0.0, 1.0) = 0.12;
uniform float shadow_mix : hint_range(0.0, 1.0) = 0.55;

void fragment() {
	ALBEDO = albedo_color;
}

void light() {
	float nl = dot(NORMAL, LIGHT);
	float lit = smoothstep(band_split, band_split + 0.05, nl);
	vec3 base = ALBEDO;
	vec3 shaded = mix(ALBEDO * shade_color, ALBEDO, shadow_mix);
	DIFFUSE_LIGHT += mix(shaded, base, lit) * LIGHT_COLOR * ATTENUATION;
}
