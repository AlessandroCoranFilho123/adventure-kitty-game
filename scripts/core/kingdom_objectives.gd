class_name KingdomObjectives
extends RefCounted

## Registro canônico de objetivos de exploração por reino (G59 — sistema de
## mapas, §1.3/§1.6 do criador). Os ESTADOS vivem aqui — nunca nos nós —
## porque o baú de 15 Crunchies desespawna 3 s após aberto (G38) e o baú da
## espada é recriado enquanto Neko não tem espada (G48): a conclusão tem que
## sobreviver ao ciclo de vida dos objetos sem contagem duplicada.
##
## Posições NÃO são digitadas aqui: a cena injeta as coordenadas REAIS dos
## nós via `set_objective_position` (Fase 2 — mundo→mapa).
##
## Exploração (% do reino) = concluídos / total × 100 (emenda G28/GDD 11.5 —
## SEM áreas secretas nem descoberta de terreno, decisão do criador 28/11).
## Mapas de reino são COMPRADOS (G28/GDD 11.4) — sem loja ainda (PD-25):
## apenas o estado `maps_owned` existe, com Kirigakure liberado por padrão.

signal objective_completed(objective_id: String)
signal map_granted(kingdom_id: String)

const KIND_CHEST := "chest"
const KIND_MINIBOSS := "miniboss"
const KIND_BOSS := "boss"

# Definições estáveis — IDs nunca mudam de significado entre saves.
# Posições reais são injetadas pela cena em runtime. static var (e não
# const) porque `exclude_pending_boss` remove entradas em runtime.
static var DEFINITIONS: Dictionary = {
	"kirigakure": [
		{"id": "chest_kirigakure_01", "kind": KIND_CHEST,
			"label": "Baú do parkour (5 Crunchies)"},
		{"id": "chest_kirigakure_02", "kind": KIND_CHEST,
			"label": "Baú da casa (10 Crunchies)"},
		{"id": "chest_kirigakure_03", "kind": KIND_CHEST,
			"label": "Baú do oeste (50 Crunchies)"},
		{"id": "chest_kirigakure_04", "kind": KIND_CHEST,
			"label": "Baú da Espada Comum (mata — G48)"},
		{"id": "chest_kirigakure_05", "kind": KIND_CHEST,
			"label": "Baú do descanso (15 Crunchies — G38)"},
		{"id": "chest_kirigakure_06", "kind": KIND_CHEST,
			"label": "Baú da Chave (santuário)"},
		{"id": "chest_kirigakure_07", "kind": KIND_CHEST,
			"label": "Baú da Chave Especial (santuário)"},
		{"id": "miniboss_kirigakure_01", "kind": KIND_MINIBOSS,
			"label": "Miniboss do oeste"},
		{"id": "miniboss_kirigakure_02", "kind": KIND_MINIBOSS,
			"label": "Miniboss do santuário"},
		{"id": "boss_kirigakure_01", "kind": KIND_BOSS,
			"label": "Ignis, a Chama Profanada (a implementar)"},
	],
}

# IDs de recompensa dos baús do santuário → objetivos (estável, do código).
const REWARD_ID_TO_OBJECTIVE: Dictionary = {
	"key_kirigakure": "chest_kirigakure_06",
	"key_kirigakure_special": "chest_kirigakure_07",
}

var _completed: Dictionary = {}          # id -> true
var _maps_owned: Dictionary = {"kirigakure": true}
var _positions: Dictionary = {}          # id -> Vector3 (injetado pela cena)


## Costura da resposta 1B-d: se o criador decidir que o marcador do chefe só
## entra quando o Ignis existir, a cena chama isto na inicialização.
func exclude_pending_boss() -> void:
	_remove_objective("boss_kirigakure_01")


func _remove_objective(objective_id: String) -> void:
	for kingdom: String in DEFINITIONS:
		var list: Array = DEFINITIONS[kingdom]
		for i: int in list.size():
			if list[i]["id"] == objective_id:
				list.remove_at(i)
				return


## Injeta a posição REAL de um nó (Fase 2: mundo→mapa).
func set_objective_position(objective_id: String, world_position: Vector3) \
		-> void:
	_positions[objective_id] = world_position


func objective_position(objective_id: String) -> Vector3:
	return _positions.get(objective_id, Vector3.ZERO)


func objectives_for(kingdom_id: String) -> Array:
	return DEFINITIONS.get(kingdom_id, [])


func mark_completed(objective_id: String) -> void:
	if _is_known(objective_id) and not _completed.has(objective_id):
		_completed[objective_id] = true
		objective_completed.emit(objective_id)


func is_completed(objective_id: String) -> bool:
	return _completed.get(objective_id, false)


func grant_map(kingdom_id: String) -> void:
	if not _maps_owned.get(kingdom_id, false):
		_maps_owned[kingdom_id] = true
		map_granted.emit(kingdom_id)


func has_map(kingdom_id: String) -> bool:
	return _maps_owned.get(kingdom_id, false)


func owned_maps() -> Array:
	var result: Array = []
	for kingdom: String in _maps_owned:
		if _maps_owned[kingdom]:
			result.append(kingdom)
	result.sort()
	return result


## Exploração do reino (emenda G28/GDD 11.5): concluídos / total × 100,
## com guarda de divisão por zero e clamp 0–100.
func exploration_percent(kingdom_id: String) -> float:
	var objectives: Array = objectives_for(kingdom_id)
	var total := objectives.size()
	if total == 0:
		return 0.0
	var done := 0
	for objective: Dictionary in objectives:
		if _completed.get(objective["id"], false):
			done += 1
	return clampf(100.0 * float(done) / float(total), 0.0, 100.0)


func _is_known(objective_id: String) -> bool:
	for kingdom: String in DEFINITIONS:
		for objective: Dictionary in DEFINITIONS[kingdom]:
			if objective["id"] == objective_id:
				return true
	return false


# ------------------------------------------------------------- persistência
func to_save_data() -> Dictionary:
	return {
		"completed": _completed.keys(),
		"maps_owned": owned_maps(),
	}


func from_save_data(data: Dictionary) -> void:
	_completed.clear()
	var completed: Variant = data.get("completed", [])
	if typeof(completed) == TYPE_ARRAY:
		for id: Variant in completed:
			if _is_known(str(id)):
				_completed[str(id)] = true
	_maps_owned.clear()
	var maps: Variant = data.get("maps_owned", [])
	if typeof(maps) == TYPE_ARRAY:
		for kingdom: Variant in maps:
			_maps_owned[str(kingdom)] = true
	else:
		_maps_owned["kirigakure"] = true
	# §1.3: Kirigakure é SEMPRE possuído — mesmo com maps_owned ausente ou
	# vazio num save malformado, o mapa inicial não pode faltar.
	_maps_owned["kirigakure"] = true
