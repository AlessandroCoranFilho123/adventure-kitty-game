# Adventure Kitty — Product Definition

> **Documento:** Product Definition  
> **Projeto:** Adventure Kitty  
> **Status:** Em desenvolvimento  
> **Versão:** 2.1 (migração 3D — ADR-012)  
> **Última atualização:** 15/11/2026  
> **Tipo:** Definição de produto  
> **Público:** Desenvolvimento, game design, narrativa, arte e produção.

---

# 1. Visão geral do produto

## 1.1. Identidade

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

## 1.2. Premissa oficial

Neko, o gato protagonista dessa história, estava em seu quintal brincando quando, de repente, é teletransportado para um mundo desconhecido.

Após conhecer Sabu, um gato ancião, Neko descobre que precisará se aventurar por dez reinos atrás de dez sachês de gato místicos que, quando combinados, podem conceder um pedido.

Querendo voltar para casa, Neko embarca nessa jornada com Sabu, mas ele não sabe que tem bem menos tempo do que imagina.

## 1.3. Conceito central

A experiência de Adventure Kitty deve transmitir a sensação de uma grande aventura em um mundo fantástico, com exploração recompensadora, combate técnico e uma narrativa que se desenvolve gradualmente.

O jogador deve sentir que está aprendendo a dominar Neko e suas habilidades, descobrindo novos lugares, enfrentando adversários cada vez mais perigosos e compreendendo aos poucos a verdadeira dimensão da ameaça.

---

# 2. Definição do produto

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

## 2.1. Modelo comercial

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

# 3. Público-alvo

**Status: HISTÓRICO (R5, 12/11/2026)** — o jogo é de uso pessoal (D15/A4); este público-alvo não é reescrito nem atualizado criativamente.

## 3.1. Público principal

O público pretendido inclui:

- Jogadores jovens e adultos.
- Jogadores casuais interessados em jogos de aventura.
- Fãs de jogos de ação e exploração.
- Jogadores que apreciam combate baseado em precisão.
- Fãs de jogos de ação-aventura em 3D com combate técnico.
- Jogadores que gostam de descobrir segredos e explorar cenários.

## 3.2. Referências de público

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

## 3.3. Posicionamento

Adventure Kitty busca combinar a acessibilidade visual e narrativa de uma aventura protagonizada por um gato com um sistema de combate que exige atenção, precisão e aprendizado.

O jogo não deve ser apresentado como um Soulslike apenas por possuir combate desafiador ou parry.

Seu gênero principal permanece Action-adventure.

---

# 4. Pilares fundamentais do produto

Os pilares abaixo representam os elementos que devem orientar as decisões de desenvolvimento.

## 4.1. Combate técnico e satisfatório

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

## 4.2. Exploração recompensadora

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

## 4.3. Progressão significativa

A progressão deverá permitir que Neko se torne mais preparado para enfrentar os desafios.

Novas armas, habilidades, equipamentos e ferramentas deverão alterar as possibilidades de combate e exploração.

Melhorias permanentes também deverão permitir evolução dos atributos.

## 4.4. Identidade visual marcante

A direção artística será 3D, com identidade própria e densidade de detalhes como objetivo de qualidade (**cel shading Wind Waker — G39, encerra O26**).

O mundo deverá possuir identidade visual própria, com cenários expressivos, personagens reconhecíveis, animações consistentes e efeitos visuais que reforcem o combate.

A riqueza visual não deverá comprometer a leitura dos elementos importantes durante a ação.

## 4.5. Narrativa progressiva

A história deverá apresentar informações gradualmente.

O jogador começará acreditando que a missão consiste em reunir os dez sachês para voltar para casa.

Com o avanço da campanha, descobrirá que existe uma ameaça muito maior e que Sabu esconde informações importantes.

A narrativa deverá equilibrar aventura, humor, mistério, fantasia e momentos emocionais.

---

# 5. Diferenciais do produto

## 5.1. Protagonista e identidade

Neko é um gato antropomórfico laranja que utiliza uma espada como arma principal.

A identidade do protagonista deve ser reconhecível e consistente em todas as representações visuais.

O nome Adventure Kitty faz referência ao fato de o protagonista ser um gato. A palavra *Neko* também significa gato em japonês.

## 5.2. Sistema de combate baseado em postura

Adventure Kitty terá um sistema de postura para impedir que a defesa passiva seja sempre a estratégia mais eficiente.

O parry perfeito terá uma propriedade específica:

- Não consome a postura de Neko.
- Reduz a postura do adversário.

Essa mecânica deverá recompensar jogadores que conseguem identificar e responder corretamente aos ataques inimigos.

## 5.3. Dez reinos com identidades próprias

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

## 5.4. Mistério narrativo

A jornada deverá revelar progressivamente:
- A verdadeira situação do reino de Neko.
- A razão pela qual Sabu não pode ajudá-lo diretamente.
- A história dos dez anciões.
- A origem dos sachês.
- Os objetivos do antagonista.
- A ameaça representada pela reunião dos dez sachês.

---

# 6. Universo e narrativa

## 6.1. Protagonista: Neko

**Status:** CONFIRMED

- Espécie: gato antropomórfico.
- Cor: laranja.
- Arma principal: espada.
- Arma futura possível: machado.
- Origem: seu próprio quintal, em outro reino ou dimensão.
- Objetivo inicial: retornar para casa.
- Objetivo durante a campanha: reunir os dez sachês místicos.

Neko possui um potencial extraordinário ainda não despertado.

Sabu consegue sentir esse potencial e reconhece que Neko pode ser a pessoa adequada para salvar o mundo.

Não existe uma conexão familiar ou profecia previamente estabelecida entre os dois.

## 6.2. Sabu

**Status:** CONFIRMED

Sabu é um gato ancião com poderes dimensionais.

Características estabelecidas:
- Consegue criar portais entre dimensões.
- Foi responsável por transportar Neko para o mundo desconhecido.
- Esconde inicialmente seus poderes e sua participação no teletransporte.
- É o último dos dez anciões ainda vivo.
- Está vivo há mais de 200 anos.
- Evitou utilizar seus poderes excessivamente para não acelerar seu envelhecimento.
- Não possui energia suficiente para reunir os sachês ou enfrentar diretamente a ameaça atual.
- Esconde de Neko que seu reino está ameaçado de devastação.

O envelhecimento é o custo associado ao uso dos poderes dimensionais.

## 6.3. Os dez anciões

**Status:** CONFIRMED — conceito geral.

Os **dez primeiros sábios** criaram os dez sachês místicos — cada um criou um sachê para armazenar o próprio poder. Os poderes são permanentes e pertencem às **posições** de sábio, herdadas por sucessores escolhidos pelo destino (DECISIONS.md N12/N14).

Os dez anciões da geração atual utilizaram seus poderes em ocasiões anteriores para salvar o mundo. O uso intenso desses poderes contribuiu para o envelhecimento dos anciões.

Sabu é o último sobrevivente. Os nomes dos dez anciões estão registrados em DECISIONS.md (N13); as histórias individuais dos outros nove permanecem em aberto.

## 6.4. Os dez sachês místicos

**Status:** CONFIRMED

Os sachês são objetos sagrados e extremamente raros.

Quando reunidos, podem conceder um desejo.

Regras estabelecidas:
- Existem dez sachês.
- Distribuição conforme N25/Q13/R6 (~~cada reino possui exatamente um~~ → N25/Q13): **nem todo reino possui sachê** — Kirigakure (1º) e Zuleida (4º) sem sachê; Skalheim (10º) com dois; os demais reinos com um, protegido pelo chefe.
- A reunião dos dez permite realizar um desejo.
- Neko precisa reuni-los para conseguir retornar para casa.
- O antagonista também deseja reuni-los.

O funcionamento detalhado do desejo, além da premissa já estabelecida, não deve receber limitações ou consequências adicionais sem aprovação.

## 6.5. Antagonista

**Status:** CONFIRMED — motivação geral.

O antagonista deseja reunir os dez sachês para pedir a destruição da humanidade.

Sua motivação é baseada em ódio e ganância pelo poder.

Não é obrigatório que exista uma justificativa trágica para suas ações.

Sua identidade, aparência, personalidade detalhada, história e relação com os reinos permanecem em aberto.

## 6.6. Progressão narrativa do antagonista

**Status:** CONFIRMED — estrutura geral (N22).

Neko recupera sete sachês ao longo da jornada.

Dois estarão protegidos por dois chefes diferentes — servos leais ao antagonista — em dois reinos distintos, mais difíceis e dominados pelo terror.

Neko precisará derrotar esses dois chefes para recuperar os respectivos sachês.

O décimo sachê ficará com o antagonista no último reino, obtido no confronto final.

A ordem exata dos acontecimentos e a identidade dos chefes ainda precisam ser definidas.

---

# 7. Estrutura da campanha

## 7.1. Dez reinos

**Status:** CONFIRMED

A campanha será composta por dez reinos.

Os dez sachês distribuem-se conforme a estrutura narrativa (N25 — Skalheim abriga dois).

Os reinos deverão apresentar diferenças relevantes de ambientação, desafios, personagens e identidade visual.

Não devem ser apenas variações estéticas de um mesmo cenário.

## 7.2. Progressão da campanha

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

## 7.3. Duração

**Status:** CONFIRMED — objetivo aproximado.

A campanha não deverá ultrapassar 30 horas.

O objetivo é oferecer uma experiência concentrada, sem prolongar artificialmente a duração por meio de atividades repetitivas.

A duração real deverá ser validada por testes de jogo.

---

# 8. Gameplay e sistemas

## 8.1. Combate

**Status:** CONFIRMED — mecânicas fundamentais.

O sistema de combate deverá incluir:

- Ataques básicos.
- Ataques carregados.
- Ataques à distância.
- Bloqueio.
- Parry.
- Parry perfeito.
- Esquiva.
- Invulnerability frames.
- Hitboxes e hurtboxes.
- Tipos de dano.
- Comportamento de inimigos.
- Feedback visual e sonoro.
- Vida em corações com metades (O5).
- Barra de postura.

Neko atacará na direção em que estiver voltado (facing contínuo em 3D).

A espada será sua arma principal.

O machado poderá ser considerado em uma expansão futura do sistema de armas.

### Sistema de postura

O sistema deverá incentivar o jogador a alternar entre ataque, defesa e parry.

A defesa passiva não deverá ser uma estratégia dominante.

O parry perfeito não consome a postura de Neko e reduz a postura inimiga.

As regras numéricas de postura, recuperação, quebra e contra-ataques permanecem pendentes de balanceamento.

## 8.2. Progressão

A progressão será dividida em duas categorias.

**Progressão horizontal:**
- Novas armas.
- Novas habilidades.
- Novos equipamentos.
- Novas ferramentas de exploração.
- Acesso a áreas anteriormente inacessíveis.

**Progressão vertical:**
- Aumento de vida (corações — O5).
- Aumento de dano.
- Melhorias permanentes.
- **XP aumenta o nível de Neko; level-up concede pontos de habilidade** (G22), usados na árvore de habilidades — **três ramificações (Espada, Postura, Movimentação), 30 habilidades (D20; spec: SKILL_TREE_DESIGN.md)**. Espada desbloqueada ao derrotar Ignis (A6); Postura/Movimentação em Ourobor.

*(Não existe atributo de defesa nem progressão de postura — O5.)*

## 8.3. Chefes opcionais

**Status:** CONFIRMED

Existirão chefes opcionais que concedem melhorias permanentes de vida (corações — O5). Sem atributo de defesa.

Esses chefes não serão obrigatórios para concluir a campanha.

O balanceamento deverá preservar a viabilidade da campanha mesmo para jogadores que não os enfrentarem.

## 8.4. Economia

**Status:** CONFIRMED

A moeda do jogo será chamada **Crunchies**.

Sua representação visual: **peixe** (`ui_crunchies_icon.png` — D14/A3).

Fontes de Crunchies:
- Vegetação quebrável.
- Puzzles.
- Baús.
- Missões secundárias.
- Outras recompensas de exploração.

O jogador poderá utilizar Crunchies em lojas para adquirir:
- Itens.
- Equipamentos.
- Mapas.

*(A vida máxima só aumenta por minibosses — G13/6.1; o catálogo completo das lojas aguarda a spec do criador — PENDING_DECISIONS.md §6.)*

Existirão lojas nos reinos e vendedores ambulantes.

Alguns itens específicos poderão ser vendidos. Um exemplo é a folha seca coletada ao quebrar vegetação.

## 8.5. Inventário

**Status:** CONFIRMED — estrutura geral.

O inventário não terá um limite fixo de slots.

Cada tipo de item deverá possuir uma única entrada, com quantidades acumuláveis.

Não haverá sistema de crafting.

Não haverá consumíveis inicialmente.

Uma possibilidade futura é introduzir itens temporários inspirados conceitualmente no Açúcar de Gashin de Sekiro, mas essa funcionalidade não está aprovada.

## 8.6. Mapas e exploração

**Status:** CONFIRMED

Os mapas deverão ser comprados para desbloquear a visualização das áreas correspondentes.

A exploração não dependerá da posse do mapa.

O jogador poderá acessar e explorar áreas mesmo sem ter adquirido seus mapas.

O mapa deverá possuir uma opção para exibir a porcentagem de exploração.

## 8.7. Checkpoints e morte

**Status:** CONFIRMED

Os checkpoints são **pontos de descanso** — o mesmo sistema dos pontos de fast travel (G25/G27): desbloqueio com a tecla de interação (F — G46); descansar restaura vida e cargas da cura, salva automaticamente, e inimigos comuns reaparecem (especiais e chefes permanecem derrotados).

Ao morrer, Neko perde **exatamente 5% do Crunchies total carregado** (G23).

Não existe decisão de perda de armas, equipamentos, melhorias permanentes ou sachês.

## 8.8. Fast travel

**Status:** CONFIRMED

Haverá viagem rápida entre os reinos.

O sistema deverá respeitar a progressão da campanha e os desbloqueios realizados pelo jogador.

As condições específicas de desbloqueio dos pontos de viagem ainda precisam ser definidas.

## 8.9. Cura

**Status:** CONFIRMED — sistema (G18, 07/11/2026)

A cura utiliza um **item principal com cargas limitadas** (referência funcional: cabaça de Sekiro): utilizações limitadas; cargas restauradas nos pontos de descanso; uso em combate com animação e vulnerabilidade.

**CONFIRMED — Q5/G18 (12/11/2026): nome oficial = Pílula Curativa** (ícone: pílula — asset a produzir); **4 cargas fixas**; cada cura **~40% da vida máxima**; obtida no reino 1 via Sabu. Demais atributos (aparência/efeitos visuais): OPEN.

---

# 9. Direção artística

## 9.1. Estilo visual

**Status:** CONFIRMED — identidade própria; **estilo 3D: cel shading Wind Waker (G39 — encerra O26)**.

**Estilo definitivo: cel shading Wind Waker (G39 — 17/11/2026, encerra O26).**

Eastward permanece referência conceitual de densidade e composição; A Link to the Past permanece referência de estrutura e linguagem de aventura; Sekiro é a referência de experiência de câmera e combate (ADR-012).

## 9.2. Personagens

Os personagens serão modelos 3D com animação esquelética (`Skeleton3D` + `AnimationPlayer`/`AnimationTree`), com facing contínuo.

Neko deverá manter consistência visual entre todas as animações, cenas e materiais promocionais.

## 9.3. Câmera

**Status:** CONFIRMED — terceira pessoa com controle livre e lock-on (ADR-012); OPEN — parâmetros finais.

- Câmera third-person posicionada atrás de Neko, com follow suavizado.
- Controle livre de câmera durante a exploração; lock-on nos combates mantendo o inimigo legível e enquadrado.
- Colisão da câmera com geometria (paredes, obstáculos, passagens estreitas, arenas de chefe).
- Sensibilidade e inversão eventualmente configuráveis (DECISIONS.md O28).
- Distância, FOV e parâmetros finais permanecem abertos até playtest em hardware real.

## 9.4. Produção de assets

**Status:** CONFIRMED

~~O fluxo de criação será baseado em IA para concept art...~~ **SUPERSEDED POR P1/Q20 (pipeline: CC0/CC-BY + modelagem própria — Blender por script, PR19)**.

A produção final deverá respeitar os requisitos da direção visual 3D (modelos, materiais, animação) e a consistência visual. O pipeline 3D definitivo: **Blender por script + Blockbench (PR19/G39)**.

O uso de IA não elimina a necessidade de revisão dos assets.

---

# 10. Áudio

**Status:** OPEN — especificação detalhada.

A direção sonora deverá acompanhar a identidade dos dez reinos e reforçar a experiência de combate.

O planejamento de áudio deverá contemplar:

- Trilha sonora.
- Efeitos de combate.
- Sons de parry.
- Sons de parry perfeito.
- Sons de impacto.
- Sons de inimigos.
- Ambiência dos reinos.
- Sons de interação.
- Sons de interface.
- Áudio de chefes.

Os efeitos de parry e parry perfeito são especialmente importantes para transmitir precisão e satisfação durante o combate.

Não foram definidos instrumentos, gêneros musicais, compositor ou ferramentas de produção.

O orçamento de áudio é R$ 0,00. Priorizar ferramentas gratuitas e recursos com licença adequada.

---

# 11. Plataforma e tecnologia

## 11.1. Plataforma inicial

**Status:** CONFIRMED — requisito pretendido (validação em hardware pendente).

- ~~Windows é a primeira plataforma de lançamento.~~ (A4/D15 — sem lançamento; plataforma de desenvolvimento: Windows 10 22H2+)
- **Sistema operacional mínimo: Windows 10 22H2 ou superior** — decisão do criador (04/11/2026, ADR-011). Windows 7, 8 e 8.1 não são suportados oficialmente.
- Windows 11 e versões posteriores compatíveis com a engine fazem parte do alvo.
- O requisito é **pretendido, não comprovado**: a versão da engine, o renderizador e a build exportada ainda devem ser validados em hardware real (`release/DISTRIBUTION.md` §3).
- Suporte geral do Windows 10 foi encerrado pela Microsoft em 14/10/2025. Isso não impede a distribuição, mas não se deve confundir compatibilidade do jogo com suporte de segurança do sistema operacional.
- O jogo será single-player e funcionará offline.
- Outras plataformas poderão ser avaliadas futuramente, mas não fazem parte do escopo inicial confirmado.

## 11.2. Engine e linguagem

**Status:** CONFIRMED — decidido pelo criador e verificado no ambiente.

- Engine: Godot 4.7.2 Stable (binário `4.7.2.stable.official` confirmado no ambiente em 04/11/2026).
- Linguagem: GDScript.
- Tipagem: estática sempre que apropriado.
- Renderização: 3D (interface em camadas 2D). Migração definida em 05/11/2026 (ADR-012).
- Plataforma de build inicial: Windows x64.

A configuração real do projeto deve ser mantida nessa versão. Versões beta não deverão ser utilizadas como base de produção.

A escolha técnica prioriza estabilidade, simplicidade de manutenção e ausência de custos de licenciamento.

## 11.3. Requisitos de desempenho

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

# 12. Escopo do produto

## 12.1. Funcionalidades previstas

O produto completo deverá contemplar:

| Área | Funcionalidades |
|---|---|
| Personagem | Movimento 3D, animações e interações |
| Combate | Espada, ataques, bloqueio, parry, parry perfeito e esquiva |
| Postura | Postura do jogador e dos inimigos |
| Inimigos | Comportamentos, ataques e padrões |
| Chefes | Chefes obrigatórios e opcionais |
| Exploração | Áreas, caminhos alternativos e segredos |
| Puzzles | Desafios ambientais e mecanismos |
| Progressão | Melhorias horizontais e verticais, experiência (XP) e árvore de habilidades |
| Inventário | Itens e equipamentos |
| Economia | Crunchies, lojas e vendedores |
| Mapas | Compra, visualização e porcentagem explorada |
| Mundo | Dez reinos |
| Narrativa | Diálogos, personagens e eventos |
| Missões | Missões principais e secundárias |
| Salvamento | Sistema local de save/load |
| Interface | HUD, inventário, mapa, menus e configurações |
| Áudio | Música, efeitos e ambiência |
| Viagem | Fast travel entre reinos |

Essa tabela define o escopo pretendido, não significa que todas as funcionalidades já estejam implementadas ou especificadas em nível técnico.

## 12.2. Fora do escopo inicial

Não fazem parte do escopo inicial:

- Multiplayer.
- Modo cooperativo.
- PvP.
- Serviços online obrigatórios.
- Microtransações.
- Monetização por anúncios.
- Crafting.
- Consumíveis como sistema confirmado.
- Lançamento simultâneo em múltiplas plataformas.
- Conteúdo obrigatório pós-campanha.

Funcionalidades adicionais deverão ser avaliadas separadamente.

---

# 13. Restrições de produção

## 13.1. Orçamento

O orçamento disponível é R$ 0,00.

O projeto deve evitar dependências de serviços pagos e recursos que exijam assinaturas.

## 13.2. Prazo

Não existe prazo de entrega definido.

A produção será organizada por etapas e entregáveis verificáveis.

## 13.3. Produção individual assistida por IA

O fluxo prevê utilização de IA para:
- Apoio à programação.
- Organização de documentação.
- Pesquisa.
- Concept art.
- Planejamento.
- Revisão técnica.
- Apoio ao game design.

A IA não deve tomar decisões criativas definitivas sem aprovação do criador.

Todo código gerado deverá ser revisado, testado e integrado de forma controlada.

## 13.4. Propriedade intelectual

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

# 14. Critérios de qualidade do produto

Adventure Kitty deverá atender aos seguintes princípios de qualidade:

## 14.1. Gameplay

- Controles responsivos.
- Combate legível.
- Parry satisfatório.
- Animações coerentes com as hitboxes.
- Inimigos com comportamentos compreensíveis.
- Progressão equilibrada.
- Puzzles que não sejam repetitivos ou excessivamente artificiais.

## 14.2. Narrativa

- Coerência entre os dez reinos.
- Desenvolvimento gradual da história.
- Personagens com identidades próprias.
- Revelações bem posicionadas.
- Diálogos consistentes.
- Ausência de contradições narrativas.

## 14.3. Visual

- Identidade visual consistente.
- Animações fluidas e legíveis.
- Boa legibilidade de combate a partir da câmera third-person.
- Cenários detalhados sem excesso de ruído visual.
- Interface integrada à direção artística.

## 14.4. Técnico

- Código organizado e sustentável.
- Ausência de dependências desnecessárias.
- Sistema de salvamento confiável.
- Boa estabilidade.
- Desempenho consistente.
- Testes das mecânicas fundamentais.
- Compatibilidade com Windows.

---

# 15. Critérios de sucesso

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

# 16. Decisões pendentes

As seguintes questões permanecem abertas e não devem ser tratadas como funcionalidades aprovadas.

| Decisão | Status | Prioridade |
|---|---|---|
| Sistema de cura | CONFIRMED — **Pílula Curativa**: 4 cargas, ~40% da vida máxima, via Sabu no reino 1 (G18/Q5); aparência/ícone OPEN | Alta |
| Direção visual 3D definitiva (estilo/pipeline) | CONFIRMED — G31/Q20 | Alta |
| Parâmetros finais da câmera (distância, FOV) | OPEN | Alta |
| Mecânicas de traversal 3D (pulo/escalada/natação) | CONFIRMED — G32 (movimentos básicos) | Alta |
| Mapeamento definitivo de controles (incl. câmera e lock-on) | CONFIRMED — G29/D6 | Alta |
| Resolução de referência e modo de janela | CONFIRMED — D7 (nativa, BG_SKY/expand) | Média |
| Identidade do antagonista | CONFIRMED — Ryco (N10/N21) | Média |
| História detalhada dos dez reinos | OPEN | Média |
| Identidade dos outros nove anciões | CONFIRMED — nomes definidos (N13); histórias individuais OPEN | Média |
| Distribuição narrativa detalhada dos sachês | CONFIRMED — N25/Q13/R6; detalhes de cena OPEN | Alta |
| Identidade dos dois chefes que protegem sachês | CONFIRMED — N27 parcial (pitbull preto em Phra-Siam; pinscher marrom-claro em Skalheim); nomes/histórias OPEN | Média |
| Momento da revelação de Sabu | CONFIRMED — N28 (fim do arco de Ourobor) + Q16 | Média |
| Valores de vida (corações) e dano base | CONFIRMED (O5) — ver GAME_BALANCE.md 7 | — |
| Dano residual em bloqueios imperfeitos | CONFIRMED — 0% global + `chip_damage_ratio` por ataque (Q2) | Alta |
| Regras de recuperação de postura | CONFIRMED — G16 (automática, também segurando defesa, −50% do acumulado por abate); taxas provisórias | Alta |
| Regras de desbloqueio do fast travel | CONFIRMED — E no ponto de descanso (G27) | Média |
| Percentual definitivo de Crunchies perdido | CONFIRMED — exatamente 5% (G23) | Média |
| Direção musical | CONFIRMED — G33 (orquestral+acústica+cultural, trilha dinâmica, composição própria — D15); produção ainda não começou | Baixa |
| ~~Classificação indicativa oficial~~ | OUT OF SCOPE (A4/D15 — sem venda) | — |
| ~~Preço definitivo~~ | OUT OF SCOPE (A4/D15 — sem venda) | — |

As prioridades representam o impacto provável sobre o desenvolvimento, não uma obrigação de resolver todas as questões imediatamente.

---

# 17. Diretriz final do produto

Adventure Kitty deverá ser desenvolvido como um jogo de ação e aventura com identidade própria.

O combate técnico, a exploração dos dez reinos, a progressão e a narrativa devem funcionar como partes integradas da mesma experiência.

O projeto não deve crescer artificialmente em complexidade. Cada sistema precisa ter uma função clara dentro do produto.

A prioridade é construir uma experiência jogável, coesa, visualmente consistente e tecnicamente sustentável, respeitando as limitações de orçamento e produção.

**Princípio central: qualidade e consistência antes de quantidade de conteúdo.**
