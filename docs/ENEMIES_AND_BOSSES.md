# Adventure Kitty — Inimigos e Chefes

> **Projeto:** Adventure Kitty
> **Documento:** regras de inimigos e chefes (ENEMIES_AND_BOSSES)
> **Fusão (Fase 3 do plano de docs, 04/12/2026):** `ENEMIES.md` v1.1 (15/11/2026) + `BOSSES.md` v1.0 (14/11/2026) — originais na tag `docs-pre-cleanup` e no git log. Regra duplicada do alerta vermelho vira UMA versão (Parte I §5).
> **Status:** arquitetura de inimigos definida + catálogo indefinido; filosofia de chefes confirmada + identidades indefinidas — produção de chefes só após a validação do protótipo de combate
> **Referências:** GDD.md, TECHNICAL_DESIGN.md, GAME_BALANCE.md, KINGDOMS.md, NARRATIVE.md

---

# Parte I — Inimigos (ex-ENEMIES.md)

## 1. Objetivo

Este documento define a arquitetura de inimigos de Adventure Kitty. O catálogo de inimigos por reino ainda não existe; este documento registra padrões que todos os inimigos devem seguir.

## 2. Filosofia de design

**Status: CONFIRMED**

- Inimigos devem ensinar e testar as mecânicas de combate.
- Cada inimigo deve possuir identidade própria de comportamento — não diferenciação apenas por vida e dano.
- Padrões de ataque devem ser compreensíveis: telegraphs claros, timings coerentes com a dificuldade.
- Inimigos podem ser interrompidos quando apropriado (ver regras de parry e postura).
- A recompensa por derrotá-los deve ser coerente com o risco (Crunchies, drops ocasionais).

## 3. Atributos padrão

Todo inimigo deve definir:

- Vida.
- Postura (máximo, dano recebido por fonte, recuperação).
- Dano de ataque.
- Velocidade de movimento.
- Alcance de detecção.
- Alcance de ataque.
- Padrões de ataque (telegraph, janela ativa, recuperação).
- Vulnerabilidades e resistências, quando aplicável.
- Reação a dano (hit reaction).
- Comportamento de morte.
- Recompensas.
- Efeitos sonoros.

## 4. Arquitetura técnica

**Status: CONFIRMED — componentes; implementação segue TECHNICAL_DESIGN.md**

```text
Enemy
├── Visual
├── Collision
├── Hurtbox
├── Hitbox
├── Health (HealthComponent)
├── Posture (PostureComponent)
├── Combat (ataques e telegraphs)
└── AIController (máquina de estados comportamental)
```

Estados comportamentais padrão:

```text
IDLE → DETECT → CHASE → WINDUP → ATTACK → RECOVER → (CHASE | ...)
IDLE/WINDUP/ATTACK → STAGGERED (quebra de postura)
QUALQUER → DEAD
```

Regras:

- Um inimigo não deve atacar a partir de estados inválidos.
- A morte concede recompensas exatamente uma vez.
- Não criar um único script gigante com todos os comportamentos.
- Definições de inimigos devem ser data-driven (Resources), com identificadores estáveis.

## 5. Telegraphs

**Status: CONFIRMED — requisito; formas específicas por inimigo**

- Todo ataque deve apresentar preparação legível (animação de windup, efeito visual, sinal sonoro ou combinação).
- Ataques não bloqueáveis devem ser distinguíveis visualmente dos bloqueáveis.
- O tempo de windup deve permitir reação coerente com a dificuldade e velocidade do ataque.
- **Alerta vermelho (R2 — caso 4 do gate de combate, TEST_PLAN §4.1, 12/11/2026):** reservado a **ataques fortes de chefes/minibosses**. Ataques de inimigos comuns **não** usam alerta especial e **não há som por ataque** — o telegraph atual do protótipo (windup em 2 fases + "!") permanece inalterado.

## 6. Interação com o combate de Neko

**Status: CONFIRMED — regras**

- Ataques de inimigo que acertam Neko em **parry perfeito**: não causam dano de vida, não consomem postura de Neko e causam dano de postura ao inimigo.
- Ataques em **parry normal** (janela, fora da janela perfeita): sem dano de vida, pequeno custo de postura para Neko.
- Ataques **bloqueados**: sem dano de vida, transferem pressão de postura para Neko.
- Ataques durante **i-frames de esquiva**: não causam dano.
- Ataques **não bloqueáveis** (definição por inimigo, quando aprovada): exigem esquiva ou resposta específica.

## 7. Arquétipos propostos

**Status: PROPOSED — avaliar, não implementar todos de uma vez**

| Arquétipo | Função no combate |
|---|---|
| Agressivo de curta distância | Pressão constante, ensina parry |
| Defensivo | Ensina quebra de postura e ataques carregados |
| Rápido | Ensina esquiva e leitura de timing |
| De distância | Ensina aproximação e uso de cobertura |
| Pesado | Ensina gestão de postura e paciência |
| De ataque não bloqueável | Ensina leitura de telegraphs distintos |
| De suporte | Ensina priorização de alvos |
| De padrões especiais | Variedade e desafios de reino |

## 8. Inimigo de teste do protótipo

**Status: CONFIRMED — para o protótipo técnico**

Definição funcional (valores provisórios em GAME_BALANCE.md):

- Perseguição do jogador quando detectado.
- Ciclo de ataque: windup com telegraph visual → janela ativa → recuperação punível.
- Postura própria com quebra (stagger) e recuperação.
- Reação a: ataque básico, bloqueio, parry, parry perfeito e esquiva de Neko.
- Morte com recompensa de teste (verificação de recompensa única).

### 8.1. Nota da migração 3D (05/11/2026 — ADR-012)

O inimigo de teste agora é 3D (`scenes/prototype3d/enemy_3d.tscn`): perseguição direta no plano (NavigationAgent3D entra com geometria de navegação real), telegraph "!" em Label3D + pulso emissivo no corpo, barras de vida/postura em billboards e hitbox espacial (Area3D). Estados e regras de combate são os mesmos da seção 8. Telegraphs devem permanecer legíveis a partir da câmera third-person e com lock-on ativo — validação em playtest.

### 8.2. Chefes subordinados e regras de persistência (07/11/2026 — N25/N27)

- Os dois chefes dos reinos do terror são **animais antropomórficos caninos subordinados a Ryco**: pitbull preto (Phra-Siam) e pinscher marrom-claro (Skalheim). Cada um protege um sachê.
- **Persistência:** inimigos comuns reaparecem nos pontos de descanso; inimigos especiais e chefes derrotados **permanecem derrotados** (G25).
- Ao derrotar qualquer inimigo, o dano acumulado na postura de Neko é **reduzido em 50%** (G16).

## 9. Catálogo

O catálogo de inimigos (por reino) será construído durante a produção de conteúdo, com fichas por inimigo contendo os atributos da seção 3. Nenhum inimigo definitivo foi criado.

## 10. Regras de manutenção

1. Novos inimigos exigem ficha completa antes da implementação.
2. Alterações em regras de postura/parry devem verificar impacto em todos os inimigos existentes (PROJECT_RULES.md 8.1).
3. Não duplicar lógica de resolução de combate entre inimigos.

---

# Parte II — Chefes (ex-BOSSES.md)

## 1. Objetivo

Este documento define as regras de chefes de Adventure Kitty. Nenhum chefe foi criado; a produção de chefes só deve começar após a validação do protótipo de combate.

## 2. Filosofia

**Status: CONFIRMED**

- Um chefe **não** é um inimigo com mais vida: deve testar mecânicas ensinadas ou desenvolvidas em seu reino.
- Cada chefe deve ter identidade visual própria, padrões distintos, telegraphs claros e feedback específico.
- Chefes devem exigir observação e adaptação.
- Fases adicionais somente quando justificadas.
- Janelas de recuperação e oportunidades de punição devem existir e ser legíveis.
- O confronto deve ser aprendível: mortes devem resultar em compreensão, não em frustração aleatória.

## 3. Estrutura padrão de chefe

Todo chefe deve definir:

- Identidade visual e contextual.
- Arena dedicada.
- Introdução/apresentação.
- Padrões de ataque com telegraphs.
- Fases, quando aplicável.
- Mecânica distintiva.
- Janelas de recuperação.
- Reações a dano e a parry perfeito.
- Sequência de derrota.
- Recompensas.
- Consequências narrativas.

## 4. Tipos de chefe

### 4.1. Chefes de reino (obrigatórios)

**Status: CONFIRMED — conceito; identidades OPEN**

- ~~Cada reino terá um chefe principal associado à obtenção do sachê.~~ **Q13 (12/11/2026): Kirigakure (1º) e Zuleida (4º) NÃO têm sachê** — seus chefes protegem, um uma habilidade e o outro um equipamento. **A6 (12/11/2026): o chefe de Kirigakure é Ignis, a Chama Profanada — protege uma habilidade (a da árvore de Espada); demais atributos OPEN. Zuleida: o equipamento protegido é o GANCHO (emenda D21 por G60, 28/11/2026 — PD-11 RESOLVIDA)** Os sachês recuperáveis de chefes ficam nos demais reinos e nos 2 subordinados de Ryco.
- Dificuldade compatível com a progressão esperada do jogador naquele ponto da campanha.

### 4.2. Chefes dos reinos dominados pelo terror

**Status: CONFIRMED — conceito; identidades OPEN**

- Dois chefes diferentes, em dois reinos distintos, mais difíceis e dominados pelo terror.
- Cada um protege um sachê reunido pelo antagonista.
- Neko precisa derrotá-los para recuperar os sachês.
- Devem representar desafios especialmente difíceis dentro da curva da campanha.

### 4.3. Chefes opcionais

**Status: CONFIRMED**

- Existirão chefes opcionais.
- Recompensas: melhorias permanentes de vida (corações — O5). *(Sem atributo de defesa.)*
- Não são obrigatórios para concluir a campanha.
- Balanceamento (GAME_BALANCE.md): quem os enfrenta deve ser recompensado; quem os ignora ainda conclui o jogo; a dificuldade não pode exigir as melhorias opcionais; as recompensas não podem tornar o restante da campanha trivial.
- **OPEN:** quantidade, locação e valores das recompensas.

### 4.4. Antagonista (confronto final)

**Status: CONFIRMED — conceito; identidade OPEN**

- O último sachê permanece com o antagonista no último reino.
- O confronto final deve considerar a história dos sachês, a evolução de Neko, as revelações narrativas e o domínio das mecânicas.
- Identidade, fases e mecânicas definitivas: indefinidas.

## 5. Interação com o sistema de combate

**Status: CONFIRMED — regras**

- Chefes possuem postura, com comportamento possivelmente distinto dos inimigos comuns (valores e regras OPEN).
- Parry perfeito contra chefes segue a regra confirmada: sem consumo de postura de Neko; dano de postura ao chefe.
- Quebra de postura de chefe não pode permitir derrota por sequência única injusta (regras específicas de chefe a definir).
- Ataques não bloqueáveis e não parryáveis, quando existirem, devem ser telegraphados de forma inequívoca.
- **Alerta vermelho (R2 — caso 4 do gate de combate, TEST_PLAN §4.1, 12/11/2026):** regra única em Parte I §5 (aplica-se a inimigos e chefes).

## 6. Portão de produção

**Status: CONFIRMED**

- Nenhum chefe entra em produção antes da validação do protótipo de combate.
- O primeiro chefe real entra na Vertical Slice, após o protótipo aprovado.

## 7. Catálogo

Fichas de chefes serão criadas conforme os reinos forem desenvolvidos. Estrutura de ficha: identidade, arena, padrões por fase, telegraphs, recompensas e ligação narrativa.

## 8. Regras de manutenção

1. Alterações nas regras de postura/parry devem verificar impacto nos chefes definidos.
2. A identidade dos dois chefes protetores depende da definição dos reinos dominados pelo terror (KINGDOMS.md).
3. Não definir valores numéricos de chefes sem playtest.

### Nota da migração 3D (05/11/2026 — ADR-012)

Arenas de chefe em 3D devem considerar: espaço para a câmera third-person orbitar sem clipping (SpringArm3D), legibilidade de telegraphs com lock-on ativo, distâncias de ataque coerentes com o enquadramento e posicionamento que permita flanquear. Nenhuma ficha de chefe é criada antes da validação do protótipo 3D de combate (gate mantido).
