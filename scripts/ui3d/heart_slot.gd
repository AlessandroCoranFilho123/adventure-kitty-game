class_name HeartSlot
extends Control

## Um coração da HUD (O5): cheio, meio (metade esquerda preenchida) e vazio.
## Recebe unidades (2 = cheio, 1 = meio, 0 = vazio) — sem lógica de saúde aqui.
## Transição de dano (especificação do criador, 03/12/2026 — código base
## Gemini, adaptado): tremor horizontal curto com rachadura sobre a metade
## perdida; ao terminar, troca a textura para o novo estado. Sprites do
## criador em assets/sprites/ (ASSET_REGISTRY §2.0.2, revisão 04/12/2026).

const UNITS_FULL: int = 2
const UNITS_HALF: int = 1

## Tremor de dano: sequência de offsets horizontais (px) e durações (s),
## encerrada pelo retorno suave a zero. Total ≈ 0,215 s.
const SHAKE_OFFSETS_PX: Array[float] = [-3.0, 3.0, -2.0, 1.5]
const SHAKE_DURATIONS_S: Array[float] = [0.035, 0.045, 0.045, 0.045]
const SHAKE_RETURN_S: float = 0.04

var _visual_pivot: Control
var _heart_texture: TextureRect
var _crack_overlay: TextureRect
var _tex_full: Texture2D
var _tex_half: Texture2D
var _tex_empty: Texture2D
var _current_units: int = UNITS_FULL
var _active_tween: Tween


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tex_full = load(UiTheme.TEX_HEART_FULL)
	_tex_half = load(UiTheme.TEX_HEART_HALF)
	_tex_empty = load(UiTheme.TEX_HEART_EMPTY)
	_visual_pivot = _make_full_rect_control()
	_visual_pivot.name = "VisualPivot"
	add_child(_visual_pivot)
	_heart_texture = _make_sprite_rect()
	_heart_texture.name = "HeartTexture"
	_visual_pivot.add_child(_heart_texture)
	_crack_overlay = _make_sprite_rect()
	_crack_overlay.name = "CrackOverlay"
	_crack_overlay.texture = load(UiTheme.TEX_HEART_CRACK)
	_crack_overlay.visible = false
	_visual_pivot.add_child(_crack_overlay)
	_apply_texture(_current_units)


## Estado imediato (cura, dano em outro coração, carga inicial): sem animação.
func set_health_instant(units: int) -> void:
	_current_units = clampi(units, 0, UNITS_FULL)
	if _active_tween != null and _active_tween.is_valid():
		_active_tween.kill()
	_crack_overlay.visible = false
	_visual_pivot.position = Vector2.ZERO
	_apply_texture(_current_units)


## Transição de dano: mantém o estado anterior visível durante o impacto
## (rachadura sobre a metade perdida), treme e só então aplica o novo estado.
func play_damage_transition(new_units: int) -> void:
	new_units = clampi(new_units, 0, UNITS_FULL)
	if new_units >= _current_units:
		set_health_instant(new_units)
		return

	if _active_tween != null and _active_tween.is_valid():
		_active_tween.kill()

	_apply_texture(_current_units)

	## Posiciona a rachadura na metade que será perdida:
	## cheio→meio perde a metade direita (flip_h = false); meio→vazio perde
	## a metade esquerda, preenchida (flip_h = true).
	_crack_overlay.flip_h = _current_units == UNITS_HALF and new_units == 0
	_crack_overlay.visible = true

	_current_units = new_units
	_visual_pivot.position = Vector2.ZERO

	_active_tween = create_tween().set_trans(Tween.TRANS_SINE)
	for i in SHAKE_OFFSETS_PX.size():
		_active_tween.tween_property(_visual_pivot, "position:x",
				SHAKE_OFFSETS_PX[i], SHAKE_DURATIONS_S[i])
	_active_tween.tween_property(_visual_pivot, "position:x", 0.0, SHAKE_RETURN_S)
	_active_tween.tween_callback(_finish_damage_transition)


func _finish_damage_transition() -> void:
	_crack_overlay.visible = false
	_visual_pivot.position = Vector2.ZERO
	_apply_texture(_current_units)


func _apply_texture(units: int) -> void:
	match units:
		UNITS_FULL:
			_heart_texture.texture = _tex_full
		UNITS_HALF:
			_heart_texture.texture = _tex_half
		_:
			_heart_texture.texture = _tex_empty


func _make_full_rect_control() -> Control:
	var control := Control.new()
	control.set_anchors_preset(Control.PRESET_FULL_RECT)
	control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return control


func _make_sprite_rect() -> TextureRect:
	var rect := TextureRect.new()
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_SCALE
	rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rect
