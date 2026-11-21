# Adventure Kitty — Auditoria Técnica (2026-11)

> **Projeto:** Adventure Kitty
> **Documento:** Auditoria técnica estática + prompt de correção (registro histórico)
> **Versão:** 1.0
> **Última atualização:** 09/11/2026
> **Status:** Registro de auditoria — fonte dos IDs AK-001…AK-199; a seção "Status das correções" é o rastreador vivo
> **Origem:** auditoria externa por inspeção estática (sem execução), em três partes + fechamento consolidado, arquivada integralmente abaixo

---

## Como usar este documento

- Os **IDs AK-###** citados em relatórios, decisões (D1–D13 em DECISIONS.md §2.5) e commits referem-se às fichas arquivadas neste documento.
- A **seção "Status das correções"** (abaixo) é atualizada a cada lote concluído; o texto arquivado **não é editado** — é o registro original da auditoria.
- Em caso de conflito entre esta auditoria e decisões do criador, valem as decisões (DECISIONS.md; hierarquia em PROJECT_RULES.md 2).

## Status das correções (rastreador — atualizado em 09/11/2026)

| Grupo | IDs | Situação | Evidência |
|---|---|---|---|
| L0 — higiene | AK-036 | **CORRIGIDO** | `ec7d639`: suítes em `user://test_saves` (`SaveManager.save_dir` injetável); save real verificado md5-intacto antes/depois da suíte completa |
| L0 — proveniência | AK-090, AK-091 | PENDENTE | Varredura de histórico Git e registro de licenças — lote de docs |
| L1 — tipografia | AK-040, AK-110, AK-111, AK-043 | **CORRIGIDO** | `b3dbabd`: caminho real da Nunito + `FontVariation` wght 500/600 + `push_warning`; HUD e `Label3D` com fonte; `▼` substituído por glifos existentes (`has_char` verificado); capturas `16_pausa`/`05_dialogo` |
| L4 — persistência | AK-030, AK-031, AK-032, AK-033, AK-034, AK-035, AK-133, AK-137, AK-138 | **CORRIGIDO** | `9c58fb9`: escrita atômica + `.bak`, ponto único de serialização com sinais, corrompidos em quarentena, validação/clamps, world passthrough; suíte `test_save_manager` (vermelho verificado: 8 falhas antes) |
| AK-038 | AK-038 | **PARCIAL** | Literal `0.95` → `KIBBLE_LOSS_ON_DEATH` (9c58fb9); divisão inteira em `_format_playtime`/`slot_info` e Kibble fracionário permanecem (baixo impacto) |
| D7 — resolução | AK-082 | **IMPLEMENTADO** | Commit D7 (09/11/2026): `aspect=expand`, `scale_mode` integer removido; probe: 1280×800 → canvas 640×400 sem barras (antes 640×360 com barras); ADR-013 atualizado |
| Decisão D13 | AK-123 | **REFUTADO COMO CORREÇÃO** | O auditor sugeria pausa ao perder foco; o criador decidiu o contrário (D13): o jogo NÃO pausa — comportamento atual já conforme; nada a implementar |
| Refutados | AK-077, AK-104 | **REFUTADO / RETRATADO** | AK-077: probe `sounds.size()=7` (dicionário carrega); AK-104: retratado na Parte 1.1 (E2) |
| Encerrados por decisão (implementação no lote correspondente) | AK-005→D2, AK-006→D3, AK-010→D4, AK-020→D5, AK-022→D6, AK-033→D11, AK-070→D9, AK-112→D10 | DECIDIDO — implementação pendente | D1–D13 CONFIRMED (DECISIONS.md §2.5, 09/11/2026) |
| L2 — entrada | AK-020, AK-021, AK-022, AK-023, AK-024 | **CORRIGIDO** | Commit L2 (09/11/2026): Tab sai de switch_target (roda alterna — direção O34; LB/RB = anterior/próximo); pausa abre pela ação `pause` (Esc/Start) e **Esc/pausa fecham** via `PauseMenu._unhandled_input`; foco inicial na pausa/resumo/slots (primeiro slot utilizável; Esc cancela); mapeamento D6 completo (RT/LT/R3/B/X/Y/View/Start/dpad↑) + analógico direito na câmera (constantes PROPOSTAS); ações `jump`/`open_map` definidas; L legado removido. live_validation 46/46 com checks vermelhos prévios |
| Menus | AK-204, AK-205, AK-145 | **CORRIGIDO** | Commit menus (10/11/2026): Configurações abre como overlay dentro do menu (layer própria, sem troca de cena) e fecha por sinal — a instância do menu sobrevive (vermelho: a troca de cena destruía a referência); Continuar atualiza o botão no lugar em vez de recarregar a cena (AK-145); Resumo aceita Start/Esc e devolve à pausa quando aberto a partir dela (AK-205). live 50/50 |
| Bloco C — Q18-Q26 | 12/11/2026 | **CORRIGIDO/CONFIRMADO** | Q18 miniboss unificado (G6/BOSSES); Q19 Compatibility CONFIRMED (ADR-003) + WS-013 requisitos públicos; Q20 política CC0/CC-BY/veto-NC + Mixamo pendente + ART_BIBLE refeito; Q21 cadeia musical (candidatos, termos a verificar); Q22 procedência dos sprites = DESCONHECIDA (auditoria documentada, PD); Q23 PR6/7/8/9/17/18 CONFIRMED, PR15 superado pelo G21, ADR-004 DEPRECATED; Q24 gate PASS CONDICIONAL 8/11 (COMBAT_GATE.md); Q25 acessibilidade obrigatória dividida; Q26 .bak por slot APROVADO |
| Bloco A/B — respostas Q1-Q17 | 12/11/2026 | **CORRIGIDO/CONFIRMADO** | Q1 cooldown do inicio; Q2 0% chip + ratio por ataque; Q3 override de bloqueio; Q4 postura 40; Q5 Pilula Curativa (4x~40%, reino 1 via Sabu); Q6 morte=descanso+5%; Q7 fontes diretas sem XP; Q8 XP 10 + ordem de decisao; Q9 enum de dano; Q10 carregado/arcado (design); Q11 roda direcional+debounce; Q12 politica de foco; Q13 Kirigakure+Zuleida semsache; Q14 ordem da transferencia; Q15 humanidade=povos sencientes; Q16 PR1 reordenado CONFIRMED; Q17 hub/cenas/rotas. Parametros classificados como valores ATUAIS de referencia (ajustaveis so pelo criador) |
| Auditoria Gemini (segunda fonte) | documento de 10/11/2026 | **AVALIADA** | Matriz AK confere com o rastreador (validação cruzada) + métrica 100% tipagem; 5 erratas registradas (G-ERR1..5: MD5 inventado, IDs AK-121/122 trocados, ângulo 70° sem decisão, local da rampa, conversão de WAV/bus UI) |
| Revisão documental global | §9 do prompt de pipelines | **EXECUTADA (contínua)** | Varreduras por rodada (L9, Parte 3, D-series): GDD (morte/baús/música), AUDIO_BIBLE (pipeline), UI_UX, SCOPE, RELEASE_PLAN, ROADMAP, PRODUCT_DEFINITION, TECHNICAL_DESIGN (Yarn/automações), TEST_PLAN, DECISIONS, PENDING_DECISIONS (novo); pendências conhecidas listadas em PENDING_DECISIONS.md |
| Escopo/áudio do criador | D15 + spec 10/11/2026 | **CORRIGIDO** | Escopo pessoal (sem comercialização — G34/O22 superseded), pipeline de SFX (Bfxr/Pixabay/FreeGameAssets), 3 eventos integrados (game_start/game_over/chest_open), tela de Fim de Jogo animada, baú estilo Zelda com item no inventário; live 57/57 |
| AK-176 (céu/névoa da arena) | **CORRIGIDO** (11/11/2026) | O Environment da câmera no `arena_3d.tscn` convertida para BG_SKY com ProceduralSkyMaterial + fog leve (o WorldEnvironment do código era sobreposto pelo da câmera); foto `13_minimapa.png` |
| Reformulação Kirigakure (progresso 3/3) | D9/Q17 | **INTEGRADO** | Nova cena `kirigakure_environment.tscn` (D9 — 20 variedades, layout determinístico, colisão de troncos, chão/limites migrados, torre/edifícios por incluir na montagem); arena agora = gameplay + ambiente instanciado; AK-128 corrigido (EnemyB fora do pilar); primitivas removidas. live 57/57 |
| Integração 3D (progresso 2/3) | packs re-baixados (D15/PR19) | **INTEGRADO** | `assets/environment/nature/` (68 glTF Quaternius), `assets/environment/buildings/` (176 módulos medievais), `assets/characters/animation_library/` (UAL2 GLB + RM); import 0 erros; escala/materiais validados em cena; pendente: montagem modular, retargeting, substituição das primitivas |
| Assets 3D temporários | 4 conjuntos em assets/temporario/ | **PRESERVADO E EXCLUÍDO** (10/11/2026): 9 documentos de licença/readme preservados em `docs/licenses/assets-3d-pack/`; SKILL.md atualizado com os pipelines; era antes: Quaternius Stylized Nature MegaKit Standard (CC0, 68/116 modelos), Universal Animation Library 2 (CC0, manequins com rig compartilhado — retargeting viável), Nobiax (CC0); 3 MP3s do criador integrados; pastas com .gdignore e fora do Git até a integração final |
| Ferramentas de assets 3D/2D | PR19 (ROADMAP Fase 2) | PENDENTE — decisão do criador | Avaliação de ferramenta de modelagem 3D (estado atual: geometria em código, insuficiente) e possível substituição dos sprites 2D no mesmo software; habilita L6/L7 e os 10 reinos |
| Menus — pendência | AK-141 | **CORRIGIDO** (21/11/2026) | Menu de pausa com **Configurações** como overlay (AK-204, mesmo idioma do menu principal: instancia `settings_menu.tscn`, esconde a raiz, `closed` restaura); pausa agora = Retomar / Configurações / Salvar e Sair (spec do criador) |
| L3 — combate | AK-001, AK-002, AK-003, AK-004, AK-008, AK-009, AK-120, AK-010/D4 | **CORRIGIDO** | Commit L3 (10/11/2026): HIT aplica `posture_damage` no resolver (AK-001) e ataque inimigo zerado (D1); não-parryável+bloqueável → BLOCK (D2/AK-005); STAGGERED não rebaixado a FLINCHED e flinch→stagger (AK-002); `end_attack` ao levar dano (AK-003); `visual.tick` em DEAD (AK-004); resets de pose (AK-008); knockback em componente próprio com decaimento (AK-009); buffer de esquiva retido até o cooldown abrir (AK-120); cooldown de parry D3 (0,5 s PROPOSTO, O33); ×0,5 de postura em stagger removido (não documentado). `test_combat_rules` atualizado (vermelho verificado: 3 falhas) + suíte L3 no smoke + live 46/46 |
| L3 — pendências de refinamento | AK-121, AK-122, AK-124, AK-125, AK-126, AK-127, AK-128, AK-129, AK-130, AK-131, AK-136 | PENDENTE | Lock-on (LOS/ângulo), spawns (AK-128), navegação (AK-127 — bloqueia cenário real), contratos de parry imperfeito (AK-130) — segundo bloco de combate |
| L5 — UI/geometria | AK-100, AK-101, AK-102, AK-103, AK-105, AK-106, AK-107, AK-041, AK-042, AK-115 | **CORRIGIDO** | Commit L5 (10/11/2026): slots com layer 10 + menu escondido + guarda (AK-100), pilha vertical com ScrollContainer e painéis compactos (AK-101/D8), coluna do menu −262 (AK-102), inventário ≤330 com casas Hotbar 46 (AK-103/105), entalhe preenchido nas 4 derivadas com gerador versionado `tools/generate_ui_derivatives.gd` (AK-106/092-parcial), filtro linear global com Kibble nearest (AK-107), overlay de seleção por slot (AK-041), caixa de narração 214–346 cabendo o bloco de 423 caracteres (AK-042, foto), WOOD_TEXT_DIM ≥4,5:1 (AK-115). live 46/46 + fotos |
| L5 — pendências | AK-104 (retratado), AK-108, AK-109, AK-144, AK-146, AK-185, AK-186 | PENDENTE | Polimento fino e acessibilidade — segundo bloco de UI |
| L6 — cenário/arena | AK-050, AK-051, AK-052, AK-053, AK-128, AK-151, AK-176, AK-177, AK-116 | PENDENTE | Inclui rampa invertida (confirmada por cálculo) e spawns |
| L7 — cutscene | AK-060, AK-061, AK-062, AK-063, AK-064, AK-147, AK-148, AK-149, AK-150, AK-152 | PENDENTE | Inclui materiais compartilhados e narração |
| L8 — áudio/acessibilidade | AK-080 → **CORRIGIDO (parcial)** (21/11/2026), AK-170, AK-171, AK-172, AK-173, AK-174, AK-175, AK-187 | PENDENTE | AK-080: buses **Music/SFX** criados por `GameSettings.ensure_audio_buses()` + volumes Master/Música/SFX configuráveis e persistidos; roteamento: tema do menu e música de região → Music, `SfxPlayer`/`EventSfx`/hover → SFX. **Parcial:** bus Ambience aguarda existir conteúdo de ambiência. Demais AKs de L8 pendentes |
| L9 — docs/limpeza | AK-200, AK-201, AK-202, AK-203, AK-197, AK-154, AK-190 (Defesa), AK-153 (KINGDOMS), AK-040-registry, AK-196 (status) | **CORRIGIDO** | Commit L9 (10/11/2026): README com comando real (validado: a execução do menu headless usa exatamente `godot --path .`), .gitignore com `__pycache__/` e sem a regra Godot 3 (export_presets.cfg versionável quando existir), ITEMS sem contradições de defesa, TECHNICAL_DESIGN framework CONFIRMED, TEST_PLAN com as 7 suítes, ACCESSIBILITY com o mapeamento G29/D6, KINGDOMS alinhado a N25, ASSET_REGISTRY com o nome real da fonte, OPENING_CUTSCENE com status real, GDD/ENEMIES/PRODUCT_DEFINITION sem defesa/OPENs vencidos | Tratados em 09/11: N6 duplicado, G5×G18, V3/P1/PR5 deprecados, O17 gamepad, SCOPE "1 sachê por reino", `house_intro.tres`, README de fontes, ADR-013, divergências D-series; demais itens de limpeza pendentes | **C12 (13/11/2026): re-verificado por grep — ITEMS tinha 1 ocorrência restante de 'defesa' (linha 115), corrigida; as 3 anteriores (O5) estavam corretas**
| L10 — desempenho | AK-072, AK-081, AK-180, AK-181 | PENDENTE | Só após profiler |
| Informativos | AK-113, AK-139, AK-140, AK-142, AK-143, AK-145, AK-132, AK-134, AK-135, AK-149, AK-150, AK-162, AK-163, AK-164 | TRIAGEM NOS LOTES | Não bloqueiam |
| Lote documental — sincronização (auditoria documental C-01..C-27) | 15/11/2026 | **CORRIGIDO/CONFERIDO** | Lotes A1–I (commits cd99d01..f0dc5af): PROJECT_RULES hierarquia+BLOCKED (A1); sachês N25/Q13 (B); economia/loja/Crunchies (C); combate Q2/Q1/Q5/Q10/Q9 + estimativa C-25 (D); sweep D15 + site neutro WS-000 (E); OPENs vencidos C-19/20/21/27 (F); ASSET_REGISTRY/THIRD_PARTY conferidos contra os arquivos de licença reais (G); docs novos CONTROLS/GLOSSARY/CAMPAIGN_BEATS/SAVE_SCHEMA (H); higiene DECISIONS/CHANGELOG/OPENING_CUTSCENE/TEST_PLAN/ENEMIES/ROADMAP (I). Novos PD-12..PD-29 em PENDING_DECISIONS.md. Trechos já corrigidos por rodadas anteriores registrados como REFUTADO/JÁ CORRIGIDO no relatório da tarefa |

Observações de cobertura: (1) o material de auditoria é composto apenas pelo arquivo consolidado abaixo — não existe `AUDITORIA_COMPLETA_ADVENTURE_KITTY.md` separado; (2) AK-104/AK-077 refutados não recebem correção; (3) AK-123 não será implementado (D13); (4) os WAV e `export_presets.cfg` seguem sem auditoria (apontado na Parte 1 §B).

---

## Parte 3 — Auditoria GLM com execução e evidência audiovisual (10/11/2026)

Segunda passada completa (estática + runtime + capturas + vídeos), após L0/L4/L1/D7/L2. Evidências em `build/captures/` (fotos em `live/` e `audit/`; vídeos `audit/video_tour.avi` 42,8 MB — fluxo inteiro com a validação 46/46 gravando; `audit/video_cutscene.avi` 37,9 MB — cutscene em velocidade real). Save real verificado md5-intacto antes/depois de toda a bateria.

### Novos achados

**AK-200 · MÉDIO · Confirmado · `README.md:29`** — instrução de execução aponta `scenes/main/prototype_arena.tscn`, cena que não existe mais (main scene = menu). Onboarding quebrado.

**AK-201 · BAIXO · Confirmado · `.gitignore`/`tools/asset_generation/`** — `__pycache__/` com `.pyc` gerado e não ignorado (`.gitignore` não lista `__pycache__`); `.gitignore:6` lista `export.cfg` (nome do Godot 3) e não `export_presets.cfg`.

**AK-202 · MÉDIO · Confirmado · `docs/ITEMS.md:91/96 × :82`** — a linha 82 afirma "sem armaduras e sem atributo de defesa (O5)", mas 91 ("Itens que influenciam defesa") e 96 ("Aumentos de vida, dano e defesa") ainda listam defesa. Autocontradição.

**AK-203 · MÉDIO · Confirmado · `docs/TECHNICAL_DESIGN.md:817`** — "Framework de testes | OPEN" contradiz ADR-007/PR8: o harness nativo existe e executa 7 suítes.

**AK-204 · MÉDIO · Confirmado (runtime + código) · `main_menu.gd`/`settings_menu.gd:71,78`** — abrir Configurações libera a cena do menu e "Voltar"/Continuar fazem `change_scene_to_file(MAIN_MENU)`: recarga completa (flash, perda de foco/estado). Mesma família do AK-145. Reproduzido: probe segurou referência do menu e recebeu "previously freed".

**AK-205 · BAIXO · Confirmado (código) · `summary_ui.gd` × D6 → SUPERADO (21/11/2026, G43)** — com o Resumo aberto a partir da Pausa, a ação `pause` (Esc/Start) fica inerte: o resumo só consome `ui_cancel`/`open_summary` e a arena está pausada. Com resumo aberto no gameplay, Start/Esc fecha corretamente (verificado em runtime). **G43 removeu o botão "Resumo" da pausa** (Retomar/Configurações/Salvar e Sair) — o fluxo de Resumo-sobre-a-pausa deixa de existir; o Resumo segue acessível via Tab no gameplay (AK-020 cobre os checks correspondentes). Checks removidos da live.

**AK-206 · ALTO (visual) · Confirmado (fotos 720p e 1366×768) · `settings_menu.gd:1,16-24`** — a raiz da cena é um `Control` **sem âncoras** (retângulo 0×0 na origem); o painel "centralizado" nas âncoras do retângulo zero cai no canto superior esquerdo: só uma borda com o botão Voltar cortado aparece, fundo cinza vazio. A tela nunca havia sido fotografada. **→ CORRIGIDO (10/11/2026):** raiz da cena com `anchors_preset = 15` (Full Rect) no `settings_menu.tscn` + foco inicial no HSlider. Probe em 1280×720, 1366×768 e 1920×1080: painel centrado no viewport real (centro_ok=true nos três, inclusive com canvas expandido 755×360), foco=HSlider, Esc retorna ao menu. Fotos `05_configuracoes_corrigida_*.png`. Regressão: unitários 3/3, flow, aceitação, headless 0 erros. **→ SUPERADO (21/11/2026, G44):** a tela foi REFEITA como réplica exata do `settings.html` do criador (cards, toggle, select, chips, páginas por dispositivo, sem madeira); o foco inicial migrou para a primeira aba (AK-023) e as fotos atuais estão em `build/captures/probe/`.

**Evidência positiva (D7)** — menu em 1366×768 preenche a tela sem barras (foto `01_menu_1366x768.png`), texto nítido em escala fracionária.

**AK-164 · Confirmado com dados** — 15 WAVs, todos mono/16-bit PCM: 9 SFX de combate a **22 050 Hz** (0,12–0,35 s) vs 6 cinemáticos a **44 100 Hz** (0,22–3,5 s) — divisão exatamente como apontado.

### Reconfirmações da Parte 1/2 (ainda em aberto, agora com linha)

AK-083/163 (`export_presets.cfg`, `.gitattributes` e ícone ausentes) · AK-100/101 (slots sobrepostos — foto com dados, L5 pendente) · Docs desatualizados: README:29, TEST_PLAN (nenhuma das 7 suítes citadas), ACCESSIBILITY:63 (mapeamento pré-D5/D6), KINGDOMS:24-25 (× N25), ASSET_REGISTRY:25 (nome de arquivo inexistente), OPENING_CUTSCENE:7 ("nada implementado"), GDD:210/618/1400/1454/1577 (atributo Defesa; sensibilidade H/V "implementada" — falso), ENEMIES:33, ROADMAP:80-83, CHANGELOG (entradas 2D), PRODUCT_DEFINITION:819/834/835 (OPENs já confirmados), TECHNICAL_DESIGN:817.

### Bateria executada nesta passada (todos verdes)

Unitários 3/3 · smoke_flow3d · aceitação (EXIT=0) · smoke_proto3d · cutscene (8 atos) · headless menu (0 SCRIPT ERROR) · live_validation **46/46** (duas execuções, uma delas gravando vídeo) · integridade do save real (md5) antes/depois.

### Triagem sugerida

AK-206 → L5 (junto com AK-100/103/105); AK-200/201/202/203 → L9 (docs/limpeza, junto com AK-153…159/190…197); AK-204/205 → L5/L2-followup (menus). Nenhum bloqueia L3 (combate), que continua sendo o próximo lote.

---

# Conteúdo arquivado — prompt de correção e auditoria original

# PROMPT DE CORREÇÃO — Adventure Kitty (para o GLM)

> Este arquivo é um prompt único e autocontido. Contém: (1) as regras de trabalho, (2) a ordem de correção, (3) as perguntas que dependem do criador, (4) especificações de correção detalhadas, (5) a auditoria completa (Parte 1, Parte 1.1 e Parte 2) como evidência.
> A auditoria foi feita **apenas por inspeção estática** do código, das cenas, da documentação, de 4 capturas de tela e de 10 sprites + 3 fontes enviados. **Nada foi executado no Godot.** Todo item marcado como "Provável" ou "Risco" precisa ser confirmado antes de ser corrigido (seção 5).

---

## 1. PAPEL E REGRAS

Você é um engenheiro sênior de Godot 4.7.2 / GDScript trabalhando no repositório **Adventure Kitty** (ação-aventura 3D em terceira pessoa, single-player, Windows 10 22H2+, orçamento R$ 0,00).

**Antes de qualquer alteração, leia nesta ordem:** `AGENTS.md`, `docs/PROJECT_RULES.md`, `docs/decisions/DECISIONS.md`, `docs/TECHNICAL_DESIGN.md`, `.agents/skills/adventure-kitty/SKILL.md`. As regras desses arquivos prevalecem sobre este prompt quando houver conflito; se houver conflito, **pare e relate**.

Regras obrigatórias:

1. **Não invente requisitos nem decisões de design.** Itens marcados **[DECISÃO DO CRIADOR]** (seção 4) exigem resposta antes de serem implementados. Faça todas essas perguntas **de uma vez, no início**, e trabalhe nos lotes que não dependem delas enquanto espera.
2. **Confirme antes de corrigir.** Cada item "Provável"/"Risco" tem um *como confirmar* (seção 5). Registre o resultado da confirmação. Se o problema não existir, **não altere o código** e informe.
3. **Não reescreva arquivos inteiros, não refatore fora do escopo do lote, não apague trabalho válido.** Mudanças mínimas e localizadas.
4. **Godot e UIDs:** nunca mova, renomeie ou apague arquivos de `assets/` (fontes, sprites, WAV) fora do editor/`ResourceSaver`; isso quebra `.import`/`.uid` e referências. Se precisar mover (ex.: fontes duplicadas), faça pelo editor do Godot ou preservando os `.import` e atualizando as referências, e valide com `godot --headless --path . --import`.
5. **Tipagem estática, sem números mágicos, valores de balanceamento só em `scripts/core/combat_defaults.gd`** (PROJECT_RULES 4.3/4.4).
6. **Git:** um commit por lote coerente (`fix:`, `test:`, `docs:`...). **Nunca fazer push.** Não reescrever histórico. Não commitar `.godot/`, `build/`, saves.
7. **Não declare que algo foi testado sem executar.** Se não puder executar, escreva qual teste, por quê e qual risco permanece (PROJECT_RULES 8).
8. **Cada correção de bug precisa de um teste que falharia antes e passa depois**, quando o sistema for testável headless. Se não for (visual), exija captura de tela via `tests/live_validation.tscn` (ou equivalente) e descreva o que verificar.
9. **Ao final de cada lote**, entregue o relatório do PROJECT_RULES §14 (alterações, arquivos, decisões, testes e resultados, problemas conhecidos, pendências, impacto em docs, hash do commit).

### Validação obrigatória (a cada lote)

```bash
godot --headless --path . --import
godot --headless --path . --script res://tests/run_tests.gd
godot --headless --path . --script res://tests/smoke_proto3d.gd
godot --headless --path . --quit-after 300        # procurar "SCRIPT ERROR" no log
# Estes 4 NÃO constam em AGENTS.md mas existem (ver AK-160) — rodar também:
godot --headless --path . res://tests/smoke_flow3d.tscn
godot --headless --path . res://tests/smoke_newgame_flow.tscn
godot --headless --path . --script res://tests/smoke_cutscene3d.gd
# Janela real + capturas (build/captures/live):
godot --path . res://tests/live_validation.tscn
```

> ATENÇÃO: antes de rodar qualquer smoke que mexe em save, **resolva AK-036** (os testes apagam/sobrescrevem `user://saves`). Até lá, faça backup manual de `user://saves/` ou rode com um perfil/usuário separado.

---

## 2. ORDEM DE CORREÇÃO (lotes)

| Lote | Conteúdo | IDs | Depende de |
|---|---|---|---|
| L0 | Higiene: testes não podem tocar saves reais; proveniência de assets | AK-036, AK-090, AK-091 | — |
| L1 | Tipografia e tema (Nunito/Cinzel) + HUD com tema | AK-040, AK-110, AK-111, AK-043 | — |
| L2 | Entrada: Tab duplicado, Esc na pausa, foco, gamepad | AK-020, AK-021, AK-022, AK-023, AK-024 | D5, D6 |
| L3 | Núcleo do combate: postura, estados, hitbox | AK-001, AK-002, AK-003, AK-004, AK-010, AK-008, AK-009, AK-120 | D1, D3, D4 |
| L4 | Persistência: escrita atômica, ponto único de serialização, validação | AK-030..AK-035, AK-137, AK-138, AK-133 | L0 |
| L5 | UI/geometria: tela de slots, menu, inventário, resumo, nine-patch | AK-100..AK-109, AK-041, AK-042, AK-044 | L1, D7, D8 |
| L6 | Cenário/arena | AK-050, AK-051, AK-052, AK-053, AK-128 | — |
| L7 | Cutscene | AK-060, AK-061, AK-063, AK-147, AK-148 | — |
| L8 | Áudio estrutural e acessibilidade | AK-080, AK-170, AK-185, AK-186 | — |
| L9 | Docs e limpeza | seção D da Parte 1 + AK-153..AK-159 + AK-073, AK-084, AK-092, AK-093 | decisões |
| L10 | Desempenho (só após medir) | AK-072, AK-081, AK-180 | profiler |

Dependências duras: **AK-001 antes de qualquer ajuste de valor de postura**; **L1 antes de revalidar a UI**; **ponto único de serialização (L4) antes de implementar descanso/autosave (G25/G30)**; **D7 (estratégia de resolução, ADR-013) antes de gastar tempo em offsets fixos de UI**.

---

## 3. (reservado)

---

## 4. PERGUNTAS QUE DEPENDEM DO CRIADOR — fazer todas no início

- **D1 [AK-001]** Um golpe que **acerta** (HIT) deve somar `posture_damage` à postura de quem recebe? Valores atuais (PROPOSED): espada 10, inimigo 15. Vale também para Neko recebendo golpe? (Hoje a postura de Neko só sobe por bloqueio/parry = 6 por evento; a quebra de postura de Neko é praticamente inalcançável.)
- **D2 [AK-005]** Ataque `parryable=false` mas bloqueável: durante a janela de parry (0,30 s) deve virar BLOCK (proposta) ou continuar HIT (hoje)?
- **D3 [AK-006]** Reabrir a janela de parry perfeito soltando/apertando `block` repetidamente deve ter cooldown ou custo de postura?
- **D4 [AK-010]** O "dano ×1,5 durante stagger" vale também para Neko (documentado, não implementado)?
- **D5 [AK-020]** Qual tecla nova para **trocar alvo** (Tab fica para o resumo, G29)? Sugestões: E não (interact); `Z`/`C`/roda do mouse.
- **D6 [AK-022]** Mapeamento de gamepad (O17 está OPEN): lock-on, trocar alvo, inventário, resumo, câmera (eixo direito), pausa (Start) e o conflito B=`block`=`ui_cancel`.
- **D7 [AK-082 / ADR-013]** Estratégia de resolução: manter viewport base 640×360 com `scale_mode=integer` (causa a geometria apertada) ou migrar para resolução nativa com `stretch_mode canvas_items` + `aspect expand` e fonte/tema escalados? Isso muda **todos** os offsets de UI.
- **D8 [AK-101]** Tela de slots: **3 slots lado a lado** (recomendado) ou empilhados compactos?
- **D9 [AK-070]** Os cenários dos reinos serão `.tscn` editáveis (recomendado) ou continuarão gerados por código?
- **D10 [AK-112]** O ícone `Kibble.png` desenha um pedaço de carne/bife; o GDD descreve "grãos de ração". Manter, trocar ou redesenhar?
- **D11 [AK-137/AK-033]** Comportamento ao encontrar slot corrompido: mostrar "Corrompido", oferecer cópia `.corrupt` e só permitir sobrescrever com confirmação forte?
- **D12 [AK-040]** "Título" em "Cinzel pra título": vale só para o logo ou também para cabeçalhos de telas (Pausa, Inventário, Resumo)? **Suposição atual: logo + cabeçalhos de tela em Cinzel; botões, diálogos, corpo e HUD em Nunito Sans.**
- **D13 [AK-123]** Pausar automaticamente ao perder o foco da janela?

---

## 5. CONFIRMAÇÕES PRÉVIAS (itens "Provável")

| ID | Como confirmar | Se confirmar → |
|---|---|---|
| AK-040 | `print(ResourceLoader.exists(UiTheme.FONT_MAIN))` e `print(theme.default_font)` num `_ready`. Capturas já sugerem fonte padrão (Open Sans SemiBold). | Corrigir caminho + `FontVariation` (AK-110) |
| AK-021 | Teste: abrir pausa, injetar `ui_cancel`, esperar `paused == false`. | `_unhandled_input` em `PauseMenu` |
| AK-022 | Conectar um controle: B abre a pausa? Start faz algo? | Mapear ação `pause`, revisar `block`/`ui_cancel` |
| AK-042 | Captura do bloco 6 (índice 6) da narração com `playback_speed=1`. | Caixa/fonte/paginação |
| AK-072 | Monitor ≥120 Hz: observar câmera/movimento; testar `physics/common/physics_interpolation`. | Ativar interpolação |
| AK-077 | `print(sfx.sounds.size())` no `_ready` do Player e do Enemy. | Reserializar o `.tscn` pelo editor |
| AK-137 | Forçar `NaN` em `player.global_position` e salvar; reler o slot. | Sanitizar na serialização |
| AK-151 | Captura da casa (Sabu/Neko de frente ou de costas?). | Girar os nós |

---

## 6. ESPECIFICAÇÕES DETALHADAS DE CORREÇÃO

### 6.1. Tipografia (L1) — decisão do criador: **Cinzel para título; Nunito Sans para diálogos e menus**

Estado medido (ver AK-040, AK-110, AK-111):
- `UiTheme.FONT_MAIN` aponta para `…/NunitoSans-VariableFont_wght.ttf`, que **não existe**; o arquivo real é `NunitoSans-VariableFont_YTLC,opsz,wdth,wght.ttf` (o `.import` correspondente existe com esse nome). `if ResourceLoader.exists(...)` falha **em silêncio** e o Godot usa a fonte padrão.
- A fonte variável Nunito Sans tem **`wght` default = 200 (ExtraLight)** (verificado no `fvar`). Carregá-la sem `FontVariation` renderiza finíssima. Eixos: `wght 200–1000`, `wdth 75–125`, `opsz 6–12`, `YTLC 440–540`.
- Cinzel (Variable, `wght 400–900`) e Nunito **não possuem o glifo `▼` (U+25BC)**; os demais caracteres usados (acentos, `—`, `·`, `×`) existem.
- Existem **duas cópias de Cinzel** (`assets/fontes/Cinzel/` e `assets/fontes/Cinzel,Nunito_Sans/Cinzel/`) e 6 pesos não referenciados.

O que fazer:
1. Padronizar uma única pasta sem vírgula (ex.: `assets/fontes/Cinzel/` e `assets/fontes/NunitoSans/`), **movendo pelo editor** e atualizando referências. Manter `OFL.txt` junto de cada família.
2. Em `UiTheme`: carregar o arquivo existente; criar um `FontVariation` com `base_font = <NunitoSans VF>` e `variation_opentype` ajustando `wght` (propor 500 para corpo/diálogo e 600 para botões; validar visualmente; a chave do dicionário é a tag OpenType — obter por `TextServerManager.get_primary_interface().name_to_tag("weight")`, e **confirmar a API na 4.7.2**). Se `load` retornar `null`, `push_warning` com o caminho (nunca falhar em silêncio).
3. `theme.default_font = <FontVariation Nunito>`; `make_title` continua em **Cinzel Bold** (estático). Botões, diálogos, resumo, descrições, HUD → Nunito.
4. **HUD sem tema (AK-043):** `CanvasLayer` não tem propriedade `theme`. Criar um `Control` raiz (full rect, `mouse_filter = IGNORE`) dentro do HUD e atribuir `theme = UiTheme.get_theme()`, ou aplicar `add_theme_font_override` nos labels. O contador de Kibble e a `MessageLabel` devem usar Nunito.
5. **`Label3D` ("!", "+N EXP", "▼")** usam a fonte padrão: atribuir `font` (Nunito Bold/Cinzel) e, para `▼`, **não depender de fallback do sistema**: usar um `Sprite3D`/quad com textura, ou incluir uma fonte de fallback que contenha o glifo.
6. `DialogueBox`: `NextHint` usa `▼` → trocar por um `TextureRect` simples ou outro glifo existente na fonte.
7. Critério: captura de pausa/diálogo/menu mostrando glifos de Nunito (terminais arredondados), títulos em Cinzel, e `print` confirmando `ResourceLoader.exists`.

### 6.2. Tela de seleção de slots (L5) — AK-100, AK-101, AK-105, AK-106

Medições a partir da captura (viewport virtual 640×360; janela 1280×720 = 2×):
- Cada painel de slot ocupa **≈104–106 px virtuais** de altura; 3 painéis + 2 separações de 12 = **≈342 px** dentro de um `VBox` ancorado com **300 px**. O `VBox` cresce para baixo a partir do topo (y≈30), terminando em ≈372 > 360: o **3º painel é cortado pela borda da tela**.
- O título "Jogos Salvos" (y 34–74) fica **atrás do 1º painel** (o painel é adicionado depois): invisível.
- O botão "Voltar" (y 296–336) cai **sobre o 3º painel**.
- O `SaveSlotsUi` (`CanvasLayer`, layer padrão 1) é filho de `_ui` (`CanvasLayer`, layer 1) do menu: **o menu principal (título, 5 botões, subtítulo, versão) é desenhado acima do overlay**; o `make_dim` (alpha 0,78) não escurece nada que está por cima e o menu **continua clicável** por cima da tela de slots.
- Os painéis são nine-patch de `Container1.png` (281×292) com margens 34/28/34/44 **em pixels da textura, desenhados 1:1 em pixels virtuais (2× na tela)**: cantos de 68 px na tela. Os botões já usam uma versão pré-reduzida (`menu_button_488.png`); o painel e os slots **não**.

Correção recomendada:
1. `slots_ui.layer = 10` (ou qualquer valor > layer do menu) **e** ocultar o `root` do menu enquanto a tela de slots estiver aberta (ou `process_mode`/`mouse_filter` para bloquear). Guardar contra abrir duas vezes (`_open_slots` com flag).
2. **Layout lado a lado** [D8]: título em y 24–56; linha com 3 `PanelContainer` de largura 188 e gap 12 (total 588, margem 26) em y 76–262; botão Voltar centralizado em y 292–332. Cada painel: cabeçalho, corpo com `autowrap` (3 linhas), botões na base. Limitar a altura do painel a ≤ 190.
3. Reduzir a madeira: gerar `container1_half.png` (≈141×146, margens ≈17/14/17/22) e `square_half.png` (≈76×80, margens ≈11/10/11/13), como já foi feito com `menu_button_488.png`; documentar a origem em `ASSET_REGISTRY.md` e salvar o script gerador em `tools/`. Isso devolve ~2× de área útil a todos os menus.
4. Resolver AK-106 (entalhe do topo) e AK-107 (filtro) — seção 6.5.
5. Botão "Carregar" em `Mode.MANAGE` deve ficar desabilitado quando o slot está vazio (AK-133). `ui_cancel` deve voltar (AK-023). Foco inicial no primeiro slot utilizável, não em "Voltar".
6. Validação: captura da tela em 1280×720 e 1920×1080: sem sobreposição, título visível, Voltar fora dos painéis, nada do menu principal visível/clicável por baixo.

### 6.3. Menu principal — AK-102

A coluna de botões (`offset_top=-236`, `offset_bottom=-28` → 208 px) precisa de **230 px** (5 × 38 + 4 × 10). O container cresce para baixo e **o botão "Sair" invade o rótulo de versão**. Correção: `offset_top = -262` (mantendo bottom -28) **ou** separação 6 e altura de botão menor. Validar por captura.

### 6.4. Inventário, Resumo, Pausa — AK-103, AK-105, AK-108, AK-109

- Painel do inventário: offsets ±190 = **380 px** num viewport de 360: título encosta no topo e o rodapé ("R / ESC: fechar…") é cortado. Conteúdo: título ≈34 + grade 3×(56+8)=184 + descrição 84 + dica 16 + separações 36 + margens ≈26 = 380. Alvo: **≤ 340**: slots 44 (grade ≈150), descrição 64, dica 14 → ≈318.
- Slots: `SquareMenuButton` (152×160) com margens 22/20/22/26 num slot de 56×56 → as margens somam mais que o tamanho (44 de 56 na horizontal): o centro desaparece e o entalhe do topo vira "dois botões". **Usar `Hotbar.png`** (137×148; slot **embutido/escuro**, ideal para casa de inventário; cor de preenchimento (161,78,63)) reduzida a ≈69×74 com margens ≈11, **ou** a versão `square_half`. Slot selecionado: um overlay por slot (corrige AK-041).
- Resumo e pausa: alturas fixas deixam espaço vazio sob o conteúdo; usar `custom_minimum_size` + `PanelContainer` sem offsets verticais fixos (ancorar centro e deixar o container dimensionar).
- Texto: "1 inimigos derrotados" → pluralização correta; "Progresso" repete "Inimigos derrotados": remover uma das linhas.
- Contraste: `UiTheme.WOOD_TEXT_DIM` (107,71,46) sobre a madeira (221,154,121) = **≈3,5:1** (< 4,5:1 para texto pequeno): escurecer para ≥ 4,5:1 (por exemplo ≈ (84,52,32) → ≈5,6:1). `WOOD_TEXT` (≈6,6:1) e `WOOD_TITLE` (≈4,7:1) estão ok.

### 6.5. Arte de UI (nine-patch) — AK-106, AK-107

- **Entalhe transparente no topo** de todos os sprites de madeira (medido por alpha): Container1 x≈71–108; MenuButton2 x≈45–76; SquareMenuButton x≈48–76; Hotbar x≈37–59; MenuButton (linhas 0–2, x≈181–1327). Em nine-patch o trecho central é **esticado**, então o entalhe vira um buraco na borda superior de **todo** painel/botão (visível nas capturas de pausa, resumo e inventário). Correção: **preencher o entalhe na arte** (cor do contorno (151,81,62)) nas versões usadas, ou mover as margens para que o entalhe caia dentro do canto. Preferir editar a arte e registrar a edição (ASSET_REGISTRY).
- **Filtro de textura:** `rendering/textures/canvas_textures/default_texture_filter=0` (nearest) para todo o 2D. A arte de UI é ilustrada/suave (não pixel art) → serrilhado nas bordas dos painéis (visível nas capturas). Usar filtro **linear** como padrão do projeto e **nearest apenas** no `Kibble.png` (pixel art; já há `texture_filter` no ícone da HUD).
- **Estilos misturados:** `Kibble.png` (pixel art 48×48), `Map.png` e `Setting menu.png` (papel bege plano/pixel) não casam com a madeira ilustrada. Decidir direção antes de integrar mapa/configurações (D10).

### 6.6. Postura e FSM do inimigo — AK-001, AK-002

Mudança mínima sugerida (a regra exata depende de D1):
- `CombatResolver.apply_outcome`, caso `HIT`: após o dano de vida, `defender.posture.add_damage(attack.posture_damage)` quando D1 = sim; **uma única vez**, no resolver.
- `Enemy3D.on_attack_parried(true)` e `_on_posture_broken`: definir **prioridade de estados**: `STAGGERED` não pode ser rebaixado para `FLINCHED`. Em `on_attack_parried`, se `posture.is_broken` (ou `state == STAGGERED`), não mudar de estado.
- `Enemy3D._process_flinched`: se `posture.is_broken` ao sair, ir para `STAGGERED` (não para `CHASE`) ou chamar `posture.reset(...)`.
- Testes novos: (a) HIT soma `posture_damage`; (b) sequência de parries perfeitos termina em `STAGGERED`, depois `posture.is_broken == false` após `STAGGER_DURATION_ENEMY`, e uma segunda quebra funciona; (c) HIT durante a janela ativa chama `hitbox.end_attack()` (AK-003).
- Ajustar `tests/unit/test_combat_rules.gd`: o teste "hit: postura do defensor não muda em hit comum" **codifica o comportamento atual** e precisa mudar com a decisão D1.

### 6.7. Persistência — AK-030..AK-035

- `SaveManager.save_slot`: escrever em `slot_N.json.tmp`; fechar; reler e validar (`JSON.parse_string` + campos); **só então** renomear sobre `slot_N.json` (manter `slot_N.json.bak`). Checar `FileAccess.get_open_error()` e o retorno de `store_string`.
- `slot_info`/`load_slot`: distinguir **vazio**, **corrompido** (copiar para `.corrupt`) e **versão futura**.
- Criar `Player3D.to_save_data()` / `load_save_data(dict)` como **ponto único**: validar tipos e faixas (`max_health` ≤ `PLAYER_MAX_HEALTH_MAX`, `pos` com 3 floats finitos, `kibble` ≥ 0), aplicar por métodos que **emitam sinais** (`health_changed`, `kibble_changed`) para a HUD refletir o estado. Persistir Kibble e `inventory.to_save_data()`.
- `SAVE_DIR` injetável (var com default `user://saves`, sobrescrita por argumento de linha de comando `--save-dir=`) e **todos** os testes usando `user://test_saves` (AK-036).
- Sanitizar `NaN`/`inf` antes de `JSON.stringify` (AK-137).

---

## 7. ANEXOS

Os anexos a seguir são a auditoria original, reproduzida integralmente, e os adendos. **IDs são estáveis.** Se um adendo contradiz a Parte 1, **vale o adendo** (ver "Erratas" na Parte 1.1).

---

# Auditoria do Adventure Kitty, Parte 1 de N

## 0. O que isto é e o que não é

Esta auditoria é **só inspeção estática** dos 182 arquivos que recebi. Não abri o Godot, não executei nenhum teste e não vi nenhuma imagem ou áudio (só os `.import`). Nenhum item abaixo foi reproduzido em runtime.

- **Confirmado:** o defeito é demonstrável lendo o código ou a configuração.
- **Provável:** depende de comportamento da engine ou de layout que inferi, e indico como confirmar.
- **Risco, Pendência, Oportunidade:** conforme a sua definição.

Não cito números de linha, só arquivo e função. A resposta é longa e foi dividida em partes: esta traz inventário, resumo, os achados com ficha completa, priorização, validação e o documento de continuidade (seção 11). A Parte 2 cobre a varredura fina arquivo a arquivo e os achados menores já anotados na seção 7.

---

## A. Resumo executivo

**Estado geral:** protótipo técnico bem organizado em documentação e disciplina de decisões. O núcleo de combate (`CombatResolver`, componentes e testes unitários) é limpo. O que está fora do núcleo, ou seja, estados que se sobrepõem, persistência, entrada, UI e higiene de testes, tem problemas reais que os testes atuais não pegam.

**Os problemas que mais pesam:**
1. A **postura inimiga praticamente não funciona em jogo real**. Ataques do jogador não causam dano de postura (AK-001), e a única via de quebra, o parry perfeito, deixa o inimigo com a postura travada para sempre (AK-002).
2. **Seus testes apagam os seus saves reais** (AK-036).
3. **Salvamento frágil e incompleto:** escrita não atômica, Kibble e inventário fora do save, corações da HUD errados após carregar (AK-030, 031, 032).
4. **Tab está mapeado em duas ações** e **Esc não fecha a pausa** (AK-020, 021).
5. **Nunito Sans provavelmente nunca carrega**: o caminho no `UiTheme` não bate com o arquivo importado (AK-040).

**Maturidade:** o critério que usei é "o que um jogador novo encontra em 30 minutos". Pela Roadmap, a Fase 1 (Core Prototype) está implementada, e a minha leitura do código reforça que o playtest manual do combate nunca foi feito, o que explica os achados do combate. O jogo está no meio da Fase 1, não na Fase 2: faltam cura, descanso, habilidades, tutorial e tela de morte, todos já confirmados como decisão (G16 a G30) e todos ainda não implementados.

---

## B. Cobertura e inventário

**Recebido:** 182 arquivos. Contagem por categoria (conferi pelos caminhos, margem de erro de 1 ou 2):

| Categoria | Qtde | Observação |
|---|---:|---|
| GDScript (`.gd`) | 40 | 8 de testes, 8 de UI, 9 de core, 9 de protótipo, 2 de diálogo, 2 de cinemática, 1 de save, 1 de mundo |
| `.uid` | 40 | 1 por `.gd`, consistente |
| Cenas `.tscn` | 12 | 2 são cenas de teste |
| Resources `.tres` | 3 | `intro_cutscene.tres` está órfão (AK-093) |
| `.import` | 43 | 15 WAV, 16 fontes, 10 sprites, 2 em `ui/generated` |
| Python (tools) | 5 | 3 são do pipeline 2D já aposentado |
| Config | 2 | `project.godot`, `.gitignore` |
| Documentação e licenças | 37 | 29 `.md` de docs, mais SKILL, READMEs e OFL |

**Diretórios e organização:**
- `scripts/core` (lógica de combate agnóstica de dimensão) está bem separado.
- `scripts/prototype3d`, `ui3d`, `cinematics3d` e `world` estão aceitáveis, mas o sufixo `3d` e o nome `prototype3d` já não descrevem mais o conteúdo: a arena e o jogador são o jogo.
- `assets/fontes/` tem **duas cópias de Cinzel** e uma pasta com vírgula no nome (`Cinzel,Nunito_Sans`), o que é frágil.
- `assets/ui/generated/` não tem script gerador nem registro.
- `tools/asset_generation/` mistura ferramentas vivas (os dois `generate_*sfx`) com mortas (sprites 2D, `png_io`, `derive_from_packs`).

**NÃO ANALISADO (nesta parte):**
- Conteúdo dos binários: PNG, WAV e TTF. (Os PNG e TTF foram analisados na Parte 1.1; os WAV continuam não analisados.)
- O `.godot/`, `export_presets.cfg`, o histórico Git e o bus layout de áudio (provavelmente inexistente).
- O comportamento visual de qualquer cena. Tudo que digo sobre layout é inferência geométrica.

**Testes executados:** nenhum.

---

## C. Achados com ficha completa

### C1. Combate

**AK-001 · ALTO · Confirmado · `scripts/core/combat_resolver.gd` (`apply_outcome`, caso `HIT`)**
- **Evidência:** o caso `HIT` só chama `take_damage`. `AttackData.posture_damage` não é lido em nenhum lugar do código recebido. O teste `test_combat_rules` ainda **codifica** isso: "hit: postura do defensor não muda em hit comum". `Enemy3D.receive_hit` multiplica `posture_damage * 0.5` no stagger, o que também não tem efeito.
- **Consequência:** a pressão ofensiva que o GDD 5.3 e o GAME_BALANCE descrevem não existe. O jogador só quebra a postura inimiga via parry perfeito. O mesmo vale para o dano de postura 15 do inimigo, que o balanceamento admite ser "mantido para referência".
- **Correção:** decidir a regra (você não definiu quanto uma espada tira de postura) e aplicá-la no resolver, num único lugar. Ajustar o teste que hoje afirma o contrário.
- **Validação:** teste unitário em que um HIT com `posture_damage` > 0 aumenta `current_posture`. No smoke, 8 acertos básicos quebram a postura de 80.

**AK-002 · ALTO · Confirmado · `enemy_3d.gd` (`on_attack_parried`) + `posture_component.gd` + `combat_resolver.gd`**
- **Evidência:** no parry perfeito, `apply_outcome` primeiro faz `attacker.posture.add_damage(20)`. Se isso atinge o máximo, `posture_broken` dispara e o inimigo vai para `STAGGERED`. Em seguida `on_attack_parried(true)` o joga em `FLINCHED`. De `FLINCHED` ele volta a `CHASE` e **nunca chama `posture.reset()`**, que só existe em `_process_staggered`. `is_broken` fica `true` para sempre: `add_damage` retorna cedo e `tick` não recupera.
- **Consequência:** com a postura máxima do inimigo em 80 e 20 por parry, o 4º parry perfeito seguido quebra exatamente. Como a AK-001 faz do parry a **única** fonte de postura, todo "quebrar postura" real cai nesse caminho: o inimigo perde o stagger punitivo e fica irrecuperável, e a barra fica cheia. *(Ver errata E3: com a recuperação entre parries, são ≈7 parries, não 4.)*
- **Correção:** o resolver (ou `on_attack_parried`) precisa respeitar `posture.is_broken` e não rebaixar `STAGGERED` para `FLINCHED`. Idealmente a FSM do inimigo precisa de uma regra de prioridade entre estados.
- **Validação:** teste que aplica 4 parries perfeitos e exige `state == STAGGERED`, depois `posture.is_broken == false` após `STAGGER_DURATION_ENEMY`, e um segundo ciclo de quebra funcionando.

**AK-003 · MÉDIO · Confirmado · `player_3d.gd` (`on_hit_taken`)**
- **Evidência:** `on_hit_taken` muda para `State.HIT` sem chamar `hitbox.end_attack()`. `_on_posture_broken` e `_on_died` chamam. Se Neko leva um golpe na janela ativa de 0,12 s, a hitbox fica ativa e `Hitbox3D._physics_process` segue testando overlaps.
- **Consequência:** hitbox-fantasma: qualquer inimigo que entre na zona à frente de Neko leva dano sem ataque, até o próximo `_start_attack`.
- **Correção:** encerrar a hitbox em toda saída de `ATTACKING` (idealmente em `_set_state`).
- **Validação:** teste que força `on_hit_taken` durante a janela ativa e exige `hitbox.is_active() == false`.

**AK-004 · MÉDIO · Confirmado · `player_3d.gd` e `enemy_3d.gd` (`_physics_process`)**
- **Evidência:** no ramo `state == DEAD` ambos dão `return` **antes** de `visual.tick(...)`. `_pose_dead` (jogador e inimigo) é código morto. Em `EnemyVisual3D` o ramo DEAD de `_update_bars` também nunca roda.
- **Consequência:** ninguém cai ao morrer, só fica cinza. As barras do cadáver ficam no último valor. O CHANGELOG ("desmoronamento na morte") descreve algo que não acontece.
- **Correção:** chamar o tick visual também em DEAD.
- **Validação:** captura de tela, ou assert de `root.rotation.x` < -1 meio segundo após a morte.

**AK-005 · MÉDIO · Risco · `combat_resolver.gd` (`resolve_attack`, ramo `PARRY_WINDOW`)**
- **Evidência:** dentro dos primeiros 0,30 s de defesa, um ataque `parryable = false` mas bloqueável vira `HIT` (e o teste afirma isso). Fora da janela o mesmo golpe seria `BLOCK`.
- **Consequência:** segurar defesa não protege contra ataques não parryáveis por 0,3 s, o que contradiz o próprio GDD 4.6 ("não bloqueáveis exigem esquiva"). Um ataque pesado marcado como não parryável vira mais letal que um não bloqueável.
- **Correção:** fazer o ramo cair em `BLOCK` quando não for parryável. Isso é decisão de design a confirmar com você.

**AK-006 · MÉDIO · Risco de design · `player_3d.gd` (`_start_parry_window`)**
- **Evidência:** soltar e apertar `block` reabre a janela perfeita de 0,15 s sem cooldown nem custo.
- **Consequência:** spam de botão dá parry perfeito estatisticamente. O seu pilar é "defesa passiva não pode dominar" e o G16 diz que segurar defesa recupera postura. Hoje o mashing é uma defesa quase gratuita, e o custo 6 só vale para o parry imperfeito.
- **Correção:** não é bug, mas defina um cooldown ou custo de postura para reabrir a janela. Playtest decide.

**AK-007 · MÉDIO · Risco · `enemy_3d.gd`, `arena_3d.gd` (`_on_player_died`)**
- **Evidência:** inimigos nunca perdem o alvo (só voltam a IDLE com distância < 0,001), não há leash nem reset. `Player3D.respawn` não dá invulnerabilidade. Os inimigos continuam perto do spawn.
- **Consequência:** morrer perto do spawn gera loop de morte. Não há i-frames pós-dano, então 3 inimigos encadeiam `HIT` (0,15 s cada) em stun-lock.
- **Correção:** invulnerabilidade curta no respawn, reposicionar ou resetar inimigos, e uma regra de perda de agro (a documentação diz que inimigos comuns reaparecem no descanso, que ainda não existe).

**AK-008 · BAIXO · Confirmado · `enemy_visual_3d.gd`**
- **Evidência:** `head.rotation` é setada em `_pose_flinch` e `_pose_stagger`, e nenhuma outra pose a reseta (o `PlayerVisual3D` tem `_reset_targets`; o do inimigo não). `_pose_idle`, `_pose_recover` e `_pose_attack` também não resetam pernas.
- **Consequência:** depois do primeiro stagger a cabeça do inimigo fica torta para sempre.

**AK-009 · BAIXO · Confirmado · `enemy_3d.gd` (`on_hit_taken`)**
- **Evidência:** o knockback é definido em `velocity`, mas `_process_chase`, `_process_windup` e os demais sobrescrevem `velocity.x/z` no tick seguinte.
- **Consequência:** `knockback_strength` não tem efeito prático no inimigo. O flash e a faísca funcionam, o empurrão não. *(Ver errata E4: o empurrão só sobrevive em FLINCHED/STAGGERED.)*

**AK-010 · MÉDIO · Divergência doc × código · `player_3d.gd` (`receive_hit`)**
- **Evidência:** o GAME_BALANCE e o CHANGELOG dizem "dano recebido ×1,5 durante stagger" (Neko e inimigo). Só o inimigo implementa (`STAGGER_DAMAGE_MULT`). Neko em `STAGGERED` recebe dano normal.
- **Classificação:** implementação divergente da documentação. Decida qual vale.

### C2. Entrada e controles

**AK-020 · ALTO · Confirmado · `project.godot` (`open_summary` e `switch_target`)**
- **Evidência:** as duas ações têm `keycode: 4194306` (Tab). O SKILL.md e o G29 mostram Tab como "resumo", e o ACCESSIBILITY lista Tab como "trocar alvo".
- **Consequência:** Tab abre o resumo (pausando) **e** troca o alvo no mesmo quadro, porque `Input.is_action_just_pressed` não é afetado por `set_input_as_handled`. Na prática a troca de alvo é inutilizável.
- **Correção:** escolher uma tecla nova para uma das duas (o G29 só definiu Tab para resumo). Atualizar ACCESSIBILITY e SKILL.
- **Validação:** com lock-on ativo e 2 inimigos, pressionar a tecla nova troca o alvo sem abrir resumo, e Tab abre resumo sem trocar.

**AK-021 · ALTO · Provável (alta confiança) · `arena_3d.gd` (`_unhandled_input`)**
- **Evidência:** o ramo `elif pause_menu.visible: pause_menu._resume()` está no `_unhandled_input` da arena. A pausa chama `get_tree().paused = true` e a arena é PAUSABLE. Nós pausáveis não recebem `_unhandled_input` com a árvore pausada. `PauseMenu` (ALWAYS) não tem handler próprio; `InventoryUi` e `SummaryUi` têm. O `live_validation` só testa **abrir** a pausa.
- **Consequência:** Esc abre a pausa, mas não fecha. Só o botão "Retomar" funciona.
- **Correção:** `_unhandled_input` em `PauseMenu` (como os outros dois já têm).
- **Validação:** teste que abre a pausa, injeta `ui_cancel` e exige `paused == false`.

**AK-022 · MÉDIO · Provável · `project.godot`, `arena_3d.gd`, `camera_rig.gd`**
- **Evidência:** `block` tem `JoypadButton 1` (B), que é também o default de `ui_cancel`. O código usa `ui_cancel` para pausar. A ação `pause` (Esc e Start) existe e **nunca é lida**. `CameraRig3D` só trata `InputEventMouseMotion`.
- **Consequência:** no controle, defender abre o menu de pausa, Start não faz nada e não há como girar a câmera.
- **Correção:** usar a ação `pause` no código, remover o conflito do B e adicionar eixos de câmera. O mapeamento de gamepad é OPEN (O17), então isso é decisão sua.

**AK-023 · MÉDIO · Confirmado · `pause_menu.gd`, `inventory_ui.gd`, `summary_ui.gd`, `save_slots_ui.gd`**
- **Evidência:** a pausa nunca chama `grab_focus`. `SummaryUi` chama `back.grab_focus()` em `_ready` enquanto está invisível (ineficaz). `SaveSlotsUi` foca "Voltar", então Enter na primeira interação cancela. `SaveSlotsUi` não trata `ui_cancel`.
- **Consequência:** menus sem foco inicial não são navegáveis por teclado ou controle, contra o UI_UX ("teclado e controles com navegação consistente").

**AK-024 · BAIXO · Confirmado · `project.godot` × docs**
- **Evidência:** G29 prevê Espaço (pular) e M (mapa); não existem as ações `jump` e `open_map`. `dodge` ainda tem L (legado). Comentários em `arena_3d.gd` e `inventory_ui.gd` falam "tecla I"; a tecla é R. O SKILL nomeia a ação `resumo`, o projeto usa `open_summary`.

### C3. Salvamento e persistência

**AK-030 · ALTO · Confirmado · `save_manager.gd` (`save_slot`)**
- **Evidência:** abre o arquivo do slot em `WRITE` (trunca) e escreve. Sem arquivo temporário, sem rename, sem backup, sem checagem do retorno de `store_string`, sem `get_open_error`.
- **Consequência:** queda de energia ou crash no meio da escrita deixa o slot vazio ou truncado. O TECHNICAL_DESIGN 13.3 diz "não sobrescrever um save válido sem garantir que a operação foi concluída". O código não garante.
- **Correção:** escrever em `slot_N.json.tmp`, validar relendo, renomear, manter `.bak`.
- **Validação:** teste que simula falha após o `tmp` e exige que o slot antigo continue legível.

**AK-031 · ALTO · Confirmado · `arena_3d.gd` (`collect_save_data`, `_apply_pending_load`)**
- **Evidência:** o save grava posição, vida atual e máxima, e XP. **Não grava Kibble**, não grava inventário (`Inventory.to_save_data` existe e nunca é chamado) e não grava inimigos derrotados. `enemies_defeated` é reiniciado em 0 e o próximo save sobrescreve o `progress` com "0 inimigos derrotados".
- **Consequência:** ao carregar, o Kibble volta a 0 (apesar de XP > 0, e Kibble = XP×2). O G30 lista dezenas de campos que o save deve conter, e a maioria ainda não existe.
- **Correção:** ampliar o payload com schema versionado e restaurar Kibble. O mundo (inimigos) é outra pendência.

**AK-032 · ALTO · Confirmado · `arena_3d.gd` (`_ready`) × `hud_3d.gd`**
- **Evidência:** `hud.setup(player)` roda antes de `_apply_pending_load()`. O load altera `health.max_health` e `current_health` diretamente, sem emitir `health_changed`. A HUD só reconstrói corações em `_on_health_changed`.
- **Consequência:** carregar um save com 12 de vida máxima mostra 5 corações até o próximo evento de vida. O contador de Kibble tem o mesmo problema.
- **Correção:** aplicar o load por métodos que emitam sinal, ou chamar a atualização da HUD depois do load.
- **Validação:** o `smoke_newgame_flow` já carrega um save de 12 e 8; adicionar assert sobre o número de filhos de `Hearts`.

**AK-033 · MÉDIO · Confirmado · `save_manager.gd` (`has_any_save`, `most_recent_slot`, `load_slot`)**
- **Evidência:** `has_any_save` usa `file_exists`; `load_slot` devolve `{}` silenciosamente para JSON inválido; `slot_info` trata isso como "Vazio".
- **Consequência:** (a) com todos os saves corrompidos, "Continuar" fica habilitado e não faz nada; (b) um slot corrompido aparece como vazio e **pode ser sobrescrito sem confirmação** em "Novo Jogo". Isso é "descartar silenciosamente" um save, exatamente o que o TEST_PLAN 3.5 proíbe.
- **Correção:** `slot_info` deve distinguir `corrompido`; copiar o arquivo ruim para `.corrupt` antes de qualquer sobrescrita.

**AK-034 · MÉDIO · Confirmado · `arena_3d.gd` (`_apply_pending_load`), `hud_3d.gd`**
- **Evidência:** `max_health` do save é aplicado sem teto (`PLAYER_MAX_HEALTH_MAX = 40` existe e nunca é usado). `pos` assume 3 elementos. `float()` aceita NaN e infinito.
- **Consequência:** um `max_health` de 1e9 faz `_on_health_changed` criar bilhões de `ColorRect` e travar o jogo. Um `pos` curto dá erro de índice.
- **Correção:** validar e clampar tudo na fronteira do `load_slot`.

**AK-035 · BAIXO · Confirmado · `arena_3d.gd` (`_apply_pending_load`)**
- **Evidência:** a posição é clampada em ±18 (a arena vai a ±27); `y = maxf(y, 0.4)`. O `CameraRig` já iniciou em `_ready` na posição padrão e depois faz lerp até a posição carregada.
- **Consequência:** saves em x ou z entre 18 e 27 são teletransportados, possivelmente para dentro de uma rocha ou árvore (elas são determinísticas, mas o clamp não as considera). A câmera dá uma "varrida" ao carregar.

**AK-036 · ALTO · Confirmado · `tests/smoke_flow3d.gd`, `smoke_newgame_flow.gd`, `live_validation.gd`**
- **Evidência:** `smoke_flow3d` chama `save_slot(2, ...)` e depois `delete_slot(2)`. `smoke_newgame_flow` e `live_validation` fazem `delete_slot` nos 3 slots. Tudo isso em `user://saves`, o **mesmo** diretório do jogo, porque `SAVE_DIR` é uma constante.
- **Consequência:** rodar a suíte apaga ou sobrescreve os saves do desenvolvedor. O PROJECT_RULES 12 diz "não apagar dados de save durante testes sem utilizar cópias de teste".
- **Correção:** tornar o diretório injetável (var com default, sobrescrita por argumento de linha de comando) e usar `user://test_saves`.
- **Validação:** criar um save real, rodar a suíte e conferir que ele permanece.

**AK-037 · BAIXO · Confirmado · `settings_menu.gd`, `game_settings.gd`**
- **Evidência:** cada `value_changed` do slider chama `save_settings()` (escrita em disco), e o retorno de `config.save` é ignorado. A sensibilidade aceita 0,2 a 3,0 em passos de 0,1.

**AK-038 · BAIXO · Confirmado · `save_manager.gd`, `player_3d.gd`**
- **Evidência:** `int(seconds) / 60` é divisão inteira (aviso do GDScript); o mesmo em `_format_playtime`. `_apply_kibble_death_penalty` usa o literal `0.95` enquanto `CombatDefaults.KIBBLE_LOSS_ON_DEATH` existe sem uso. O Kibble fica fracionário (a HUD trunca com `int()`).

### C4. UI e tipografia

**AK-040 · ALTO · Provável (alta confiança) · `ui_theme.gd` (`FONT_MAIN`)**
- **Evidência:** `FONT_MAIN` aponta para `.../NunitoSans-VariableFont_wght.ttf`. O arquivo importado, e o descrito no README da fonte, se chama `NunitoSans-VariableFont_YTLC,opsz,wdth,wght.ttf`. Não há `.import` para o nome curto (todas as outras 15 fontes têm). O mesmo nome curto aparece no ASSET_REGISTRY.
- **Consequência:** `ResourceLoader.exists` retorna falso, o fallback silencioso (`if ResourceLoader.exists`) ignora o erro e **todos os textos usam a fonte padrão do Godot**. O CHANGELOG afirma que Nunito está integrada.
- **Confirmar:** abrir o projeto e ver se o arquivo com o nome curto existe. Se não, corrigir o caminho.
- **Correção:** `push_warning` quando o caminho falhar, para não repetir a falha silenciosa.

**AK-041 · MÉDIO · Confirmado · `inventory_ui.gd` (`_ready`, `_refresh`)**
- **Evidência:** `selected_overlay` é criado só quando `i == 0`, mas `slot.set_meta("selected", selected_overlay)` roda em todos os slots, guardando o **mesmo nó** (filho do slot 0). Em `_refresh`, `overlay.visible = i == _selected` é reatribuído 12 vezes; vale a última (i = 11).
- **Consequência:** o indicador de seleção só aparece se o slot 11 estiver selecionado, e aparece sobre o slot 0. A seleção fica sem feedback visual.
- **Correção:** um overlay por slot, ou um único reposicionado.

**AK-042 · MÉDIO · Provável · `opening_cutscene_3d.tscn` (`Backing`), `narrator_bar.gd`**
- **Evidência:** o `Backing` mede 440×58 (y 288 a 346 de 360). O texto usa fonte 13, largura útil ~404. Os blocos de narração têm até ~420 caracteres (o do índice 6), o que dá 6 a 7 linhas (~100 px) numa caixa de ~46 px úteis. `ColorRect` não recorta, e o `MarginContainer` cresce para baixo.
- **Consequência:** o texto vaza da caixa e sai da tela (bottom do Backing = 346, tela = 360). A cutscene inteira é narração, então é a primeira impressão do jogo.
- **Confirmar:** captura de tela do bloco mais longo.
- **Correção:** caixa maior, fonte menor ou paginação do bloco.

**AK-043 · MÉDIO · Confirmado · `hud_3d.gd`, `ui_theme.gd`, `enemy_3d.tscn`**
- **Evidência:** a HUD não recebe `UiTheme`, então Kibble e mensagens usam a fonte padrão. O tema define só Button, Label, LineEdit e PanelContainer: **CheckBox e HSlider ficam sem estilo** (a opção "Inverter eixo Y" cai com cor clara sobre madeira clara). `Label3D` ("!", "+500 EXP", "▼") usa fonte padrão.
- **Consequência:** tipografia inconsistente entre telas. Contraste baixo no CheckBox (Provável, depende da cor da madeira).

**AK-044 · MÉDIO · Risco, não verificado visualmente · `save_slots_ui.gd`, `main_menu.gd`**
- **Evidência:** layouts com offsets fixos num viewport de 640×360. Cada painel de slot tem `custom_minimum_size 86`, mas o conteúdo (cabeçalho, 2 linhas, linha de botões nine-patch com margens de 6 e 10) provavelmente passa disso. 3 painéis + separação ficam perto ou acima dos 300 px do `VBox`. A coluna de 5 botões do menu tem 208 px para botões de ~41 px.
- **Consequência:** possível sobreposição com título ou botão Voltar. **Não confirmado**; exige captura. *(Confirmado na Parte 1.1: AK-100, AK-101, AK-102.)*

**AK-045 · BAIXO · Confirmado**
- "Menu Principal" na pausa sai **sem salvar e sem confirmação** (`pause_menu.gd`).
- Não existe tela de morte, só a mensagem "Neko caiu...".
- A HUD não mostra XP nem nível.
- As barras 3D dos inimigos encolhem pelo centro, porque o `QuadMesh` é centrado e a escala é em X (`enemy_visual_3d.gd`).
- Qualquer botão do mouse avança o diálogo, inclusive a roda (`dialogue_box.gd`: `InputEventMouseButton.is_pressed()`).

### C5. Cenário e arena

**AK-050 · MÉDIO · Provável (cálculo) · `arena_3d.gd` (`_build_ambience`, rampa)**
- **Evidência:** `ramp.rotation.x = -0.26`. Pela matriz de rotação em X (y' = y·cosθ − z·sinθ, com θ negativo), o extremo +Z sobe e o extremo -Z desce. O platô está em -Z (z de -17,5 a -8,5) a 1,4 m de altura. Resultado: a rampa é mais alta no lado do spawn (~1,4 m em z ≈ -3,6) e termina no nível do chão junto ao platô. Está invertida.
- **Consequência:** o lado da rampa voltado para o spawn é uma parede de ~1,4 m e o platô fica inalcançável (não há pulo, G32 não implementado).
- **Confirmar:** vista lateral da arena. Se for o caso, trocar o sinal da rotação.

**AK-051 · BAIXO · Provável · `arena_3d.gd`**
- **Evidência:** as "muretas" são `BoxMesh 9×1,2×0,5` em `(-13 ± 4,75, 0,6, -17,25)`: o eixo longo fica em X e elas ficam deslocadas lateralmente, não ao longo das laterais do platô. Parte cobre x de -22,25 a -3,75, fora do platô, e o topo (y = 1,2) fica **abaixo** do topo do platô (1,4), ficando enterrado na parte que o toca. O resultado parece uma barricada solta.

**AK-052 · BAIXO · Confirmado · `arena_3d.gd`**
- **Evidência:** as rochas escalam o `MeshInstance3D` (0,8 a 1,6×) mas o `StaticBody3D` e o `CylinderShape3D` não escalam. Colisão e malha divergem, e rochas grandes têm malha que o jogador atravessa.
- `occupied` não inclui Torii, lanternas nem o inimigo C (0,-10): rochas e árvores podem cair sobre eles. Há um `Vector2(200,200)` sentinela sem explicação.

**AK-053 · BAIXO · Provável · `player_3d.tscn`, `enemy_3d.tscn`, `main_menu.gd`, `house.gd`**
- **Evidência:** colisor da cápsula em y = 0,75 com altura 1,2 tem base em 0,15. A base do mesh das pernas está em ~0,08. Com o corpo apoiado no chão, o pé fica ~7 cm abaixo do piso (similar no inimigo).
- Neko tem **quatro representações diferentes** (cápsulas de raios 0,32, 0,26, 0,24, e a do jogador com pernas e cauda), todas ~1,5 m. O G14 diz 1,80 m e o ART_BIBLE inclui "escala 1,80 m". Colisor de 1,2 m e hurtbox de 1,3 m não cobrem a cabeça (~1,55 m).

### C6. Cutscene

**AK-060 · MÉDIO · Confirmado · `opening_cutscene_3d.gd` (`_mat`, CENAS 3, 4 e 5)**
- **Evidência:** `_mat(key, ...)` cacheia por chave, e vários tweens animam o alfa do material **compartilhado**.
  - `ash` (cinzas dos anciões): o 1º ancião desvanece o material para alfa 0 e ele nunca é restaurado. As cinzas dos anciões 2 a 10 nascem invisíveis.
  - `fire` (brasas) e `war_flash` (clarão da guerra) são criados com alfa 1,0, então `TRANSPARENCY_ALPHA` não é ativado e o tween do alfa não tem efeito visual. As brasas ficam paradas para sempre e a esfera do clarão (escalada para 4×) permanece visível durante a CENA 4.
- **Correção:** um material por instância (ou `duplicate()`), com transparência ligada desde a criação.

**AK-061 · MÉDIO · Confirmado · `opening_cutscene_3d.gd` (`_play`)**
- **Evidência:** um único `AudioStreamPlayer` (`_sfx`): cada `_play` corta o som anterior. O drone de 3,5 s é cortado pelo `whoosh`, os chimes cortam uns aos outros, e o `thud` corta o drone da CENA 6.
- **Consequência:** a trilha ambiente prometida no roteiro (drone sob a cena) não existe de fato.

**AK-062 · BAIXO · Confirmado**
- `opening_cutscene_3d.tscn` define `narration = ExtResource("3")`, mas o script não tem `@export var narration` (usa `load()` em `_ready`). A propriedade é ignorada, e o `.tres` fica referenciado duas vezes.
- O comentário do script diz "transição para a arena", mas `NEXT_SCENE` é a casa.
- `_run()` tem ~330 linhas em uma função.

**AK-063 · MÉDIO · Confirmado · `opening_cutscene_3d.gd`, `narrator_bar.gd` × ACCESSIBILITY**
- **Evidência:** shake de câmera (`_shake` até 0,08 aplicado a `h_offset/v_offset` aleatório a cada frame) e `flash_white` (alfa 0,9) sem opção de redução. O ACCESSIBILITY 6.2 exige que efeitos novos "devem prever opção de redução".

**AK-064 · BAIXO · Confirmado**
- Todos os 8 atos são construídos na inicialização (centenas de meshes). Tweens com `set_loops()` (vapor, pipa, borboleta) rodam infinitamente mesmo com o ato oculto.

### C7. Arquitetura e código

**AK-070 · MÉDIO · Confirmado · vários**
- `opening_cutscene_3d._run` (~330 linhas), `arena_3d._build_ambience` (~170), `house._build_*`, `main_menu._build_backdrop`. Cenas inteiras são construídas por código, e `_mat`/`_box` estão duplicados em 3 scripts.
- O PROJECT_RULES 4.1 e 4.3 pedem para evitar funções e scripts gigantes, e o TECHNICAL_DESIGN 5 pede cenas reutilizáveis.
- **Consequência futura:** o level design dos 10 reinos não pode ser feito assim, e o editor do Godot não vê nada do que está nesses scripts. **Antes de fazer conteúdo, decida se o cenário vai ser `.tscn` ou código.**

**AK-071 · BAIXO · Confirmado**
- `arena_3d.gd` declara `hud: CanvasLayer` e chama `hud.setup()` e `hud.show_message()`, um acesso dinâmico (aviso UNSAFE). `hud_3d.gd` não tem `class_name`.
- `inventory_ui.gd` chama `UiTheme._slot_wood()` e `_wood_texture()`, métodos "privados" de outra classe.
- `Enemy3D` e `LockOnComponent` chamam `is_lockable()` em variáveis tipadas `Node3D`.

**AK-072 · MÉDIO · Risco · `project.godot`, `camera_rig.gd`**
- **Evidência:** a câmera e o jogador se movem em `_physics_process` (60 Hz por padrão). O `project.godot` não habilita `physics/common/physics_interpolation`.
- **Consequência esperada:** em monitores de 120/144 Hz, movimento e câmera a 60 Hz parecem engasgados. É hipótese; confirmar num monitor de alta taxa.
- **Correção:** ativar a interpolação de física da engine, ou mover o follow da câmera para `_process`.

**AK-073 · BAIXO · Confirmado**
- Constantes mortas em `CombatDefaults`: `CAMERA_DISTANCE`, `DODGE_IFRAME_GRACE`, `KIBBLE_LOSS_ON_DEATH`, `PLAYER_MAX_HEALTH_MAX`, `PLAYER_ATTACK_OFFSET_3D`, `ENEMY_ATTACK_OFFSET_3D`.
- Valores de balanceamento ou geometria fora dele: `spring_length 4.5` e posição das hitboxes no `.tscn`, `8.0` de amortecimento duplicado em 2 scripts, `0.95`, clamps ±18, `BAR_MAX_WIDTH`.

**AK-074 · MÉDIO · Confirmado · `health_component.gd`, `player_3d.gd` (`grant_heart`)**
- `increase_max` não tem teto. O O5 fixa o máximo em 20 corações, e `grant_heart` pode ultrapassar.

**AK-075 · BAIXO · Confirmado · `inventory.gd`**
- `add_item` e `remove_item` aceitam `count <= 0`. `load_save_data` recria itens só com id e quantidade (nome vira `id.capitalize()`, descrição vazia, cor cinza). Não há teste de ida e volta.

**AK-076 · BAIXO · Confirmado · `arena_3d.gd` (`_on_player_died`)**
- Faz `await` de 1,5 s e depois acessa `player`. Se a cena for trocada nesse intervalo (a pausa permite), o runtime relata "função retomada depois que a instância foi liberada".

**AK-077 · Risco · `player_3d.tscn`, `enemy_3d.tscn`**
- `sounds` é `Dictionary[StringName, AudioStream]` tipado, mas o `.tscn` grava um dicionário literal sem tipo. Não confirmei se a engine converte na carga. Verifique com um `print(sfx.sounds.size())` na `_ready`; se for 0, os SFX do jogador estão mudos.

### C8. Configuração, áudio e desempenho

**AK-080 · MÉDIO · Confirmado → CORRIGIDO (parcial, 21/11/2026)**
- Não há bus layout. `SfxPlayer` e a cutscene tocam no Master. `GameSettings` só tem câmera. As opções de volume (Master, Music, SFX, Ambience) que o ACCESSIBILITY e o AUDIO_BIBLE exigem não existem, e a arquitetura atual (um `AudioStreamPlayer` novo por SFX, sem pool) não tem onde pendurá-las.
- **Resolução (parcial):** buses **Music/SFX** criados por `GameSettings.ensure_audio_buses()` (idempotente, sobrevive a iniciar direto na arena); volumes Master/Música/SFX no `settings.cfg` com sliders 0–100% na aba Áudio; tema do menu e `RegionMusic` no bus Music; `SfxPlayer`/`EventSfx`/hover do menu no bus SFX. O passe-baixa do bus Music serve o abafamento da pausa (G43). **Restante:** bus Ambience aguarda haver conteúdo de ambiência; cutscene ainda no Master.

**AK-081 · BAIXO · Oportunidade**
- Sem MSAA/FXAA no `project.godot`, sem glow (os materiais emissivos de claw, lanternas e janelas ficam chapados), sem ajuste de distância de sombra (padrão 100 m para uma arena de 55 m). `CombatFx3D` cria mesh e material novos por partícula (até 12 por burst); `PlayerVisual._blend_all` aloca um array por frame. São hipóteses de custo; só vale agir depois de um profiler.

**AK-082 · MÉDIO · Conhecido (ADR-013)**
- `stretch mode canvas_items`, `scale_mode integer`, viewport 640×360. Em resoluções não múltiplas (1366×768, ultrawide) isso gera barras pretas. A UI inteira foi dimensionada em 640×360 (fontes de 10 a 16 px), então ela precisa ser **revalidada junto** com a mudança para a resolução nativa.

**AK-083 · BAIXO**
- Sem `application/config/icon`. `.gitignore` lista `export.cfg` (nome de Godot 3) e não `export_presets.cfg`. Não há `.gitattributes` (quebras de linha CRLF/LF no Windows; os `.gd` e `.uid` são sensíveis).

**AK-084 · BAIXO · Confirmado**
- Sprites importados e exportados sem uso: `MenuButton.png` (1510 px, só o redimensionado é usado), `Hotbar`, `Map`, `RoundMenuButton`, `Setting menu`. Fontes duplicadas e não usadas (Cinzel em duas pastas, 6 pesos não referenciados, Nunito Italic). O Godot exporta tudo isso por padrão.

### C9. Licenças e proveniência

**AK-090 · ALTO (risco comercial) · Confirmado como lacuna de registro**
- **Evidência:** o ASSET_REGISTRY 2.0.1 registra os sprites de UI como "fornecidos pelo criador" **sem autor nem licença**. O THIRD_PARTY_LICENSES 4.1 lista packs de UI "avaliados, não utilizados" e sem licença. Se a madeira vier de um deles, a regra do próprio projeto ("proveniência desconhecida não entra") foi violada. Além disso, `derive_from_packs.py` lê packs de dentro de `assets/`, e o `.gitignore` não os exclui.
- **O histórico Git (antes do commit `47961bc`) contém derivados de packs "não redistribuíveis".** Se o repositório for ou virar público, o histórico expõe isso.
- **Ação:** identificar a origem e a licença de cada PNG de UI e de cada ex-derivado, e rodar `git ls-files` e `git log --stat` procurando `Cute_Fantasy`.

**AK-091 · MÉDIO**
- As licenças OFL estão **na pasta de assets**, mas o Godot não exporta `.txt` por padrão. Sem filtro de exportação, a build não leva a licença, e a OFL exige isso (e o MIT da Godot também).
- O THIRD_PARTY diz "© 2011–2023 Natanael Gama" para a Cinzel; o `OFL.txt` dentro da pasta diz "2020 The Cinzel Project Authors". Duas seções numeradas 4.1.
- Não existe tela de créditos (prevista no UI_UX).

**AK-092 / AK-093 · BAIXO**
- `assets/ui/generated/menu_button_*.png` não têm script gerador, nem registro.
- Órfãos e mortos: `data/dialogue/intro_cutscene.tres` (texto fala da "vila", removida), `generate_sprites.py`, `png_io.py`, `derive_from_packs.py`, `TEX_MENU_BUTTON_SRC`, `ENEMY_*` etc. Os `.uid` e `.import` correspondentes a tudo isso também.

---

## D. Documentação × implementação

| Item | Classificação |
|---|---|
| README manda executar `scenes/main/prototype_arena.tscn`, que não existe mais | Documentação desatualizada |
| AGENTS.md proíbe cura e traversal ("O27"), mas G18 e G32 os confirmam | Contradição entre documentos |
| SCOPE 6.3 e §9 ("1 sachê por reino"), PRODUCT_DEFINITION 6.4 e GDD 12.2 × N25 (Skalheim tem 2) | Contradição entre documentos |
| KINGDOMS §2: a tabela diz "Reinos com dois sachês: Não existem" e "dois sachês no reino final" na mesma tabela | Contradição interna |
| GDD 6.2: depois de G18 CONFIRMED, ainda lista "Alternativas A/B/C … nenhuma aprovada" | Contradição interna |
| GDD 4.2/7.3 e ITEMS 4 listam "Defesa" como atributo; O5 elimina defesa | Documentação desatualizada |
| PRODUCT_DEFINITION §16 lista como OPEN itens já CONFIRMED (cura, fast travel, % de Kibble, regras de postura) | Documentação desatualizada |
| ACCESSIBILITY §5 (K, L, Tab trocar alvo) × G29 | Documentação desatualizada |
| ART_BIBLE e PRODUCT_DEFINITION mantêm Eastward e o estilo como OPEN; G31 já decidiu | Documentação desatualizada |
| GAME_BALANCE "esquiva ~90 px" (unidade 2D) | Documentação desatualizada |
| TEST_PLAN (8 verificações; não cita `smoke_flow3d`, `smoke_newgame_flow`, `smoke_cutscene3d`, `live_validation`) | Documentação desatualizada |
| ROADMAP Fase 0 "Ambiente" com caixas desmarcadas que já foram feitas | Documentação desatualizada |
| TECHNICAL_DESIGN §4 não lista `ui3d`, `cinematics3d`, `world` | Documentação desatualizada |
| CHANGELOG: "cena principal é a cutscene" (é o menu); entradas fora de ordem; "Registered:" em inglês | Documentação desatualizada |
| OPENING_CUTSCENE.md ("nada implementado") × implementação existente | Documentação desatualizada |
| `assets/ui/fonts/README.md` promete que o `UiTheme` carrega `main.ttf`/`title.ttf`; o código não faz isso | Implementação divergente |
| Cabeçalhos "Última atualização" de GDD, DECISIONS e outros não acompanham o conteúdo (07/11) | Informação insuficiente |
| `house_intro.tres`: "Os dez reinos guardam sachês místicos" × N25 | Decisão ainda não definida (texto provisório) |

**Pendências confirmadas por decisão e não implementadas** (não são bugs, mas o jogo ainda não as tem): G16 (50% de redução por abate, defesa segurada recupera), G17 (cair de joelhos), G18 (cura), G22 a G24 (níveis e árvore), G25 a G28 (descanso, fast travel, mapa), G30 (autosave, campos do save), G32 (pular, escalar, nadar), G15 (sensibilidade H/V separada), G11 (tutorial no 3D), tela de morte, loja, missões.

---

## E. Problemas com causa raiz comum

1. **Postura como feature incompleta** (AK-001, 002, 003, 004, 009, 010): o resolver aplica só parte das regras e a FSM de cada entidade não tem política de prioridade entre estados (stagger × flinch × hit). Corrigir a política antes de mexer em valores, ou o balanceamento vai ser calibrado em cima de um comportamento errado.
2. **Save como "foto parcial"** (AK-031, 032, 033, 034, 035): o save lê e escreve campos soltos, e o load escreve direto em componentes sem passar pelos sinais. Falta um ponto único de serialização (`Player3D.to_save_data` / `load_save_data`) que emita os sinais e valide.
3. **Entrada sem governança** (AK-020, 021, 022, 024 mais docs): ações duplicadas, ações mortas, defaults da engine (`ui_cancel`) misturados com ações próprias, e `paused + _unhandled_input` espalhado. Uma tabela única de ações (nome, teclas, quem consome, em que estado) resolve a classe toda.
4. **Caminhos e materiais por string sem validação** (AK-040, 060, 062, 077, 093): falhas silenciosas por design (fallback mudo, propriedade ignorada, dicionário sem tipo, material cacheado por chave).
5. **Testes que não protegem o que importa** (AK-036 mais lacunas): os smokes passam, mas nenhum cobre carregar → HUD, Esc na pausa, quebra de postura via parry, nem round-trip do save.

---

## F. Ordem recomendada

1. **Higiene antes de tudo:** AK-036 (testes vs saves reais) e, em paralelo, AK-090 (proveniência). São rápidos e evitam perdas irreversíveis.
2. **Núcleo do combate:** AK-001 e AK-002 juntos, depois AK-003, AK-004, AK-010. Decisões suas necessárias: quanto de postura um golpe tira (AK-001), AK-005, AK-006.
3. **Persistência:** AK-030, depois 031/032 (um único ponto de serialização), depois 033, 034, 035.
4. **Entrada:** AK-020, 021, 022, 023, 024.
5. **UI e tipografia:** AK-040 (primeiro, afeta todo o resto), AK-041, 042, 043, 044.
6. **Cenário:** AK-050, 051, 052, 053 (e decidir AK-070 antes de produzir os reinos).
7. **Cutscene:** AK-060, 061, 063.
8. **Áudio e acessibilidade estrutural:** AK-080 (buses) antes de ter mais SFX.
9. **Docs e limpeza:** seção D, AK-073, AK-084, AK-092, AK-093.
10. **Desempenho:** AK-072 e AK-081 só depois de medir.

**Dependências:** AK-001 antes de balancear qualquer valor de postura. AK-040 antes de revalidar a UI para ADR-013 (AK-082). AK-080 antes de implementar as opções de áudio. O ponto único de serialização (item 3) antes de G25 e G30, senão você replica o problema.

---

## G. Plano de validação

| Grupo | Como validar | Risco de regressão |
|---|---|---|
| Combate | Novos testes unitários: HIT adiciona postura; 4 parries perfeitos terminam em `STAGGERED` e o segundo ciclo de quebra funciona; `on_hit_taken` desativa a hitbox. Depois o `smoke_proto3d` completo e playtest do checklist TEST_PLAN §4 | Parry, bloqueio, chefes futuros, `test_combat_rules` (um teste atual precisa mudar) |
| Save | Round-trip com Kibble e vida 12; save truncado; save com `max_health` absurdo; queda simulada no `.tmp`; carregar e conferir a HUD | Menu, Continuar, SaveSlotsUi |
| Entrada | Teste injetando Tab, Esc e B (joypad) em jogo e em pausa | Inventário, resumo, diálogo, cutscene |
| UI | Capturas (o seu `live_validation` já gera) dos blocos mais longos da narração, tela de slots e inventário com seleção; `print` se `FONT_MAIN` existe | Todos os menus, por causa do tema |
| Cenário | Capturas laterais da arena; teste de navegação subindo ao platô | Posição de spawn e saves |
| Higiene | Criar um save real, rodar a suíte inteira, conferir que ele permanece | — |

---

## H. Respostas objetivas

1. **Tecnicamente saudável?** O núcleo é, o entorno ainda não. A base é organizada, mas há defeitos que seus testes não cobrem.
2. **Cinco maiores problemas:** AK-001 e 002 (postura), AK-036 (testes apagam saves), AK-031/032 (save incompleto e HUD errada), AK-020/021 (Tab e Esc), AK-040 (fonte).
3. **Sistemas que mais precisam de atenção:** resolução e estados do combate, persistência, entrada e menus.
4. **Preparado para receber conteúdo?** Não ainda. Cenário em código e save parcial vão custar caro quando houver 10 reinos.
5. **Resolver antes de continuar?** Sim: a política de estados e a postura (AK-001/002), o ponto único de serialização, e a decisão de como o cenário é construído (AK-070).
6. **O que mais prejudica a qualidade percebida:** texto da cutscene vazando da caixa (provável), fonte padrão (provável), morte sem animação, seleção do inventário sem feedback, ausência de tutorial e feedback de postura inimiga que nunca quebra direito.
7. **Maior retorno por esforço:** corrigir o caminho da fonte, o overlay do inventário, o Tab duplicado, o handler do Esc na pausa, o `end_attack` ao ser atingido, e chamar `visual.tick` em DEAD. Cada um é de poucas linhas.
8. **Verificaria de novo:** os itens "Provável" depois de confirmados, as capturas de UI, o comportamento do gamepad, o desempenho em monitor de alta taxa, e os binários (sprites e áudio), que não pude abrir.

**Pontos que você pode ter esquecido:** gamepad nunca foi testado (hoje é inutilizável), as licenças OFL e MIT precisam ir na build, o `.gitattributes`, e que os docs de decisão (N25 e G-series) estão à frente dos documentos de produto.

---

## 11. Documento de continuidade (da Parte 1)

**IDs usados:** AK-001 a AK-010, AK-020 a AK-024, AK-030 a AK-038, AK-040 a AK-045, AK-050 a AK-053, AK-060 a AK-064, AK-070 a AK-077, AK-080 a AK-084, AK-090 a AK-093. Próximo ID livre: **AK-100**.

**Já inspecionado nesta parte:** todos os `.gd` do core, protótipo, UI, save, diálogo, cinemática e testes; as 12 cenas `.tscn`; `project.godot`; os 3 `.tres`; docs (todos); ferramentas Python (leitura superficial).

**Pendente para a Parte 2:**
- Leitura linha a linha de `enemy_visual_3d.gd` e `player_visual_3d.gd` para achados de animação e polimento.
- Os `.tscn` em detalhe (hierarquia, layers e masks, materiais duplicados).
- `house.gd` e `main_menu.gd` (geometria e posicionamento).
- Os achados menores que ainda não receberam ficha: textos e tamanhos de fonte pequenos (10 a 11 px), cores de barra, feedbacks ausentes (botões, abate), repetição de assets, `await` e `Callable` restantes.
- Auditoria de sprites e áudio (exige os binários).
- Confirmação dos itens "Provável": AK-021, 022, 040, 042, 044, 050, 051, 053, 072, 077.

**Próxima etapa exata:** enviar capturas da cutscene (bloco 6), do menu de slots e do inventário, mais a lista de arquivos de `assets/fontes/` e `assets/sprites/` (ou os binários). Com isso eu fecho os itens "Provável" e começo a Parte 2 em AK-100.

---

# Auditoria do Adventure Kitty, Parte 1.1 de N — erratas, capturas, sprites e fontes

**Material novo analisado:** 4 capturas de tela (1280×720: inventário, resumo, pausa, tela de slots), 10 PNG de UI, 3 fontes (Cinzel VF, Nunito Sans VF e Italic VF) e 1 `.import`. Ferramentas: inspeção visual das capturas, Python/Pillow (dimensões, alpha, cores) e fontTools (eixos `fvar`, tabela `name`, cobertura de glifos). **Godot não foi executado.**

## Erratas à Parte 1 (valem sobre o texto original)

- **E1 — Underscores nos nomes.** Eu afirmei que seus arquivos de fonte tinham underscore. **Errado:** o `.import` enviado mostra o caminho real com vírgulas (`...YTLC,opsz,wdth,wght.ttf`). O underscore vem da sanitização do upload. Retratado.
- **E2 — AK-104 (corações "vazios") é RETRATADO.** Os 5 quadrados escuros nas capturas são corações **cheios** sob o `make_dim` (alpha 0,78): (0,85;0,25;0,25) × 0,22 + preto × 0,78 ≈ (0,20;0,06;0,07), que é exatamente o tom visto. Resumo diz "5 / 5 corações". **Não é bug.** (Continua pendente que são retângulos, não sprites de coração.)
- **E3 — AK-002, número de parries.** "4º parry seguido" só vale se os parries forem instantâneos. Com a recuperação do inimigo (12/s após 0,8 s) e o ciclo ≈1,5 s entre ataques, o líquido é ≈ +11,6 por parry: a quebra ocorre por volta do **7º parry**. O defeito (STAGGERED rebaixado para FLINCHED, `is_broken` travado) permanece idêntico.
- **E4 — AK-009, escopo.** O knockback do inimigo **sobrevive** em `FLINCHED`/`STAGGERED` (usam `_dampen_planar`), mas é sobrescrito em `CHASE`/`WINDUP`/`ATTACK`/`RECOVER`. "Sem efeito prático" era exagero; correto: "só funciona durante flinch/stagger".
- **E5 — AK-040, confiança elevada.** Nas capturas, os glifos de botões e textos são os da fonte padrão do Godot 4 (Open Sans SemiBold), não de Nunito Sans. E há um segundo problema nunca citado: ver AK-110.
- **E6 — Elevados por evidência:** AK-041 (seleção do inventário: nenhum colchete aparece em nenhum slot), AK-044 (confirmado: AK-100/101/102), AK-050 (rampa invertida **confirmada por cálculo**: `y' = −dz·sin(−0,26)` ⇒ o lado +Z sobe até ≈1,2 m acima do chão e o lado do platô (−Z) termina em ≈−0,14 m, enterrado).
- **E7 — Contagens do inventário** da Parte 1 são aproximadas (±2). Os totais de funcionalidades não mudam.

---

## Fontes enviadas — resultado medido

| Arquivo | Família / estilo | Eixos (`fvar`) | Glifos | Observações |
|---|---|---|---|---|
| `Cinzel-VariableFont_wght.ttf` | Cinzel Regular | `wght 400–900` (default 400) | 547 | **Sem `▼` (U+25BC)**. Maiúsculas desenhadas: minúsculas aparecem como versaletes (visto nas capturas; é o desenho da fonte, não bug) |
| `NunitoSans-VariableFont_YTLC,opsz,wdth,wght.ttf` | **"Nunito Sans 12pt ExtraLight"** | `wght 200–1000` (**default 200**), `wdth 75–125`, `opsz 6–12`, `YTLC 440–540` | 1100 | Acentos PT-BR, `—`, `·`, `×` presentes; **sem `▼`** |
| `NunitoSans-Italic-VariableFont_…` | Itálico | idem | 1099 | Não usada no projeto |

Consequências: (a) AK-040 — caminho inexistente → fonte padrão; (b) **AK-110** — mesmo corrigindo o caminho, o default é `wght=200`; (c) AK-111 — `▼`.

## Sprites enviados — resultado medido

| Arquivo | Dimensão | Transparência | Conteúdo / cor | Uso atual | Avaliação |
|---|---|---:|---|---|---|
| `Container1.png` | 281×292 | 4% | Painel arredondado, preenchimento (221,154,121), contorno (151,81,62); **entalhe transparente no topo x≈71–108** | Nine-patch de painéis (margens 34/28/34/44) | Bom como arte; grande demais para 640×360; entalhe estica (AK-106) |
| `MenuButton.png` | 1510×206 | 3% | Barra de madeira larga; degrau/entalhe no topo | Só a versão pré-reduzida 488×88 é usada | Original sem uso (exportado à toa) |
| `MenuButton2.png` | 378×160 | 2% | Barra menor; entalhe x≈45–76 | Barra de descrição do inventário (pré-reduzida 244) | ok |
| `SquareMenuButton.png` | 152×160 | 4% | Quadrado "botão elevado"; entalhe x≈48–76 | Slot do inventário | **Inadequado como casa de inventário** (AK-105) |
| `RoundMenuButton.png` | 362×160 | 8% | Pílula | Não usado | Reservar |
| `Hotbar.png` | 137×148 | 4% | Slot **embutido** escuro, preenchimento (161,78,63), borda clara | Não usado | **Melhor candidato a slot de inventário** |
| `Selected.png` | 32×32 | 78% | Quatro colchetes de canto | Overlay de seleção | Correto, mas só 1 overlay existe (AK-041) |
| `Kibble.png` | 48×48 | 34% (conteúdo toca esquerda/direita/baixo) | **Pixel art de um pedaço de carne/bife**, sem margem | Contador da HUD a 24×24, filtro nearest | Estilo diverge da madeira; não representa "grãos de ração" (AK-112) |
| `Map.png` | 224×224 | 46% (conteúdo 23–200) | Pergaminho bege plano com ornamentos nos cantos | Não usado | Paleta e estilo diferentes (AK-113) |
| `Setting menu.png` | 256×144 | 30% | Dois painéis bege, um com "SETTINGS" em pixel-art | Não usado | Texto embutido em inglês: inutilizável (AK-113) |

## Achados confirmados pelas capturas

**AK-100 · ALTO · Confirmado (captura "Tela inicial bug…") · `main_menu.gd` (`_open_slots`), `save_slots_ui.gd`**
- **Evidência:** com a tela de slots aberta, o título "ADVENTURE KITTY", o subtítulo, os 5 botões e o rótulo de versão continuam **visíveis e por cima** dos painéis; o dim de 0,78 não os escurece. `SaveSlotsUi` e `_ui` do menu são `CanvasLayer` com a mesma `layer` (1); a ordem de desenho entre camadas iguais não garante que o filho fique em cima, e o resultado visível é o menu acima.
- **Consequência:** a tela fica ilegível e os botões do menu continuam clicáveis (é possível abrir outro `SaveSlotsUi` por cima, clicar em "Sair", "Configurações"...).
- **Correção:** `slots_ui.layer = 10` e ocultar/desabilitar o menu enquanto a tela estiver aberta; guardar contra abertura dupla.
- **Validação:** captura com slots abertos: nada do menu principal visível; clique nos botões do menu não responde.

**AK-101 · ALTO · Confirmado (captura + cálculo) · `save_slots_ui.gd`**
- **Evidência:** cada painel mede ≈104–106 px virtuais; 3 painéis + 2×12 = ≈342 num `VBox` de 300 (ancorado ±150). O `VBox` cresce para baixo: 1º painel em y≈31, 3º termina em y≈373 > 360 (cortado). O título "Jogos Salvos" (y 34–74) fica atrás do 1º painel. "Voltar" (y 296–336) cai sobre o 3º painel.
- **Correção:** ver seção 6.2 do prompt (layout lado a lado, painéis reduzidos).

**AK-102 · MÉDIO · Confirmado (captura + cálculo) · `main_menu.gd` (`_build_ui`)**
- **Evidência:** pitch dos botões na captura = 96 px = 48 virtuais (38 de altura + 10 de separação). Total = 5×38 + 4×10 = **230**; o container tem 208 (`offset_top −236`, `offset_bottom −28`). Ele cresce 22 px para baixo; o botão "Sair" invade o rótulo "protótipo técnico · Godot 4.7.2" (visível na captura).
- **Correção:** `offset_top = −262` (ou reduzir separação/altura).

**AK-103 · ALTO · Confirmado (captura) · `inventory_ui.gd`**
- **Evidência:** painel ±190 = 380 px num viewport de 360: o título encosta no topo e o texto "R / ESC: fechar…" aparece cortado na borda inferior (captura 14).
- **Correção:** painel ≤ 340 (ver 6.4).

**AK-104 · RETRATADO** (ver E2).

**AK-105 · MÉDIO · Confirmado (captura + arte) · `inventory_ui.gd`, `ui_theme.gd` (`_slot_wood`)**
- **Evidência:** slot de 56×56 com nine-patch de `SquareMenuButton` (152×160) e margens 22/20/22/26: 44 de 56 px na horizontal e 46 de 56 na vertical são cantos; o entalhe do topo cai na faixa esticada. Na captura os slots parecem "dois botões unidos" com a metade de baixo salmão.
- **Correção:** usar `Hotbar` reduzido (slot embutido) ou `square_half.png` (ver 6.4).

**AK-106 · MÉDIO · Confirmado (dados de alpha + captura) · sprites de madeira**
- **Evidência:** todos os sprites de madeira têm um entalhe transparente na borda superior (ver 6.5). Em nine-patch ele fica na região esticada e vira uma abertura visível no topo de painéis e botões (captura 16: abertura de ≈60 px no topo do painel; ≈12 px nos botões).
- **Correção:** preencher o entalhe na arte.

**AK-107 · MÉDIO · Confirmado (captura) · `project.godot`**
- **Evidência:** `default_texture_filter=0` (nearest) para toda a UI. Bordas das madeiras (arte ilustrada) aparecem serrilhadas nas capturas.
- **Correção:** filtro linear global; `Kibble` nearest.

**AK-108 · BAIXO · Confirmado (captura 15) · `arena_3d.gd`, `summary_ui.gd`**
- "1 inimigos derrotados" (concordância); "Progresso" e "Inimigos derrotados" mostram a mesma informação; a localização longa encosta na borda direita do painel (risco de vazar com nomes maiores).

**AK-109 · BAIXO · Confirmado (capturas 15 e 16)**
- Painéis de altura fixa deixam faixa vazia sob o último elemento (resumo e pausa).

**AK-110 · ALTO · Confirmado (fvar) · `ui_theme.gd`**
- **Evidência:** Nunito Sans VF tem `wght` default **200 (ExtraLight)**. O tema carrega o arquivo direto como `default_font`.
- **Consequência:** ao corrigir o caminho (AK-040), todo o texto passará a ser renderizado em ExtraLight (finíssimo, ilegível sobre madeira) sem `FontVariation`.
- **Correção:** `FontVariation` com `wght` 400–600 (ver 6.1).

**AK-111 · BAIXO · Confirmado (cmap) · `dialogue_box.tscn`, `enemy_3d.tscn`**
- `▼` (U+25BC) não existe em Cinzel nem em Nunito; `NextHint` e o `LockMarker` dependem de fallback do sistema (`allow_system_fallback=true`). Funciona no Windows (Segoe UI Symbol), mas não é garantido.

**AK-112 · INFORMATIVO · `Kibble.png`**
- Pixel art 48×48 de um pedaço de carne, conteúdo encostado nas bordas. O GDD descreve "grãos de ração". Decisão do criador (D10).

**AK-113 · INFORMATIVO · `Map.png`, `Setting menu.png`**
- Paleta bege plana, diferente da madeira salmão; `Setting menu` tem texto em inglês embutido. Não integrar sem decisão de direção visual.

**AK-114 · BAIXO**
- Nomes frágeis: `assets/sprites/Setting menu.png` (espaço) e `assets/fontes/Cinzel,Nunito_Sans/` (vírgula). Padronizar.

**AK-115 · MÉDIO · Confirmado (cálculo de contraste) · `ui_theme.gd`**
- `WOOD_TEXT_DIM` (107,71,46) sobre a madeira (221,154,121): ≈ **3,5:1**. Usado em rótulos do resumo, dica do inventário e "Slot atual". Abaixo de 4,5:1 para texto pequeno (ACCESSIBILITY §3).
- Correção: escurecer para ≥4,5:1.

**AK-116 · BAIXO · Observação (captura)**
- Fundo da arena é cor sólida escura sem céu/névoa; metade superior da imagem é vazio cinza-escuro. Impacta a qualidade percebida (ver AK-176).

---

# Auditoria do Adventure Kitty, Parte 2 de N — varredura fina (IDs AK-120 a AK-199)

**Método:** releitura de `player_3d`, `enemy_3d`, `*_visual_3d`, `lock_on_component`, `camera_rig`, `hitbox_3d`, `combat_resolver`, `posture/health`, `save_manager`, `main_menu`, `save_slots_ui`, `pause_menu`, `inventory_ui`, `summary_ui`, `dialogue_box`, `house`, `opening_cutscene_3d`, `narrator_bar`, `arena_3d` (+ `.tscn`), `project.godot`, testes, ferramentas Python e documentação, **cruzando colisões, FSM, ordem de execução e geometria**. Confiança: *Confirmado* = demonstrável por código/cálculo; *Provável* = depende de comportamento da engine; *Risco* = pode ocorrer; *Não verificado* = sem como checar estaticamente. Nada foi executado.

---

## P2-A. Combate, jogador e inimigos

**AK-120 · MÉDIO · Confirmado · `player_3d.gd` (`_process_free`, `_start_dodge`)**
- Evidência: `_process_free` zera `_dodge_buffer_left` **antes** de chamar `_start_dodge`; este retorna cedo se `_dodge_cooldown_left > 0` (0,5 s a partir do **início** da esquiva; esquiva dura 0,3 s ⇒ 0,2 s de janela morta).
- Consequência: um toque de esquiva dado enquanto o cooldown ainda corre é **descartado**, não adiado; o jogador "perde" a segunda esquiva sem feedback.
- Correção: só consumir o buffer quando `_start_dodge` realmente iniciar; ou reter o buffer até o cooldown acabar.
- Validação: teste que pressiona esquiva 0,1 s antes do fim do cooldown e exige nova esquiva.

**AK-121 · MÉDIO · Risco de design · `player_3d.gd` (`_process_parry_window`, `_process_attacking`)**
- Evidência: durante `PARRY_WINDOW` (0,30 s) e `ATTACKING` (0,45 s) só há saída por soltar o botão / fim da animação; não há esquiva nem troca de ação. O buffer (0,15 s) expira antes do fim desses estados.
- Consequência: o jogador fica "preso" em estados longos diante de um ataque inimigo com windup de 0,75 s. É coerente com Sekiro, mas precisa de decisão consciente e playtest.

**AK-122 · BAIXO · Confirmado · `player_3d.gd` (`_process_attacking`)**
- Evidência: ao fim do ataque o estado vai para `IDLE` mesmo com `block` pressionado; a guarda só volta com um novo `just_pressed` (que reabre a janela de parry perfeito).
- Consequência: quem mantém o botão de defesa durante o ataque perde a guarda e ganha uma nova janela perfeita ao reapertar (alimenta AK-006).

**AK-123 · MÉDIO · Risco · `arena_3d.gd`, `project.godot`**
- Evidência: nenhum tratamento de `NOTIFICATION_APPLICATION_FOCUS_OUT`/`WM_WINDOW_FOCUS_OUT`. Com Alt+Tab o jogo continua rodando com o mouse capturado e inimigos atacando.
- Correção: abrir a pausa ao perder o foco [D13].

**AK-124 · MÉDIO · Confirmado · `lock_on_component.gd` (`acquire`, `_candidates`)**
- Evidência: só distância plana (`_flat_dist_sq`); não há raycast/linha de visão.
- Consequência: é possível travar em inimigos atrás de paredes/platô e a câmera gira para uma parede.
- Correção: `PhysicsRayQuery`/`RayCast3D` na camada `world`; descartar alvos ocluídos por X segundos.

**AK-125 · BAIXO · Confirmado · `lock_on_component.gd` (`acquire`)**
- Evidência: escolhe o mais próximo, ignorando a direção da câmera.
- Consequência: o inimigo atrás de Neko pode ser escolhido e a câmera dá meia-volta (`_frame_target`, `CAMERA_LOCKON_LERP=8`).

**AK-126 · BAIXO · Confirmado · `player_3d.gd` (`_look_point`), `player_visual_3d.gd` (`_track_head`)**
- Evidência: `Vector3.ZERO` é usado como sentinela de "sem alvo". Um alvo em (0,0,0) seria tratado como ausente.

**AK-127 · MÉDIO · Pendência/Risco · `enemy_3d.gd`**
- Evidência: perseguição em linha reta, sem `NavigationAgent3D`, sem linha de visão na detecção (`ENEMY_DETECT_RADIUS_3D=9`), sem perda de agro.
- Consequência: inimigos travam em rochas, árvores, pilar e platô; detectam o jogador através de paredes. Documentado como pendência (ADR-012), mas bloqueia qualquer encontro em cenário real.

**AK-128 · MÉDIO · Confirmado (cálculo) · `arena_3d.tscn`**
- Evidência: `Obstacles/Pillar` em (5; 1,5; −4) com `BoxShape3D 2×3×2` ⇒ x∈[4,6], z∈[−5,−3]. `EnemyB` nasce em (4; 0,4; −4) com cápsula de raio 0,4: **o centro está sobre a face do pilar; a cápsula penetra 0,4 m**.
- Consequência: o inimigo nasce encravado e é empurrado pelo depenetrador (pode "saltar" no primeiro frame).
- Correção: mover o spawn (ex.: x=2,5).

**AK-129 · BAIXO · Confirmado (cálculo) · `enemy_3d.tscn`, `combat_defaults.gd`**
- Evidência: `ENEMY_ATTACK_RANGE_3D = 2,0`; a `Hitbox` do inimigo alcança z∈[−1,7; −0,5] ⇒ 1,7 m à frente. A hurtbox do jogador (cápsula raio 0,45) está a 2,0 m do centro ⇒ superfície a 1,55 m: sobreposição de **0,15 m**.
- Consequência: o inimigo inicia o windup de um golpe que acerta só se o jogador ficar parado; qualquer passo atrás faz whiff. Pode ser intencional (punível), mas é frágil ao ajuste de alcance.

**AK-130 · BAIXO · Confirmado · `combat_resolver.gd`**
- Evidência: o comentário documenta `on_attack_parried(perfect: bool)`, mas só é chamado com `true`; o caso `PARRY` normal nunca notifica o atacante.
- Consequência: parry imperfeito não tem nenhuma reação do inimigo (por GDD pode ser desejado). O contrato documentado é enganoso.

**AK-131 · INFORMATIVO · Derivado de AK-001**
- A postura de Neko só sobe por bloqueio/parry (6 por evento). Com recuperação de 25/s após 0,8 s, a **quebra de postura de Neko é praticamente inalcançável** em jogo: o mesmo defeito raiz, mas com impacto no design da defesa (G17 "cair de joelhos" não é exercitado).

**AK-132 · BAIXO · Confirmado · `enemy_3d.gd` (`_fade_corpse`)**
- Evidência: o loop cria um `Tween` por mesh (6 meshes compartilham o mesmo `_mat_body`) sobre o mesmo `albedo_color:a`, e pode colidir com `_flash_tween` ainda ativo. Funciona, mas é redundante; se a malha tiver materiais diferentes, só `StandardMaterial3D` entra.

**AK-133 → ver P2-C.**

## P2-B. Visual procedural

**AK-134 · BAIXO · Risco · `player_visual_3d.gd` ↔ `player_3d.gd`, `enemy_visual_3d.gd` ↔ `enemy_3d.gd`**
- Evidência: o visual referencia `Player3D.State`/`Enemy3D.State` e o jogador/inimigo referenciam o visual (`class_name` mútuo). Godot 4 tolera, mas é acoplamento circular contra TECHNICAL_DESIGN 3.3.
- Consequência: refatorar a FSM quebra o visual; ciclos de `class_name` podem gerar erros de parse na primeira importação.

**AK-135 · BAIXO · Confirmado · `enemy_visual_3d.gd` (`setup`, `_update_bars`)**
- Evidência: acesso por string (`entity.get("health")`, `get("state")`, `get_node("Bars/HealthBar")`). Renomear uma propriedade silencia as barras.

**AK-136 · BAIXO · Confirmado · `player_visual_3d.gd` (`_blend_all`)**
- Evidência: só `tail_b` é "estabilizado"; poses de ataque/esquiva setam rotações diretamente sem `_reset_targets` (somente `head` é resetada). Após `_pose_dodge` (`root.rotation.x = −TAU·k`) o `root.rotation` é sobrescrito por poses seguintes; mas `leg_*`/`arm_*` mantêm o último valor se a próxima pose não os define (ex.: `_pose_idle` não redefine `leg_l/leg_r`).
- Consequência: possíveis "pernas congeladas" ao sair de `ATTACKING`/`BLOCKING` para `IDLE` parado. **Provável**; confirmar por captura.

## P2-C. Persistência, menus e UI

**AK-133 · MÉDIO · Confirmado · `save_slots_ui.gd` (`_make_slot_panel`)**
- Evidência: `main_button.disabled = (mode == Mode.LOAD and not can_load)`; em `Mode.MANAGE` o botão "Carregar" fica **habilitado em slot vazio**; `_load_slot` retorna sem feedback.
- Consequência: botão que não faz nada.
- Correção: desabilitar quando `not can_load` em LOAD e MANAGE.

**AK-137 · MÉDIO · Provável · `save_manager.gd` (`save_slot`)**
- Evidência: `JSON.stringify` com `NaN`/`inf` gera texto que `JSON.parse_string` não aceita (verificar na 4.7.2). A posição vem de `global_position` sem sanitização.
- Consequência: um único valor não finito inutiliza o slot inteiro (e o slot "some", AK-033).
- Correção: validar `is_finite` antes de serializar.

**AK-138 · BAIXO · Confirmado · `save_manager.gd` (`save_slot`, `slot_info`, `load_slot`)**
- Evidência: `data.get("meta", {}).get(...)`, `var meta: Dictionary = data.get("meta", {})`. Se `meta` não for Dictionary (arquivo editado/corrompido mas JSON válido) ocorre erro de runtime.
- Correção: validar tipos na fronteira.

**AK-139 · BAIXO · Confirmado · `save_manager.gd` (`_process`)**
- Evidência: `_session_seconds` acumula em qualquer cena (menu, cutscene, casa). "Tempo de jogo" inclui 4–5 min de cutscene e o tempo parado no menu antes de `start_session`.

**AK-140 · BAIXO · Confirmado · `save_manager.gd` (`most_recent_slot`)**
- Evidência: compara `saved_at` como string; `Time.get_datetime_string_from_system(false, true)` é hora **local** sem fuso. Mudança de horário/relógio corrompe a ordem "mais recente".

**AK-141 · BAIXO · Confirmado → CORRIGIDO (21/11/2026) · `pause_menu.gd`, `settings_menu.gd`**
- Evidência: não há "Configurações" na pausa (UI_UX prevê). Configurações só no menu principal; sem volumes.
- **Resolução:** "Configurações" na pausa como overlay (`_open_settings` instancia `settings_menu.tscn` dentro do CanvasLayer da pausa, que roda ALWAYS); pausa redesenhada com 3 opções (Retomar / Configurações / Salvar e Sair — spec do criador, G43) e sem rótulo de slot; Configurações redesign com abas Vídeo/Áudio/Controle, volumes e "Restaurar padrão".

**AK-142 · BAIXO · Confirmado · `hud_3d.gd` (`_on_player_died`, `show_message`)**
- Evidência: "Neko caiu..." é emitido por `combat_message` (tween de 0,9 s + fade) e depois sobrescrito em vermelho, mas o tween anterior continua e apaga o texto em ≈1,15 s, antes do respawn (1,5 s).

**AK-143 · BAIXO · Risco · `inventory_ui.gd` (`_refresh`)**
- Evidência: `_items = inventory.get_items() if inventory != null else []`: o ramo `[]` atribui um `Array` não tipado a `Array[Dictionary]`; erro de runtime se alcançado com `inventory == null`.

**AK-144 · BAIXO · Confirmado · `save_slots_ui.gd` (`_make_confirm`)**
- Evidência: o painel de confirmação não bloqueia cliques nos demais botões (sem blocker/dim próprio). É possível clicar em outro slot com a confirmação aberta.

**AK-145 · BAIXO · Confirmado · `main_menu.gd` (`_refresh_continue`)**
- Evidência: voltar da tela de slots faz `get_tree().reload_current_scene()` apenas para atualizar o botão "Continuar": reconstrói toda a cena 3D (flash e custo) e perde o foco.

**AK-146 · INFORMATIVO · Confirmado · `ui_theme.gd`**
- Evidência: `Label` global usa `WOOD_TEXT` (marrom escuro). Qualquer `Label` com o tema sobre fundo escuro ficará ilegível; hoje os labels fora da madeira têm override manual.

## P2-D. Cutscene e cenas

**AK-147 · MÉDIO · Confirmado · `opening_cutscene_3d.gd` (`_hold`, `_show_narration`)**
- Evidência: na CENA 2 e outras, `_show_narration(i)` não é aguardado: duas corrotinas `_hold` rodam em paralelo e consomem o **mesmo** `_advance`. Quem testar primeiro limpa a flag.
- Consequência: "E / Enter acelera" pode pular o voo de câmera em vez do texto (ou vice-versa).

**AK-148 · BAIXO · Confirmado · `opening_cutscene_3d.gd` (`_finish`)**
- Evidência: `_finish` faz `bar.fade_to(1.0, 0.9)` e `await _hold(1.0)`, mas `_hold` retorna imediatamente quando `_skip` é verdadeiro ⇒ ao pular com ESC o fade não toca: corte seco.

**AK-149 · BAIXO · Confirmado · `opening_cutscene_3d.gd` (`_build_act_sky`)**
- Evidência: `_mat("stars", …, randf_range(0.4, 0.95))` cacheia pela chave: as 70 estrelas usam o mesmo alfa (variação perdida).

**AK-150 · BAIXO · Confirmado · `opening_cutscene_3d.gd` (`_process`)**
- Evidência: `drifter.position.x += delta * 0.12` sem limite, sem pausa quando o ato está oculto.

**AK-151 · MÉDIO · Provável · `house.gd` (`_build_figures`), `main_menu.gd`**
- Evidência: Sabu e Neko usam o frente = −Z (padrão Godot); a câmera está em +Z (3,6). Sabu `rotation.y = 0`; Neko `−0,5`: ambos olham para a parede do fundo, **de costas para a câmera e sem se olharem**. No menu principal, Neko tem `rotation.y = −2,5` (≈ olhando para +X/+Z), ou seja, **de costas para o torii** que o comentário diz que ele "olha".
- Confirmar: captura da casa e do menu.

**AK-152 · BAIXO · Confirmado · `data/dialogue/house_intro.tres`**
- "Os dez reinos guardam sachês místicos" contradiz N25 (Sabu tem um; dois reinos não têm sachê). Texto provisório, mas já contradiz canon.

## P2-E. Documentação (divergências novas; as da Parte 1 §D continuam válidas)

**AK-153 · ALTO (doc) · Confirmado (aritmética) · KINGDOMS §2, SCOPE §6.3/§9, PRODUCT_DEFINITION 5.3/6.4, GDD 12.2**
- N25: Neko 7 (1 com Sabu + **6 em reinos**), Ryco 3 (Phra-Siam 1, Skalheim 2). Reinos sem terror: 8; sachês neles: 6 ⇒ **dois reinos não terão sachê**. Os docs afirmam "um sachê por reino" e KINGDOMS diz "Reinos sem sachê: Não existem" e, na mesma tabela, que Skalheim tem dois.
- Classificação: contradição entre documentos (consequência não percebida de N25). Decisão do criador: quais 2 reinos não têm sachê e o que os substitui narrativamente.

**AK-154 · MÉDIO (doc) · Confirmado · GDD 22.3**
- Declara sensibilidade/inversão H/V separadas "implementadas em `GameSettings`"; `GameSettings` só tem **uma** sensibilidade e **um** `invert_y`. Viola GDD 27.5 ("não registrar como implementado algo que só existe em planejamento").

**AK-155 · BAIXO (doc) · GDD 4.5**
- Diz CONFIRMED "o arco" e, no mesmo bloco, "o tipo de ferramenta ainda precisa ser definido".

**AK-156 · BAIXO (doc) · GDD 6.2**
- Bullet solto "- Cargas limitadas." e alternativas A/B/C após decisão G18.

**AK-157 · BAIXO (doc) · CHARACTERS 4.1**
- "Reúne três sachês durante a história" (N22) coexiste com "Controla um dos dez … comanda os dois subordinados" (N25).

**AK-158 · BAIXO (doc) · DECISIONS**
- N6 aparece duas vezes (original e DEPRECATED); cabeçalho "Última atualização 04/11/2026" com conteúdo de 07/11.

**AK-159 · BAIXO (doc) · ARCHITECTURE_DECISIONS**
- ADR-004 e ADR-009 continuam PROPOSED/sem nota de substituição (ADR-013 e a entrada do SaveManager); TECHNICAL_DESIGN §21 mantém "Framework de testes OPEN" apesar do ADR-007.

**AK-190 · BAIXO (doc)** ENEMIES.md: a seção 8.1 aparece **depois** da seção 10; "Defesa" ainda em atributos padrão.
**AK-191 · BAIXO (doc)** ITEMS §2 diz "Consumíveis não fazem parte" e §3.5/G18 confirmam item de cura.
**AK-192 · BAIXO (doc)** UI_UX §3 lista "Inventário" duas vezes.
**AK-193 · BAIXO (doc)** LEVEL_DESIGN §8 mantém "regras OPEN" do fast travel (G27 CONFIRMED).
**AK-194 · BAIXO (doc)** CHANGELOG: "9 verificações" (smoke atual tem 10); entrada "cena principal é a cutscene" (é o menu).
**AK-195 · BAIXO (doc)** ROADMAP Fase 0 (Ambiente) com caixas desmarcadas já realizadas; Fase 1 cita "8 verificações".
**AK-196 · BAIXO (doc)** OPENING_CUTSCENE.md: "nada implementado" (já implementado); erros de digitação ("intención", "fosquez", "cajado-fecha").
**AK-197 · BAIXO (doc)** TEST_PLAN: não lista `smoke_flow3d`, `smoke_newgame_flow`, `smoke_cutscene3d`, `live_validation`.

## P2-F. Testes e ferramentas

**AK-160 · MÉDIO · Confirmado · `AGENTS.md`, `tests/`**
- A validação obrigatória de AGENTS.md lista 4 comandos; quatro scripts (`smoke_flow3d`, `smoke_newgame_flow`, `smoke_cutscene3d`, `live_validation`) existem e **não** fazem parte do roteiro. Não há runner único nem códigos de saída agregados.

**AK-161 · BAIXO · Confirmado · `tests/smoke_flow3d.gd`, `smoke_newgame_flow.gd`**
- `MAX_FRAMES` declarado e não usado; `_run_placeholder()` morto; `new_game_button.pressed.emit()` sem guarda de `null` (erro de script em vez de falha limpa).

**AK-162 · MÉDIO · Confirmado · cobertura**
- Nenhum teste cobre: HIT somando postura (AK-001), sequência de parries até a quebra (AK-002), Esc fechando a pausa (AK-021), Tab duplicado (AK-020), carregar save → HUD (AK-032), round-trip de Kibble/inventário (AK-031), slot corrompido (AK-033), tela de slots sem sobreposição (AK-100/101).

**AK-163 · BAIXO · Não verificado**
- Sem `export_presets.cfg` no pacote: não é possível confirmar se `tests/`, `docs/`, `tools/` e `.txt` de licença são excluídos/incluídos corretamente na build.

**AK-164 · BAIXO · Confirmado · `tools/asset_generation/*.py`**
- SFX de combate a 22 050 Hz com normalização por pico (0,85) e SFX cinemáticos a 44 100 Hz sem normalização: volumes e qualidade inconsistentes.

## P2-G. Polimento e experiência (Etapas 9 e 17)

**AK-170 · MÉDIO · Confirmado · `ui3d/*`**
- Nenhum script de UI toca som (hover, clique, abrir/fechar). Botões sem feedback sonoro.

**AK-171 · BAIXO · Confirmado**
- Troca de cena abrupta (menu → casa → arena) sem fade, exceto casa/cutscene.

**AK-172 · BAIXO · Confirmado · `combat_fx_3d.gd`, `player_3d.gd`**
- Sem hit-stop, sem tremor de câmera, sem números de dano. Se forem adicionados, **precisam** de opção de redução (ACCESSIBILITY 6.2).

**AK-173 · BAIXO · Confirmado · `hud_3d.gd`, `hud` do `.tscn`**
- Barra de postura é um retângulo liso de 206 px (1/3 da tela), fora do estilo de madeira; corações são retângulos; sem XP/nível; a vida e a postura diferem **só por cor** (ACCESSIBILITY §3: "informações não dependentes exclusivamente de cor").

**AK-174 · BAIXO · Confirmado · `arena_3d.tscn`**
- Os 3 inimigos são idênticos (mesma cor/forma/tamanho); sem variação visual.

**AK-175 · BAIXO · Confirmado · `enemy_3d.gd`**
- `death` usa `hit.wav` (mesmo som do acerto); sem som distinto de morte; sem passos; sem ambiência; sem música (O18).

**AK-176 · MÉDIO · Confirmado (capturas) · `arena_3d.tscn`**
- Fundo `BG_COLOR` sólido, sem céu/horizonte/névoa; o terço superior das capturas é vazio escuro. Rochas são cones cinza sem textura. Reduz muito a qualidade percebida.

**AK-177 · BAIXO · Confirmado · `project.godot`**
- `msaa_3d` padrão (desligado): bordas serrilhadas nos cones e na arena (visível nas capturas); sem glow.

## P2-H. Acessibilidade e compatibilidade

**AK-185 · MÉDIO · Confirmado**
- Sem remapeamento; sem opção de tamanho de fonte; fontes de 10–12 px virtuais (20–24 px a 720p) em dicas.
**AK-186 · MÉDIO · Confirmado**
- Sem escala de UI; geometria de UI depende do viewport 640×360 (AK-082/D7).
**AK-187 · BAIXO · Confirmado**
- Sem legendas/indicadores visuais equivalentes para os SFX de telegraph (parcialmente coberto pelo "!").

## P2-I. Desempenho (hipóteses a medir)

**AK-180 · BAIXO · Confirmado (custo a medir) · `hud_3d.gd` (`_on_health_changed`)**
- Reconstrói todos os `ColorRect` a cada mudança de vida (até 40 nós) com `queue_free` + criação no mesmo frame. Reutilizar nós.
**AK-181 · BAIXO · Hipótese**
- `CombatFx3D.burst` cria mesh/material por partícula; `LockOnComponent`/`Enemy3D` percorrem grupos por frame. Medir antes de agir.

## P2-J. Segurança e robustez (resultado)

- Não há `OS.execute`, `OS.shell_open` nem caminhos montados a partir de entrada do usuário; os slots usam inteiros validados (`0 ≤ slot < 3`). **Nenhuma vulnerabilidade de execução encontrada por leitura.**
- Riscos reais restantes: save sem validação (AK-034/137/138), escrita não atômica (AK-030).

---

## P2-K. Causas-raiz adicionais (referências cruzadas)

1. **Geometria de UI acoplada a 640×360 com texturas em tamanho "cheio":** AK-100, 101, 102, 103, 105, 106, 107, 186, 082.
2. **Estados sem política de prioridade:** AK-002, 003, 120, 121, 122, 131.
3. **Falhas silenciosas por design:** AK-040, 033, 137, 138, 077, 161.
4. **Cenários e personagens montados à mão em código, sem inspeção visual:** AK-050, 051, 052, 128, 151, 070.

---

# Fechamento consolidado (Partes 1, 1.1 e 2)

## F1. Priorização final (substitui a ordem da Parte 1 onde houver diferença)

1. **Bloqueadores/perda de dados:** AK-036, AK-030, AK-031, AK-032, AK-033, AK-137.
2. **Legibilidade imediata da UI:** AK-040+AK-110 (fonte), AK-100, AK-101, AK-102, AK-103, AK-105, AK-106, AK-107 (cada um é pequeno e muda a primeira impressão).
3. **Entrada:** AK-020, AK-021, AK-023, AK-022 (após D5/D6).
4. **Combate:** AK-001+AK-002 (após D1), AK-003, AK-004, AK-120, AK-010, AK-124.
5. **Cenário e cenas:** AK-050, AK-128, AK-151, AK-176, AK-042.
6. **Cutscene:** AK-060, AK-061, AK-147, AK-148.
7. **Acessibilidade/áudio estrutural:** AK-080, AK-170, AK-185, AK-063, AK-115.
8. **Documentação e limpeza:** AK-153 (decisão do criador), AK-154 e as divergências da Parte 1 §D.
9. **Desempenho:** somente após profiler (AK-072, AK-081, AK-180, AK-181).

## F2. Matriz de validação por lote

| Lote | Teste novo exigido | Captura exigida |
|---|---|---|
| L0 | Suíte roda com `user://test_saves`; save real intacto | — |
| L1 | `ResourceLoader.exists(FONT_MAIN)`; peso efetivo ≠ 200 | Pausa, diálogo, menu, HUD |
| L2 | Tab abre resumo sem trocar alvo; Esc fecha pausa; controle: B não abre pausa | — |
| L3 | HIT soma postura; sequência de parries → `STAGGERED` → reset → nova quebra; `on_hit_taken` fecha hitbox; esquiva bufferizada | Morte de Neko e inimigo (queda) |
| L4 | Round-trip Kibble/inventário/vida 12; slot truncado e corrompido; NaN; queda no `.tmp`; HUD após load | — |
| L5 | — | Slots (1280×720 e 1920×1080), menu, inventário, resumo, pausa: sem sobreposição/corte; contraste ≥ 4,5:1 |
| L6 | Navegação sobe a rampa; spawn sem penetração | Vista lateral da arena |
| L7 | Cutscene completa com `playback_speed` alto; skip com ESC mostra fade | Bloco 6 da narração |

## F3. Respostas objetivas finais

1. **Saudável?** Núcleo sim; entorno não. Defeitos de UI e persistência são baratos de corrigir e muito visíveis.
2. **Cinco maiores:** AK-001/002, AK-036, AK-030–032, AK-020/021, AK-040/110.
3. **Sistemas que mais precisam de atenção:** postura/FSM, save, entrada, geometria de UI.
4. **Preparado para mais conteúdo?** Não até resolver o ponto único de serialização, a estratégia de resolução de UI (D7) e a decisão sobre cenários em `.tscn` (D9).
5. **Antes de continuar:** D1, D7, D9 e o ponto único de serialização.
6. **Qualidade percebida:** fonte errada, menus sobrepostos/cortados, arena sem céu, morte sem animação, sem som de UI.
7. **Maior retorno/esforço:** fonte, `layer` da tela de slots, altura do inventário, overlay de seleção, `end_attack` ao ser atingido, handler de Esc na pausa, Tab duplicado.
8. **Reverificar:** itens "Provável" (seção 5 do prompt), gamepad, monitor de alta taxa, WAV, e `export_presets.cfg`.

## F4. Documento de continuidade

- **IDs usados:** AK-001…010, 020…024, 030…038, 040…045, 050…053, 060…064, 070…077, 080…084, 090…093, 100…116 (104 retratado), 120…136, 137…152, 153…159, 160…164, 170…177, 180…181, 185…187, 190…197.
- **Próximo ID livre:** AK-200.
- **Ainda não analisado:** conteúdo dos 15 WAV; `export_presets.cfg`; histórico Git; `.godot/`; comportamento em runtime de qualquer item; capturas da cutscene, casa, menu principal sem overlay e arena em jogo (sem pausa).
- **Próxima etapa exata:** (a) o GLM executa L0 e as confirmações da seção 5 do prompt; (b) devolve os resultados e capturas; (c) nova auditoria (Parte 3) apenas sobre o que as correções tocaram e sobre os WAV/exports.

---

## INSTRUÇÕES DE SAÍDA PARA O GLM

1. Comece listando **todas** as perguntas D1–D13 em uma única mensagem e aguarde; enquanto isso execute L0 e as confirmações da seção 5.
2. Trabalhe lote a lote, na ordem da seção 2. Para cada lote: confirmar → testar (vermelho) → corrigir → testar (verde) → capturas → commit local → relatório PROJECT_RULES §14.
3. Se um item for refutado na confirmação, **não altere o código**; registre "REFUTADO" com a evidência.
4. Não toque nos itens "Pendência"/"Informativo" sem pedido explícito.
5. Entregue, ao final, uma tabela `ID → situação (corrigido / refutado / aguardando decisão) → commit → teste`.


# Parte 4 — Auditoria Gemini (10/11/2026) — avaliação cruzada

**Documento avaliado:** `auditoria_tecnica_e_prompt_glm_adventure_kitty.md` (Downloads).
**Veredito geral:** segunda fonte de validação — a matriz de lotes AK bate com o
rastreador deste documento (L0/L1/L2/L3-Fase1/L5-Fase1/L9-Fase1 CORRIGIDOS;
L3-Fase2/L5-Fina/L6/L7/L8/L10 PENDENTES), e a métrica de **100% de tipagem
estática (310 funções)** foi registrada como evidência positiva de qualidade.

## Erratas — pontos do relatório Gemini que NÃO devem ser aplicados

| # | Alegação do Gemini | Realidade verificada |
|---|---|---|
| G-ERR1 | `save_manager.gd` teria "verificação de integridade via hash MD5" | **Falso** — o SaveManager tem escrita atômica (.tmp→rename), validação por re-leitura e quarentena `.corrupt`; MD5 só foi usado externamente no processo de auditoria L0, nunca no código |
| G-ERR2 | "AK-121/AK-122 (Lock-On Line of Sight & Ângulo)" | **IDs trocados** — AK-121/122 são estados do jogador (janela de parry/ataque); Line of Sight é **AK-124** e ângulo **AK-125** |
| G-ERR3 | Limitar ângulo de lock-on a "70 graus" | **Valor inventado** — nenhum parâmetro de ângulo foi decidido; qualquer valor entraria como PROPOSTO em combat_defaults + playtest |
| G-ERR4 | Corrigir a rampa "na cena arena_3d.tscn" | **Local errado** — a rampa é gerada por código em `arena_3d._build_ambience()` (rotação -0,26 invertida, confirmada por cálculo) |
| G-ERR5 | Converter os WAVs para 44,1 kHz e registrar bus "UI" | **Contradiz instruções do criador** (não converter WAVs sem problema real de qualidade) e o AUDIO_BIBLE (buses previstos: Master/Music/SFX/**Ambience** — AK-080 pendente define isso) |

## Elementos aproveitáveis

- A lista de lotes pendentes coincide com a nossa (L3b: AK-124/125/127; L6:
  AK-050/128; L8: AK-164/080) — reforça a ordem de execução adotada.
- A recomendação de `NavigationAgent3D` como fallback para AK-127 está
  alinhada ao registro existente (entra com geometria real de navmesh).
- Métrica de tipagem estática 100% registrada; reavaliar a cada rodada.


---


## B-extra (Sessão C — triagem 2.3, 21/11/2026)

- **AK-060/061/147/148 (cutscene): SUPERADO POR N32** — a cutscene será
  refeita do zero (narração oficial v2; cenas v1.1/v1.2 históricas). Não
  corrigir na implementação atual. Requisitos que reaparecerem na nova
  cutscene: pool de AudioStreamPlayer e concorrência de _hold (notas de
  requisito). AK-063 (redução de shake/flash) vai para a Sessão D como
  opção global.
- **2.7 re-ancoragem da live: IMPLEMENTADA, run travou.** O gate da fase de
  abertura (baú → banner → tutorial) foi inserido antes das seções de
  combate/UI em `tests/live_validation.gd` (justificativa por âncora no
  próprio bloco: os inimigos só retornam após o tutorial e o carrossel
  pausa o jogo — sem o gate, 12 checks falham em cascata). O run em janela
  real TRAVOU no skip do carrossel (ui_accept em janela real; o mesmo skip
  funciona headless no smoke_newgame_flow). **Diagnóstico pendente** —
  suspect: roteamento de input em janela vs. headless no TutorialCarousel.
  Enquanto pendente, as 12 falhas permanecem KNOWN (39/51).

# Parte 5 — Auditoria GLM (21/11/2026)

> Sessão B do protocolo GLM (branch `glm/2026-11-20-fase1`). Somente leitura
> + sondas executáveis. Confiança: **Confirmado** exige reprodução; caso
> contrário "Não verificado".

## B.1 Inventário (21/11/2026, pós-varredura de órfãos)

| Categoria | Arquivos | Tamanho |
|---|---|---|
| .png | 200 | 70,6 MB |
| .glb | 9 | 25,9 MB |
| .mp3 | 6 | 5,0 MB |
| .bin/.gltf | 36+36 | 3,6 MB |
| .gd | 59 | 0,4 MB |
| .obj/.mtl | 13+13 | 0,3 MB |
| .wav | 15 | 0,9 MB |
| .tscn | 21 | 0,1 MB |
| .ttf | 2 | 0,6 MB |

Código novo desde o último lote de auditoria (L9, 10/11) com prioridade de
revisão: `sanctuary.gd`, `chest.gd`, `bench_rest.gd`, `rest_menu.gd`,
`region_music.gd`, `tutorial_carousel.gd`, `main_menu.gd` (G40 + shader),
`hud_3d.gd` (barras G41), save v4 (G37), correr (G37), 10 casas (Fase 4).

## B.2 Análise estática e padrões

- **Padrão `.bind()` com aridade errada** (bug real G38): varredura de todos
  os `.bind(` de `scripts/` — os 3 casos quebrados (santuário, baús do
  mundo, baú pós-descanso) foram corrigidos no lote G38; **0 ocorrências
  restantes com aridade divergente** (verificado por leitura).
- **Tweens de assento** (G38): os tweens de sentar/levantar agora são
  membros matados na troca de estado + `TWEEN_PAUSE_PROCESS` — o padrão
  "tween competindo por posição" foi eliminado na origem.
- Análise de warnings do GDScript (UNSAFE_* etc.): **Não verificado** nesta
  sessão (exige configuração temporária do projeto; recomendado como
  ferramenta permanente em sessão futura).

## B.3 Matriz de combate + soak (NOVO: `tests/combat_matrix.gd`)

- **Matriz determinística: 144 combinações** (3 estados de defesa ×
  invulnerável × parryável × unblockável × 6 janelas) — **TODAS OK**
  (EVADED/PERFECT_PARRY/PARRY/BLOCK/HIT conforme D1/D2/G3; janela esgotada
  = HIT mesmo para não-parryáveis — expectativa inicial do teste estava
  errada e foi corrigida; o resolver estava certo).
- **Soak 10.000 iterações** (seed 20261121) com `apply_outcome` em
  componentes reais — **invariâncias G3/D1/D4/limites OK em todas**.
- Correções de processo registradas: `\` duplo em continuações GDScript
  (artefato de escrita) e expectativa D2 da própria sonda.

## B.4 Persistência — fuzz

- **BLOCKED/INFO:** a sonda de fuzz (`tests/save_fuzz.gd`) trava em
  headless mesmo simplificada (10 mutações; causa não diagnosticada —
  suspeito: `JSON.parse_string` com `NaN` no valor). **Não verificado** —
  sem risco de produção identificado (o caminho real do SaveManager tem
  clamps AK-034/035). A sonda fica no repositório para diagnóstico futuro.

## B.5 Vazamento e estabilidade

- **Não verificado** — exige janela real (medição de Performance/renders é
  nula em headless). Recomendado: rodar 50 reloads + 100 respawn com a
  janela na próxima sessão com ambiente gráfico.

## B.6 Cenas e assets

- **Sonda de colisores corrigida** (a primeira versão tinha 94 falsos
  positivos por corte de bloco; a final, com raiz de tscn resolvida e
  normalização `./`, confirma **0 StaticBody3D sem colisor**).
- Inventário pós-varredura de órfãos (18/11): 200 png / 36 gltf / 13 obj /
  9 glb / 59 gd / 21 tscn — **não identificado asset órfão remanescente**.
- Nota: `tools/glm_inventory.py` versionado como ferramenta da auditoria.

## B.7 doc × código (NOVO: `tools/check_docs_vs_code.py`)

- **Sem divergências**: 6 pares de valores (parry 0,30/0,15, custos 3/4,
  corrida 1,45×/0,25 s) entre `combat_defaults.gd` e GAME_BALANCE §4/§7;
  16 ações do Input Map presentes na CONTROLS.md; `SAVE_VERSION` 4 no
  código e no SAVE_SCHEMA (schema alinhado ao código nesta sessão).

## B.8 Revisão direcionada (achados já corrigidos na origem)

- Barras G41 (`hud_3d.gd`): implementação conforme G41; o overlay de
  alerta e o shake respeitam os valores da spec (PD-38 aprovado).
- Menu G40: reconstruído pelo index.html do criador; overlay de
  configurações agora é liberado no fechamento (bug AK-classe corrigido).
- `sanctuary.gd`: chave consumida na porta 2 (PD-35) com check de
  regressão na suíte de aceitação.

## Resumo da Parte 5

- **Verificado:** matriz 144/144, soak 10k sem violações, 0 colisores
  ausentes, doc×código sem divergências, 0 `.bind()` quebrados restantes.
- **Não verificado:** warnings do GDScript, vazamentos com janela, fuzz
  (sonda trava), áudio WAV/MP3 em profundidade.
- **Novos AKs sugeridos:** AK-207 (sonda de fuzz trava em headless —
  diagnosticar), AK-208 (re-ancoragem da live — executado na Sessão C se
  aplicável).
