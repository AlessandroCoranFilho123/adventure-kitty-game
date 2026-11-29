# Adventure Kitty — Items

## 0.1. GANCHO — equipamento do chefe de Zuleida (G60 — PD-11 RESOLVIDA, 28/11/2026)

**Status: CONFIRMED (spec funcional) — implementação futura (reino 4 não existe).**

| Aspecto | Definição |
|---|---|
| Aquisição | O gancho já pertence ao chefe de Zuleida (reino 4); Neko o obtém ao derrotá-lo; recompensa apresentada diretamente pela interface; SEM melhorias (funciona integralmente desde a aquisição) |
| Função | EXCLUSIVAMENTE exploração: puxa Neko até pontos de ancoragem do cenário; ao chegar, termina EM PÉ |
| Mira | Assistida: o jogo identifica pontos próximos e o jogador ESCOLHE qual usar |
| Alcance | CURTO — só pontos relativamente próximos (valor numérico por testes de gameplay — PROPOSTO) |
| Restrições | Só com Neko NO CHÃO (nada em saltos/quedas/ar); inimigos podem ser atingidos tecnicamente SEM efeito — 0 dano, não puxa inimigos nem Neko |
| Reinos | Usável em TODOS os reinos posteriores à aquisição |
| Progressão | NECESSÁRIO para a campanha (dungeons de chefes posteriores com caminhos exclusivos do gancho) e para 100% de exploração — ferramenta PERMANENTE |
| Parâmetros PROPOSTO (por testes) | alcance numérico · velocidade do deslocamento · duração da animação · distância mínima de seleção · comportamento se o ponto ficar indisponível durante a mira (não definido) |

> **Projeto:** Adventure Kitty
> **Documento:** Items
> **Versão:** 1.2
> **Última atualização:** 15/11/2026
> **Status:** Regras confirmadas + catálogo indefinido
> **Referências:** GDD.md, GAME_BALANCE.md, TECHNICAL_DESIGN.md

---

# 1. Objetivo

Este documento define as regras de itens de Adventure Kitty. O catálogo de itens ainda não existe.

# 2. Regras confirmadas

**Status: CONFIRMED**

| Regra | Definição |
|---|---|
| Inventário | Sem limite fixo de slots; uma entrada por tipo de item; quantidades acumuláveis |
| Crafting | Não existirá |
| Consumíveis | Não fazem parte do escopo inicial |
| Crunchies | Moeda do jogo — ícone oficial: **o peixe** (`ui_crunchies_icon.png`, D14/A3) |
| Itens vendáveis | Definidos por item (permissão de venda nos dados do item) |
| Identificadores | IDs estáveis independentes do nome traduzido |
| Save/load | Inventário e quantidades devem sobreviver a salvamento |

# 3. Itens conhecidos

## 3.1. Crunchies

**Status: CONFIRMED**

- Moeda principal do jogo.
- Fontes: quebrar vegetação, resolver puzzles, abrir baús, completar missões secundárias, descobrir recompensas.
- Usos: lojas (itens, equipamentos, mapas — a vida máxima só aumenta por minibosses, G13; catálogo das lojas aguarda a spec do criador).
- Perda de **exatamente 5%** do Crunchies total carregado ao morrer (G23).
- Representação consistente na UI e no inventário.

## 3.2. Espada Comum

**Status: CONFIRMED — nome oficial do criador (15/11/2026, G35)**

- **ID:** `weapon_common_sword` · **Categoria:** Armas (G21) · **Dano:** 10 (O5 — é a espada inicial).
- **Origem em jogo:** baú escondido na mata de Kirigakure (fase de abertura — G35); concedida com o banner "Espada Comum Encontrada" e o tutorial do Sabu.
- **Descrição (provisória — DIA-03):** "Uma espada simples encontrada na mata de Kirigakure."
- Enquanto Neko não a possui, o ataque fica bloqueado (G35).

## 3.2a. Chave do Santuário

**Status: CONFIRMED (G38 — implementada)**

- **ID:** `key_kirigakure` · **Categoria:** item de missão (chave)
- **Origem em jogo:** baú do santuário após derrotar os 3 inimigos (G38)
- **Função:** abre a porta 2 do santuário; **CONSUMIDA ao abrir** (PD-35 — implementado)

## 3.2b. Chave Especial

**Status: CONFIRMED (G38 — implementada)**

- **ID:** `key_kirigakure_special` · **Categoria:** item de missão (chave especial)
- **Origem em jogo:** baú após o miniboss do santuário (G38)
- **Função:** abre a porta do boss (sala do Ignis — boss entrega futura)

## 3.2c. Dispositivo de comunicação (N31)

**Status: CONFIRMED (N31 — canon; sem sprite dedicado)**

- **ID:** `com_device` · **Categoria:** item de missão
- **Origem em jogo:** entregue por Sabu durante o diálogo da casa (N31)
- **Nota:** ícone/visual a produzir pelo criador (PD família de ícones)

## 3.3. Folha seca

**Status: CONFIRMED — exemplo de item vendável**

- Coletada ao cortar ou quebrar vegetação.
- Pode ser vendida a mercadores.
- Serve como exemplo do padrão de itens vendáveis.

## 3.4. Sachês místicos

**Status: CONFIRMED**

- Dez artefatos sagrados no total, distribuídos conforme N25 (1 com Sabu, 6 em reinos, 2 com chefes subordinados, 1 com Ryco — Skalheim abriga dois).
- Itens de progressão narrativa central, não itens de inventário convencionais.
- Não podem ser vendidos, perdidos ao morrer ou descartados.
- **Formato visual (N33 — 18/11/2026):** tipo um **"pacote de Whiskas"** (sacola/pacote retangular macio) — blockout pendente (B-07 do backlog de assets).

## 3.5. Mapas

**Status: CONFIRMED**

- Itens compráveis em lojas.
- Desbloqueiam a visualização da área correspondente na interface do mapa.
- Não são necessários para explorar (LEVEL_DESIGN.md).

## 3.6. Item principal de cura — **Pílula Curativa**

**Status: CONFIRMED — sistema (G18, 07/11/2026) + valores (Q5, 12/11/2026)**

- Item principal de cura com **cargas limitadas** (referência funcional: cabaça de Sekiro).
- **Nome oficial: Pílula Curativa**; **4 cargas fixas**; cada carga cura **~40% da vida máxima** (não corações fixos).
- **Aquisição:** reino 1 (Kirigakure), no tutorial, via Sabu.
- Cargas restauradas nos pontos de descanso; uso em combate com animação e vulnerabilidade.
- Categoria: **Acessórios**. Ícone (pílula de medicamento): asset a produzir pelo criador. Aparência/efeitos visuais: OPEN. (Ficha completa no fim deste documento.)

# 4. Categorias confirmadas (G21, 07/11/2026)

**Status: CONFIRMED**

- **Armas:** espadas (alteram o dano de Neko).
- **Ferramentas:** arco (ataque à distância — G20) e futuras ferramentas de combate aprovadas; uso ilimitado com recarga alta.
- **Acessórios:** item principal de cura.
- **Itens:** objetos de missão, colecionáveis e demais itens.
- Inventário **sem limite de slots**, uma entrada por item; sem armaduras e sem atributo de defesa (O5).

A organização visual pode usar grades, categorias e filtros. A lista anterior permanece como histórico:

**Status: PROPOSED**

| Categoria | Exemplos previstos |
|---|---|
| Armas | Espada (inicial); machado (futuro) |
| Equipamentos | Itens que influenciam dano ou vida (sem atributo de defesa — O5) |
| Ferramentas de exploração | Itens que liberam áreas inacessíveis |
| Itens de missão | Objetos de missões secundárias |
| Itens vendáveis | Folha seca e similares |
| Mapas | Mapas de áreas e reinos |
| Melhorias permanentes | Aumentos de vida e dano (sem defesa — O5) |

A classificação final acompanhará os itens efetivamente criados.

# 5. Estrutura de dados

**Status: CONFIRMED — diretrizes**

- Itens definidos como Resources data-driven, com ID estável (`item_dry_leaf`, `item_crunchies` — exemplo na nomenclatura atual; moeda **Crunchies** — a chave de save é `crunchies` desde a v4 (a `kibble` foi REMOVIDA; P3/G48 revoga a compatibilidade — D14/A3); IDs legados, se existirem em dados reais, recebem nota de legado sem renomear — D18 —, `map_kingdom_01`).
- Campos mínimos por item: ID, categoria, nome (localizável), descrição (localizável), empilhável (sim/não), quantidade máxima (quando aplicável), permissão de venda e preço base.
- Dados de item não devem ser duplicados em múltiplos scripts.
- Segurança numérica: quantidades com limites definidos e tratamento seguro de overflow.

# 6. Equipamentos

**Status: CONFIRMED — existência; sistema detalhado OPEN**

- Equipamentos serão comprados, encontrados ou recebidos como recompensa.
- Equipamentos raros ou melhores devem vir principalmente por compra (podem existir exceções).
- Podem influenciar dano, vida e outros atributos aprovados (sem atributo de defesa — O5).
- **OPEN:** slots, categorias definitivas e sistema de modificadores.

# 7. Regras de manutenção

1. Todo item novo entra neste documento com ficha completa e ID estável.
2. Não implementar consumíveis ou crafting sem aprovação explícita.
3. Permissões de venda ficam nos dados do item, não em lógica de loja espalhada.


# Item de cura — Pílula Curativa (Q5, 12/11/2026)

- **Nome oficial:** Pílula Curativa.
- **Categoria:** Acessórios (G21).
- **Mecânica:** 4 cargas fixas; cada carga cura ~40% da vida máxima; usável
  em combate com vulnerabilidade; cargas restauradas nos pontos de descanso.
- **Aquisição:** reino 1 (Kirigakure), no tutorial, via Sabu.
- **Ícone:** pílula de medicamento (pixel art no padrão dos sprites do
  criador) — **asset a produzir/fornecer** (não criado por IA).
