# Adventure Kitty — Enemies

> **Projeto:** Adventure Kitty
> **Documento:** Enemies
> **Versão:** 1.0
> **Última atualização:** 04/11/2026
> **Status:** Arquitetura definida + catálogo indefinido
> **Referências:** GDD.md, TECHNICAL_DESIGN.md, GAME_BALANCE.md, BOSSES.md

---

# 1. Objetivo

Este documento define a arquitetura de inimigos de Adventure Kitty. O catálogo de inimigos por reino ainda não existe; este documento registra padrões que todos os inimigos devem seguir.

# 2. Filosofia de design

**Status: CONFIRMED**

- Inimigos devem ensinar e testar as mecânicas de combate.
- Cada inimigo deve possuir identidade própria de comportamento — não diferenciação apenas por vida e dano.
- Padrões de ataque devem ser compreensíveis: telegraphs claros, timings coerentes com a dificuldade.
- Inimigos podem ser interrompidos quando apropriado (ver regras de parry e postura).
- A recompensa por derrotá-los deve ser coerente com o risco (Crunchies, occasional drops).

# 3. Atributos padrão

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

# 4. Arquitetura técnica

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

# 5. Telegraphs

**Status: CONFIRMED — requisito; formas específicas por inimigo**

- Todo ataque deve apresentar preparação legível (animação de windup, efeito visual, sinal sonoro ou combinação).
- Ataques não bloqueáveis devem ser distinguíveis visualmente dos bloqueáveis.
- O tempo de windup deve permitir reação coerente com a dificuldade e velocidade do ataque.
- **Alerta vermelho (R2 — caso 4 do COMBAT_GATE, 12/11/2026):** reservado a **ataques fortes de chefes/minibosses**. Ataques de inimigos comuns **não** usam alerta especial e **não há som por ataque** — o telegraph atual do protótipo (windup em 2 fases + "!") permanece inalterado.

# 6. Interação com o combate de Neko

**Status: CONFIRMED — regras**

- Ataques de inimigo que acertam Neko em **parry perfeito**: não causam dano de vida, não consomem postura de Neko e causam dano de postura ao inimigo.
- Ataques em **parry normal** (janela, fora da janela perfeita): sem dano de vida, pequeno custo de postura para Neko.
- Ataques **bloqueados**: sem dano de vida, transferem pressão de postura para Neko.
- Ataques durante **i-frames de esquiva**: não causam dano.
- Ataques **não bloqueáveis** (definição por inimigo, quando aprovada): exigem esquiva ou resposta específica.

# 7. Arquétipos propostos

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

# 8. Inimigo de teste do protótipo

**Status: CONFIRMED — para o protótipo técnico**

Definição funcional (valores provisórios em GAME_BALANCE.md):

- Perseguição do jogador quando detectado.
- Ciclo de ataque: windup com telegraph visual → janela ativa → recuperação punível.
- Postura própria com quebra (stagger) e recuperação.
- Reação a: ataque básico, bloqueio, parry, parry perfeito e esquiva de Neko.
- Morte com recompensa de teste (verificação de recompensa única).

## 8.2. Chefes subordinados e regras de persistência (07/11/2026 — N25/N27)

- Os dois chefes dos reinos do terror são **animais antropomórficos caninos subordinados a Ryco**: pitbull preto (Phra-Siam) e pinscher marrom-claro (Skalheim). Cada um protege um sachê.
- **Persistência:** inimigos comuns reaparecem nos pontos de descanso; inimigos especiais e chefes derrotados **permanecem derrotados** (G25).
- Ao derrotar qualquer inimigo, o dano acumulado na postura de Neko é **reduzido em 50%** (G16).

# 9. Catálogo

O catálogo de inimigos (por reino) será construído durante a produção de conteúdo, com fichas por inimigo contendo os atributos da seção 3. Nenhum inimigo definitivo foi criado.

# 10. Regras de manutenção

1. Novos inimigos exigem ficha completa antes da implementação.
2. Alterações em regras de postura/parry devem verificar impacto em todos os inimigos existentes (PROJECT_RULES.md 8.1).
3. Não duplicar lógica de resolução de combate entre inimigos.

## 8.1. Nota da migração 3D (05/11/2026 — ADR-012)

O inimigo de teste agora é 3D (`scenes/prototype3d/enemy_3d.tscn`): perseguição direta no plano (NavigationAgent3D entra com geometria de navegação real), telegraph "!" em Label3D + pulso emissivo no corpo, barras de vida/postura em billboards e hitbox espacial (Area3D). Estados e regras de combate são os mesmos da seção 8. Telegraphs devem permanecer legíveis a partir da câmera third-person e com lock-on ativo — validação em playtest.
