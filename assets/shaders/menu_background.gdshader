shader_type canvas_item;
// Fundo da tela inicial (imagem oficial do criador, 17/11/2026 — G40):
// vinheta + blur nas bordas com RESPIRAÇÃO (força sobe e desce no tempo),
// deixando a imagem estática mais viva. O blur é uma média de 8 taps
// ponderada pela distância radial ao centro.

uniform float vignette_strength : hint_range(0.0, 1.0) = 0.55;
uniform float vignette_pulse : hint_range(0.0, 1.0) = 0.18;
uniform float pulse_speed : hint_range(0.05, 3.0) = 0.7;
uniform float edge_blur_radius : hint_range(0.0, 8.0) = 3.0;
uniform float blur_pulse : hint_range(0.0, 1.0) = 0.45;

void fragment() {
	vec2 uv = UV;
	vec4 tex = texture(TEXTURE, uv);
	vec2 centered = uv - vec2(0.5);
	float radial = length(centered) * 1.4142;

	// Respiração compartilhada por vinheta e blur.
	float breath = 0.5 + 0.5 * sin(TIME * pulse_speed);
	float strength = vignette_strength + vignette_pulse * breath;
	float blur_px = edge_blur_radius * (0.35 + blur_pulse * breath);

	// Blur só nas bordas: fator radial suavizado.
	float edge = smoothstep(0.42, 1.05, radial);
	vec2 texel = vec2(1.0) / vec2(textureSize(TEXTURE, 0));
	vec3 blurred = tex.rgb;
	blurred += texture(TEXTURE, uv + vec2(1.0, 0.0) * texel * blur_px).rgb;
	blurred += texture(TEXTURE, uv + vec2(-1.0, 0.0) * texel * blur_px).rgb;
	blurred += texture(TEXTURE, uv + vec2(0.0, 1.0) * texel * blur_px).rgb;
	blurred += texture(TEXTURE, uv + vec2(0.0, -1.0) * texel * blur_px).rgb;
	blurred += texture(TEXTURE, uv + vec2(0.707, 0.707) * texel * blur_px).rgb;
	blurred += texture(TEXTURE, uv + vec2(-0.707, 0.707) * texel * blur_px).rgb;
	blurred += texture(TEXTURE, uv + vec2(0.707, -0.707) * texel * blur_px).rgb;
	blurred += texture(TEXTURE, uv + vec2(-0.707, -0.707) * texel * blur_px).rgb;
	blurred /= 9.0;
	tex.rgb = mix(tex.rgb, blurred, clamp(edge * 1.25, 0.0, 1.0));

	// Vinheta escurecendo as bordas.
	tex.rgb *= 1.0 - clamp(edge * strength, 0.0, 1.0);
	COLOR = tex;
}
