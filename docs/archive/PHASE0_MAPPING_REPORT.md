# Fase 0 — Mapeamento de Kirigakure (Somente Leitura)

**Data:** 03/12/2026  
**Arquivo:** `scenes/world/kirigakure_environment.tscn`  
**Linhas:** 1.813  
**Tamanho:** 120.442 bytes (~118 KB)  
**StaticBody3D:** 151

---

## A) Nós por Categoria

### 1. Casas (10 casas — N33)
| Nó | Tipo | Mesh | Colisor (StaticBody3D) | Posição | Escala |
|---|---|---|---|---|---|
| SabuHouse | Node3D | house_grande.obj (res40) | Collider (house_shape_a: 4.6×2.5×3.2) | (0, 0.8, 41) | 1,1,1 |
| WorkerHouse | Node3D | house_worker.obj (res41) | Collider (house_shape_b: 3.6×2.35×2.8) | (15, 0.8, 33) | 1,1,1 |
| Shop | Node3D | house_shop.obj (res42) | Collider (house_shape_c: 4.2×2.5×3) | (-15, 0.8, 30) | 1,1,1 |
| House4 | Node3D | house_worker.obj (res41) | Collider (house_shape_b) | (44, 0.8, 8) | 1,1,1 |
| House5 | Node3D | house_shop.obj (res42) | Collider (house_shape_c) | (-38, 0.8, 20) | 1,1,1 |
| House6 | Node3D | house_grande.obj (res40) | Collider (house_shape_a) | (58, 0.8, 12) | 1,1,1 |
| House7 | Node3D | house_worker.obj (res41) | Collider (house_shape_b) | (-45, 0.8, 45) | 1,1,1 |
| House8 | Node3D | house_shop.obj (res42) | Collider (house_shape_c) | (-62, 0.8, -48) | 1,1,1 |
| House9 | Node3D | house_worker.obj (res41) | Collider (house_shape_b) | (70, 0.8, -55) | 1,1,1 |
| House10 | Node3D | house_grande.obj (res40) | Collider (house_shape_a) | (-20, 0.8, -60) | 1,1,1 |

**Observação:** Modelo e colisor são **nós irmãos separados** (Node3D → Model + Collider). Mover o pai move ambos, mas editar um individualmente descola.

### 2. Torii
- **Nenhum torii presente** na cena atual (N33: "quantidade/localização OPEN").

### 3. Lanternas
- **Nenhuma lanterna presente** na cena atual.

### 4. Montanhas/Colinas (60 montanhas — 3 meshes: mountain_a/b/c.obj)
| Faixa | Mesh | Material | Colisor (CylinderShape3D) | Qtd |
|---|---|---|---|---|
| Mountain1–3 | mountain_a/b/c | grass/rock/snow | mountshape1–3 | 3 |
| Mountain4–6 | mountain_b/c/a | grass/rock/snow | mountshape4–6 | 3 |
| ... | ... | ... | ... | ... |
| Mountain58–60 | mountain_a/b/c | grass/rock/snow | mountshape58–60 | 3 |

**Total:** 60 montanhas, cada uma com Node3D → Model (MeshInstance3D) + Body (StaticBody3D + CollisionShape3D). Escala 13.4 ou 15.5.

### 5. Vegetação Quaternius (Árvores — Trees: 20, Forest: 60 = 80 total)
| Grupo | Instâncias | Mesh (gltf) | Colisor (TrunkBody) |
|---|---|---|---|
| Trees (perto da vila) | 20 | Pine_4/2/1, CommonTree_2/1/4, DeadTree_4 | CapsuleShape3D (r=0.4, h=5.0) |
| Forest (mata ao norte) | 60 | Pine_1/2, CommonTree_1/2/4, DeadTree_4, Bush_Common, Grass_*, Fern_1, Flower_*, Mushroom_*, Pebble_* | CapsuleShape3D (r=0.4, h=5.0) |

**Estrutura:** Node3D (transform) → Model (instância gltf) + TrunkBody (StaticBody3D + CollisionShape3D).

### 6. Vegetação Decorativa / Grama / Flores (Smalls: 49 nós)
| Tipo | Recurso | Qtd | Colisor |
|---|---|---|---|
| Bush_Common / Bush_Common_Flowers | res17, res18 | ~14 | **Nenhum** |
| Grass_Wispy_Tall / Grass_Common_Tall / Grass_Common_Short | res19, res20, res21 | ~12 | **Nenhum** |
| Pebble_Round_1/3, Pebble_Square_2 | res22, res23, res24 | ~5 | **Nenhum** |
| Mushroom_Common / Mushroom_Laetiporus | res25, res26 | ~4 | **Nenhum** |
| Flower_4_Group / Flower_3_Group | res27, res28 | ~4 | **Nenhum** |
| Fern_1 | res29 | ~2 | **Nenhum** |
| FallenLog (Props) | res31 (glb) | 2 | **Nenhum** |
| OakStump (Props) | res32 (glb) | 2 | **Nenhum** |

**Total Smalls:** 49 nós Node3D → Model (instância gltf), **sem colisão**.

### 7. Santuário
- **SanctuaryMesh** (MeshInstance3D): `sabu_sanctuary.obj` (res47) — **sem colisor próprio**
- **SanctuaryColliders** (Node3D): 12 StaticBody3D com BoxShape3D (terraço, rampa, muros com vãos de porta) — **colisão separada do mesh**

### 8. Baús (3 baús estáticos do mundo — G38)
| Nó | Tipo | Posição | Recompensa | Trancado |
|---|---|---|---|---|
| ChestParkour | Chest (res43) | (0.7, 0.4, -0.3) filho de ParkEnd | 5 Crunchies | Não |
| ChestHouse | Chest (res43) | (-3, 0.02, 50.5) | 10 Crunchies | Não |
| ChestWest | Chest (res43) | (-75, 0.02, -25) | 50 Crunchies | **Sim** (liberado ao derrotar miniboss oeste) |

### 9. Bancos
- **Nenhum banco fixo** na cena (o banco surge via código em `arena_3d.gd` pós-tutorial).

### 10. Água / Parkour
- **Water** (MeshInstance3D): BoxMesh 30×0.5×46 com material transparente — **sem colisor**
- **Parkour** (Node3D): 5 pedras (ParkStart, ParkRock1–4, ParkEnd) cada uma com Model (gltf escalado 7×4×7) + Collider (StaticBody3D + CylinderShape3D r=1.7, h=0.5)
- ChestParkour é filho de ParkEnd

### 11. Colisores Globais
- **Floor** (StaticBody3D): BoxShape3D 220×1×220 + FloorMesh (BoxMesh 331×1×359 com textura grama)
- **Path** (MeshInstance3D): BoxMesh 3×0.06×110 — **sem colisor**
- **Bounds** (StaticBody3D): 4 paredes (WallW/E/N/S) BoxShape3D 1×8×222 / 222×8×1 em ±110

---

## B) Referências de Scripts/Testes a Caminhos de Nós

### `scripts/prototype3d/arena_3d.gd`
| Linha | Caminho Referenciado | Tipo de Acesso | Contexto |
|---|---|---|---|
| 109 | `Environment/ChestParkour` | `get_node_or_null(NodePath)` | Baú do parkour (objetivo) |
| 109 | `Environment/ChestHouse` | `get_node_or_null(NodePath)` | Baú atrás da casa (objetivo) |
| 109 | `Environment/ChestWest` | `get_node_or_null(NodePath)` | Baú oeste (objetivo, trancado) |
| 378 | `Environment/ChestWest` | `get_node_or_null("Environment/ChestWest")` | Destrancar ao matar miniboss oeste |
| 411 | `Environment/Trees` | `get_node("Environment/Trees")` | Validação colisão troncos (live_validation) |

### `scripts/world/sanctuary.gd`
- **Não referencia nós da cena `kirigakure_environment.tscn`** — constrói toda a estrutura (portas, gatilhos, inimigos, baús) **por código** em `_build_structure()`. O nó `Sanctuary` é instanciado via `.new()` pela arena.

### `scripts/prototype3d/chest.gd`
- **Não referencia nós da cena** — usa `$Model/ChestLid`, `$Prompt`, `$EventSfx`, `$InteractArea` **internos à própria cena `chest.tscn`**.

### `scripts/prototype3d/bench_rest.gd`
- **Não referencia nós da cena** — carrega `Bench.gltf` e usa `$Prompt`, `$InteractArea` internos.

### `tests/live_validation.gd`
| Linha | Caminho Referenciado | Tipo de Acesso | Contexto |
|---|---|---|---|
| 411 | `Environment/Trees` | `arena.get_node("Environment/Trees")` | Iterar filhos para achar `TrunkBody` |

### `tests/smoke_newgame_flow.gd`
| Linha | Caminho Referenciado | Tipo de Acesso | Contexto |
|---|---|---|---|
| 169 | `Chest` | `arena.get_node_or_null("Chest")` | Baú da espada na mata (criado por código, **não** na environment) |
| 229 | `BenchRest` | `tree.current_scene.get_node_or_null("BenchRest")` | Banco criado por código |
| 325 | `Sanctuary` | `arena.get_node_or_null("Sanctuary")` | Santuário instanciado por código |

### `tests/capture_map_ortho.gd`
| Linha | Caminho Referenciado | Tipo de Acesso | Contexto |
|---|---|---|---|
| 56 | `arena.get_node_or_null(NodePath(chest))` | Variável `chest` = `"Environment/ChestParkour"` etc. | Captura de mapa |

---

## C) Tabela de Contrato: Nó → Quem Depende

| Nó (caminho na `kirigakure_environment.tscn`) | Dependentes (arquivo:linha) | Ação Necessária se Caminho Mudar |
|---|---|---|
| `Environment/ChestParkour` | `arena_3d.gd:109`, `capture_map_ortho.gd:56` | Atualizar `WORLD_CHEST_OBJECTIVE_IDS` e `get_node_or_null` |
| `Environment/ChestHouse` | `arena_3d.gd:109`, `capture_map_ortho.gd:56` | Atualizar `WORLD_CHEST_OBJECTIVE_IDS` e `get_node_or_null` |
| `Environment/ChestWest` | `arena_3d.gd:109,378`, `capture_map_ortho.gd:56` | Atualizar `WORLD_CHEST_OBJECTIVE_IDS` e ambos `get_node_or_null` |
| `Environment/Trees` | `live_validation.gd:411` | Atualizar `get_node("Environment/Trees")` |
| `Environment` (pai raiz) | Implícito — todos os acima são filhos | Não renomear `Environment` |

**Nós NÃO referenciados por scripts/testes (livres para reestruturar):**
- Todas as casas (`SabuHouse`, `WorkerHouse`, `Shop`, `House4`–`House10`)
- Todas as montanhas (`Mountains/Mountain1`–`Mountain60`)
- Toda vegetação (`Trees/Tree1`–`Tree20`, `Forest/ForestTree21`–`ForestTree60`, `Smalls/Small1`–`Small49`)
- `SanctuaryMesh`, `SanctuaryColliders` e seus filhos
- `Water`, `Parkour` e seus filhos
- `Floor`, `Path`, `Bounds`, `Props`

---

## D) Métricas

| Métrica | Valor |
|---|---|
| Total de nós (aproximado) | ~450 |
| StaticBody3D | 151 |
| MeshInstance3D (modelos) | ~180 |
| Node3D (containers/transforms) | ~120 |
| Casas (modelo + colisor separado) | 10 |
| Montanhas (modelo + colisor separado) | 60 |
| Árvores com tronco colidível | 80 |
| Vegetação decorativa (sem colisão) | 49 |
| Baús estáticos | 3 |
| Santuário (mesh + 12 colisores separados) | 1 + 12 |

---

## Conclusão da Fase 0

A cena é **monolítica** com **modelo e colisor como nós irmãos separados** em 70+ objetos (10 casas + 60 montanhas + 80 árvores). Isso impede edição fluida no editor: mover uma casa exige selecionar e mover dois nós; rotacionar exige rotacionar ambos.

**Contrato estabelecido:** Os 4 caminhos listados na Tabela C **não podem mudar** sem atualizar os dependentes no mesmo commit. Todos os demais nós são livres para reestruturação na Fase 1/2.

---

## Próxima Fase

**Fase 1:** Criar `scenes/world/props/` com uma cena por objeto (house_worker, house_shop, house_grande, torii, stone_lantern, vegetação decorativa fixa) contendo MeshInstance3D + StaticBody3D com CollisionShape3D justo. Substituir no `kirigakure_environment.tscn` mantendo transforms idênticos e nomes de instância onde houver dependência.