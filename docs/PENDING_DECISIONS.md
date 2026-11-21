# Adventure Kitty — Pendências do Criador

> **Documento:** decisões e conteúdo que dependem do criador
> **Última atualização:** 15/11/2026
> **Regra:** nada daqui é implementado sem resposta; recomendações técnicas ficam marcadas como PROPOSED.

## 1. Linhas de diálogo (autoria do criador)

| ID | Onde | Estado | O que se precisa |
|---

## DECISÕES QUE BLOQUEIAM (consolidação — GLM SESSÃO A, 21/11/2026)

| Bloqueia | Pendências |
|---|---|
| **Vertical Slice** | PD-10 (re-playtest do gate — PARCIAL: sons ✓) · PD-11 (equipamento de Zuleida) · PD-15–PD-29 · SKILL_TREE_DESIGN §8 (efeitos numéricos) |
| **Combate** | PD-22 (valores pós-Parte E) |
| **Narrativa** | PD-16/17/18/20 (sachês/portais/humanidade) |
| **Polimento** | PD-02 (spec de diálogo virá) · PD-06 (minimapa) · PD-31 (retrato) · PD-34 (nado + gate do baú) · PD-35 (chave consumida?) · PD-36/37/38 (locação/volume/toon) |

---
 | `data/dialogue/house_intro.tres` (10 falas Sabu/Neko) | **RESOLVIDO (15/11/2026)** | Roteiro DEFINITIVO entregue pelo criador (editado no .tres; canon registrado como N31). Fixes mecânicos aplicados sem tocar no texto criativo: escape de aspas internas (`\"`) e "pacífico" |
| DIA-02 | `data/dialogue/opening_narration.tres` (narração da abertura) | ~~**PROVISÓRIO**~~ **RESOLVIDO (17/11/2026 — N32):** versão oficial do criador em 5 blocos, aplicada e validada (cutscene 8 atos OK); refeita a cutscene em si, é pendência separada (OPENING_CUTSCENE.md §0) | —
| DIA-03 | Baú (recompensa) | **PARCIALMENTE RESOLVIDO (15/11/2026)** | O baú da mata de Kirigakure guarda a **Espada Comum** (`weapon_common_sword` — G35); demais baús do jogo continuam sem conteúdo definido (OPEN) |
| DIA-04 | Tutoriais (G11 — carrossel pulável) | **RESOLVIDO (15/11/2026)** | Tutorial carrossel implementado na fundação 3D (`tutorial_carousel.gd`); **textos oficiais das páginas 2–6 entregues pelo criador** (página 1 = frase oficial de G35). Referências ao mouse nas falas: gamepad fica implícito no remapeamento/controles (D6) |
| DIA-05 | Diálogos dos nove futuros sábios (N23/N28) | FUTURO | Um personagem por reino; sem nomes/definições ainda (O31) |

## 2. Decisões abertas

| ID | Assunto | Pergunta | Recomendação técnica |
|---|---|---|---|
| PD-01 | Yarn Spinner | **BLOCKED (11/11/2026)** — protótipo não realizável: a versão GDScript (a compatível) não tem repositório localizável nem licença declarada (página de instalação 404); a versão C# é MIT verificada, mas exige o build .NET da Godot (incompatível com nosso projeto GDScript-only). Tabela comparativa em TECHNICAL_DESIGN §Diálogos. **Reavaliar** quando a versão GDScript publicar fonte/licença — ou se ramificação virar necessidade narrativa definida antes disso | — |
| PD-01a | Yarn Spinner | Gatilhos de reavaliação: (a) runtime GDScript publicado com licença e fonte; (b) necessidade definida de ramificação/variáveis nos diálogos (hoje as necessidades definidas — casa, narração — são lineares) | Reavaliar PR20 |
| PD-02 | Diálogo visual | ~~Aprovar a composição final?~~ **RESPONDA (21/11/2026): NÃO aprovado ainda, mas mantido como está** — o criador trabalhará o design e enviará specs de polimento (como fez com o index.html do menu) | Ajustes finos quando as specs chegarem |
| PD-03 | Recompensa do baú | Que item/conteúdo os baús concedem? | Placeholder até decisão |
| PD-04 | Sprites de postura | ~~Criar ui_posture_* no mesmo estilo dos corações~~ **RESOLVIDO (21/11/2026 — G41):** o criador enviou a spec visual completa (via assistente de design + 3 referências) e AUTORIZOU o agente a criar as barras (antes reservado) — implementação em curso; erros finos corrigidos pelo criador depois | — |
| PD-06 | Minimapa | Marcadores do jogador/objetivos sobre o pergaminho: estilo e dados? **RESPONDA (21/11/2026): adiado — etapa de polimento final** | Fazer no polimento final |
| PD-07 | Combate | Cooldown do parry: **valor de 0,5 s adotado (Q1, do início da tentativa); playtest só para AJUSTE** (critérios em GAME_BALANCE §4) — não reabre a decisão | Ajuste fino por playtest |
| PD-10 | Combate | ~~Re-playtest dos casos 6/11~~ **PARCIALMENTE RESPONDIDO (21/11/2026): "distinção de sons ok"** (caso de distinguibilidade parry×perfeito ✓); os demais critérios do gate (telegraph legível, suficiência de feedback) continuam aguardando o re-playtest completo | Gate segue PASS CONDICIONAL |
| PD-11 | Mundo (D21) | Qual **equipamento** o chefe de Zuleida protege (Q13/D21 — a habilidade é de Ignis) | Não inventado; aguarda definição |
| PD-12 | Assets (Q22) | **Proveniência dos sprites antigos de UI AINDA EM USO** (MenuButton, Container1, Selected, MenuButton2) — confirmar autoria própria vs. pack de terceiros. RoundMenuButton/Map/Setting menu/Kibble **REMOVIDOS 18/11 (varredura de órfãos)** — a questão destes encerra-se pela remoção; Hotbar.png permanece como FONTE do derivado `hotbar_slot.png` | Os 8 sprites de gameplay + `ui_map_locked` têm autoria CONFIRMADA (§2.0.2); os remanescentes NÃO redistribuir até esclarecer |
| PD-13 | Assets | **Proveniência original dos 3 MP3s de eventos** (`game_start.mp3`, `game_over.mp3`, `chest_open.mp3` — fornecidos pelo criador; backup original não permanece no disco) | Registro completo em ASSET_REGISTRY §2.1.1; não redistribuir até esclarecer |
| PD-14 | Assets | ~~Origem/licença do Medieval Village MegaKit~~ **RESOLVIDO (18/11/2026): o kit foi REMOVIDO do repositório na varredura de órfãos** (nenhum módulo em uso; 374 arquivos). Se re-integrar um dia: re-download + verificação de licença ANTES | — |
| PD-30 | Assets | **Proveniência original dos assets entregues em 14–16/11** — status 16/11 (fim do dia): pacote de mobília **RESOLVIDO** (Fantasy Props MegaKit Standard, @Quaternius, CC0 comprovado pela licença preservada) · kit Pixel Fantasy **RESOLVIDO** (CC0 próprio) · **AINDA DESCONHECIDOS:** `ui_dialog_background`, `grass_kirigakure_ground`, `sabu_house_floor.jpg`, `kirigakure_theme.mp3 e o NOVO main_menu_theme.mp3 (18/11 — o anterior foi removido)`, `kirigakure_theme.mp3`, `treasure_chest.glb` (material declara "Royalty Free"), log/stump de carvalho (materiais "FGA"), `main_screen.png` (fundo oficial do menu), `ui_hover.mp3` (som de hover) — autoria própria vs. pack de terceiros? | Registro completo em ASSET_REGISTRY §2.0.3; não redistribuir (site/galeria) os não-esclarecidos |
| PD-31 | Assets | ~~Retrato do Sabu para os pop-ups~~ **AGUARDANDO O CRIADOR (21/11/2026): ele está criando desenhos à mão e enviará quando prontos** | Placeholder permanece até lá |
| PD-32 | Mundo (G36) | ~~Fast travel ausente no menu do banco~~ **RESOLVIDO (16/11/2026):** opção "Viajar" implementada (reinos à esquerda, pontos à direita — ref. Sekiro; só desbloqueados, ponto atual bloqueado; viagem levanta Neko no destino). Pontos futuros entram no registro REST_POINTS (rest_menu.gd) conforme os bancos forem criados | Novos bancos = novas entradas + desbloqueio pela primeira interação |
| PD-33 | Combate (G38) | ~~Ataques próprios do miniboss~~ **RESOLVIDO (21/11/2026): "simplesmente buffado, na área inicial é ok"** — o miniboss permanece um inimigo comum reforçado (stats PROVISÓRIOS PR10); ataques próprios só em reinos futuros, se o criador quiser | — |
| PD-34 | Mundo (G38) | ~~Água do parkour~~ **RESOLVIDO (21/11/2026): a água NÃO dá dano — Neko simplesmente nada** (nadar = G32, implementação futura — "não precisa implementar nadar agora"); o **baú da água só ativa a recompensa se Neko for PULANDO nas pedras** (sistema a implementar junto com o cenário); por agora o comportamento provisório (respawn no início do parkour) permanece até o sistema de nado | Implementar nado + gate do baú no polimento do 1º reino |
| PD-35 | Itens (G38) | **A Chave é consumida ao abrir a porta 2 do santuário?** (a pergunta referenciava G38 em DECISIONS.md — a entrada do santuário/7 baús; comportamento atual: a chave PERMANECE no inventário após uso) — re-encaminhada ao criador em 21/11 | Sem impacto no fluxo atual (1 uso) |
| PD-36 | Assets (G38/A-08) | **Locação das 10 casas de Kirigakure** — posições/rotações PROVISÓRIAS ao longo da trilha (colisores justos aplicados); o mapa definitivo é do criador | Casas: 4 worker + 3 shop + 3 grande; re-ajustar quando o level design avançar |
| PD-37 | Áudio (G40) | **Volume alvo do tema do menu (−8 dB) e curva do fade-in (1,8 s)** — valores PROVISÓRIOS escolhidos pelo agente dentro da direção do criador ('mais baixa, começando zerada') | Playtest ajusta |
| PD-38 | Visual (G39/STYLE_GUIDE) | **Largura/força do outline e do toon por classe de asset** — o shader funciona (provas em build/captures/pilot/); tuning fino por playtest | Definir com o criador na integração (Fase 6) | **A Chave é consumida ao abrir a porta 2 do santuário?** Comportamento atual: a chave PERMANECE no inventário após uso. Definir: consumida (estilo Zelda) vs. mantida (reuso/segunda porta) | Sem impacto no fluxo atual (1 uso) |
| PD-39 | Áudio (D17 × AUDIO_BIBLE §3) | **Vocais/assinaturas próprias de chefes "quando aprovado" × D17 (sem voz/dublagem; vocalizações não verbais são SFX)** — a aprovação de vocais de chefes ambigua D17? Recomendação técnica (PROPOSED): vocalizações NÃO verbais (rugidos/growls) como SFX, sem fala — coerente com D17 | O criador decide a forma dos vocais de chefes |
| PD-15 | Combate (C-25) | Q4 afirma "parry perfeito de 20 quebra postura de 40 em 2 acertos"; com os valores atuais do protótipo (recuperação do inimigo 12/s após 0,8 s; ciclo de ataque ≈1,5 s entre impactos), a quebra ocorre no **3º** parry perfeito consecutivo — ver conta em GAME_BALANCE §8. Confirmar o critério do criador (a recuperação entre golpes conta?) | Estimativa registrada; Q4 não alterado (a recuperação entre golpes conta?) |
| PD-28 | Combate (C-17*) | G13/GDD 6.1: "15 corações ao chegar ao 5º reino" — confirmar a leitura: **ao concluir o 5º** (5 iniciais + reinos 1–5 × 2 = 15) ou **ao chegar nele** (reinos 1–4 × 2 = 8 → 13 corações) | Ambas as leituras plausíveis; aguarda critério do criador |
| PD-16 | Narrativa | Os sachês que Neko carrega **somem ou não** quando Sabu morre? (o parêntese de N18/NARRATIVE 3.10 "os 7 que ele carrega não teleportam antes do desejo ser recusado" × a linha de transferência Q14/NARRATIVE — a cena da morte de Sabu deve MOSTRAR os sachês de Neko sumindo) | Contradição interna registrada; não resolvida aqui |
| PD-17 | Narrativa | Por que Sabu não devolve Neko com **um portal** (motivo que torna a jornada necessária)? | N20 cobre a busca pelos sachês; o transporte de volta não foi endereçado |
| PD-18 | Narrativa | Ryco **se inclui em "humanidade"** (os povos sencientes — Q15)? | Definição de Q15 cobre "humanidade"; se Ryco conta para o próprio desejo não foi dito |
| PD-19 | Narrativa | ~~Premissa tarde × CENAS 7/8 noite~~ **RESOLVIDO (21/11/2026): NOITE** — a cutscene (que será refeita do zero, N32) se passa à noite; a premissa do quintal ajusta-se no refazimento | — |
| PD-20 | Narrativa | **Quando** Neko recebe o sachê de Sabu; **em quais reinos** moram os nove sábios; posição/poder de cada um (O31) | Não inventar; só Ourobor (espadachim) tem vínculo definido |
| PD-21 | Controles | **Teclas de cura, arco e troca de equipamento** (linhas OPEN em docs/CONTROLS.md) | Teclas sugeridas por auditorias (F, C, 1/2, D-pad) são só propostas |
| PD-22 | Combate | **Valores de dano de postura** dos ataques (parry perfeito 20 é PROPOSTO), meta de parries para quebrar (ver PD-15) e critérios finais do playtest do gate (casos 4/6-percepção/11 — MANUAL-PIVOT) | Gate PASS CONDICIONAL (COMBAT_GATE.md); playtest do criador irredutível |
| PD-23 | Terminologia | **"Chefe opcional" × miniboss**: os dois termos estão em uso no mesmo sentido (G6/G13 × BOSSES §4.3/GDD 8.3) — unificar ou manter ambos? (pendência P-11 da auditoria) | Nota registrada em docs/GLOSSARY.md §3; não unificar sem decisão |
| PD-24 | Mundo | **Quantidade de chefes de reino**: Q18/G6 declara "8–10 chefes de reino"; o "8" da matriz de CAMPAIGN_BEATS.md é DERIVADO (reinos 1–8) — confirmar a contagem explícita | Marcar como DERIVADO; não confirmado |
| PD-25 | Economia | **O que as lojas vendem** (catálogo além de itens/equipamentos/mapas) — aguarda a spec de lojas do criador | Melhorias de vida NÃO são produto de loja (G13); spec pendente (PENDING §6) |
| PD-26 | Exploração | **Ferramentas de exploração: existem ou não** além do arco (G20: "nenhuma outra ferramenta de exploração aprovada por enquanto"; O23) | Lista permanece em construção; não inventar |
| PD-27 | Mundo/UI | **Minimapa × mapa comprado** (o minimapa é alternável — D6; a relação com os mapas compráveis G28 — o mapa comprado "gated pela compra"? é a mesma tela?) e o **conteúdo do "hub"** (Q17 confirmou estrutura; o que o hub contém permanece OPEN) | Existência dos dois níveis de mapa registrada; detalhes OPEN |
| PD-29 | Escopo (D15) | **O que D15 muda além do já descrito**: existência do site (WS-000), validação de hardware (R8), redistribuição de assets de proveniência desconhecida (PD-12/13/14) | D15/D19 definidos; aberturas acima aguardam o criador |
| PR19 | Ferramenta de modelagem 3D | ~~Escolher e documentar a ferramenta~~ **RESOLVIDA (Q23 — Blender CONFIRMADO; Blockbench adotado como complemento; pipeline documentado em BLENDER_PIPELINE.md/BLOCKBENCH_PIPELINE.md; Fase 4 concluída)** | ~~BLOQUEAVA a Vertical Slice~~ — desbloqueado |

## 3. Árvore de habilidades (spec recebida — A5/D20; itens abertos da própria spec)

Especificação recebida (12/11) e documentada em `docs/SKILL_TREE_DESIGN.md`. Pendências
que a própria spec marca como abertas — não preencher por conta própria:

- **Teto de nível 54** é derivado (pontos necessários + 1) — **a confirmar pelo criador** (SKILL_TREE §3).
- **Pré-requisitos/ordem interna** das 30 habilidades: OPEN (SKILL_TREE §7).
- **Efeitos numéricos** de cada habilidade: OPEN (SKILL_TREE §8).
- **Conflitos estruturais a resolver** (SKILL_TREE §8): P01 × O5/G13 (postura máxima é fixa em 60) · P10 × G16 (recuperação pós-derrota já existe) · M05 × G19 (esquiva já é em 8 direções) · P03 × O5 (compatibilidade do custo de bloqueio com habilidade).

## 4. Assets pendentes de você

- Sprites de postura (PD-04): `ui_posture_*` no mesmo estilo dos corações.
- Ícone da **Pílula Curativa** (Q5): pílula de medicamento no estilo do inventário.
- **Retrato do Sabu para os tutoriais** (PD-31): o carrossel usa placeholder recuperado do sheet da era 2D (`assets/sprites/sabu_portrait.png`); arte própria do criador substitui.
- Qualquer revisão da referência OoT aplicada ao diálogo (PD-02).

**Resolvidos recentemente:** PD-05 (Q13 — Kirigakure e Zuleida sem sachê) · PD-08 (packs 3D CC0 re-baixados pelo criador e integrados em 12/11; licenças preservadas em `docs/licenses/assets-3d-pack/`) · PD-09 (D21 — Ignis protege a habilidade, Zuleida o equipamento; o item específico virou PD-11).

## 5. Classificação dos parâmetros atuais (12/11/2026)

Os valores abaixo são **adotados como referência atual** pelo criador — não são
pendências nem "aguardando playtest obrigatório"; podem ser ajustados apenas por
decisão dele em etapas de polimento (sem alegar validação experimental até que
ocorra): postura de inimigo fraco 30–40 (protótipo: 40) · Pílula Curativa 4
cargas ~40% da vida máxima · XP de inimigo fraco 8–15 (protótipo: 10) · ataque
carregado ~0,7 s (2× dano / 1,5× postura) · arco ~50% dano, recarga 4–6 s ·
debounce da roda ~150 ms · cooldown do parry 0,5 s do início da tentativa (Q1).

**Fora dessa classificação (Parte E — 14/11/2026, D22):** custos defensivos 3/4 e
janela de parry que sobrevive à soltura são **PROVISÓRIOS aguardando o
re-playtest do gate** (PD-10) — não são "referência atual" nem balanceamento final.

## 6. Próxima entrega do criador (não é pendência a inventar)

A **spec de lojas** (preços, estoque, integração com XP/Crunchies — incl. a loja
da primeira ilha) segue aguardando; os preços de loja validam a faixa de XP de
inimigo fraco (Q8). A spec da **árvore de habilidades** já foi entregue (A5/D20 —
12/11). Enquanto isso, preservar as decisões G22–G24 e não preencher lacunas por
conta própria.
