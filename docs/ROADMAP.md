# Adventure Kitty — Development Roadmap

> **Projeto:** Adventure Kitty  
> **Documento:** Development Roadmap  
> **Versão:** 2.1 (migração 3D — ADR-012)  
> **Última atualização:** 15/11/2026  
> **Status:** Planejamento  
> **Referências:** PRODUCT_DEFINITION.md, GDD.md, SCOPE.md, PROJECT_RULES.md

---

# 1. Objetivo

Este documento organiza o desenvolvimento de Adventure Kitty em fases sequenciais.

O roadmap estabelece:
- Ordem de implementação.
- Objetivos de cada fase.
- Entregáveis.
- Dependências.
- Critérios de conclusão.
- Pontos de validação.

O projeto não possui prazo obrigatório.

As fases serão concluídas com base em critérios técnicos e de qualidade, não em datas arbitrárias.

# 2. Estratégia de desenvolvimento

Adventure Kitty será desenvolvido utilizando uma abordagem incremental.

A estratégia será:

1. Validar as mecânicas fundamentais.
2. Validar a arquitetura.
3. Construir uma experiência representativa.
4. Consolidar os sistemas.
5. Produzir o conteúdo da campanha.
6. Integrar e testar o jogo completo.
7. ~~Preparar a distribuição comercial.~~ (superseded por N34 — jogo público e gratuito, já publicado)

A produção de conteúdo em larga escala não deverá começar antes da validação dos sistemas fundamentais.

# 3. Visão geral das fases

| Fase | Nome | Resultado esperado |
|---|---|---|
| 0 | Foundation | Documentação e ambiente preparados |
| 1 | Core Prototype | Movimento e combate validados |
| 2 | Gameplay Expansion | Sistemas fundamentais integrados |
| 3 | Vertical Slice | Pequena experiência representativa |
| 4 | Production Foundation | Ferramentas e pipeline de produção |
| 5 | World Production | Produção dos dez reinos |
| 6 | Campaign Integration | Campanha completa e integrada |
| 7 | Alpha | Jogo completo, ainda em refinamento |
| 8 | Beta | Conteúdo congelado e estabilização |
| 9 | Release Candidate | Versão candidata ao lançamento |
| 10 | Launch | ~~Distribuição comercial~~ (superseded por N34 — jogo público e gratuito, já publicado) |

# 4. Fase 0 — Foundation

<badge color="success">Primeira fase</badge>

## Objetivo

Preparar a estrutura de desenvolvimento antes da implementação de sistemas complexos.

## Tarefas

### Documentação
- [x] Criar `PRODUCT_DEFINITION.md`.
- [x] Criar `GDD.md`.
- [x] Criar `SCOPE.md`.
- [x] Criar `PROJECT_RULES.md`.
- [x] Criar `ROADMAP.md`.
- [x] Criar `TECHNICAL_DESIGN.md`.
- [x] Criar estrutura inicial de documentação complementar (`NARRATIVE.md`, `CHARACTERS.md`, `KINGDOMS.md`, `ART_BIBLE.md`, `AUDIO_BIBLE.md`, `GAME_BALANCE.md`, `LEVEL_DESIGN.md`, `ENEMIES.md`, `BOSSES.md`, `ITEMS.md`, `QUESTS.md`, `UI_UX.md`, `ACCESSIBILITY.md`, `TEST_PLAN.md`, `ASSET_REGISTRY.md`, `THIRD_PARTY_LICENSES.md`, `RELEASE_PLAN.md`, `ARCHITECTURE_DECISIONS.md`, `decisions/DECISIONS.md`, `AGENTS.md`).

### Ambiente
- [x] Configurar projeto Godot. (evidência: ADR-001, projeto em execução)
- [x] Confirmar versão da engine. (4.7.2.stable.official — verificada)
- [x] Configurar Git. (ADR-010; repositório GitHub ativo)
- [x] Criar `.gitignore`. (no repositório)
- [x] Definir estrutura inicial de pastas. (evidência: `assets/`, `scenes/`, `scripts/`, `tests/`, `data/`, `docs/` em uso — TECHNICAL_DESIGN §4)
- [x] Configurar resolução de teste. (evidência: D7/ADR-013 — nativa com `aspect=expand`, commit `148a73d`)
- [x] Configurar controles. (evidência: Input Map com as ações G29/D5/D6 — commit `76fc982`; entrada validada pela live_validation)
- [x] Criar cena inicial. (evidência: `scenes/ui3d/main_menu.tscn` é a `run/main_scene` — `project.godot`)
- [ ] Validar execução de uma build Windows. (sem `export_presets.cfg` ainda — permanece)

## Critérios de conclusão

- Projeto abre corretamente.
- Estrutura inicial está organizada.
- Git está funcional.
- Documentação fundamental está disponível.
- Não existem dependências desnecessárias.

# 5. Fase 1 — Core Prototype

**Atualização 05/11/2026 (ADR-012):** a fase foi executada no espaço 3D. O protótipo 2D original validou as regras de combate em 04/11/2026 e permanece no histórico Git. O protótipo 3D (`scenes/prototype3d/`) revalidou as mesmas regras com movimento/câmera third-person — smoke test headless com **11 verificações** (contagem atual de 15/11/2026; o smoke original tinha 8 e cresceu com as suítes G19/L3 — `tests/smoke_proto3d.gd`). Playtest manual de sensação de combate/câmera permanece pendente.

## Objetivo

Validar o movimento, a câmera e o combate de Neko em 3D third-person.

Esta é a fase de maior prioridade técnica.

## Tarefas

### Movimento e câmera (3D)
- [x] Movimento relativo à câmera (CharacterBody3D).
- [x] Normalização de vetores de input.
- [x] Colisões com cenário.
- [x] Controle de velocidade (aceleração/desaceleração responsivas).
- [x] Rotação responsiva do personagem (facing contínuo).
- [x] Câmera third-person com follow suavizado.
- [x] Colisão de câmera (SpringArm3D).
- [x] Lock-on: adquirir, trocar alvo, soltar.
- [ ] Polimento de câmera por playtest (sensibilidade, distância, conforto).

### Combate
- [x] Ataque básico.
- [x] Hitboxes (Area3D).
- [x] Hurtboxes (Area3D).
- [x] Sistema de dano.
- [x] Bloqueio.
- [x] Parry.
- [x] Parry perfeito (regra G3 preservada).
- [x] Esquiva.
- [x] I-frames.
- [x] Sistema de postura.
- [x] Recuperação de postura.
- [x] Quebra de postura.
- [x] Stagger.

### Inimigo de teste (3D)
- [x] Movimento básico (perseguição direta; NavigationAgent3D entra com mundo real).
- [x] Detecção do jogador.
- [x] Telegraph ("!" em Label3D + pulso emissivo).
- [x] Ataque com hitbox espacial.
- [x] Recebimento de dano.
- [x] Recebimento de parry.
- [x] Quebra de postura.
- [x] Morte.

### Feedback
- [x] Efeitos de impacto (flash de material — placeholders).
- [x] Feedback de bloqueio.
- [x] Feedback de parry.
- [x] Feedback de parry perfeito.
- [x] Feedback de quebra de postura.
- [x] Efeitos sonoros básicos (SFX placeholders reutilizados).

## Critérios de conclusão

- Combate funciona de maneira consistente.
- Parry e parry perfeito possuem comportamentos distintos.
- A postura funciona para jogador e inimigos.
- Os ataques são legíveis.
- As colisões correspondem ao comportamento esperado.
- Não existem erros críticos conhecidos.

**Gate:** não avançar para a produção da Vertical Slice sem validar o combate.

# 6. Fase 2 — Gameplay Expansion

## Objetivo

Transformar o protótipo de combate em uma base de gameplay mais completa.

## Tarefas

### Jogador
- [ ] Consolidar máquina de estados.
- [ ] Implementar vida.
- [ ] Implementar recebimento de dano.
- [ ] Implementar morte.
- [ ] Implementar recuperação após combate.
- [ ] Integrar animações definitivas de teste.

### Inimigos
- [ ] Criar arquitetura reutilizável.
- [ ] Criar variações de comportamento.
- [ ] Implementar diferentes padrões de ataque.
- [ ] Implementar estados de combate.
- [ ] Testar diferentes configurações de postura.

### Ambiente
- [ ] Criar colisões ambientais.
- [ ] Criar obstáculos.
- [ ] Criar arena de combate.
- [ ] Criar elementos interativos básicos.

### Sistemas
- [ ] Criar sistema de interação.
- [ ] Criar sistema de dano reutilizável.
- [ ] Criar sistema de feedback.
- [ ] Definir estratégia de dados de inimigos.

### Ferramentas de criação de assets 3D (~~bloqueio para conteúdo — PR19~~ RESOLVIDO)
~~Estado atual: fluxo de modelagem inexistente~~ **RESOLVIDO (Q23/PR19 — Blender CONFIRMADO, 16/11/2026):** modelagem por script Blender 5.3 (`tools/blender/` — lib comum + assets reprodutíveis), export OBJ/glTF para `assets/environment/props/`, fotos de revisão e validador automático; **pipeline documentado em `docs/BLENDER_PIPELINE.md` + `docs/BLOCKBENCH_PIPELINE.md`** (Blockbench CONFIRMADO como complemento de texturização); estilo oficial cel shading Wind Waker (G39; STYLE_GUIDE aprovado). **Assets já produzidos pelo pipeline:** Espada Comum, lanterna de pedra, torii, cajado/cinta de Sabu, 10 casas de Kirigakure (Fase 4 concluída).
- [x] Ferramenta decidida (Blender) e fluxo documentado.
- [x] Protótipo ponta a ponta (Espada Comum — PR19; lanterna — Fase 2).
- [x] Documentação do fluxo (BLENDER_PIPELINE.md + ASSET_REGISTRY).
- [ ] Texturização pixel via Blockbench nos assets que a exigirem
      (ferramenta instalada; fluxo documentado; primeiro uso pendente).

## Critérios de conclusão

- Sistemas fundamentais possuem responsabilidades claras.
- Inimigos podem ser criados sem duplicação excessiva.
- Combate funciona em diferentes configurações de arena.
- O código pode ser expandido sem reescritas constantes.
- Ferramenta de modelagem 3D decidida e fluxo documentado (PR19).

# 7. Fase 3 — Vertical Slice

## Objetivo

Construir uma pequena experiência que represente a qualidade pretendida para o jogo completo.

**Ordem de produção (criador, 12/11/2026 — D.4):** a **primeira área a produzir é Kirigakure** (tutorial; Pílula Curativa via Sabu — Q5; casa de Sabu; arena temática já reformulada). **Bloqueios válidos para iniciar a Vertical Slice:** ~~PD-09~~ resolvido (A6); ~~playtest dos 3 casos do gate~~ **EXECUTADO E APROVADO (21/11/2026 — 'pd10 certo'; COMBAT_GATE fechado: PASS INTEGRAL)**; ~~PR19~~ **RESOLVIDO (Blender CONFIRMADO — pipeline ativo, Fase 4 concluída)**; ~~ferramenta de texturização~~ Blockbench CONFIRMADO (18/11/2026).

## Conteúdo

- Neko.
- Sabu.
- Um NPC adicional.
- Uma pequena região explorável.
- Um conjunto limitado de inimigos.
- Um chefe ou mini-chefe.
- Uma dungeon ou área de desafio.
- Um puzzle.
- Um segredo.
- Uma pequena missão.
- Crunchies.
- Uma loja.
- Um equipamento.
- Uma melhoria permanente.
- Interface básica.
- Sistema de salvamento.
- Música e efeitos sonoros.

## Tarefas

- [ ] Implementar diálogos.
- [ ] Implementar interações.
- [ ] Implementar missões.
- [ ] Implementar inventário.
- [ ] Implementar economia básica.
- [ ] Implementar loja.
- [ ] Implementar mapa de teste.
- [ ] Implementar exploração.
- [ ] Implementar puzzle.
- [ ] Implementar chefe.
- [ ] Implementar save/load.
- [ ] Integrar áudio.
- [ ] Produzir assets representativos.
- [ ] Criar build de teste.

## Critérios de conclusão

A Vertical Slice deverá demonstrar:

- Qualidade visual consistente.
- Combate satisfatório.
- Exploração interessante.
- Narrativa funcional.
- Interface compreensível.
- Sistemas integrados.
- Desempenho adequado.
- Identidade visual e sonora.

**Gate:** aprovação da Vertical Slice antes de iniciar a produção em larga escala dos reinos.

# 8. Fase 4 — Production Foundation

## Objetivo

Preparar ferramentas e processos para produzir conteúdo em maior escala.

## Tarefas

- [ ] Consolidar arquitetura.
- [ ] Criar pipeline de assets.
- [ ] Definir padrões de cenas.
- [ ] Definir padrões de inimigos.
- [ ] Definir padrões de NPCs.
- [ ] Definir padrões de interação.
- [ ] Definir padrões de puzzles.
- [ ] Consolidar sistema de mapas.
- [ ] Consolidar inventário.
- [ ] Consolidar salvamento.
- [ ] Criar ferramentas internas necessárias.
- [ ] Documentar padrões de produção.

## Critérios de conclusão

- Sistemas principais estão estáveis.
- Conteúdo pode ser produzido de maneira previsível.
- Assets seguem padrões definidos.
- Novos conteúdos não exigem reimplementação dos sistemas centrais.

# 9. Fase 5 — World Production

## Objetivo

Produzir os dez reinos de Adventure Kitty.

Cada reino deverá possuir identidade visual, exploração, personagens e conteúdo próprios.

## Estratégia de produção

Não produzir todos os reinos simultaneamente.

Trabalhar em ciclos:

1. Pesquisa de referências.
2. Definição conceitual.
3. Planejamento de level design.
4. Produção de cenário.
5. Produção de personagens.
6. Produção de inimigos.
7. Implementação de puzzles.
8. Implementação de missões.
9. Integração narrativa.
10. Testes.
11. Revisão de qualidade.

## Requisitos por reino

Cada reino deverá ter sua própria documentação e incluir, conforme seu papel na campanha:

- Identidade visual.
- Tema ambiental.
- Ambientação sonora.
- NPCs.
- Inimigos.
- Áreas exploráveis.
- Puzzles.
- Segredos.
- Missões.
- Estruturas importantes.
- Conexões com a narrativa.
- Sachês conforme N25/Q13/R6 — Kirigakure (1º) e Zuleida (4º) sem sachê; Skalheim com dois; os demais reinos com um, protegido pelo chefe.

Não é necessário que todos os reinos tenham exatamente a mesma quantidade de conteúdo.

## Chefes e sachês

A campanha deverá preservar as decisões narrativas confirmadas:

- Dez reinos.
- Dez sachês.
- Dois sachês recuperados de chefes em reinos dominados pelo terror.
- Um sachê que permanece com o antagonista no último reino.
- Sachês distribuídos por N25/Q13 (sem um por reino: Kirigakure e Zuleida sem sachê; Skalheim com dois).

A distribuição dos demais acontecimentos deverá ser definida em `NARRATIVE.md` e nos documentos específicos dos reinos.

## Critérios de conclusão

- Dez reinos implementados.
- Cada reino possui conteúdo próprio.
- Todos os sachês estão integrados.
- Conexões entre reinos funcionam.
- A progressão da campanha é consistente.

# 10. Fase 6 — Campaign Integration

## Objetivo

Integrar todo o conteúdo em uma campanha completa.

## Tarefas

- [ ] Integrar os dez reinos.
- [ ] Integrar missões principais.
- [ ] Integrar missões secundárias.
- [ ] Integrar chefes.
- [ ] Integrar progressão.
- [ ] Integrar desbloqueios.
- [ ] Integrar fast travel.
- [ ] Integrar mapas.
- [ ] Integrar lojas.
- [ ] Integrar narrativa.
- [ ] Integrar cutscenes.
- [ ] Integrar salvamento.
- [ ] Validar todos os caminhos de progressão.
- [ ] Validar condições de conclusão.

## Critérios de conclusão

- Campanha pode ser iniciada e concluída.
- Não existem bloqueios de progressão conhecidos.
- Todos os sistemas estão integrados.
- Os dez sachês possuem comportamento correto.
- O antagonista está integrado à conclusão narrativa.

# 11. Fase 7 — Alpha

## Objetivo

Atingir uma versão completa em conteúdo, permitindo revisão geral.

## Características

- Campanha principal implementada.
- Dez reinos presentes.
- Sistemas fundamentais implementados.
- Chefes implementados.
- Narrativa integrada.
- Interface funcional.
- Saves funcionais.

## Atividades

- Identificar bugs.
- Corrigir problemas estruturais.
- Ajustar balanceamento.
- Revisar ritmo da campanha.
- Revisar exploração.
- Revisar dificuldade.
- Revisar economia.
- Revisar desempenho.

## Critério de conclusão

O jogo deve ser concluível do início ao fim, mesmo que ainda existam problemas visuais, de balanceamento e acabamento.

# 12. Fase 8 — Beta

## Objetivo

Estabilizar o produto e impedir expansão desnecessária.

## Regras

- Não adicionar sistemas grandes.
- Não adicionar novos reinos.
- Não alterar a estrutura central da campanha sem justificativa crítica.
- Priorizar correções.
- Priorizar balanceamento.
- Priorizar otimização.
- Priorizar consistência visual.
- Priorizar testes de regressão.

## Atividades

- Testes completos de campanha.
- Testes de salvamento.
- Testes de interface.
- Testes de desempenho.
- Revisão de áudio.
- Revisão de assets.
- Revisão de licenças.
- ~~Revisão de localização.~~ **SUPERSEDED POR N34 (03/12/2026) — jogo público e gratuito; traduções fora de escopo (D16 mantido: só pt-BR)**
- Correção de bugs.

## Critério de conclusão

Não devem existir bugs críticos ou bloqueadores conhecidos.

# 13. Fase 9 — Release Candidate

## Objetivo

Preparar uma build candidata ao lançamento.

## Tarefas

- [ ] Congelar conteúdo.
- [ ] Congelar funcionalidades.
- [ ] Gerar build final candidata.
- [ ] Testar instalação limpa.
- [ ] Testar execução em ambiente limpo.
- [ ] Testar saves.
- [ ] Testar configurações.
- [ ] Validar desempenho.
- [ ] Validar créditos.
- [ ] Validar licenças.
- [ ] ~~Preparar materiais comerciais.~~ (superseded por N34 — jogo gratuito, já publicado)
- [ ] ~~Preparar página de distribuição.~~ (superseded por N34 — jogo gratuito, já publicado)

## Critério de conclusão

A build deve estar pronta para distribuição, sem problemas críticos conhecidos.

# 14. Fase 10 — Launch

## Objetivo

~~Disponibilizar Adventure Kitty comercialmente.~~ **Superseded por N34 (03/12/2026): o jogo é público e gratuito, já publicado no site próprio e GitHub.**

## Tarefas

- ~~Publicar a build.~~ (superseded por N34 — jogo gratuito, já publicado)
- ~~Disponibilizar os materiais de apresentação.~~ (superseded por N34 — jogo gratuito, já publicado)
- Verificar instalação.
- Verificar execução.
- ~~Monitorar problemas reportados.~~ (sem distribuição comercial — N34; validação na máquina do criador, R8)
- Preparar processo de correção *(correções para uso pessoal — N34)*.

A distribuição será inicialmente direcionada ao Windows.

~~Steam é a plataforma desejada~~ (superseded por N34 — jogo gratuito, já publicado no GitHub).

# 15. Pós-lançamento

**Nota (N34, 03/12/2026): jogo público e gratuito** — pós-lançamento comercial/traduções/conquistas de plataforma fora de escopo; correções e melhorias permanecem para o jogo público.

Possíveis atividades:

- Correções.
- Melhorias de desempenho.
- Melhorias de acessibilidade.
- Ajustes de balanceamento.
- Compatibilidade.
- ~~Traduções.~~ (D16/A1 — apenas pt-BR)
- ~~Conquistas.~~ (A4/D15 — sem plataforma)
- Conteúdo adicional.

New Game Plus, novas armas e expansões continuam opcionais.

# 16. Dependências entre fases

A sequência geral deverá respeitar:

```text
Foundation
    |
    v
Core Prototype
    |
    v
Gameplay Expansion
    |
    v
Vertical Slice
    |
    v
Production Foundation
    |
    v
World Production
    |
    v
Campaign Integration
    |
    v
Alpha
    |
    v
Beta
    |
    v
Release Candidate
    |
    v
Launch
```

Não avançar apenas porque uma fase possui todos os itens marcados como concluídos.

Os critérios de qualidade também precisam ser atendidos.

# 17. Gestão de progresso

Cada fase deverá possuir:
- Lista de tarefas.
- Responsável.
- Dependências.
- Estado.
- Critérios de conclusão.
- Problemas conhecidos.

Estados recomendados:

| Estado | Significado |
|---|---|
| NOT STARTED | Não iniciado |
| IN PROGRESS | Em andamento |
| BLOCKED | Bloqueado |
| REVIEW | Aguardando revisão |
| COMPLETED | Concluído |
| DEFERRED | Adiado |
| CANCELLED | Cancelado |

Não marcar tarefas como concluídas sem validação.

# 18. Regra final

O roadmap representa uma ordem de desenvolvimento, não uma obrigação de implementar todas as ideias imediatamente.

O projeto deverá avançar conforme a qualidade e a estabilidade dos sistemas.

**A prioridade é validar antes de escalar, integrar antes de expandir e estabilizar antes de lançar.**

# 19. Apêndice — pendências da auditoria técnica (AK-###) — movido de TECHNICAL_AUDIT.md (04/12/2026)

Rastreador original: `TECHNICAL_AUDIT.md` (excluído — conteúdo integral na tag
`docs-pre-cleanup` e no git log; fichas completas em
`docs/archive/TECHNICAL_AUDIT_partes_arquivadas.md`). Linhas CORRIGIDO/REFUTADO/
INTEGRADO do rastreador ficam no git log; as PENDENTES seguem abaixo.

| Grupo | IDs | Nota |
|---|---|---|
| L0 — proveniência | AK-090, AK-091 | Varredura de histórico Git e registro de licenças — coberto pela auditoria de prontidão para repositório público (plano de docs 04/12, Fase 6) |
| L3 — combate (refinamento) | AK-121, AK-122, AK-124, AK-125, AK-126, AK-127, AK-128, AK-129, AK-130, AK-131, AK-136 | Lock-on (LOS/ângulo), spawns (AK-128), navegação (AK-127 — bloqueia cenário real), contratos de parry imperfeito (AK-130) — segundo bloco de combate |
| L5 — UI (polimento) | AK-108, AK-109, AK-144, AK-146, AK-185, AK-186 | Polimento fino e acessibilidade — segundo bloco de UI (AK-104 retratado — sem correção) |
| L6 — cenário/arena | AK-050, AK-051, AK-052, AK-053, AK-128, AK-151, AK-176, AK-177, AK-116 | Inclui rampa invertida (confirmada por cálculo) e spawns |
| L7 — cutscene | AK-060…AK-064, AK-147…AK-152 | Corrigir na REFEIÇÃO da cutscene (N32; o design de UI é o `cutscene_dialog.html` implementado na G50) |
| L8 — áudio/acessibilidade | AK-080 (parcial), AK-170, AK-171, AK-172, AK-173, AK-174, AK-175, AK-187 | AK-080: bus Ambience aguarda existir conteúdo de ambiência; demais pendentes |
| L10 — desempenho | AK-072, AK-081, AK-180, AK-181 | Após profiler |
| Sem linha no rastreador | AK-207 | Sonda de fuzz (`tests/save_fuzz.gd`) trava em headless — diagnosticar (AK-208, bug do writer OBJ, foi consumido pelas rodadas G43–G51; a re-ancoragem da live_validation com trava do carrossel em janela real segue registrada no GLM_HANDOFF, Sessão C 2.7) |
