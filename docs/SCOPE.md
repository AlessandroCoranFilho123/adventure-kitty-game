# Adventure Kitty — Project Scope

> **Projeto:** Adventure Kitty  
> **Documento:** Project Scope  
> **Versão:** 1.2  
> **Última atualização:** 15/11/2026  
> **Status:** Em desenvolvimento  
> **Referências:** PRODUCT_DEFINITION.md, GDD.md, ROADMAP.md

---

# 1. Objetivo

Este documento define os limites de desenvolvimento de Adventure Kitty.

Seu propósito é estabelecer:
- O que faz parte do produto.
- O que é obrigatório para a versão inicial.
- O que é opcional.
- O que está fora do escopo.
- O que depende de aprovação.
- Quais funcionalidades devem ser priorizadas.
- Como controlar o crescimento do projeto.

Adventure Kitty possui uma proposta relativamente ampla, envolvendo dez reinos, combate técnico, exploração, narrativa, progressão, chefes e diversos sistemas.

Por isso, controlar o escopo é fundamental para garantir que o projeto possa ser concluído com os recursos disponíveis.

# 2. Restrições do projeto

| Restrição | Definição |
|---|---|
| Orçamento | R$ 0,00 |
| Prazo | Sem prazo definido |
| Desenvolvedor | Desenvolvimento independente assistido por IA |
| Engine | Godot 4.7.2 Stable (baseline CONFIRMED — ADR-001) |
| Linguagem | GDScript |
| Plataforma inicial | Windows 10 22H2 ou superior (validação pendente) |
| Modo | Single-player |
| Conectividade | Offline |
| Distribuição | ~~Steam/itch.io~~ Pública — site próprio (vercel) e repositório GitHub público (https://github.com/AlessandroCoranFilho123/adventure-kitty) (N34) — gratuito |
| Modelo comercial | ~~Premium~~ Gratuito (N34) — sem venda, sem preço, sem microtransações |
| Microtransações | Não haverá |
| Campanha | Menos de 30 horas como objetivo |
| Idioma inicial | Português brasileiro |

## 2.1. Consequências das restrições

O desenvolvimento deverá priorizar:
- Ferramentas gratuitas.
- Sistemas reutilizáveis.
- Arquitetura simples e sustentável.
- Produção gradual de conteúdo.
- Reaproveitamento inteligente de recursos.
- Testes frequentes.
- Controle rigoroso de funcionalidades adicionais.

Não existe prazo obrigatório, mas isso não significa que o projeto deva crescer indefinidamente.

A ausência de prazo permite priorizar qualidade, não abandonar o controle de escopo.

# 3. Definição das versões

O projeto será dividido em quatro níveis de escopo.

| Nível | Descrição |
|---|---|
| Prototype | Validação das mecânicas fundamentais |
| Vertical Slice | Pequena experiência representativa do produto |
| ~~Initial Release — Jogo comercial completo~~ | Versão final = campanha principal (R3, 12/11/2026 — A4/D15) |
| ~~Post-launch~~ | Sem distribuição pública (N34) — correções para uso pessoal |

Cada nível deverá possuir critérios próprios de conclusão.

Não considerar uma funcionalidade do jogo completo como obrigatória no primeiro protótipo.

# 4. Escopo do protótipo

<badge color="success">Prioridade máxima</badge>

## 4.1. Objetivo

Validar se o combate de Adventure Kitty funciona de maneira satisfatória antes de investir na produção dos dez reinos.

O protótipo deverá responder principalmente a uma pergunta:

**O combate de Neko, especialmente o sistema de postura e parry, é divertido, responsivo e tecnicamente viável?**

## 4.2. Funcionalidades obrigatórias

| Sistema | Funcionalidade |
|---|---|
| Player | Neko controlável |
| Movimento | 3D relativo à câmera |
| Câmera | Third-person com lock-on (ADR-012) |
| Colisão | Colisão com cenário |
| Animação | Idle e movimentação |
| Combate | Ataque básico com espada |
| Combate | Hitboxes e hurtboxes |
| Defesa | Bloqueio |
| Defesa | Parry |
| Defesa | Parry perfeito |
| Defesa | Esquiva |
| Defesa | Invulnerability frames |
| Postura | Postura de Neko |
| Postura | Postura do inimigo |
| Inimigos | Um inimigo de teste |
| IA | Telegraph de ataques |
| Feedback | Efeitos básicos de impacto |
| Ambiente | Arena de testes |

## 4.3. Funcionalidades adiadas

Não fazem parte do primeiro protótipo:
- Os dez reinos.
- Campanha narrativa.
- Sistema completo de inventário.
- Lojas.
- Economia completa.
- Missões.
- Sistema de diálogos.
- Chefes completos.
- Fast travel.
- Mapas compráveis.
- Sistema completo de salvamento.
- Progressão definitiva.
- Equipamentos.
- Múltiplas armas.

## 4.4. Critérios de conclusão

O protótipo será considerado concluído quando:

1. Neko se movimentar corretamente de forma relativa à câmera.
2. A câmera apresentar enquadramento adequado.
3. Os ataques funcionarem corretamente.
4. As hitboxes corresponderem às animações.
5. O inimigo apresentar ataques compreensíveis.
6. O bloqueio funcionar.
7. O parry funcionar.
8. O parry perfeito for distinguível do bloqueio normal.
9. O parry perfeito não consumir postura de Neko.
10. O parry perfeito reduzir a postura do inimigo.
11. A esquiva funcionar com i-frames.
12. A postura puder ser reduzida e recuperada.
13. A quebra de postura puder ser testada.
14. O combate possuir feedback visual e sonoro.
15. Não existirem erros críticos que impeçam a experiência de teste.

A conclusão do protótipo não significa que o balanceamento definitivo esteja aprovado.

# 5. Escopo da Vertical Slice

## 5.1. Objetivo

A Vertical Slice deverá demonstrar uma pequena parte de Adventure Kitty com qualidade próxima à pretendida para o produto final.

Ela deverá validar não apenas o combate, mas também a integração entre narrativa, exploração, arte, áudio e sistemas.

## 5.2. Conteúdo obrigatório

### Personagens
- Neko.
- Sabu.
- Pelo menos um NPC adicional.

### Combate
- Sistema de combate funcional.
- Postura.
- Parry.
- Parry perfeito.
- Esquiva.
- Dois ou três tipos de inimigos.
- Um mini-chefe ou chefe.

### Exploração
- Uma pequena região explorável.
- Caminhos alternativos.
- Pelo menos um segredo.
- Um puzzle ambiental.
- Uma pequena dungeon ou área de desafio.

### Progressão
- Um equipamento.
- Uma melhoria permanente.
- Crunchies.
- Uma loja ou vendedor.

### Narrativa
- Apresentação de Neko.
- Apresentação de Sabu.
- Introdução ao mundo.
- Uma sequência narrativa ou cutscene.
- Diálogos funcionais.

### Interface
- HUD.
- Vida em corações com metades (O5).
- Barra de postura.
- Inventário básico.
- Interface de interação.
- Interface de loja.

### Áudio
- Música ambiente.
- Efeitos de combate.
- Efeitos de parry.
- Efeitos de interface.

### Técnico
- Save/load funcional.
- Configurações básicas.
- Build executável para Windows.

## 5.3. Critérios de aprovação

A Vertical Slice deverá demonstrar:

- Qualidade visual consistente.
- Combate satisfatório.
- Exploração interessante.
- Integração dos sistemas.
- Interface compreensível.
- Ausência de bugs críticos.
- Desempenho adequado.
- Identidade própria.

A Vertical Slice deverá ser avaliada antes de iniciar a produção em larga escala dos dez reinos.

# 6. Escopo do jogo completo — ~~Initial Release~~ versão de referência (R3/D15)

~~A versão comercial inicial deverá conter...~~ (A4/D15: sem versão comercial — o escopo abaixo descreve a experiência-alvo da **versão final**: campanha principal completa, R3).

## 6.1. Personagem

**Status: IN SCOPE**

- Neko como personagem jogável.
- Movimento 3D relativo à câmera.
- Animações 3D por esqueleto (quando o pipeline de modelos entrar).
- Espada como arma principal.
- Ataques básicos.
- Ataques carregados.
- Ataques à distância.
- Bloqueio.
- Parry.
- Parry perfeito.
- Esquiva.
- Sistema de vida.
- Sistema de postura.
- Progressão de atributos.
- Equipamentos.

O machado é uma possibilidade futura e não é obrigatório para a versão final (R3).

## 6.2. Combate

**Status: IN SCOPE**

- Hitboxes e hurtboxes.
- Ataques direcionais.
- Tipos de dano.
- Comportamento de inimigos.
- Telegraphs.
- Postura.
- Quebra de postura.
- Feedback visual.
- Feedback sonoro.
- Combates contra chefes.

As regras definitivas deverão ser estabelecidas durante o protótipo e a Vertical Slice.

## 6.3. Mundo

**Status: IN SCOPE**

- Dez reinos.
- Dez sachês místicos, distribuídos conforme a estrutura narrativa (N25/DECISIONS.md): 1 com Sabu + 6 encontrados nos reinos + 3 com o grupo de Ryco — não existe correspondência de um sachê por reino (o reino final, Skalheim, possui dois). **Q13 (12/11/2026): Kirigakure (1º) e Oásis de Zuleida (4º) ficam sem sachê — seus chefes protegem, **um uma habilidade e o outro um equipamento**; A6/D21 (12/11/2026): Ignis protege a habilidade, Zuleida o equipamento (qual item: PD-11).**
- NPCs.
- Lojas.
- Vendedores ambulantes.
- Áreas secretas.
- Puzzles.
- Dungeons ou áreas de desafio.
- Caminhos alternativos.
- Pontos de descanso ou checkpoints, conforme sistema definitivo.

Os dez reinos devem ser produzidos de forma gradual, utilizando sistemas reutilizáveis.

## 6.4. Narrativa

**Status: IN SCOPE**

- Neko.
- Sabu.
- Os dez anciões, conforme a narrativa estabelecida.
- Os dez sachês.
- O antagonista.
- Os dois reinos dominados pelo terror.
- Os dois chefes responsáveis por proteger sachês recuperáveis.
- O confronto final.
- A história principal.
- Diálogos.
- Cutscenes.
- Missões secundárias.

A identidade detalhada dos personagens e a distribuição completa dos acontecimentos ainda precisam ser definidas.

## 6.5. Progressão

**Status: IN SCOPE**

Progressão horizontal:
- Novas armas, se aprovadas.
- Novas habilidades.
- Novos equipamentos.
- Ferramentas de exploração.
- Acesso a novas áreas.

Progressão vertical:
- Aumento de vida (corações — O5).
- Aumento de dano.

*(Sem atributo de defesa nem progressão de postura — O5.)*

## 6.6. Economia

**Status: IN SCOPE**

- Crunchies.
- Coleta de recursos.
- Baús.
- Recompensas de puzzles.
- Recompensas de missões.
- Lojas.
- Vendedores ambulantes.
- Compra de equipamentos.
- Compra de melhorias.
- Compra de mapas.
- Venda de determinados itens.

## 6.7. Inventário

**Status: IN SCOPE**

- Inventário sem limite fixo de slots.
- Uma entrada por tipo de item.
- Quantidades acumuláveis.
- Organização por categorias, conforme necessidade.
- Gerenciamento de equipamentos.

Não haverá crafting (fora do escopo confirmado).

Consumíveis também não fazem parte do escopo confirmado.

## 6.8. Exploração e mapas

**Status: IN SCOPE**

- Exploração sem necessidade de possuir mapas.
- Compra de mapas para desbloquear sua visualização.
- Registro das áreas exploradas.
- Porcentagem de exploração.
- Caminhos alternativos.
- Segredos.
- Ferramentas de exploração.
- Fast travel entre reinos.

## 6.9. Chefes

**Status: IN SCOPE**

- Chefes obrigatórios.
- Chefes opcionais.
- Chefes dos dois reinos dominados pelo terror.
- Antagonista como confronto final.

Chefes opcionais concederão melhorias permanentes de vida (corações — O5). Sem atributo de defesa.

A campanha deverá ser concluível sem derrotar todos os chefes opcionais.

## 6.10. Salvamento

**Status: IN SCOPE**

- Save/load local.
- Persistência de progresso.
- Persistência de inventário.
- Persistência de equipamentos.
- Persistência de melhorias.
- Persistência de mapas.
- Persistência de exploração.
- Persistência de missões.
- Persistência dos sachês.
- Persistência dos desbloqueios de viagem rápida.

A implementação deverá contemplar integridade e compatibilidade entre versões do jogo.

## 6.11. Interface e configurações

**Status: IN SCOPE**

- Menu principal.
- HUD.
- Inventário.
- Mapa.
- Lojas.
- Diálogos.
- Missões.
- Configurações.
- Menu de pausa.
- Tela de morte.
- Tela de conclusão.

Os detalhes visuais deverão ser documentados em `UI_UX.md`.

## 6.12. Áudio

**Status: IN SCOPE**

- Trilha sonora.
- Música dos reinos.
- Música de chefes.
- Efeitos de combate.
- Efeitos de interface.
- Ambiência.
- Efeitos de interação.

Todos os recursos deverão possuir **licença verificada e registrada, critério conservador (Q21)** — uso público (N34) não elimina o registro.

# 7. Funcionalidades opcionais

As seguintes funcionalidades não são obrigatórias, mesmo que possam ser interessantes.

| Funcionalidade | Status |
|---|---|
| Machado como arma jogável | FUTURE |
| Novas armas além da espada | FUTURE |
| Consumíveis temporários | FUTURE |
| Sistema avançado de equipamentos | FUTURE |
| New Game Plus | FUTURE |
| Conteúdo adicional após a campanha | FUTURE |
| Novas missões secundárias pós-campanha | FUTURE |
| Novos modos de jogo | FUTURE |
| ~~Port para outras plataformas~~ | OUT OF SCOPE (N34 — jogo gratuito, sem distribuição comercial paga) |
| ~~Conquistas Steam~~ | OUT OF SCOPE (A4/D15) |
| ~~Suporte a outros idiomas~~ | OUT OF SCOPE (D16/A1 — apenas pt-BR) |
| Estatísticas avançadas de campanha | FUTURE |

Esses itens só deverão entrar no escopo após avaliação de impacto e aprovação.

# 8. Fora do escopo

As funcionalidades abaixo não fazem parte da proposta atual.

| Funcionalidade | Motivo |
|---|---|
| Multiplayer | Não faz parte da visão single-player |
| Co-op | Não faz parte do escopo |
| PvP | Não faz parte da proposta |
| Microtransações | Modelo premium sem microtransações |
| ~~Anúncios~~ | OUT OF SCOPE (N34 — jogo gratuito, sem anúncios) |
| Gacha | Não faz parte do design |
| Crafting | Explicitamente descartado |
| Serviços online obrigatórios | Jogo offline |
| ~~Economia com dinheiro real~~ | OUT OF SCOPE (N34 — jogo gratuito, sem monetização) |
| Conteúdo competitivo online | Fora da proposta |
| Ranking global obrigatório | Sem necessidade no produto atual |

Uma mudança nessas decisões exige revisão formal do escopo e aprovação do criador.

# 9. Conteúdo mínimo da versão final (R3)

O jogo completo deverá possuir:

| Categoria | Quantidade ou requisito |
|---|---|
| Reinos | 10 |
| Sachês místicos | 10 |
| Sachês por reino | Distribuição por N25/Q13/R6 — Kirigakure e Zuleida sem sachê; Skalheim com dois; chefes dos demais reinos com sachê guardam um cada |
| Protagonistas jogáveis | 1 |
| Modo de jogo | Single-player |
| Idioma inicial | Português brasileiro |
| Arma principal | Espada |
| Chefes opcionais | Sim |
| Chefes obrigatórios | Conforme estrutura da campanha |
| Reinos dominados pelo terror | 2 |
| Chefes que protegem sachês do antagonista | 2 |
| Sachê com o antagonista | 1 |
| Dificuldade | Única |
| Fast travel | Sim |
| Mapas compráveis | Sim |
| Crafting | Não |

A quantidade total de inimigos, NPCs, dungeons, puzzles, chefes e missões ainda não está definida.

Não inventar metas quantitativas sem análise de produção.

# 10. Critérios de prioridade

Toda nova funcionalidade deverá ser avaliada considerando:

1. Impacto sobre a experiência central.
2. Necessidade para a campanha.
3. Complexidade de implementação.
4. Custo de produção de assets.
5. Quantidade de animações necessárias.
6. Necessidade de balanceamento.
7. Impacto sobre a manutenção.
8. Compatibilidade com o orçamento.
9. Risco de atrasar sistemas fundamentais.

## 10.1. Classificação

| Prioridade | Significado |
|---|---|
| P0 | Essencial para o próximo marco de desenvolvimento |
| P1 | Necessária para o produto completo |
| P2 | Melhoria relevante, mas não bloqueante |
| P3 | Opcional ou futura |

## 10.2. Prioridades atuais

| Funcionalidade | Prioridade |
|---|---|
| Movimento de Neko | P0 |
| Combate básico | P0 |
| Postura | P0 |
| Parry perfeito | P0 |
| Esquiva | P0 |
| Inimigo de teste | P0 |
| Câmera e enquadramento | P0 |
| Vertical Slice | P0 após protótipo |
| Inventário | P1 |
| Economia | P1 |
| Progressão | P1 |
| Mapas | P1 |
| Salvamento | P1 |
| Fast travel | P1 |
| Dez reinos | P1 |
| Campanha narrativa | P1 |
| Chefes opcionais | P1 |
| Esquiva/dash (Shift) | Implementada no protótipo (G19) |
| Item de cura com cargas | P0 — sistema confirmado (G18) |
| Pontos de descanso e fast travel | P0 — sistema confirmado (G25–G27) |
| XP, níveis e árvore de habilidades | P0 — sistema confirmado (G22/G24); **D20: três ramificações, 30 habilidades; A6: Espada via Ignis (1º reino)**; spec em SKILL_TREE_DESIGN.md; efeitos/custos finais e lojas aguardam o criador |
| Traversal (pulo/escalada/natação) | P1 — confirmado (G32), não implementado |
| Machado | P3 |
| New Game Plus | P3 |
| Multiplayer | OUT OF SCOPE |

## 10.3. Riscos da migração 3D (ADR-012)

Registrados em 05/11/2026 — a migração para 3D amplia riscos de produção sem ampliar o escopo de conteúdo:

| Risco | Impacto | Mitigação |
|---|---|---|
| Produção de modelos/ambientes 3D com orçamento zero | Alto | ~~Estilo definitivo em aberto (O26)~~ **G39: cel shading WW (encerra O26)**; placeholders legíveis; ferramentas gratuitas (Blender CONFIRMADO — PR19); ~~IA assistindo concept~~ (P1/Q20 deprecado) |
| Animação 3D (rigging + conjunto de animações) | Alto | Foco em animações essenciais de combate primeiro; AnimationTree só com modelos reais |
| Câmera third-person com qualidade (colisão, legibilidade, conforto) | Médio | SpringArm3D nativo; playtest obrigatório; parâmetros configuráveis |
| Leitura de telegraphs a partir da câmera 3D | Médio | Validar em playtest com múltiplos ângulos e lock-on |
| Desempenho 3D em GPUs antigas (Compatibility) | Médio | ADR-003 CONFIRMED (Q19 — sem migração preventiva); gate de medição em hardware = O24 |
| Reaprendizado de ferramentas (desenvolvedor individual) | Médio | Sem prazo; fases com entregáveis verificáveis |

A quantidade de conteúdo planejada (dez reinos, duração, chefes) **não muda** com a migração — apenas o custo unitário por asset aumenta.

# 11. Controle de mudanças

## 11.1. Regra geral

Nenhuma funcionalidade nova deverá ser adicionada automaticamente ao escopo.

Antes de incluir uma nova ideia, avaliar:

- Qual problema ela resolve?
- Ela melhora a experiência central?
- É necessária para a campanha?
- Existe uma solução mais simples?
- Qual o custo técnico?
- Qual o custo de produção de arte e áudio?
- Quais sistemas existentes serão afetados?
- Qual o impacto sobre o balanceamento?
- O que deverá ser adiado para acomodá-la?

## 11.2. Processo de aprovação

Uma nova funcionalidade deverá seguir este processo:

1. Registrar a ideia.
2. Classificar como `PROPOSED`.
3. Avaliar impacto.
4. Estimar complexidade.
5. Identificar dependências.
6. Avaliar riscos.
7. Apresentar recomendação.
8. Aguardar aprovação.
9. Atualizar documentação.
10. Implementar somente após aprovação.

## 11.3. Proibição de expansão silenciosa

A IA não deverá adicionar funcionalidades ao projeto apenas porque parecem interessantes.

Não transformar:
- Ideias de conversa em requisitos.
- Exemplos em funcionalidades obrigatórias.
- Sugestões em decisões aprovadas.
- Possibilidades futuras em sistemas atuais.

# 12. Critérios de conclusão do projeto

Adventure Kitty estará pronto para a versão final (R3) quando:

## Gameplay
- Combate estiver funcional e balanceado.
- Todas as mecânicas fundamentais estiverem implementadas.
- Inimigos apresentarem comportamentos coerentes.
- Chefes forem desafiadores e justos.
- Progressão funcionar corretamente.
- Exploração estiver integrada aos sistemas.

## Conteúdo
- Os dez reinos estiverem concluídos.
- Os dez sachês estiverem integrados à campanha.
- A narrativa principal estiver completa.
- Os chefes obrigatórios e opcionais estiverem implementados.
- Missões e puzzles estiverem revisados.
- O jogo puder ser concluído.

## Técnico
- Save/load estiver confiável.
- Não existirem bugs críticos conhecidos.
- Desempenho estiver adequado.
- Requisito mínimo Windows 10 22H2+ roda na máquina do criador (R8/O24) (build exportada).
- Build Windows estiver validada.
- Interface estiver funcional.
- Licenças de recursos externos estiverem verificadas.

## Comercial — **SUPERSEDED POR N34 (03/12/2026): jogo público e gratuito.** Critério de versão final (R3): campanha principal completa e jogável (modo história, chefes obrigatórios, diálogos completos) — opcionais não obrigatórios
- ~~Página de distribuição preparada.~~ (N34 — já publicada no site próprio e GitHub)
- ~~Materiais promocionais disponíveis.~~ (N34 — jogo gratuito, sem materiais comerciais)
- ~~Preço definido.~~ (N34 — gratuito)
- ~~Classificação indicativa avaliada.~~ (N34 — jogo gratuito, sem classificação obrigatória)
- Licenças e avisos necessários incluídos. *(permanece como item de qualidade — R4/Q21: proveniência registrada)*
- Build final validada.

# 13. Relação com outros documentos

| Documento | Responsabilidade |
|---|---|
| PRODUCT_DEFINITION.md | Define o produto |
| GDD.md | Define o funcionamento do jogo |
| SCOPE.md | Define limites e prioridades |
| ROADMAP.md | Define fases e entregáveis |
| TECHNICAL_DESIGN.md | Define arquitetura técnica |
| GAME_BALANCE.md | Define valores e balanceamento |
| NARRATIVE.md | Define a narrativa |
| CHARACTERS.md | Define personagens |
| KINGDOMS.md | Define os dez reinos |
| ENEMIES.md | Define inimigos |
| BOSSES.md | Define chefes |
| ITEMS.md | Define itens |
| QUESTS.md | Define missões |
| LEVEL_DESIGN.md | Define estrutura das fases |
| ART_BIBLE.md | Define direção artística |
| AUDIO_BIBLE.md | Define direção sonora |
| UI_UX.md | Define interface e experiência |
| TEST_PLAN.md | Define testes e validação |

Nenhum documento deverá contradizer este escopo sem uma atualização explícita e aprovada.

# 14. Diretriz final

Adventure Kitty deverá ser desenvolvido em etapas.

O objetivo não é produzir a maior quantidade possível de funcionalidades, mas construir um jogo completo, consistente e de qualidade.

A produção dos dez reinos só deverá avançar em escala depois que o protótipo e a Vertical Slice demonstrarem que os sistemas fundamentais funcionam.

A ausência de prazo não justifica expansão ilimitada.

**Regra central: qualquer funcionalidade que não fortaleça diretamente a experiência principal deverá justificar seu custo antes de entrar no escopo.**
