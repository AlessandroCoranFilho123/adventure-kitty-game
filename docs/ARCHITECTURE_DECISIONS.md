# Adventure Kitty — Architecture Decisions

> **Projeto:** Adventure Kitty
> **Documento:** Architecture Decisions
> **Versão:** 1.0
> **Última atualização:** 04/11/2026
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

**Status:** PROPOSED
**Data:** 04/11/2026

**Contexto:** o site do projeto apresenta requisitos mínimos muito baixos (Intel HD 4000, RX Vega 5); o jogo é 2D top-down em pixel art. Os métodos de renderização da Godot são Forward+ (Vulkan), Mobile (Vulkan) e Compatibility (OpenGL 3.3/GLES3).

**Decisão proposta:** usar o renderizador **Compatibility** no projeto. É o único que atende GPUs tão antigas via OpenGL 3.3, e para 2D pixel art o ganho do Forward+ é irrelevante.

**Consequências:** limita shaders 3D avançados (irrelevantes para este jogo); deve ser validada com a build de protótipo. A restrição de Windows 7 que motivava esta escolha foi removida pelo ADR-011; o Compatibility segue recomendado para cobrir GPUs antigas em máquinas com Windows 10. Reversível em `project.godot` se o criador decidir por Forward+.

## ADR-004 — Resolução interna provisória 640×360

**Status:** PROPOSED — valor provisório do protótipo
**Data:** 04/11/2026

**Contexto:** a resolução interna definitiva é uma decisão OPEN (ART_BIBLE.md), a definir por testes de enquadramento.

**Decisão provisória:** viewport 640×360 (16:9), filtro nearest, stretch `canvas_items` com escala inteira, janela base 1280×720. Todos os parâmetros em `project.godot`, marcados como provisórios.

**Consequências:** permite avaliar legibilidade de combate imediatamente; revisão obrigatória antes da Vertical Slice; não é compromisso visual.

## ADR-005 — Combate baseado em componentes com resolução centralizada

**Status:** PROPOSED — validação em protótipo
**Data:** 04/11/2026

**Contexto:** Neko e inimigos compartilham interações de combate (hitbox/hurtbox, postura, parry); duplicar a lógica por entidade geraria divergência de regras (TECHNICAL_DESIGN.md 8.3).

**Decisão proposta:** componentes reutilizáveis (`HealthComponent`, `PostureComponent`, hitbox/hurtbox como Áreas) + um resolvedor central (`CombatResolver`) com as regras compartilhadas: i-frames → evadido; janela perfeita → parry perfeito; janela normal → parry; bloqueando → bloqueio; caso contrário → dano. Entidades aplicam resultados via componentes e sinais.

**Consequências:** regra do parry perfeito implementada uma única vez; inimigos novos não reimplementam regras; validação de sensação no protótipo antes de generalizar.

## ADR-006 — Máquina de estados explícita por entidade

**Status:** PROPOSED
**Data:** 04/11/2026

**Contexto:** estados de Neko e inimigos controlam ações válidas (TECHNICAL_DESIGN.md 7).

**Decisão proposta:** FSM com enum explícito dentro do script da entidade para o protótipo (simplicidade > framework genérico). Um framework de estados genérico só entra se a variedade de inimigos justificar (TECHNICAL_DESIGN.md 9).

**Consequências:** menos abstração no protótipo; migração para estrutura reutilizável avaliada na Fase 2 (ROADMAP.md).

## ADR-007 — Harness de testes nativo

**Status:** PROPOSED
**Data:** 04/11/2026

**Contexto:** orçamento zero e regra contra dependências não avaliadas (PROJECT_RULES.md 10).

**Decisão proposta:** harness nativo em GDScript (`tests/run_tests.gd` extendendo `SceneTree`), executado headless. Sem frameworks externos por ora.

**Consequências:** cobertura limitada a lógica testável isoladamente; playtest manual permanece obrigatório (TEST_PLAN.md).

## ADR-008 — Placeholders programáticos e áudio sintético

**Status:** CONFIRMED — política do protótipo
**Data:** 04/11/2026

**Contexto:** protótipo técnico deve validar gameplay sem depender de produção de arte/áudio; orçamento zero.

**Decisão:** visuais como nós programáticos (formas coloridas) e SFX gerados por script Python (WAV sintéticos), todos registrados em ASSET_REGISTRY.md e marcados como provisórios.

**Consequências:** nenhuma identidade visual/sonora final derivada deles; substituição antes da Vertical Slice representativa.

## ADR-009 — Sem autoloads no protótipo

**Status:** PROPOSED — revisada em 04/11/2026
**Data:** 04/11/2026

**Contexto:** TECHNICAL_DESIGN.md 11 recomenda moderação com autoloads.

**Decisão proposta:** nenhum autoload no protótipo; comunicação local por sinais e referências diretas locais. Autoloads (SaveManager, AudioManager etc.) entram quando os sistemas correspondentes existirem.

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

**Consequências:** o requisito é pretendido, não comprovado — engine, renderizador e build exportada devem ser validados em hardware real. O ADR-003 perde a motivação ligada ao Windows 7, mas o renderizador Compatibility segue recomendado (provisoriamente): cobre GPUs antigas ainda presentes em máquinas com Windows 10 e é suficiente para 2D pixel art. A página do site deve ser atualizada (inconsistência registrada em RELEASE_PLAN.md §4). Compatibilidade do jogo não equivale ao suporte de segurança da Microsoft (fim do suporte geral do Windows 10: 14/10/2025).
