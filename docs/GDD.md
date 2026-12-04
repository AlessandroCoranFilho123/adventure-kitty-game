# Adventure Kitty — Game Design Document (GDD)

> **Projeto:** Adventure Kitty  
> **Documento:** Game Design Document  
> **Versão:** 2.1 (migração 3D — ADR-012)  
> **Última atualização:** 15/11/2026  
> **Status:** Em desenvolvimento  
> **Gênero:** Action-adventure  
> **Engine de referência:** Godot 4.7.2 Stable  
> **Linguagem:** GDScript  
> **Plataforma inicial:** Windows

---

# 1. Introdução

## 1.1. Objetivo deste documento

Este documento descreve as mecânicas, sistemas, regras e estruturas de gameplay de Adventure Kitty.

Deve servir como referência para:
- Game design.
- Programação de gameplay.
- Desenvolvimento de sistemas.
- Level design.
- Criação de inimigos e chefes.
- Balanceamento.
- Produção de conteúdo.
- Testes e validação.

O GDD deverá evoluir conforme o desenvolvimento e os testes revelarem necessidades de ajustes.

## 1.2. Convenções de decisão

Todas as informações devem respeitar os seguintes estados:

| Status | Significado |
|---|---|
| `CONFIRMED` | Decisão aprovada pelo criador |
| `PROPOSED` | Proposta de design ainda não aprovada |
| `OPEN` | Decisão ainda não tomada |
| `BLOCKED` | Decisão necessária para determinada implementação |
| `DEPRECATED` | Decisão substituída ou descartada |

Não transforme uma proposta em requisito confirmado sem aprovação.

---

# 2. Visão geral do gameplay

## 2.1. Gênero e estrutura

**Status: CONFIRMED**

Adventure Kitty é um jogo de ação e aventura em 3D, com câmera em terceira pessoa atrás de Neko, controle livre de câmera e lock-on nos combates (decisão definitiva do criador, 05/11/2026 — ADR-012).

Seus elementos principais são:
- Combate com espada.
- Sistema de postura.
- Bloqueio e parry.
- Parry perfeito.
- Esquiva.
- Exploração.
- Puzzles.
- Progressão de personagem.
- Equipamentos.
- Economia.
- Missões.
- Chefes.
- Dez reinos interconectados.

A experiência deve equilibrar combate, exploração e narrativa.

## 2.2. Loop principal de gameplay

<badge color="success">Estrutura central</badge>

O ciclo principal proposto é:

1. Explorar uma região.
2. Encontrar inimigos, NPCs, puzzles e segredos.
3. Combater adversários e superar desafios.
4. Obter Crunchies, itens, equipamentos e recompensas.
5. Descobrir caminhos e áreas novas.
6. Comprar melhorias e mapas.
7. Desbloquear ferramentas e habilidades.
8. Avançar na história e conquistar o sachê do reino, quando o reino possuir sachê (N25/Q13).
9. Acessar novos desafios e reinos.

O ciclo deverá ser variado. Nem todas as regiões devem utilizar a mesma sequência de desafios.

## 2.3. Objetivo do jogador

O objetivo inicial de Neko é encontrar uma maneira de voltar para casa.

Para isso, ele precisa reunir os dez sachês místicos, objetos capazes de conceder um desejo quando combinados.

Durante a jornada, o jogador descobre que existe uma ameaça muito maior do que imaginava.

---

# 3. Personagem jogável

## 3.1. Neko

**Status: CONFIRMED**

Neko é um gato antropomórfico laranja.

Características:
- Protagonista controlável.
- Utiliza uma espada como arma principal.
- Ataca na direção em que estiver voltado (facing contínuo em 3D).
- Possui sistema de vida.
- Possui sistema de postura.
- Pode bloquear, executar parrys e esquivar.
- Desenvolve novas habilidades.
- Pode adquirir equipamentos e melhorias.

Neko possui um potencial extraordinário ainda não despertado, percebido por Sabu.

## 3.2. Controle do personagem

O controle deve ser responsivo e previsível.

O jogador precisa conseguir:
- Movimentar Neko em 3D, com movimento relativo à câmera.
- Alterar a direção do personagem.
- Atacar.
- Bloquear.
- Executar parry.
- Executar esquiva.
- Interagir com objetos.
- Conversar com NPCs.
- Utilizar ferramentas de exploração.

**Status:** mapeamento CONFIRMED — teclado/mouse (G29, atualizado por D5) e gamepad (D6); tabela completa em `docs/CONTROLS_AND_ACCESSIBILITY.md` (Parte I).

### Direções de movimento

**Status: CONFIRMED — direção 3D (ADR-012)**

O movimento é tridimensional, relativo à orientação da câmera:

- A direção de input é interpretada a partir da câmera (para frente = afastar-se da câmera; para os lados = orbitar Neko).
- Vetores de movimento normalizados para impedir vantagem diagonal.
- Aceleração e desaceleração responsivas.
- Neko rotaciona suavemente para a direção de movimento.
- Com lock-on ativo, Neko encara o alvo e o movimento passa a ser strafe.

**Confirmado (G32):** traversal com caminhar, correr, pular, escalar e nadar; exploração vertical moderada; dano de queda somente em quedas muito altas. Mecânicas adicionais de traversal permanecem OPEN. *(Pulo implementado — Fase 3; escalada/natação ainda não.)*

## 3.3. Animações

**Status: CONFIRMED — esqueleto 3D com facing contínuo**

Os personagens serão modelos 3D animados por esqueleto (`Skeleton3D` + `AnimationPlayer`/`AnimationTree`), sem restrição de setores de direção.

Neko deverá possuir, conforme a necessidade de cada ação:
- Idle.
- Walk.
- Correr — **aprovado e implementado (G37/G47: Control+W)**.
- Basic attack.
- Charged attack.
- Ranged attack.
- Block.
- Parry.
- Perfect parry.
- Dodge.
- Hit reaction.
- Death.
- Interaction.

A quantidade de quadros por animação e a velocidade de reprodução ainda precisam ser definidas.

As animações devem ser produzidas considerando a leitura das ações e a sincronização com as hitboxes.

---

# 4. Sistema de combate

## 4.1. Filosofia do combate

**Status: CONFIRMED — direção geral**

O combate é um dos principais diferenciais de Adventure Kitty.

A referência conceitual é o combate de Sekiro: Shadows Die Twice e Nine Sols, especialmente no que diz respeito à precisão, postura, leitura de ataques e parry.

O objetivo não é reproduzir esses jogos, mas utilizar princípios semelhantes para construir um sistema próprio.

O combate deve:
- Recompensar precisão.
- Incentivar agressividade controlada.
- Evitar defesa passiva permanente.
- Possuir respostas claras aos ataques.
- Apresentar feedback visual e sonoro satisfatório.
- Permitir domínio progressivo das mecânicas.
- Ser compreensível para jogadores casuais, sem eliminar a possibilidade de domínio técnico.

## 4.2. Atributos de combate

O sistema deverá considerar:

| Atributo | Função |
|---|---|
| Vida | Quantidade de dano que Neko pode receber |
| Postura | Resistência de Neko à pressão defensiva |
| Dano | Dano causado pelos ataques |
| ~~Defesa~~ | Removido — sem atributo de defesa (O5) |
| Dano de postura | Quantidade de postura removida do adversário |
| Recuperação de postura | Velocidade de recuperação da postura |
| Velocidade de ataque | Tempo necessário para executar ataques |
| Velocidade de movimento | Velocidade de deslocamento |
| Janela de parry | Intervalo em que uma defesa pode ser considerada perfeita |

Os valores numéricos ainda não estão definidos.

## 4.3. Ataques básicos

**Status: CONFIRMED**

Neko poderá executar ataques básicos com sua arma principal.

Características esperadas:
- Ataques direcionais.
- Animações correspondentes.
- Hitboxes.
- Hurtboxes dos adversários.
- Detecção de colisão.
- Aplicação de dano.
- Feedback de impacto.

O ataque deve possuir uma duração definida e estados de execução.

**Proposta técnica:** separar cada ataque em fases:

1. Startup: preparação do golpe.
2. Active: período em que a hitbox causa dano.
3. Recovery: recuperação após o golpe.

Essa estrutura é `PROPOSED` e deverá ser validada durante o protótipo.

## 4.4. Ataques carregados

**Status: CONFIRMED — design (Q10, 12/11/2026); implementação futura**

Neko poderá executar ataques carregados.

A mecânica deverá oferecer uma alternativa aos ataques básicos.

**Confirmado (Q10):** segurar o botão de ataque por **~0,7 s** carrega o golpe — **2× dano** e **1,5× dano de postura**, com startup vulnerável; o ataque carregado **continua bloqueável e parryável** e **não quebra postura automaticamente**. Os valores são de referência (ajustáveis somente por decisão do criador — PENDING_DECISIONS.md §5).

Não estabeleça que todo ataque carregado deverá interromper inimigos ou quebrar postura automaticamente.

## 4.5. Ataques à distância

**Confirmado (G20/O21):** o **arco** é a ferramenta de ataque à distância de Neko; ferramentas possuem uso ilimitado com tempo de recarga relativamente alto; o arco não substitui a espada.

**Status: CONFIRMED — design (Q10, 12/11/2026); implementação futura**

O sistema contemplará ataques à distância.

**Confirmado (Q10 — arco):** ~**50% do dano da espada**; **recarga de 4–6 s**; **mira auxiliada pelo lock-on** — ferramenta para punir telegraphs à distância e acionar mecanismos. Sem munição nem consumo de recursos (uso ilimitado com recarga — G20). Os valores são de referência (ajustáveis somente por decisão do criador — PENDING_DECISIONS.md §5).

A implementação deverá considerar:
- Origem do projétil.
- Direção de disparo.
- Velocidade.
- Colisão.
- Alcance.
- Dano.
- Efeitos visuais.
- Efeitos sonoros.

## 4.6. Bloqueio

**Status: CONFIRMED**

Neko poderá bloquear ataques inimigos.

O bloqueio deve ser uma opção defensiva, mas não a estratégia dominante.

A mecânica deverá considerar:
- Ataques bloqueáveis.
- Ataques não bloqueáveis.
- Dano recebido durante o bloqueio.
- Consumo de postura.
- Recuperação após o bloqueio.
- Feedback visual e sonoro.

**PROPOSTA:** ataques bloqueados podem causar pressão na postura de Neko, enquanto ataques não bloqueáveis exigem esquiva ou outra resposta específica.

**Confirmado (O5):** o bloqueio mantido consome **4** pontos de postura de Neko (P2/G48 — canon definitivo; era 6 em O5). **Confirmado (Q2):** o dano residual em bloqueio é **0% global** — o campo opcional `chip_damage_ratio` em `AttackData` (padrão 0) existe para ataques pesados específicos.

**Confirmado (G16):** segurar o botão de defesa também permite **recuperar postura** (além da recuperação automática fora de combate).

Os demais valores e comportamentos definitivos permanecem `OPEN`.

## 4.7. Parry

**Status: CONFIRMED**

O parry será uma mecânica fundamental do combate.

Seu objetivo é permitir que o jogador responda a ataques inimigos com precisão.

O sistema deverá considerar:
- Janela temporal.
- Direção do ataque.
- Compatibilidade com o tipo de golpe.
- Resposta do inimigo.
- Interação com postura.
- Feedback visual.
- Feedback sonoro.

É importante distinguir o bloqueio normal do parry e do parry perfeito.

**Confirmado (O5):** o parry imperfeito consome **3** pontos de postura de Neko (P2/G48 — canon definitivo; era 6 em O5).

## 4.8. Parry perfeito

<badge color="success">Regra confirmada</badge>

**Status: CONFIRMED**

O parry perfeito possui três propriedades obrigatórias:

1. Não consome a postura de Neko.
2. **Não causa dano à vida de Neko** (O5).
3. Reduz a postura do inimigo.

A mecânica deve recompensar precisão.

O jogador deverá identificar visual e sonoramente quando executou um parry perfeito.

**PROPOSTA:** um parry perfeito poderá produzir uma reação mais expressiva no inimigo, acompanhada de efeitos específicos e uma oportunidade de contra-ataque.

Essa reação não deve ser confundida com uma quebra automática de postura. O inimigo só deverá sofrer quebra quando sua postura atingir a condição definida pelo sistema.

### Regras que ainda precisam ser definidas

- Duração exata da janela perfeita.
- Comportamento de ataques consecutivos.
- Tratamento de ataques não bloqueáveis.
- Compatibilidade com chefes.
- Quantidade de postura removida.
- Possíveis efeitos de contra-ataque.

## 4.9. Esquiva/dash

**Status: CONFIRMED — mecânica implementada (G19, 07/11/2026)**

- Tecla **Shift** (teclado); gamepad: **B** (contextual — D6).
- Direção **relativa à câmera** e à direção pressionada, em **8 direções**; sem direção pressionada, segue a orientação atual de Neko.
- **Pequena janela de invulnerabilidade** independente da duração total da esquiva.
- **Sem consumo de postura** e **sem sistema de stamina**.
- **Repetição limitada** (tempo mínimo entre esquivas) contra spam.
- Não cancela indiscriminadamente ataques/animações: respeita o estado atual e o compromisso de combate.
- Não atravessa paredes ou obstáculos sólidos.
- Valores de duração/distância/i-frames: **provisórios**, centralizados em `combat_defaults.gd`.

A esquiva deve ser útil, mas não tornar o jogador invulnerável de forma excessiva.

Os valores numéricos permanecem `OPEN`.

## 4.10. Invulnerability frames

**Status: CONFIRMED**

O sistema terá invulnerability frames, conhecidos como i-frames.

Esses quadros representam intervalos em que o personagem não recebe dano.

A implementação deverá ser controlada e previsível.

Os i-frames devem ser aplicados conforme a mecânica correspondente, especialmente a esquiva.

Não assuma que todas as animações defensivas possuem invulnerabilidade.

## 4.11. Hitboxes e hurtboxes

**Status: CONFIRMED**

O combate utilizará hitboxes e hurtboxes.

- Hitbox: área responsável por detectar ataques.
- Hurtbox: área responsável por receber ataques.

A posição e o tamanho dessas áreas devem acompanhar a animação de maneira coerente.

As hitboxes não devem causar dano antes do momento visualmente correspondente.

Evite colisões excessivamente generosas ou inconsistentes.

## 4.12. Tipos de dano

**Status: CONFIRMED — enum mínimo (Q9, 12/11/2026; implementado em `AttackData`)**

O jogo utiliza um enum mínimo de tipos de dano — **FÍSICO, PROJÉTIL e ESPECIAL** (Q9) — **apenas para feedback/VFX**; não define resistências nem multiplicadores.

Não implemente resistências elementais, fraquezas ou multiplicadores sem uma necessidade concreta de design.

## 4.13. Feedback de combate

**Status: CONFIRMED**

O combate deverá possuir feedback visual e sonoro para:
- Ataques acertados.
- Ataques bloqueados.
- Parry.
- Parry perfeito.
- Quebra de postura.
- Dano recebido.
- Morte de inimigos.
- Ataques de chefes.

O feedback deve comunicar claramente o resultado de cada ação.

Não dependa exclusivamente de partículas ou efeitos visuais. Animação, som e resposta do personagem também são importantes.

---

# 5. Sistema de postura

## 5.1. Objetivo

**Status: CONFIRMED**

O sistema de postura existe para evitar que a defesa constante seja suficiente para vencer todos os confrontos.

O jogador deverá administrar a postura e utilizar ofensiva, defesa, parry e esquiva de maneira estratégica.

Tanto Neko quanto os inimigos deverão possuir postura.

## 5.2. Postura de Neko

A postura de Neko representa sua capacidade de suportar pressão defensiva.

Ela deverá ser afetada por determinadas ações e ataques inimigos.

O sistema deverá considerar:
- Bloqueios.
- Ataques recebidos.
- Parrys.
- Parrys perfeitos.
- Recuperação.
- Quebra de postura.

**Regra confirmada:** parry perfeito não consome a postura de Neko.

**Confirmado (O5):** a postura máxima de Neko é **60**, fixa durante todo o jogo — sem progressão de postura e **sem atributo de defesa separado** (não haverá sistema de armaduras; a sobrevivência depende de vida, postura, parry e bloqueio).

**Confirmado (G16):** a postura recupera automaticamente quando Neko não está recebendo ataques; **segurar o botão de defesa também permite recuperar postura**; ao derrotar qualquer inimigo (incluindo chefes), o **dano acumulado na postura é reduzido em 50%** (sobre o acumulado — ex.: máx 60, acumulado 40 → após abate, 40 disponíveis).

Os demais valores e regras permanecem `OPEN`.

## 5.3. Postura dos inimigos

A postura dos inimigos representa sua resistência à pressão exercida por Neko.

Ela poderá ser reduzida por:
- Ataques.
- Parrys perfeitos.
- Outras mecânicas que venham a ser aprovadas.

A postura deverá funcionar de maneira coerente entre inimigos comuns e chefes, mas os valores e comportamentos podem variar.

## 5.4. Quebra de postura

**Status: CONFIRMED (G17, 07/11/2026)**

Quando a postura de Neko é completamente preenchida:
- Neko sofre uma **quebra de postura** e **cai de joelhos**.
- Fica **vulnerável durante alguns segundos**.
- A recuperação possui **animação própria**.
- O jogador pode **pressionar qualquer botão de ação para acelerar o levantamento**; sem interação, Neko levanta automaticamente ao fim da animação.

Duração exata e efeitos de dano durante a animação: ajuste de balanceamento. Chefes podem precisar de regras específicas para evitar derrotas por sequência única.

## 5.5. Recuperação de postura

**Status: CONFIRMED (G16)**

- Recuperação **automática** quando Neko não está recebendo ataques.
- **Segurar o botão de defesa também permite recuperar postura.**
- Ao **derrotar qualquer inimigo** (incluindo chefes), o dano acumulado na postura de Neko é **reduzido em 50%** (aplicado sobre o dano acumulado — ex.: máx 60, acumulado 40 → 20; Neko passa a ter 40 pontos disponíveis).
- Taxas de recuperação e atraso: provisórios em `combat_defaults.gd`.

---

# 6. Sistema de vida e cura

## 6.1. Vida

**Confirmado (O5):** a vida de Neko é medida em **corações**:

- Neko começa com **5 corações** — cada coração possui duas metades (10 meios-corações).
- A vida máxima é de **20 corações** (40 meios-corações).
- Melhorias permanentes: itens de **+1 coração completo** obtidos ao derrotar **minibosses** em áreas específicas — referência de funcionamento: sistema de melhorias de vida de Sekiro, com a diferença de que cada item concede um coração completo (estilo Heart Container).
- Distribuição: **reinos 1–5, dois minibosses por reino** (ao chegar ao 5º reino, Neko terá 15 corações); **reinos 6–10, um miniboss por reino** (ao final, até os 20 corações máximos).
- Não existem outros meios de aumentar a vida.

A vida também deverá ser considerada no balanceamento de:
- Inimigos.
- Chefes.
- Armadilhas.
- Puzzles perigosos.
- Dano ambiental.

## 6.2. Cura

**Status: CONFIRMED — sistema (G18, 07/11/2026)**

A cura utiliza um **item principal com cargas limitadas**, seguindo como referência funcional a cabaça de Sekiro:
- Quantidade **limitada de utilizações**.
- Cargas **restauradas nos pontos de descanso**.
- Pode ser **utilizado durante o combate**.
- A utilização possui **animação**; Neko fica **vulnerável** durante o uso.

**CONFIRMED — Q5/G18 (12/11/2026): nome oficial = Pílula Curativa** (ícone: pílula de medicamento — asset a produzir); **4 cargas fixas**; cada carga cura **~40% da vida máxima**; obtida no reino 1, no tutorial, via Sabu. Usável em combate, com vulnerabilidade durante o uso; cargas restauradas nos pontos de descanso.

---

# 7. Armas e equipamentos

## 7.1. Espada

**Status: CONFIRMED**

A espada será a arma principal de Neko.

Deve ser desenvolvida como a base do sistema de combate.

A arquitetura deverá permitir que armas futuras tenham características próprias.

## 7.2. Machado

**Status: PROPOSED**

O machado poderá ser introduzido futuramente.

Não faz parte dos requisitos obrigatórios do primeiro protótipo.

Sua implementação deverá considerar:
- Animações.
- Velocidade de ataque.
- Alcance.
- Dano.
- Dano de postura.
- Identidade de combate.

Não deve ser apenas uma espada com valores diferentes.

## 7.3. Equipamentos

**Status: CONFIRMED**

Neko poderá adquirir equipamentos.

**Confirmado (O5):** não haverá sistema de armaduras nem equipamentos defensivos que alterem atributos — a sobrevivência é determinada por vida, postura, parry e bloqueio.

**Confirmado (G20/G21):** equipamentos organizados em **Armas** (espadas, alteram o dano), **Ferramentas** (arco; uso ilimitado com recarga alta) e **Acessórios** (item principal de cura).

Eles poderão ser:
- Comprados em lojas.
- Encontrados durante a exploração.
- Recebidos como recompensas.

Equipamentos raros ou melhores deverão ser encontrados principalmente por compra, embora possam existir exceções.

Os equipamentos podem influenciar atributos como:
- Dano.
- Vida.
- Outros atributos que sejam aprovados.

O sistema definitivo de slots, categorias e modificadores permanece `OPEN`.

---

# 8. Progressão do personagem

## 8.1. Progressão horizontal

**Status: CONFIRMED**

A progressão horizontal amplia as possibilidades do jogador.

Inclui:
- Novas armas.
- Novas habilidades.
- Novos equipamentos.
- Novas ferramentas de exploração.
- Acesso a áreas anteriormente inacessíveis.

A progressão deverá incentivar exploração e descoberta.

## 8.2. Progressão vertical

**Status: CONFIRMED**

A progressão vertical melhora atributos já existentes.

Inclui:
- Aumento de vida (corações — O5).
- Aumento de dano.

As melhorias deverão ser permanentes. *(Não existe atributo de defesa nem progressão de postura — O5.)*

## 8.3. Melhorias por chefes opcionais

**Status: CONFIRMED**

Chefes opcionais concederão melhorias permanentes de vida (corações — O5). Sem atributo de defesa.

Essas recompensas deverão aumentar a capacidade de sobrevivência sem tornar os chefes obrigatórios.

A campanha deverá ser concluível sem derrotar todos os chefes opcionais.

## 8.4. Experiência e árvore de habilidades

**Status: CONFIRMED — sistema (N24); detalhes OPEN**

Experiência (XP):

- Todos os monstros concedem experiência ao morrer.
- A experiência é contabilizada diretamente no jogador no momento da morte do monstro — **não existe item físico de experiência, orbe ou objeto que precise ser coletado**.
- A quantidade recebida é indicada por um número que aparece acima do monstro derrotado (referência atual: `+10 EXP` — Q8, 12/11/2026).
- A experiência é acumulada desde o início do jogo, **mesmo quando a árvore de habilidades ainda está bloqueada**.

Árvore de habilidades:

- O jogo terá uma árvore de habilidades, que começa **bloqueada**.
- Durante o **segundo reino visitado — As Terras de Ourobor (Austrália)** —, Neko conhece um personagem importante — que posteriormente será um dos novos sábios (CHARACTERS.md 5.1) — muito habilidoso no combate com espada.
- Esse personagem ensina Neko a aprimorar suas técnicas de combate com espada. **A6 (12/11/2026): o desbloqueio da árvore de Espada ocorre ao derrotar Ignis, chefe de Kirigakure (1º reino), com E01 concedida de graça; Postura e Movimentação desbloqueadas em Ourobor.** O evento do espadachim em Ourobor permanece como narrativa (N23/N24).
- Neko já terá acumulado experiência desde o começo do jogo, mesmo antes do desbloqueio.

A decisão de não criar objetos físicos de XP também considera simplicidade de implementação e otimização (N24).

**Confirmado (G22/G23/G24):** fontes de XP — inimigos, chefes, desafios e exploração/segredos; o XP **aumenta o nível de Neko** e o level-up concede **pontos de habilidade**; a árvore tem **três ramificações** — Espada, Postura (postura e defesa) e Movimentação — com 10 habilidades cada, 30 no total (D20; spec: SKILL_TREE_DESIGN.md); **todas as habilidades podem ser desbloqueadas em uma única campanha, sem redefinição**; habilidades aumentam dano/eficiência, desbloqueiam técnicas/movimentos e concedem passivas.

**OPEN:** quantidade de XP necessária para habilidades, fórmula de XP, níveis do jogador, custo por habilidade (1–3 — R1), limite de nível (derivado de Q8 = 54, a confirmar), se o XP é utilizado exclusivamente na árvore, tipos de habilidades (passivas, ativas ou especiais). **Definido (D20): 3 ramificações, 30 habilidades — spec em SKILL_TREE_DESIGN.md. Interface (R1): acesso só em pontos de descanso; ref. Sekiro (PD-02-style approval).**

---

# 9. Economia

## 9.1. Moeda

**Status: CONFIRMED**

A moeda de Adventure Kitty será chamada **Crunchies**.

Sua representação visual: **o peixe** (`ui_crunchies_icon.png` — D14/A3).

## 9.1.1. Morte, Fim de Jogo e baús (spec do criador — 10/11/2026)

- **Morte de Neko:** apresentação animada — overlay escuro com fade, texto
  **"Fim de Jogo"** centralizado (Cinzel) e áudio de game over; o antigo
  texto "Neko caiu..." foi removido. A apresentação dissolve ao renascer
  (fluxo de respawn preservado). Áudio: `assets/audio/sfx/events/game_over.mp3`.
- **Baús:** sem interface convencional — interação (E) abre a tampa com
  animação, toca `chest_open.mp3`, Neko recebe o item diretamente no
  inventário com a animação de obtenção (ícone subindo). Conteúdo das
  recompensas: pendente do criador (PENDING_DECISIONS.md DIA-03).
- **Início de jogo:** áudio `game_start.mp3` toca ao entrar no mundo (save
  aberto ou novo jogo) — nunca na abertura do executável ou do menu.

## 9.2. Obtenção de Crunchies

O jogador poderá encontrar Crunchies ao:
- Quebrar vegetação. (Q7: fontes sem XP — vegetação, baús e venda concedem Crunchies direto; a regra XP × 2 vale só para eventos que dão XP.)
- Abrir baús.
- Resolver puzzles.
- Completar missões secundárias.
- Explorar áreas escondidas.
- Receber recompensas de atividades.

As quantidades deverão ser balanceadas de acordo com o custo dos itens.

## 9.3. Lojas

**Status: CONFIRMED**

Existirão lojas nos reinos e vendedores ambulantes.

As lojas poderão comercializar:
- Itens.
- Equipamentos.
- Mapas.

*(A vida máxima só aumenta pelos itens de +1 coração de minibosses — G13/6.1; "melhorias de vida" não são produto de loja. O catálogo completo das lojas aguarda a spec do criador — PENDING_DECISIONS.md §6.)*

A disponibilidade de produtos deverá variar conforme a progressão.

## 9.4. Itens vendáveis

**Status: CONFIRMED**

Alguns itens específicos poderão ser vendidos.

Exemplo confirmado como possibilidade: folhas secas coletadas ao quebrar vegetação.

O sistema deverá diferenciar itens de uso, equipamentos e materiais comercializáveis.

Não criar um sistema de crafting.

## 9.5. Perda de Crunchies ao morrer

**Status: CONFIRMED — exato (G23)**

Ao morrer, Neko perde **exatamente 5% do Crunchies total carregado** (G23).

A penalidade não deverá remover:
- Armas.
- Equipamentos.
- Melhorias permanentes.
- Sachês.

Não implementar sistemas de recuperação de Crunchies perdido sem aprovação.

---

# 10. Inventário e itens

## 10.1. Estrutura

**Status: CONFIRMED**

O inventário não terá um limite fixo de slots.

Cada tipo de item deverá possuir uma entrada única.

Itens acumuláveis deverão possuir uma quantidade associada.

Exemplo conceitual:

| Item | Quantidade |
|---|---:|
| Folha seca | 25 |
| Crunchies | 350 |
| Item de missão | 1 |

Os limites máximos de quantidade ainda precisam ser definidos tecnicamente.

## 10.2. Categorias de itens

**Status: PROPOSED**

Categorias possíveis:
- Armas.
- Equipamentos.
- Ferramentas.
- Itens de missão.
- Itens vendáveis.
- Mapas.
- Melhorias permanentes.

A classificação final deverá ser definida conforme os itens efetivamente criados.

## 10.3. Crafting

**Status: CONFIRMED — fora do escopo**

Não haverá crafting.

Não implementar receitas, estações de fabricação ou árvores de produção.

## 10.4. Consumíveis

**Status: OPEN / não previstos inicialmente**

Não haverá consumíveis no escopo inicial confirmado.

Existe uma possibilidade futura de introduzir itens temporários com efeitos especiais, inspirados conceitualmente no Açúcar de Gashin de Sekiro.

Essa possibilidade não autoriza implementação.

---

# 11. Exploração e level design

## 11.1. Estrutura de exploração

O mundo deverá incentivar o jogador a explorar além do caminho principal.

Elementos possíveis:
- Caminhos alternativos.
- Salas secretas.
- Baús.
- NPCs.
- Lojas.
- Puzzles.
- Chefes opcionais.
- Ferramentas de exploração.
- Áreas bloqueadas.
- Recompensas escondidas.

A distribuição desses elementos deverá variar entre os reinos.

## 11.2. Ferramentas de exploração

**Status: CONFIRMED — categoria geral**

Neko poderá adquirir ferramentas que permitem acessar áreas anteriormente inacessíveis.

Algumas ferramentas especiais poderão ser obtidas por missões secundárias.

Os tipos de ferramentas ainda não foram definidos.

Não invente uma lista definitiva de ferramentas.

## 11.3. Puzzles

**Status: CONFIRMED — existência**

Adventure Kitty terá puzzles ambientais.

Os puzzles deverão:
- Integrar-se ao ambiente.
- Possuir regras compreensíveis.
- Variar em estrutura.
- Evitar repetição excessiva.
- Recompensar observação e raciocínio.
- Respeitar as habilidades disponíveis ao jogador.

A complexidade deverá crescer gradualmente.

Não utilize apenas puzzles de interruptores e blocos como solução recorrente.

## 11.4. Mapas

**Status: CONFIRMED**

O jogador precisará comprar mapas para desbloquear a visualização das áreas correspondentes.

A posse do mapa não será necessária para explorar.

### Regras

1. O jogador pode explorar sem possuir mapa.
2. Áreas sem mapa não serão exibidas na interface cartográfica.
3. A compra libera a visualização da área correspondente. **EMENDA (G59, 28/11/2026):** a EXCEÇÃO ÚNICA é Kirigakure — mapa liberado desde o início; os demais reinos nascem SEM mapa (sob névoa na interface) até a compra (loja ainda não existe — PD-25; hoje só o ESTADO `maps_owned` existe, SAVE v6).
4. O mapa terá opção de exibir porcentagem de exploração — **emenda G59: por reino, conforme 11.5**.
5. A exploração não poderá ser bloqueada artificialmente pela ausência de mapa. **EMENDA (G59):** o mapa de um reino SEM posse NEM abre (névoa impede leitura de detalhes; zoom/seleção/teclado/gamepad não contornam; a textura do reino bloqueado nem é carregada)

### Interface do mapa

**PROPOSTA**

A interface poderá diferenciar:
- Área conhecida.
- Área explorada.
- Área ainda não explorada.
- Pontos de interesse.
- Pontos de viagem rápida.
- Objetivos relevantes.

A apresentação visual deverá ser definida na documentação de UI/UX.

## 11.5. Porcentagem de exploração

**Status: CONFIRMED — funcionalidade**

O mapa deverá possuir uma opção para mostrar a porcentagem de exploração.

**EMENDA (G59, 28/11/2026 — decisão do criador):** o cálculo é **POR REINO**: (baús abertos + minibosses derrotados + chefes derrotados) / total de objetivos do reino × 100. NÃO é porcentagem de área percorrida; **não existe descoberta de terreno nem áreas secretas contando** (emenda à formulação original de G28, que previa categorias separadas). Guarda de divisão por zero e clamp 0–100; recálculo imediato ao abrir baú/derrotar alvo, derivável dos estados persistidos (SAVE v6).

A métrica deverá ser consistente e não incentivar exploração artificial de espaços sem conteúdo.

## 11.6. Checkpoints

**Status: CONFIRMED**

Os checkpoints serão frequentes.

Sua distribuição deverá considerar:
- Dificuldade da região.
- Presença de inimigos.
- Chefes.
- Dungeons.
- Distância entre desafios.
- Tempo necessário para retornar após a morte.

A frequência deverá reduzir frustração sem eliminar o valor da progressão.

## 11.7. Fast travel

**Status: CONFIRMED**

O jogador poderá viajar rapidamente entre os reinos.

O sistema deverá respeitar a progressão da campanha.

**Confirmado (G27):** desbloqueio pela primeira interação com a **tecla de interação** (regra G46/B-06: sempre por nome de ação) no ponto de descanso; viagem livre entre todos os reinos já visitados. **OPEN:** quantidades de pontos por reino (G26) e eventuais restrições durante dungeons.

---

# 12. Estrutura dos reinos

## 12.1. Quantidade

**Status: CONFIRMED**

Existirão dez reinos.

Os dez sachês místicos distribuem-se conforme a estrutura narrativa (N25): seis recuperados em reinos comuns, dois protegidos por chefes subordinados nos dois reinos do terror e um com Ryco no reino final (Skalheim abriga dois).

## 12.2. Identidade dos reinos

Cada reino deverá possuir:
- Identidade visual.
- Ambientação.
- Características geográficas.
- Referências culturais.
- Inimigos próprios ou variações coerentes.
- Puzzles.
- NPCs.
- Desafios.
- ~~Um sachê místico.~~ Sachê conforme N25/Q13 — nem todo reino possui (Kirigakure e Zuleida sem sachê; Skalheim com dois; demais reinos com um).

Os reinos terão referências culturais e geográficas de países reais, mas não serão representações literais desses países.

## 12.3. Pesquisa cultural

A criação dos reinos deverá utilizar referências pesquisadas.

Evitar:
- Estereótipos.
- Generalizações culturais.
- Apropriação superficial de símbolos religiosos.
- Combinações culturais sem coerência.
- Reproduções caricatas de povos reais.

As referências deverão ser utilizadas com contexto e respeito.

## 12.4. Reinos dominados pelo terror

**Status: CONFIRMED — conceito geral**

Dois reinos serão especialmente difíceis e estarão dominados pelo terror.

Nesses reinos, dois chefes diferentes estarão protegendo dois sachês que foram reunidos pelo antagonista.

Neko precisará derrotar esses chefes para recuperar os sachês.

A identidade, ambientação, inimigos e estrutura desses reinos ainda precisam ser desenvolvidas.

## 12.5. Estrutura de produção

**PROPOSTA**

Cada reino poderá seguir uma estrutura reutilizável de produção:

1. Área de entrada.
2. Região de exploração.
3. NPCs e interações.
4. Desafios de combate.
5. Puzzles.
6. Caminhos alternativos.
7. Dungeon ou área principal de desafio, quando aplicável.
8. Chefe ou confronto relevante.
9. Sachê.
10. Conexão com a progressão global.

Essa estrutura é uma referência, não uma obrigação de repetir o mesmo formato em todos os reinos.

---

# 13. Inimigos

## 13.1. Filosofia de design

Os inimigos devem ensinar e testar as mecânicas de combate.

Cada inimigo deverá possuir:
- Identidade visual.
- Comportamento.
- Ataques.
- Padrões de movimentação.
- Vida.
- Postura.
- Dano.
- Vulnerabilidades, quando aplicável.
- Recompensas.

Os inimigos não devem ser diferenciados somente por quantidade de vida e dano.

## 13.2. Arquétipos

**PROPOSTA**

Arquétipos a avaliar:
- Inimigo agressivo de curta distância.
- Inimigo defensivo.
- Inimigo rápido.
- Inimigo de ataque à distância.
- Inimigo pesado.
- Inimigo com ataques não bloqueáveis.
- Inimigo de suporte.
- Inimigo com padrões especiais.

Cada arquétipo deverá possuir uma função clara no combate.

Não é necessário implementar todos os arquétipos no protótipo inicial.

## 13.3. Telegraphs

Os ataques inimigos deverão apresentar sinais que permitam ao jogador compreender o que está acontecendo.

Exemplos:
- Preparação de ataque.
- Mudança de postura.
- Movimento antecipatório.
- Efeito visual.
- Sinal sonoro.

O tempo de reação deve ser coerente com a dificuldade e a velocidade do ataque.

## 13.4. Recompensas

Inimigos poderão conceder Crunchies e outras recompensas, conforme o balanceamento.

Não é necessário que todos os inimigos deixem itens ao morrer.

---

# 14. Chefes

## 14.1. Filosofia

Chefes deverão representar testes importantes de domínio das mecânicas.

Cada chefe deverá possuir:
- Identidade visual.
- História ou contexto.
- Padrões próprios.
- Ataques distintos.
- Vida em corações com metades (O5).
- Postura.
- Telegraphs.
- Fases, quando necessário.
- Feedback específico.
- Recompensas.

Chefes devem exigir observação e adaptação, não apenas maior quantidade de dano.

## 14.2. Chefes obrigatórios

Chefes obrigatórios poderão estar relacionados à progressão principal e à obtenção dos sachês.

Sua dificuldade deverá ser compatível com a progressão esperada do jogador.

## 14.3. Chefes opcionais

**Status: CONFIRMED**

Existirão chefes opcionais.

Recompensas:
- Aumento de vida (corações — O5).

*(Sem atributo de defesa — O5.)*

Não será necessário derrotar todos os chefes opcionais para concluir a campanha.

## 14.4. Chefes dos reinos dominados pelo terror

**Status: CONFIRMED — conceito geral**

Dois chefes diferentes estarão protegendo sachês que estão sob controle do antagonista.

Esses confrontos deverão representar desafios especialmente difíceis.

Neko precisará derrotá-los para recuperar os respectivos sachês.

A identidade e os padrões de combate desses chefes ainda estão `OPEN`.

## 14.5. Confronto final

O último sachê estará com o próprio antagonista no último reino.

O confronto final deverá considerar:
- A história dos sachês.
- A evolução de Neko.
- A ameaça do antagonista.
- As revelações narrativas.
- O domínio das mecânicas de combate.

As fases e mecânicas definitivas do confronto ainda não foram definidas.

---

# 15. NPCs e missões

## 15.1. NPCs

Os NPCs deverão contribuir para a construção do mundo.

Possíveis funções:
- Fornecer informações.
- Participar da narrativa.
- Oferecer missões.
- Comercializar itens.
- Explicar aspectos do mundo.
- Oferecer recompensas.

A presença de NPCs deve ser significativa e não apenas decorativa.

## 15.2. Missões secundárias

**Status: CONFIRMED — existência**

Adventure Kitty terá missões secundárias.

Elas poderão conceder:
- Crunchies.
- Equipamentos.
- Itens.
- Ferramentas de exploração.
- Outras recompensas aprovadas.

Ferramentas especiais de exploração poderão ser recompensas de missões secundárias.

## 15.3. Missões principais

As missões principais deverão conduzir a narrativa e a progressão pelos dez reinos.

O sistema deverá permitir identificar:
- Objetivo atual.
- Local relacionado.
- Etapas concluídas.
- Próxima ação necessária.

A implementação detalhada ficará para `QUESTS.md`.

---

# 16. Narrativa e diálogos

## 16.1. Tom narrativo

**Status: CONFIRMED — direção geral**

A narrativa combinará:
- Aventura.
- Humor.
- Mistério.
- Fantasia.
- Momentos emocionais.

O equilíbrio entre esses elementos deverá ser consistente.

## 16.2. Revelações

A história deverá apresentar informações gradualmente.

Entre os elementos importantes:
- O potencial de Neko.
- Os poderes de Sabu.
- O envolvimento de Sabu no teletransporte.
- A situação do reino de Neko.
- O envelhecimento causado pelo uso dos poderes dimensionais.
- A história dos anciões.
- Os objetivos do antagonista.
- A importância dos sachês.

## 16.3. Segredo de Sabu

Sabu esconde de Neko informações importantes.

Principalmente:
- Que foi responsável por transportá-lo.
- Que possui poderes dimensionais.
- Que não consegue resolver a situação sozinho.
- Que o reino de Neko será devastado.

O momento de parte das revelações está confirmado (N28/Q16: "é um sábio" + "transportou Neko" no fim do arco de Ourobor; cutscene do N26 após o 5º sachê de reino); as demais permanecem `OPEN`.

## 16.4. Diálogos

Os diálogos deverão:
- Ser coerentes com a personalidade dos personagens.
- Evitar explicações excessivamente longas.
- Fornecer informações relevantes.
- Preservar o mistério quando necessário.
- Não contradizer a narrativa estabelecida.

---

# 17. Interface e experiência do usuário

## 17.1. Princípios

A interface deverá ser limpa e funcional.

O jogador deve conseguir compreender rapidamente:
- Vida.
- Postura.
- Recursos relevantes.
- Objetivos.
- Inventário.
- Mapa.
- Equipamentos.

A interface não deverá ocupar espaço desnecessário nem prejudicar a leitura dos combates.

## 17.2. HUD

**PROPOSTA**

Elementos principais:
- Vida de Neko em corações com metades (O5 — representação visual detalhada OPEN).
- Barra de postura.
- Indicador de Crunchies.
- Indicadores de recursos, se aprovados.
- Informações contextuais durante confrontos.

A apresentação definitiva deverá ser definida na documentação `UI_UX.md`.

## 17.3. Interface do mapa

Deverá permitir:
- Visualizar áreas conhecidas.
- Identificar regiões exploradas.
- Consultar porcentagem de exploração.
- Visualizar pontos de interesse disponíveis.
- Identificar pontos de viagem rápida.

A compra do mapa deverá desbloquear a visualização correspondente.

## 17.4. Interface de inventário

Deverá apresentar os itens organizados por categoria ou outro sistema que permita navegação eficiente.

Cada tipo de item deverá possuir uma única entrada e uma quantidade acumulada quando aplicável.

## 17.5. Interface de lojas

Deverá permitir:
- Consultar produtos.
- Visualizar preços.
- Verificar Crunchies disponível.
- Comprar itens.
- Identificar equipamentos e melhorias.

Não permitir compras acidentais sem feedback claro.

---

# 18. Áudio e feedback

## 18.1. Áudio de combate

O combate deverá utilizar efeitos sonoros distintos para:
- Ataque.
- Impacto.
- Bloqueio.
- Parry.
- Parry perfeito.
- Quebra de postura.
- Dano recebido.
- Morte.

O parry perfeito deverá possuir uma identidade sonora facilmente reconhecível.

## 18.2. Ambiência

Cada reino deverá possuir uma identidade sonora coerente com sua ambientação.

Considerar:
- Música ambiente.
- Sons naturais.
- Efeitos ambientais.
- Sons de NPCs.
- Sons de áreas perigosas.
- Música de chefes.

A especificação musical completa deverá ficar em `AUDIO_BIBLE.md`.

---

# 19. Salvamento e persistência

**Status: CONFIRMED — política (G30, 07/11/2026); implementação em evolução**

**Confirmado:** três slots independentes; salvamento **automático nos pontos de descanso**; salvamento manual **somente** via **Salvar e Sair** (persistir → verificar gravação → encerrar a sessão); sobrescrita exige confirmação explícita; nunca sobrescrever outro slot automaticamente. Persistir: posição, vida, Crunchies, inventário, equipamentos, progresso dos reinos, sachês, chefes derrotados, habilidades, pontos de descanso, tempo de jogo e exploração.

**Baseline técnico (implementação atual):** 3 slots em `user://saves/slot_N.json` com versionamento e tratamento de corrompidos.

O jogo deverá possuir salvamento local.

O sistema deverá preservar:
- Progresso da campanha.
- Sachês obtidos.
- Melhorias permanentes.
- Inventário.
- Crunchies.
- Equipamentos.
- Missões.
- Mapas comprados.
- Exploração registrada.
- Pontos de viagem desbloqueados.
- Configurações relevantes.

A implementação deverá considerar:
- Múltiplos slots.
- Versionamento dos dados.
- Tratamento de arquivos corrompidos.
- Backups.
- Migração de versões antigas.
- Salvamento consistente.

As regras específicas de salvamento automático e manual estão **confirmadas (G30)** — automático nos pontos de descanso; manual somente via **Salvar e Sair**; schema técnico documentado em `docs/SAVE_SCHEMA.md`.

---

# 20. Acessibilidade e controles

**Status: CONFIRMED — teclado/mouse (G29, atualizado por D5) e gamepad (D6)**

**Mapeamento confirmado (teclado/mouse):** WASD mover · Mouse câmera · Botão esquerdo atacar · Botão direito defender · Q lock-on · Shift esquiva/dash · Espaço pular · E interagir · R inventário · M mapa · Tab resumo · Roda do mouse alternar alvos (D5/Q11: baixo = próximo, cima = anterior) · Esc pausa. O **resumo não usa Esc** — Esc abre o menu de pausa, que possui **Salvar e Sair**. **Gamepad: mapeamento integral aprovado (D6)** — tabela completa em DECISIONS.md e em `docs/CONTROLS_AND_ACCESSIBILITY.md` (Parte I).

O jogo deverá considerar:
- Remapeamento de controles, se viável.
- Compatibilidade com teclado e mouse.
- Avaliação de suporte a controles.
- Legibilidade de interface.
- Indicadores visuais de ataques.
- Clareza dos sinais de parry.
- Opções de volume.
- Opções de exibição.

A dificuldade será única.

Não implementar opções de dificuldade como substituição de soluções de acessibilidade.

O mapeamento de controles está confirmado (G29/D5/D6/G46); **PD-21 RESOLVIDA (21/11/2026): cura = R; arco e troca de equipamento sem default, mas remapeáveis em Configurações → Controle (tabela em `docs/CONTROLS_AND_ACCESSIBILITY.md`, Parte I)**.

---

# 21. Balanceamento

## 21.1. Princípios

O balanceamento deverá priorizar:
- Combate justo.
- Clareza dos ataques.
- Recompensa por habilidade.
- Progressão perceptível.
- Viabilidade de conclusão sem conteúdo opcional.
- Economia equilibrada.
- Ausência de grind obrigatório.

## 21.2. Variáveis de balanceamento

O projeto deverá documentar e testar:
- Vida de Neko.
- Dano de Neko.
- ~~Defesa de Neko.~~ (removido — O5: sem atributo de defesa)
- Vida dos inimigos.
- Dano dos inimigos.
- Postura dos inimigos.
- Dano de postura.
- Recuperação de postura.
- Velocidade de ataque.
- Duração de parry.
- Duração de esquiva.
- i-frames.
- Recompensas em Crunchies.
- Preços de lojas.
- Custo de melhorias.
- Recompensas de chefes.

Não atribuir valores definitivos sem testes.

## 21.3. Dificuldade única

**Status: CONFIRMED**

O jogo terá uma única dificuldade.

O balanceamento deverá ser construído para essa experiência.

Os desafios devem ser exigentes, mas compreensíveis e justos.

O jogador deverá conseguir aprender os padrões dos inimigos e melhorar sua execução.

---

# 22. Direção visual aplicada ao gameplay

## 22.1. Perspectiva

**Status: CONFIRMED (ADR-012)**

Jogo 3D com câmera em terceira pessoa atrás de Neko.

## 22.2. Direção visual 3D

**Status: CONFIRMED — estilo e pipeline (G31, 07/11/2026); OPEN — especificações detalhadas (O26 ENCERRADO pela G39 (cel shading WW))**

O jogo é 3D. Estilo confirmado (G31): personagens e cenários **estilizados**, geometria simples e legível, escala próxima à humana (Neko ≈1,80 m), pipeline de **assets gratuitos adaptados com padronização** (geração de modelos por IA não é requisito). A identidade de Neko e do mundo (cores, formas, personalidade) deve ser preservada. Especificações detalhadas de modelos/materiais/animação permanecem OPEN (O26 ENCERRADO pela G39 (cel shading WW)).

## 22.3. Câmera

**Status: CONFIRMED — third-person com lock-on (ADR-012); OPEN — parâmetros finais**

- Câmera atrás de Neko com follow suavizado; pivote acompanha o personagem.
- Controle livre por mouse na exploração.
- Lock-on durante o combate: o inimigo selecionado permanece legível e enquadrado; troca de alvo disponível.
- Colisão de câmera resolvida com `SpringArm3D` (paredes, obstáculos, passagens estreitas, arenas de chefes).
- A câmera deve permitir leitura clara dos telegraphs e parrys.
- **Confirmado (G15):** sensibilidade horizontal/vertical e inversão horizontal/vertical configuráveis **separadamente** (protótipo expõe sensibilidade única + inversão Y; separação H/V pendente — O28).
- Ainda em aberto: distância definitiva, FOV, valores padrão e faixas de sensibilidade.

## 22.4. Animações

**Status: CONFIRMED — esqueleto 3D**

Personagens serão animados por esqueleto (`Skeleton3D` + `AnimationPlayer`/`AnimationTree`) com facing contínuo; hitboxes devem sincronizar com as janelas ativas das animações. No protótipo atual, os placeholders usam transformações procedurais até a definição do pipeline de modelos (O26).

---

# 23. Estrutura técnica recomendada para o gameplay

**Status: PROPOSED — referência de arquitetura**

A implementação deverá priorizar sistemas independentes e reutilizáveis.

Possíveis módulos:

| Sistema | Responsabilidade |
|---|---|
| Player Controller | Entrada e movimentação de Neko |
| Player Combat | Ataques e ações ofensivas |
| Defense System | Bloqueio, parry e esquiva |
| Posture System | Gerenciamento de postura |
| Health System | Vida e aplicação de dano |
| Hitbox System | Detecção de ataques |
| Enemy Controller | Comportamento dos inimigos |
| Boss Controller | Comportamentos específicos de chefes |
| Inventory System | Gerenciamento de itens |
| Equipment System | Equipamentos |
| Economy System | Crunchies e transações |
| Map System | Mapas e exploração |
| Quest System | Missões |
| Dialogue System | Diálogos |
| Progression System | Melhorias e habilidades |
| Save System | Persistência |

A arquitetura definitiva deverá ser documentada em `TECHNICAL_DESIGN.md`.

Não criar uma classe ou singleton para cada linha da tabela automaticamente. A separação deverá seguir responsabilidades reais e necessidades de manutenção.

---

# 24. Protótipo inicial de gameplay

## 24.0. Histórico

O protótipo 2D top-down (validado em 04/11/2026) estabeleceu e testou as regras de combate — ordem de resolução, postura, parry perfeito, telegraphs. Com a migração (ADR-012), ele foi removido da árvore ativa e permanece no histórico Git como referência das regras.

## 24.1. Protótipo 3D — funcionalidades obrigatórias

**Status: implementado no protótipo atual (`scenes/prototype3d/`), pendente de playtest manual.**

1. Neko controlável (placeholder 3D) com movimento relativo à câmera.
2. Câmera third-person com controle livre e colisão.
3. Lock-on com troca de alvo.
4. Colisão com cenário.
5. Ataque básico com espada (hitbox espacial).
6. Inimigo de teste com navegação direta.
7. Ataque inimigo com telegraph legível da câmera third-person.
8. Bloqueio.
9. Parry.
10. Parry perfeito (regra G3 preservada).
11. Barra de postura de Neko.
12. Barra de postura do inimigo.
13. Esquiva com i-frames.
14. Aplicação de dano.
15. Feedback visual e sonoro básico.
16. Arena de testes 3D.

## 24.2. Critérios de aprovação

O protótipo 3D será considerado funcional quando:

- Neko se movimentar corretamente de forma relativa à câmera, com rotação responsiva.
- A câmera mantiver o enquadramento adequado, sem cortar geometria, e o lock-on mantiver o inimigo legível.
- Os ataques atingirem somente quando suas hitboxes estiverem ativas (detecção espacial 3D).
- Os inimigos apresentarem sinais compreensíveis antes dos ataques a partir da câmera third-person.
- O bloqueio funcionar de forma consistente.
- O parry perfeito puder ser diferenciado do bloqueio normal.
- A regra G3 (parry perfeito sem custo de postura de Neko, reduzindo a do inimigo) permanecer intacta.
- O parry perfeito não consumir postura de Neko.
- O parry perfeito reduzir a postura inimiga.
- A esquiva evitar ataques durante seus i-frames.
- A quebra de postura puder ser testada.
- O combate apresentar feedback suficiente para o jogador compreender cada ação.

A quebra de postura poderá ser implementada inicialmente como protótipo, mesmo que suas regras finais ainda não tenham sido aprovadas.

## 24.3. Fora do primeiro protótipo

Não implementar inicialmente:
- Os dez reinos completos.
- Todos os inimigos.
- Todos os chefes.
- Economia completa.
- Todas as armas.
- Sistema completo de missões.
- Campanha completa.
- Progressão definitiva.
- Todas as cutscenes.

A prioridade é validar a qualidade do combate.

---

# 25. Roadmap de gameplay

## Fase 0 — Pré-produção

- Consolidar GDD.
- Definir pilares.
- Organizar documentação.
- Estabelecer direção visual.
- Definir arquitetura inicial.

## Fase 1 — Protótipo técnico

- Movimento.
- Câmera.
- Colisão.
- Ataques.
- Parry.
- Parry perfeito.
- Esquiva.
- Postura.
- Inimigo de teste.
- Arena de combate.

## Fase 2 — Vertical Slice

Criar uma pequena experiência representativa do produto.

Deverá incluir:
- Neko.
- Sabu.
- Um NPC.
- Combate funcional.
- Dois ou três inimigos.
- Um puzzle.
- Uma pequena dungeon.
- Um mini-chefe ou chefe.
- Um equipamento.
- Economia básica.
- Interface.
- Áudio.
- Uma cutscene.
- Salvamento e carregamento.

A vertical slice deverá demonstrar a qualidade pretendida para o jogo final.

## Fase 3 — Sistemas principais

- Inventário.
- Equipamentos.
- Lojas.
- Crunchies.
- Missões.
- Diálogos.
- Progressão.
- Salvamento.
- Configurações.
- Áudio.
- Mapas.
- Viagem rápida.

## Fase 4 — Produção de conteúdo

- Desenvolvimento dos dez reinos.
- Produção de inimigos.
- Produção de chefes.
- Puzzles.
- NPCs.
- Missões.
- Cutscenes.
- Assets.
- Trilha sonora.

## Fase 5 — Alpha

- Campanha jogável.
- Sistemas principais integrados.
- Conteúdo principal implementado.
- Testes de progressão.
- Correção de problemas críticos.

## Fase 6 — Beta

- Balanceamento.
- Otimização.
- Correção de bugs.
- Testes de compatibilidade.
- Revisão de interface.
- Revisão narrativa.

## Fase 7 — Release Candidate

**[SUPERSEDED por N34 (03/12/2026) — jogo público e gratuito, já publicado; fonte da numeração de fases: ROADMAP.md (C8)]**

- Build candidata.
- Testes finais.
- Verificação de saves.
- Verificação de licenças.
- Preparação de distribuição.
- Materiais de lançamento.

## Fase 8 — Lançamento

**[SUPERSEDED por N34 (03/12/2026) — jogo público e gratuito, já publicado; fonte da numeração: ROADMAP.md (C8)]**

- Publicação.
- Monitoramento de problemas.
- Correções necessárias.
- Atualizações, se justificadas.

O roadmap não possui datas obrigatórias.

---

# 26. Questões pendentes

As seguintes decisões ainda precisam ser tomadas:

## Combate
- Janela de parry perfeito (valores provisórios em `combat_defaults.gd`).
- Valores de dano e postura — base confirmada (O5: espada 10, inimigos fracos 30 HP, postura de Neko 60 fixa, parry imperfeito 3/bloqueio 4 — P2/G48); demais valores em aberto.
- ~~Recuperação de postura.~~ **Regras CONFIRMED (G16)** — recuperação automática, também segurando defesa, −50% do acumulado por abate; taxas provisórias em `combat_defaults.gd`.
- ~~Condições de quebra de postura.~~ **CONFIRMED (G17)** — postura cheia quebra.
- ~~Efeitos da quebra de postura.~~ **CONFIRMED (G17)** — Neko cai de joelhos, vulnerável, levantamento acelerável por botão.
- ~~Tipos de dano definitivos.~~ **CONFIRMED (Q9)** — enum mínimo FÍSICO/PROJÉTIL/ESPECIAL, só feedback/VFX (4.12).
- ~~Funcionamento dos ataques à distância.~~ **CONFIRMED (G20/Q10)** — arco, ~50% do dano da espada, recarga 4–6 s (4.5); implementação futura.
- ~~Sistema de cura.~~ **CONFIRMED (G18/Q5)** — Pílula Curativa (6.2).
- ~~Dano residual em bloqueios imperfeitos (OPEN — O5).~~ **CONFIRMED (Q2)** — 0% global + `chip_damage_ratio` por ataque.

## Personagem
- ~~Velocidade de movimento.~~ / ~~Velocidade de ataque.~~ / ~~Duração da esquiva.~~ — valores provisórios centralizados em `combat_defaults.gd` (G19); ajuste por decisão do criador.
- ~~Quantidade de vida inicial.~~ **CONFIRMED (O5)** — 5 corações (10 meios).
- ~~Quantidade de postura inicial.~~ **CONFIRMED (O5)** — 60, fixa.
- Sistema de habilidades — existência, gatilho de desbloqueio e acúmulo de XP confirmados (8.4); fórmulas, custos, níveis, categorias e interface permanecem em aberto.

## Equipamentos
- Categorias definitivas.
- Slots de equipamentos.
- Modificadores.
- Diferenças entre armas.
- Quantidade de armas.

## Exploração
- Ferramentas especiais.
- ~~Critério da porcentagem de exploração.~~ **CONFIRMED (G28)** — categorias separadas (11.5).
- ~~Regras de desbloqueio de mapas.~~ **CONFIRMED (G28)** — compra desbloqueia a visualização; exploração sem mapa permanece possível.
- ~~Regras de desbloqueio do fast travel.~~ **CONFIRMED (G27)** — E no ponto de descanso; livre entre reinos visitados.
- ~~Distribuição de checkpoints.~~ **Sistema CONFIRMED (G25/G26)** — frequentes em áreas comuns, espaçados em dungeons; quantidades por reino OPEN.

## Mundo
- ~~Identidade dos dez reinos.~~ **Nomes e ordem CONFIRMED (M6/O25)**; ambientação/detalhes internos permanecem OPEN.
- ~~Ordem da campanha.~~ **CONFIRMED (M6/O25; revelações por Q16/N26)**.
- Dungeons.
- Chefes.
- Inimigos.
- NPCs.
- Puzzles.
- ~~Localização dos sachês.~~ **CONFIRMED (N25/Q13/R6)** — Kirigakure e Zuleida sem sachê; Skalheim com dois.

## Interface
- Layout da HUD.
- Interface de mapa.
- Interface de inventário.
- Interface de lojas.
- Indicadores de combate.

## Técnica
- ~~Resolução interna.~~ / ~~Tile size.~~ / ~~Escala dos sprites.~~ / ~~Zoom.~~ — itens da direção 2D, **DEPRECATED** (resolução nativa do monitor — G14/D7/ADR-013).
- Estrutura definitiva de cenas.
- Arquitetura de sistemas.

Essas questões não precisam ser resolvidas simultaneamente. Priorize as que afetam diretamente o protótipo e a vertical slice.

---

# 27. Regras para manutenção deste GDD

1. Atualizar o documento quando uma mecânica for aprovada, modificada ou descartada.
2. Não deixar informações contraditórias entre o GDD e os demais documentos.
3. Registrar alterações relevantes em `decisions/`.
4. Manter valores de balanceamento documentados e rastreáveis.
5. Não registrar como implementado algo que exista somente no planejamento.
6. Não registrar como testado algo que não foi efetivamente testado.
7. Separar decisões de game design de detalhes de implementação.
8. Atualizar as questões pendentes conforme novas decisões forem tomadas.

**Princípio de design:** cada mecânica precisa contribuir para a experiência central de Adventure Kitty. Complexidade sem função clara não deve ser adicionada ao jogo.
