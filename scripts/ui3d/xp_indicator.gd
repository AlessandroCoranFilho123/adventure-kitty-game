class_name XpIndicator
extends Control

## Indicador circular de nível (HUD superior esquerdo — spec do criador,
## 06/12/2026): círculo âmbar (#FFCA52 → #F59E0B → #D97706) com borda
## #92400E, anel externo discreto, sombra projetada, brilho superior interno
## e silhueta de gato preta com o nível em branco (Nunito 900, 18 px).
##
## Não guarda estado próprio de progressão: lê `player.level` a cada frame
## (polling barato de um inteiro). Qualquer alteração de nível — progressão
## por XP, gasto na árvore de habilidades ou carga de save — reflete aqui
## automaticamente, com pulso de escala + brilho. Não existe estado
## duplicado para o indicador.

const SIZE: float = 82.0
## Tamanho atual do indicador (pode ser sobrescrito externamente pelo HUD).
var indicator_size: float = SIZE
## Canvas lógico do cromado (112) em escala 2× para o bake (224).
const CANVAS: float = 112.0
const BAKE_SIZE: int = 224
## Geometria do cromado (unidades de bake = 2× lógico).
const CENTER := Vector2(112.0, 106.0)
const R_FILL: float = 74.0
const R_BORDER: float = 82.0
const R_RING1: float = 86.0
const R_RING2: float = 94.0
const R_SHADOW: float = 94.0
const SHADOW_OFFSET := Vector2(0.0, 7.0)
const SHADOW_SIGMA: float = 7.0
const SHADOW_ALPHA: float = 0.5
## Gradiente radial (CSS `circle at 35% 25%`, farthest-corner).
const GRAD_CENTER := Vector2(87.4, 65.0)
const GRAD_RADIUS: float = 163.0
const GRAD_C0 := Color(1.0, 0.792, 0.322)   # #FFCA52
const GRAD_C1 := Color(0.961, 0.620, 0.043)  # #F59E0B
const GRAD_C2 := Color(0.851, 0.467, 0.024)  # #D97706
const BORDER_COLOR := Color(0.573, 0.251, 0.055)  # #92400E

## Silhueta do gato (viewBox 100×100 do SVG do criador, amostrada das curvas
## quadráticas), escalada para 53 px dentro do círculo de 82 px.
static var CAT_POINTS := PackedVector2Array([
	Vector2(22.4, 37.3), Vector2(20.9, 19.8), Vector2(34.6, 28.8),
	Vector2(36.8, 28.1), Vector2(38.9, 27.6), Vector2(41.0, 27.5),
	Vector2(43.1, 27.6), Vector2(45.2, 28.1), Vector2(47.4, 28.8),
	Vector2(61.1, 19.8), Vector2(59.6, 37.3), Vector2(61.6, 40.0),
	Vector2(63.0, 42.7), Vector2(63.8, 45.5), Vector2(64.0, 48.4),
	Vector2(63.7, 51.3), Vector2(62.7, 54.2), Vector2(60.8, 57.3),
	Vector2(58.2, 59.8), Vector2(54.9, 61.8), Vector2(51.0, 63.2),
	Vector2(46.3, 64.0), Vector2(41.0, 64.3), Vector2(35.7, 64.0),
	Vector2(31.0, 63.2), Vector2(27.1, 61.8), Vector2(23.8, 59.8),
	Vector2(21.2, 57.3), Vector2(19.3, 54.2), Vector2(18.3, 51.3),
	Vector2(18.0, 48.4), Vector2(18.2, 45.5), Vector2(19.0, 42.7),
	Vector2(20.4, 40.0),
])

var _player: Node = null
var _level_shown: int = -1
var _chrome: ImageTexture
var _label: Label
var _pulse_tween: Tween


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(indicator_size, indicator_size)
	size = custom_minimum_size
	pivot_offset = Vector2(indicator_size, indicator_size) * 0.5
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_chrome = ImageTexture.create_from_image(_bake_chrome())

	var shadow := Polygon2D.new()
	shadow.name = "CatShadow"
	shadow.polygon = CAT_POINTS
	shadow.color = Color(0.0, 0.0, 0.0, 0.28)
	shadow.position = Vector2(0.0, 1.6)
	add_child(shadow)

	var cat := Polygon2D.new()
	cat.name = "CatSilhouette"
	cat.polygon = CAT_POINTS
	cat.color = Color.BLACK
	add_child(cat)

	_label = Label.new()
	_label.name = "LevelNumber"
	_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_label.offset_top = 5.0
	_label.offset_bottom = 5.0
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.add_theme_font_override("font", UiTheme.get_black_font())
	_label.add_theme_font_size_override("font_size", 18)
	_label.add_theme_color_override("font_color", Color.WHITE)
	_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.9))
	_label.add_theme_constant_override("outline_size", 3)
	_label.text = "1"
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_label)
	queue_redraw()


## Liga o indicador ao estado de progressão do jogador. Sem duplicar estado:
## o número exibido é sempre `player.level`.
func bind_player(player: Node) -> void:
	_player = player
	_level_shown = -1
	_refresh(false)


func _process(_delta: float) -> void:
	_refresh(true)


func _refresh(animate: bool) -> void:
	if _player == null or not is_instance_valid(_player):
		return
	var level := int(_player.get("level"))
	if level == _level_shown:
		return
	var is_first := _level_shown == -1
	_level_shown = level
	_label.text = str(level)
	if animate and not is_first:
		_pulse()


## Pulso breve de escala + brilho (spec: 350 ms, discreto).
func _pulse() -> void:
	if _pulse_tween != null and _pulse_tween.is_valid():
		_pulse_tween.kill()
	modulate = Color.WHITE
	scale = Vector2.ONE
	_pulse_tween = create_tween().set_parallel(true)
	_pulse_tween.tween_property(self, "scale", Vector2(1.12, 1.12), 0.157) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_pulse_tween.tween_property(self, "modulate", Color(1.35, 1.25, 1.05), 0.157) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_pulse_tween.chain().tween_property(self, "scale", Vector2.ONE, 0.193) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	_pulse_tween.parallel().tween_property(self, "modulate", Color.WHITE, 0.193) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)


func _draw() -> void:
	# Desenha o cromado assado cobrindo todo o controle (textura é esticada
	# proporcionalmente; o bake em 224×224 contém o círculo com margens).
	draw_texture_rect(_chrome, Rect2(Vector2.ZERO, Vector2(indicator_size, indicator_size)), false)


# --- Bake do cromado (uma vez, na carga) -----------------------------------

static func _bake_chrome() -> Image:
	var img := Image.create(BAKE_SIZE, BAKE_SIZE, false, Image.FORMAT_RGBA8)
	for y in BAKE_SIZE:
		for x in BAKE_SIZE:
			var p := Vector2(float(x) + 0.5, float(y) + 0.5)
			img.set_pixel(x, y, _shade_pixel(p))
	return img


static func _shade_pixel(p: Vector2) -> Color:
	var col := Color(0.0, 0.0, 0.0, 0.0)
	# Sombra projetada (sob tudo, fora da silhueta do badge).
	var dsh := p.distance_to(CENTER + SHADOW_OFFSET) - R_SHADOW
	if dsh > 0.0:
		col = Color(0.0, 0.0, 0.0,
				SHADOW_ALPHA * exp(-dsh * dsh / (2.0 * SHADOW_SIGMA * SHADOW_SIGMA)))
	var d := p.distance_to(CENTER)
	# Anel externo 2 (146,64,14 @ 45%), anel 1 (preto @ 65%), borda do disco.
	col = _over(col, _ring(d, R_RING1, R_RING2, Color(0.573, 0.251, 0.055, 0.45)))
	col = _over(col, _ring(d, R_BORDER, R_RING1, Color(0.0, 0.0, 0.0, 0.65)))
	col = _over(col, _ring(d, R_FILL, R_BORDER, BORDER_COLOR))
	if d < R_FILL + 1.5:
		var fill := _fill_color(p, d)
		var cover := 1.0 - _smoothstep(R_FILL - 1.4, R_FILL + 1.4, d)
		col = _over(col, Color(fill.r, fill.g, fill.b, cover))
	return col


## Cor de preenchimento: gradiente radial + iluminação interna.
static func _fill_color(p: Vector2, d: float) -> Color:
	var t := clampf(p.distance_to(GRAD_CENTER) / GRAD_RADIUS, 0.0, 1.0)
	var col: Color
	if t < 0.55:
		col = GRAD_C0.lerp(GRAD_C1, t / 0.55)
	else:
		col = GRAD_C1.lerp(GRAD_C2, (t - 0.55) / 0.45)
	# Iluminação interna: luz no topo, sombra embaixo (junto à borda).
	var n := (p - CENTER) / maxf(d, 0.001)
	var edge := maxf(R_FILL - d, 0.0)
	var top_light := 0.35 * exp(-edge / 7.0) * pow(clampf(-n.y, 0.0, 1.0), 1.6)
	var bottom_dark := 0.18 * exp(-edge / 9.0) * pow(clampf(n.y, 0.0, 1.0), 1.6)
	col += Color(top_light, top_light, top_light)
	col *= 1.0 - bottom_dark
	# Anel fino interno (inset 5 px lógicos).
	if absf(d - (R_FILL - 10.0)) <= 1.1:
		col = col.lerp(BORDER_COLOR, 0.28)
	# Reflexo superior (elipse suave, rotacionada -20°).
	var hp := p - (CENTER + Vector2(-17.0, -33.0))
	var ca := cos(deg_to_rad(20.0))
	var sa := sin(deg_to_rad(20.0))
	var xr := hp.x * ca + hp.y * sa
	var yr := -hp.x * sa + hp.y * ca
	var q := sqrt((xr / 48.0) * (xr / 48.0) + (yr / 17.0) * (yr / 17.0))
	var hl := 0.18 * exp(-2.2 * q * q)
	col += Color(hl, hl, hl)
	return Color(clampf(col.r, 0, 1), clampf(col.g, 0, 1), clampf(col.b, 0, 1), 1.0)


static func _ring(d: float, inner: float, outer: float, color: Color) -> Color:
	var aa := 1.4
	var a_in := _smoothstep(inner - aa, inner + aa, d)
	var a_out := 1.0 - _smoothstep(outer - aa, outer + aa, d)
	return Color(color.r, color.g, color.b, color.a * a_in * a_out)


static func _smoothstep(edge0: float, edge1: float, x: float) -> float:
	var t := clampf((x - edge0) / (edge1 - edge0), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


static func _over(dst: Color, src: Color) -> Color:
	var a := src.a + dst.a * (1.0 - src.a)
	if a <= 0.001:
		return Color(0.0, 0.0, 0.0, 0.0)
	var inv := 1.0 - src.a
	var r := (src.r * src.a + dst.r * dst.a * inv) / a
	var g := (src.g * src.a + dst.g * dst.a * inv) / a
	var b := (src.b * src.a + dst.b * dst.a * inv) / a
	return Color(r, g, b, a)
