# Adventure Kitty — Central Decision Register

> **Projeto:** Adventure Kitty
> **Documento:** Registro central de decisões
> **Versão:** 1.6
> **Última atualização:** 16/11/2026
> **Status:** Registro vivo
> **Fontes:** Prompt mestre, decisões de ambiente, consolidação da auditoria D1–D13 (09/11/2026), Bloco A/B Q1–Q17 (12/11/2026), Bloco C/GRUPO 1 A1–A6 + R1–R8 (12/11/2026)

---

# 1. Objetivo

Registro central de todas as decisões do projeto. Nenhuma decisão `PROPOSED` pode ser tratada como confirmada; nenhuma decisão `OPEN` pode receber resposta inventada.

Estados:

| Estado | Significado |
|---|---|
| CONFIRMED | Decisão aprovada pelo criador |
| PROPOSED | Proposta da IA aguardando aprovação |
| OPEN | Decisão ainda não tomada |
| BLOCKED | Necessária para avançar em determinada implementação |
| DEPRECATED | Decisão substituída |

Valores provisórios de protótipo são permitidos apenas quando marcados como tais (prompt mestre, seção 28).

# 2. Decisões confirmadas

## 2.1. Narrativa

| # | Decisão | Fonte |
|---|---|---|
| N1 | Premissa oficial (Neko transportado do quintal, Sabu, 10 reinos, 10 sachês, um pedido, menos tempo do que imagina) | Prompt mestre / site |
| N2 | Sabu escolheu Neko pelo potencial extraordinário não despertado; sem profecia, linhagem ou conexão predestinada | Atualização 2.1 |
| N3 | O reino de Neko será devastado se a situação não for resolvida; Sabu esconde isso; Sabu não tem energia para resolver sozinho | Atualização 2.2 |
| N4 | Custo dos poderes dimensionais: envelhecimento; Sabu vive há 200+ anos evitando uso excessivo; os anciões usaram poderes intensamente | Atualização 2.3 |
| N5 | Antagonista quer destruir a humanidade com o desejo; **Q15: "humanidade" = os povos sencientes (todos os antropomórficos); sem humanos literais em Zephyros/Sorypez**; motivação: ódio, ganância, destruição; sem justificativa trágica obrigatória | Atualização 2.4 |
| N6 | ~~Existem dez sachês, um por reino, sem exceções~~ **DEPRECATED** — a formulação "um por reino sem exceções" foi substituída por **N25** (07/11/2026): dez sachês no total, distribuídos conforme os portadores da estrutura narrativa (Skalheim, reino final, possui dois: um do segundo chefe e o de Ryco) | Atualização 2.5 / Criador (07/11/2026) |
| N7 | Antagonista reúne 3 sachês; 2 protegidos por 2 chefes em 2 reinos do terror; 3º permanece com o antagonista no último reino *(detalhado por N25–N27: chefes em Phra-Siam e Skalheim; Skalheim com dois sachês)* | Atualização 2.6 |
| N8 | Sabu é o último dos dez anciões; **os dez primeiros sábios criaram os dez sachês** — um por sábio, para armazenar o próprio poder (refinado pelo criador em 06/11/2026; texto original do prompt mestre dizia apenas "os anciões criaram os sachês") | Prompt mestre / Criador (06/11/2026) |
| N9 | Mundo do jogo: **Zephyros**; mundo natal de Neko: **Sorypez** | Criador (06/11/2026, solicitação da cutscene de abertura) |
| N10 | Antagonista: **Ryco** — gato antropomórfico azul, design parcialmente robótico; perdeu braço direito e pé esquerdo em batalhas, substituídos por próteses de alta tecnologia desenvolvidas por ele mesmo; apresentação inicial parcial e misteriosa | Criador (06/11/2026) |
| N11 | Aparência de Sabu: gato antropomórfico preto; manto de mago roxo; cinta verde com espaços para poções; cajado antigo usado também como bengala | Criador (06/11/2026) |
| N12 | Mitologia dos sábios: desde os primórdios, sábios zelam pela paz em **sistema de sucessão** — periodicamente o destino escolhe dez novos sábios (natureza, coração e potencial); cada sábio possui um poder especial e guarda um sachê místico; gerações antigas ≠ geração atual | Criador (06/11/2026) |
| N13 | Os dez anciões da geração atual: **Sabu, Kaj, Bipo, Coby, Auri, Equi, Fabu, Geti, Hiku, Joup**; nove morreram em batalhas pelo desgaste dos poderes; Sabu é o único vivo; não é necessário desenvolver os nove (figuras históricas/lendárias) | Criador (06/11/2026) |
| N14 | **Mitologia das posições (encerra O29):** dez posições permanentes de sábios protegem a paz desde os tempos mais antigos; os dez primeiros sábios criaram os dez sachês, cada um para armazenar o próprio poder; os poderes são permanentes e associados às **posições**, não aos indivíduos; quando uma posição fica vaga, o destino escolhe o sucessor, que recebe o poder da posição de seu antecessor; o destino escolhe os sábios — não Neko (N2 permanece: a escolha de Neko é de Sabu, por potencial percebido) | Criador (06/11/2026, resolução da contradição N8×N12) |
| N15 | **Destino do sachê após a morte do sábio:** o sachê permanece fisicamente com o portador morto — não é transferido automaticamente ao sucessor. O sucessor recebe apenas o poder associado à posição vaga. Os sachês podem ser protegidos, roubados ou encontrados independentemente dos sábios; Ryco pode reunir os dez objetos sem precisar derrotar os dez sábios atuais. Sucessão dos poderes e localização dos sachês são **processos independentes**. *(Válido para vagas durante a vigência de uma geração — ver N17 para o encerramento da geração; Q14 define a ordem dessa exceção no arco final)* | Criador (06/11/2026) |
| N16 | **Ciclo dos sábios:** o destino escolhe os novos sábios apenas quando todos os integrantes da geração anterior morreram; não existem gerações simultâneas nem integrantes de gerações diferentes nas dez posições; nenhum sábio escolhe seu sucessor — a escolha é sempre do destino | Criador (06/11/2026) |
| N17 | **Transferência dos sachês no encerramento da geração (atualiza N15):** quando Sabu morre e a nova geração é estabelecida, os sachês são automaticamente encaminhados aos respectivos novos sábios, cada um ao portador correspondente à sua posição. **Regra geral do desejo realizado:** os sachês são lançados magicamente aos ares, espalhando-se aleatoriamente pelo mundo, adormecidos até encontrarem novos sábios; reunidos novamente, outro desejo pode ser realizado. No final oficial o desejo não é realizado, portanto os sachês permanecem com seus novos portadores | Criador (06/11/2026) |
| N18 | **Final oficial único:** não haverá finais alternativos. Neko começa querendo voltar para Sorypez; ao longo dos dez reinos desenvolve vínculos e muda sua relação com Zephyros sem perceber; após derrotar Ryco, abre mão do desejo ao lembrar de tudo o que viveu, percebendo Zephyros como seu verdadeiro lar; após a sucessão, **devolve os sachês aos novos portadores (Q14: cada novo sábio recebe o seu de Neko — não há transferência automática dos 7 que Neko carrega enquanto o desejo ainda pode ser pedido)**; parte para a **Selva de Brasa-Verde** (reino de inspiração brasileira) e decide construir uma família nesse lugar. **Neko pode visitar Sorypez quando quiser**: um dos novos sábios herdou o poder dos portais e concorda em abrir um portal quando solicitado (identidade desse sábio em aberto) | Criador (06/11/2026) |
| N19 | **Sacrifício de Sabu:** durante os acontecimentos finais, Sabu sacrifica a própria vida para proteger Neko; a morte ocorre antes do confronto contra Ryco; encerra a geração anterior e reinicia o ciclo; o destino escolhe Neko e os nove personagens importantes como os dez novos sábios; Neko se torna sábio antes da luta contra Ryco; Sabu também ajuda Neko no arco final com o restante de seu poder. **Detalhamento (N29, 07/11/2026):** usa todo o poder restante abrindo um portal em situação na qual sabe que morrerá; Neko presencia diretamente; cena cinematográfica mais longa com diálogo entre os dois | Criador (06–07/11/2026) |
| N20 | **Limitações de Sabu:** a quantidade de portais necessária para procurar e recuperar os sachês seria suficiente para matá-lo; a maioria dos sachês está protegida por chefes que ele não tem energia para derrotar. **R6 (12/11/2026): os chefes dos 6 reinos intermediários com sachê guardam um sachê cada** | Criador (06/11/2026) / R6 (12/11/2026) |
| N21 | **Ryco e os dois mundos:** sabe da existência de Zephyros e Sorypez; a humanidade (os povos sencientes — Q15) existe nos dois; descobriu o outro mundo em conversa com um antigo sábio da geração de Sabu (já morto, sem o poder dos portais), quando ainda fingia ser uma pessoa do bem; pretende destruir Zephyros e depois partir para Sorypez; Sorypez não possui sábios | Criador (06/11/2026) |
| N22 | **Estrutura da campanha:** Neko recupera sete sachês (o que estava com Sabu + seis de reinos); dois protegidos por dois chefes subordinados nos dois últimos reinos (Phra-Siam e Skalheim), servos leais a Ryco; o décimo com Ryco em Skalheim. Detalhamento em N25/N26 | Criador (06–07/11/2026) |
| N23 | **Os nove futuros sábios:** são **animais antropomórficos**; nove personagens importantes conhecidos na campanha, um associado a cada um dos nove reinos; honrados, de bom coração, com qualidades e pontos fortes próprios; permanecem em seus reinos e ajudam Neko em momentos importantes; contribuição essencial contra Ryco; alguns ensinam habilidades diretamente; no arco final reúnem-se com Neko e ajudam a reunir os sachês; após a morte de Sabu são escolhidos como os novos sábios. Exemplos ilustrativos: arqueiro excepcional; especialista em espada que ensina Neko (segundo reino). Sem fichas individuais ainda | Criador (06–07/11/2026) |
| N24 | **Experiência e árvore de habilidades:** todos os monstros concedem XP ao morrer, contabilizado diretamente no jogador (sem item físico/orbe — decisão que também considera simplicidade de implementação e otimização), com número flutuante acima do monstro (referência atual: +10 EXP — Q8, 12/11/2026; era +500); XP acumulado desde o início. A árvore começa bloqueada. **A6 (12/11/2026): a árvore de Espada é desbloqueada ao derrotar Ignis (1º reino)**; Postura e Movimentação desbloqueadas em Ourobor; o evento do espadachim (N23/N24) permanece como narrativa | Criador (06/11/2026) / A6 (12/11/2026) |
| N25 | **Distribuição definitiva dos dez sachês (substitui a formulação de N6):** Grupo de Neko = 1 sachê que estava com Sabu + 6 sachês encontrados nos reinos (total 7). Grupo de Ryco = 1 com o primeiro chefe subordinado + 1 com o segundo chefe subordinado + 1 com o próprio Ryco (total 3). Total geral: 10. **Não existe mais correspondência obrigatória de exatamente um sachê por reino**: os dois reinos do terror são os dois últimos (Phra-Siam, 9º — primeiro chefe; Skalheim, 10º — segundo chefe E o sachê de Ryco), portanto o reino final possui dois sachês. **R6 (12/11/2026): chefes dos reinos com sachê guardam um sachê cada (tabela canônica na linha R6)** | Criador (07/11/2026) / R6 (12/11/2026) |
| N26 | **Revelação dos três sachês de Ryco:** acontece depois que Neko já possui seis sachês (o de Sabu + cinco de reinos), em uma cutscene durante a transição para o próximo reino; Sabu informa a existência dos três e indica o próximo objetivo. Nesse momento: Neko 6 · Ryco e subordinados 3 · sexto sachê de reino ainda não recuperado 1 (total 10). Existe backtracking antes de entrar nos dois últimos reinos, onde Neko precisa estar mais forte. A ordem oficial dos reinos não muda | Criador (07/11/2026) |
| N27 | **Os dois chefes subordinados:** ambos animais antropomórficos caninos — o primeiro semelhante a um **pitbull preto** (Domínio de Phra-Siam, 9º reino), o segundo semelhante a um **pinscher marrom-claro** (Fiordes de Skalheim, 10º reino). Subordinados diretamente a Ryco; cada um protege um sachê; sem relação narrativa relevante entre si; ambos com apresentação e desenvolvimento narrativo próprios. Nomes, personalidade, história, poderes, armas e motivações individuais permanecem OPEN | Criador (07/11/2026) |
| N28 | **Revelação de Sabu (fim do arco do 2º reino, As Terras de Ourobor):** Neko conversa com um amigo, descobre mais sobre os sábios, e a conversa desperta dúvidas que levam a questionar Sabu — que revela: (1) ele próprio é um sábio; (2) foi responsável pelo teletransporte de Neko para Zephyros. A identidade/detalhes do amigo permanecem OPEN | Criador (07/11/2026) |
| N29 | **Sacrifício de Sabu (detalhamento de N19):** Sabu utiliza todo o poder restante para salvar Neko, abrindo um portal em uma situação na qual sabe que morrerá; a morte ocorre antes do confronto contra Ryco; **Neko presencia diretamente**; a apresentação será uma cena cinematográfica mais longa com diálogo entre os dois; a morte encerra a geração anterior e reinicia o ciclo dos sábios. Gatilho exato, ataque específico e conteúdo do diálogo permanecem OPEN | Criador (07/11/2026) |
| N30 | **Posição, poder e sachê são conceitos independentes (detalhamento de N14–N17):** **Posição** = lugar permanente na instituição; o destino escolhe quem ocupa cada posição quando a geração anterior termina. **Poder** = cada posição possui um poder próprio e permanente; o novo sábio recebe o poder da posição correspondente. **Sachê** = objeto físico que armazena o poder; localização/posse física não são a mesma coisa que posição ou poder. **Regras de posse:** uma pessoa pode possuir fisicamente um sachê sem ser sábia; um sábio pode emprestar temporariamente seu sachê sem perder a posição; quem recebe temporariamente não se torna sábio. **Encerramento da geração:** com os dez mortos, o destino escolhe os novos sábios, cada um herda o poder da posição e **os sachês são magicamente encaminhados aos novos portadores** — porém a transferência **pode ser resistida** por portador com força suficiente: um portador pode entregar voluntariamente, pode ser morto, pode ser derrotado a ponto de não resistir, ou **um portador suficientemente poderoso pode impedir a transferência mesmo após o encerramento da geração**. Ryco resiste à transferência do seu sachê após a morte de Sabu. **A resistência impede a entrega do objeto; não cancela a sucessão do poder.** Mantém-se: sábio que morre durante geração ativa mantém o sachê consigo (sem transferência individual automática) | Criador (07/11/2026) |
| N31 | **Diálogo da casa OFICIAL (15/11/2026 — roteiro do criador em `data/dialogue/house_intro.tres`, 10 falas)**; encerra DIA-01. Clarificações do próprio criador: (1) Sabu se apresenta como "velho morador de Kirigakure" e finge não saber como Neko chegou (fachada coerente com N28/§3.2 — o segredo do transporte permanece); (2) **Sorypez só é acessível por portal criado com poderes de sachê** — significa o sachê do portador do poder dos portais (atualmente com Sabu) ou a dinâmica dos 10 sachês unidos para o desejo; **não significa que qualquer sachê dá acesso** (não ampliar a regra); (3) Sabu entrega a Neko um **dispositivo de comunicação a distância** (elemento narrativo novo, citado na fala oficial — ficha em ITEMS quando o catálogo existir) | Criador (15/11/2026) |

## 2.2. Gameplay e combate

| # | Decisão | Fonte |
|---|---|---|
| G1 | Espada como arma principal; machado apenas possibilidade futura | Atualização 3.1 |
| G2 | Sistema de postura confirmado; defesa passiva não pode dominar | Atualização 3.2 |
| G3 | Parry perfeito: não consome postura de Neko; reduz postura do inimigo | Atualização 3.3 |
| G4 | Ataques em oito direções | Atualização 3.4 |
| G5 | ~~Cura: OPEN — nada implementado/documentado como confirmado~~ *(superseded — ver **G18** (07/11/2026): item de cura com cargas limitadas CONFIRMED)* | Atualização 3.5 |
| G6 | **Minibosses (Q18 — unificação de terminologia): encontros leves** (arena compartilhada/reaproveitada, rig base reutilizado, 1 fase, 2–3 ataques próprios) que concedem melhorias permanentes de **vida** (corações); não obrigatórios. **15 minibosses** (10 nos reinos 1–5, 5 nos 6–10) + 8–10 chefes de reino + 2 de terror. *(Sem atributo de defesa — ver O5)* | Atualização 3.6 / Q18 (12/11/2026) |
| G13 | **Vida, postura e defesa (O5 CONFIRMED):** Neko começa com 5 corações (10 meios-corações); vida máxima 20 corações (40 meios); melhorias permanentes via itens de +1 coração de minibosses (reinos 1–5: dois minibosses por reino; reinos 6–10: um por reino — 15 corações ao chegar ao 5º reino, 20 no final); espada inicial causa 10 de dano; inimigos fracos iniciais têm 30 HP; postura máxima de Neko fixa em 60 durante todo o jogo (sem progressão); parry imperfeito e bloqueio mantido consomem 6 de postura cada; **sem sistema de armaduras e sem atributo de defesa separado** — sobrevivência depende de vida, postura, parry e bloqueio; dano residual em bloqueios imperfeitos permanece OPEN | Criador (06/11/2026) |
| G14 | **Resolução e escala 3D (encerra O1 e O2):** renderização 3D convencional em resolução **nativa do monitor**; Neko possui **≈1,80 m** de altura, com proporções essencialmente humanas e características de gato antropomórfico (referência de escala humana, não quadrúpede). Deprecia a resolução interna 640×360 + nearest + escala inteira da antiga direção 2D (PR5 — ver ADR-013) | Criador (07/11/2026) |
| G15 | **Câmera (encerra O3; O28 parcial):** distância intermediária entre câmera e Neko; reposicionamento suave na movimentação normal; durante o lock-on, assistência adicional para manter Neko e o inimigo enquadrados; sensibilidade horizontal e vertical configuráveis **separadamente**; inversão horizontal e vertical configuráveis separadamente. Valores padrão e limites permanecem OPEN | Criador (07/11/2026) |
| G16 | **Postura (complementa G13; encerra O4 quanto às regras):** postura máxima fixa 60; parry perfeito sem custo e reduz a do inimigo; parry imperfeito 6; bloqueio mantido 6; recuperação automática quando Neko não está recebendo ataques; **segurar o botão de defesa também permite recuperar postura**; ao derrotar qualquer inimigo (incluindo chefes), o **dano acumulado na postura é reduzido em 50%** (sobre o acumulado, não recuperação fixa — ex.: máx 60, acumulado 40 → após abate cai para 20, ficando 40 disponíveis) | Criador (07/11/2026) |
| G17 | **Quebra de postura (encerra O4 quanto à quebra):** postura preenchida → quebra; Neko **cai de joelhos** e fica vulnerável alguns segundos; a recuperação tem animação própria; o jogador pode pressionar qualquer botão de ação para **acelerar o levantamento**; sem interação, levanta automaticamente ao fim da animação. Duração exata e efeitos de dano durante a animação: ajuste de balanceamento | Criador (07/11/2026) |
| G18 | **Cura (encerra O6):** item principal com **cargas limitadas**, referência funcional: cabaça de Sekiro. Utilizações limitadas; cargas restauradas nos pontos de descanso; pode ser usado em combate; possui animação; Neko fica vulnerável durante o uso. **Q5 (12/11/2026): nome oficial = Pílula Curativa (ícone: pílula de medicamento — asset a produzir); 4 cargas fixas; cada carga cura ~40% da vida MÁXIMA; obtido no reino 1, no tutorial, via Sabu** | Criador (07/11/2026) / Q5 (12/11/2026) |
| G19 | **Esquiva/dash (implementada):** tecla **Shift**; direção relativa à câmera e à direção pressionada (8 direções); sem direção pressionada, segue a orientação atual de Neko; pequena janela de invulnerabilidade independente da duração total; **sem consumo de postura e sem sistema de stamina**; repetição limitada contra spam; objetivo: evadir e reposicionar; respeita estados, compromisso de ataques e lock-on; não atravessa paredes. Valores provisórios centralizados | Criador (07/11/2026) |
| G20 | **Armas e ferramentas (encerra O21):** espada é a arma principal e altera o dano de Neko; **sem armaduras e sem atributo de defesa**; o **arco** é a ferramenta de ataque à distância confirmada; ferramentas têm uso ilimitado com recarga relativamente alta; nenhuma outra ferramenta de exploração aprovada por enquanto. O arco não substitui a espada | Criador (07/11/2026) |
| G21 | **Categorias de inventário (mantém G9):** sem limite de slots, uma entrada por item, sem crafting, sem consumíveis iniciais salvo decisão posterior. Categorias funcionais: **Armas** (espadas), **Ferramentas** (arco e futuras de combate), **Acessórios** (item de cura), **Itens** (missão, colecionáveis e demais). Organização visual por grades/categorias/filtros sem limite de capacidade | Criador (07/11/2026) |
| G22 | **XP e níveis (encerra parte de O32):** Neko recebe XP ao derrotar inimigos, derrotar chefes, completar desafios e explorar/descobrir segredos; o XP **aumenta o nível de Neko**; ao subir de nível recebe **pontos de habilidade** | Criador (07/11/2026) |
| G23 | **Crunchies (encerra O13):** **Crunchies recebido = XP recebido × 2** — toda atividade que concede XP concede Crunchies na proporção 2:1 (valores exemplos da fórmula, não balanceamento). Recompensa creditada automaticamente, sem orbes físicos. Na morte, Neko perde **exatamente 5% do Crunchies total carregado**; somente Crunchies é perdido — XP, níveis e habilidades nunca | Criador (07/11/2026) |
| G24 | **Árvore de habilidades (complementa N24):** começa bloqueada; desbloqueada em As Terras de Ourobor pelo futuro sábio espadachim; XP anterior permanece; XP aumenta o nível e concede pontos de habilidade; **todas as habilidades podem ser desbloqueadas em uma única campanha; sem redefinição**. Divisão: 1) Técnicas de espada, 2) Postura, 3) Movimentação, ~~4) Habilidades especiais~~ → **três ramificações, 30 habilidades (D20, 12/11/2026; ver R1)**. Habilidades podem aumentar dano/eficiência, desbloquear técnicas e movimentos novos e conceder melhorias passivas. Fórmula de XP, custos, níveis, limite, quantidade e valores: OPEN | Criador (07/11/2026) |
| G25 | **Pontos de descanso = fast travel (encerra O6/O15 parcial):** os pontos de descanso são o mesmo sistema dos pontos de fast travel. Primeira interação com **E**: desbloqueia o ponto e o integra à rede. Ao descansar: vida restaurada, **cargas do item de cura restauradas**, **progresso salvo automaticamente**, inimigos comuns reaparecem, inimigos especiais e chefes derrotados permanecem derrotados | Criador (07/11/2026) |
| G26 | **Distribuição dos pontos de descanso:** frequentes nas áreas comuns; mais espaçados nas dungeons. Quantidades por reino: OPEN | Criador (07/11/2026) |
| G27 | **Fast travel (encerra O15):** desbloqueio pela primeira interação com E no ponto de descanso; viagem livre entre todos os reinos **já visitados**, sem restrições adicionais; preserva a progressão de acesso aos reinos não visitados | Criador (07/11/2026) |
| G28 | **Exploração (encerra O16):** mapas compráveis permanecem (explorar sem mapa é possível; o mapa desbloqueia a visualização). A porcentagem de exploração considera **separadamente**: área do mapa descoberta, chefes derrotados, inimigos especiais derrotados e áreas secretas descobertas — categorias exibidas para o jogador entender o que falta; áreas secretas contam obrigatoriamente | Criador (07/11/2026) |
| G29 | **Controles teclado/mouse (atualiza O17; gamepad confirmado à parte em D6):** WASD mover · Mouse câmera · Botão esquerdo atacar · **Botão direito defender** · Q lock-on · **Shift esquiva/dash** · Espaço pular · E interagir · **R inventário** · M mapa · **Tab resumo** · **Roda do mouse alternar alvo (D5)** · Esc pausa. **O resumo não usa Esc** — Esc abre o menu de pausa, que possui a opção **Salvar e Sair** | Criador (07/11/2026) / D5 (09/11/2026) |
| G30 | **Salvamento (atualiza O19):** três slots independentes; salvamento **automático nos pontos de descanso**; salvamento manual somente via **Salvar e Sair** (persistir → verificar gravação → encerrar a sessão); copiar/sobrescrever slot permitido com confirmação explícita; nunca sobrescrever outro slot automaticamente. Persistir: posição, vida atual/máxima, Crunchies, inventário, equipamentos, progresso dos reinos, sachês recuperados, chefes derrotados, habilidades desbloqueadas, pontos de descanso descobertos, tempo de jogo, progresso de exploração e demais estados necessários. Schema técnico detalhado: OPEN até implementação | Criador (07/11/2026) |
| G31 | **Direção visual 3D (encerra O26 quanto a estilo e pipeline):** personagens antropomórficos estilizados, proporções relativamente naturais, escala próxima à humana (Neko ≈1,80 m), Neko laranja; cenários estilizados com geometria simples, poucos detalhes desnecessários, composição limpa e legível (simplicidade ≠ baixa qualidade); **pipeline: assets gratuitos adaptados ao universo, com materiais/escala/proporções/acabamento padronizados; geração de modelos por IA não é requisito**; a referência Eastward era vinculada ao 2D e **não é mais referência obrigatória** para o 3D | Criador (07/11/2026) |
| G32 | **Traversal (encerra O27 quanto aos movimentos básicos):** confirmados caminhar, correr, pular, escalar e nadar; exploração vertical moderada (sem virar plataforma); **dano de queda somente em quedas muito altas**. Sem ganchos ou outras ferramentas de traversal | Criador (07/11/2026) |
| G33 | **Música (encerra O18 quanto à identidade e método):** direção **orquestral + acústica + elementos culturais dos reinos**, com **trilha dinâmica** variando entre exploração, combate e narrativa; cada reino tem identidade própria compartilhando a identidade geral; **produção por composição própria** (D15: referências e materiais de jogos antigos, ex. Zelda, são permitidos com origem registrada) — bibliotecas de áudio e ferramentas de IA não são requisito | Criador (07/11/2026) |
| G34 | ~~**Distribuição (atualiza O22):** jogo pago~~ **DEPRECATED — ver D15 (10/11/2026): o jogo é de uso pessoal, sem comercialização**. Registro histórico: jogo **pago**, com **preço acessível**; preço definitivo e classificação indicativa permanecem OPEN; plataforma e requisitos mínimos inalterados (T3/ADR-011 — a referência original "G11" era do tutorial e foi corrigida em 15/11/2026); prioridade de hardware: computadores intermediários e superiores (hardware de baixo custo não é alvo obrigatório) | Criador (07/11/2026) / Solicitação do criador (10/11/2026) |
| G35 | **Fluxo de abertura da campanha (implementado 15/11/2026):** fim do diálogo da casa → controle de Neko DENTRO da casa de Sabu → saída pela porta → Kirigakure ampliado (terreno 220×220 = 4×, montanhas escondendo a barreira do mundo, mais árvores); **sem monstros na fase de abertura** e **Neko começa SEM espada — o ataque fica bloqueado até o baú da mata** (alcançável explorando), que concede a **Espada Comum** (`weapon_common_sword`, dano 10 — O5), exibe o banner "Espada Comum Encontrada" e abre o **tutorial carrossel (G11) com retrato do Sabu** — primeira página com a frase oficial: "Muito bem! vejo que conseguiu sua primeira espada, agora é hora de eu te ensinar o básico de combate". Estado da espada ainda não persistido no save (lacuna G30 — equipamentos) | Criador (15/11/2026) |
| G37 | **Correr (criador, 16/11/2026; implementado):** o TOQUE de Shift segue sendo a esquiva/dash (G19, preservado); **SEGURAR Shift por ≥ 0,25 s enquanto anda vira corrida**; no gamepad, **analógico esquerdo totalmente inclinado (≥ 0,95)** corre sem consumir botão. Velocidade: multiplicador **1,45 ×** sobre a velocidade de caminhada — **PROVISÓRIO (PR10)**, ajustável por decisão do criador. Limiar de 0,25 s decidido pelo agente conforme autorização ("pode decidir o tempo") | Criador (16/11/2026) |
| G36 | **Banco de descanso — "ídolo do escultor" (criador, 16/11/2026; implementado):** (1) **pós-tutorial:** 1,5 s após o carrossel de combate fecha, surge a dica "Quando se sentir cansado, pode usar o banco para descansar" no canto superior (fecha com E — **não obrigatória**) e o **banco de madeira** spawna perto do baú; (2) **interagir com o banco** = animação rápida de sentar → menu com **Descansar / Árvore de habilidades / Sair** (opções definidas pelo criador — **não adicionar outras sem aprovação**); **Descansar** segue G25 (vida restaurada; cargas da cura: nada a restaurar enquanto a Pílula não existe — auto-save no slot atual); **Árvore de habilidades** abre o visualizador de leitura (D20/R1 — custos pela spec; compra/efeitos OPEN); **Sair** levanta; (3) **primeira interação com o banco desbloqueia o minimapa**: vista 2D de topo sobre o pergaminho com ponto laranja = Neko (refina G28 para este primeiro ponto — mapa comprável segue para outras áreas); (4) **tema da região de Kirigakure** em loop no mundo e na casa (a troca de cena reinicia a faixa); (5) **interação de descanso refinada:** sentar → menu substitui o "E direto" de G25 — fast travel/união à rede AINDA NÃO estão no menu (PD-32); (6) casa de Sabu com piso texturizado e mobília gltf do criador; (7) **Viajar implementado** (resposta do criador ao aviso de G25/G27 — ref. Sekiro): painel com **reinos à esquerda e pontos desbloqueados à direita** (ex.: Kirigakure → "Floresta de Kirigakure"); só pontos desbloqueados aparecem na lista (o desbloqueio pelo E é o que libera o teletransporte — G25) e **o ponto atual aparece bloqueado**; viajar levanta Neko direto no destino; (8) **persistência v3 do save** (SAVE_VERSION 3): `player.has_sword`, `world.map_unlocked` e `world.rest_points` — espada, mapa e pontos agora sobrevivem a load (fecha a lacuna apontada em G30 para estes itens). Mundo ↔ casa reinicia a faixa com **fade in/out** (RegionMusic — sem cortes secos) | Criador (16/11/2026) |
| G7 | Crunchies como moeda; ~~perda de ~5% ao morrer~~ → **exatamente 5% do Crunchies total carregado (G23)**; apenas Crunchies é perdido | Prompt mestre / Atualização 6.4 / G23 (07/11/2026) |
| G8 | Dificuldade única | Atualização 6.1 |
| G9 | Inventário sem limite de slots, uma entrada por item, sem crafting, sem consumíveis iniciais | Prompt mestre |
| G10 | Ataque no botão esquerdo do mouse (substitui a tecla J no protótipo; demais ações permanecem teclado/analógico) | Criador em conversa (05/11/2026) |
| G11 | Tutorial de abertura em pop-ups carrossel (mecânicas básicas), pulável a qualquer momento; a barra de comandos fixa do HUD foi removida — o tutorial é a fonte dos comandos em tela | Criador em conversa (05/11/2026) |
| G12 | **Migração definitiva para jogo 3D de ação-aventura em terceira pessoa**: câmera atrás de Neko com controle livre e lock-on nos combates; movimento relativo à câmera; referência de experiência Sekiro, com identidade própria. Regras de combate preservadas (G1–G3, G6–G9). Detalhes em ADR-012 | Criador (05/11/2026) |

## 2.3. Mundo e experiência

| # | Decisão | Fonte |
|---|---|---|
| M1 | Mapas compráveis desbloqueiam visualização; exploração livre sem mapa; porcentagem de exploração | Atualização 6.2 |
| M2 | Checkpoints frequentes | Atualização 6.3 |
| M3 | Fast travel entre reinos, respeitando progressão | Atualização 6.5 |
| M4 | **Estrutura híbrida de mundo CONFIRMADA (Q17, 12/11/2026):** hub como cena própria; cada reino como cena carregada sob demanda (TECHNICAL_DESIGN §14); reinos conectados por rotas; fast travel é abstração de jogo sem lore (estilo ídolos de Sekiro). Por quê: portais de Sabu colidem com N20 (cada portal o mata) | Q17 (12/11/2026) |
| M5 | **Reino 1: Domínio de Kirigakure**, inspiração no Japão (nome e ordem oficial em O25) | Decisão do criador (04/11/2026; nome 06/11/2026) |
| M6 | **O25 CONFIRMED — nomes e ordem oficial dos dez reinos:** 1º Domínio de Kirigakure (Japão), 2º As Terras de Ourobor (Austrália), 3º Selva de Brasa-Verde (Brasil), 4º Oásis de Zuleida (Marrocos), 5º Cordilharia de Kazlora (Chile), 6º Sultanato de Khem-Amun (Egito), 7º Ilha de Elderglen (Irlanda), 8º Mirante de Veridia (Costa Rica), 9º Domínio de Phra-Siam (Tailândia), 10º Fiordes de Skalheim (Noruega). O país é referência cultural; o nome oficial é o da ordem de exploração. Detalhes de arquitetura/clima/fauna/flora/culinária/costumes/habitantes permanecem sem criação. Tabela completa em KINGDOMS.md §2.1 | Criador (06/11/2026) |

## 2.4. Direção visual e produção

| # | Decisão | Fonte |
|---|---|---|
| V1 | Neko é um gato laranja antropomórfico | Atualização 4.1 |
| V2 | Câmera próxima para leitura de combate, sem revelar além do cenário (objetivo) | Atualização 4.2 |
| V3 | ~~Densidade visual referenciada em Eastward~~ *(**DEPRECATED** — ver G31: a referência Eastward era vinculada ao 2D e não é mais referência para o 3D)* | Atualização 4.3 / G31 (07/11/2026) |
| V4 | Animações em oito direções para personagens | Atualização 4.4 |
| P1 | ~~Fluxo de arte: IA para concept → seleção → adaptação → correção manual pontual~~ *(**DEPRECATED** — ver G31: pipeline 3D é assets gratuitos adaptados com padronização; geração por IA não é requisito)* | Atualização 5.1 / G31 (07/11/2026) |
| P2 | Sem prazo de desenvolvimento | Atualização 5.2 |
| P3 | Orçamento R$ 0,00 | Atualização 5.3 |
| T1 | Godot 4.7.2 Stable + GDScript estático (verificado no ambiente: `4.7.2.stable.official`) | Prompt mestre / ADR-001 |
| T2 | Repositório Git no diretório do projeto (ambiente) | ADR-010 |
| T3 | Plataforma mínima: **Windows 10 22H2 ou superior**; Windows 7/8/8.1 fora do escopo; compatibilidade adicional só com aprovação; validação em hardware pendente | Decisão do criador (04/11/2026) / ADR-011 |

## 2.5. Consolidação da auditoria técnica — D1–D13

Respostas do criador às 13 questões levantadas pela auditoria técnica estática (Partes 1, 1.1 e 2, IDs AK-001…AK-199). Cada item abaixo é **CONFIRMED**; pendências internas de cada decisão permanecem **OPEN** e estão listadas na seção 4.

| # | Decisão | Referências |
|---|---|---|
| D1 | **Postura de Neko ao receber golpes:** golpes diretos recebidos por Neko causam **exclusivamente dano de vida**; a postura de Neko aumenta **somente** por bloqueio normal (6) e parry imperfeito (6); parry perfeito não custa postura e não causa dano de vida. O dano de postura **causado aos inimigos** é regra distinta e permanece com valores PROPOSED (GAME_BALANCE §4) | Complementa G13/G16; GAME_BALANCE §2/§4 |
| D2 | **Ataques não parryáveis, mas bloqueáveis:** executam o **bloqueio normal** (custo 6 de postura); parry perfeito indisponível contra eles; bloqueio bem-sucedido impede dano de vida; sem defesa, causam dano normalmente. `blockable` e `parryable` são **propriedades independentes**; ataques não bloqueáveis são categoria distinta (exigem esquiva) | Complementa G13/G16; resolve AK-005 |
| D3 | **Reabertura da janela de parry:** **cooldown entre tentativas**, sem custo adicional de postura; bloqueio normal permanece disponível durante o cooldown; manter a defesa pressionada **não** reinicia automaticamente a janela ao fim do cooldown. **OPEN:** duração do cooldown; semântica exata de entrada para nova tentativa (O33) | Complementa G16; resolve AK-006 |
| D4 | **Multiplicador de dano no stagger:** **somente inimigos** recebem ×1,5 de dano durante stagger; Neko em stagger recebe dano normal (sem multiplicador) e continua vulnerável durante a recuperação. Durações de stagger (referência 1 s Neko / 2 s inimigos) seguem parâmetros de balanceamento (GAME_BALANCE §4) | Resolve AK-010 / divergência doc × código |
| D5 | **Alternância de alvos (teclado/mouse):** **roda do mouse** alterna entre alvos válidos com lock-on ativo; Q ativa/desativa o lock-on; alvos mortos ou inválidos são ignorados; não alternar enquanto a interface estiver consumindo a entrada. **OPEN:** direção da roda (próximo/anterior) e tratamento de eventos repetidos (O34) — a sugestão "roda para cima = próximo" **não foi aprovada** e não constitui decisão | Atualiza G29; resolve AK-020 (Tab duplicado) |
| D6 | **Mapeamento de gamepad aprovado integralmente** (tabela completa abaixo). Destaques: analógico direito = câmera; RT ataque; **LT defesa**; R3 lock-on; LB/RB alvo anterior/próximo; **B contextual** (esquivar no gameplay / cancelar em menus); Y inventário; View/Back resumo; Start pausa. Mapeamentos antigos conflitantes (ex.: B = defesa) deixam de valer | Encerra a parte de gamepad de O17; resolve AK-022 |
| D7 | **Resolução e proporção:** resolução **nativa** com `aspect = expand`, abandonando a estratégia fixa 640×360 com escala inteira; UI com anchors, containers e margens adequados, adaptando HUD e telas às diferentes proporções; evitar cortes, sobreposições e posições absolutas inadequadas. Não determina sozinha os demais parâmetros de renderização | Atualiza G14/PR5; UI_UX §2.1 |
| D8 | **Tela de slots:** os três slots permanecem **sempre empilhados verticalmente** (sem três colunas em telas largas); aproveitar a largura disponível; rolagem vertical se necessária; navegação por teclado/controle segue a disposição vertical; sem cortes ou sobreposições. D7 **não** autoriza layout horizontal nesta tela | Complementa G30; UI_UX §3 |
| D9 | **Arquitetura dos cenários:** cenas `.tscn` editáveis visualmente, com GDScript para comportamentos e sistemas; componentes reutilizáveis por instanciação; separação entre composição das cenas e lógica de gameplay; geração procedural permitida quando houver necessidade concreta; evitar cenas monolíticas e fragmentação desnecessária. **Não proíbe** geração por código | Resolve a questão de AK-070 |
| D10 | ~~Ícone de Crunchies: grãos de ração~~ **SUPERSEDED por D14/A3 (12/11/2026): o ícone oficial e definitivo é o peixe (`ui_crunchies_icon.png`)** | Complementa G31/G23; UI_UX §4 |
| D11 | **Saves corrompidos:** preservar o arquivo corrompido, marcar o slot como **Corrompido**, impedir carregamento de dados inválidos e permitir recuperação ou sobrescrita **mediante confirmação explícita**; corrupção isolada por slot; diferenciar corrupção, incompatibilidade de versão e ausência de arquivo. Recuperação por backup só quando existir cópia válida; **nenhuma política de backup automático foi aprovada** | Complementa G30; resolve AK-033/D11 |
| D12 | **Tipografia:** **Cinzel** no logotipo Adventure Kitty, títulos e cabeçalhos de telas; **Nunito Sans** em menus, botões, diálogos, HUD, descrições e demais textos funcionais; configuração **centralizada no Theme** do Godot; preservar hierarquia visual e legibilidade. Os problemas de carregamento/peso da Nunito (AK-040/AK-110) são ponto de validação técnica, não nova decisão tipográfica | Complementa G31; UI_UX §2.2 |
| D15 | **Escopo de distribuição: uso pessoal (10/11/2026).** O jogo NÃO será comercializado nem disponibilizado para venda (sem Steam ou outras plataformas); exclusivamente para uso do criador. Consequências: G34/O22 DEPRECATED; requisitos de licenciamento comercial deixam de ser requisito de produção — **porém proveniência e restrições continuam registradas** (ausência de comercialização não é autorização automática de direitos autorais); músicas de jogos antigos (ex.: Zelda) podem ser referência e material de composição (atualiza G33), com origem registrada; fontes de SFX: **Bfxr** (síntese) + **Pixabay** + **FreeGameAssets** (bibliotecas), registrando origem e condições de cada arquivo efetivamente utilizado (atualiza AUDIO_BIBLE) | Criador, 10/11/2026 |
| D16 | **Sem localização (A1):** jogo de uso pessoal, apenas pt-BR; **sem** sistema de localização e **sem** arquivos de tradução. Diálogos permanecem em `data/dialogue/*.tres`. SCOPE §7 "Suporte a outros idiomas" → DEPRECATED | Criador, 12/11/2026 |
| D17 | **Sem dublagem, vozes e blips (A2):** não haverá dublagem em nenhum momento da gameplay, vozes faladas de personagens, blips por letra/fala no typewriter, nem bus de áudio `Voice`. Narrativa entregue por: diálogos escritos, texto nas cutscenes, música e SFX. Pipeline de SFX (D15) preservado: Bfxr, Pixabay, FreeGameAssets com origem/condições registradas. Vocalizações não verbais de criaturas/chefes (rugidos, grunhidos) são SFX, não dublagem (**pergunta em PENDING: permitidas?**). Atualiza AUDIO_BIBLE/ACCESSIBILITY (Grupo 3) | Criador, 12/11/2026 |
| D18 | **Ícone do Crunchies oficial e definitivo (A3):** o peixe `assets/sprites/ui_crunchies_icon.png`. Confirma D14. A chave `"kibble"` nos saves **permanece** por compatibilidade. IDs legados (ex.: `item_kibble`) recebem nota de legado, sem renomear | Criador, 12/11/2026 |

| D19 | **Sem comercialização — reafirmação (A4, complementa D15):** uso pessoal, só o criador joga; nunca será vendido. Sem Steam/itch.io, sem preço, sem classificação indicativa, sem pesquisa de mercado, sem data de lançamento. **Não** elimina o registro de licenças, atribuições e proveniência | Criador, 12/11/2026 |
| D20 | **Árvore de habilidades: TRÊS ramificações, 30 habilidades (A5)** — **Espada**, **Postura (postura e defesa)** e **Movimentação**, com **10 habilidades cada (30 no total)**. Substitui a 4ª ramificação "Habilidades especiais" de **G24** e todas as referências a "quatro árvores/guias/40 habilidades". As habilidades X01–X10 **não existem** e não devem ser criadas/mencionadas como canon. Especificação: `docs/SKILL_TREE_DESIGN.md` (Grupo 4) | Criador, 12/11/2026 |
| D21 | **Ignis, a Chama Profanada — chefe de Kirigakure (A6).** Kirigakure não tem sachê (Q13). Ignis protege **uma habilidade**. Ao derrotar Ignis: (1) **árvore de Espada desbloqueada**; (2) **E01 — Lâmina Aprimorada — concedida automaticamente, sem gastar pontos** (não é no tutorial). Árvores **Postura** e **Movimentação** desbloqueadas no **2º reino, Ourobor**; após Ourobor, as três melhoráveis em **qualquer ponto de descanso** (não é recompensa de chefe/reino). Substitui "desbloqueio somente em Ourobor" de N24/G24 **apenas para Espada**; o evento do espadachim (N24) permanece; relação com as duas árvores restantes: **PENDING**. **Fecha PD-09** (Zuleida = equipamento por Q13; qual: OPEN). Atributos de Ignis além do nome: **OPEN** | Criador, 12/11/2026 |
| D22 | **Ajustes defensivos da Parte E (R2 — casos 6 e 11 do COMBAT_GATE reprovados no playtest).** (1) **Caso 6 (parry imperfeito difícil):** a janela de parry agora cumpre sua duração completa (0,30 s) **mesmo que o botão seja solto no meio** — um toque segue defendendo até o fim da janela; antes, soltar encerrava a defesa e qualquer golpe posterior era dano total (medido: defesa de ~0,05 s em toque). A regra de resolução do `CombatResolver` fica intacta (a mudança é da máquina de estados do jogador); D3 e Q1 (cooldown 0,5 s do início da tentativa) permanecem. (2) **Caso 11 (postura desce rápido):** custos defensivos padrão rebaixados de 6/6 (O5/Q3) para **parry imperfeito 3 / bloqueio 4** — gradiente parry perfeito (0) < parry imperfeito < bloqueio. O mecanismo de O5/Q3 (custo fixo por ataque + override em `AttackData`) permanece; os valores de §7 do GAME_BALANCE permanecem como canon O5, com nota da divergência provisória. **Valores e comportamento PROVISÓRIOS até o re-playtest do gate** (gate segue PASS CONDICIONAL — R2). Instrumento de medição: `tests/measure_defense_sweep.gd` (varredura antes/depois; não é suíte de aprovação) | Criador via PROMPT v2 (Grupo 5), 14/11/2026 |

| R1 | **Anotação (G24):** a árvore só abre em **pontos de descanso** (G25); não aparece no inventário; não se gasta pontos fora deles. Interface: **menu superior com três guias** (uma por ramificação; ref. Sekiro). Progressão: XP → nível → **1 ponto/nível**; custos **1–3**; **sem redefinição**; **30 adquiríveis em uma campanha**. Curva de XP **não definida — não inventar**; inimigo fraco 10 XP (Q8). Crunchies separados (G23/Q7). **PROPOSTO (não decisão):** visual de bloqueada/disponível/adquirida; descrição/efeito/custo/requisitos ao selecionar; compra com confirmação; pontos sempre visíveis; compra negada sem pontos/pré-requisitos; estado no save | Criador, 12/11/2026 |
| R2 | **Anotação (playtest do COMBAT_GATE — detalhes no Grupo 5):** caso 4 (telegraph) **aprovado**: alerta **vermelho** reservado a ataques fortes (chefes/minibosses); comuns **sem** alerta especial; **sem** som por ataque — não alterar o telegraph. Casos 6 e 11 **REPROVADOS** (parry imperfeito difícil; postura desce rápido) → Parte E. Regra do alerta vermelho em ENEMIES §5/BOSSES §5 (Grupo 5). **Executado (14/11/2026):** ajustes em D22; regra do alerta registrada em ENEMIES/BOSSES §5 | Criador, 12/11/2026 |
| R3 | **Anotação (D15/D19):** "versão final" = campanha principal completa e jogável (modo história + chefes obrigatórios + diálogos escritos pelo criador); opcionais não obrigatórios. Sem metas/prazos/marcos de distribuição. Propagação no SCOPE §12 (Grupo 3) | Criador, 12/11/2026 |

| R4 | **Anotação (licenças):** THIRD_PARTY_LICENSES/ASSET_REGISTRY/atribuições **mantidos**; Godot MIT; fontes OFL; derivados de Cute Fantasy **não-redistribuíveis**; se o build for enviado a alguém, as obrigações voltam | Criador, 12/11/2026 |
| R5 | **Anotação:** PRODUCT_DEFINITION §3 (público-alvo) → **HISTÓRICO** (R5); sem reescrita criativa. Consequências documentais: PENDING se restarem | Criador, 12/11/2026 |
| R6 | **Anotação (N20/N25/Q13 — distribuição por chefe):** os chefes dos 6 reinos intermediários **com** sachê guardam **um sachê cada** (coerente com N20 e NARRATIVE §3.2). Tabela canônica: Kirigakure não (Ignis = habilidade) · Ourobor sim · Brasa-Verde sim · Zuleida não (chefe = equipamento) · Kazlora/Khem-Amun/Elderglen/Veridia sim · Phra-Siam (1º subordinado) · Skalheim (2º subordinado + Ryco). O sachê de Sabu completa os dez (6+3+1). NARRATIVE §3.2 no Grupo 3 | Criador, 12/11/2026 |
| R7 | **Anotação (Q25/legendas):** não haverá conteúdo falado — o texto é o canal narrativo; o requisito de legendas **permanece** (Q25) com nota explicativa. Resolvido — não é pendência | Criador, 12/11/2026 |
| R8 | **Anotação (O24):** "validar apenas na máquina do criador" — deixa de ser requisito de produto/distribuição | Criador, 12/11/2026 |
| Q26 | **Política de backup de saves (complementa D11): .bak por slot APROVADO** — uma cópia por slot, escrita atômica preservada, recuperação a partir do `.bak` quando o principal estiver corrompido; sem múltiplas gerações. Implementação AK-030 corresponde à política aprovada | Criador, 12/11/2026 |
| D14 | **Nomenclatura oficial da moeda: Crunchies** (10/11/2026). Kibble é nomenclatura **DEPRECATED** — a moeda exibida ao jogador e os documentos passam a usar Crunchies; o ícone oficial é o peixe `ui_crunchies_icon.png` (32×32). **Regras econômicas intactas**: moeda = XP × 2 (G23/G7), −5% exato na morte, concessão automática. A chave de serialização histórica `"kibble"` é preservada nos saves (compatibilidade). Substitui a questão visual de D10 e resolve O36 | Criador, 10/11/2026 |
| D13 | **Execução em segundo plano:** o jogo **não pausa automaticamente** ao perder o foco da janela (Alt+Tab não pausa); a simulação continua, inimigos permanecem ativos, Neko permanece vulnerável e a morte continua aplicando a penalidade de 5% do Crunchies; o retorno à janela não aciona pausa automática. **OPEN:** política de áudio em segundo plano, tratamento de teclado/mouse/controle em segundo plano, otimização de renderização minimizada, validação de física e timers (O35) | Resolve a questão de AK-123 |

### Mapeamento de gamepad aprovado (D6)

| Entrada | Função |
|---|---|
| Analógico esquerdo | Movimento |
| Analógico direito | Câmera |
| RT | Ataque |
| LT | Defesa |
| R3 | Ativar/desativar lock-on |
| LB | Alvo anterior |
| RB | Próximo alvo |
| A | Pular |
| B | Esquivar durante gameplay / cancelar em menus (comportamento contextual) |
| X | Interagir |
| Y | Inventário |
| View/Back | Resumo do jogador |
| Direcional para cima | Mapa |
| Start | Pausa |

## 2.6. Rodada Q (12/11/2026)

Linhas movidas da tabela de D1–D22 para seção própria (higiene — LOTE I, 15/11/2026);
texto preservado sem alteração. As Q18–Q26 não possuem linhas nesta tabela — ver índice
ao fim da seção.

| # | Decisão | Fonte |
|---|---|---|
| Q1 (O33) | **Cooldown do parry: 0,5 s contado do INÍCIO de cada tentativa** (não do fim). Nova tentativa exige soltar e reapertar; soltar antes de a janela de 0,30 s acabar NÃO reinicia o cooldown. **Complementa D3 — não a substitui** (D3 segue sendo a decisão-base da janela/exigência de soltar+reapertar). Por quê: cooldown ao fim da janela abre brecha de spam tap-release (AK-006) | Complementa D3; fecha O33 (12/11/2026) |
| Q2 (O5) | **Dano residual em bloqueio: 0% global.** Campo opcional `chip_damage_ratio` em `AttackData` (padrão 0) para ataques pesados específicos. Por quê: postura 6 já limita a defesa passiva; chip global quebraria o balanceamento de 30 HP | Fecha O5-residual (12/11/2026) |
| Q3 (O5) | **Custo de bloqueio: 6 padrão, com override por `AttackData`** (ataques pesados 12–18). Por quê: sem override, bloquear tudo é a estratégia ótima | Fecha O5-override (12/11/2026) |
| Q4 | **Postura de inimigo fraco: 30–40** (parry perfeito de 20 quebra em 2 acertos); postura alta só em elites/chefes. Protótipo: 40 (era 80 — absurdo para 30 HP). Valor a playtest | Atualiza GAME_BALANCE §4 (12/11/2026) |
| Q5 (G18) | **Item de cura: 4 cargas fixas; cada carga cura ~40% da vida MÁXIMA** (não corações fixos); obtido no reino 1, no tutorial, via Sabu. Por quê: vida varia 5→20 corações; porcentagem evita rebalancear a cada miniboss. **Nome oficial: Pílula Curativa** (ícone: pílula de medicamento — asset a produzir pelo criador) | Atualiza G18 (12/11/2026) |
| Q6 | **Morte = respawn no último ponto de descanso** com os efeitos de descansar (cargas restauradas, inimigos comuns reaparecem, chefes derrotados permanecem) **+ perda de 5% de Crunchies**. Padrão do gênero Sekiro/Nine Sols. Protótipo: respawn no spawn (= ponto de descanso de facto) | Complementa D13/G25 (12/11/2026) |
| Q7 | **Regra ×2 (moeda = XP × 2) vale SOMENTE para eventos que dão XP** (inimigos, chefes, desafios, segredos). Baú, vegetação e venda concedem moeda direta, sem XP — corrige GDD §9.2 | Atualiza G23/GDD 9.2 (12/11/2026) |
| Q8 (O32) | **Ordem de decisão do XP/níveis:** (1) fechar nº de habilidades, (2) custo 1–3 pontos por tier, (3) 1 ponto por nível, (4) teto de nível = pontos totais necessários + 1 (~último reino). **Alerta: +500 EXP por inimigo de 30 HP é absurdo** — protótipo muda para 10 XP (faixa sugerida 8–15, a validar com preços de loja) | Atualiza GAME_BALANCE (12/11/2026) |
| Q9 | **Tipos de dano: enum mínimo (FÍSICO, PROJÉTIL, ESPECIAL)** — apenas para feedback/VFX, sem resistências nem multiplicadores (o GDD proíbe resistências sem necessidade concreta) | Implementado em AttackData (12/11/2026) |
| Q10 | **Ataque carregado:** segurar ataque ~0,7 s → 2× dano, 1,5× postura, startup vulnerável; continua bloqueável/parryável; não quebra postura automaticamente. **Arco (G20):** ~50% do dano da espada, recarga 4–6 s, mira auxiliada pelo lock-on — ferramenta para punir telegraphs à distância e acionar mecanismos | CONFIRMED — implementação futura (12/11/2026) |
| Q11 (O34) | **Roda do mouse: baixo = próximo, cima = anterior**, um alvo por notch com debounce ~150 ms; LB/RB no gamepad; remapeável. Botão do meio do lock-on **não confirmado** (verificar/remover do ACCESSIBILITY) | Fecha O34 (12/11/2026) |
| Q12 (O35) | **Segundo plano (complementa D13 — não a substitui):** D13 segue sendo a decisão-base (simulação continua, Neko vulnerável, sem pausa automática). Q12 acrescenta: áudio continua + opção "silenciar em segundo plano" (padrão desligada); ao perder foco: liberar mouse capturado e soltar ações seguradas (evita tecla presa); física/timers continuam | Complementa D13; fecha O35-política (12/11/2026) |
| Q13 | **Reinos sem sachê: Kirigakure (1º) e Oásis de Zuleida (4º)** (fecha AK-153). Kirigakure é o tutorial (Neko ainda não conhece a regra); Zuleida quebra o ritmo "reino, chefe, sachê". Encaixe com N26: a cutscene dos 3 sachês de Ryco exige 5 sachês de reino em mãos + o 6º ainda por vir — o 6º no 8º reino fecha a conta. **Os chefes desses 2 reinos protegem: um deles uma habilidade, o outro um equipamento — QUAL chefe protege QUAL não foi especificado aqui (não inventar; resolvido no mesmo dia por D21: Ignis = habilidade, Zuleida = equipamento — qual item: PD-11)** — corrige BOSSES §4.1 | Atualiza N25/KINGDOMS/SCOPE/BOSSES (12/11/2026) |
| Q14 | **Ordem da transferência no arco final (corrige N17×N18×N30):** Sabu morre → os sachês vão aos novos sábios (menos os que o portador resistir — Ryco) → os nove sábios levam os seus até Neko (N23: "reúnem-se e ajudam a reunir") → Neko toma o de Ryco em combate → com os dez juntos, Neko abre mão do desejo → devolve a cada sábio. A cena da morte de Sabu deve MOSTRAR os sachês de Neko sumindo. "Neko entrega" foi reescrito como "devolve/cada sábio recebe de volta". **Preserva N15**: a regra geral (sachê permanece com o portador morto DURANTE a geração ativa) não é apagada — a transferência automática é a exceção narrativa definida para o ENCERRAMENTO da geração (N16/N17). Por quê: única ordem que satisfaz N16+N17+N30+N18 | Atualiza N17/N18/NARRATIVE (12/11/2026) |
| Q15 | **"Humanidade" = os povos sencientes (todos os antropomórficos); sem humanos literais** em Zephyros/Sorypez. Por quê: a alternativa (humanos literais) mudaria identidade visual e escala dos mundos | Atualiza N5/N21 (12/11/2026) |
| Q16 | **Ordem das revelações (corrige PR1 — o item dos reinos do terror vinha antes do fim de Ourobor):** (1) fim de Ourobor: Sabu é sábio e transportou Neko (N28); (2) cutscene do N26 (após 5 sachês de reino): os três sachês de Ryco E o reino devastado, com Sabu admitindo que sabia; (3) backtracking e reinos 9–10. Por quê: a devastação justifica a urgência dos dois últimos reinos e o N26 já tem a cutscene certa | CONFIRMED — atualiza PR1/O12 (12/11/2026) |
| Q17 | **Conexão do mundo:** hub como cena própria; cada reino como cena carregada sob demanda (TECHNICAL_DESIGN §14); reinos conectados por rotas; fast travel = abstração de jogo sem lore (estilo ídolos de Sekiro). Por quê: o mais barato e o único que não colide com N20 | CONFIRMED — atualiza M4 (12/11/2026) |

### Índice da rodada Q18–Q26 (Bloco C, 12/11/2026) — onde cada uma vive

As Q18–Q26 foram resolvidas diretamente nos documentos afetados (sem linha nesta tabela),
exceto Q26 (linha acima, complementando D11). Remissões conferidas em 15/11/2026:

| Q | Vive em |
|---|---|
| Q18 | G6 (§2.2 — unificação de terminologia de minibosses; 15 minibosses); distribuição por reino em GAME_BALANCE §7 e GDD 6.1; produção em escala gated por docs/COMBAT_GATE.md |
| Q19 | ADR-003 (ARCHITECTURE_DECISIONS.md; CONFIRMED na PR4) + WS-013 (WEBSITE_FUTURE_IMPROVEMENTS.md) |
| Q20 | ART_BIBLE §5/§7 + ASSET_REGISTRY §2.6 (política CC0/CC-BY/veto-NC) |
| Q21 | AUDIO_BIBLE (cadeia musical; critério conservador mantido) |
| Q22 | PENDING_DECISIONS.md (PD-12 — proveniência dos sprites antigos de UI) |
| Q23 | PR6–PR9/PR17/PR18 → CONFIRMED (§3); PR15 superado pelo G21; ADR-004 → DEPRECATED (ARCHITECTURE_DECISIONS.md) |
| Q24 | docs/COMBAT_GATE.md (gate formal do protótipo) |
| Q25 | ACCESSIBILITY.md (obrigatórios × propostos) |
| Q26 | Linha Q26 acima (complementa D11; AK-030) |

# 3. Propostas aguardando aprovação (PROPOSED)

| # | Proposta | Documento |
|---|---|---|
| PR1 | Ordem das grandes revelações — **CONFIRMED e reordenada por Q16** (Ourobor → cutscene N26 com devastação → reinos 9–10); ver NARRATIVE.md 6.1 | NARRATIVE.md 6.1 |
| PR2 | Apresentação indireta do antagonista antes de aparições diretas | NARRATIVE.md 6.2 |
| PR3 | Ordem sugerida de produção dos reinos (inicial simples → intermediário → terror) | KINGDOMS.md 6 |
| PR4 | **CONFIRMED (Q19, 12/11/2026)** — renderizador Compatibility do projeto, incluindo o 3D; sem migração preventiva para Forward+; gate de medição em hardware intermediário (O24). Motivo original ("GPU mínima do site") obsoleto com D15/WS-000 | ADR-003 / Q19 |
| PR5 | ~~Resolução interna provisória 640×360 + nearest + escala inteira~~ *(**DEPRECATED** — ver G14 e D7: resolução nativa com `aspect = expand`)* | ADR-004 / G14 (07/11/2026) / D7 (09/11/2026) |
| PR6 | **CONFIRMED (Q23)** — combate por componentes com `CombatResolver` central, implementado e testado | ADR-005 |
| PR7 | **CONFIRMED (Q23)** — FSM explícita por entidade, implementada e testada | ADR-006 |
| PR8 | **CONFIRMED (Q23)** — harness nativo headless, 7 suítes em execução | ADR-007 / TEST_PLAN.md |
| PR9 | **CONFIRMED (Q23)** — autoloads com moderação (só SaveManager) | ADR-009 |
| PR10 | Valores provisórios de balanceamento do protótipo | GAME_BALANCE.md 4 |
| PR11 | Estrutura de dungeon de referência | LEVEL_DESIGN.md 6 |
| PR12 | HUD: vida, postura, Crunchies, feedback contextual | UI_UX.md 4 |
| PR13 | Interface do mapa com diferenciação de áreas conhecidas/exploradas | UI_UX.md 5 |
| PR14 | Arquétipos de inimigos a avaliar | ENEMIES.md 7 |
| PR15 | ~~Categorias de itens~~ **SUPERADO pelo G21** (categorias confirmadas em G21/ITEMS) | ITEMS.md 4 |
| PR16 | Requisitos de acessibilidade adicionais (alto contraste, fonte, daltonismo) | ACCESSIBILITY.md 4 |
| PR17 | **CONFIRMED (Q23)** — versionamento semântico de builds | RELEASE_PLAN.md 6 |
| PR18 | **CONFIRMED (Q23)** — conteúdo temporário data-driven: SFX via `SfxPlayer` (mapeamento na cena), diálogo via `DialogueSequence`/`DialogueLine` (`data/dialogue/*.tres`); convenção de placeholders em ASSET_REGISTRY.md 5. Valores de balanceamento permanecem centralizados em `combat_defaults.gd` | Preparação para desenvolvimento dirigido por placeholders (05/11/2026) |
| PR19 | **CONFIRMED/IMPLEMENTADO (16/11/2026) — Blender 5.3 + pipeline de scripts headless:** o criador instalou o Blender (`C:\Program Files\Blender Foundation\Blender 5.3`) e comissionou o piloto; fluxo: scripts Python versionados em `tools/blender/` rodando via `blender --background --python <script> -- <saída.glb>` → glb em `assets/environment/props/` → import Godot. Piloto: **Espada Comum** modelada por script e aplicada no WeaponPivot do player (meshes procedurais ocultas, swoosh/anim preserved) — screenshot verificado. Modelagem por script cobre props/hard-surface; orgânico/personagens seguem modelagem própria (Q20). Bloco 8b do smoke_newgame_flow cobre o fluxo desde o diálogo | Solicitação do criador (10/11/2026) / Piloto (16/11/2026) |
| PR20 | ~~Diálogos: adoção do Yarn Spinner~~ **BLOCKED (11/11/2026) — verificado antes do protótipo:** versão GDScript sem fonte/licença localizáveis (instalação 404); versão C# MIT porém exige build .NET da Godot (incompatível com GDScript-only). Sistema atual (DialogueSequence/DialogueBox) permanece; reavaliar conforme PD-01a | Avaliação GLM (11/11/2026) |

# 4. Decisões em aberto (OPEN)

## Bloqueiam ou afetam diretamente o protótipo

| # | Questão | Impacto |
|---|---|---|
| O1 | ~~Resolução interna definitiva~~ **CONFIRMED** — resolução nativa do monitor (G14, ADR-013) | — |
| O2 | ~~Tile size e escala dos personagens~~ **CONFIRMED** — escala 3D: Neko ≈1,80 m, proporções humanas (G14) | — |
| O3 | ~~Zoom definitivo da câmera~~ **CONFIRMED** — distância intermediária com suavização e assistência de lock-on (G15); valores finais por playtest | — |
| O4 | ~~Regras definitivas de quebra/recuperação de postura~~ **CONFIRMED** — regras em G16/G17; durações numéricas permanecem provisórias (GAME_BALANCE) | — |
| O5 | ~~Valores de dano, vida, defesa e postura~~ **CONFIRMED** — movido para §2.2 (G13, 06/11/2026) | Afeta todo o combate |

## Podem aguardar fases posteriores

| # | Questão | Ref. |
|---|---|---|
| O6 | ~~Sistema de cura~~ **CONFIRMED** — item principal com cargas limitadas (G18); nome, cargas e valores OPEN |
| O7 | Distribuição dos 3 sachês de Ryco definida (N25: dois com chefes subordinados em Phra-Siam/Skalheim, um com Ryco); **momento da revelação definido** após o 6º sachê (N26); detalhes de cena e narrativa por reino permanecem OPEN |
| O8 | Chefes identificados quanto à espécie/aparência de referência (N27: pitbull preto em Phra-Siam; pinscher marrom-claro em Skalheim); **nomes, personalidade, história, poderes e armas permanecem OPEN** |
| O9 | ~~Nome, aparência e história do antagonista~~ **CONFIRMED** — Ryco definido (N10/N21); história pessoal completa permanece OPEN |
| O10 | ~~Nomes, inspirações e ordem da campanha~~ **CONFIRMED** (M6/O25); **detalhamento interno de cada reino permanece OPEN** |
| O11 | ~~Identidade dos outros nove anciões~~ **CONFIRMED** — a geração atual está nomeada (N13: Kaj, Bipo, Coby, Auri, Equi, Fabu, Geti, Hiku, Joup + Sabu); histórias individuais permanecem OPEN |
| O12 | **Momentos confirmados:** 'último ancião' público na abertura; 'é um sábio' + 'transportou Neko' revelados no fim do arco de Ourobor (N28); demais revelações (reino devastado etc.) permanecem OPEN |
| O13 | ~~Percentual definitivo de Crunchies perdido~~ **CONFIRMED** — exatamente 5% do Crunchies carregado (G23) | — |
| O14 | **Distribuição confirmada:** pontos de descanso frequentes em áreas comuns, espaçados em dungeons (G25/G26); quantidades por reino OPEN |
| O15 | ~~Regras de desbloqueio do fast travel~~ **CONFIRMED** — primeira interação com E no ponto de descanso; livre entre reinos visitados (G27) | — |
| O16 | ~~Critério da porcentagem de exploração~~ **CONFIRMED** — categorias separadas (mapa descoberto, chefes, inimigos especiais, áreas secretas obrigatórias) (G28) | — |
| O17 | **Teclado/mouse mapeados** (G29, atualizado por D5); ~~mapeamento de gamepad~~ **CONFIRMED** — mapeamento integral aprovado (D6, 09/11/2026), com B contextual; detalhes de câmera no analógico (sensibilidade/faixas) seguem G15/O28 |
| O18 | ~~Direção musical e método~~ **CONFIRMED** — orquestral + acústica + cultural, trilha dinâmica, composição própria (G33); a produção em si ainda não começou |
| O19 | **Política confirmada** (G30): 3 slots, automático nos pontos de descanso, manual por Salvar e Sair, lista de dados persistidos; schema técnico detalhado permanece OPEN até implementação |
| O20 | **Categorias confirmadas** (G21): armas/ferramentas/acessórios/itens; slots e modificadores específicos permanecem OPEN |
| O21 | ~~Tipo de arma/ferramenta à distância~~ **CONFIRMED** — o arco (G20); detalhes de funcionamento permanecem OPEN |
| O22 | ~~Distribuição paga~~ **CONFIRMED/superseded por D15** — sem comercialização; o jogo é de uso pessoal do criador |
| O23 | **Nenhuma ferramenta de exploração aprovada por enquanto** (o arco é ferramenta de combate — G20); lista permanece em construção |
| O24 | Validação do requisito Windows 10 22H2+ — **R8: validar apenas na máquina do criador; não é requisito de produto/distribuição** |
| O25 | ~~Nome do Reino 1 (Japão) e dos demais reinos~~ **CONFIRMED** — movido para §2.3 (M6, 06/11/2026) | KINGDOMS.md §2.1 |
| O26 | **Estilo e pipeline confirmados** (G31): estilizado, escala humana, assets gratuitos adaptados com padronização; **especificações detalhadas de modelos/materiais/animação permanecem OPEN** |
| O27 | **Movimentos básicos confirmados** (G32): andar, correr, pular, escalar, nadar; exploração vertical moderada; **mecânicas adicionais de traversal permanecem OPEN** |
| O28 | **Ajustes separados confirmados** (G15): sensibilidade H/V e inversão H/V configuráveis separadamente; **valores padrão e faixas permanecem OPEN** |
| O30 | **Sacrifício confirmado em detalhe** (N29): usa todo o poder restante abrindo um portal sabendo que morrerá, antes de Ryco, Neko presencia, cena longa com diálogo; **gatilho específico, ataque e conteúdo do diálogo permanecem OPEN** |
| O31 | Nove futuros sábios: nomes, espécies, profissões, aparências, habilidades, histórias individuais e posição de cada um |
| O32 | **Fontes de XP, níveis, pontos de habilidade, desbloqueio e as 4 categorias da árvore confirmados** (G22–G24); fórmula de XP, custos, quantidade, interface e limite de nível permanecem OPEN |
| ~~O33~~ **CONFIRMED/ENCERRADO por Q1 (12/11/2026):** cooldown de 0,5 s do início da tentativa; soltar antes do fim da janela não reinicia; nova tentativa exige soltar e reapertar | — |
| ~~O34~~ **CONFIRMED/ENCERRADO por Q11 (12/11/2026):** roda para baixo = próximo, cima = anterior; debounce de 150 ms por notch | — |
| ~~O35~~ **ENCERRADO por Q12 (12/11/2026):** áudio continua (opção de silenciar, padrão off); ao perder foco, liberar mouse/ações; física/timers continuam (D13). Otimização de renderização minimizada: fora de escopo (uso pessoal) | — |
| O36 | ~~Produção do ícone da moeda~~ **CONFIRMED** — o criador entregou `ui_crunchies_icon.png` (peixe) e a nomenclatura Crunchies (D14); integrado à HUD |

# 5. Bloqueadas (BLOCKED)

**Decisão BLOCKED:** PR20 (Yarn Spinner — ver §3). Demais: nenhuma decisão atualmente marcada como BLOCKED. **Consolidação de 07/11/2026:** O1, O2, O3, O4, O6, O9, O10, O11, O13, O15, O16, O18, O21, O26, O27 e O28 foram encerrados/atualizados pelas decisões N25–N30 e G14–G34. **Atualização de 09/11/2026:** o gamepad de O17 foi encerrado por D6; permanecem OPEN O7 (parcial), O8 (parcial), O12 (parcial), O14 (parcial), O19 (schema técnico), O20 (parcial), O22 (parcial), O23, O24, O26 (parcial), O27 (parcial), O28 (valores), O30 (parcial), O31, O32 (parcial) e os novos O36 (resolvido por D14/A3); **O33/O34/O35 encerrados por Q1/Q11/Q12 (12/11/2026)**.

# 6. Substituídas (DEPRECATED)

Decisões substituídas — registradas aqui para transparência, sem reinterpretação de regras. G4/V4/O2 decorrem da migração 3D (G12/ADR-012, 05/11/2026); V3/P1 foram substituídos pela direção visual 3D (G31, 07/11/2026):

| # | Decisão original | Motivo da substituição |
|---|---|---|
| G4 | Ataques em oito direções (2D) | Em 3D o ataque acompanha o facing contínuo de Neko (gira livremente); a restrição de 8 setores era específica do grid 2D |
| V4 | Animações de personagens em oito direções (spritesheets 2D) | 3D usa esqueleto/AnimationPlayer com facing contínuo; spritesheets 8-dir eram específicos de pixel art |
| O2 | Tile size e escala dos personagens (2D) | Escala 3D passa a fazer parte da direção visual (O26) |
| V3 | Densidade visual referenciada em Eastward | A referência Eastward era vinculada ao 2D; G31 (07/11/2026) definiu direção visual própria para o 3D |
| P1 | Fluxo de arte com IA para concept | G31 (07/11/2026) definiu o pipeline: assets gratuitos adaptados com padronização; geração de modelos por IA não é requisito |

# 7. Regras de manutenção

1. Toda nova decisão entra neste registro com data e fonte.
2. Contradições com decisões anteriores devem registrar a substituição e o impacto.
3. Decisões do criador em conversa têm precedência sobre este documento (PROJECT_RULES.md 2).
4. Não mover itens entre estados sem aprovação explícita (exceto PROPOSED → avaliação técnica, que permanece PROPOSED).
