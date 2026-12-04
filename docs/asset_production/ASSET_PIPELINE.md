# Adventure Kitty — Pipeline de Assets

> **Projeto:** Adventure Kitty
> **Documento:** guia de estilo 3D + backlog de produção + pipelines Blender/Blockbench
> **Fusão (Fase 3 do plano de docs, 04/12/2026):** `STYLE_GUIDE.md` + `BLENDER_PIPELINE.md` + `BLOCKBENCH_PIPELINE.md` (+ backlog ex-`ASSET_BACKLOG.md`, Fase 2) — originais na tag `docs-pre-cleanup` e no git log
> **Status:** guia de estilo v1.1 CONFIRMED — 17/11/2026 — **APROVADO pelo criador** (G40: paleta ✓, outline 0,008–0,012 m ✓ "por enquanto perfeito", orçamentos ✓ "considere suficiente/adequado — o jogo não deve ser pesado; otimização futura com pensamento desde o começo", Blockbench adotado ✓, caminho `assets/environment/props/` confirmado ✓); pipelines CONFIRMED (PR19/Q23); backlog = registro + proposta sem re-triagem
> **Base canon:** G39 (cel shading Wind Waker — oficial), G31, G14 (Neko ≈1,80 m), M5 (Japão), PR19/Q20/Q23, ART_BIBLE §2/§6/§7, CHARACTERS (N33), ASSET_REGISTRY §2

---

# Parte I — Guia de estilo 3D (ex-STYLE_GUIDE.md v1.1)

> **Piloto:** lanterna de pedra (`tools/blender/assets/stone_lantern.py`) — prova do guia.

## 1. Linguagem visual (G39 — cel shading Wind Waker)

**Status: CONFIRMED pelo G39/G40; parâmetros VALIDADOS no playtest (G44/38 — PD-38)**

- **Toon shading em 2 bandas** (luz direta: banda clara / banda de sombra) — sem gradientes suaves; a transição é desenhada, não difusa.
- **Outline (contorno de tinta)** em toda silhueta interna/externa relevante — cor de tinta quente escura, largura proporcional ao tamanho do asset.
- **Cores saturadas e quentes**, chapadas por material (flat base color); volume vem do contorno + bandas, NÃO de texturas realistas ou AO.
- **Geometria simples e legível** (G31): formas grandes primeiro, detalhe só onde a câmera third-person enxerga (ART_BIBLE §2 — leitura de combate acima de tudo).
- **Proporções estilizadas SEM chibi** — escala humana (G14): Neko ≈1,80 m; Sabu ≈1,75 m (N33).
- **Referência de leitura:** The Legend of Zelda: The Wind Waker (referência de TÉCNICA — não copiar conteúdo).

## 2. Escala e unidades

- **1 unidade Blender = 1 m** (import Godot 1:1).
- Neko ≈1,80 m (G14); Sabu ≈1,75 m; portas ~2,1 m; casas ~3–4 m de pé-direito visual.
- Manequim de referência de escala: 1,80 m (cinza neutro) nas fotos de revisão (`render_review` do `lib_ak.py`).

## 3. Paleta (hex por categoria) — CONFIRMED (G40)

Paleta-base Wind Waker-like: saturadas, quentes, harmonizadas; tons de sombra quentes (nunca azuis mortos). Ajuste fino por playtest visual.

| Categoria | Base | Escura (sombra/estrutura) | Notas |
|---|---|---|---|
| **Pedra** (lanternas, santuário) | `#A8B0B2` | `#6E777A` / telhado `#596266` | tons dessaturados frios-quentes |
| **Madeira clara** (casas, móveis) | `#C89B62` | `#8A6238` | machiya |
| **Madeira escura** (vigas, cajado) | `#6E4B30` | `#4A3220` | |
| **Tecido/roxo** (manto do Sabu) | `#7C4FA0` | `#553472` | acento = verde da cinta |
| **Verde (cinta/acentos)** | `#5FA05A` | `#3E7A3C` | cor de destaque ao lado do roxo (N33) |
| **Metal** (espada, próteses de Ryco) | `#B9C0C6` | `#5F6870` | espada: cabo `#D9A53F` (dourado) |
| **Pelagem Neko** | `#E8892B` | barriga `#F2A95B` (N33: laranja pouco mais claro) | focinho **preto** `#1D1714` |
| **Pelagem Sabu** | `#26232B` | `#3A3642` | gato preto |
| **Pelagem Ryco** | `#3D5FA8` | `#2A4478` | azul; próteses metal |
| **Vermelho sagrado** (torii, santuário) | `#C43A31` | `#8A241E` | N33: torii vermelho |
| **Vegetação** | `#5E9E4E` | `#3E7A3C` | harmonizar com packs Quaternius |
| **Água** | `#3F7FB5` | `#2A5C8A` | opaca estilizada (protótipo) |
| **Portal de sachê** | `#1A2C6E` | bordas `#4C63C4` (N33: oval, azul escuro, bordas claras) | |
| **Tinta (outline)** | `#2A1F1C` | — | contorno quente escuro |

Regras: um asset usa **1–3** dessas cores; nunca cor fora da paleta sem registrar aqui; a cor de sombra NÃO é derivada automaticamente — usa a coluna "Escura" correspondente no toon ramp.

## 4. Materiais

- **1–3 materiais por asset** (base + detalhe + acento). Nomeados `CategoriaPapel` (ex.: `StoneBase`, `StoneDark`, `WindowGlow`).
- **Flat base color** + roughness 0.85–1.0; **sem texturas procedurais** no protótipo. Texturas pixel (futuro, Blockbench — pendente de aprovação) entram como exceção registrada.
- **Shader toon (Godot):** `assets/shaders/toon.gdshader` (ramp em bandas sobre `ALBEDO` do material) + `assets/shaders/outline.gdshader` como **next pass** (inverted hull, `cull_front`, largura 0,008–0,012 m para props). O glb carrega as cores da paleta; o shader não inventa cor.
- **Emissivos** (janela da lanterna, portal): `WindowGlow`-style material escuro/quente; luz real só onde a cena precisa (diagnóstico).

## 5. Orçamentos de triângulos (CONFIRMED — aprovados pelo criador; otimização pensada desde o começo)

| Classe | Teto | Exemplos |
|---|---|---|
| Prop pequeno | **≤ 600** | lanterna, frasco, pergaminto, castiçal |
| Prop médio | **≤ 1 500** | baú, porta, banco, espada detalhada |
| Cenário grande | **≤ 3 000** | casa (por módulo), torii, trecho de ponte |
| Personagem | **≤ 8 000** | Neko/Sabu/Ryco (rigged, Fase 5) |
| Inimigo (blockout→final) | ≤ 4 000 | catálogo B |

Câmera third-person mantém os assets a ~2–15 m — densidade média, silhueta > microdetalhe.

## 6. Convenções

- **Nomes:** asset `stone_lantern.glb` (snake_case); nós internos `PascalCase` com prefixo do asset (`Lantern_Base`, `Lantern_Roof`); materiais `CategoriaPapel`.
- **Local:** props de Kirigakure em `assets/environment/props/` (padrão ASSET_REGISTRY — o caminho genérico `assets/models/` do PROMPT foi substituído pela estrutura existente; registrado como desvio consciente).
- **Orientação:** frente do asset/personagem = **−Z** (padrão Godot/facing do SKILL.md); Y-up.
- **Pivô/origem:** props = **base** (z mínimo = 0); personagens = chão entre os pés; armas = ponto de empunhadura; portas = dobradiça.
- **Transforms aplicadas** no export (`export_apply=True`); escala 100%.
- **Silhueta antes de detalhe:** o validador inclui foto `06_silhueta` (forma em cor sólida) — se a silhueta não identifica o objeto a 10 m, refazer a forma.

## 7. Regras de legibilidade de combate (ART_BIBLE §2 — inegociáveis)

- Inimigo nunca se confunde com cenário: contraste de silhueta + cor de outline própria.
- Telegraph (windup "!", pose) legível com lock-on ativo a ~8 m.
- Neko legível em qualquer fundo do reino 1 (laranja vs. verdes/pedras ✓).
- Densidade visual nunca prejudica leitura (ART_BIBLE §8.3).

## 8. Pipeline de um asset (Fase 4 — resumo operacional)

1. `tools/blender/assets/<id>.py` (reprodutível, roda do zero).
2. Rodar COM janela → validador (altura/origem/tris/paleta/nome/escala) → fotos (4 ângulos + close + silhueta + escala com manequim 1,80 m).
3. Agent revisa as fotos contra o checklist; itera (≤8 vezes) — PARAR e relatar se travar.
4. Export glb → `assets/environment/props/` → `godot --headless --path . --import` sem erros → registro no ASSET_REGISTRY (origem: script do projeto) → commit.
5. Integração em cena = lote separado (Fase 6) com bateria completa.

## 9. Piloto: lanterna de pedra (prova do guia)

- Script: `tools/blender/assets/stone_lantern.py`; lib: `tools/blender/lib_ak.py`.
- Fotos em `build/blender_review/stone_lantern/` (01_fronto…05_close + 06_silhueta + manequim 1,80 m).
- Validador: altura, origem na base, triângulos ≤600, paleta, nome, escala — resultado no log do Blender e no relatório da rodada.
- Prova do toon em Godot: `assets/shaders/toon.gdshader` + `outline.gdshader` aplicados ao glb em cena de teste com screenshot (`build/captures/pilot/`).

## 10. Em aberto (perguntas para a aprovação)

1. Paleta §3 — os hexes propostos agradam como base? (ajuste fino é esperado)
2. Outline: largura padrão 0,008–0,012 m para props — aprova? Personagens usam outline mais fino?
3. Orçamentos §5 — teto de personagem 8k tris suficiente/adequado?
4. ~~Texturas pixel via Blockbench: adotar como exceção registrada?~~ **RESOLVIDO (17/11):** Blockbench INSTALADO pelo criador e liberado ("pode usar quando quiser") — fluxo em `asset_production/ASSET_PIPELINE.md` (Parte IV).
5. ~~Caminho `assets/models/` do PROMPT × estrutura existente?~~ **RESOLVIDO (17/11):** estrutura existente `assets/environment/props/` CONFIRMADA ("foi erro do prompt mesmo").

---

# Parte II — Backlog classificado de assets (ex-ASSET_BACKLOG.md, movido em 04/12/2026)

## 11. Registro movido de ASSET_BACKLOG.md (04/12/2026)

> Movido integralmente na Fase 2 do plano de docs (o Git guarda o original na tag
> `docs-pre-cleanup`). Respostas do criador posteriores a 17/11/2026 (N33, G39+)
> já estão anotadas no corpo, sem re-triagem; esta seção forma a Parte II deste
> documento (Fusão 1, Fase 3 do plano de docs).
### 1. Classes

- **A — canon CONFIRMED, pode virar asset final** (modelagem própria por script Blender; para cada item: características confirmadas citadas + "NÃO definido — perguntar ao criador").
- **B — existe no canon com detalhes OPEN: só blockout cinza neutro**, marcado placeholder. Nada de asset final (regra do canon: nunca inventar).
- **C — proibido tocar:** autoria do criador, proveniência desconhecida (PD-12/13/14/30/31/14) ou itens reservados ao criador.
- **CC0 — integrado e mantido:** packs CC0 já em uso que **satisfazem** seu papel; nenhum trabalho previsto (listados por completude).

### 2. Inventário

#### 2.1. Classe A — canon CONFIRMED (candidatos a asset final)

| id | Nome | Onde é usado | Estado atual | Fonte de canon | Dependências |
|---|---|---|---|---|---|
| A-01 | **Neko** (protagonista) | `player_3d.tscn` (`$Visual`), `house.gd`, `main_menu.gd`, cutscene | placeholder primitivo (cápsula + cones) | CHARACTERS §2.1; G14; N9; GDD §22.2; ART_BIBLE §3 | Fase 5; retargeting UAL2; guia de estilo (Fase 2) |
| A-02 | **Sabu** (guia, último ancião) | `house.gd` (placeholder), cutscene, retrato dos tutoriais (`sabu_portrait.png` — PD-31) | placeholder primitivo (cilindro + esfera + torus) | CHARACTERS §3.1; N11 | Fase 5; guia de estilo |
| A-03 | **Ryco** (antagonista) | nenhuma ainda (aparece no arco final) | sem representação | CHARACTERS §4.1; N10 | Fase 5 (por último); guia de estilo |
| A-04 | **Espada Comum** (`weapon_common_sword`) | `player_3d.gd` WeaponPivot (`common_sword.glb`) | **modelo por script já integrado** (piloto PR19) | ITEMS §3.2; O5 (dano 10); G35 (baú da mata) | refinamento opcional pelo guia de estilo |
| A-05 | **Arco** (ferramenta de Neko) | nenhum 3D (ícone pixel-art do criador na hotbar) | inexistente em 3D | G20 (CONFIRMED: uso ilimitado, recarga alta); ITEMS §4 | visual definido pelo criador (pergunta) |
| A-06 | **Torii** | `main_menu.gd` (procedural) + `kirigakure_environment.tscn` (portal da vila) | primitivo (BoxMesh) | M5 (Kirigakure = Japão) | guia de estilo |
| A-07 | **Lanternas de pedra** (ishidōrō) | menu (BoxMesh amarelo chapado); Kirigakure | primitivo | M5 (tema Japão CONFIRMED); pedido do criador no PROMPT (exemplo A) | guia de estilo |
| A-08 | **Casas de Kirigakure** | `kirigakure_environment.tscn` (3 assemblies Pixel Fantasy) | assemblies CC0 de kit (placeholder aceitável) | M5; G36 (vila); **pedido direto do criador (16/11: "remodelar todas as casas do 0 e só utilizar imagens de textura")** | guia de estilo; texturas (origem a definir — pergunta) |
| A-09 | **Santuário do boss** | `kirigakure_environment.tscn` (`sabu_sanctuary.obj`) + `sanctuary.gd` | OBJ por script (placeholder legível) | G38 | refinamento opcional (bevel/materiais) |
| A-10 | **Montanhas da borda** | `kirigakure_environment.tscn` (`mountainmesh`, cones) | cones cinza chapados | G35 ("montanhas escondendo a barreira do mundo") | lote de Environment (fog/material) |
| A-11 | **Cajado-bengala de Sabu** | `house.gd` (CylinderMesh) | primitivo | N11/CHARACTERS §3.1 ("cajado antigo utilizado também como bengala") | guia de estilo |
| A-12 | **Cinta verde com frascos de Sabu** | `house.gd` (TorusMesh) | primitivo | N11/CHARACTERS §3.1 ("cinta verde com espaços próprios para carregar poções") | guia de estilo |
| A-13 | **Baú interativo** (objeto) | `chest.tscn` (visual atual = `treasure_chest.glb`) | visual CC0-origem-a-confirmar EM USO | spec do baú (10/11/2026 — Zelda-like); G38 (7 baús) | **visual atual é classe C (PD-30) — não tocar; substituição futura exige aprovação** |
| A-14 | **Banco de descanso** ("ídolo do escultor") | `bench_rest.gd` (`Bench.gltf` — furniture pack) | CC0 integrado — satisfaz | G36 | nenhum (não refazer) |
| A-15 | **Água de Kirigakure** (parkour) | `kirigakure_environment.tscn` (plano azul) | plano chapado | G38 (parkour sobre água); G32 (nadar CONFIRMED — comportamento OPEN PD-34) | visual simples ok; comportamento é gameplay (fora de escopo) |

#### 2.2. Classe B — detalhes OPEN (só blockout cinza neutro, marcado placeholder)

| id | Nome | Onde é usado | Estado atual | Fonte de canon | O que falta definir |
|---|---|---|---|---|---|
| B-01 | Inimigos do catálogo | `enemy_3d.tscn` (cápsula) | placeholder primitivo | O5 (inimigo fraco 30 HP); catálogo/visuais OPEN (ENEMIES_AND_BOSSES.md) | espécies/design do catálogo — perguntar |
| B-02 | **Ignis, a Chama Profanada** (chefe de Kirigakure) | sala do boss pronta (`sanctuary.gd`/G38) | sem representação | A6/D21 (nome + protege habilidade); resto OPEN | aparência/ataques — perguntar |
| B-03 | Chefes caninos (pitbull preto — Phra-Siam; pinscher marrom-claro — Skalheim) | nenhuma | sem representação | N27 (espécies/cores CONFIRMED); specs OPEN | proporções/armor/silhueta |
| B-04 | Nove sábios futuros | nenhuma | sem representação | N23 (um por reino, conceito coletivo); identidades OPEN | tudo — NÃO inventar |
| B-05 | Ambientes dos reinos 2–10 | nenhuma | — | M6 (nomes/países CONFIRMED); ambientação OPEN | caracterização cultural (KINGDOMS §5) |
| B-06 | Machado | nenhum | — | GDD §7.2 (**PROPOSED** — futuro) | mecânica primeiro; visual depois |
| B-07 | **Sachê místico** | nenhum 3D (menção em UI/lore) | sem representação | ITEMS §3.4; N14 (cada sábio forjou o seu) | **DEFINIDO (N33): formato tipo "pacote de Whiskas"** — ao sair de B, modelar conforme |
| B-08 | Portal (transporte de Sabu) | nenhum | sem representação | N20 (portais canon; matariam Sabu) | **DEFINIDO (N33): oval, azul escuro, bordas levemente mais claras** — ao sair de B, modelar conforme |
| B-09 | Pílula Curativa (prop 3D, se um dia necessário) | nenhum | — | Q5/G18 (cura por item com cargas) | **ícone é classe C (reservado)**; prop futuro |

#### 2.3. Classe C — proibido tocar (autoria do criador / proveniência desconhecida / reservado)

| id | Itens | Motivo |
|---|---|---|
| C-01 | Sprites de UI: corações, hotbars, ícones espada/arco/Crunchies, minimapa, botões/painéis de madeira (ASSET_REGISTRY §2.0.1/§2.0.2) | autoria do criador (antigos com proveniência a confirmar — PD-12) |
| C-02 | `ui_dialog_background.png`, `grass_kirigakure_ground.png`, `sabu_house_floor.jpg`, `main_menu_theme.mp3`, `kirigakure_theme.mp3` | proveniência original a confirmar — PD-30 (usar como estão; **não modificar arquivos nem redistribuir**; ajustes de USO na cena — tiling/tint do material — são operação sobre a instância, permitidas) |
| C-03 | `treasure_chest.glb`, `fallen_woodland_oak_log.glb`, `hollow_veteran_oak_stump.glb` | proveniência a confirmar — PD-30 |
| C-04 | Ícone da **Pílula Curativa** e sprites de postura (`ui_posture_*`) | reservados ao criador (PD-04/Q5) — **nunca gerar** — **SUPERSEDED (G41/PD-04): os sprites de postura são GERADOS pelo agente; barras implementadas na G41** |
| C-05 | `sabu_portrait.png` (retrato dos tutoriais) | placeholder da era 2D; substituição é do criador — PD-31 |
| C-06 | ~~Medieval Village MegaKit~~ | **REMOVIDO (18/11) — PD-14 encerrada pela remoção**; se re-integrar um dia: re-download + licença ANTES |
| C-07 | Áudio (SFX sintéticos + eventos do criador) | fora do escopo visual deste pipeline (PD-13) |

#### 2.4. Classe CC0 — integrados e mantidos (sem trabalho previsto)

| id | Pack | Uso atual |
|---|---|---|
| D-01 | Quaternius Stylized Nature MegaKit (68 glTF) | vegetação/pedras de Kirigakure — **satisfaz** (só revisar paleta/tiling via Environment se o diagnóstico aprovar) |
| D-02 | Quaternius Fantasy Props MegaKit (156 glTF) | mobília da casa de Sabu + futuro mercado |
| D-03 | UAL2 + manequins (Kenney/Quaternius CC0) | base de rig/retargeting da Fase 5 |
| D-04 | Pixel Fantasy Modular Home Kit (CC0 comprovado) | assemblies das casas atuais (até A-08 decidir) |
| D-05 | Nobiax (arcos/rochas) | referência |

### 3. Detalhamento dos A — características CONFIRMADAS (com citação) + o que NÃO está definido

**A-01 Neko** — CONFIRMADO: gato antropomórfico **laranja**, ~**1,80 m** (escala humana) — G14/N9/CHARACTERS §2.1; combate com espada, facing contínuo 3D (GDD §3.1/§22.2); **estilo cel shading Wind Waker (G39) — sem chibi**. **DEFINIDO (N33, 17/11):** sem vestimenta; **bainha na cintura lado esquerdo** (destro, ataca com a direita); **focinho preto**; **barriga laranja pouco mais claro**. Concept art do criador a caminho (não bloqueia). Restante OPEN: orelhas/cauda (tamanho/forma) — proporção geral segue a referência WW.

**A-02 Sabu** — CONFIRMADO: **gato preto**; **manto de mago roxo** com **cinta verde** e **cajado-bengala** (N11/CHARACTERS §3.1). **DEFINIDO (N33, 17/11):** cansado e velho; **~1,75 m (mais baixo que Neko)**; **capuz**; detalhes em **cor de destaque ao lado do roxo** (a cinta verde é o acento natural); **símbolos = linhas retas/curvas abstratas espalhadas**. Restante OPEN: rosto fino (concept art do criador eventualmente define).

**A-03 Ryco** — CONFIRMADO: gato antropomórfico **azul**; **próteses robóticas de alta tecnologia no braço direito e pé esquerdo, desenvolvidas por ele mesmo** (N10/CHARACTERS §4.1); frio/arrogante (personalidade — CHARACTERS §4.1). NÃO definido — perguntar: aparência das próteses (metal exposto? brilho? articulações visíveis), porte vs. Neko, vestimenta.

**A-04 Espada Comum** — CONFIRMADO: espada inicial, dano 10 (O5/ITEMS §3.2), encontrada em baú na mata (G35). Modelo atual por script (punho/guarda/lâmina/ponta, ~0,95 m). NÃO definido — perguntar: se o design atual agrada ou se deseja outro contorno (reta × levemente curva), cor da empunhadura.

**A-05 Arco** — CONFIRMADO: ferramenta de ataque à distância, uso ilimitado, recarga alta (G20; ITEMS §4). **DEFINIDO (N33, 17/11):** carregado **nas costas**; **longo, ~1,5 m**. Restante OPEN: estilo da empunhadura (simples × recurvo).

**A-06 Torii** — CONFIRMADO: elemento do tema Japão de Kirigakure (M5). **DEFINIDO (N33, 17/11): cor VERMELHA**. Quantidade/locação **OPEN** (mapa não pronto — decisão de level design); proporção segue a referência WW.

**A-07 Lanternas de pedra** — CONFIRMADO: tema Japão (M5); citadas pelo criador como exemplo de asset final. NÃO definido — perguntar: altura (tipo jardim ~1 m × tipo templo ~2 m), quantidade/locais, luz emissiva à noite?

**A-08 Casas de Kirigakure** — CONFIRMADO: vila com casas (G36); tema Japão (M5); **pedido do criador (16/11): remodelar todas do zero usando apenas imagens de textura**. **DEFINIDO (N33, 17/11):** **10 casas**; **texturas selecionadas pelo agente de fonte CC0** (registradas em ASSET_REGISTRY/THIRD_PARTY); **corrigir colisores** ("várias têm hitbox errada — colisão longe de onde a estrutura termina"). Restante OPEN: estilos de telhado/tipos por casa.

**A-09 Santuário** — CONFIRMADO: estrutura ao norte com 3 portas/2 câmaras + altar (G38). NÃO definido — perguntar: se o nível atual de detalhe satisfaz para a entrega do protótipo ou se deseja refinamento (bevel, ornamentos).

**A-10 Montanhas** — CONFIRMADO: montanhas escondem a barreira do mundo (G35). NÃO definido — perguntar: silhueta (pontiaguda × arredondada), cor/neblina.

**A-11 Cajado-bengala** — CONFIRMADO: cajado antigo, dupla função bengala (N11). **DEFINIDO (N33, 17/11):** madeira simples, **ponta curvada em espiral**. Altura de bengala ~1,0–1,1 m (proporção com Sabu 1,75 m).

**A-12 Cinta com frascos** — CONFIRMADO: cinta verde com espaços para poções (N11). **DEFINIDO (N33, 17/11):** **1 frasco, verde**.

**A-13 Baú** — CONFIRMADO: interação estilo Zelda (E, tampa animada, item direto ao inventário — spec 10/11/2026), 7 baús no reino 1 (G38). Visual atual = glb do criador (PD-30 — **não tocar**). **DEFINIDO (N33, 17/11): manter o visual atual** ("está muito bom").

**A-14 Banco** — CONFIRMADO: banco de madeira (G36 — "a ideia de ídolo do escultor será um banco de madeira"). CC0 atual satisfaz. NADA a perguntar (nota: refinamento só se o criador pedir).

**A-15 Água** — CONFIRMADO: parkour sobre água (G38); nadar é traversal confirmada (G32) com comportamento OPEN (PD-34). NÃO definido — perguntar: transparência/cor da água (hoje plano azul opaco).

### 4. Ordem sugerida de produção (após aprovações — Fases 2–4)

1. **Lote de Environment** (diagnóstico §2 — casa, menu, Kirigakure iluminação/materiais/fog) — *não é modelagem; aprovável junto com o backlog*.
2. Props pequenos A: **lanterna de pedra (piloto do guia) → torii → cajado → cinta** (espada já existe; arco após definição).
3. **Casas de Kirigakure** (A-08 — pedido do criador; depende da definição de texturas).
4. Montanhas/santuário (refinamentos baratos).
5. **Fase 5 (personagens)** — só depois de Fases 2–4 aprovadas: Neko (3 variações para escolha) → Sabu → Ryco → blockouts B se solicitados.

### 5. Perguntas consolidadas ao criador (bloqueiam itens específicos, não o pipeline)

1. Neko: proporção, vestimenta, porte da espada, cores secundárias (A-01).
2. Sabu: rosto/idade, altura relativa, detalhes do manto (A-02).
3. Ryco: aparência das próteses, porte, vestimenta (A-03) — pode esperar.
4. Arco: tamanho/estilo (A-05).
5. Torii e lanternas: cores/estilo/quantidade (A-06/A-07).
6. Casas: quantidade, tipos, origem das texturas (A-08).
7. Cajado/cinta: detalhes (A-11/A-12).
8. Baú: manter visual atual (C) ou versão própria por script (A-13).
9. Sachê/portal: forma geral (B-07/B-08 — blockout não precisa, mas adianta).
10. Aprovar o **lote de Environment** do diagnóstico (item 1 da ordem sugerida)?

---

# Parte III — Blender → Godot (ex-BLENDER_PIPELINE.md v1.0, 16/11/2026 — PR19)

> **Status:** CONFIRMED para props/hard-surface (PR19 — piloto Espada Comum; santuário e casca da casa de Sabu no mesmo fluxo). Orgânico/personagens seguem modelagem própria (Q20).
> **Referências:** DECISIONS.md (PR19/Q20/G38), ASSET_REGISTRY §2, AGENTS.md (regra do Blender com janela).

## 1. Objetivo

Documentar TODO o processo para que qualquer sessão futura (agente ou criador) modele um prop, exporte para `assets/` e integre no Godot **sem redescobrir os gotchas** — cada item abaixo custou tempo real de depuração.

Fluxo em uma linha: **script Python versionado** (`tools/blender/`) → **Blender 5.3 headless COM janela** → **OBJ+MTL ou glb** em `assets/environment/props/` → **Godot importa** (OBJ como Mesh; glb como PackedScene) → colisores/lógica no Godot-side.

## 2. Setup do ambiente

- **Blender:** `C:\Program Files\Blender Foundation\Blender 5.3` (instalado pelo criador; 5.3 → Git Bash: `/c/Program Files/Blender Foundation/Blender 5.3/blender.exe`).
- **Executar COM JANELA** (o criador acompanha em tempo real — regra do AGENTS.md): o script roda igual, mas sem `--background`. Ao final, a janela fica aberta para orbitar.

  ```bash
  "/c/Program Files/Blender Foundation/Blender 5.3/blender.exe" \
      --python tools/blender/build_sabu_sanctuary.py \
      -- assets/environment/props/sabu_sanctuary build/sanctuary_entrada.png build/sanctuary_altar.png
  ```

  Tudo após `--` vai para `sys.argv[sys.argv.index("--") + 1:]` no script (caminho de saída + fotos de conferência).
- **Headless puro** (sem conferência visual): adicionar `--background` no lugar da janela.
- Os **fotos EEVEE** (render de câmeras posicionadas pelo script) servem de conferência — olhar as PNGs antes de integrar no Godot.

## 3. Gotchas do Blender 5.3 (API atual)

1. **`bpy.context.object` / `bpy.context.active_object` NÃO existem** no 5.3. Usar `bpy.context.view_layer.objects.active` após o `primitive_*_add` (que já linka o objeto na coleção).
2. **`read_factory_settings(use_empty=True)` apaga TUDO do `bpy.data`** — rodar ANTES de criar qualquer material/objeto, nunca depois.
3. **Operadores de luz:** `bpy.ops.object.light_add(type="SUN")` — não existe `light_sun_add`; e o kwarg `energy=` no operador falha (energia se define depois: `obj.data.energy = ...`).
4. **O addon de exportação glTF do 5.3 é INSTÁVEL** — funcionou no piloto da espada (`bpy.ops.export_scene.gltf(..., export_format="GLB")`), mas nas sessões seguintes falhou (`export.py` linha 24 usa `context.active_object`, removido da API). **Fallback: exportar OBJ+MTL manualmente** (writer próprio — ver §4). Se o glTF falhar numa sessão, não perca tempo: vá direto para o writer OBJ; quando a upstream corrigir, migrar tudo para glb (single file, eixos do Godot).
5. **Eixos:** Blender (x, y, z) → Godot (x, z, −y). O OBJ exportado direto vem em coordenadas CRUAS do Blender (o exportador não converte) — a conversão é feita no writer, por vértice: `godot = (x, z, -y)`.

## 4. Writer OBJ+MTL manual (padrão do projeto)

Os scripts do projeto (`assets/common_sword.py`, `build_sabu_house.py`, `build_sabu_sanctuary.py`) compartilham o mesmo padrão:

- **Materiais:** `bpy.data.materials.new(nome)` + `use_nodes` + Base Color/Roughness — e o MESMO material é escrito no MTL (`newmtl` + `Kd R G B`).
- **Geometria por caixas** (props hard-surface): lista `BOXES = [(nome, (sx, sy, sz), (cx, cy, cz), material)]` → 8 vértices + 6 quads por caixa, escritos com winding **CW visto de fora** (convenção de front-face do Godot 4 — winding invertido = paredes invisíveis por dentro).
- **Formas curvas** (colunas = cilindros, anel = torus) são criadas via `primitive_*_add` para as FOTOS de conferência, mas a malha exportada contém só as caixas declaradas (o OBJ manual só sabe escrever quads).
- **Escala:** modelar em METROS na escala do jogo (Neko ≈ 1,80 m); o OBJ é unitless — o Godot importa 1:1.

## 5. Godot-side: importação e integração

| Tipo | Como o Godot importa | Uso |
|---|---|---|
| **.obj + .mtl** | **Mesh** (NÃO PackedScene!) | `MeshInstance3D` com `mesh = load("res://...obj")`; guardar com cast: `load(...) as Mesh` — `(load(...) as PackedScene).instantiate()` retorna null |
| **.glb/.gltf** | PackedScene | `(load(...) as PackedScene).instantiate()` — usado pela espada e mobília |

- **O OBJ NÃO TRAZ COLISÃO** — colisores são nós Godot (StaticBody3D + CollisionShape3D, normalmente BoxShape3D) montados no .tscn ou por código. Exemplo: `SanctuaryColliders` no `kirigakure_environment.tscn` (terraço, rampa rotacionada, muros com vãos de porta).
- **Materiais:** o MTL vira material embutido do Mesh (cores chapadas bastam para placeholders legíveis — G31).
- **Anexar lógica:** os nós interativos (portas do santuário, baús) são construídos por código no runtime (`sanctuary.gd` — Node3D + BoxMesh + StaticBody3D) — o mesh modelado é só visual.
- **Escala/posicionamento:** conferir contra as CONSTANTES de mundo do script Blender (o santuário documenta o mapeamento `Godot z −86..−110 ⇒ Blender y +86..+110` no cabeçalho).

## 6. Scripts existentes (referência de modelo)

| Script | Produz | Integração |
|---|---|---|
| `tools/blender/assets/common_sword.py` | `common_sword.obj` (Fase 4 — guia de estilo; substitui o piloto glb) | WeaponPivot do player |
| `tools/blender/build_sabu_house.py` | `sabu_house_shell.obj` | Casca da casa de Sabu (`house.gd`, colisores com vão da porta) |
| `tools/blender/build_sabu_sanctuary.py` | `sabu_sanctuary.obj` + 2 fotos EEVEE | Santuário G38 (`kirigakure_environment.tscn` + `sanctuary.gd`) |

## 7. Checklist para um NOVO prop

1. Copiar o script mais próximo como base (caixa-based para hard-surface).
2. `read_factory_settings(use_empty=True)` ANTES de materiais/objetos.
3. Modelar em metros, escala do jogo; listar materiais no dict `MATS`.
4. Rodar COM janela + fotos EEVEE; conferir as PNGs (formas, escala, winding).
5. Exportar OBJ+MTL (writer manual) direto em `assets/environment/props/`.
6. Godot: `MeshInstance3D` com `load(...) as Mesh` + colisores StaticBody3D explícitos.
7. Registrar no ASSET_REGISTRY §2 (proveniência: "gerado por script do projeto").
8. Validar: `godot --headless --path . --import` + suíte afetada + cena principal sem SCRIPT ERROR.

## 8. Veredito: projeto separado de conversão? (item 4 do lote)

**NÃO criar projeto separado de automação Blender↔Godot.** Justificativa:

- O pipeline inteiro hoje são **2 peças**: o writer OBJ (~60 linhas, já copiado entre 3 scripts) e a integração Godot (MeshInstance + colisores, ~10 linhas por prop). Não há "conversão" pesada para automatizar.
- O gargalo real (addon glTF quebrado no 5.3) é problema da upstream — corrigido na upstream, o glb elimina a única parte chata (writer manual) sem projeto novo.
- Um projeto separado adicionaria sincronização de paths/versionamento entre 2 repositórios — dívida maior que o benefício no escopo atual (props por script).
- Gatilho para reavaliar: se os props passarem a exigir UV/texture atlases ou rigging, ou se o writer crescer — aí extrair um `tools/blender/obj_writer.py` compartilhado (import comum), ainda dentro deste repositório.

---

# Parte IV — Blockbench → Godot (ex-BLOCKBENCH_PIPELINE.md v1.0, 17/11/2026)

> **Status:** CONFIRMED pelo criador (instalado e liberado para uso — "pode usar quando quiser"); fluxo em construção — cresce a cada uso real.
> **Instalação:** `C:\Users\Alessandro\AppData\Local\Programs\Blockbench`
> **Licença:** GPL-3.0, 100% gratuito (verificada 17/11/2026 — site oficial + GitHub JannisX11/blockbench; orçamento R$0 ✓)
> **Referências:** ART_BIBLE §7.

## 1. Papel no pipeline (divisão com o Blender)

| Etapa | Ferramenta | Por quê |
|---|---|---|
| Modelagem por script (props hard-surface, cenário) | **Blender + Python** (`tools/blender/`) | reprodutível, versionado, headless |
| **Texturização pixel/low-poly + UV painting** | **Blockbench** | editor de textura pixel DIRETO sobre o modelo (o Blender é pesado para esse fluxo); pintura por face com a paleta do STYLE_GUIDE |
| Animação por bloco | Blockbench (se necessário) | animação por keyframes simples para props |
| Export final | Blockbench → **glb** (com textura embutida) | Godot importa como PackedScene |
| Shader toon/outline | Godot (`assets/shaders/`) | sempre Godot-side (G39) |

Divisão resumida: **Blender forma, Blockbench pinta, Godot ilumina** (toon + outline).

## 2. Como abrir/rodar

- **GUI** (padrão): iniciar o executável em `C:\Users\Alessandro\AppData\Local\Programs\Blockbench\Blockbench.exe` (o criador acompanha).
- **Abrir um modelo direto:** `Blockbench.exe <caminho\do\arquivo.glb|.obj|.bbmodel>`.
- **Automação:** o Blockbench expõe **plugin API em JavaScript** (scripts internos `Tools > Plugin`); ao contrário do Blender, NÃO há modo `--python` headless confiável para construir assets por código — usar a GUI para pintar/ajustar e registrar passos aqui. Se um dia houver necessidade de lote, escrever um plugin `.js` no diretório de plugins do Blockbench e documentar aqui.

## 3. Fluxo recomendado (Blender → Blockbench → Godot)

1. **Modelar no Blender por script** (lib_ak — geometria base, pivô na base, frente −Z, escala em metros).
2. **Exportar OBJ** para o Blockbench (`File > Import` aceita OBJ/glTF; o OBJ do writer do lib_ak entra limpo).
3. **Criar textura** no Blockbench: `Paint` mode → nova textura com a **paleta da Parte I §3** (colar os hexes); pintar por face (voxel/pixel look) OU por UV island.
   - Resolução sugerida (PROPOSED): props pequenos **64×64**, médios **128×128**, cenário **256×256** — pixel visível e leve (estética WW-ish + performance).
4. **Revisar** com a visualização de material/rotação; conferir silhueta com outline mental (o outline real é no Godot).
5. **Exportar glb** (File > Export > glTF) — textura embutida no arquivo; transform: Y-up ✓; o Blockbench aplica as transforms.
6. **Godot**: glb vira PackedScene; aplicar `toon.gdshader` + `outline.gdshader` (G39) como no piloto (`tests/pilot_toon_lantern.tscn` é o exemplo).
7. **Registrar** no ASSET_REGISTRY (origem: Blender script + Blockbench paint; ferramenta; licença; data) + fotos em `build/blender_review/` se houver revisão visual.

## 4. Gotchas (preencher conforme o uso real)

- *(nenhum ainda — primeira sessão de uso; registrar aqui cada trap para as próximas vezes)*

## 5. Checklist para um novo asset texturizado

1. [ ] Modelo base do Blender validado (lib_ak: altura/pivô/tris/paleta).
2. [ ] OBJ importado no Blockbench; textura nova com os hexes do guia.
3. [ ] Pintura revisada em rotação (4 ângulos + close).
4. [ ] Export glb para `assets/environment/props/`.
5. [ ] `godot --headless --path . --import` sem erros.
6. [ ] Toon/outline aplicado em cena de teste + screenshot (`build/captures/pilot/`).
7. [ ] ASSET_REGISTRY + commit.
