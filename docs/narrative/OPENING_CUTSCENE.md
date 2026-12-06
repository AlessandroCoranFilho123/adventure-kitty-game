# Adventure Kitty — Opening Cutscene

> **Projeto:** Adventure Kitty
> **Documento:** Roteiro da cutscene de abertura
> **Versão:** 1.4 — narração OFICIAL v2 definida pelo criador em 17/11/2026 (N32); refação v2 em andamento (Fase 1 concluída — aguardando GATE 1)
> **Última atualização:** 06/12/2026
> **Status:** DOCUMENTAÇÃO NARRATIVA E CINEMATOGRÁFICA — **a narração oficial agora é a v2 do criador (5 blocos, `data/dialogue/opening_narration.tres` — N32)**; as descrições de cena abaixo (v1.1/v1.2) ficaram HISTÓRICAS e estão sendo redesenhadas do zero contra a narração oficial (decisão do criador, 17/11/2026). A refação está especificada em `OPENING_CUTSCENE_V2_STORYBOARD.md` (fonte operacional: planos, durações, GATE 0 respondido em 06/12/2026); Fase 1 (infraestrutura) implementada e validada em 06/12/2026 (5 atos, ~198 s, sem epílogo) — aguardando GATE 1
> **Referências:** NARRATIVE.md, CHARACTERS.md, KINGDOMS.md, GDD.md, ART_BIBLE.md, AUDIO_BIBLE.md, decisions/DECISIONS.md

**Nota de canon:** o criador forneceu nesta solicitação informações novas e definitivas que ainda não constavam dos documentos: o mundo **Zephyros**, o mundo natal de Neko (**Sorypez**), o antagonista **Ryco** (aparência parcial), a **aparência de Sabu** e a **mitologia dos sábios** (sucessão por gerações) com os **nomes dos dez anciões**. Esses fatos são canon e estão registrados em `decisions/DECISIONS.md` (N9–N14). Tudo o que foi além deles está marcado como **SUGESTÃO NARRATIVA — AGUARDANDO APROVAÇÃO** (Parte IV). As três contradições apontadas na v1.0 foram **resolvidas pelo criador** (Parte V).

---

# 0.1. ATUALIZAÇÃO 06/12/2026 — Refação v2: GATE 0 respondido e Fase 1 (infraestrutura)

- **GATE 0 (respostas do criador, 06/12/2026):** sem epílogo (fade direto para a casa, ≈3:38); sachê **dourado `#D9A53F`** (G63); Ryco em **contraluz** com reflexo metálico nas próteses; **poderes dourados genéricos** (sem elemento); **SFX mudo** (G51 preservado); tremor sutil 0,02–0,04 m e clarões ≤0,25 de alfa com `reduce_flash`, sem strobe (Q25/AK-063); duração "ótima" (198 s); manequins UAL2 em **resolução cheia, sem decimação** (o criador: "o foco é detalhe e fluidez visual/fidelidade"); barra de progresso **por tempo**. Registro completo no storyboard §9.
- **Fase 1 (implementada em 06/12/2026, branch `glm/2026-12-06-cutscene-v2`, sem push):** controlador único de timeline (5 atos; F só completa o texto do bloco; ESC → fade único → casa — AK-147/AK-148), cenários 100% procedurais (`opening_sets.gd`), barra por tempo, persistência de `accessibility`/`ambience` em `settings.cfg`, smoke v2 reescrito (198 s, marcas `music_*`, caminho de pulo) e bateria completa verde. **Aguardando GATE 1.**
- **Próximas fases:** Fase 2 (assets ato por ato, com spike prévio de export glTF com esqueleto no Blender 5.3) → GATE 2 por ato; Fase 3 (montagem/captura); Fase 4 (polimento/validação).

---

# 0. ATUALIZAÇÃO 17/11/2026 — Narração oficial v2 (N32)

**Fonte canônica:** `data/dialogue/opening_narration.tres` (5 blocos, texto do criador) — registrado em DECISIONS N32. Texto integral:

1. *"Há muito, muito tempo atrás... quando as terras de Zephyros ainda eram marcadas por conflitos e a paz parecia um sonho distante, dez figuras foram escolhidas para carregar uma responsabilidade que ultrapassava os limites de seus próprios reinos."*
2. *"No mundo de Zephyros, dez anciões ocupavam as posições de sábios. Fizeram uma promessa — tornar o mundo um lugar pacífico — e usaram os poderes recebidos do destino para cumpri-la."*
3. *"O destino escolhe quem ocupará a posição de sábio, lendo em cada um a natureza, o coração e um potencial à altura do mundo. Os dez primeiros criaram os sachês místicos: cada um forjou o seu para guardar o próprio poder. E todo sábio que partia deixava sua posição e seu poder a um sucessor."*
4. *"Quando reunidos, os dez sachês podem realizar um desejo. Por isso a paz de Zephyros nunca foi completa. Vieram as guerras em busca desse poder e, quando elas estouravam, os sábios precisavam se erguer e lutar contra o mal, pagando com a própria saúde."*
5. *"O mundo foi dominado pelo terror, e, um após o outro, nove dos dez sábios foram derrotados. E em meio ao caos, surgiu um nome que nenhuma lenda ousava contar. Ryco. Um ser maligno que deseja a extinção total da humanidade!"*

**Deltas de canon registrados (decisões do criador, 17/11/2026):**

- **Causa da queda dos nove:** derrotados em batalha — **processo de vários anos, durante a guerra** (não uma batalha única). Atualiza a formulação da v1.1 ("pelo peso dos próprios poderes"); o tema do custo dos poderes permanece ("pagando com a própria saúde").
- **Objetivo de Ryco REVELADO na abertura** ("extinção total da humanidade" — leitura por Q15: povos sencientes): o mistério deliberado da v1.1 foi **abandonado** pelo criador ("saber que ele é mal desde o começo não muda em nada"). Ver PARTE VI item 6.
- **Nove morreram; Sabu permanece o último ancião** (compatível com O12 — o texto oficial diz "nove dos dez").
- **Redesenho total das cenas:** a implementação atual (8 atos; atos 6–8 sem narração, temporariamente mudos) será **refeita do zero** com o novo roteiro e acabamento 3D superior (pipeline PR19/Blender); os nomes dos nove anciões (Kaj…Joup) permanecem canon (geração anterior) mas **não são mais ditos na narração** — a futura cena não deve depender da sincronia nome-por-batida da v1.1.

---

# PARTE I — Conceito geral

## I.1. Objetivo

Apresentar Zephyros, a instituição dos sábios, o peso da geração atual e a ameaça de Ryco com qualidade cinematográfica — criando contexto e curiosidade sem gastar os mistérios que sustentam a campanha.

## I.2. Função narrativa

**G48/P15 (22/11/2026):** o objetivo de Ryco É revelado na abertura (N32); a introdução indireta vale SOMENTE para a aparência dele. A "Barra do Cronista" (sugestão) foi substituída pelo design do `cutscene_dialog.html` (G50).

1. Estabelecer Zephyros como um mundo vivo e culturalmente diverso.
2. Estabelecer a mitologia: gerações de sábios escolhidos pelo destino, cada um guardião de um sachê.
3. Plantar o tema central: **todo poder tem um preço** (pago pelos sábios ao longo da história — semente da revelação sobre Sabu, NARRATIVE.md 3.3).
4. Apresentar a ameaça (Ryco) como perigo real, porém parcial.
5. Motivar a jornada: Sabu não pode resolver sozinho; Neko tem potencial adormecido.
6. **Preservar os segredos:** quem transportou Neko, o que Ryco pretende com o desejo, por que os sachês estão nos reinos, o estado do reino de Neko.

## I.3. Tom e atmosfera

Contação de história antiga — grandiosa e contemplativa no início, tornando-se progressivamente mais sombria até Ryco, e encerrando com uma nota íntima e esperançosa. Aventura, fantasia e mistério; humor quase ausente nesta abertura (reservado para o encontro de Neko e Sabu no jogo).

## I.4. Duração total estimada

**≈ 4:30** (variação de ±30s conforme ritmo de leitura configurado). Cálculo na seção II, por cena. Dentro da faixa de referência de 3–5 minutos.

## I.5. Resumo da progressão

Preto absoluto e uma frase → voo sobre dois reinos de Zephyros → mural dos sábios antigos ganhando vida → guerras e o preço dos poderes → o tempo devora a geração atual e deixa Sabu sozinho → a aparição parcial de Ryco → a percepção de outro mundo e a decisão silenciosa de Sabu → uma estrela cruzando o céu de Sorypez → título.

---

# PARTE II — Roteiro completo

Convenções: narração em *itálico integral* nos blocos "Narração"; todos os tempos são estimativas de edição. A interface segue o padrão descrito na CENA 1 e não se repete integralmente nas cenas seguintes.

---

---

**As cenas v1.1/v1.2 foram ARQUIVADAS em `docs/archive/OPENING_CUTSCENE_cenas_v1.md`** (P24/G50, 22/11/2026). A cutscene será refeita do zero contra a narração v2 (N32) com o design de UI do `cutscene_dialog.html` (G50).
