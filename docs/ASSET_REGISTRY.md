# Adventure Kitty — Asset Registry

> **Projeto:** Adventure Kitty
> **Documento:** Asset Registry
> **Versão:** 1.0
> **Última atualização:** 04/11/2026
> **Status:** Registro vivo
> **Referências:** ART_BIBLE.md, THIRD_PARTY_LICENSES.md

---

# 1. Objetivo

Inventário de todos os assets do projeto, com proveniência e condições de uso. Todo asset adicionado ao repositório deve ser registrado aqui. Assets sem proveniência conhecida não devem ser utilizados.

# 2. Assets atuais

## 2.1. Áudio — placeholders do protótipo

**Origem:** gerados programaticamente por script Python (stdlib `wave`/`math`), 2026-11-04. Sem conteúdo de terceiros. Uso: apenas feedback provisório do protótipo técnico; não são a identidade sonora final.

| Arquivo | Descrição | Uso |
|---|---|---|
| `assets/audio/sfx/swing.wav` | Sopro de ataque | Ataque básico de Neko |
| `assets/audio/sfx/hit.wav` | Impacto | Acerto em inimigo |
| `assets/audio/sfx/block.wav` | Bloqueio metálico | Bloqueio bem-sucedido |
| `assets/audio/sfx/parry.wav` | Deflexão | Parry normal |
| `assets/audio/sfx/perfect_parry.wav` | Ping agudo | Parry perfeito (identidade sonora distinta) |
| `assets/audio/sfx/posture_break.wav` | Quebra | Quebra de postura |
| `assets/audio/sfx/dodge.wav` | Whoosh | Esquiva |
| `assets/audio/sfx/enemy_telegraph.wav` | Aviso ascendente | Telegraph de ataque inimigo |
| `assets/audio/sfx/enemy_hit.wav` | Impacto pesado | Acerto inimigo em Neko |

## 2.2. Visual — pixel art gerada programaticamente

**Origem:** gerada por `tools/asset_generation/generate_sprites.py` (Python stdlib, desenho pixel a pixel, sem conteúdo de terceiros), 04/11/2026. Placeholders de qualidade para o protótipo — **não** são a direção visual final (ART_BIBLE.md seção 6).

| Arquivo | Descrição | Uso |
|---|---|---|
| `assets/sprites/neko_sheet.png` | Neko: 8 direções × 13 linhas (idle 2, walk 4, ataque 3, bloqueio, esquiva, dano, morte), células 24×24 | Player |
| `assets/sprites/sabu_sheet.png` | Sabu: 8 direções × 4 linhas (idle 2, talk 2), células 24×24 | Cutscene (retrato) |
| `assets/sprites/enemy_sheet.png` | Inimigo de teste: 8 direções × 6 linhas (idle 2, windup, ataque, dano, morte), células 24×24 | TestEnemy |
| `assets/sprites/tile_grass.png` | Tile 16×16 de grama, sem emenda | Vila/arena (piso) |
| `assets/sprites/tile_wall.png` | Tile 16×16 de pedra (tijolos) | Arena (paredes) |
| `assets/sprites/tile_dirt.png` | Tile 16×16 de terra, sem emenda | Vila (caminhos) |
| `assets/sprites/rock.png` | Rocha 44×44 | Arena (obstáculos) |
| `assets/sprites/lantern.png` | Lanterna de papel 16×26 | Vila (decoração) |
| `assets/sprites/torii.png` | Torii 80×72 | Vila (portal do spawn) |
| `assets/sprites/npc_cat_white_sheet.png` | Aldeão branco: 8 direções × 6 linhas (idle 2, walk 4) | NPC da vila |
| `assets/sprites/npc_cat_brown_sheet.png` | Aldeão marrom: 8 direções × 6 linhas (idle 2, walk 4) | NPC da vila |

## 2.3. Derivados de packs fornecidos pelo criador (base não-redistributiva)

**Origem:** packs de assets baixados pelo criador e usados apenas como BASE, conforme sua instrução — recoloração de paleta integral por `tools/asset_generation/derive_from_packs.py`, produzindo versões próprias. **Os packs originais NÃO estão no repositório** (pasta temporária excluída após a derivação). Proibições de redistribuição: ver THIRD_PARTY_LICENSES.md §4. Rever todas as bases antes do lançamento comercial.

| Arquivo | Base | Modificação |
|---|---|---|
| `assets/sprites/village/house_machiya.png` (96×128) | Cute Fantasy Free — `House_1_Wood_Base_Blue` | Madeira → escura (machiya); telhado azul/teal → telhas slate; acento azul → vermelho |
| `assets/sprites/village/tree_sakura.png` (64×80) | Cute Fantasy Free — `Oak_Tree` | Folhagem verde → flor de cerejeira (4 tons de rosa); tronco → madeira escura |
| `assets/sprites/village/fence.png` (64×64) | Cute Fantasy Free — `Fences` | Madeira → escura |
| `assets/sprites/village/fence_post.png` / `fence_rail.png` (16×16) | células extraídas de `Fences` | mesmo mapeamento de madeira |
| `assets/sprites/village/chest.png` (16×16) | Cute Fantasy Free — `Chest` | Madeira → escura; metal → latão |

# 3. Estrutura de registro para assets futuros

Cada asset futuro deve ser registrado com:

```text
Arquivo:          caminho no repositório
Tipo:             sprite | tileset | áudio | fonte | efeito | outro
Origem:           própria | terceiros | IA | gerado por script
Ferramenta:       Aseprite/LibreSprite/Krita/nome da ferramenta
Licença:          ...
Uso comercial:    permitido | com atribuição | não permitido
Registro:         data e responsável
```

# 4. Regras

1. Nenhum asset entra no repositório sem registro nesta tabela.
2. Assets de IA devem registrar a ferramenta e verificar os direitos de uso comercial.
3. Assets de terceiros exigem verificação de licença em THIRD_PARTY_LICENSES.md.
4. Placeholders devem ser marcados como tal e substituídos antes do lançamento.
5. Assets não utilizados devem ser removidos ou marcados como obsoletos.

# 5. Convenção de placeholders (desenvolvimento dirigido por placeholders)

Estabelecida em 05/11/2026 para permitir que sistemas de gameplay avancem com conteúdo temporário sem acoplamento a assets definitivos.

1. **Status padrão:** todo asset do repositório é placeholder até ser registrado aqui como definitivo. A seção 2 é o inventário de placeholders — é ela que distingue temporário de definitivo.
2. **Localização:** conteúdo temporário **novo** entra em `assets/placeholder/` (subpastas `sprites/`, `audio/`). Assets definitivos ficam fora dessa pasta. Placeholders já existentes (seção 2) permanem onde estão até a substituição.
3. **Atribuição por configuração, não por código:**
   - Áudio: nó `SfxPlayer` (`scripts/core/sfx_player.gd`) com dicionário `sounds` (nome → AudioStream) definido na cena. Trocar SFX = editar a cena; nome ausente ou stream nulo é ignorado em silêncio (áudio provisório não pode gerar erro em runtime).
   - Diálogo: `DialogueSequence`/`DialogueLine` com conteúdo em `data/dialogue/*.tres` — roteiro não vive em script.
4. **Substituição de um placeholder:** (a) registrar o asset definitivo na seção 2; (b) atualizar a referência na cena/`.tres`; (c) remover o arquivo placeholder e atualizar a entrada antiga.
5. **Folhas de sprite de personagens:** a arquitetura 8 direções × linhas por estado (células 24×24) deve ser preservada na substituição — o mapeamento de linhas vive nas constantes do script da entidade (ex.: `ROW_WALK` em `player.gd`).
