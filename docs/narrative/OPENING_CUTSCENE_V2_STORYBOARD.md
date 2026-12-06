# Adventure Kitty — Storyboard da Cutscene de Abertura v2

> **Projeto:** Adventure Kitty
> **Documento:** storyboard da refação da cutscene de abertura (Fase 0 da refação — N32)
> **Versão:** 0.2 — GATE 0 respondido pelo criador (06/12/2026); Fase 1 implementada e validada (GATE 1 pendente)
> **Última atualização:** 06/12/2026
> **Status:** DOCUMENTO DE IMPLEMENTAÇÃO — as escolhas do GATE 0 (§9) estão aprovadas; nada aqui inventa canon. Fatos citados como confirmados vêm de `DECISIONS.md`/`CHARACTERS.md` (com ID); encenação aprovada no GATE 0 e ajustes da Fase 1 constam de §9.
> **Fontes:** `data/dialogue/opening_narration.tres` (narração OFICIAL v2 — N32; texto intocado), OPENING_CUTSCENE.md §0/Parte I, DECISIONS.md (N9–N14, N32, N33, G39, G42, G50, G51, D17, Q15, Q21/PD-19), ASSET_PIPELINE.md Parte I (guia de estilo — ex-STYLE_GUIDE) e Partes III/IV (Blender/Blockbench), CONTROLS_AND_ACCESSIBILITY §6.2 (Q25/AK-063), TECHNICAL_AUDIT (AK-060/061/063/147/148 — requisitos herdados), CHARACTERS.md (§2–§4).

---

## 0. Regras aplicadas (resumo operacional)

1. **Narração:** 5 blocos do `.tres` (N32) **sem alterar uma palavra**; a legenda reproduz o texto oficial e o ritmo é de leitura (D17: sem voz, sem blips).
2. **Noite em toda a cutscene (PD-19):** lua fria + fontes quentes (fogo/dourado), com névoa baixa; contraste de silhueta > detalhe (G39/ART_BIBLE §2).
3. **Estilo:** cel shading Wind Waker (G39) — toon em 2 bandas + outline, paleta do guia §3, 1–3 materiais por asset, Compatibility (sem migração).
4. **Canon protegido:** os nove sábios aparecem **somente como silhuetas sem rosto/identidade** (O31); Ryco tem **aparição parcial** (N10/CHARACTERS §4.1); nenhum poder, história ou aparência nova é inventada (marcas **SUGESTÃO** quando for proposta).
5. **Áudio:** sem música nova (G33/Q21 — composição é do criador); a cutscene atual usa `cutscene.mp3` contínua (G51; hoje placeholder procedural do projeto — `ASSET_REGISTRY`, CC0/PD-42). Pontos de entrada nomeados no controlador para a futura trilha. **Sem SFX na v2 enquanto G51 não for reaberto** (pergunta Q5).
6. **UI preservada (G50):** letterbox, chip “ESC · Pular cena”, “F · AVANÇAR” via `binding_text`, barra de progresso por atos.
7. **Requisitos técnicos herdados** (AK-060/061/063/147/148) viram contrato da Fase 1 — ver §7.

---

## 1. Mapa narração → atos (a)

O `.tres` tem 5 blocos. Proposta: **1 ato por bloco** (+ 1 epílogo mudo a decidir — Q1). Contagem de palavras medida no arquivo oficial: 38 / 29 / 55 / 44 / 41 = **207 palavras**.

| Ato | Bloco N32 | Tema (resumo do bloco) | Palavras | Duração est. |
|---|---|---|---|---|
| **Ato 1** | 1 | “Há muito tempo… dez figuras escolhidas” | 38 | **≈ 34 s** |
| **Ato 2** | 2 | A promessa dos dez anciões | 29 | **≈ 32 s** |
| **Ato 3** | 3 | Destino, criação dos sachês e sucessão | 55 | **≈ 44 s** |
| **Ato 4** | 4 | Desejo, guerras e o preço na saúde | 44 | **≈ 42 s** |
| **Ato 5** | 5 | Terror, nove derrotas e Ryco | 41 | **≈ 46 s** |
| **Ato 6** | — | Epílogo mudo (**SUGESTÃO — Q1**) | 0 | ≈ 30 s (se aprovado) |
| — | — | Transições entre atos (≈ 2 s cada) | — | ≈ 10 s |
| **Total** | | **com epílogo** | | **≈ 4:08** |
| **Total** | | **sem epílogo** | | **≈ 3:38** |

Notas de ritmo:
- O alvo de OPENING_CUTSCENE I.4 é ≈ 4:30 (±30 s) e a faixa 3–5 min; a estimativa fica dentro da faixa e se aproxima do alvo com o epílogo e respiros de contemplação. A duração final será medida em playtest/movie maker (Fase 3) — sem alegar precisão antes.
- **Typewriter × duração do plano:** na v1 o bloco 3 (55 palavras) estourava o clamp de 16 s do código atual. Na v2 a revelação do texto (`dur_typewriter`) é **independente** da duração do plano: o plano continua mesmo depois de o texto terminar (respiro cinematográfico), e o F só completa o texto do bloco corrente — nunca pula câmera por rotina assíncrona paralela (AK-147).

---

## 2. Lista de planos (b)

Convenções: FOV vertical (Godot `Camera3D.fov`); “tele” = 28–35°, “normal” = 40–50°, “wide” = 55–65°. Todos os planos são **noturnos** (PD-19). Tremor (shake) e clarões (flash) sempre respeitam `GameSettings.get_reduce_shake()` / `get_reduce_flash()` (Q25/AK-063) — com a opção ligada, tremor = 0 e flash = pulso lento ≤ 0,25 de alfa.

### Ato 1 — “Dez figuras escolhidas” (bloco 1, ≈ 34 s)

| Plano | Dur. | Enquadramento | FOV | Movimento | O que aparece | Luz noturna | Emoção | Transição |
|---|---|---|---|---|---|---|---|---|
| 1.1 | 0–4 s | Preto absoluto → céu estrelado | 40° | estática, fade-in lento | só estrelas + poeira dourada mínima | quase preto; estrelas frias | silêncio/mistério | dissolve interno |
| 1.2 | 4–18 s | Crane descendente entre nuvens até um planalto de pedra | 40→35° | dolly vertical lento | planalto circular isolado; névoa baixa | lua alta fria (azul-pálido) + rim light | reverência | corte seco no fim da frase |
| 1.3 | 18–34 s | Plano geral circular, dez silhuetas em contra-luz | 35° | órbita lenta (~60°) | dez figuras humanas escuras, sem rosto, em círculo | contraluz lunar; rostos 100% ocultos | grandiosidade mítica | dissolve |

### Ato 2 — “A promessa” (bloco 2, ≈ 32 s)

| Plano | Dur. | Enquadramento | FOV | Movimento | O que aparece | Luz noturna | Emoção | Transição |
|---|---|---|---|---|---|---|---|---|
| 2.1 | 0–10 s | Câmera baixa (~0,4 m) olhando para cima | 50° | tilt-up lento | as dez silhuetas heroicas contra o céu | lua atrás das figuras (contraluz) | solenidade | corte |
| 2.2 | 10–24 s | Plano médio de 3 figuras; as demais em profundidade | 40° | dolly lateral lento | feixe dourado do “destino” toca o peito de cada uma, um a um (10 toques no total) | dourado suave da paleta (`#D9A53F`) contra a noite | escolha sagrada | dissolve |
| 2.3 | 24–32 s | Plano geral fixo (tripé) | 45° | estática | as dez erguem os braços num juramento curto (gesto curto de keyframe manual — permitido) | lua + primeiro dourado | promessa | dissolve para o tempo passar |

### Ato 3 — “Sachês e sucessão” (bloco 3, ≈ 44 s)

| Plano | Dur. | Enquadramento | FOV | Movimento | O que aparece | Luz noturna | Emoção | Transição |
|---|---|---|---|---|---|---|---|---|
| 3.1 | 0–12 s | Macro de mãos/peito de uma silhueta | 30° | aproximação mínima (dolly-in 10%) | o primeiro **sachê-pacote** (N33) se forma nas mãos, brilhando | dourado interno do sachê + lua | criação/encanto | corte |
| 3.2 | 12–28 s | Plano lateral fixo; a fila atravessa o quadro | 45° | estática (são os sábios que andam) | dez sábios caminham carregando os sachês (retarget `Walk_Carry_Loop`) | lua + brasa distante | fertilidade mítica | dissolve longo (tempo passa) |
| 3.3 | 28–44 s | Plano fixo (tripé) no pedestal de sucessão | 40° | estática; 2 ciclos visíveis | um sábio desvanece em luz e um sucessor surge no mesmo lugar; o sachê/luz troca de dono | dourado do destino pulsando devagar | ciclo eterno | fade parcial + corte |

### Ato 4 — “Guerras e o preço” (bloco 4, ≈ 42 s)

| Plano | Dur. | Enquadramento | FOV | Movimento | O que aparece | Luz noturna | Emoção | Transição |
|---|---|---|---|---|---|---|---|---|
| 4.1 | 0–8 s | Os dez sachês reunidos numa laje de pedra | 35° | câmera desce devagar | sachês juntos; brilho coletivo crescente (o desejo possível) | dourado coletivo | cobiça/aura de poder | corte |
| 4.2 | 8–20 s | Crane alto sobre o horizonte de guerra | 55° | movimento aéreo lento | colinas com fogueiras, torres em chamas ao longe, silhuetas de exércitos (quads escuros) | fogo quente (`#C43A31`/brasas `#E8892B`) contra noite fria; tremor sutil (respeita opção) | caos distante | corte |
| 4.3 | 20–34 s | Primeiro plano de UM sábio (silhueta) lutando | 40° | handheld leve (respeita opção) | golpes de luz genérica (não elemental); depois cambaleia e apoia no joelho | fogo lateral quente + lua | heroísmo corroído | corte |
| 4.4 | 34–42 s | Pull-back do sábio caído com a guerra ao fundo | 45° | recuo lento | exaustão visível (“pagando com a própria saúde”) | brasas morrendo | custo silencioso | fade para escuro |

### Ato 5 — “O terror e Ryco” (bloco 5, ≈ 46 s)

| Plano | Dur. | Enquadramento | FOV | Movimento | O que aparece | Luz noturna | Emoção | Transição |
|---|---|---|---|---|---|---|---|---|
| 5.1 | 0–12 s | Plano geral do círculo de pedestais agora partido | 45° | estática | **nove** luzes se apagam em sequência; silhuetas caem (retarget `Hit_Knockback` → `LayToIdle`), ~1,2 s entre quedas | lua fraca; cada luz morre individualmente | derrota em cadeia | corte |
| 5.2 | 12–22 s | Plano médio frontal do único sobrevivente | 40° | dolly-in lento | **Sabu sozinho** (manto roxo com capuz, cinta verde, cajado de espiral — N11/N33), sem nome falado | única fonte dourada restante + lua | sobrevivência/resignação | corte |
| 5.3 | 22–36 s | Tele-compressão: silhueta azul imensa ao fundo | 30° | câmera baixa, aproximação quase imperceptível | **Ryco parcial**: contorno por contraluz, reflexo metálico no braço direito e pé esquerdo (N10); sem rosto | contraluz frio azul (`#3D5FA8`/`#2A4478`) + brilho metal (`#B9C0C6`) | ameaça | corte no nome |
| 5.4 | 36–46 s | Mesmo enquadramento, um passo à frente | 30° | estática com passo pesado dele | passo pesado de Ryco (keyframe curto) + pulso lento de luz (sem strobe); legenda termina em “humanidade!” | pulso lento (respeita flash) | terror contido | corte seco para preto |

### Ato 6 — Epílogo mudo (SUGESTÃO — Q1, ≈ 30 s)

Duas variantes propostas (o criador escolhe no GATE 0; nenhuma cria canon novo):

| Variante | O que mostra | Duração | Nota de canon |
|---|---|---|---|
| **6-A — só título** | céu noturno sereno → TitleCard G50 → fade para `house.tscn` | ≈ 20–25 s | zero invenção; usa o TitleCard existente |
| **6-B — vinheta no quintal** | silhueta mínima de um quintal (cerca/árvore) sob a lua e o gato laranja dormindo (Neko, variante A) → TitleCard → `house.tscn` | ≈ 30 s | quintal de Neko é canon (CHARACTERS §2.1, Sorypez); desenho do quintal é **SUGESTÃO**; Neko fabricado na Fase 2 |

Ponto de entrada de música do epílogo: `music_outro`. Transição final para `res://scenes/world/house.tscn` (fluxo atual do Novo Jogo preservado).

### Pontos de entrada de música (nomes fixos no controlador — G33/Q21)

| Marca | Onde dispara | Uso hoje (G51) |
|---|---|---|
| `music_intro` | início do Ato 1 | `cutscene.mp3` contínua (sem corte) |
| `music_legacy` | início do Ato 3 | idem |
| `music_war` | início do Ato 4 | idem |
| `music_terror` | início do Ato 5 | idem |
| `music_outro` | epílogo/Título | idem |

As marcas são registradas no controlador (sinal/evento nomeado) para que a futura trilha do criador sincronize sem reescrever a cena. A música atual toca do início ao fim com fade-out no `_finish` (G51 preservado).

---

## 3. Assets necessários (c)

### 3.1 Já existem (usar como estão)

| Asset | Caminho | Uso na v2 | Observação |
|---|---|---|---|
| Manequim UAL2 (CC0, rig compartilhado) | `assets/characters/animation_library/Mannequin_F.glb` | base das silhuetas dos sábios e do rig dos personagens | **14,6k tris por instância** — propor redução de malha p/ silhueta (Q8); uso como visual permanente pede aprovação |
| UAL2 com 43 animações | `assets/characters/animation_library/UAL2_Standard.glb` | retarget (ver 3.3) | inventário verificado: **não há** walk simples/run/death/kneel — usar as coberturas listadas |
| Shaders toon + outline | `assets/shaders/toon.gdshader`, `outline.gdshader` | todo o visual | G39/ADR-014 |
| Música da cutscene | `assets/audio/music/cutscene.mp3` | trilha contínua (G51) | placeholder procedural do projeto (CC0/PD-42), substituível pela música do criador via marcas `music_*` |
| UI da cutscene (G50) | `scripts/cinematics3d/narrator_bar.gd` + TitleCard/Fade do `.tscn` | legendas, letterbox, chip ESC, F AVANÇAR, progresso | `TOTAL_ACTS` será parametrizado (5–6; Q9) |
| Cajado e cinta de Sabu | `assets/environment/props/sabu_staff.glb`, `sabu_sash.glb` | caracterização do Sabu | N11/N33 |
| Espada Comum | `assets/environment/props/common_sword.glb` | bainha de Neko **se** o epílogo 6-B for aprovado | N33: bainha à esquerda |
| Opções de acessibilidade | `GameSettings.get_reduce_shake()` / `get_reduce_flash()` + aba na UI (G51 item 11) | consumo na cutscene | **gap:** não persistem em `settings.cfg` — corrigir na Fase 1 (§7) |

### 3.2 Script Blender novo (`tools/blender/assets/<id>.py`)

| id proposto | Produto | Caminho de export | Orçamento (§5 do guia) | Notas de canon |
|---|---|---|---|---|
| `mystic_satchel` | sachê místico (formato “pacote de Whiskas” — N33) | `assets/environment/props/mystic_satchel.obj` | prop ≤ 600 tris | **cor não definida no canon** (Q2); 1–2 materiais |
| `sage_circle` | plataforma circular de pedra + 10 pedestais (Atos 1–3) | `assets/environment/props/sage_circle.obj` | cenário ≤ 3 000 tris | espaço ritual genérico (sem símbolo real — N33) |
| `sage_circle_ruined` | variante destruída do círculo (Ato 5) | `assets/environment/props/sage_circle_ruined.obj` | cenário ≤ 3 000 tris | mesmas posições dos pedestais |
| `battlefield_set` | 2–3 módulos de campo de guerra (terreno, rochas, estacas, torres tortas distantes — Atos 4–5) | `assets/environment/props/battlefield_*.obj` | cenário ≤ 3 000 tris/módulo | sem cadáveres/insígnias inventadas |
| — | exército como quads escuros (imposters) montados no Godot | `scenes/cinematics3d/` | ≤ 50 tris/quad | silhueta pura, sem design de inimigo |

### 3.3 Retarget UAL2 (animações da biblioteca → personagens)

| Personagem / grupo | Ação na cena | Animação UAL2 | Cobertura |
|---|---|---|---|
| Sábios silhueta | em pé contemplando | `Idle_FoldArms_Loop` | biblioteca |
| Sábios silhueta | carregando os sachês (Ato 3) | `Walk_Carry_Loop` | biblioteca |
| Sábios silhueta | derrotas/caídas (Atos 4–5) | `Hit_Knockback` → `LayToIdle` | biblioteca |
| Sábio em exaustão (Ato 4) | cambaleio | `Zombie_Walk_Fwd_Loop` (revisar leitura: doente × exausto) ou gesto curto manual | biblioteca/gesto |
| Sábios | juramento de braços erguidos (Ato 2) | **keyframe manual curto** (gesto — permitido) | manual |
| Sabu (Ato 5) | em pé, apoiado no cajado-bengala | `Idle_*` + pose curta de apoio | biblioteca + gesto |
| Ryco (Ato 5) | passo pesado (37–46 s) | keyframe manual curto + tremor | manual |

Regra: **keyframe manual só para gestos curtos**; toda ação ampla vem da biblioteca (regra 7 da solicitação).

### 3.4 Personagens novos (script Blender + rig UAL2 + skinning — ≤ 8 000 tris cada)

| id | Personagem | Canon de aparência | Quando produzir |
|---|---|---|---|
| `neko_v2` | Neko variante A (G42) | sem roupa, bainha à esquerda, focinho preto, barriga mais clara (N33); 1,80 m sem orelhas (G14/G48) | **condicional ao epílogo** (Q1); sem epílogo, entra na Fase 5 normal |
| `sabu_v2` | Sabu | gato preto 1,75 m, manto roxo com capuz, cinta verde 1 frasco, cajado espiral (N11/N33) | Ato 5 (Fase 2) |
| `ryco_v2` | Ryco | gato azul; próteses braço direito + pé esquerdo (N10); aparência parcial na cena | último da Fase 2 (aparição parcial) |

### 3.5 Precisa de decisão do criador (resumo — detalhes no §6)

1. Epílogo existe? Qual variante (6-A/6-B)? Neko aparece? (Q1)
2. Cor do sachê (Q2).
3. Uso de manequins UAL2 em resolução cheia (sem decimação) como silhuetas permanentes dos sábios (Q8, respondida — §9).
4. Reflexo metálico das próteses de Ryco na aparição parcial (Q3).
5. Linguagem visual dos poderes genéricos dourados (Q4).
6. SFX: manter G51 (mudo) ou reabrir com fontes D15 (Q5).
7. Barra de progresso: 5 ou 6 marcos (Q9).

---

## 4. O que cada ato mostra sem violar o canon (d)

| Ato | Mostra | Não mostra / proibições respeitadas |
|---|---|---|
| 1 | planalto noturno, dez figuras **anônimas** em silhueta | nenhum rosto/identidade dos sábios (O31); nenhum reino nomeado/desenhado além de “Zephyros genérico” |
| 2 | dez silhuetas, promessa, feixe dourado do destino | nenhuma personalidade individual dos nove (N13); nenhum poder específico nomeado |
| 3 | sachês no formato N33; criação; sucessão por gerações (N14) | nenhuma cor de sachê inventada (Q2); nenhum símbolo real (N33 — linhas abstratas só nos props de Sabu) |
| 4 | reunificação dos sachês, guerras, sábios lutando e exaurindo | poderes **genéricos** (luz dourada, sem elemento); nenhuma batalha histórica datada; exaustão = linguagem física, sem envelhecimento mágico explicitado |
| 5 | nove derrotas **sem identidades**, Sabu único sobrevivente (O12/N13), Ryco parcial (contraluz + próteses) | nenhum rosto de Ryco, nenhuma história pessoal, nenhuma motivação além do que a narração diz (N32); objetivo revelado **só pelo texto** (extinção da humanidade — Q15) |
| 6 | (SUGESTÃO) título e/ou vinheta no quintal de Neko | nenhum evento novo de história; nenhuma decisão de Sabu encenada sem aprovação |

Checagem contra as decisões: N9 (mundos), N10 (Ryco parcial), N11/N33 (Sabu/Neko), N12/N14 (mitologia/sucessão), N13/O12 (nove morrem, Sabu vivo — sem nomeá-los), N32 (texto oficial + objetivo revelado), G39/G42 (estilo/variante A), PD-19 (noite), D17 (sem voz), Q15 (humanidade = povos sencientes — a legenda não muda o texto).

---

## 5. Orçamento estimado e risco de desempenho (e)

| Ato | Conteúdo 3D | Tris estimados | Materiais | Skeletons simultâneos | Partículas | Risco |
|---|---|---|---|---|---|---|
| 1 | céu (Environment) + 10 silhuetas + plataforma | 0 + 10× manequim UAL2 completo (sem decimação — GATE 0, Q8) + 3 k | 4–5 | 10 | poeira mínima (CPU) | baixo |
| 2 | reuso do Ato 1 + feixes (quads emissivos) | ≈ **74 k** | 5–6 | 10 | 0 | baixo |
| 3 | reuso + 10 sachês (10×≤600) | ≈ **80 k** | 7–8 | 10 | poeira leve | baixo |
| 4 | campo de guerra (2–3 módulos) + exército-imposter + 1 sábio em destaque | ≈ **25–30 k** (com 1–2 manequins) | 8–10 | 1–2 | brasas ~200 + fumaça ~100 | médio |
| 5 | círculo destruído + 9 caídos + Sabu + Ryco | ≈ **95–115 k** (pico) | 10–12 | até 11 | cinzas ~150 | médio |
| 6 | céu + TitleCard (+ Neko 8 k, se 6-B) | 0–8 k | 0–2 | 0–1 | 0 | baixo |

Leitura: o pico (~115 k tris, 11 skeletons) é modesto para PC moderno, mas **Compatibility + skinning + Movie Maker** exigem medição real na máquina do criador (Fase 4) — não afirmo FPS antes de medir. Mitigações desde o início: manequins UAL2 em resolução cheia (Q8 — o foco é detalhe e fidelidade visual); se o FPS exigir redução, apresentar números medidos ao criador **antes** de qualquer decimação; no máximo 4–5 silhuetas em primeiro plano por enquadramento (as demais em profundidade/escuro), partículas com CPUParticles3D como fallback.

### Riscos técnicos (ordem de gravidade)

1. **Export glTF com esqueleto do Blender 5.3 (BLOQUEANTE para personagens).** O handoff registra addon glTF instável/segfault; o `export_glb` da lib hoje cai no OBJ — **OBJ não carrega armature**. Spike obrigatório no início da Fase 2: exportar o manequim UAL2 rigged → importar no Godot → animar. Se falhar: alternativas a avaliar com o criador — (a) montar Skeleton3D/skin no Godot a partir do OBJ; (b) rig/export via Blockbench (glb); (c) poses estáticas pose-to-pose (perde qualidade de movimento).
2. **Retarget UAL2 → malha própria nunca foi executado no projeto** (Fase 5 não começou). Spike: retarget manequim→manequim (mesmo esqueleto) e depois para o primeiro personagem; medir qualidade.
3. **10 skeletons skinned no Compatibility** — custo por vértice; mitigado pela redução de malha e enquadramento; medir.
4. **GPUParticles3D no Compatibility (4.7.2)** — verificar suporte na Fase 1; fallback CPUParticles3D já previsto.
5. **Depth of field não existe no Compatibility** — nada de desfoque de fundo; profundidade por composição, névoa e distância focal.
6. **Movie Maker (Fase 3)** adiciona custo de captura; não confundir FPS de captura com FPS de jogo.

---

## 6. Perguntas do GATE 0 — RESPONDIDAS pelo criador (06/12/2026)

> Formato: pergunta → opções → impacto → **resposta**. Respostas registradas na íntegra em §9.

1. **Epílogo (existe encerramento após Ryco?)**
   Opções: (a) **6-A só título** → 20–25 s, zero assets novos; (b) **6-B vinheta no quintal de Neko** → 30 s, exige Neko v2 na Fase 2; (c) **nenhum** → fade direto para a casa (3:38 total).
   **Resposta: (c) — sem epílogo; fade direto para a casa.** Impacto: duração final (≈3:38, 198 s), sem produção de Neko para a refação, transição direta para `house.tscn`.
2. **Cor do sachê.** O formato é canon (pacote N33), mas a cor não está definida. Sugestões: (a) cor única de pano neutro (exigiria registrar 1 cor nova no guia §3); (b) 10 cores diferentes (uma por posição — **inventaria** associação cor↔posição: só com aprovação explícita); (c) usar o dourado da paleta (`#D9A53F`) como tecido mágico.
   **Resposta: (c) — dourado da paleta (`#D9A53F`) como tecido mágico.** Registrada em DECISIONS como **G63**.
3. **Ryco na aparição parcial.** (a) Contraluz + reflexo metálico nas próteses (recomendado — mostra o “parcialmente robótico” sem rosto); (b) silhueta 100% sem brilho (mais misteriosa, menos informação de N10); (c) outro nível de revelação que o criador definir.
   **Resposta: (a) — contraluz + reflexo metálico nas próteses.**
4. **Linguagem visual dos poderes.** Proposta: luz dourada genérica (sem elemento) nos feixes do destino e nos golpes dos sábios — sem inventar poderes por posição. Aprovar?
   **Resposta: sim — poderes genéricos dourados, sem elemento e sem poderes por posição.**
5. **SFX.** G51 removeu os SFX da cutscene (hoje só música). Manter **mudo de SFX** nesta refação ou reabrir com fontes D15 (Bfxr sintéticos, origem registrada)? Recomendação: manter mudo até a trilha do criador.
   **Resposta: manter mudo de SFX (G51 preservado).**
6. **Tremor e clarões.** Padrão proposto: tremor sutil 0,02–0,04 m (guerra/passo de Ryco) e nenhum strobe; ambos desligáveis pela opção existente (Q25). Aprovar intensidades?
   **Resposta: ok — tremor 0,02–0,04 m, sem strobe; ambos desligáveis por Q25/AK-063.** (`reduce_flash` ligado = pulso lento ≤ 0,25 de alfa.)
7. **Duração-alvo.** ≈ 4:08 com epílogo (≈ 3:38 sem) está ok? (I.4 diz ≈ 4:30 ±30 s; posso alongar respiros para chegar a ~4:20.)
   **Resposta: ótimo — o tempo está bom (≈ 3:38, 198 s).** Durações por plano mantidas (34/32/44/42/46 s).
8. **Manequins UAL2 como silhuetas permanentes.** Usar o manequim CC0 (decimado ~7 k tris) como corpo das silhuetas dos sábios é aceitável esteticamente? Alternativa: silhuetas 100% artesanais por script (~600 tris, formas mais chapadas). Recomendação: manequim decimado (movimento humano real + silhueta escura esconde a origem).
   **Resposta: usar em resolução cheia, SEM decimação** — o criador não conhecia o termo e esclareceu: *"não entendi, são polígonos? o foco é detalhe e fluidez visual/fidelidade"*. Interpretação: preservar a densidade de triângulos original do manequim ("detalhe e fidelidade") e priorizar fluidez (fps) por outros meios (enquadramento, profundidade, poucas silhuetas em primeiro plano). Decimação só com números medidos apresentados ao criador e aprovação explícita. *(Nota técnica: os manequins UAL2 são low-poly de jogo; a fidelidade percebida virá de materiais/luz/outline cel-shaded, não de tesselação extra.)*
9. **Barra de progresso (G50).** O spec `cutscene_dialog.html`/v1 tinha 8 atos; a v2 tem **5 atos narrados** (+1 epílogo). A barra deve ter 5 segmentos (sem epílogo), 6 (com epílogo) ou ser contínua proporcional ao tempo?
   **Resposta: por tempo** — barra contínua proporcional à duração da timeline (implementado em `set_progress_ratio`).

---

## 7. Requisitos técnicos herdados para a Fase 1 (§7 — contrato do controlador)

| Origem | Requisito | Como a v2 cumpre |
|---|---|---|
| AK-060 | um material por instância (nunca cache por chave animando alfa) | fábrica de materiais por instância; transparente desde a criação quando o alfa anima |
| AK-061 | pool de `AudioStreamPlayer` (sem cortar sons) | pool pronto mesmo sem SFX (G51) — nº fixo de vozes, round-robin |
| AK-063 | shake/flash respeitam opção global (Q25) | leitura de `GameSettings.get_reduce_shake()/get_reduce_flash()` em cada efeito |
| AK-147 | **um único controlador de tempo** (F → avança texto; nunca pula câmera por rotina concorrente) | timeline única ato→plano→eventos; F consome 1 evento de texto; câmera só avança por evento |
| AK-148 | fade também no caminho de pular (ESC) | `_finish(skip)` faz o mesmo fade-out antes da troca de cena |
| G50 | UI preservada (letterbox, chip, F dinâmico, progresso) | `narrator_bar.gd` mantido; total de atos parametrizado (`configure_acts`); barra **por tempo** (GATE 0, Q9) |
| D17 | sem voz/blips; legendas obrigatórias | typewriter por caractere + texto oficial integral |
| G51 | música contínua −8 dB, fade-out no fim | `RegionMusic` mantido; marcas `music_*` só como ganchos |
| — | gap de persistência: `reduce_shake/reduce_flash` (e `ui_scale`, `subtitles`, `ambience`) não entravam em `settings.cfg` | **corrigido na Fase 1** (load/save/reset cobrem a seção `accessibility` e `audio/ambience`) |

Smoke test: contrato `playback_speed`/`acts_done`/`finished` mantido e ampliado (`music_cues`, `total_duration`, `progress_ratio`); teste reescrito para os 5 atos (~198 s) + caminho de pulo (AK-147/AK-148). Bateria completa executada em 06/12/2026 — ver §9.

---

## 8. Próximos passos

1. ~~GATE 0~~ **respondido em 06/12/2026** (§9); sachê dourado registrado em DECISIONS como **G63**.
2. Fase 1 (infraestrutura): **implementada e validada em 06/12/2026** — controlador único, timeline de 5 atos (~198 s), cenários procedurais, smoke reescrito, bateria verde (§9). **Aguardando GATE 1.**
3. Fase 2: ato por ato, loop de asset (script → validador → fotos → revisor visual → correção → textura → export → import → prova toon → registro → commit) → GATE 2 por ato. Pré-requisito de maior risco: spike de export glTF com esqueleto no Blender 5.3 (ver §5, risco 1).
4. Fase 3: montagem/captura; Fase 4: polimento/validação.

---

## 9. Registro do GATE 0 (respostas do criador — 06/12/2026)

> Mensagem do criador (texto quase integral): *"1.c, 2.c, 3.a, 4. sim, 5. manter mudo, 6.ok, 7. ótimo, tempo bom, 8. não entendi, são polígonos? o foco é detalhe e fluidez visual/fidelidade, 9.por tempo"*

| # | Pergunta | Decisão |
|---|---|---|
| 1 | Epílogo? | **(c) nenhum** — fade direto para a casa; ≈3:38 (198 s) |
| 2 | Cor do sachê | **(c) dourado `#D9A53F`** (tecido mágico da paleta) — registrado como **G63** |
| 3 | Ryco parcial | **(a) contraluz + reflexo metálico** nas próteses |
| 4 | Poderes | **Sim** — luz dourada genérica, sem elemento, sem poderes por posição |
| 5 | SFX | **Mudo** — G51 preservado; trilha é do criador (G33/Q21) |
| 6 | Tremor/clarões | **ok** — 0,02–0,04 m, sem strobe; `reduce_shake`/`reduce_flash` respeitados (Q25/AK-063) |
| 7 | Duração-alvo | **"Ótimo, tempo bom"** — mantida ≈ 3:38 (198 s) |
| 8 | Manequins UAL2 | **resolução cheia, sem decimação** — o criador não conhecia o termo; foco em "detalhe e fluidez visual/fidelidade". Esclarecimento dado a ele: polígonos = triângulos que formam a superfície; "decimação" = reduzir esse número. Decimação só com números medidos apresentados antes e aprovação explícita |
| 9 | Barra de progresso | **Por tempo** — contínua, proporcional à duração da timeline |

**Consequências da Fase 1 (implementadas em 06/12/2026, branch `glm/2026-12-06-cutscene-v2`, sem push):**

- Timeline única de 5 atos (34/32/44/42/46 s) em `opening_cutscene_3d.gd`; F só completa o texto do bloco corrente; ESC faz o mesmo fade único antes da troca de cena (AK-147/AK-148).
- Barra de progresso por tempo (`narrator_bar.set_progress_ratio`); `configure_acts(5)`; `flash_white` limita alfa a 0,25 com `reduce_flash` ligado.
- Persistência corrigida em `settings.cfg`: `audio.ambience`, `accessibility.reduce_shake/reduce_flash/ui_scale/subtitles` (antes ficavam só em memória).
- Cenários 100% procedurais (`opening_sets.gd`) — substituíveis ato a ato na Fase 2 sem tocar no controlador.
- Bateria (Windows, `godot_console.exe`): `run_tests` ✅ (4 suítes) · `smoke_cutscene3d` ✅ (5 atos, 198 s, 5 marcas `music_*`, pulo concluído em poucos frames) · `smoke_proto3d` ✅ · `smoke_flow3d` ✅ · Novo Jogo (menu → slot → cutscene → casa) ✅ · `--quit-after 300` sem `SCRIPT ERROR` ✅ · persistência de settings verificada em processo novo ✅.
- Achados fora do escopo (registrados, não corrigidos): `main_menu.gd` referenciava `ui_hover.mp3` inexistente na época → **PD-50 (resolvida em 06/12/2026)**; warnings pré-existentes do `smoke_proto3d` (leaks no teardown, exit 0).

---

> **Este documento é o documento de implementação da refação.** As escolhas do criador (§9) estão registradas; o canon só muda por DECISIONS (G63 neste caso) ou por instrução explícita do criador.
