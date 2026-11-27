# Adventure Kitty — Backlog Classificado de Assets (FASE 1 — pipeline de assets)

> **Projeto:** Adventure Kitty
> **Documento:** inventário de assets visuais com classificação de produção (A/B/C)
> **Versão:** 1.0 — 17/11/2026
> **Status:** registro + proposta — **aguarda aprovação do criador antes de qualquer modelagem (Fase 2)**
> **Fontes de canon:** DECISIONS.md (IDs D/N/G/M/Q/O/A/PD/R), ART_BIBLE.md, CHARACTERS.md, ITEMS.md, KINGDOMS.md, GDD.md (§7/§22), GAME_BALANCE.md, PENDING_DECISIONS.md, ASSET_REGISTRY.md
> **Companheiro:** DIAGNOSTICO_VISUAL.md (FASE 0)

---

# 1. Classes

- **A — canon CONFIRMED, pode virar asset final** (modelagem própria por script Blender; para cada item: características confirmadas citadas + "NÃO definido — perguntar ao criador").
- **B — existe no canon com detalhes OPEN: só blockout cinza neutro**, marcado placeholder. Nada de asset final (regra do canon: nunca inventar).
- **C — proibido tocar:** autoria do criador, proveniência desconhecida (PD-12/13/14/30/31/14) ou itens reservados ao criador.
- **CC0 — integrado e mantido:** packs CC0 já em uso que **satisfazem** seu papel; nenhum trabalho previsto (listados por completude).

# 2. Inventário

## 2.1. Classe A — canon CONFIRMED (candidatos a asset final)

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

## 2.2. Classe B — detalhes OPEN (só blockout cinza neutro, marcado placeholder)

| id | Nome | Onde é usado | Estado atual | Fonte de canon | O que falta definir |
|---|---|---|---|---|---|
| B-01 | Inimigos do catálogo | `enemy_3d.tscn` (cápsula) | placeholder primitivo | O5 (inimigo fraco 30 HP); catálogo/visuais OPEN (ENEMIES.md) | espécies/design do catálogo — perguntar |
| B-02 | **Ignis, a Chama Profanada** (chefe de Kirigakure) | sala do boss pronta (`sanctuary.gd`/G38) | sem representação | A6/D21 (nome + protege habilidade); resto OPEN | aparência/ataques — perguntar |
| B-03 | Chefes caninos (pitbull preto — Phra-Siam; pinscher marrom-claro — Skalheim) | nenhuma | sem representação | N27 (espécies/cores CONFIRMED); specs OPEN | proporções/armor/silhueta |
| B-04 | Nove sábios futuros | nenhuma | sem representação | N23 (um por reino, conceito coletivo); identidades OPEN | tudo — NÃO inventar |
| B-05 | Ambientes dos reinos 2–10 | nenhuma | — | M6 (nomes/países CONFIRMED); ambientação OPEN | caracterização cultural (KINGDOMS §5) |
| B-06 | Machado | nenhum | — | GDD §7.2 (**PROPOSED** — futuro) | mecânica primeiro; visual depois |
| B-07 | **Sachê místico** | nenhum 3D (menção em UI/lore) | sem representação | ITEMS §3.4; N14 (cada sábio forjou o seu) | **DEFINIDO (N33): formato tipo "pacote de Whiskas"** — ao sair de B, modelar conforme |
| B-08 | Portal (transporte de Sabu) | nenhum | sem representação | N20 (portais canon; matariam Sabu) | **DEFINIDO (N33): oval, azul escuro, bordas levemente mais claras** — ao sair de B, modelar conforme |
| B-09 | Pílula Curativa (prop 3D, se um dia necessário) | nenhum | — | Q5/G18 (cura por item com cargas) | **ícone é classe C (reservado)**; prop futuro |

## 2.3. Classe C — proibido tocar (autoria do criador / proveniência desconhecida / reservado)

| id | Itens | Motivo |
|---|---|---|
| C-01 | Sprites de UI: corações, hotbars, ícones espada/arco/Crunchies, minimapa, botões/painéis de madeira (ASSET_REGISTRY §2.0.1/§2.0.2) | autoria do criador (antigos com proveniência a confirmar — PD-12) |
| C-02 | `ui_dialog_background.png`, `grass_kirigakure_ground.png`, `sabu_house_floor.jpg`, `main_menu_theme.mp3`, `kirigakure_theme.mp3` | proveniência original a confirmar — PD-30 (usar como estão; **não modificar arquivos nem redistribuir**; ajustes de USO na cena — tiling/tint do material — são operação sobre a instância, permitidas) |
| C-03 | `treasure_chest.glb`, `fallen_woodland_oak_log.glb`, `hollow_veteran_oak_stump.glb` | proveniência a confirmar — PD-30 |
| C-04 | Ícone da **Pílula Curativa** e sprites de postura (`ui_posture_*`) | reservados ao criador (PD-04/Q5) — **nunca gerar** — **SUPERSEDED (G41/PD-04): os sprites de postura são GERADOS pelo agente; barras implementadas na G41** |
| C-05 | `sabu_portrait.png` (retrato dos tutoriais) | placeholder da era 2D; substituição é do criador — PD-31 |
| C-06 | ~~Medieval Village MegaKit~~ | **REMOVIDO (18/11) — PD-14 encerrada pela remoção**; se re-integrar um dia: re-download + licença ANTES |
| C-07 | Áudio (SFX sintéticos + eventos do criador) | fora do escopo visual deste pipeline (PD-13) |

## 2.4. Classe CC0 — integrados e mantidos (sem trabalho previsto)

| id | Pack | Uso atual |
|---|---|---|
| D-01 | Quaternius Stylized Nature MegaKit (68 glTF) | vegetação/pedras de Kirigakure — **satisfaz** (só revisar paleta/tiling via Environment se o diagnóstico aprovar) |
| D-02 | Quaternius Fantasy Props MegaKit (156 glTF) | mobília da casa de Sabu + futuro mercado |
| D-03 | UAL2 + manequins (Kenney/Quaternius CC0) | base de rig/retargeting da Fase 5 |
| D-04 | Pixel Fantasy Modular Home Kit (CC0 comprovado) | assemblies das casas atuais (até A-08 decidir) |
| D-05 | Nobiax (arcos/rochas) | referência |

# 3. Detalhamento dos A — características CONFIRMADAS (com citação) + o que NÃO está definido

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

# 4. Ordem sugerida de produção (após aprovações — Fases 2–4)

1. **Lote de Environment** (diagnóstico §2 — casa, menu, Kirigakure iluminação/materiais/fog) — *não é modelagem; aprovável junto com o backlog*.
2. Props pequenos A: **lanterna de pedra (piloto do guia) → torii → cajado → cinta** (espada já existe; arco após definição).
3. **Casas de Kirigakure** (A-08 — pedido do criador; depende da definição de texturas).
4. Montanhas/santuário (refinamentos baratos).
5. **Fase 5 (personagens)** — só depois de Fases 2–4 aprovadas: Neko (3 variações para escolha) → Sabu → Ryco → blockouts B se solicitados.

# 5. Perguntas consolidadas ao criador (bloqueiam itens específicos, não o pipeline)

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
