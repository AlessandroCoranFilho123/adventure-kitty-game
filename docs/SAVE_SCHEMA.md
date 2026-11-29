# Adventure Kitty — Save Schema

> **Projeto:** Adventure Kitty  
> **Documento:** Schema REAL de save (descrição do código — não é decisão)  
> **Versão:** 2.0
> **Última atualização:** 22/11/2026 (A-12: seções renumeradas para v5; nível/skill_points/cure_charges documentados; chave kibble removida — v4)
> **Status:** descrição da implementação atual (`scripts/save/save_manager.gd`, `scripts/prototype3d/arena_3d.gd`, `scripts/prototype3d/player_3d.gd`, `scripts/core/inventory.gd`)  
> **Referências:** G30 (política), Q26 (.bak), D11 (quarentena), D14 (chave legada), TECHNICAL_DESIGN.md §13

---

# 1. Visão geral

- **Formato:** JSON (`JSON.stringify` com indentação), um arquivo por slot.
- **Localização:** `user://saves/slot_N.json` (N = 0..2 — três slots; `SLOT_COUNT = 3`).
- **Versão do schema:** `SAVE_VERSION = 6` (G59, 28/11/2026 — `save_version` no payload; fonte: `scripts/save/save_manager.gd`). Save de versão
  **mais nova** que a do jogo é recusado com aviso (`push_warning`) e tratado como não carregável.
- **Escrita atômica (AK-030/L4):** grava em `slot_N.json.tmp`, valida relendo o `.tmp`
  (JSON parseável + `save_version` presente) e só então promove com rename; o slot anterior
  é copiado para `slot_N.json.bak` antes da promoção.
- **Quarentena (AK-033/D11):** arquivo ilegível/JSON inválido/tipos inválidos no nível
  principal → cópia preservada em `slot_N.json.corrupt` + aviso; o slot é tratado como
  Corrompido (sem carregamento; sobrescrita só com confirmação explícita).
- **Sanitização (AK-137):** valores `float` não finitos (NaN/inf) são zerados antes de
  gravar (`_sanitize_finite`), recursivo em dicts/arrays.
- **Backup `.bak` (Q26, 12/11/2026):** **uma cópia por slot** — política aprovada; sem
  múltiplas gerações. Recuperação a partir do `.bak` quando o principal estiver corrompido.
- **Diretório injetável:** `SaveManager.save_dir` (padrão `user://saves`) — as suítes de
  teste usam `user://test_saves`; o save real fica intacto (L0/AK-036). Override por CLI:
  `godot … ++ --save-dir=<dir>`.

# 2. Payload (v2)

```json
{
  "save_version": 6,
  "saved_at": "<data/hora UTC do sistema>",
  "meta": {
    "character": "Neko",
    "location": "string (ex.: 'Domínio de Kirigakure — arena de teste')",
    "progress": "string descritiva (ex.: '3 inimigos derrotados')",
    "playtime_seconds": 0.0
  },
  "player": {
    "pos": [x, y, z],
    "health": <meios-corações atuais>,
    "max_health": <meios-corações máximos>,
    "xp": 0.0,
    "crunchies": 0.0,
    "has_sword": true,
    "cure_charges": 4,
    "level": 1,
    "skill_points": 0,
    "last_rest": [0.0, 0.8, 41.0],
    "has_last_rest": false,
    "inventory": { "<item_id>": { "count": 1 } }
  },
  "world": {
    "enemies_defeated": 0,
    "map_unlocked": false,
    "rest_points": ["kirigakure_forest"],
    "objectives": {
      "completed": ["chest_kirigakure_01"],
      "maps_owned": ["kirigakure"]
    }
  }
}
```

Notas:
- **`player.crunchies` é a chave da moeda desde a v4 (rename SEM migração — saves todos novos; decisão do criador registrada no CHANGELOG 16/11/2026 e REFORÇADA em P3/G48: a D14/D18 ficam revogadas NESTE PONTO)**
- **`player.has_sword` (v3, G36):** posse da espada — o ataque fica bloqueado enquanto
  `false` (fase de abertura). Saves antigos sem o campo: migrado para `true`.
- **`world.map_unlocked` / `world.rest_points` (v3, G36):** rede de fast travel (ids de
  pontos desbloqueados, ex. `kirigakure_forest`). A primeira interação com um banco de
  descanso desbloqueia. **`map_unlocked` é LEGADO do minimapa removido (G47/G59) — mantido
  por compatibilidade de schema, SEM efeito atual; o mapa de reinos vive em
  `world.objectives.maps_owned` (v6, G59).**
- **`world.objectives` (v6, G59 — 28/11/2026):** registro de objetivos de exploração e
  mapas possuídos, INDEPENDENTE dos nós (baú 15C desespawna — G38; baú da espada é
  recriado — G48; a conclusão vive no registro). `completed`: ids estáveis
  (`chest_kirigakure_01..07`, `miniboss_kirigakure_01..02`, `boss_kirigakure_01` —
  Ignis pendente da resposta 1B-d); ids desconhecidos no load são descartados.
  `maps_owned`: reinos com mapa comprado (G28/GDD 11.4) — Kirigakure SEMPRE possuído
  (decisão §1.3; coerção no load mesmo com array vazio/ausente). % de exploração =
  concluídos/total × 100 por reino (emenda G28/GDD 11.5) — derivável destes estados.
  Migração v5→v6: objectives vazio + Kirigakure.
  **Correção de migração pré-existente (28/11/2026):** o bloco v2→v3 rodava para toda
  versão ≥ 2 e recolocava `map_unlocked=false`/`rest_points=[]` sobre saves reais
  v4/v5 — agora só para saves v2 (`version < 3`); exposto pelo teste de migração do G59.
- **`player.inventory`:** dicionário `id → {count}`; ids desconhecidos no load são
  preservados com id e contagem (não descartados silenciosamente).
- **`meta`/`player` com tipo inválido** no nível principal → slot tratado como corrompido (AK-138).
- No load, `max_health` é clampeado a `[1, 40]` (PLAYER_MAX_HEALTH_MAX), `health` a
  `[1, max_health]`, `xp` a `≥ 0`, posição dentro da área jogável (AK-034/035).

# 3. Migração v1 → v2 → v3

Saves v1 (sem `"meta"`) são normalizados no load (`load_slot`):

| Campo v1 | Campo v2 | Normalização |
|---|---|---|
| `player.health` | `player.health`/`player.max_health` | ambos = health v1 (padrão 10.0) |
| — | `player.xp` | 0.0 |
| `player.x`/`player.y` | `player.pos` | `[x, 0.4, y]` |
| `location` (nível raiz) | `meta.location` | valor preservado (padrão "Desconhecido") |
| — | `meta.character` | "Neko" |
| — | `meta.progress` | "" |
| — | `meta.playtime_seconds` | 0.0 |

O tempo de jogo é contabilizado por sessão (`_session_seconds`) e consolidado com a base
do slot (`_slot_base_seconds`) em `get_total_playtime()`; `start_session()` reinicia a
contagem (novo jogo) ou parte do tempo gravado (continuar).

**v4 (16/11/2026 — decisão do criador no CHANGELOG; P3/G48 revoga D14/D18 neste ponto):** `player.kibble` → **`player.crunchies`** (rename SEM migração — saves todos novos).
**v5 (21/11/2026 — Fase 3/Sessão C):** adiciona `player.level`, `player.skill_points`, `player.cure_charges` e `world.map_unlocked`/`world.rest_points` (G36); sem migração de campos renomeados (saves todos novos desde a v4).
**v2 → v3 (16/11/2026 — G36):** saves v2 ganham `player.has_sword = true` (a era v2
sempre tinha a espada equipada), `world.map_unlocked = false` e `world.rest_points = []`.
A aplicação dos campos acontece no consumo (`player.load_save_data` / arena).

# 4. Fluxo de salvamento (G30)

- **Automático:** nos pontos de descanso (G25 — previsto; o protótipo salva via pausa).
- **Manual:** somente via **Salvar e Sair** no menu de pausa — persiste → verifica
  re-lendo o slot → volta ao menu (`pause_menu.gd _save_and_exit`); ponto único de
  serialização: `arena_3d.collect_save_data()` → `player.to_save_data()` (L4/AK-031).
- Slots nunca são sobrescritos automaticamente por outro slot; cópia/sobrescrita exige
  confirmação explícita.
- **Metadados de menu** (`slot_info`): character, location, progress, playtime (hh:mm),
  saved_at, flag `corrupted`; slots de versão mais nova exibem "Versão mais nova".
- `has_any_save()`/`most_recent_slot()` alimentam o menu (Continuar).

# 5. O que o G30 exige e ainda NÃO é persistido

Lista comparativa entre G30 ("Persistir: ...") e o schema atual (v5):

- ~~Equipamentos~~ — **a Espada Comum persiste desde a v3 (G36)**; equipamentos futuros
  entram conforme implementados.
- ~~Pontos de descanso descobertos / rede de fast travel~~ — **persistidos desde a v3**
  (`world.rest_points`), junto com o desbloqueio do minimapa (`world.map_unlocked`).
- Progresso dos reinos (o protótipo tem apenas Kirigakure — `meta.location` fixa do protótipo; G50: o resumo mostra só o reino).
- Sachês recuperados.
- Chefes derrotados (`world.enemies_defeated` conta apenas inimigos comuns da arena).
- **Já persistidos desde a v5 (Fase 3):** `level`, `skill_points`, `cure_charges` — a tabela de XP/níveis está em GAME_BALANCE §5 (P4/G48).
- Habilidades desbloqueadas e pontos de habilidade (só XP acumulado).
- ~~Progresso de exploração (categorias G28) e mapas comprados~~ — **PERSISTIDO desde a v6 (G59):** `world.objectives` (ids estáveis por reino + `maps_owned`); a fórmula de exploração é a emenda G28/GDD 11.5 (sem categorias separadas).
- Missões (ativas/concluídas).

Cada item entra no schema conforme o sistema correspondente for implementado — o schema
deve acompanhar o jogo, não o contrário. Nenhuma decisão nova é registrada aqui.
