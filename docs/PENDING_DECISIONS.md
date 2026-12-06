# Adventure Kitty — Pendências do Criador

> **Documento:** decisões e conteúdo que dependem do criador
> **Última atualização:** 06/12/2026 (polimento de HUD/combate — PD-51..PD-55 adicionadas) | limpeza de leitura anterior (encerradas movidas para `PENDING_DECISIONS_RESOLVED.md`)
> **Resolvidas:** em `docs/PENDING_DECISIONS_RESOLVED.md` (mesmo diretório). Este arquivo lista apenas o que falta ou não foi totalmente resolvido.
> **Regra:** nada daqui é implementado **como CONFIRMADO** sem resposta; **implementação provisória SINALIZADA é permitida** (prática registrada desde G36/G38 — auditoria externa 28/11, item D.3). Recomendações técnicas ficam marcadas como PROPOSED.

## 1. Linhas de diálogo (autoria do criador)

| ID | Onde | Estado | O que se precisa |
|---|---|---|---|
| DIA-05 | Diálogos dos nove futuros sábios (N23/N28) | FUTURO | Um personagem por reino; sem nomes/definições ainda (O31) |

## DECISÕES QUE BLOQUEIAM (GERADA das linhas abertas — 28/11/2026, G61; não manter à mão — auditoria H.2)

| Bloqueia | Pendências |
|---|---|
| **Vertical Slice** | PD-20 (narrativa — parcialmente fechada; falta o item 2 das posições/poderes e o item 3/O31) · PD-24/25/28 (mundo/economia) · PD-40 (conflitos estruturais da árvore + teto 54) |
| **Polimento** | PD-02 (specs de polimento do diálogo virão) · PD-34 (IMPLEMENTAÇÃO do nado + gate do baú — critério PROPOSTO aguardando o criador) · PD-36 (locação das casas) |
| **Combate** | nenhum bloqueio de decisão — gate PASS INTEGRAL (PD-15 resolvida em 06/12/2026 — G64) |
| **Mapas** | Fase 4 (Zephyros) bloqueada no LAYOUT do criador (G59) |

## 2. Decisões abertas

| ID | Assunto | Pergunta | Recomendação técnica |
|---|---|---|---|
| PD-01 | Yarn Spinner |  **BLOCKED (11/11/2026)** — a versão GDScript não tem repositório/licença localizáveis (404); a versão C# (MIT) exige build .NET (incompatível com GDScript-only). **Gatilhos de reavaliação (merge da PD-01 (gatilhos, merge G61) — auditoria B.7):** (a) runtime GDScript publicado com licença/fonte; (b) ramificação virar necessidade narrativa definida (hoje as necessidades definidas são lineares). Tabela comparativa em TECHNICAL_DESIGN §Diálogos  | — |
| PD-02 | Diálogo visual |  ~~Aprovar a composição final?~~ **RESPONDIDA (21/11/2026): NÃO aprovado ainda, mas mantido como está** — **G50 (22/11/2026) implementou o diálogo como réplica do `dialogue.html`**; o criador enviará specs de polimento quando trabalhar o design  | Ajustes finos quando as specs chegarem |
| PD-03 | Recompensa do baú |  ~~Que item/conteúdo os baús concedem?~~ **Kirigakure FECHADO (DIA-03/G38 — 7 baús)**; a pendência vale APENAS para os baús dos DEMAIS reinos  | Placeholder até decisão |
| PD-12 | Assets (Q22) | **Proveniência dos sprites antigos de UI AINDA EM USO** (MenuButton, Container1, Selected, MenuButton2) — confirmar autoria própria vs. pack de terceiros. RoundMenuButton/Map/Setting menu/Kibble **REMOVIDOS 18/11 (varredura de órfãos)** — a questão destes encerra-se pela remoção; Hotbar.png permanece como FONTE do derivado `hotbar_slot.png`. **DECIDIDO (05/12/2026 — checklist 6.10): SUBSTITUIR** os remanescentes em uso (`MenuButton.png`, `Container1.png` + derivados; `Selected`/`Hotbar`/`MenuButton2` já removidos) com IA + assets do criador | Registro em ASSET_REGISTRY §2.0.1; substituição pendente |
| PD-13 | Assets | **Proveniência original dos 3 MP3s de eventos** (`game_start.mp3`, `game_over.mp3`, `chest_open.mp3` — fornecidos pelo criador; backup original não permanece no disco) | Registro completo em ASSET_REGISTRY §2.1.1; não redistribuir até esclarecer |
| PD-20 | Narrativa | **PARCIALMENTE RESPONDIDA (06/12/2026 — N41):** **(1) Quando Neko recebe o sachê de Sabu — FECHADO:** no fim do arco de Ourobor, na mesma cena da revelação de Sabu (N28), com Sabu vivo, antes de sua morte; posse física não implica sucessão de posição (N30); antes do Ourobor, Neko não carrega sachê algum. **(2) Em quais reinos moram os nove sábios — ABERTO. (3) Posição/poder de cada um (O31) — ABERTO.** Contagem conferida: após o 5º sachê de reino (Elderglen, 7º) Neko soma 6 (N26); documentação já consistente (KINGDOMS §8.2). | Mantida ABERTA — só o item (1) fechado (N41) |
| PD-23 | Terminologia | **"Chefe opcional" × miniboss**: os dois termos estão em uso no mesmo sentido (G6/G13 × BOSSES §4.3/GDD 8.3) — unificar ou manter ambos? (pendência P-11 da auditoria) | Nota registrada em docs/CHARACTERS.md §8.3 (glossário — Fusão 5a); não unificar sem decisão |
| PD-24 | Mundo | **Quantidade de chefes de reino**: Q18/G6 declara "8–10 chefes de reino"; o "8" da matriz (docs/KINGDOMS.md §8.3 — ex-CAMPAIGN_BEATS) é DERIVADO (reinos 1–8) — confirmar a contagem explícita | Marcar como DERIVADO; não confirmado |
| PD-25 | Economia | **O que as lojas vendem** (catálogo além de itens/equipamentos/mapas) — aguarda a spec de lojas do criador | Melhorias de vida NÃO são produto de loja (G13); spec pendente (PENDING §6) |
| PD-26 | Exploração |  ~~Ferramentas de exploração existem ou não além do arco~~ **PARCIALMENTE RESPONDIDA (G60, 28/11/2026): o GANCHO é a 2ª ferramenta de exploração** (obrigatória para a campanha e 100% dos reinos 4–10); outras ferramentas permanecem OPEN  | Lista permanece em construção; não inventar |
| PD-28 | Combate (C-17*) | G13/GDD 6.1: "15 corações ao chegar ao 5º reino" — confirmar a leitura: **ao concluir o 5º** (5 iniciais + reinos 1–5 × 2 = 15) ou **ao chegar nele** (reinos 1–4 × 2 = 8 → 13 corações) | Ambas as leituras plausíveis; aguarda critério do criador |
| PD-29 | Escopo (D15) | **O que D15 muda além do já descrito**: existência do site (WS-000), validação de hardware (R8), redistribuição de assets de proveniência desconhecida (PD-12/13/14) | D15/D19 definidos; aberturas acima aguardam o criador |
| PD-34 | Mundo (G38) |  ~~Água do parkour~~ **RESOLVIDO (21/11/2026): a água NÃO dá dano — Neko nada** (nadar = G32, implementação futura); o **baú da água só ativa se Neko for PULANDO nas pedras** — **critério técnico PROPOSTO (G61, aguardando o criador): o gate considera Neko APOIADA em pedra (`is_on_floor` sobre collider de pedra) e NUNCA com os pés na água no momento do toque; sem contagem de pedras (estado binário por toque)**  | Implementar nado + gate do baú no polimento do 1º reino |
| PD-36 | Assets (G38/A-08) |  **Locação das 10 casas de Kirigakure** — posições/rotações PROVISÓRIAS, espalhadas pelo mapa desde 21/11 (commit `68500c4`; antes "ao longo da trilha"); o mapa definitivo é do criador  | Casas: 4 worker + 3 shop + 3 grande; re-ajustar quando o level design avançar |
| PD-40 | Árvore de habilidades | **Conflitos estruturais da spec da G51 + teto de nível** (SKILL_TREE §8): P01 × O5/G13 (postura máxima fixa em 60) · P10 × G16 (recuperação pós-derrota já existe) · M05 × G19 (esquiva já em 8 direções) · P03 × O5 (custo de bloqueio × habilidade) · teto de nível 54 é DERIVADO — confirmar | Sem os conflitos resolvidos a árvore não é implementável — bloqueia a Vertical Slice tanto quanto os efeitos numéricos (lacuna registrada pela auditoria G.1) |
| PD-47 | Assets de proveniência desconhecida (N34 / PD-12/13/14/30) | **Plano de substituição dos assets de proveniência desconhecida** — manter músicas e áudios por enquanto; assets de sprites e outros podem ser removidos/substituídos com auxílio de IA (pasta assets/sprites em revisão) | Substituição progressiva dos assets não-esclarecidos |
| PD-51 | Assets — HUD | **Ícone de Crunchies de alta qualidade**: o `ui_crunchies_icon.png` atual (peixe oficial D14/D18, 32×32, do criador) será **substituído por um ícone de alta qualidade** (spec do criador, 06/12/2026); o fundo do contador já foi removido da HUD | Aguardar o novo ícone do criador (ou especificação de geração); manter o peixe atual até lá |
| PD-52 | UI — HUD | **Hotbar secundária (arco, canto superior direito)**: a instrução de 06/12/2026 citou apenas a remoção da hotbar principal (espada — já removida em G65). Confirmar: manter a secundária como está, ou removê-la também? | Manter por ora (menos destrutivo); remover é trivial (o código da moldura permanece no HUD) |
| PD-53 | Progressão (G65) | **Curva de XP**: a `PROGRESSION_XP_TABLE` PROVISÓRIA passou a alimentar `add_xp` (níveis 2–10; acima disso sem progressão; 1 ponto/nível; saves antigos promovidos ao derivado do XP). Curva definitiva depende de O32/PD-40 — confirmar ou substituir a tabela quando O32 fechar | Tratar a tabela como PROVISÓRIA (como já rotulada em GAME_BALANCE §4); não balancear sobre ela |
| PD-54 | UI — inventário | **Seletor de itens equipados no inventário** (intenção do criador, 06/12/2026): o inventário ganhará um select especial para os itens equipados. Spec (posição, visual, comportamento, teclas) pendente | Aguardar spec do criador; não inventar |
| PD-55 | Assets — tutorial/descanso | **Fundo do banco de descanso**: o pergaminho (`ui_dialog_background.png`) foi marcado como OFICIAL do tutorial (06/12/2026); o banco de descanso receberá fundo próprio no futuro | Aguardar novo fundo do criador; até lá o banco segue com o pergaminho compartilhado |

## 3. Árvore de habilidades (spec recebida — A5/D20; itens abertos da própria spec)

Especificação recebida (12/11) e documentada em `docs/SKILL_TREE_DESIGN.md`. Pendências
que a própria spec marca como abertas — não preencher por conta própria (agora com ID:
**PD-40**):

- **Teto de nível 54** é derivado (pontos necessários + 1) — **a confirmar pelo criador** (SKILL_TREE §3).
- **Pré-requisitos/ordem interna** das 30 habilidades: OPEN (SKILL_TREE §7).
- **Efeitos numéricos** de cada habilidade: OPEN (SKILL_TREE §8).
- **Conflitos estruturais a resolver** (SKILL_TREE §8): P01 × O5/G13 · P10 × G16 · M05 × G19 · P03 × O5 — **PD-40**.

## 4. Assets pendentes de você

- ~~Retrato do Sabu para os tutoriais~~ **RESOLVIDO (06/12/2026):** desenhos do criador recebidos e integrados (`assets/sprites/sabu_portrait_open.png` / `sabu_portrait_blink.png` — alternação com piscar no carrossel).
- *(Removidos desta lista: sprites de postura (G41), ícone da Pílula (P5), revisão da referência OoT (obsoleta — G50). Auditoria B.5.)*

## 5. Classificação dos parâmetros atuais (12/11/2026 — revisada 28/11, G61)

Os valores abaixo são **adotados como referência atual** pelo criador — não são
pendências nem "aguardando playtest obrigatório"; podem ser ajustados apenas por
decisão dele em etapas de polimento: postura de inimigo fraco 30–40 (protótipo: 40) ·
Pílula Curativa 4 cargas ~40% da vida máxima · XP de inimigo fraco 8–15 (protótipo: 10) ·
ataque carregado ~0,7 s (2× dano / 1,5× postura) · arco ~50% dano, recarga 4–6 s ·
debounce da roda ~150 ms · cooldown do parry 0,5 s do início da tentativa (Q1) ·
**custos defensivos 3/4 e janela de parry 0,30 s que sobrevive à soltura (Parte E/D22 —
viraram REFERÊNCIA ATUAL com o gate PASS INTEGRAL, PD-10, 21/11/2026; auditoria B.1)**.

## 6. Próximas entregas do criador (não é pendência a inventar)

- **Spec de lojas** (preços, estoque, integração com XP/Crunchies — incl. a loja da primeira ilha; PD-25).
- **Layout do mapa de Zephyros** (Fase 4 dos mapas — G59; hoje é placeholder PROVISÓRIO).
- **Specs de polimento do diálogo** (PD-02) e **efeitos numéricos/custos da árvore** (SKILL_TREE §8 + conflitos PD-40).
- A spec da árvore de habilidades já foi entregue (A5/D20 — 12/11). Enquanto as demais chegam,
  preservar as decisões G22–G24 e não preencher lacunas por conta própria.
