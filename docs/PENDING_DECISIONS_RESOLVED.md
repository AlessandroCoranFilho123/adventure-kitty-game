# Adventure Kitty — Pendências RESOLVIDAS (arquivo)

> Arquivo de histórico. As linhas abaixo registram decisões e conteúdo **encerrados**, movidos de `PENDING_DECISIONS.md` em **06/12/2026** (ordem do criador: o arquivo principal deve conter só o que falta ou não foi totalmente resolvido).
>
> Os IDs são preservados e nunca reutilizados. O conteúdo das linhas é o original (com adendos de fechamento quando a resolução veio depois da anotação). Novas resoluções são anotadas em `PENDING_DECISIONS.md` e movidas para cá.

## A. Encerradas em 06/12/2026 (limpeza de leitura)

| ID | Assunto | Pergunta | Recomendação técnica |
|---|---|---|---|
| PD-22 | Combate |  ~~Critérios finais do playtest do gate~~ **RESOLVIDO (21/11/2026): gate PASS INTEGRAL** — os valores canonizados e o resto (parry perfeito 20 / meta de parries) vivem na **PD-15**  | COMBAT_GATE.md fechado |
| PD-30 | Assets | ~~Proveniência original dos assets de proveniência desconhecida~~ **RESOLVIDA (05/12/2026 — substituição; corrigida em 06/12/2026):** os **17 assets classe C** foram substituídos por IA/procedurais (`ASSET_REGISTRY` §2.0.4). O 18º arquivo do lote, **`main_screen.png`, NÃO era classe C** — é a imagem **OFICIAL** do criador (`MainScreen.png`, G40/G62) e foi restaurada em 06/12/2026. A lista antiga (28/11/2026) permanece como histórico no registro | `ASSET_REGISTRY` §2.0.4; G62 |
| PD-31 | Assets | **RESOLVIDA (06/12/2026)** — **AGUARDAVA O CRIADOR (21/11/2026):** ele estava criando desenhos à mão do Sabu (o riscado anterior era enganoso). **Reforço (05/12/2026):** o retrato original (`sabu_portrait.png`, PD-31) foi substituído por um retrato IA CC0; **06/12/2026:** desenhos ENTREGUES — 2 quadros (olhos abertos/fechados), integrados ao tutorial (alternação com piscar) | Placeholder CC0 usado até a entrega |
| PD-33 | Combate (G38) |  ~~Ataques próprios do miniboss~~ **RESOLVIDO (21/11/2026): "simplesmente buffado, na área inicial é ok"** — **RECONCILIAÇÃO (G61): Kirigakure é EXCEÇÃO formal à Q18** (miniboss com 2–3 ataques próprios); a definição Q18 vale para os reinos futuros  | — |
| PD-41 | Código (N34) | ~~Licença do código~~ **RESOLVIDA (05/12/2026): MIT** — texto criado em `LICENSE` na raiz (copyright Alessandro Coran Filho) | LICENSE |
| PD-42 | Assets (N34) | ~~Licença dos assets~~ **RESOLVIDA (05/12/2026): CC0** para os assets de autoria do criador — nota registrada em `LICENSE` (nota de assets) e ASSET_REGISTRY §2.0.2 | LICENSE + ASSET_REGISTRY §2.0.2 |
| PD-43 | Site/repositório (N34) | **RESOLVIDA (05/12/2026 — N34):** site hospedado na Vercel; repositório GitHub público (Adventure_Kitty_Game) — ambos já existentes | Nenhuma ação pendente |
| PD-44 | Modelo comercial (N34) | **RESOLVIDA (05/12/2026 — N34):** o jogo será **gratuito** (sem venda, sem preço, sem microtransações) | Registro em THIRD_PARTY_LICENSES.md e ASSET_REGISTRY.md |
| PD-45 | Publicação (N34) | **RESOLVIDA (05/12/2026 — N34):** data/gatilho — ambos já existem e são públicos | Nenhuma ação pendente |
| PD-46 | Idiomas (N34 / D16) | **RESOLVIDA (05/12/2026 — N34/D16):** só pt-BR até o criador mudar | Nenhuma ação pendente |
| PD-48 | Histórico Git (N34) | **RESOLVIDA (05/12/2026 — N34):** manter histórico atual (repositório já público) | Nenhuma ação pendente |
| PD-49 | Cura/lojas (N35) | ~~Interação entre as "4 cargas fixas" da Pílula (Q5/G18) e as melhorias de cura vendáveis~~ **RESOLVIDA (05/12/2026 — N36):** a Pílula **inicia com 4 cargas (base) e sobe via melhorias compráveis** (estilo semente de cabaça); custo/teto/disponibilidade = OPEN (GAME_BALANCE/lojas) | N36 (DECISIONS §2.11); emenda registrada em GDD §6.2 |
| PD-50 | UI (G50) | **RESOLVIDA (06/12/2026)** — `scripts/ui3d/main_menu.gd:17` apontava `HOVER_SFX` para `ui_hover.mp3` inexistente (o arquivo era `.wav`); o hover logava `ERROR: Resource file not found` a cada montagem do menu. **Desfecho:** o criador converteu para MP3 (1,56 KB); `.wav` removido; `ui_hover.mp3` registrado em ASSET_REGISTRY; `ui_theme.gd` atualizado; sem mais erro no menu | Correção fora do escopo da branch da cutscene; aplicada em 06/12/2026 |
| PD-01 | Yarn Spinner | **DESCARTADA (07/12/2026):** não existe necessidade funcional de diálogos ramificados; a integração disponível não atende à arquitetura GDScript-only (versão GDScript sem repositório/licença localizáveis; versão C# exige build .NET). Registrada como descartada — não será reavaliada salvo nova necessidade narrativa. | — |
| PD-02 | Diálogo visual | **RESOLVIDA (07/12/2026):** design atual aprovado pelo criador — diálogo como réplica do `dialogue.html` (G50, 22/11/2026); specs de polimento a serem entregues pelo criador quando trabalhar o design, sem bloquear a implementação atual. | Ajustes finos quando as specs chegarem |
| PD-51 | Assets — HUD | **RESOLVIDA (07/12/2026):** ícone de Crunchies substituído por `currency_crunchie_bite.png` (512×512, do criador, em `assets/temp/` → `assets/sprites/ui_crunchies_icon.png`); ícone da Pílula Curativa substituído por `item_healing_potion.png` (512×512, do criador, em `assets/temp/` → `assets/ui/hud/pill_placeholder.png`); fundo do contador já removido da HUD | Concluído — ícones do criador integrados |
| PD-52 | UI — HUD | **RESOLVIDA (07/12/2026):** hotbar secundária (arco) removida da tela por enquanto — Neko ainda não recebeu arco, não faz sentido exibir (PD-52 do criador, 07/12/2026). Código da moldura mantido como placeholder; sprites `ui_hotbar_secondary.png` e `item_bow.png` excluídos do repositório. | Concluído — secundária fora da tela |

## B. Linhas de diálogo resolvidas (movidas de §1)

| ID | Onde | Estado | O que se precisa |
|---|---|---|---|
| DIA-01 | `data/dialogue/house_intro.tres` (10 falas Sabu/Neko) | **RESOLVIDO (15/11/2026)** | Roteiro DEFINITIVO entregue pelo criador (editado no .tres; canon registrado como N31). Fixes mecânicos aplicados sem tocar no texto criativo: escape de aspas internas (`\"`) e "pacífico" |
| DIA-02 | `data/dialogue/opening_narration.tres` (narração da abertura) | ~~**PROVISÓRIO**~~ **RESOLVIDO (17/11/2026 — N32):** versão oficial do criador em 5 blocos, aplicada e validada (cutscene 8 atos OK); refeita a cutscene em si, é pendência separada (OPENING_CUTSCENE.md §0) | — |
| DIA-03 | Baú (recompensa) | **RESOLVIDO para Kirigakure (21/11/2026 — o criador já havia enviado a definição):** o 1º reino está FECHADO com **7 baús e conteúdo definido** (G38 — Espada Comum, 5/10/15/50 Crunchies, Chave, Chave Especial; valores em GAME_BALANCE §4/§5, dados de cena em `kirigakure_environment.tscn`). Os baús dos DEMAIS reinos continuam OPEN | — |
| DIA-04 | Tutoriais (G11 — carrossel pulável) | **RESOLVIDO (15/11/2026)** | Tutorial carrossel implementado na fundação 3D (`tutorial_carousel.gd`); **textos oficiais das páginas 2–6 entregues pelo criador** (página 1 = frase oficial de G35). Referências ao mouse nas falas: gamepad fica implícito no remapeamento/controles (D6) |



## A2. Encerradas em 06/12/2026 (lote do criador — combate e narrativa)

| ID | Assunto | Pergunta | Desfecho |
|---|---|---|---|
| PD-15 | Combate (C-25) | **RESOLVIDA (06/12/2026 — G64).** Q4 afirma "parry perfeito de 20 quebra postura de 40 em 2 acertos"; com os valores atuais do protótipo (recuperação do inimigo 12/s após 0,8 s; ciclo de ataque ≈1,5 s entre impactos), a quebra ocorre no **3º** parry perfeito consecutivo — ver conta em GAME_BALANCE §8. Confirmar o critério do criador (a recuperação entre golpes conta?) | Estimativa registrada; Q4 não alterado (a recuperação entre golpes conta?) — **RESOLVIDA (06/12/2026 — G64):** atraso de recuperação de postura 0,8 → **1,6 s** (taxa 12/s mantida); Q4 preservado — quebra no **2º parry perfeito** consecutivo; replay `quebra_postura_2_parrys.json` regravado e verde. Nota: o atraso vale para jogador e inimigo (constante única). |
| PD-16 | Narrativa | **RESOLVIDA (06/12/2026 — N38).** Os sachês que Neko carrega **somem ou não** quando Sabu morre? (o parêntese de N18/NARRATIVE 3.10 "os 7 que ele carrega não teleportam antes do desejo ser recusado" × a linha de transferência Q14/NARRATIVE — a cena da morte de Sabu deve MOSTRAR os sachês de Neko sumindo) | Contradição interna registrada; não resolvida aqui — **RESOLVIDA (06/12/2026 — N38):** os sachês **não desaparecem** na morte de Sabu; Neko continua carregando-os; a cena da morte não mostra sachês sumindo; sem transferência/sumiço nesse acontecimento. Preserva N18/NARRATIVE 3.10; supersede a cláusula de Q14 (sumindo na morte). |
| PD-17 | Narrativa | **RESOLVIDA (06/12/2026 — N39).** Por que Sabu não devolve Neko com **um portal** (motivo que torna a jornada necessária)? | N20 cobre a busca pelos sachês; o transporte de volta não foi endereçado — **RESOLVIDA (06/12/2026 — N39):** voltar a Sorypez não resolveria a ameaça de Ryco nem o destino dos sachês — por isso a jornada; não é impossibilidade de portal; o custo de vitalidade dos portais permanece regra independente; nunca afirmar que Sabu é incapaz de devolver Neko. |
| PD-18 | Narrativa | **RESOLVIDA (06/12/2026 — N40).** Ryco **se inclui em "humanidade"** (os povos sencientes — Q15)? | Definição de Q15 cobre "humanidade"; se Ryco conta para o próprio desejo não foi dito — **RESOLVIDA (06/12/2026 — N40):** Ryco pertence à humanidade (indivíduo senciente de Zephyros, Q15 mantida), mas **exclui a si mesmo do alvo do próprio desejo** — não destrói a própria existência; o desejo é a interpretação dele sobre quem merece ser destruído. Q15 não muda. |


## C. Arquivo anterior (§7 de `PENDING_DECISIONS.md` — auditoria G61, 28/11/2026)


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
