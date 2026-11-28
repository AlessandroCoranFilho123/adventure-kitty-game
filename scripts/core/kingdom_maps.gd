class_name KingdomMaps
extends RefCounted

## Contrato mundo→mapa dos reinos (G59 — Fase 2/3 do sistema de mapas).
##
## A textura de Kirigakure nasce de CAPTURA ORTOGRÁFICA da cena real
## (tests/capture_map_ortho.gd, estilizada por tools/map_style.py):
##   - câmera ortográfica em (0, 150, 0), pitch −90°, "up" = −Z;
##   - viewport 2048², camera.size = 220 m (muros em ±110, G38/D9);
##   - esc ≈ 9,31 px/m; ORIGEM no centro da imagem;
##   - x_px = 1024 + x_m × esc ; y_px = 1024 + z_m × esc
##     (o Z do mundo cresce para BAIXO na imagem — norte no topo; não há
##     inversão adicional: o eixo Z vira o Y da imagem com o mesmo sinal).
## Prova por objeto conhecido: banco de descanso (57, −33) → (1554, 717);
## baú da Chave Especial (0, −103.5) → (1024, 61) — testes unitários.

const WORLD_METERS := 220.0        # muros em ±110 (G38/D9)
const MAP_SIZE_PX := 2048          # 9,3 px/m (referência do criador)
const GENERATION := 1              # captura de 28/11/2026 — regenerar = +1

# Reinos (nomes oficiais O25/KINGDOMS §2.1 — não traduzir/alterar).
# texture = mapa-base capturado; vazio = reino SEM cenário/sem mapa
# (limitação registrada — G59 §6: nenhum mapa real para reinos sem geometria).
const KINGDOMS: Array = [
	{"id": "kirigakure", "name": "Domínio de Kirigakure",
		"texture": "res://assets/ui/map_kirigakure_terrain.png"},
	{"id": "ourobor", "name": "As Terras de Ourobor", "texture": ""},
	{"id": "brasa_verde", "name": "Selva de Brasa-Verde", "texture": ""},
	{"id": "zuleida", "name": "Oásis de Zuleida", "texture": ""},
	{"id": "kazlora", "name": "Cordilharia de Kazlora", "texture": ""},
	{"id": "khem_amun", "name": "Sultanato de Khem-Amun", "texture": ""},
	{"id": "elderglen", "name": "Ilha de Elderglen", "texture": ""},
	{"id": "veridia", "name": "Mirante de Veridia", "texture": ""},
	{"id": "phra_siam", "name": "Domínio de Phra-Siam", "texture": ""},
	{"id": "skalheim", "name": "Fiordes de Skalheim", "texture": ""},
]


static func scale_px_per_meter() -> float:
	return MAP_SIZE_PX / WORLD_METERS


## Mundo → pixel do mapa-base (origem no centro; norte no topo).
static func world_to_map_px(world_position: Vector3) -> Vector2:
	var s := scale_px_per_meter()
	return Vector2(MAP_SIZE_PX / 2.0 + world_position.x * s,
			MAP_SIZE_PX / 2.0 + world_position.z * s)


static func kingdom_name(kingdom_id: String) -> String:
	for kingdom: Dictionary in KINGDOMS:
		if kingdom["id"] == kingdom_id:
			return kingdom["name"]
	return ""


## Caminho da textura do mapa-base; "" quando o reino não tem captura.
static func kingdom_texture(kingdom_id: String) -> String:
	for kingdom: Dictionary in KINGDOMS:
		if kingdom["id"] == kingdom_id:
			return kingdom["texture"]
	return ""
