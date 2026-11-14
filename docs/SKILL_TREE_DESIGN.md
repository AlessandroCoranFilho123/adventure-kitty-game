# Adventure Kitty — Árvore de Habilidades (Especificação)

> **Projeto:** Adventure Kitty
> **Documento:** Árvore de habilidades — habilidades, custos, desbloqueios e conflitos
> **Versão:** 1.0
> **Última atualização:** 13/11/2026
> **Status:** Habilidades CONFIRMED pelo criador (12/11/2026); efeitos numéricos/pré-requisitos OPEN; conflitos estruturais → PENDING_DECISIONS
> **Referências:** DECISIONS.md (A5/D20, A6/D21, R1), GDD.md 8.4, GAME_BALANCE.md, UI_UX.md, PENDING_DECISIONS.md

## 1. Visão geral

A árvore de habilidades possui **exatamente três ramificações** — **Espada**, **Postura (postura e defesa)** e **Movimentação** — com **10 habilidades cada (30 no total)** (A5/D20). A 4ª ramificação "Habilidades especiais" foi removida de G24; as habilidades "X01–X10" não existem e não são canon.

## 2. Acesso e interface

**CONFIRMED (R1):**

- A árvore só pode ser aberta em **pontos de descanso** (G25). Não aparece no inventário; não se gasta pontos fora deles.
- Progressão: XP → nível → **1 ponto de habilidade por nível**; habilidades custam **1 a 3 pontos**; **sem redefinição**; **todas as 30 adquiríveis em uma única campanha**.
- Curva de XP: **não definida — não inventar** (depende do orçamento de XP da campanha). Inimigo fraco: 10 XP é o valor atual de referência (Q8; faixa 8–15).
- Crunchies: separados da progressão; 2× XP somente em eventos que dão XP (G23/Q7).

**Referência visual (criador, 13/11/2026):** árvore de habilidades de Sekiro — nós conectados por linhas, painel lateral com detalhes da habilidade selecionada, navegação por abas. A composição da interface será avaliada contra esta referência pelo criador (aprovação estilo PD-02 quando implementada).

**PROPOSTO (recomendação técnica — não decisão):** bloqueadas aparecem visualmente bloqueadas e sem interação; estados visuais distintos (adquirida/disponível/bloqueada); descrição, efeito, custo e requisitos visíveis ao selecionar; compra com confirmação; pontos disponíveis sempre visíveis; compra negada sem pontos/pré-requisitos; estado preservado no save.

## 3. Progressão

- XP → nível → **1 ponto de habilidade por nível**; custos **1–3 pontos**; **sem redefinição**; **todas as 30 adquiríveis em uma única campanha** (A5).
- Desbloqueios (A6): **Espada** ao derrotar **Ignis** (1º reino, com **E01 concedida de graça**); **Postura** e **Movimentação** no 2º reino (Ourobor); após Ourobor, as três árvores melhoráveis em **qualquer ponto de descanso**.
- Curva de XP: **OPEN**.
- Orçamento de pontos: cada árvore custa **18 pontos** (30 habilidades, 54 no total); como E01 é concedida de graça, **53 pontos precisam ser gastos**.
- **Nível máximo derivado de Q8** (teto = pontos necessários + 1) = **54** — derivado, **a confirmar pelo criador (PENDING)**.

## 4. Árvore de Espada (10 habilidades — 18 pontos)

Foco: eficiência ofensiva e mais possibilidades em combate.

| ID | Habilidade | Efeito | Custo |
|---|---|---|---|
| E01 | Lâmina Aprimorada | Aumenta permanentemente o dano básico da espada. **Concedida de graça ao derrotar Ignis (A6).** | 1 (não cobrado) |
| E02 | Golpe Duplo | Segundo corte rápido após um ataque básico. | 1 |
| E03 | Sequência Cortante | Combo de três ataques consecutivos. | 2 |
| E04 | Finalização Pesada | O último ataque de um combo causa dano adicional. | 2 |
| E05 | Ataque Carregado Aprimorado | Aumenta o dano do ataque carregado. | 1 |
| E06 | Carregamento Rápido | Reduz o tempo para carregar o ataque pesado. | 2 |
| E07 | Corte Perfurante | Ataque carregado causa dano adicional contra inimigos com muita postura. | 3 |
| E08 | Contra-ataque | Após parry perfeito, permite um ataque especial de resposta. | 3 |
| E09 | Alcance da Lâmina | Aumenta ligeiramente o alcance dos ataques. | 1 |
| E10 | Corte Ascendente | Ataque vertical capaz de atingir inimigos em posições diferentes. | 2 |

## 5. Árvore de Postura e defesa (10 habilidades — 18 pontos)

Foco: recompensar o domínio do parry, reduzir vulnerabilidade defensiva e melhorar o controle do combate.

| ID | Habilidade | Efeito | Custo |
|---|---|---|---|
| P01 | Postura Resiliente | Aumenta a postura máxima de Neko. **⚠ conflito com O5/G13 — ver §8.** | 2 |
| P02 | Recuperação Acelerada | Aumenta a velocidade de recuperação natural da postura. | 2 |
| P03 | Defesa Eficiente | Reduz o custo de postura ao bloquear ataques. | 1 |
| P04 | Parry Devastador | Parry perfeito causa mais dano de postura ao inimigo. | 2 |
| P05 | Parry Consecutivo | Parrys perfeitos consecutivos aumentam progressivamente o dano de postura. | 3 |
| P06 | Defesa Imóvel | Recupera postura mais rápido enquanto defende sem receber ataques. | 1 |
| P07 | Defesa Concentrada | Reduz o custo de postura de ataques pesados bloqueados. | 2 |
| P08 | Equilíbrio | Reduz o tempo de recuperação após uma quebra de postura. | 1 |
| P09 | Última Resistência | Com vida baixa, a recuperação de postura aumenta. | 3 |
| P10 | Mestre da Defesa | Recupera parcialmente a postura ao derrotar inimigos. **⚠ sobreposição com G16 — ver §8.** | 1 |

## 6. Árvore de Movimentação (10 habilidades — 18 pontos)

Foco: mobilidade, esquivas, posicionamento e exploração.

| ID | Habilidade | Efeito | Custo |
|---|---|---|---|
| M01 | Passos Leves | Aumenta ligeiramente a velocidade de movimentação. | 1 |
| M02 | Esquiva Aprimorada | Aumenta a distância percorrida na esquiva. | 2 |
| M03 | Recuperação Rápida | Reduz o tempo de recuperação após uma esquiva. | 1 |
| M04 | Esquiva Ofensiva | Permite atacar imediatamente após uma esquiva. | 3 |
| M05 | Passo Lateral | Desbloqueia uma esquiva lateral mais rápida. **⚠ sobreposição com G19 — ver §8.** | 2 |
| M06 | Passo Reverso | Melhora a esquiva para trás. | 1 |
| M07 | Perseguição | Após um ataque inimigo errar, Neko avança mais rápido em direção ao alvo. | 2 |
| M08 | Movimento Fluido | Reduz os intervalos de recuperação entre corrida, salto e esquiva. | 2 |
| M09 | Esquiva em Sequência | Permite duas esquivas consecutivas antes da recuperação. | 3 |
| M10 | Distância Segura | Aumenta ligeiramente a distância da esquiva ao se afastar de um inimigo. | 1 |

## 7. Pré-requisitos e desbloqueios

- **CONFIRMADO:** apenas E01 — concedida ao derrotar Ignis e abre a árvore de Espada (A6).
- **OPEN/PENDING:** dependências entre habilidades, ordem interna de cada árvore, requisitos de reino — **não definidos pelo criador. Não inventar.**

## 8. Balanceamento, conflitos e critérios de teste

**Conflitos a reportar (habilidades CONFIRMED pelo criador, com conflito estrutural pendente — não resolver por conta própria):**

1. **P01 Postura Resiliente** ("aumenta a postura máxima") **× O5/G13/GAME_BALANCE §2**: postura máxima de Neko é **fixa em 60, sem progressão**. Resolver exige decisão do criador.
2. **P10 Mestre da Defesa** ("recupera parcialmente a postura ao derrotar inimigos") **× G16**: ao derrotar qualquer inimigo o dano acumulado **já é reduzido em 50%** — o que a habilidade acrescenta ao efeito-base?
3. **M05 Passo Lateral** ("esquiva lateral mais rápida") **× G19**: a esquiva **já é em 8 direções** relativas à câmera.
4. **P03 Defesa Eficiente** (reduz custo de bloqueio) × O5: compatível **somente se** O5 admitir modificação por habilidade — confirmar.

**Faixas de custo (criador):** 1 ponto = básica; 2 = intermediária; 3 = avançada. Efeitos numéricos: **OPEN — não inventar.**

**Cuidados de design (do criador, PROPOSTO/OPEN):** limitar habilidades puramente numéricas; parry não pode eliminar a exigência de habilidade; cura não pode trivializar o combate; arco é complementar; exploração não pode ser obrigatória para conteúdo essencial; risco de obsolescência de mecânicas fundamentais (recuperação rápida demais, esquiva em sequência invulnerável demais, carregado substituindo os ataques normais).

**Critérios de teste:** quando implementadas, cada habilidade entra na suíte de regras com comportamento verificável e no playtest de sensação.

## 9. Integração com sistemas

- **Crunchies:** 2× XP somente em eventos que dão XP (G23/Q7); fontes diretas sem XP (vegetação/baús/venda) não interagem com a progressão de nível.
- **Inimigos/minibosses/chefes:** fontes de XP (inimigos 10 XP de referência — Q8; minibosses e chefes: valores a definir junto com a spec de lojas).
- **Pontos de descanso (G25):** único acesso à árvore; também restauram cargas da Pílula Curativa (Q5/G18) e salvam (G30).
- **Salvamento:** estado das árvores (habilidades adquiridas, pontos disponíveis, nível) persistido no schema de saves — a incluir na próxima iteração do schema (TECHNICAL_DESIGN 13).
