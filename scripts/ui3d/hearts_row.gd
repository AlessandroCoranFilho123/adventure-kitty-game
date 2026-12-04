class_name HeartsRow
extends Control

## Fileira de corações da HUD (O5), topo-esquerda. Recebe unidades inteiras
## (meios-corações) já convertidas do sinal `health_changed` do
## HealthComponent e distribui por HeartSlots: no dano, SOMENTE o coração
## afetado anima (HealthHUD do Gemini, adaptado — Q5: máximo DINÂMICO de
## 5 a 20 corações, não fixo). Sem lógica de saúde aqui.

const HEART_SIZE := Vector2(16, 16)  # sprite 32 px em escala 0,5 (pixel art)
const HEART_GAP: float = 2.0
const UNITS_PER_HEART: int = 2

var _slots: Array[HeartSlot] = []
var _last_units: int = -1  # -1 = primeira leitura (sempre instantânea)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## current_units: 0..total_hearts * 2 (cada unidade = meio coração).
func update_units(current_units: int, total_hearts: int) -> void:
	total_hearts = maxi(total_hearts, 1)
	_ensure_slot_count(total_hearts)
	var new_units := clampi(current_units, 0, total_hearts * UNITS_PER_HEART)

	if _last_units < 0 or new_units >= _last_units:
		for i in _slots.size():
			_slots[i].set_health_instant(
					clampi(new_units - i * UNITS_PER_HEART, 0, UNITS_PER_HEART))
		_last_units = new_units
		return

	## Último coração que tinha vida antes do dano: é o que anima.
	var last_affected := clampi(int(floor(float(_last_units - 1) / UNITS_PER_HEART)),
			0, _slots.size() - 1)
	for i in _slots.size():
		var slot_units := clampi(new_units - i * UNITS_PER_HEART, 0, UNITS_PER_HEART)
		if i == last_affected:
			_slots[i].play_damage_transition(slot_units)
		else:
			_slots[i].set_health_instant(slot_units)
	_last_units = new_units


## Largura atual da fileira (para posicionar elementos à direita, ex.: cura).
func row_width() -> float:
	if _slots.is_empty():
		return 0.0
	return _slots.size() * HEART_SIZE.x + (_slots.size() - 1) * HEART_GAP


func _ensure_slot_count(total_hearts: int) -> void:
	while _slots.size() < total_hearts:
		var slot := HeartSlot.new()
		slot.name = "Heart%d" % _slots.size()
		slot.size = HEART_SIZE
		slot.position = Vector2(_slots.size() * (HEART_SIZE.x + HEART_GAP), 0.0)
		add_child(slot)
		_slots.append(slot)
	while _slots.size() > total_hearts:
		var slot: HeartSlot = _slots.pop_back()
		slot.queue_free()
