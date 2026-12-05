# Adventure Kitty — Architecture Decisions

> **Projeto:** Adventure Kitty
> **Documento:** Architecture Decisions
> **Versão:** 1.0
> **Última atualização:** 14/11/2026
> **Status:** Registro vivo
> **Referências:** TECHNICAL_DESIGN.md, PROJECT_RULES.md, decisions/DECISIONS.md

---

# 1. Objetivo

Registro das decisões técnicas relevantes, com contexto e consequências. Decisões de game design ficam em decisions/DECISIONS.md. Este documento segue o formato de ADRs leves.

Formato: cada decisão possui **Status**, **Contexto**, **Decisão** e **Consequências**.

---

## ADR-001 — Engine Godot 4.7.2 Stable

**Status:** CONFIRMED
**Data:** 04/11/2026

**Contexto:** o projeto exige engine gratuita, open source, forte em 2D, com exportação Windows e sem custos de licenciamento. O criador definiu Godot 4.7.2 Stable no prompt mestre.

**Decisão:** usar Godot 4.7.2 Stable como versão base de produção. Versão verificada no ambiente: `4.7.2.stable.official` (binário `Godot_v4.7.2-stable_win64.exe`).

**Consequências:** não migrar de versão sem avaliação de impacto (PROJECT_RULES.md 5); não usar builds beta/nightly; validar recursos usados contra a API 4.7.

## ADR-002 — GDScript com tipagem estática

**Status:** CONFIRMED
**Data:** 04/11/2026

**Contexto:** projeto de desenvolvedor único assistido por IA; legibilidade e manutenibilidade priorizadas.

**Decisão:** GDScript como linguagem única, com tipagem estática sempre que viável (PROJECT_RULES.md 4.3).

**Consequências:** evitar `Variant` sem necessidade; parâmetros e retornos tipados; revisão de código facilitada.

## ADR-003 — Renderizador Compatibility

**Status:** CONFIRMED — renderizador atual do projeto (Q19, 12/11/2026: manter Compatibility, sem migração preventiva para Forward+; gate de medição em hardware intermediário pendente — O24)
**Data:** 04/11/2026

**Contexto:** o site do projeto apresenta requisitos mínimos muito baixos (Intel HD 4000, RX Vega 5); o jogo é 2D top-down em pixel art. Os métodos de renderização da Godot são Forward+ (Vulkan), Mobile (Vulkan) e Compatibility (OpenGL 3.3/GLES3).

**Decisão:** usar o renderizador **Compatibility** no projeto. É o único que atende GPUs tão antigas via OpenGL 3.3, e para 2D pixel art o ganho do Forward+ é irrelevante.

**Consequências:** limita shaders 3D avançados (o jogo usa toon/outline próprios simples — G39 — e rodam em Compatibility); deve ser validada com a build de protótipo. A restrição de Windows 7 que motivava esta escolha foi removida pelo ADR-011; o Compatibility segue recomendado para cobrir GPUs antigas em máquinas com Windows 10. Reversível em `project.godot` se o criador decidir por Forward+.

## ADR-004 — Resolução interna provisória 640×360

**Status:** DEPRECATED (Q23 — 12/11/2026)
**Data:** 04/11/2026 · Substituída pela resolução nativa (D7/G14 — BG_SKY, stretch expand)

**Contexto:** a resolução interna definitiva é uma decisão OPEN (ART_BIBLE.md), a definir por testes de enquadramento.

**Decisão provisória:** viewport 640×360 (16:9), filtro nearest, stretch `canvas_items` com escala inteira, janela base 1280×720. Todos os parâmetros em `project.godot`, marcados como provisórios.

**Consequências:** permite avaliar legibilidade de combate imediatamente; revisão obrigatória antes da Vertical Slice; não é compromisso visual.

## ADR-005 — Combate baseado em componentes com resolução centralizada

**Status:** CONFIRMED — validado em protótipo e aprovado pelo criador (Q23/PR6, 12/11/2026)
**Data:** 04/11/2026

**Contexto:** Neko e inimigos compartilham interações de combate (hitbox/hurtbox, postura, parry); duplicar a lógica por entidade geraria divergência de regras (TECHNICAL_DESIGN.md 8.3).

**Decisão:** componentes reutilizáveis (`HealthComponent`, `PostureComponent`, hitbox/hurtbox como Áreas) + um resolvedor central (`CombatResolver`) com as regras compartilhadas: i-frames → evadido; janela perfeita → parry perfeito; janela normal → parry; bloqueando → bloqueio; caso contrário → dano. Entidades aplicam resultados via componentes e sinais.

**Consequências:** regra do parry perfeito implementada uma única vez; inimigos novos não reimplementam regras; validação de sensação no protótipo antes de generalizar.

## ADR-006 — Máquina de estados explícita por entidade

**Status:** CONFIRMED — aprovado pelo criador (Q23/PR7, 12/11/2026)
**Data:** 04/11/2026

**Contexto:** estados de Neko e inimigos controlam ações válidas (TECHNICAL_DESIGN.md 7).

**Decisão:** FSM com enum explícito dentro do script da entidade para o protótipo (simplicidade > framework genérico). Um framework de estados genérico só entra se a variedade de inimigos justificar (TECHNICAL_DESIGN.md 9).

**Consequências:** menos abstração no protótipo; migração para estrutura reutilizável avaliada na Fase 2 (ROADMAP.md).

## ADR-007 — Harness de testes nativo

**Status:** CONFIRMED — aprovado pelo criador (Q23/PR8, 12/11/2026)
**Data:** 04/11/2026

**Contexto:** orçamento zero e regra contra dependências não avaliadas (PROJECT_RULES.md 10).

**Decisão:** harness nativo em GDScript (`tests/run_tests.gd` extendendo `SceneTree`), executado headless. Sem frameworks externos por ora.

**Consequências:** cobertura limitada a lógica testável isoladamente; playtest manual permanece obrigatório (TEST_PLAN.md).

## ADR-008 — Placeholders programáticos e áudio sintético

**Status:** CONFIRMED — política do protótipo
**Data:** 04/11/2026

**Contexto:** protótipo técnico deve validar gameplay sem depender de produção de arte/áudio; orçamento zero.

**Decisão:** visuais como nós programáticos (formas coloridas) e SFX gerados por script Python (WAV sintéticos), todos registrados em ASSET_REGISTRY.md e marcados como provisórios.

**Consequências:** nenhuma identidade visual/sonora final derivada deles; substituição antes da Vertical Slice representativa.

## ADR-009 — Sem autoloads no protótipo

**Status:** CONFIRMED — aprovado pelo criador (Q23/PR9, 12/11/2026); mantida a nota: só o SaveManager é autoload
**Data:** 04/11/2026

**Contexto:** TECHNICAL_DESIGN.md 11 recomenda moderação com autoloads.

**Decisão:** nenhum autoload no protótipo; comunicação local por sinais e referências diretas locais. Autoloads (SaveManager, AudioManager etc.) entram quando os sistemas correspondentes existirem.

**Consequências:** menos estado global acidental; aceito revisar na Fase 3.

**Atualização (04/11/2026):** o primeiro autoload entrou — **SaveManager** (persistência local, acessada por menu principal, pausa e vila). Exceção justificada: persistência é intrinsecamente global e multi-cena. A regra de moderação continua valendo para os demais candidatos.

## ADR-010 — Repositório Git no diretório do projeto

**Status:** CONFIRMED — decisão de ambiente
**Data:** 04/11/2026

**Contexto:** a auditoria encontrou um repositório Git inicializado no diretório pessoal do usuário (`C:/Users/Alessandro`), sem commits, provavelmente acidental. A estrutura definida pelo criador prevê o projeto como repositório próprio com `.gitignore`.

**Decisão:** inicializar repositório Git dentro de `Adventure Kitty/` (repositório aninhado; o externo permanece intocado) e versionar o projeto a partir dele.

**Consequências:** histórico limpo e portátil; o repositório externo continua não rastreado — sugerir remoção futura pelo criador.

## ADR-011 — Plataforma mínima Windows 10 22H2+

**Status:** CONFIRMED — requisito pretendido (validação em hardware pendente)
**Data:** 04/11/2026

**Contexto:** o site do projeto anunciava Windows 7 como requisito mínimo. Suportar sistemas pré-Windows 10 restringiria versões/recursos da engine, APIs gráficas, plugins e bibliotecas, além de ampliar o custo de exportação, testes e manutenção — sem atender o público-alvo. O criador decidiu abandonar essa compatibilidade.

**Decisão:** plataforma mínima oficial: **Windows 10 22H2 ou superior (x64)**. Windows 7, 8 e 8.1 fora do escopo. Windows 11 e versões posteriores compatíveis com a engine incluídos. Nenhuma compatibilidade adicional sem aprovação (PROJECT_RULES.md, seção 5).

**Consequências:** o requisito é pretendido, não comprovado — engine, renderizador e build exportada devem ser validados em hardware real. O ADR-003 perde a motivação ligada ao Windows 7, mas o renderizador Compatibility segue recomendado (provisoriamente): cobre GPUs antigas ainda presentes em máquinas com Windows 10 e é suficiente para 2D pixel art. A página do site deve ser atualizada (inconsistência registrada em `release/WEBSITE.md` — WS-013). Compatibilidade do jogo não equivale ao suporte de segurança da Microsoft (fim do suporte geral do Windows 10: 14/10/2025).

## ADR-012 — Migração para jogo 3D de ação-aventura em terceira pessoa

**Status:** CONFIRMED — decisão definitiva do criador
**Data:** 05/11/2026

**Contexto:** decisão do criador em 05/11/2026: Adventure Kitty deixa de ser um jogo 2D top-down e passa a ser um **jogo 3D de ação-aventura em terceira pessoa**, com câmera atrás de Neko, controle livre de câmera na exploração e lock-on durante os combates. A referência de experiência é a câmera/combate de Sekiro: Shadows Die Twice, preservando identidade, mecânicas, personagens e mundo próprios. Permanecem: Godot 4.7.2 Stable, GDScript estático, Windows x64, orçamento R$ 0, distribuição comercial, desenvolvimento individual assistido por IA.

**Decisão:**
1. A migração é definitiva — não é proposta, experimento ou alternativa a reavaliar.
2. As regras de combate confirmadas são preservadas intactas: espada, ataque básico/carregado, bloqueio, parry, parry perfeito (G3: sem custo de postura de Neko e redução da postura do inimigo), esquiva com i-frames, vida/postura, telegraphs, janelas de recuperação, quebra de postura, padrões distintos por inimigo, chefes.
3. Lógica de combate pura é reutilizada sem alteração: `CombatResolver`, `HealthComponent`, `PostureComponent`, `AttackData` e os valores de `combat_defaults.gd` (tempos de combate).
4. Sistemas espaciais são refeitos com capacidades 3D nativas da Godot: `CharacterBody3D`, `Camera3D` + `SpringArm3D` (colisão de câmera nativa), `Area3D` (hitbox/hurtbox), movimento relativo à câmera com aceleração, lock-on como componente dedicado. A ordem de resolução de acertos (seção 3.2) permanece; a adaptação é espacial/animacional, não de regras.
5. A implementação 2D sai da árvore ativa e permanece acessível no histórico Git (referência das regras). Nenhuma implementação dupla ativa.
6. Visual 3D definitivo: cel shading WW — G39 (17/11/2026) encerrou o OPEN (estilos realista/low-poly/estilizado não decididos — DECISIONS.md O26). Placeholders legíveis (primitivas 3D com indicação de facing, telegraph e barras) durante o desenvolvimento.

**Consequências:** prioridade de produção passa a ser a fundação 3D (movimento, câmera, combate) antes de qualquer conteúdo em escala. ADR-004 (resolução/stretch orientados a 2D) será reavaliado junto com a direção visual. Modelos/ambientes 3D exigem pipeline de arte novo — riscos registrados em `GDD.md` (§36.10, ex-SCOPE §10.3). Animação real usará `AnimationPlayer`/`AnimationTree` + `Skeleton3D` (placeholders usam transformações procedurais). `NavigationAgent3D` entra quando houver geometria de navegação real (arena plana usa movimento direto). Sensibilidade/inversão de câmera serão configuráveis (CONTROLS_AND_ACCESSIBILITY.md, Parte II/UI_UX.md).

## ADR-013 — Resolução nativa do monitor e escala humana (deprecia PR5)

**Status:** CONFIRMED — decisão do criador (07/11/2026, G14; implementação alinhada por **D7** em 09/11/2026)

**Contexto:** com a migração 3D (ADR-012), a configuração herdada do protótipo 2D (resolução interna 640×360, filtragem nearest, escala inteira — ADR-004/PR5) deixou de fazer sentido: o jogo é 3D convencional e Neko tem escala humana (~1,80 m).

**Decisão:**
1. Renderização 3D convencional em **resolução nativa do monitor**.
2. **PR5 e a configuração 640×360 do protótipo 2D ficam DEPRECATED.** **Implementação (D7, 09/11/2026):** stretch `canvas_items` com `aspect = expand` e **sem escala inteira** (`scale_mode` integer removido); a renderização acompanha a resolução da janela (texto/nitidez nativos) e a área da interface **expande** para preencher proporções não 16:9, sem barras. O viewport base 640×360 permanece como espaço de coordenadas da UI durante a transição; a revalidação/adaptação da geometria de UI (anchors/containers/margens, D8) acontece no lote de UI da auditoria.
3. Escala de referência: Neko ≈1,80 m, proporções humanas com características felinas.

**Consequências:** UI e HUD precisam ser revalidadas em resolução nativa (legibilidade e tamanhos) e em proporções distintas (D7) — pendente no lote de UI; cinemáticas e câmera não dependem da mudança. Verificação executada em 09/11/2026: janela 1280×800 → canvas expande para 640×400 (sem barras), contra 640×360 com barras na configuração anterior.


## ADR-014 — Toon shader próprio (cel shading Wind Waker) — G39

**Data:** 17/11/2026 (registrado na G52, 22/11/2026). **Status:** CONFIRMED.

**Contexto:** G39 definiu o estilo oficial como cel shading WW (2 bandas + outline, sem chibi), dentro do Compatibility (ADR-003).

**Decisão:** `assets/shaders/toon.gdshader` (ramp em 2 bandas, `albedo_color` + `shade_color`/`band_split`/`shadow_mix`) com `outline.gdshader` como NEXT PASS (casca invertida, largura configurável). Aplicação real no mundo: montanhas de Kirigakure (G47 — surface_material_override por slot).

**Consequências:** materiais Standard não recebem o ramp (só via override); outline escala com o tamanho do asset (0,01 em props, 0,09 em montanhas).

## ADR-015 — Pipeline Blender + Blockbench para assets 3D — PR19/G40

**Data:** 17–18/11/2026 (registrado na G52). **Status:** CONFIRMED.

**Contexto:** PR19 exigia avaliação de ferramenta de modelagem; a geometria em código era insuficiente.

**Decisão:** Blender 5.3 modela/UV/exporta (writer OBJ próprio do `lib_ak.py` — o addon glTF do 5.3 segfaulta); Blockbench pinta texturas pixel (GPL-3.0); Godot ilumina. Fluxo em `docs/BLENDER_PIPELINE.md` e `docs/BLOCKBENCH_PIPELINE.md`.

**Consequências:** OBJ+MTL importado como Mesh (não PackedScene); gotchas documentados no lib_ak (apply/location dobrado, matrix_world stale, multi-material AK-208).
