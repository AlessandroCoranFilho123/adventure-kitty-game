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

**CONFIRMED — Q5/G18 (12/11/2026): nome oficial = Pílula Curativa** (ícone: pílula de medicamento — asset a produzir); **4 cargas fixas**; cada carga cura **~40% da vida máxima**; obtida no reino 1, no tutorial, via Sabu. Usável em combate, com vulnerabilidade durante o uso; cargas restauradas nos pontos de descanso. **Nota (N35/PD-49):** lojas poderão vender **melhorias de cura** — a interação com as 4 cargas fixas segue em aberto (PD-49).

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

As lojas poderão comercializar (**N35, 04/12/2026 — resposta do criador à Fusão Fase 4**):
- Itens.
- Equipamentos.
- Mapas (para desbloquear a visualização — §11.4; Kirigakure é a exceção única — G59).
- **Melhorias de cura** (estilo semente de cabaça de Sekiro / cachimbo de Nine Sols — interação com as 4 cargas fixas da Pílula: **PD-49**).
- **Materiais colecionáveis** (ex.: flor específica para side quest — a lista pode crescer com decisão do criador).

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

**Confirmado (G27):** desbloqueio pela primeira interação com a **tecla de interação** (regra G46/B-06: sempre por nome de ação) no ponto de descanso; viagem livre entre todos os reinos já visitados. **Custo: zero (N35, 04/12/2026)** — o teleporte é liberado após o primeiro descanso em um banco novo. **OPEN:** quantidades de pontos por reino (G26) e eventuais restrições durante dungeons.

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

Tabela única ação × dispositivo: **`CONTROLS_AND_ACCESSIBILITY.md`, Parte I** (G29/D5/Q11; remapeável — G46). Fonte única — a tabela que existia aqui foi removida na Fusão Fase 4 por estar desatualizada (pré-G46/G47). O **resumo não usa Esc** — Esc abre o menu de pausa, que possui **Salvar e Sair**. **Gamepad: mapeamento integral aprovado (D6)**.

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
- ~~Critério da porcentagem de exploração.~~ **CONFIRMED (G28; EMENDA G59)** — por reino, fórmula por objetivos (11.5).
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

---

# Absorção de PRODUCT_DEFINITION e SCOPE.md (Fase 4 do plano de docs, 04/12/2026)

`PRODUCT_DEFINITION.md` e `SCOPE.md` foram fundidos neste GDD (§28-§37), com as
decisões do criador sobre as divergências (Lista A integral + Lista B itens 10-12 — DECISIONS N35).
Seções duplicadas de conteúdo que já tinha dono foram descartadas com destino registrado:

| Seção absorvida | Destino |
|---|---|
| PD §6 (universo/narrativa) | CHARACTERS.md, NARRATIVE.md, KINGDOMS.md §8 |
| PD §8 (gameplay e sistemas) | GDD §4-§11 (exceções: lojas → §9.3 N35; fast travel custo zero → §11.7) |
| PD §9 (direção artística) | GDD §22 + ART_BIBLE.md |
| PD §10 (áudio) | GDD §18 + AUDIO_BIBLE.md (status G33/D15/G51) |
| PD §12 (escopo) | §36 (SCOPE §6/§8 consolidados) |
| PD §13.1-13.2 | §36.2 (restrições) |
| PD §16 (decisões pendentes) | PENDING_DECISIONS.md / DECISIONS.md (fonte única de estado) |
| SCOPE §4 (protótipo) | GDD §24 + TEST_PLAN §4.1 (gate) |
| SCOPE §13 (relação entre documentos) | INDEX.md |

Originais na tag `docs-pre-cleanup` e no git log.


# 28. Visão, premissa e conceito do produto (ex-PD §1)

#### 1.1. Identidade

**Adventure Kitty** é um jogo single-player de ação e aventura em 3D, com câmera em terceira pessoa atrás de Neko e combate técnico com foco em postura e parry perfeito (migração definida pelo criador em 05/11/2026 — ADR-012).

O jogador controla Neko, um gato antropomórfico laranja que precisa atravessar dez reinos desconhecidos para encontrar dez sachês místicos capazes de conceder um desejo.

O jogo combina:

- Combate de ação com espada.
- Sistema de postura e parry.
- Exploração de cenários interconectados.
- Puzzles ambientais.
- Progressão de personagem.
- Equipamentos e melhorias.
- Chefes obrigatórios e opcionais.
- Narrativa de fantasia, mistério e aventura.

A principal característica de gameplay é o combate baseado em precisão, especialmente o sistema de parry e gerenciamento de postura, combinado com exploração e progressão inspiradas em jogos clássicos de ação e aventura.

#### 1.2. Premissa oficial

Neko, o gato protagonista dessa história, estava em seu quintal brincando quando, de repente, é teletransportado para um mundo desconhecido.

Após conhecer Sabu, um gato ancião, Neko descobre que precisará se aventurar por dez reinos atrás de dez sachês de gato místicos que, quando combinados, podem conceder um pedido.

Querendo voltar para casa, Neko embarca nessa jornada com Sabu, mas ele não sabe que tem bem menos tempo do que imagina.

#### 1.3. Conceito central

A experiência de Adventure Kitty deve transmitir a sensação de uma grande aventura em um mundo fantástico, com exploração recompensadora, combate técnico e uma narrativa que se desenvolve gradualmente.

O jogador deve sentir que está aprendendo a dominar Neko e suas habilidades, descobrindo novos lugares, enfrentando adversários cada vez mais perigosos e compreendendo aos poucos a verdadeira dimensão da ameaça.

---

---

# 29. Definição do produto (ex-PD §2)

| Característica | Definição |
|---|---|
| Nome | Adventure Kitty |
| Gênero principal | Action-adventure |
| Gêneros secundários | RPG, exploração e puzzle |
| Perspectiva | 3D, terceira pessoa (câmera atrás de Neko, com lock-on em combate) |
| Estilo visual | 3D — **cel shading inspirado em Wind Waker (G39 — encerra O26)** |
| Estrutura | Dez reinos |
| Modo de jogo | Single-player |
| Conectividade | Offline |
| Plataforma inicial | Windows |
| Distribuição pretendida | ~~Steam~~ Pública — site próprio (vercel) e repositório GitHub público (N34) |
| ~~Distribuição alternativa — itch.io~~ | Nenhuma (N34 — gratuito) |
| Modelo comercial | ~~Premium~~ Gratuito (N34) |
| Microtransações | Não haverá |
| Idioma inicial | Português brasileiro |
| Sistema operacional mínimo | Windows 10 22H2 ou superior |
| Dificuldade | Única |
| Duração desejada | Menos de 30 horas |
| Orçamento disponível | R$ 0,00 |
| Prazo de desenvolvimento | Sem prazo definido |

**Status:** CONFIRMED, exceto os elementos explicitamente indicados como aproximados ou pendentes neste documento.

#### 2.1. Modelo comercial

~~Adventure Kitty será um produto premium, vendido como um jogo completo.~~ **A4/D15 (12/11/2026): SUPERSEDED POR N34 (03/12/2026) — o jogo será público e gratuito, distribuído no site próprio (vercel) e repositório GitHub público.**

Não haverá:
- Microtransações.
- Compras de moedas com dinheiro real.
- Sistemas de monetização baseados em gacha.
- ~~Conteúdo obrigatório vendido separadamente.~~ (A4/D15 — sem venda)

~~O preço inicial desejado é aproximadamente R$ 10,00, mas esse valor ainda não está definido oficialmente.~~ **[SUPERSEDED POR N34 (03/12/2026): jogo público e gratuito, já publicado no site próprio e GitHub.]**

~~A estratégia de publicação... taxa de publicação da Steam.~~ **Superseded por N34 (03/12/2026): jogo público e gratuito, já publicado no site próprio e GitHub.**

O orçamento de produção disponível é zero. Portanto, o desenvolvimento deverá priorizar ferramentas gratuitas, recursos próprios e serviços sem custos obrigatórios.

---

---

# 30. Público-alvo e posicionamento (ex-PD §3 — HISTÓRICO R5)

**Status: HISTÓRICO (R5, 12/11/2026) — razão atualizada por N34 (03/12/2026): o jogo será **público e gratuito** (antes: uso pessoal — D15/A4); este público-alvo não é reescrito nem atualizado criativamente.**

#### 3.1. Público principal

O público pretendido inclui:

- Jogadores jovens e adultos.
- Jogadores casuais interessados em jogos de aventura.
- Fãs de jogos de ação e exploração.
- Jogadores que apreciam combate baseado em precisão.
- Fãs de jogos de ação-aventura em 3D com combate técnico.
- Jogadores que gostam de descobrir segredos e explorar cenários.

#### 3.2. Referências de público

O posicionamento pretende alcançar jogadores que apreciam experiências encontradas em jogos como:

- The Legend of Zelda: A Link to the Past.
- Sekiro: Shadows Die Twice.
- Nine Sols.
- Eastward.

Essas referências representam diferentes aspectos do produto:

| Referência | Aspecto de inspiração |
|---|---|
| The Legend of Zelda: A Link to the Past | Exploração, puzzles, estrutura de aventura e progressão |
| Sekiro: Shadows Die Twice | Combate baseado em postura, defesa e parry |
| Nine Sols | Combate técnico, precisão e confrontos contra chefes |
| Eastward | Densidade de detalhes, composição de cenários e riqueza visual (referência conceitual) |

As referências devem orientar decisões de design, não resultar em cópia de personagens, mapas, modelos, sistemas proprietários ou identidade visual.

#### 3.3. Posicionamento

Adventure Kitty busca combinar a acessibilidade visual e narrativa de uma aventura protagonizada por um gato com um sistema de combate que exige atenção, precisão e aprendizado.

O jogo não deve ser apresentado como um Soulslike apenas por possuir combate desafiador ou parry.

Seu gênero principal permanece Action-adventure.

---

---

# 31. Pilares e diferenciais (ex-PD §4-5)

Os pilares abaixo representam os elementos que devem orientar as decisões de desenvolvimento.

### 4.1. Combate técnico e satisfatório

<badge color="success">Pilar principal</badge>

O combate é um dos principais diferenciais de Adventure Kitty.

O jogador deverá dominar:
- Ataques direcionais.
- Ataques carregados.
- Ataques à distância.
- Bloqueio.
- Parry.
- Parry perfeito.
- Esquiva.
- Gerenciamento de postura.
- Leitura dos movimentos inimigos.

A vitória não deve depender apenas de acumular atributos ou pressionar continuamente o botão de ataque.

O domínio das mecânicas de combate deve ter impacto direto no desempenho do jogador.

### 4.2. Exploração recompensadora

Os dez reinos devem oferecer ambientes interessantes para explorar.

A exploração deverá incluir:
- Caminhos alternativos.
- Áreas secretas.
- Baús.
- Puzzles.
- NPCs.
- Lojas.
- Chefes opcionais.
- Equipamentos.
- Melhorias permanentes.
- Recompensas escondidas.

O jogador deve encontrar motivos para explorar além do caminho obrigatório.

### 4.3. Progressão significativa

A progressão deverá permitir que Neko se torne mais preparado para enfrentar os desafios.

Novas armas, habilidades, equipamentos e ferramentas deverão alterar as possibilidades de combate e exploração.

Melhorias permanentes também deverão permitir evolução dos atributos.

### 4.4. Identidade visual marcante

A direção artística será 3D, com identidade própria e densidade de detalhes como objetivo de qualidade (**cel shading Wind Waker — G39, encerra O26**).

O mundo deverá possuir identidade visual própria, com cenários expressivos, personagens reconhecíveis, animações consistentes e efeitos visuais que reforcem o combate.

A riqueza visual não deverá comprometer a leitura dos elementos importantes durante a ação.

### 4.5. Narrativa progressiva

A história deverá apresentar informações gradualmente.

O jogador começará acreditando que a missão consiste em reunir os dez sachês para voltar para casa.

Com o avanço da campanha, descobrirá que existe uma ameaça muito maior e que Sabu esconde informações importantes.

A narrativa deverá equilibrar aventura, humor, mistério, fantasia e momentos emocionais.

---

---

### 5.1. Protagonista e identidade

Neko é um gato antropomórfico laranja que utiliza uma espada como arma principal.

A identidade do protagonista deve ser reconhecível e consistente em todas as representações visuais.

O nome Adventure Kitty faz referência ao fato de o protagonista ser um gato. A palavra *Neko* também significa gato em japonês.

### 5.2. Sistema de combate baseado em postura

Adventure Kitty terá um sistema de postura para impedir que a defesa passiva seja sempre a estratégia mais eficiente.

O parry perfeito terá uma propriedade específica:

- Não consome a postura de Neko.
- Reduz a postura do adversário.

Essa mecânica deverá recompensar jogadores que conseguem identificar e responder corretamente aos ataques inimigos.

### 5.3. Dez reinos com identidades próprias

A campanha será estruturada em dez reinos.

Cada reino deverá possuir:
- Identidade visual.
- Ambientação.
- Referências culturais e geográficas.
- Inimigos.
- Desafios.
- Puzzles.
- Personagens.
- Sachês distribuídos por N25/Q13/R6 — Kirigakure (1º) e Zuleida (4º) sem sachê; Skalheim com dois; demais reinos com um (protegido pelo chefe).

Os reinos poderão utilizar referências de diferentes países e culturas, mas não serão representações literais desses países.

A pesquisa cultural deverá ser feita com cuidado, evitando estereótipos e o uso descontextualizado de elementos culturais ou religiosos.

### 5.4. Mistério narrativo

A jornada deverá revelar progressivamente:
- A verdadeira situação do reino de Neko.
- A razão pela qual Sabu não pode ajudá-lo diretamente.
- A história dos dez anciões.
- A origem dos sachês.
- Os objetivos do antagonista.
- A ameaça representada pela reunião dos dez sachês.

---

---

# 32. Duração da campanha (ex-PD §7; §7.1-7.2 → KINGDOMS §8/NARRATIVE/GDD §12)

### 7.1. Dez reinos

**Status:** CONFIRMED

A campanha será composta por dez reinos.

Os dez sachês distribuem-se conforme a estrutura narrativa (N25 — Skalheim abriga dois).

Os reinos deverão apresentar diferenças relevantes de ambientação, desafios, personagens e identidade visual.

Não devem ser apenas variações estéticas de um mesmo cenário.

### 7.2. Progressão da campanha

A campanha deverá permitir uma progressão gradual de dificuldade e complexidade.

A estrutura geral deverá considerar:

1. Apresentação de Neko e Sabu.
2. Introdução ao mundo e às regras dos sachês.
3. Aprendizado das mecânicas de exploração e combate.
4. Apresentação dos reinos e de suas características.
5. Crescimento da ameaça do antagonista.
6. Descoberta de informações escondidas por Sabu.
7. Confrontos mais difíceis nos reinos dominados pelo terror.
8. Recuperação dos sachês em posse do antagonista.
9. Confronto final no último reino.
10. Conclusão da jornada.

Essa sequência representa uma estrutura de alto nível. A distribuição exata dos acontecimentos entre os dez reinos ainda é uma decisão de design em aberto.

#### 7.3. Duração

**Status:** CONFIRMED — objetivo aproximado.

A campanha não deverá ultrapassar 30 horas.

O objetivo é oferecer uma experiência concentrada, sem prolongar artificialmente a duração por meio de atividades repetitivas.

A duração real deverá ser validada por testes de jogo.

---

---

# 33. Plataforma e tecnologia (ex-PD §11)

#### 11.1. Plataforma inicial

**Status:** CONFIRMED — requisito pretendido (validação em hardware pendente).

- ~~Windows é a primeira plataforma de lançamento.~~ **(N34: distribuição pública no site próprio e GitHub — sem lojas; plataforma de desenvolvimento: Windows 10 22H2+)**
- **Sistema operacional mínimo: Windows 10 22H2 ou superior** — decisão do criador (04/11/2026, ADR-011). Windows 7, 8 e 8.1 não são suportados oficialmente.
- Windows 11 e versões posteriores compatíveis com a engine fazem parte do alvo.
- O requisito é **pretendido, não comprovado**: a versão da engine, o renderizador e a build exportada ainda devem ser validados em hardware real (`release/DISTRIBUTION.md` §3).
- Suporte geral do Windows 10 foi encerrado pela Microsoft em 14/10/2025. Isso não impede a distribuição, mas não se deve confundir compatibilidade do jogo com suporte de segurança do sistema operacional.
- O jogo será single-player e funcionará offline.
- Outras plataformas poderão ser avaliadas futuramente, mas não fazem parte do escopo inicial confirmado.

#### 11.2. Engine e linguagem

**Status:** CONFIRMED — decidido pelo criador e verificado no ambiente.

- Engine: Godot 4.7.2 Stable (binário `4.7.2.stable.official` confirmado no ambiente em 04/11/2026).
- Linguagem: GDScript.
- Tipagem: estática sempre que apropriado.
- Renderização: 3D (interface em camadas 2D). Migração definida em 05/11/2026 (ADR-012).
- Plataforma de build inicial: Windows x64.

A configuração real do projeto deve ser mantida nessa versão. Versões beta não deverão ser utilizadas como base de produção.

A escolha técnica prioriza estabilidade, simplicidade de manutenção e ausência de custos de licenciamento.

#### 11.3. Requisitos de desempenho

**Status:** PROPOSED

Meta inicial de desempenho: 60 FPS.

O projeto deverá considerar:
- Consistência de câmera (terceira pessoa, colisão, lock-on).
- Otimização de partículas.
- Gerenciamento eficiente de cenas e draw calls.
- Controle de memória.
- Carregamento de recursos.
- Desempenho do renderizador em GPUs compatíveis (Compatibility).

Os requisitos definitivos de resolução e desempenho deverão ser validados em hardware real.

---

---

# 34. Critérios de qualidade do produto (ex-PD §14)

Adventure Kitty deverá atender aos seguintes princípios de qualidade:

#### 14.1. Gameplay

- Controles responsivos.
- Combate legível.
- Parry satisfatório.
- Animações coerentes com as hitboxes.
- Inimigos com comportamentos compreensíveis.
- Progressão equilibrada.
- Puzzles que não sejam repetitivos ou excessivamente artificiais.

#### 14.2. Narrativa

- Coerência entre os dez reinos.
- Desenvolvimento gradual da história.
- Personagens com identidades próprias.
- Revelações bem posicionadas.
- Diálogos consistentes.
- Ausência de contradições narrativas.

#### 14.3. Visual

- Identidade visual consistente.
- Animações fluidas e legíveis.
- Boa legibilidade de combate a partir da câmera third-person.
- Cenários detalhados sem excesso de ruído visual.
- Interface integrada à direção artística.

#### 14.4. Técnico

- Código organizado e sustentável.
- Ausência de dependências desnecessárias.
- Sistema de salvamento confiável.
- Boa estabilidade.
- Desempenho consistente.
- Testes das mecânicas fundamentais.
- Compatibilidade com Windows.

---

---

# 35. Critérios de sucesso (ex-PD §15)

O produto será considerado bem-sucedido em relação à sua proposta quando:

1. O combate for satisfatório e recompensar domínio do parry.
2. A postura criar decisões reais entre atacar e defender.
3. A exploração dos reinos for interessante e recompensadora.
4. Os dez reinos apresentarem identidades distintas.
5. A progressão de Neko for perceptível.
6. Os chefes apresentarem desafios interessantes.
7. A narrativa mantiver coerência e despertar interesse.
8. A direção visual apresentar identidade própria.
9. O jogo puder ser concluído sem depender de chefes opcionais.
10. A campanha oferecer uma experiência completa sem prolongamento artificial.
11. O produto funcionar de maneira estável e confiável.

Esses critérios são qualitativos. Métricas quantitativas de desempenho, duração, testes e aceitação poderão ser definidas durante a produção.

---

---

# 36. Escopo e prioridades (ex-SCOPE.md)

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

### 2.1. Consequências das restrições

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

O projeto será dividido em quatro níveis de escopo.

| Nível | Descrição |
|---|---|
| Prototype | Validação das mecânicas fundamentais |
| Vertical Slice | Pequena experiência representativa do produto |
| ~~Initial Release — Jogo comercial completo~~ | Versão final = campanha principal (R3, 12/11/2026 — A4/D15) |
| ~~Post-launch~~ | Sem ciclo comercial pós-lançamento (N34 — jogo público e gratuito); correções e melhorias continuam no jogo público |

Cada nível deverá possuir critérios próprios de conclusão.

Não considerar uma funcionalidade do jogo completo como obrigatória no primeiro protótipo.

> **§4 (escopo do protótipo) foi descartado na fusão — duplicado de GDD §24 + TEST_PLAN §4.1 (gate).**

### 5.1. Objetivo

A Vertical Slice deverá demonstrar uma pequena parte de Adventure Kitty com qualidade próxima à pretendida para o produto final.

Ela deverá validar não apenas o combate, mas também a integração entre narrativa, exploração, arte, áudio e sistemas.

### 5.2. Conteúdo obrigatório

#### Personagens
- Neko.
- Sabu.
- Pelo menos um NPC adicional.

#### Combate
- Sistema de combate funcional.
- Postura.
- Parry.
- Parry perfeito.
- Esquiva.
- Dois ou três tipos de inimigos.
- Um mini-chefe ou chefe.

#### Exploração
- Uma pequena região explorável.
- Caminhos alternativos.
- Pelo menos um segredo.
- Um puzzle ambiental.
- Uma pequena dungeon ou área de desafio.

#### Progressão
- Um equipamento.
- Uma melhoria permanente.
- Crunchies.
- Uma loja ou vendedor.

#### Narrativa
- Apresentação de Neko.
- Apresentação de Sabu.
- Introdução ao mundo.
- Uma sequência narrativa ou cutscene.
- Diálogos funcionais.

#### Interface
- HUD.
- Vida em corações com metades (O5).
- Barra de postura.
- Inventário básico.
- Interface de interação.
- Interface de loja.

#### Áudio
- Música ambiente.
- Efeitos de combate.
- Efeitos de parry.
- Efeitos de interface.

#### Técnico
- Save/load funcional.
- Configurações básicas.
- Build executável para Windows.

### 5.3. Critérios de aprovação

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

~~A versão comercial inicial deverá conter...~~ (A4/D15: sem versão comercial — o escopo abaixo descreve a experiência-alvo da **versão final**: campanha principal completa, R3).

### 6.1. Personagem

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

### 6.2. Combate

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

### 6.3. Mundo

**Status: IN SCOPE**

- Dez reinos.
- Dez sachês místicos, distribuídos conforme a estrutura narrativa (N25/DECISIONS.md): 1 com Sabu + 6 encontrados nos reinos + 3 com o grupo de Ryco — não existe correspondência de um sachê por reino (o reino final, Skalheim, possui dois). **Q13 (12/11/2026): Kirigakure (1º) e Oásis de Zuleida (4º) ficam sem sachê — seus chefes protegem, **um uma habilidade e o outro um equipamento**; A6/D21 (12/11/2026): Ignis protege a habilidade, Zuleida o equipamento: o GANCHO (D21 emendada por G60, 28/11/2026 — PD-11 RESOLVIDA).**
- NPCs.
- Lojas.
- Vendedores ambulantes.
- Áreas secretas.
- Puzzles.
- Dungeons ou áreas de desafio.
- Caminhos alternativos.
- Pontos de descanso ou checkpoints, conforme sistema definitivo.

Os dez reinos devem ser produzidos de forma gradual, utilizando sistemas reutilizáveis.

### 6.4. Narrativa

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

### 6.5. Progressão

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

### 6.6. Economia

**Status: IN SCOPE**

- Crunchies.
- Coleta de recursos.
- Baús.
- Recompensas de puzzles.
- Recompensas de missões.
- Lojas.
- Vendedores ambulantes.
- Compra de equipamentos.
- Compra de **melhorias de cura** (estilo semente de cabaça — N35; melhorias de **vida** NÃO são de loja — G13).
- Compra de **materiais colecionáveis** (N35).
- Compra de mapas.
- Venda de determinados itens.

### 6.7. Inventário

**Status: IN SCOPE**

- Inventário sem limite fixo de slots.
- Uma entrada por tipo de item.
- Quantidades acumuláveis.
- Organização por categorias, conforme necessidade.
- Gerenciamento de equipamentos.

Não haverá crafting (fora do escopo confirmado).

Consumíveis também não fazem parte do escopo confirmado.

### 6.8. Exploração e mapas

**Status: IN SCOPE**

- Exploração sem necessidade de possuir mapas.
- Compra de mapas para desbloquear sua visualização — **Kirigakure é exceção única** (liberado desde o início — G59).
- Registro das áreas exploradas.
- Porcentagem de exploração.
- Caminhos alternativos.
- Segredos.
- Ferramentas de exploração.
- Fast travel entre reinos.

### 6.9. Chefes

**Status: IN SCOPE**

- Chefes obrigatórios.
- Chefes opcionais.
- Chefes dos dois reinos dominados pelo terror.
- Antagonista como confronto final.

Chefes opcionais concederão melhorias permanentes de vida (corações — O5). Sem atributo de defesa.

A campanha deverá ser concluível sem derrotar todos os chefes opcionais.

### 6.10. Salvamento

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

### 6.11. Interface e configurações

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

### 6.12. Áudio

**Status: IN SCOPE**

- Trilha sonora.
- Música dos reinos.
- Música de chefes.
- Efeitos de combate.
- Efeitos de interface.
- Ambiência.
- Efeitos de interação.

Todos os recursos deverão possuir **licença verificada e registrada, critério conservador (Q21)** — uso público (N34) não elimina o registro.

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

### 10.1. Classificação

| Prioridade | Significado |
|---|---|
| P0 | Essencial para o próximo marco de desenvolvimento |
| P1 | Necessária para o produto completo |
| P2 | Melhoria relevante, mas não bloqueante |
| P3 | Opcional ou futura |

### 10.2. Prioridades atuais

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

### 10.3. Riscos da migração 3D (ADR-012)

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

### 11.1. Regra geral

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

### 11.2. Processo de aprovação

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

### 11.3. Proibição de expansão silenciosa

A IA não deverá adicionar funcionalidades ao projeto apenas porque parecem interessantes.

Não transformar:
- Ideias de conversa em requisitos.
- Exemplos em funcionalidades obrigatórias.
- Sugestões em decisões aprovadas.
- Possibilidades futuras em sistemas atuais.

Adventure Kitty estará pronto para a versão final (R3) quando:

### Gameplay
- Combate estiver funcional e balanceado.
- Todas as mecânicas fundamentais estiverem implementadas.
- Inimigos apresentarem comportamentos coerentes.
- Chefes forem desafiadores e justos.
- Progressão funcionar corretamente.
- Exploração estiver integrada aos sistemas.

### Conteúdo
- Os dez reinos estiverem concluídos.
- Os dez sachês estiverem integrados à campanha.
- A narrativa principal estiver completa.
- Os chefes obrigatórios e opcionais estiverem implementados.
- Missões e puzzles estiverem revisados.
- O jogo puder ser concluído.

### Técnico
- Save/load estiver confiável.
- Não existirem bugs críticos conhecidos.
- Desempenho estiver adequado.
- Requisito mínimo Windows 10 22H2+ roda na máquina do criador (R8/O24) (build exportada).
- Build Windows estiver validada.
- Interface estiver funcional.
- Licenças de recursos externos estiverem verificadas.

### Comercial — **SUPERSEDED POR N34 (03/12/2026): jogo público e gratuito.** Critério de versão final (R3): campanha principal completa e jogável (modo história, chefes obrigatórios, diálogos completos) — opcionais não obrigatórios
- ~~Página de distribuição preparada.~~ (N34 — já publicada no site próprio e GitHub)
- ~~Materiais promocionais disponíveis.~~ (N34 — jogo gratuito, sem materiais comerciais)
- ~~Preço definido.~~ (N34 — gratuito)
- ~~Classificação indicativa avaliada.~~ (N34 — jogo gratuito, sem classificação obrigatória)
- Licenças e avisos necessários incluídos. *(permanece como item de qualidade — R4/Q21: proveniência registrada)*
- Build final validada.Este documento define os limites de desenvolvimento de Adventure Kitty.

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

### 2.1. Consequências das restrições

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

O projeto será dividido em quatro níveis de escopo.

| Nível | Descrição |
|---|---|
| Prototype | Validação das mecânicas fundamentais |
| Vertical Slice | Pequena experiência representativa do produto |
| ~~Initial Release — Jogo comercial completo~~ | Versão final = campanha principal (R3, 12/11/2026 — A4/D15) |
| ~~Post-launch~~ | Sem ciclo comercial pós-lançamento (N34 — jogo público e gratuito); correções e melhorias continuam no jogo público |

Cada nível deverá possuir critérios próprios de conclusão.

Não considerar uma funcionalidade do jogo completo como obrigatória no primeiro protótipo.

> **§4 (escopo do protótipo) foi descartado na fusão — duplicado de GDD §24 + TEST_PLAN §4.1 (gate).**

### 5.1. Objetivo

A Vertical Slice deverá demonstrar uma pequena parte de Adventure Kitty com qualidade próxima à pretendida para o produto final.

Ela deverá validar não apenas o combate, mas também a integração entre narrativa, exploração, arte, áudio e sistemas.

### 5.2. Conteúdo obrigatório

#### Personagens
- Neko.
- Sabu.
- Pelo menos um NPC adicional.

#### Combate
- Sistema de combate funcional.
- Postura.
- Parry.
- Parry perfeito.
- Esquiva.
- Dois ou três tipos de inimigos.
- Um mini-chefe ou chefe.

#### Exploração
- Uma pequena região explorável.
- Caminhos alternativos.
- Pelo menos um segredo.
- Um puzzle ambiental.
- Uma pequena dungeon ou área de desafio.

#### Progressão
- Um equipamento.
- Uma melhoria permanente.
- Crunchies.
- Uma loja ou vendedor.

#### Narrativa
- Apresentação de Neko.
- Apresentação de Sabu.
- Introdução ao mundo.
- Uma sequência narrativa ou cutscene.
- Diálogos funcionais.

#### Interface
- HUD.
- Vida em corações com metades (O5).
- Barra de postura.
- Inventário básico.
- Interface de interação.
- Interface de loja.

#### Áudio
- Música ambiente.
- Efeitos de combate.
- Efeitos de parry.
- Efeitos de interface.

#### Técnico
- Save/load funcional.
- Configurações básicas.
- Build executável para Windows.

### 5.3. Critérios de aprovação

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

~~A versão comercial inicial deverá conter...~~ (A4/D15: sem versão comercial — o escopo abaixo descreve a experiência-alvo da **versão final**: campanha principal completa, R3).

### 6.1. Personagem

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

### 6.2. Combate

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

### 6.3. Mundo

**Status: IN SCOPE**

- Dez reinos.
- Dez sachês místicos, distribuídos conforme a estrutura narrativa (N25/DECISIONS.md): 1 com Sabu + 6 encontrados nos reinos + 3 com o grupo de Ryco — não existe correspondência de um sachê por reino (o reino final, Skalheim, possui dois). **Q13 (12/11/2026): Kirigakure (1º) e Oásis de Zuleida (4º) ficam sem sachê — seus chefes protegem, **um uma habilidade e o outro um equipamento**; A6/D21 (12/11/2026): Ignis protege a habilidade, Zuleida o equipamento: o GANCHO (D21 emendada por G60, 28/11/2026 — PD-11 RESOLVIDA).**
- NPCs.
- Lojas.
- Vendedores ambulantes.
- Áreas secretas.
- Puzzles.
- Dungeons ou áreas de desafio.
- Caminhos alternativos.
- Pontos de descanso ou checkpoints, conforme sistema definitivo.

Os dez reinos devem ser produzidos de forma gradual, utilizando sistemas reutilizáveis.

### 6.4. Narrativa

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

### 6.5. Progressão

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

### 6.6. Economia

**Status: IN SCOPE**

- Crunchies.
- Coleta de recursos.
- Baús.
- Recompensas de puzzles.
- Recompensas de missões.
- Lojas.
- Vendedores ambulantes.
- Compra de equipamentos.
- Compra de **melhorias de cura** (estilo semente de cabaça — N35; melhorias de **vida** NÃO são de loja — G13).
- Compra de **materiais colecionáveis** (N35).
- Compra de mapas.
- Venda de determinados itens.

### 6.7. Inventário

**Status: IN SCOPE**

- Inventário sem limite fixo de slots.
- Uma entrada por tipo de item.
- Quantidades acumuláveis.
- Organização por categorias, conforme necessidade.
- Gerenciamento de equipamentos.

Não haverá crafting (fora do escopo confirmado).

Consumíveis também não fazem parte do escopo confirmado.

### 6.8. Exploração e mapas

**Status: IN SCOPE**

- Exploração sem necessidade de possuir mapas.
- Compra de mapas para desbloquear sua visualização — **Kirigakure é exceção única** (liberado desde o início — G59).
- Registro das áreas exploradas.
- Porcentagem de exploração.
- Caminhos alternativos.
- Segredos.
- Ferramentas de exploração.
- Fast travel entre reinos.

### 6.9. Chefes

**Status: IN SCOPE**

- Chefes obrigatórios.
- Chefes opcionais.
- Chefes dos dois reinos dominados pelo terror.
- Antagonista como confronto final.

Chefes opcionais concederão melhorias permanentes de vida (corações — O5). Sem atributo de defesa.

A campanha deverá ser concluível sem derrotar todos os chefes opcionais.

### 6.10. Salvamento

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

### 6.11. Interface e configurações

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

### 6.12. Áudio

**Status: IN SCOPE**

- Trilha sonora.
- Música dos reinos.
- Música de chefes.
- Efeitos de combate.
- Efeitos de interface.
- Ambiência.
- Efeitos de interação.

Todos os recursos deverão possuir **licença verificada e registrada, critério conservador (Q21)** — uso público (N34) não elimina o registro.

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

### 10.1. Classificação

| Prioridade | Significado |
|---|---|
| P0 | Essencial para o próximo marco de desenvolvimento |
| P1 | Necessária para o produto completo |
| P2 | Melhoria relevante, mas não bloqueante |
| P3 | Opcional ou futura |

### 10.2. Prioridades atuais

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

### 10.3. Riscos da migração 3D (ADR-012)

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

### 11.1. Regra geral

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

### 11.2. Processo de aprovação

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

### 11.3. Proibição de expansão silenciosa

A IA não deverá adicionar funcionalidades ao projeto apenas porque parecem interessantes.

Não transformar:
- Ideias de conversa em requisitos.
- Exemplos em funcionalidades obrigatórias.
- Sugestões em decisões aprovadas.
- Possibilidades futuras em sistemas atuais.

Adventure Kitty estará pronto para a versão final (R3) quando:

### Gameplay
- Combate estiver funcional e balanceado.
- Todas as mecânicas fundamentais estiverem implementadas.
- Inimigos apresentarem comportamentos coerentes.
- Chefes forem desafiadores e justos.
- Progressão funcionar corretamente.
- Exploração estiver integrada aos sistemas.

### Conteúdo
- Os dez reinos estiverem concluídos.
- Os dez sachês estiverem integrados à campanha.
- A narrativa principal estiver completa.
- Os chefes obrigatórios e opcionais estiverem implementados.
- Missões e puzzles estiverem revisados.
- O jogo puder ser concluído.

### Técnico
- Save/load estiver confiável.
- Não existirem bugs críticos conhecidos.
- Desempenho estiver adequado.
- Requisito mínimo Windows 10 22H2+ roda na máquina do criador (R8/O24) (build exportada).
- Build Windows estiver validada.
- Interface estiver funcional.
- Licenças de recursos externos estiverem verificadas.

### Comercial — **SUPERSEDED POR N34 (03/12/2026): jogo público e gratuito.** Critério de versão final (R3): campanha principal completa e jogável (modo história, chefes obrigatórios, diálogos completos) — opcionais não obrigatórios
- ~~Página de distribuição preparada.~~ (N34 — já publicada no site próprio e GitHub)
- ~~Materiais promocionais disponíveis.~~ (N34 — jogo gratuito, sem materiais comerciais)
- ~~Preço definido.~~ (N34 — gratuito)
- ~~Classificação indicativa avaliada.~~ (N34 — jogo gratuito, sem classificação obrigatória)
- Licenças e avisos necessários incluídos. *(permanece como item de qualidade — R4/Q21: proveniência registrada)*
- Build final validada.

## 13. Produção assistida por IA e propriedade intelectual (ex-PD §13)

## 13.3. Produção individual assistida por IA

O fluxo prevê utilização de IA para:
- Apoio à programação.
- Organização de documentação.
- Pesquisa.
- Planejamento.
- Revisão técnica.
- Apoio ao game design.

A IA não deve tomar decisões criativas definitivas sem aprovação do criador.

Todo código gerado deverá ser revisado, testado e integrado de forma controlada.

### 13.4. Propriedade intelectual

As referências de jogos comerciais devem ser utilizadas como inspiração conceitual.

Não utilizar:
- Sprites extraídos de outros jogos.
- Trilhas sonoras protegidas.
- Personagens copiados.
- Cenários reproduzidos.
- Logos de terceiros.
- Assets sem licença compatível.

Todos os recursos externos devem ser registrados em um inventário de assets e licenças.

---


---

# 37. Diretriz final do produto (ex-PD §17 + SCOPE §14)

Adventure Kitty deverá ser desenvolvido como um jogo de ação e aventura com identidade própria.

O combate técnico, a exploração dos dez reinos, a progressão e a narrativa devem funcionar como partes integradas da mesma experiência.

O projeto não deve crescer artificialmente em complexidade. Cada sistema precisa ter uma função clara dentro do produto.

A prioridade é construir uma experiência jogável, coesa, visualmente consistente e tecnicamente sustentável, respeitando as limitações de orçamento e produção.

**Princípio central: qualidade e consistência antes de quantidade de conteúdo.**

**(ex-SCOPE.md §14):**

Adventure Kitty deverá ser desenvolvido em etapas.

O objetivo não é produzir a maior quantidade possível de funcionalidades, mas construir um jogo completo, consistente e de qualidade.

A produção dos dez reinos só deverá avançar em escala depois que o protótipo e a Vertical Slice demonstrarem que os sistemas fundamentais funcionam.

A ausência de prazo não justifica expansão ilimitada.

**Regra central: qualquer funcionalidade que não fortaleça diretamente a experiência principal deverá justificar seu custo antes de entrar no escopo.**
