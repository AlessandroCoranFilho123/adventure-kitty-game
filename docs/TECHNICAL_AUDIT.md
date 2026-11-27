# Adventure Kitty — Auditoria Técnica (2026-11)

> **Projeto:** Adventure Kitty
> **Documento:** Auditoria técnica estática + prompt de correção (registro histórico)
> **Versão:** 1.1
> **Última atualização:** 22/11/2026 (corpo histórico preservado; correções até G51)
> **Status:** Registro de auditoria — fonte dos IDs AK-001…AK-208; a seção "Status das correções" é o rastreador vivo. AK-207 = sonda de fuzz (histórico); o bug do writer OBJ de 21/11 = AK-208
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
| Bloco C — Q18-Q26 | 12/11/2026 | **CORRIGIDO/CONFIRMADO** | Q18 miniboss unificado (G6/BOSSES); Q19 Compatibility CONFIRMED (ADR-003) + WS-013 requisitos públicos; Q20 política CC0/CC-BY/veto-NC + Mixamo pendente + ART_BIBLE refeito; Q21 cadeia musical (candidatos, termos a verificar); Q22 procedência dos sprites = DESCONHECIDA (auditoria documentada, PD); Q23 PR6/7/8/9/17/18 CONFIRMED, PR15 superado pelo G21, ADR-004 DEPRECATED; Q24 gate **PASS INTEGRAL 11/11 (21/11 — COMBAT_GATE.md fechado)**; Q25 acessibilidade obrigatória dividida; Q26 .bak por slot APROVADO |
| Bloco A/B — respostas Q1-Q17 | 12/11/2026 | **CORRIGIDO/CONFIRMADO** | Q1 cooldown do início; Q2 0% chip + ratio por ataque; Q3 override de bloqueio; Q4 postura 40; Q5 Pílula Curativa (4x~40%, reino 1 via Sabu); Q6 morte=descanso+5%; Q7 fontes diretas sem XP; Q8 XP 10 + ordem de decisão; Q9 enum de dano; Q10 carregado/arcado (design); Q11 roda direcional+debounce; Q12 política de foco; Q13 Kirigakure+Zuleida sem sachê; Q14 ordem da transferência; Q15 humanidade=povos sencientes; Q16 PR1 reordenado CONFIRMED; Q17 hub/cenas/rotas. Parâmetros classificados como valores ATUAIS de referencia (ajustáveis so pelo criador) |
| Auditoria Gemini (segunda fonte) | documento de 10/11/2026 | **AVALIADA** | Matriz AK confere com o rastreador (validação cruzada) + métrica 100% tipagem; 5 erratas registradas (G-ERR1..5: MD5 inventado, IDs AK-121/122 trocados, ângulo 70° sem decisão, local da rampa, conversão de WAV/bus UI) |
| Revisão documental global | §9 do prompt de pipelines | **EXECUTADA (contínua)** | Varreduras por rodada (L9, Parte 3, D-series): GDD (morte/baús/música), AUDIO_BIBLE (pipeline), UI_UX, SCOPE, RELEASE_PLAN, ROADMAP, PRODUCT_DEFINITION, TECHNICAL_DESIGN (Yarn/automações), TEST_PLAN, DECISIONS, PENDING_DECISIONS (novo); pendências conhecidas listadas em PENDING_DECISIONS.md |
| Escopo/áudio do criador | D15 + spec 10/11/2026 | **CORRIGIDO** | Escopo pessoal (sem comercialização — G34/O22 superseded), pipeline de SFX (Bfxr/Pixabay/FreeGameAssets), 3 eventos integrados (game_start/game_over/chest_open), tela de Fim de Jogo animada, baú estilo Zelda com item no inventário; live 57/57 |
| AK-176 (céu/névoa da arena) | **CORRIGIDO** (11/11/2026) | O Environment da câmera no `arena_3d.tscn` convertida para BG_SKY com ProceduralSkyMaterial + fog leve (o WorldEnvironment do código era sobreposto pelo da câmera); foto `13_minimapa.png` |
| Reformulação Kirigakure (progresso 3/3) | D9/Q17 | **INTEGRADO** | Nova cena `kirigakure_environment.tscn` (D9 — 20 variedades, layout determinístico, colisão de troncos, chão/limites migrados, torre/edifícios por incluir na montagem); arena agora = gameplay + ambiente instanciado; AK-128 corrigido (EnemyB fora do pilar); primitivas removidas. live 57/57 |
| Integração 3D (progresso 2/3) | packs re-baixados (D15/PR19) | **INTEGRADO** | `assets/environment/nature/` (68 glTF Quaternius), `assets/environment/buildings/` (176 módulos medievais), `assets/characters/animation_library/` (UAL2 GLB + RM); import 0 erros; escala/materiais validados em cena; pendente: montagem modular, retargeting, substituição das primitivas |
| Assets 3D temporários | 4 conjuntos em assets/temporario/ | **PRESERVADO E EXCLUÍDO** (10/11/2026): 9 documentos de licença/readme preservados em `docs/licenses/assets-3d-pack/`; SKILL.md atualizado com os pipelines; era antes: Quaternius Stylized Nature MegaKit Standard (CC0, 68/116 modelos), Universal Animation Library 2 (CC0, manequins com rig compartilhado — retargeting viável), Nobiax (CC0); 3 MP3s do criador integrados; pastas com .gdignore e fora do Git até a integração final |
| Ferramentas de assets 3D/2D | PR19 (ROADMAP Fase 2) | **RESOLVIDO (17-18/11/2026):** Blender 5.3 adotado para modelagem (`tools/blender/`, pipeline lib_ak) e Blockbench para texturização (G39/G40; BLOCKBENCH_PIPELINE.md) |
| Menus — pendência | AK-141 | **CORRIGIDO** (21/11/2026) | Menu de pausa com **Configurações** como overlay (AK-204, mesmo idioma do menu principal: instancia `settings_menu.tscn`, esconde a raiz, `closed` restaura); pausa agora = Retomar / Configurações / Salvar e Sair (spec do criador) |
| L3 — combate | AK-001, AK-002, AK-003, AK-004, AK-008, AK-009, AK-120, AK-010/D4 | **CORRIGIDO** | Commit L3 (10/11/2026): HIT aplica `posture_damage` no resolver (AK-001) e ataque inimigo zerado (D1); não-parryável+bloqueável → BLOCK (D2/AK-005); STAGGERED não rebaixado a FLINCHED e flinch→stagger (AK-002); `end_attack` ao levar dano (AK-003); `visual.tick` em DEAD (AK-004); resets de pose (AK-008); knockback em componente próprio com decaimento (AK-009); buffer de esquiva retido até o cooldown abrir (AK-120); cooldown de parry D3 (0,5 s PROPOSTO, O33); ×0,5 de postura em stagger removido (não documentado). `test_combat_rules` atualizado (vermelho verificado: 3 falhas) + suíte L3 no smoke + live 46/46 |
| L3 — pendências de refinamento | AK-121, AK-122, AK-124, AK-125, AK-126, AK-127, AK-128, AK-129, AK-130, AK-131, AK-136 | PENDENTE | Lock-on (LOS/ângulo), spawns (AK-128), navegação (AK-127 — bloqueia cenário real), contratos de parry imperfeito (AK-130) — segundo bloco de combate |
| L5 — UI/geometria | AK-100, AK-101, AK-102, AK-103, AK-105, AK-106, AK-107, AK-041, AK-042, AK-115 | **CORRIGIDO** | Commit L5 (10/11/2026): slots com layer 10 + menu escondido + guarda (AK-100), pilha vertical com ScrollContainer e painéis compactos (AK-101/D8), coluna do menu −262 (AK-102), inventário ≤330 com casas Hotbar 46 (AK-103/105), entalhe preenchido nas 4 derivadas com gerador versionado `tools/generate_ui_derivatives.gd` (AK-106/092-parcial), filtro linear global com Kibble nearest (AK-107), overlay de seleção por slot (AK-041), caixa de narração 214–346 cabendo o bloco de 423 caracteres (AK-042, foto), WOOD_TEXT_DIM ≥4,5:1 (AK-115). live 46/46 + fotos |
| L5 — pendências | AK-104 (retratado), AK-108, AK-109, AK-144, AK-146, AK-185, AK-186 | PENDENTE | Polimento fino e acessibilidade — segundo bloco de UI |
| L6 — cenário/arena | AK-050, AK-051, AK-052, AK-053, AK-128, AK-151, AK-176, AK-177, AK-116 | PENDENTE | Inclui rampa invertida (confirmada por cálculo) e spawns |
| L7 — cutscene | AK-060…AK-064, AK-147…AK-152 | PENDENTE (a cutscene será REFEITA do zero — N32; o design de UI é o `cutscene_dialog.html` implementado na G50) | Corrigir os AKs na refeição |
| L8 — áudio/acessibilidade | AK-080 → **CORRIGIDO (parcial)** (21/11/2026), AK-170, AK-171, AK-172, AK-173, AK-174, AK-175, AK-187 | PENDENTE | AK-080: buses **Music/SFX** criados por `GameSettings.ensure_audio_buses()` + volumes Master/Música/SFX configuráveis e persistidos; roteamento: tema do menu e música de região → Music, `SfxPlayer`/`EventSfx`/hover → SFX. **Parcial:** bus Ambience aguarda existir conteúdo de ambiência. Demais AKs de L8 pendentes |
| L9 — docs/limpeza | AK-200, AK-201, AK-202, AK-203, AK-197, AK-154, AK-190 (Defesa), AK-153 (KINGDOMS), AK-040-registry, AK-196 (status) | **CORRIGIDO** | Commit L9 (10/11/2026): README com comando real (validado: a execução do menu headless usa exatamente `godot --path .`), .gitignore com `__pycache__/` e sem a regra Godot 3 (export_presets.cfg versionável quando existir), ITEMS sem contradições de defesa, TECHNICAL_DESIGN framework CONFIRMED, TEST_PLAN com as 7 suítes, ACCESSIBILITY com o mapeamento G29/D6, KINGDOMS alinhado a N25, ASSET_REGISTRY com o nome real da fonte, OPENING_CUTSCENE com status real, GDD/ENEMIES/PRODUCT_DEFINITION sem defesa/OPENs vencidos | Tratados em 09/11: N6 duplicado, G5×G18, V3/P1/PR5 deprecados, O17 gamepad, SCOPE "1 sachê por reino", `house_intro.tres`, README de fontes, ADR-013, divergências D-series; demais itens de limpeza pendentes | **C12 (13/11/2026): re-verificado por grep — ITEMS tinha 1 ocorrência restante de 'defesa' (linha 115), corrigida; as 3 anteriores (O5) estavam corretas** (texto desta célula encerrado — A-11 corrigido 22/11) |
| L10 — desempenho | AK-072, AK-081, AK-180, AK-181 | PENDENTE | Só após profiler |
| Informativos | AK-113, AK-139, AK-140, AK-142, AK-143, AK-145, AK-132, AK-134, AK-135, AK-149, AK-150, AK-162, AK-163, AK-164 | TRIAGEM NOS LOTES | Não bloqueiam |
| Lote documental — sincronização (auditoria documental C-01..C-27) | 15/11/2026 | **CORRIGIDO/CONFERIDO** | Lotes A1–I (commits cd99d01..f0dc5af): PROJECT_RULES hierarquia+BLOCKED (A1); sachês N25/Q13 (B); economia/loja/Crunchies (C); combate Q2/Q1/Q5/Q10/Q9 + estimativa C-25 (D); sweep D15 + site neutro WS-000 (E); OPENs vencidos C-19/20/21/27 (F); ASSET_REGISTRY/THIRD_PARTY conferidos contra os arquivos de licença reais (G); docs novos CONTROLS/GLOSSARY/CAMPAIGN_BEATS/SAVE_SCHEMA (H); higiene DECISIONS/CHANGELOG/OPENING_CUTSCENE/TEST_PLAN/ENEMIES/ROADMAP (I). Novos PD-12..PD-29 em PENDING_DECISIONS.md. Trechos já corrigidos por rodadas anteriores registrados como REFUTADO/JÁ CORRIGIDO no relatório da tarefa |

Observações de cobertura: (1) o material de auditoria é composto apenas pelo arquivo consolidado abaixo — não existe `AUDITORIA_COMPLETA_ADVENTURE_KITTY.md` separado; (2) AK-104/AK-077 refutados não recebem correção; (3) AK-123 não será implementado (D13); (4) os WAV e `export_presets.cfg` seguem sem auditoria (apontado na Parte 1 §B).

---

# Parte 5 — Auditoria GLM (21/11/2026)

> Sessão B do protocolo GLM (branch `glm/2026-11-20-fase1`). Somente leitura + sondas
> executáveis. Confiança: **Confirmado** exige reprodução; caso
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
