# Adventure Kitty — Asset Registry

> **Projeto:** Adventure Kitty
> **Documento:** Asset Registry
> **Versão:** 2.3 (migração 3D — ADR-012)
> **Última atualização:** 04/12/2026 (corações §2.0.2)
> **Status:** Registro vivo
> **Referências:** ART_BIBLE.md, THIRD_PARTY_LICENSES.md

---

# 1. Objetivo

Inventário de todos os assets do projeto, com proveniência e condições de uso. Todo asset adicionado ao repositório deve ser registrado aqui. Assets sem proveniência conhecida não devem ser utilizados.

# 2. Assets atuais

## 2.0. Fontes de tipografia — Cinzel e Nunito Sans (OFL)

**Origem:** Google Fonts (SIL Open Font License 1.1 — licenças OFL.txt incluídas em `assets/fontes/`). Integradas em 07/11/2026 via `UiTheme` (títulos em Cinzel Bold; textos em Nunito Sans Variable). Registro de licenças em THIRD_PARTY_LICENSES.md §4.1.

| Arquivo | Uso |
|---|---|
| `assets/fontes/Cinzel/static/Cinzel-Bold.ttf` | Título do jogo, títulos de telas, cabeçalhos |
| `assets/fontes/Cinzel,Nunito_Sans/Nunito_Sans/NunitoSans-VariableFont_YTLC,opsz,wdth,wght.ttf` | Textos corridos, botões, diálogos, HUD (carregada via FontVariation, pesos 500/600 — D12) |

## 2.0.1. Sprites de interface — pacote de UI do criador (07/11/2026)

**Origem:** fornecidos pelo criador. Integrados conforme a tabela; formatos RGBA com transparência, verificados visualmente. **Proveniência ORIGINAL DESCONHECIDA (Q22, 12/11/2026 — PD-12):** o criador deve confirmar arquivo a arquivo (autoria própria no LibreSprite vs. pack de terceiros); os sprites NÃO devem ser redistribuídos (site/galeria) até esclarecer.

| Arquivo | Descrição | Uso |
|---|---|---|
| `assets/sprites/MenuButton.png` (1510×206) | Barra de madeira larga | Nine-patch dos botões de menu (tema Button) |
| `assets/sprites/Container1.png` (281×292) | Painel de madeira arredondado | Nine-patch de painéis (pausa, inventário, resumo, diálogo, descrição) |
| `assets/sprites/SquareMenuButton.png` (152×160) | Slot quadrado de madeira | Slots do inventário |
| ~~`assets/sprites/Selected.png` (32×32)~~ | ~~Colchetes de seleção~~ | ~~Indicador do slot selecionado no inventário~~ — **REMOVIDO (04/12/2026, criador): sem uso desde a réplica flat do inventário (G46); PD-12 encerra-se para este arquivo** |
| ~~`assets/sprites/MenuButton2.png` (378×160)~~ | ~~Barra de madeira menor~~ | ~~Barra de descrição do inventário~~ — **REMOVIDO (04/12/2026, criador): sem uso desde as réplicas flat (G44–G46); PD-12 encerra-se para este arquivo** |
| `assets/sprites/RoundMenuButton.png` (362×160) | Botão pílula | Não utilizado — reservado (evita misturar formas de botão na mesma tela) |
| ~~`assets/sprites/Hotbar.png` (137×148)~~ | ~~Slot escuro (hotbar)~~ | ~~Não utilizado - reservado~~ — **REMOVIDO (04/12/2026, criador): sem uso; PD-12 encerra-se para este arquivo** |
| `assets/sprites/Map.png` (224×224) | Pergaminho de mapa | Não utilizado — será integrado na tela de mapa (O14/G28) |
| `assets/sprites/Setting menu.png` (256×144) | Molde de settings com texto "SETTINGS" pré-renderizado | Não utilizado — texto embutido em inglês em baixa resolução conflita com a tipografia própria |

~~Kibble.png~~ (removido 17/11 — lixo não utilizado) · ~~RoundMenuButton.png~~ · ~~SquareMenuButton.png~~ · ~~Map.png~~ · ~~Setting menu.png~~ (**removidos 18/11/2026 — varredura de órfãos; não utilizados; a questão de proveniência PD-12 destes encerra-se pela remoção**)


**Derivados gerados (AK-105/106 — 10/11/2026):** as versões usadas em tela são geradas a partir dos originais acima por `tools/generate_ui_derivatives.gd` (redução para a escala 2× da UI + preenchimento do entalhe superior que o nine-patch esticava):

| Arquivo derivado | Origem | Uso |
|---|---|---|
| `assets/ui/generated/menu_button_488.png` (488×88) | MenuButton.png | Nine-patch dos botões |
| ~~`assets/ui/generated/menu_button2_244.png` (244×104)~~ | ~~MenuButton2.png~~ | ~~Barra de descrição do inventário~~ — **REMOVIDO (04/12/2026 — origem removida pelo criador; sem uso no código)** |
| `assets/sprites/ui_map_locked.png` (512×512) | Pergaminho-base do mapa (bloqueado) | Minimapa da HUD, canto inferior esquerdo, 128×128 (spec: UI_UX.md §12) |
| `assets/ui/generated/container1_half.png` (141×146) | Container1.png | Nine-patch de painéis |
| ~~`assets/ui/generated/hotbar_slot.png` (69×74)~~ | ~~Hotbar.png~~ | ~~Casa dos slots do inventário (AK-105)~~ — **REMOVIDO (04/12/2026 — origem removida pelo criador; sem uso no código)** |

## 2.0.2. Sprites pixel art de gameplay — autoria do criador confirmada (10/11/2026)

**Origem:** criados pelo próprio criador (autoria CONFIRMADA - Q22, 12/11/2026; distinção
dos sprites do pacote de UI de §2.0.1, cuja proveniência original segue DESCONHECIDA - PD-12).
Formato dos campos conforme §3. **Licença (PD-42 RESOLVIDA, 05/12/2026): os assets de
autoria do criador deste projeto são CC0 1.0 (domínio público) — nota em `LICENSE`.**

**Revisão 04/12/2026 (N34/PD-47):** os três corações de UI foram substituídos por
versões novas em pixel art do criador (mesmos caminhos, 32×32) e acrescentado
`ui_heart_crack.png`; uso em `HeartSlot`/`HeartsRow` (`scripts/ui3d/`), com transição
de dano animada (tremor + rachadura na metade perdida).

| Arquivo | Tipo | Origem | Licença | Uso comercial | Registro |
|---|---|---|---|---|---|
| `assets/sprites/ui_heart_full.png` (32×32) | sprite | criador (autoria própria) | do criador | proveniência registrada (D15: sem venda) | 10/11/2026, UI_UX.md §12; revisão pixel art 04/12/2026 |
| `assets/sprites/ui_heart_half.png` (32×32) | sprite | criador (autoria própria) | do criador | idem | 10/11/2026; revisão pixel art 04/12/2026 |
| `assets/sprites/ui_heart_empty.png` (32×32) | sprite | criador (autoria própria) | do criador | idem | 10/11/2026; revisão pixel art 04/12/2026 |
| `assets/sprites/ui_heart_crack.png` (32×32) | sprite | criador (autoria própria) | do criador | idem | 04/12/2026 (rachadura da transição de dano da HUD) |
| `assets/sprites/ui_hotbar_primary.png` (96×96) | sprite | criador (autoria própria) | do criador | idem — **EXCLUÍDA pelo criador em 07/12/2026 (G65/PD-12); não usada em lugar nenhum do jogo** | 10/11/2026; excluída 07/12/2026 |
| `assets/sprites/ui_hotbar_secondary.png` (80×80) | sprite | criador (autoria própria) | do criador | idem — **EXCLUÍDA pelo criador em 07/12/2026 (PD-52); hotbar secundária fora da tela** | 10/11/2026; excluída 07/12/2026 |
| `assets/sprites/item_sword.png` (64×64) | sprite | criador (autoria própria) | do criador | idem | 10/11/2026 |
| `assets/sprites/item_bow.png` (64×64) | sprite | criador (autoria própria) | do criador | idem — **EXCLUÍDA pelo criador em 07/12/2026 (PD-52); Neko ainda não recebeu arco** | 10/11/2026; excluída 07/12/2026 |
| `assets/sprites/ui_crunchies_icon.png` (512×512) | sprite | criador (autoria própria) | do criador | idem — **substituída por `currency_crunchie_bite.png` do criador (512×512, de `assets/temp/`) em 07/12/2026 (PD-51 resolvida); sem fundo na HUD** | 10/11/2026 (ícone oficial - D14/A3); substituída 07/12/2026 |
| `assets/ui/hud/pill_placeholder.png` (512×512) | sprite | criador (autoria própria) | do criador | idem — **substituída por `item_healing_potion.png` do criador (512×512, de `assets/temp/`) em 07/12/2026 (PD-51 resolvida)** | —; substituída 07/12/2026 |

## 2.0.4. Substituições IA/procedural dos assets classe C (05/12/2026 — refinadas em 06/12/2026)

**Origem:** gerados por IA (opencode/grok-imagine-image-2.0) ou sintetizados/modelados por script, a pedido do criador, para remover do repositório os **18 arquivos do lote de 05/12/2026 — 17 de proveniência desconhecida (PD-30/31/12) + `main_screen.png`, incluída por engano** (gate §6.4 do PUBLIC_READINESS). **Licença: CC0 (PD-42).** As 3 imagens IA (`ui_dialog_background`, `sabu_portrait`, `grass_kirigakure_ground`) têm os MESMOS caminhos dos antigos; o piso `sabu_house_floor.png` é procedural; os áudios trocaram `.mp3`→`.wav` (referências atualizadas); os 3 modelos trocaram `.glb`→`.obj` com cenas-wrapper. **`main_screen.png` NÃO é substituição:** é a imagem OFICIAL do criador (G40/G62) — o lote a trocou por engano e ela foi restaurada em 06/12/2026. **Migração para MP3 (06/12/2026):** os 18 áudios procedurais em `assets/audio/**` foram convertidos de WAV para MP3 pelo criador (mesmo conteúdo, ~90% de redução — ex.: cutscene 2,73 MB → 245 KB); `.wav` removidos do repositório; `.import` regenerados; referências de código/cenas/docs atualizadas. **Refinamento (06/12/2026):** as imagens restantes foram refeitas/ajustadas por scripts PIL — grama e piso tileáveis e coerentes, pergaminho sem artefatos e retrato do Sabu com manto roxo (N33) e sem selo. **PD-30/PD-31/PD-12 RESOLVIDAS** — os arquivos antigos foram removidos do repositório e o histórico foi limpo por filter-repo (autorizado pelo criador; receita em `release/PUBLIC_READINESS.md` §6.5).

| Arquivo | Tipo | Origem | Licença | Uso | Registro |
|---|---|---|---|---|---|
| `assets/audio/music/main_menu_theme.mp3` (96 s, mono 22 kHz) | música | **procedural — sintetizada por script (PLACEHOLDER marcado)**; o criador compõe a definitiva (G33) | CC0 (PD-42) | tema do menu (loop — main_menu.gd) | 05/12/2026 |
| `assets/audio/music/japanese.mp3` (58 s, mono 22 kHz) | música | procedural (PLACEHOLDER marcado) | CC0 (PD-42) | tema de Kirigakure (RegionMusic) | 05/12/2026 |
| `assets/audio/music/cutscene.mp3` (62 s, mono 22 kHz) | música | procedural (PLACEHOLDER marcado) | CC0 (PD-42) | abertura (CutsceneMusic) | 05/12/2026 |
| `assets/audio/sfx/ui/ui_hover.mp3` (1,56 KB) | SFX | procedural (PLACEHOLDER marcado); **MP3 convertido pelo criador a partir do WAV em 06/12/2026 (PD-50)** | CC0 (PD-42) | hover de botões (menu/UiTheme) | 05/12/2026; 06/12/2026 |
| `assets/sprites/ui_dialog_background.png` (1090×330) | sprite | **procedural — pergaminho gerado por script (PIL) em 06/12/2026**, refinando a substituição IA de 05/12/2026 (removeu artefatos das bordas) | CC0 (PD-42) | fundo pergaminho do DialogueBox e da barra de narração da cutscene (esticada proporcionalmente; texto em tinta escura). **OFICIAL para o tutorial (06/12/2026 — G65); o banco de descanso receberá fundo próprio no futuro (PD-55)** | 06/12/2026 |
| `assets/environment/kirigakure/grass_kirigakure_ground.png` (512×512) | textura | **procedural — gerada por script (PIL) em 06/12/2026**, refinando a substituição IA de 05/12/2026 (tileável, lâminas/trevos/flores; sem vinheta) | CC0 (PD-42) | albedo do chão de Kirigakure (tiling — `kirigakure_environment.tscn`) | 06/12/2026 |
| `assets/sprites/sabu_portrait.png` (64×64) | sprite | **retrato IA de 05/12/2026 refinado por script (PIL) em 06/12/2026** — manto/capuz roxos (N33), rosto mais legível e sem o selo do canto; substitui o placeholder PD-31 | CC0 (PD-42) | **legado** — substituído no tutorial pelos sprites desenhados pelo criador (06/12/2026, ver abaixo) | 05/12/2026; 06/12/2026 |
| `assets/sprites/sabu_portrait_open.png` (1446×2039) e `assets/sprites/sabu_portrait_blink.png` (1447×2039) | sprite | **desenho do criador** (recebido 06/12/2026 via `assets/temp/Sabu.png`; recorte em duas metades pelo assistente, sem alteração de traço) — olhos abertos / olhos fechados (piscadela) | CC0 (PD-42) | retrato do Sabu nos pop-ups do tutorial (G35) — exibido a 2× (152×192) vazando pela borda esquerda e alternando entre os 2 quadros em ritmo lento (~2,2 s por quadro) | 06/12/2026 |
| `assets/environment/props/treasure_chest_base.obj` · `assets/environment/props/treasure_chest_base.mtl` · `assets/environment/props/treasure_chest_lid.obj` · `assets/environment/props/treasure_chest_lid.mtl` | modelo 3D (malha + material) | **script do projeto** (`tools/blender/assets/treasure_chest.py` — PR19); tampa com origem na dobradiça | CC0 (PD-42) | baú interativo (chest_model.tscn — anima em X, chest.gd) | 05/12/2026 |
| `assets/environment/props/fallen_log.obj` · `assets/environment/props/fallen_log.mtl` | modelo 3D (malha + material) | script do projeto (`tools/blender/assets/fallen_log.py`) | CC0 (PD-42) | tronco caído (log_new.tscn) | 05/12/2026 |
| `assets/environment/props/oak_stump.obj` · `assets/environment/props/oak_stump.mtl` | modelo 3D (malha + material) | script do projeto (`tools/blender/assets/oak_stump.py`) | CC0 (PD-42) | toco oco (stump_new.tscn) | 05/12/2026 |
| `assets/environment/kirigakure/sabu_house_floor.png` (512×512) | textura (tile de tábuas) | **procedural — gerada por script (PIL)**, a pedido do criador; substitui o `sabu_house_floor.jpg` PD-30; **refinada em 06/12/2026** (tábuas em tons de madeira coerentes, sem faixas coloridas) | CC0 (PD-42) | piso do interior da casa de Sabu (tiling — `house.gd`) | 05/12/2026; 06/12/2026 |
| `scenes/prototype3d/chest_model.tscn` · `scenes/world/log_new.tscn` · `scenes/world/stump_new.tscn` | cenas-wrapper | montadas apontando para os meshes acima | — | integração no lugar dos .glb | 05/12/2026 |

## 2.0.3. Assets entregues pelo criador em 14–15/11/2026 (integrados — ex-staging `assets/temp/`)

Entregues pelo criador em staging e integrados a partir de 15/11/2026 (nomes renomeados para o
padrão snake_case do projeto). A coluna Origem registra a proveniência de cada arquivo; os de
proveniência desconhecida foram **substituídos em 05/12/2026** (PD-30) e aparecem como REMOVIDOS.
O kit modular Quaternius tem LICENSE/README próprios (CC0 comprovado). Com o jogo público e
gratuito (N34) e PD-30 resolvida, os assets do criador e os CC0 podem ser redistribuídos.

| Arquivo | Tipo | Origem | Licença | Uso | Registro |
|---|---|---|---|---|---|
| `assets/sprites/ui_dialog_background.png` (1090×330) | sprite | **ORIGINAL REMOVIDO (05/12/2026 — o caminho agora contém o pergaminho procedural, §2.0.4)** | — | — | — |
| `assets/audio/music/main_menu_theme.mp3` | áudio | criador — tema da tela inicial (`Tela inicial.mp3`, 2:24, 18/11/2026; proveniência original a confirmar — PD-30) | a confirmar | **REMOVIDO (05/12/2026 — substituído por `main_menu_theme.wav` procedural, §2.0.4)** | 18/11/2026 |
| `assets/environment/kirigakure/sabu_house_floor.jpg` | textura | criador (a confirmar — PD-30) | a confirmar | **REMOVIDO (05/12/2026 — substituído por `sabu_house_floor.png` procedural, §2.0.4)** | 16/11/2026 |
| `assets/environment/props/common_sword.obj` + `.mtl` | modelo 3D | **gerado por script do projeto** (`tools/blender/assets/common_sword.py` + `lib_ak.py` — Fase 4 do pipeline; valida 1,00 m / 936 tris / paleta do guia; fotos em `build/blender_review/common_sword/`; prova toon: `tests/pilot_toon_sword.tscn` → `build/captures/pilot/02_espada_toon.png`). Substitui o glb do piloto PR19 (removido; o addon glTF do 5.3 segue instável — OBJ é o formato do pipeline) | do projeto | Espada Comum visual no WeaponPivot do player (O5: dano 10; G35: baú da mata); punta −Z, pivô na empunhadura | 18/11/2026 |
| `assets/environment/props/sabu_sanctuary.obj` + `.mtl` | modelo 3D | **gerado por script do projeto** (`tools/blender/build_sabu_sanctuary.py` — Blender 5.3 headless, PR19; OBJ+MTL manual porque o addon glTF do 5.3 está quebrado) | do projeto | Santuário do boss ao norte de Kirigakure (G38); colisores Godot-side no tscn; importa como Mesh (MeshInstance3D) | 16/11/2026 |
| `assets/environment/props/stone_lantern.obj` + `.mtl` | modelo 3D | **gerado por script do projeto** (`tools/blender/assets/stone_lantern.py` + `tools/blender/lib_ak.py` — Blender 5.3 com janela, PR19; glTF instável no 5.3 → fallback OBJ; validador PASS: 1,63 m, 572 tris ≤600, origem na base, paleta do guia) | do projeto | **PILOTO do guia de estilo (Fase 2 — STYLE_GUIDE/G39)**: lanterna de pedra ishidōrō cel shading; fotos de revisão em `build/blender_review/stone_lantern/`; prova do toon em Godot: `tests/pilot_toon_lantern.tscn` → `build/captures/pilot/` | 17/11/2026 |
| `assets/shaders/toon.gdshader` + `outline.gdshader` | shaders (PROPOSED) | **gerados por este projeto** (Fase 2 do pipeline) | do projeto | toon em 2 bandas (G39) + outline inverted-hull como next pass; aplicado ao piloto no Compatibility | 17/11/2026 |
| `assets/audio/music/kirigakure_theme.mp3` | áudio | criador (a confirmar — PD-30) | a confirmar | ~~tema da região~~ **REMOVIDO (G51 — substituído por japanese.mp3)** | 16/11/2026 |
| `assets/environment/furniture/` (156 gltf + bins + atlas T_Trim_*_BaseColor/Normal/ORM) | pacote de mobília 3D | **@Quaternius — Fantasy Props MegaKit (Standard, versão FREE)** — **RESOLVIDO 16/11/2026**: `License_Standard.txt` do pack confirma "Models by @Quaternius" | **CC0 1.0 (comprovado pela licença do pack, preservada em docs/licenses/)** | móveis de interior/mercado (mesas, camas, estantes, poções, pergaminhos, lanternas, bancas...) — casa de Sabu mobiliada em 16/11/2026; demais peças reservadas para os 10 reinos | 16/11/2026 |
| `assets/environment/props/treasure_chest.glb` | modelo 3D | criador (a confirmar — PD-30; material do pack declara "Pixel Chest — baked Blendkit experiment (Royalty Free)") | a confirmar | **REMOVIDO (05/12/2026 — substituído por `treasure_chest_base/lid.obj` + `.mtl` procedurais, §2.0.4)** | 15/11/2026 |
| `assets/environment/props/fallen_woodland_oak_log.glb` | modelo 3D | criador (a confirmar — PD-30; material "FGA119_DECAYED_OAK_NEAREST") | a confirmar | **REMOVIDO (05/12/2026 — substituído por `fallen_log.obj` + `.mtl` procedurais, §2.0.4)** | 15/11/2026 |
| `assets/environment/props/hollow_veteran_oak_stump.glb` | modelo 3D | criador (a confirmar — PD-30; material "FGA117_AGED_OAK_NEAREST") | a confirmar | **REMOVIDO (05/12/2026 — substituído por `oak_stump.obj` + `.mtl` procedurais, §2.0.4)** | 15/11/2026 |
| `assets/ui/main_screen.png` (1672×941) | imagem de fundo | **criador (autoria própria) — imagem OFICIAL do menu (`MainScreen.png`), confirmada pelo criador em 06/12/2026; NÃO é placeholder nem asset de proveniência desconhecida (G62)** | do criador (CC0 — PD-42) | fundo do menu principal com vinheta/blur respirando (G40) | 17/11/2026 |
| `assets/audio/sfx/ui/ui_hover.mp3` | sfx de interface | **atual:** placeholder procedural convertido para MP3 pelo criador em 06/12/2026 (mesma origem `ui_hover.wav`, §2.0.4; o WAV foi removido — PD-50); o `Options.mp3` original do criador (17/11/2026) foi substituído em 05/12/2026 | procedural → CC0 (PD-42); o `Options.mp3`: a confirmar (PD-30) | hover de botões | 17/11/2026; 05/12/2026; 06/12/2026 |
| `assets/environment/props/torii.obj` + `.mtl` | modelo 3D | **gerado por script do projeto** (`tools/blender/assets/torii.py` + `lib_ak.py` — Fase 4; valida 3,76 m × 3,30 m / 824 tris ≤3000 / paleta vermelho sagrado; fotos em `build/blender_review/torii/`; prova toon: `tests/pilot_toon_torii.tscn` → `build/captures/pilot/03_torii_toon.png`) | do projeto | Torii vermelho de Kirigakure (M5/N33); pivô na base, frente −Z; substituirá o procedural da cena quando o level design definir as locações (quantidade OPEN — N33) | 18/11/2026 |
| `assets/environment/props/sabu_staff.obj` + `.mtl` | modelo 3D | **gerado por script do projeto** (`tools/blender/assets/sabu_staff_sash.py` — Fase 4; valida 1,06 m / ≤600 tris / paleta madeira; sem bevel — sub-pixel em prop pequeno, outline do toon define arestas) | do projeto | **Cajado-bengala de Sabu** (A-11/N33: madeira simples, ponta em espiral); pivô na base; compõe o modelo do Sabu na Fase 5 | 18/11/2026 |
| `assets/environment/props/sabu_sash.obj` + `.mtl` | modelo 3D | **gerado por script do projeto** (mesmo script do cajado — Fase 4; valida 0,29 m / 292 tris / paleta verde) | do projeto | **Cinta de Sabu com 1 frasco verde** (A-12/N33); compõe o modelo do Sabu na Fase 5 | 18/11/2026 |
| `assets/environment/props/house_worker.obj`, `house_shop.obj`, `house_grande.obj` (+.mtl) | modelos 3D | **gerados por script do projeto** (`tools/blender/assets/kirigakure_houses.py` — Fase 4; 3 variantes machiya paramétricas; paredes com TEXTURAS cropped do kit Pixel Fantasy CC0: `house_wall_wood.png`, `house_wall_plaster.png` e telhado `house_roof_tiles.png` + vigas `house_beam_wood.png`; validador PASS: ~3,4–3,7 m, 84 tris por casa, pivô na base) | do projeto | **10 casas da vila de Kirigakure** (N33: 4 worker + 3 shop + 3 grande; posições PROVISÓRIAS); colisores Godot-side JUSTOS ao corpo (correção N33: colisão longe da estrutura) | 18/11/2026 |
| `assets/environment/props/house_wall_wood.png`, `house_wall_plaster.png`, `house_roof_tiles.png`, `house_beam_wood.png` (256×256) | texturas | **crops do kit Pixel Fantasy (CC0 comprovado — LICENSE.txt preservado)** feitos por script de preparação | CC0 1.0 (herdado do kit) | materiais dos OBJs das casas (map_Kd); UVs escalados ~1 tile/1,5 m no writer | 18/11/2026 |
| `assets/environment/props/neko_a_windwaker.obj`, `neko_b_esbelto.obj`, `neko_c_robusto.obj` (+.mtl) | modelos 3D | **gerados por script do projeto** (`tools/blender/assets/neko_variations.py` — FASE 5 início; 3 blockouts de proporção para ESCOLHA do criador; paleta oficial N33; 1,84–1,92 c/ orelhas) | do projeto | **variações de Neko para escolha** (comparação em `tests/pilot_neko_variants.tscn` → `build/captures/pilot/06_neko_variantes.png`); a malha final nasce da escolha + retarget UAL2 | 19/11/2026 |

## 2.1. Áudio — placeholders do protótipo

**Origem:** gerados programaticamente por script Python (stdlib `wave`/`math`), 2026-11-04 (combate) e `tools/asset_generation/generate_cinematic_sfx.py`, 06/11/2026 (cinemática). Sem conteúdo de terceiros. Uso: apenas feedback provisório do protótipo; não são a identidade sonora final (direção musical OPEN — O18).

| Arquivo | Descrição | Uso |
|---|---|---|
| `assets/audio/sfx/swing.mp3` | Sopro de ataque | Ataque básico de Neko |
| `assets/audio/sfx/hit.mp3` | Impacto | Acerto em inimigo |
| `assets/audio/sfx/block.mp3` | Bloqueio metálico | Bloqueio bem-sucedido |
| `assets/audio/sfx/parry.mp3` | Deflexão | Parry normal |
| `assets/audio/sfx/perfect_parry.mp3` | Ping agudo | Parry perfeito (identidade sonora distinta) |
| `assets/audio/sfx/posture_break.mp3` | Quebra | Quebra de postura |
| `assets/audio/sfx/dodge.mp3` | Whoosh | Esquiva |
| `assets/audio/sfx/enemy_telegraph.mp3` | Aviso ascendente | Telegraph de ataque inimigo |
| `assets/audio/sfx/enemy_hit.mp3` | Impacto pesado | Acerto inimigo em Neko |
| `assets/audio/sfx/cinematic/bell.mp3` | Sino grave sintético | Cutscene de abertura (morte dos anciões) |
| `assets/audio/sfx/cinematic/bell_deep.mp3` | Sino profundo sintético | Cutscene de abertura |
| `assets/audio/sfx/cinematic/drone_dark.mp3` | Drone grave dissonante | Atmosfera das cenas 1 e 6 |
| `assets/audio/sfx/cinematic/whoosh_long.mp3` | Whoosh longo | Transições de voo e a estrela (CENA 8) |
| `assets/audio/sfx/cinematic/chime.mp3` | Sineta brilhante | Beams de luz, visão dimensional, título |
| `assets/audio/sfx/cinematic/thud.mp3` | Impacto grave | Guerras (CENA 4) e demonstração de Ryco (CENA 6) |
| `assets/audio/music/japanese.mp3` | Tema de Kirigakure (G51 — substitui `assets/audio/music/kirigakure_theme.mp3`, removida); **proveniência a confirmar — PD-30** | arena+casa, −12 dB, faixa inteira (loop=false), cooldown 30 s |
| `assets/audio/music/cutscene.mp3` | Faixa da cutscene de abertura (G51); **proveniência a confirmar — PD-30** | cutscene inteira, −8 dB, fade-out no fim |

## 2.1.1. Áudio — eventos integrados fornecidos pelo criador (10/11/2026)

**Origem:** fornecidos pelo criador; tocados via `scripts/core/event_sfx.gd` (tabela oficial
em AUDIO_BIBLE.md). **Proveniência ORIGINAL DESCONHECIDA** até o criador informar (PD-13) —
o backup original em `assets/temporario/sons/` não permanece no disco (pasta removida em
11/11/2026). Formato MP3; durações 2,88/3,08/3,29 s.

| Arquivo | Tipo | Origem | Licença | Uso comercial | Registro |
|---|---|---|---|---|---|
| `assets/audio/sfx/events/game_start.mp3` | áudio | criador (proveniência original desconhecida — PD-13) | a confirmar (PD-13) | proveniência registrada (D15: sem venda); não redistribuir até esclarecer | 10/11/2026 |
| `assets/audio/sfx/events/game_over.mp3` | áudio | idem | idem | idem | 10/11/2026 |
| `assets/audio/sfx/events/chest_open.mp3` | áudio | idem | idem | idem | 10/11/2026 |

## 2.2. Visual — placeholders 3D (rigs articulados procedurais)

**Origem:** primitivas da Godot (`MeshInstance3D`: cápsulas, esferas, cones, caixas) organizadas em rigs articulados nas cenas do protótipo 3D, animados por código (`player_visual_3d.gd`, `enemy_visual_3d.gd`) — 05/11/2026. Sem arquivo de asset externo; substituir por modelos com esqueleto quando o pipeline 3D for definido (DECISIONS.md O26).

| Representação | Descrição | Uso |
|---|---|---|
| Rig de Neko (torso, cabeça com orelhas/focinho/olhos, cauda em 2 segmentos, braços, pernas, espada com lâmina/pegas/punho) | Placeholder legível com facing em -Z | `player_3d.tscn` |
| Poses procedurais de combate | Guarda alta de parry, guarda de bloqueio, golpe em 3 fases com rastro, flick de deflexão, rolamento de esquiva, cambalhota de stagger, queda de morte, corrida/idle | `player_visual_3d.gd` |
| Rig do inimigo (torso, cabeça com chifres/olhos emissivos, garra, pernas) | Placeholder do inimigo de teste | `enemy_3d.tscn` |
| Telegraph reforçado | "!" em Label3D + garra erguida com pulso emissivo no windup | `enemy_visual_3d.gd` |
| Barras de vida/postura | Quads billboard sobre o inimigo | `enemy_3d.tscn` |
| Marcador de lock-on | "▼" dourado sobre o alvo travado | `enemy_3d.tscn` |
| Efeitos one-shot | Faíscas de parry/bloqueio/impacto e anel de choque do parry perfeito (nós efêmeros) | `combat_fx_3d.gd` |
| Primitivas cinza/café | Piso, paredes, pilares e blocos da arena | `arena_3d.tscn` |
| Torii vermelho, lanternas de pedra com janela emissiva, caminho de terra, tufos de grama | Ambientação do Reino 1 (temática Japão — M5) construída com primitivas | `arena_3d.tscn` |

## 2.3. Removidos com o protótipo 2D (histórico)

**Em 05/11/2026 (ADR-012), os placeholders 2D abaixo saíram da árvore ativa junto com a implementação 2D.** Estão recuperáveis no histórico Git (comits anteriores a `47961bc`): `neko_sheet.png`, `sabu_sheet.png`, `enemy_sheet.png`, tiles (grama/pedra/terra), `rock.png`, `lantern.png`, `torii.png`, folhas de NPC e os derivados de packs (`assets/sprites/village/`). Os packs de base (não-redistributivos) nunca estiveram no repositório; a nota de §4 de THIRD_PARTY_LICENSES permanece válida para quaisquer derivados futuros.

## 2.5. Packs 3D integrados (12/11/2026)

Modelos glTF/GLB integrados à árvore ativa; licenças/readmes originais preservados em
`docs/licenses/assets-3d-pack/` (verificação prévia antes de qualquer re-download).

| Pacote | Caminho | Autor (comprovado pelos arquivos de licença) | Licença | Conteúdo integrado | Pendência |
|---|---|---|---|---|---|
| Stylized Nature MegaKit (Standard) | `assets/environment/nature/` | **Quaternius** (CC0 comprovado) | CC0 1.0 | **23 glTF em uso** (as 68 originais rebaixam pelo re-download em quaternius.com — varredura de órfãos 18/11 removeu os não usados) | — |
| Universal Animation Library 2 + manequins | `assets/characters/animation_library/` | Modelos por **@Quaternius** (texto dentro de `kenney_universal_animation_library_license.txt`, CC0), distribuídos no conjunto de arquivos Kenney (`kenney_*.url`; readme do manequim confirma **rig compartilhado** — retargeting viável) | CC0 1.0 | `Mannequin_F.glb`, `UAL2_Standard.glb`, `UAL2_Standard_RM.glb` (root motion) | Retargeting UAL2→Neko |
| Nature Kit (2.1) | (licença no pack) | **Kenney** (`kenney_model_kit_license.txt` — o arquivo nomeado "model_kit" contém a licença do Nature Kit 2.1) | CC0 1.0 | referência de model kits (kenney.nl) | — |
| Nobiax (Yughues) — arcos/arquitetura | (licença no pack) | **Nobiax** (`nobiax_readme_cc0.txt`) — cobre arcos/rochas/peças afins | CC0 1.0 | referência | — |
| ~~Medieval Village MegaKit — 176 módulos~~ | ~~`assets/environment/buildings/glTF/`~~ | origem nunca comprovada | — | **REMOVIDO 18/11/2026 (varredura de órfãos — nenhum módulo em uso); a PD-14 encerra-se pela remoção.** Se um dia o pack fizer falta: re-download + verificação de licença ANTES de integrar | — |
| Pixel Fantasy Modular Home Kit | `assets/environment/buildings/pixel_fantasy_modular_home_kit/` | autor a confirmar (PD-30) — LICENSE.txt (CC0) e README preservados | **CC0 1.0 (comprovado pelo LICENSE.txt do pack)** | **3 assemblies em uso** (fachadas das casas atuais); os demais módulos/presets foram removidos pela varredura de órfãos (18/11) e voltam por re-download | Montagem das 10 casas (A-08/N33) |
| Fantasy Props MegaKit (Standard, versão FREE) | `assets/environment/furniture/` | **@Quaternius** (CC0 comprovado) | CC0 1.0 | **13 glTF em uso** (mobília da casa de Sabu + banco); os demais da versão FREE removidos pela varredura de órfãos (18/11) — re-download em quaternius.com quando os reinos precisarem | — |

## 2.5.1. Cobertura G54 — sidecars, derivados do pipeline, shaders, mapa e ícones (27/11/2026)

Arquivos que acompanhavam assets já registrados (ou entraram nas rodadas
G47/G51/G53) sem linha própria — completados pela varredura de cobertura
(`tools/asset_coverage.py`). Caminhos literais para checagem automática.

| Arquivo | Tipo | Origem | Licença | Uso | Data |
|---|---|---|---|---|---|
| `assets/environment/props/house_grande.obj` · `assets/environment/props/house_grande.mtl` · `assets/environment/props/house_shop.obj` · `assets/environment/props/house_shop.mtl` · `assets/environment/props/house_worker.mtl` · `assets/environment/props/house_beam_wood.png` · `assets/environment/props/house_roof_tiles.png` · `assets/environment/props/house_wall_plaster.png` | modelos + texturas | gerados pelo pipeline Blender (`tools/blender/kirigakure_houses.py`, AK-208 — writer multi-material) a partir do Pixel Fantasy Modular Home Kit (§2.5) | CC0 (kit) + derivados próprios | casas de Kirigakure em `kirigakure_environment.tscn` (D9) | 27/11/2026 |
| `assets/environment/props/mountain_a.obj` · `assets/environment/props/mountain_a.mtl` · `assets/environment/props/mountain_b.obj` · `assets/environment/props/mountain_b.mtl` · `assets/environment/props/mountain_c.obj` · `assets/environment/props/mountain_c.mtl` | modelos | gerados pelo pipeline Blender (`tools/blender/kirigakure_mountains.py`, G47 — 3 variantes, cel shading WW) | autoria própria | anel de 60 montanhas de Kirigakure | 27/11/2026 |
| `assets/environment/props/neko_a_windwaker.mtl` · `assets/environment/props/neko_b_esbelto.obj` · `assets/environment/props/neko_b_esbelto.mtl` · `assets/environment/props/neko_c_robusto.obj` · `assets/environment/props/neko_c_robusto.mtl` | modelos (sidecars) | gerados pelo pipeline Blender (variantes da G42; sidecars .mtl da era pré-AK-208) | autoria própria | protótipos de Neko (variante A em uso) | 27/11/2026 |
| `assets/environment/props/sabu_house_shell.obj` · `assets/environment/props/sabu_house_shell.mtl` · `assets/environment/props/sabu_sanctuary.mtl` · `assets/environment/props/sabu_sash.mtl` · `assets/environment/props/sabu_staff.mtl` · `assets/environment/props/common_sword.mtl` · `assets/environment/props/stone_lantern.mtl` · `assets/environment/props/torii.mtl` | modelos (sidecars .mtl dos .obj já registrados) | gerados pelo pipeline Blender (`tools/blender/`) | autoria própria | casa de Sabu, santuário, cajado/faixa, espada, lanterna, torii | 27/11/2026 |
| `assets/environment/props/fallen_woodland_oak_log_FGA-119-albedo-256.png` · `assets/environment/props/hollow_veteran_oak_stump_FGA-117-albedo-128.png` | texturas | criador — acompanham os .glb de carvalho (§2.0.3); **proveniência a confirmar — PD-30** | a confirmar | albedo dos troncos de Kirigakure | 27/11/2026 |
| `assets/environment/props/treasure_chest_Fresh pixel basecolor.png` · `assets/environment/props/treasure_chest_Fresh pixel normal.png` · `assets/environment/props/treasure_chest_Fresh pixel orm.png` | texturas | acompanham `assets/environment/props/treasure_chest.glb` (§2.0.3); **proveniência a confirmar — PD-30** | a confirmar | material do baú interativo | 27/11/2026 |
| `assets/shaders/menu_background.gdshader` · `assets/shaders/outline.gdshader` | shaders | gerados no projeto (fundo procedural do menu; outline = next_pass do toon) | autoria própria | G40 menu principal; cel shading G39/G47 | 27/11/2026 |
| `assets/sprites/ui_pill_icon.png` | sprite | gerado por código (P5 — ícone pixel-art 16×16 provisório; arte do criador substitui) | autoria própria | página da Pílula Curativa no carrossel (Q5) | 27/11/2026 |
| `assets/ui/hud/pill_placeholder.png` | sprite | **procedural - cápsula pixel art gerada por script (PIL) em 06/12/2026**, refinando o placeholder de 27/11 | autoria própria | ícone da cura na hotbar (PLACEHOLDER marcado; arte definitiva do criador) | 06/12/2026 |
| `assets/ui/map_kirigakure.svg` | arte vetorial | gerada no projeto (G47 — réplica do `map.html` do criador); marcador ilustrativo sem posição canônica REMOVIDO em 28/11/2026 (G59) | autoria própria | referência histórica da carta — a aba Mapa usa o mapa REAL desde a G59 | 27/11/2026 |
| `assets/ui/map_kirigakure_terrain.png` | textura (mapa-base) | gerada pelo pipeline G59: captura ortográfica da cena real (`tests/capture_map_ortho.gd`, sol cartográfico) + estilo por `tools/map_style.py` (paleta da carta) — reprodutível | autoria própria (geometria real da cena) | aba Mapa do inventário — mapa do reino (2048², 9,3 px/m; transformação em `kingdom_maps.gd`) | 28/11/2026 |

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

## 2.6. Política de licenciamento (Q20, 12/11/2026)

- **CC0:** aceito sem restrições.
- **CC-BY:** aceito **com atribuição completa** registrada aqui e em THIRD_PARTY_LICENSES.md.
- **NC (NonCommercial): VETADO** — mesmo no escopo pessoal (D15); critério conservador mantido (Q21). **Atualizado por N34 (03/12/2026):** o jogo é público e gratuito; NC permanece vetado para evitar restrições de distribuição.
- Todo asset registrado com: nome, autor, fonte/URL, licença, data, modificações, atribuição exigida, local no repositório e evidência (arquivo de licença).
- **Mixamo:** avaliação pendente (termos oficiais; licença de personagem ≠ de animação).
- **Personagens (Neko, Sabu, Ryco, cães, nove sábios): exigirão modelagem própria** (Q20) — gato antropomórfico gratuito é raro.
- **D15 não é autorização automática de direitos autorais** — **SUPERSEDED POR N34 (03/12/2026):** o jogo é público e gratuito; proveniência e restrições continuam registradas; sprites/áudios de proveniência desconhecida (PD-12/PD-13/PD-14) **não devem ser redistribuídos** (site/galeria) até esclarecer ou substituição.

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
5. **Modelos 3D:** quando o pipeline 3D (O26) produzir modelos definitivos, o placeholder correspondente é removido da cena e o modelo entra com rig/animação conforme ART_BIBLE.md 5.1.
