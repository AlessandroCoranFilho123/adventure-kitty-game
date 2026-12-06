# Adventure Kitty — Pendências do Criador

> **Documento:** decisões e conteúdo que dependem do criador
> **Última atualização:** 28/11/2026 (G60/G61 — reestruturado pela auditoria externa)
> **Regra:** nada daqui é implementado **como CONFIRMADO** sem resposta; **implementação provisória SINALIZADA é permitida** (prática registrada desde G36/G38 — auditoria externa 28/11, item D.3). Recomendações técnicas ficam marcadas como PROPOSED.

## 1. Linhas de diálogo (autoria do criador)

| ID | Onde | Estado | O que se precisa |
|---|---|---|---|
| DIA-01 | `data/dialogue/house_intro.tres` (10 falas Sabu/Neko) | **RESOLVIDO (15/11/2026)** | Roteiro DEFINITIVO entregue pelo criador (editado no .tres; canon registrado como N31). Fixes mecânicos aplicados sem tocar no texto criativo: escape de aspas internas (`\"`) e "pacífico" |
| DIA-02 | `data/dialogue/opening_narration.tres` (narração da abertura) | ~~**PROVISÓRIO**~~ **RESOLVIDO (17/11/2026 — N32):** versão oficial do criador em 5 blocos, aplicada e validada (cutscene 8 atos OK); refeita a cutscene em si, é pendência separada (OPENING_CUTSCENE.md §0) | — |
| DIA-03 | Baú (recompensa) | **RESOLVIDO para Kirigakure (21/11/2026 — o criador já havia enviado a definição):** o 1º reino está FECHADO com **7 baús e conteúdo definido** (G38 — Espada Comum, 5/10/15/50 Crunchies, Chave, Chave Especial; valores em GAME_BALANCE §4/§5, dados de cena em `kirigakure_environment.tscn`). Os baús dos DEMAIS reinos continuam OPEN | — |
| DIA-04 | Tutoriais (G11 — carrossel pulável) | **RESOLVIDO (15/11/2026)** | Tutorial carrossel implementado na fundação 3D (`tutorial_carousel.gd`); **textos oficiais das páginas 2–6 entregues pelo criador** (página 1 = frase oficial de G35). Referências ao mouse nas falas: gamepad fica implícito no remapeamento/controles (D6) |
| DIA-05 | Diálogos dos nove futuros sábios (N23/N28) | FUTURO | Um personagem por reino; sem nomes/definições ainda (O31) |

## DECISÕES QUE BLOQUEIAM (GERADA das linhas abertas — 28/11/2026, G61; não manter à mão — auditoria H.2)

| Bloqueia | Pendências |
|---|---|
| **Vertical Slice** | PD-15 (conta do 3º parry) · PD-16/17/18/20 (narrativa) · PD-24/25/28 (mundo/economia) · PD-40 (conflitos estruturais da árvore + teto 54) |
| **Polimento** | PD-02 (specs de polimento do diálogo virão) · PD-31 (retrato à mão) · PD-34 (IMPLEMENTAÇÃO do nado + gate do baú — critério PROPOSTO aguardando o criador) · PD-36 (locação das casas) |
| **Combate** | nenhum bloqueio de decisão — gate PASS INTEGRAL (PD-15 é critério de canon, não de gate) |
| **Mapas** | Fase 4 (Zephyros) bloqueada no LAYOUT do criador (G59) |

## 2. Decisões abertas

| ID | Assunto | Pergunta | Recomendação técnica |
|---|---|---|---|
| PD-01 | Yarn Spinner |  **BLOCKED (11/11/2026)** — a versão GDScript não tem repositório/licença localizáveis (404); a versão C# (MIT) exige build .NET (incompatível com GDScript-only). **Gatilhos de reavaliação (merge da PD-01 (gatilhos, merge G61) — auditoria B.7):** (a) runtime GDScript publicado com licença/fonte; (b) ramificação virar necessidade narrativa definida (hoje as necessidades definidas são lineares). Tabela comparativa em TECHNICAL_DESIGN §Diálogos  | — |
| PD-02 | Diálogo visual |  ~~Aprovar a composição final?~~ **RESPONDIDA (21/11/2026): NÃO aprovado ainda, mas mantido como está** — **G50 (22/11/2026) implementou o diálogo como réplica do `dialogue.html`**; o criador enviará specs de polimento quando trabalhar o design  | Ajustes finos quando as specs chegarem |
| PD-03 | Recompensa do baú |  ~~Que item/conteúdo os baús concedem?~~ **Kirigakure FECHADO (DIA-03/G38 — 7 baús)**; a pendência vale APENAS para os baús dos DEMAIS reinos  | Placeholder até decisão |
| PD-12 | Assets (Q22) | **Proveniência dos sprites antigos de UI AINDA EM USO** (MenuButton, Container1, Selected, MenuButton2) — confirmar autoria própria vs. pack de terceiros. RoundMenuButton/Map/Setting menu/Kibble **REMOVIDOS 18/11 (varredura de órfãos)** — a questão destes encerra-se pela remoção; Hotbar.png permanece como FONTE do derivado `hotbar_slot.png`. **DECIDIDO (05/12/2026 — checklist 6.10): SUBSTITUIR** os remanescentes em uso (`MenuButton.png`, `Container1.png` + derivados; `Selected`/`Hotbar`/`MenuButton2` já removidos) com IA + assets do criador | Registro em ASSET_REGISTRY §2.0.1; substituição pendente |
| PD-13 | Assets | **Proveniência original dos 3 MP3s de eventos** (`game_start.mp3`, `game_over.mp3`, `chest_open.mp3` — fornecidos pelo criador; backup original não permanece no disco) | Registro completo em ASSET_REGISTRY §2.1.1; não redistribuir até esclarecer |
| PD-15 | Combate (C-25) | Q4 afirma "parry perfeito de 20 quebra postura de 40 em 2 acertos"; com os valores atuais do protótipo (recuperação do inimigo 12/s após 0,8 s; ciclo de ataque ≈1,5 s entre impactos), a quebra ocorre no **3º** parry perfeito consecutivo — ver conta em GAME_BALANCE §8. Confirmar o critério do criador (a recuperação entre golpes conta?) | Estimativa registrada; Q4 não alterado (a recuperação entre golpes conta?) |
| PD-16 | Narrativa | Os sachês que Neko carrega **somem ou não** quando Sabu morre? (o parêntese de N18/NARRATIVE 3.10 "os 7 que ele carrega não teleportam antes do desejo ser recusado" × a linha de transferência Q14/NARRATIVE — a cena da morte de Sabu deve MOSTRAR os sachês de Neko sumindo) | Contradição interna registrada; não resolvida aqui |
| PD-17 | Narrativa | Por que Sabu não devolve Neko com **um portal** (motivo que torna a jornada necessária)? | N20 cobre a busca pelos sachês; o transporte de volta não foi endereçado |
| PD-18 | Narrativa | Ryco **se inclui em "humanidade"** (os povos sencientes — Q15)? | Definição de Q15 cobre "humanidade"; se Ryco conta para o próprio desejo não foi dito |
| PD-20 | Narrativa | **Quando** Neko recebe o sachê de Sabu; **em quais reinos** moram os nove sábios; posição/poder de cada um (O31) | Não inventar; só Ourobor (espadachim) tem vínculo definido |
| PD-22 | Combate |  ~~Critérios finais do playtest do gate~~ **RESOLVIDO (21/11/2026): gate PASS INTEGRAL** — os valores canonizados e o resto (parry perfeito 20 / meta de parries) vivem na **PD-15**  | COMBAT_GATE.md fechado |
| PD-23 | Terminologia | **"Chefe opcional" × miniboss**: os dois termos estão em uso no mesmo sentido (G6/G13 × BOSSES §4.3/GDD 8.3) — unificar ou manter ambos? (pendência P-11 da auditoria) | Nota registrada em docs/CHARACTERS.md §8.3 (glossário — Fusão 5a); não unificar sem decisão |
| PD-24 | Mundo | **Quantidade de chefes de reino**: Q18/G6 declara "8–10 chefes de reino"; o "8" da matriz (docs/KINGDOMS.md §8.3 — ex-CAMPAIGN_BEATS) é DERIVADO (reinos 1–8) — confirmar a contagem explícita | Marcar como DERIVADO; não confirmado |
| PD-25 | Economia | **O que as lojas vendem** (catálogo além de itens/equipamentos/mapas) — aguarda a spec de lojas do criador | Melhorias de vida NÃO são produto de loja (G13); spec pendente (PENDING §6) |
| PD-26 | Exploração |  ~~Ferramentas de exploração existem ou não além do arco~~ **PARCIALMENTE RESPONDIDA (G60, 28/11/2026): o GANCHO é a 2ª ferramenta de exploração** (obrigatória para a campanha e 100% dos reinos 4–10); outras ferramentas permanecem OPEN  | Lista permanece em construção; não inventar |
| PD-28 | Combate (C-17*) | G13/GDD 6.1: "15 corações ao chegar ao 5º reino" — confirmar a leitura: **ao concluir o 5º** (5 iniciais + reinos 1–5 × 2 = 15) ou **ao chegar nele** (reinos 1–4 × 2 = 8 → 13 corações) | Ambas as leituras plausíveis; aguarda critério do criador |
| PD-29 | Escopo (D15) | **O que D15 muda além do já descrito**: existência do site (WS-000), validação de hardware (R8), redistribuição de assets de proveniência desconhecida (PD-12/13/14) | D15/D19 definidos; aberturas acima aguardam o criador |
| PD-30 | Assets | ~~Proveniência original dos assets de proveniência desconhecida~~ **RESOLVIDA (05/12/2026 — substituição; corrigida em 06/12/2026):** os **17 assets classe C** foram substituídos por IA/procedurais (`ASSET_REGISTRY` §2.0.4). O 18º arquivo do lote, **`main_screen.png`, NÃO era classe C** — é a imagem **OFICIAL** do criador (`MainScreen.png`, G40/G62) e foi restaurada em 06/12/2026. A lista antiga (28/11/2026) permanece como histórico no registro | `ASSET_REGISTRY` §2.0.4; G62 |
| PD-31 | Assets |  **AGUARDANDO O CRIADOR (21/11/2026): ele está criando desenhos à mão do Sabu e enviará quando prontos** (o riscado anterior era enganoso — não está resolvido; auditoria A.5). **Reforço (05/12/2026 — checklist 6.10): o retrato original (`sabu_portrait.png`, PD-31) foi substituído** por um retrato IA CC0; **06/12/2026:** o placeholder atual foi refinado por script (manto roxo, rosto legível, sem selo) e permanece público até o desenho do criador. **Prazo (05/12/2026): bem depois** | Placeholder CC0 permanece até lá |
| PD-33 | Combate (G38) |  ~~Ataques próprios do miniboss~~ **RESOLVIDO (21/11/2026): "simplesmente buffado, na área inicial é ok"** — **RECONCILIAÇÃO (G61): Kirigakure é EXCEÇÃO formal à Q18** (miniboss com 2–3 ataques próprios); a definição Q18 vale para os reinos futuros  | — |
| PD-34 | Mundo (G38) |  ~~Água do parkour~~ **RESOLVIDO (21/11/2026): a água NÃO dá dano — Neko nada** (nadar = G32, implementação futura); o **baú da água só ativa se Neko for PULANDO nas pedras** — **critério técnico PROPOSTO (G61, aguardando o criador): o gate considera Neko APOIADA em pedra (`is_on_floor` sobre collider de pedra) e NUNCA com os pés na água no momento do toque; sem contagem de pedras (estado binário por toque)**  | Implementar nado + gate do baú no polimento do 1º reino |
| PD-36 | Assets (G38/A-08) |  **Locação das 10 casas de Kirigakure** — posições/rotações PROVISÓRIAS, espalhadas pelo mapa desde 21/11 (commit `68500c4`; antes "ao longo da trilha"); o mapa definitivo é do criador  | Casas: 4 worker + 3 shop + 3 grande; re-ajustar quando o level design avançar |
| PD-40 | Árvore de habilidades | **Conflitos estruturais da spec da G51 + teto de nível** (SKILL_TREE §8): P01 × O5/G13 (postura máxima fixa em 60) · P10 × G16 (recuperação pós-derrota já existe) · M05 × G19 (esquiva já em 8 direções) · P03 × O5 (custo de bloqueio × habilidade) · teto de nível 54 é DERIVADO — confirmar | Sem os conflitos resolvidos a árvore não é implementável — bloqueia a Vertical Slice tanto quanto os efeitos numéricos (lacuna registrada pela auditoria G.1) |
| PD-41 | Código (N34) | ~~Licença do código~~ **RESOLVIDA (05/12/2026): MIT** — texto criado em `LICENSE` na raiz (copyright Alessandro Coran Filho) | LICENSE |
| PD-42 | Assets (N34) | ~~Licença dos assets~~ **RESOLVIDA (05/12/2026): CC0** para os assets de autoria do criador — nota registrada em `LICENSE` (nota de assets) e ASSET_REGISTRY §2.0.2 | LICENSE + ASSET_REGISTRY §2.0.2 |
| PD-43 | Site/repositório (N34) | **Hospedagem/domínio do site oficial** — site já hospedado na Vercel; repositório GitHub público (https://github.com/AlessandroCoranFilho123/Adventure_Kitty_Game) já existente e público | Confirmação de URLs e serviços |
| PD-44 | Modelo comercial (N34) | **Preço/modelo** — jogo será **gratuito** (sem venda, sem preço, sem microtransações) | Registro em THIRD_PARTY_LICENSES.md e ASSET_REGISTRY.md |
| PD-45 | Publicação (N34) | **Data/gatilho de publicação do repo e site** — ambos já existem e são públicos | Nenhuma ação pendente |
| PD-46 | Idiomas (N34 / D16) | **Idiomas** — D16 "só pt-BR" continua válido até o criador mudar | Nenhuma ação pendente |
| PD-47 | Assets de proveniência desconhecida (N34 / PD-12/13/14/30) | **Plano de substituição dos assets de proveniência desconhecida** — manter músicas e áudios por enquanto; assets de sprites e outros podem ser removidos/substituídos com auxílio de IA (pasta assets/sprites em revisão) | Substituição progressiva dos assets não-esclarecidos |
| PD-48 | Histórico Git (N34) | **Tratamento do histórico Git** — manter histórico atual (repositório já público) | Nenhuma ação pendente |
| PD-49 | Cura/lojas (N35) | ~~Interação entre as "4 cargas fixas" da Pílula (Q5/G18) e as melhorias de cura vendáveis~~ **RESOLVIDA (05/12/2026 — N36):** a Pílula **inicia com 4 cargas (base) e sobe via melhorias compráveis** (estilo semente de cabaça); custo/teto/disponibilidade = OPEN (GAME_BALANCE/lojas) | N36 (DECISIONS §2.11); emenda registrada em GDD §6.2 |
| PD-50 | UI (G50) | `scripts/ui3d/main_menu.gd:17` aponta `HOVER_SFX` para `res://assets/audio/sfx/ui/ui_hover.mp3`, mas o arquivo existente é `ui_hover.wav` — o hover do menu loga `ERROR: Resource file not found` a cada montagem do menu (pré-existente, encontrado na validação da Fase 1 da cutscene em 06/12/2026). Aprovar a correção de 1 linha (`.mp3` → `.wav`, igual a `ui_theme.gd:212`)? | Correção fora do escopo da branch da cutscene; não aplicada |

## 3. Árvore de habilidades (spec recebida — A5/D20; itens abertos da própria spec)

Especificação recebida (12/11) e documentada em `docs/SKILL_TREE_DESIGN.md`. Pendências
que a própria spec marca como abertas — não preencher por conta própria (agora com ID:
**PD-40**):

- **Teto de nível 54** é derivado (pontos necessários + 1) — **a confirmar pelo criador** (SKILL_TREE §3).
- **Pré-requisitos/ordem interna** das 30 habilidades: OPEN (SKILL_TREE §7).
- **Efeitos numéricos** de cada habilidade: OPEN (SKILL_TREE §8).
- **Conflitos estruturais a resolver** (SKILL_TREE §8): P01 × O5/G13 · P10 × G16 · M05 × G19 · P03 × O5 — **PD-40**.

## 4. Assets pendentes de você

- **Retrato do Sabu para os tutoriais** (PD-31): o carrossel usa placeholder recuperado do sheet da era 2D (`assets/sprites/sabu_portrait.png`); arte própria do criador substitui.
- Desenhos à mão do Sabu em geral (PD-31).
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

## 7. Resolvidas (arquivo — movidas de §2 pela auditoria externa, G61/H.1)

| ID | Assunto | Estado | Observação |
|---|---|---|---|
| PD-04 | Sprites de postura |  ~~Sprites de postura~~ **RESOLVIDA (G41 — barras implementadas; sprites gerados pelo agente)** — a escolha da VARIANTE A de Neko é outro assunto (G42/P14)  | — |
| PD-06 | Minimapa |  ~~Marcadores do jogador/objetivos sobre o pergaminho~~ **RESOLVIDO/SUPERSEDED (G59, 28/11/2026):** o mapa é a aba Mapa do inventário — marcadores de baú/miniboss SEMPRE visíveis desde a posse do mapa do reino, check ao lado quando concluídos, marcador de Neko (posição/orientação reais) e pontos de descanso descobertos  | Fazer no polimento final |
| PD-07 | Combate | Cooldown do parry: **valor de 0,5 s adotado (Q1, do início da tentativa); playtest só para AJUSTE** (critérios em GAME_BALANCE §4) — não reabre a decisão | Ajuste fino por playtest |
| PD-10 | Combate | ~~Re-playtest do gate~~ **RESOLVIDO (21/11/2026): "pd10 certo"** — todos os casos manuais validados pelo criador (telegraph ✓, distinguibilidade ✓ — "distinção de sons ok", feedback ✓); **COMBAT_GATE → PASS integral**; os valores da Parte E (custos 3/4, janela 0,30 s) deixam de ser provisórios | — |
| PD-11 | Mundo (D21) |  ~~Qual equipamento o chefe de Zuleida protege?~~ **RESOLVIDO (28/11/2026 — G60): o GANCHO** — ferramenta de exploração exclusiva (puxa Neko até pontos de ancoragem; 0 dano; não afeta inimigos; só no chão; obtido do chefe de Zuleida, reino 4; sem melhorias; necessário para a campanha e 100% de exploração). Spec completa em DECISIONS G60/ITEMS.md  | Não inventado; aguarda definição |
| PD-14 | Assets | ~~Origem/licença do Medieval Village MegaKit~~ **RESOLVIDO (18/11/2026): o kit foi REMOVIDO do repositório na varredura de órfãos** (nenhum módulo em uso; 374 arquivos). Se re-integrar um dia: re-download + verificação de licença ANTES | — |
| PD-19 | Narrativa | ~~Premissa tarde × CENAS 7/8 noite~~ **RESOLVIDO (21/11/2026): NOITE** — a cutscene (que será refeita do zero, N32) se passa à noite; a premissa do quintal ajusta-se no refazimento | — |
| PD-21 | Controles | ~~Teclas de cura, arco e troca de equipamento~~ **RESOLVIDO (21/11/2026, G46):** cura = **R** (CONFIRMED); arco e troca de equipamento continuam SEM default, mas o **REMAPEAMENTO EM JOGO (G46)** permite atribuir as teclas que quiser em Configurações → Controle — a decisão deixa de bloquear | — |
| PD-27 | Mundo/UI |  ~~Minimapa × mapa comprado~~ **RESOLVIDO/SUPERSEDED (G59, 28/11/2026):** o minimapa foi REMOVIDO (G47); o mapa vive na aba Mapa do inventário — reinos COMPRADOS (G28; Kirigakure único liberado), névoa nos sem mapa, C alterna reino ↔ Zephyros; o conteúdo do hub segue OPEN (esta pendência conserva apenas esta parte)  | Existência dos dois níveis de mapa registrada; detalhes OPEN |
| PD-32 | Mundo (G36) | ~~Fast travel ausente no menu do banco~~ **RESOLVIDO (16/11/2026):** opção "Viajar" implementada (reinos à esquerda, pontos à direita — ref. Sekiro; só desbloqueados, ponto atual bloqueado; viagem levanta Neko no destino). Pontos futuros entram no registro REST_POINTS (rest_menu.gd) conforme os bancos forem criados | Novos bancos = novas entradas + desbloqueio pela primeira interação |
| PD-35 | Itens (G38) | ~~A Chave é consumida ao abrir a porta 2?~~ **RESOLVIDO (21/11/2026): SIM — a chave É CONSUMIDA** (implementado em sanctuary.gd + check de regressão na suíte de aceitação) | — |
| PD-37 | Áudio (G40) | ~~Volume/fade do menu~~ **RESOLVIDO (21/11/2026): testado e aprovado pelo criador** | — |
| PD-38 | Visual (G39) | ~~Tuning do outline/toon~~ **RESOLVIDO (21/11/2026): testado e aprovado pelo criador** | — |
| PD-39 | Áudio (D17) | ~~Vocais de chefes?~~ **RESOLVIDO (21/11/2026): NÃO — 'por enquanto não quero nada'** (D17 reforçado; se ao FINAL do projeto o criador quiser vocais SFX, reabre) | — |
| PR19 | Ferramenta de modelagem 3D | ~~Escolher e documentar a ferramenta~~ **RESOLVIDA (Q23 — Blender CONFIRMADO; Blockbench adotado como complemento; pipeline documentado em `asset_production/ASSET_PIPELINE.md`; Fase 4 concluída)** | ~~BLOQUEAVA a Vertical Slice~~ — desbloqueado |

**Resolvidos recentemente:** PD-05 (Q13 — Kirigakure e Zuleida sem sachê) · PD-08 (packs 3D CC0 re-baixados e integrados 12/11; licenças preservadas) · PD-09 (D21 — Ignis protege a habilidade, Zuleida o equipamento; o item específico virou PD-11 → **resolvido em G60, 28/11**). *(Linha mantida com o padrão que o registro estruturado parseia — reestruturação G61.)*
