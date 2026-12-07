# Adventure Kitty - Changelog

> **Projeto:** Adventure Kitty
> **Formato:** resumo por marco (parágrafos curtos). O registro completo e hash a hash vive no **git log**; decisões vivem em `docs/decisions/DECISIONS.md`.
> **Versões de jogo:** semantic versioning (release/DISTRIBUTION.md — PR17/Q23)

## 2026-11-04 — Fundação do projeto (v1.0)

Documentos fundamentais criados e engine confirmada: Godot 4.7.2 Stable (ADR-001), Windows 10 22H2+ (ADR-011), orçamento R$ 0. O protótipo 2D validou as regras de combate (ordem de resolução, postura, parry perfeito, telegraphs) antes de qualquer conteúdo.

## 2026-11-05 — Migração definitiva para 3D (ADR-012)

O protótipo 2D foi aposentado (histórico no Git) e a fundação 3D construída: Neko controlável, câmera third-person com lock-on, combate espacial, inimigo de teste. Renderizador Compatibility (ADR-003/Q19) e resolução nativa do monitor (D7/ADR-013).

## 2026-11-06 a 12 — Decisões de base da campanha e do combate

Mundo e narrativa estruturados (N1–N25, M4–M6, dez reinos nomeados), combate consolidado (D1–D13, Bloco A/B Q1–Q17, Bloco C Q18–Q26, G1–G13), Kirigakure reformulada em 3D (D9), save com três slots (G30), gate de combate formal (Q24) com playtest do criador.

## 2026-11-14 a 18 — Parte E, pipeline visual e Fase 4 do conteúdo

Ajustes defensivos aprovados (D22: parry 3 / bloqueio 4) e alerta vermelho (R2); direção visual oficial cel shading Wind Waker (G31/G39–G40); tela/menu réplica do HTML do criador (G40); abertura, banco de descanso, santuário e 7 baús (G35/G36/G38); Blender por script + Blockbench (PR19); Fase 4 concluída (Espada Comum, torii, cajado/cinta, 10 casas de Kirigakure); varredura de órfãos (−305 MB); save v3/v4.

## 2026-11-21 — Sessões A/B/C e rodada G41–G47

Live validation 57/57 re-ancorada; matriz de combate 144/144 + soak 10k; barras de postura (G41); menu, configurações, pausa, inventário e slots como réplicas flat dos HTMLs do criador (G43–G47); remapeamento em jogo (G46/PD-21); gate de combate fechado com PASS INTEGRAL 11/11 ("pd10 certo").

## 2026-11-27 a 28 — G48–G61: mapas, replays e gancho

SAVE v6 com mapas por reino e % de exploração (G59, captura ortográfica real); input replay determinístico + modelo de economia (G57/G58); gancho como equipamento do chefe de Zuleida (G60/PD-11); PENDING reestruturado e decisions.json/validador (G54/G61).

## 2026-12-03 a 05 — N34 (público e gratuito) e reorganização da documentação

**N34:** o jogo será público e gratuito — distribuído no site próprio (Vercel) e no GitHub público. Corações em pixel art do criador com transição de dano animada (HeartSlot/HeartsRow). Plano de reorganização de docs executado (Fases 0–4): TECHNICAL_AUDIT e ASSET_BACKLOG excluídos (pendências AK preservadas no ROADMAP §19; backlog no ASSET_PIPELINE Parte II); fusões ENEMIES_AND_BOSSES, CONTROLS_AND_ACCESSIBILITY e ASSET_PIPELINE; gate → TEST_PLAN §4.1; glossário → CHARACTERS, matriz → KINGDOMS, spec de sprites → UI_UX; PRODUCT_DEFINITION + SCOPE → GDD §28–§37 (N35); `release/DISTRIBUTION.md` e `release/WEBSITE.md` criados; limpeza de riscados/banners e sprites de UI sem uso.

## 2026-12-05 — Repositório público, limpeza do histórico e CI verde

**Repositório público:** `adventure-kitty-game` no GitHub público; `LICENSE` na raiz (código MIT — PD-41; assets do criador CC0 — PD-42); 18 assets de proveniência desconhecida substituídos por equivalentes IA/procedurais (§2.0.4 do ASSET_REGISTRY) e **histórico reescrito** com filter-repo (autorizado pelo criador): mailmap, remoção dos 18 classe C e de 2.017 órfãos, force-push; `.git` 797 → 91 MB; commits pela conta real do criador (N37).

**CI verde (correção de 3 jobs quebrados na 1ª execução pública):** (1) as 4 imagens substitutas não estavam no repo — o `--invert-paths` removeu do histórico os **mesmos caminhos** dos assets antigos — restauradas do backup pré-filter-repo; (2) registro de decisões regenerado (alias `A4` de D19 registrado; `N34` deixou de ser marcado DEPRECATED por um marcador que descrevia outra decisão); (3) lint dos docs: removida a **segunda colagem duplicada** do ex-SCOPE.md no GDD (536 linhas) e normalizados os headings; `cspell.json` com 11 palavras novas; `.markdownlint-cli2.jsonc` ligando o `.markdownlint.json` do projeto. Workflow `validate.yml` simulado em clone limpo: **verde** (import, suítes, smokes, 7 replays, docs).

## 2026-12-06 — README, main screen oficial, placeholders visuais e espelho dos docs

**Main screen (G62):** o fundo do menu `assets/ui/main_screen.png` é a imagem **OFICIAL** do criador (`MainScreen.png`, G40) — não era placeholder nem asset de proveniência desconhecida. A auditoria de 05/12 a incluiu por engano entre os 18 classe C e o lote de substituição a trocou por uma imagem IA; a original (1672×941) foi restaurada do backup pré-filter-repo. PD-30 corrigida no PENDING e no ASSET_REGISTRY.

**README:** reescrito para o estado atual — jogo 3D em terceira pessoa (ADR-012), público e gratuito (N34), save v6, requisitos (Windows 10 22H2+, OpenGL 3.3 estimado, O24 pendente), como executar/testar, estrutura, documentação, licenças/créditos e badge do CI; removidas as referências obsoletas a D15/P28, Eastward e save v5. README e AGENTS.md agora indicam `godot_console.exe` nos comandos headless no Windows — o `godot.exe` GUI retorna exit code vazio no PowerShell e mascarava os replays.

**Placeholders visuais refinados:** grama e piso da casa de Sabu agora são texturas tileáveis (sem bolinhas/faixas coloridas), o pergaminho do diálogo perdeu os artefatos das bordas, o retrato do Sabu ganhou manto roxo (N33) e perdeu o selo do canto, e o ícone da Pílula Curativa na hotbar virou uma cápsula pixel art legível. Todos seguem placeholders CC0; os áudios definitivos continuam com o criador (G33).

**Espelho do site/Context7 (G56):** `docs/` atual copiado para o repo `adventure-kitty` (37 documentos, sem `archive/`), `llms.txt` regenerado e espelho verificado em produção (38 entradas, incluindo `decisions.json`). O refresh da fonte no Context7 foi bloqueado pelo limite de 10 dias entre atualizações (última em 27/11/2026) e ficou reagendado para 07/12/2026, após 19:46 (horário de Brasília).

**Repositório:** 62 arquivos `.import` (packs Quaternius, texturas e fonte Cinzel) restaurados do backup pré-filter-repo — removidos por engano na passada de órfãos; os UIDs originais foram preservados.

## 2026-12-06 — Ajustes pós-GATE 0 (feedback do criador)

**Abertura:** texto da narração com revelação 2× mais rápida (`TEXT_REVEAL_SPEED`) — feedback do criador ("os textos passam muito devagar"). A duração total da abertura continua governada pela linha do tempo da câmera (≈198 s); o texto agora termina bem antes de cada corte.

**Tutorial:** o retrato do Sabu agora usa os desenhos do criador (`assets/sprites/sabu_portrait_open.png` / `sabu_portrait_blink.png` — olhos abertos/fechados), alternando com piscar a cada ~3,4 s (fecha por 0,16 s) — mais natural (PD-31 encerrada).

**PD-50 resolvida:** o criador converteu o hover de botões para MP3 (`ui_hover.mp3`, 1,56 KB); o `.wav` foi removido; `ui_theme.gd` e `main_menu.gd` apontam para o `.mp3`; `smoke_flow3d`/menu sem `ERROR: Resource file not found`.

**Docs:** `PENDING_DECISIONS.md` enxuto (só o que está aberto) — as 13 encerradas de junho + 4 linhas de diálogo resolvidas foram movidas para **`PENDING_DECISIONS_RESOLVED.md`** (IDs preservados); `ASSET_REGISTRY` e `INDEX` atualizados.

## 2026-12-06 — Polimento de HUD, feedback de combate e tutorial (G65)

**HUD:** novo **indicador circular de nível (XP)** no canto superior esquerdo (82×82): círculo âmbar `#FFCA52`→`#F59E0B`→`#D97706` (gradiente radial) com borda `#92400E`, anel externo discreto, sombra projetada, brilho superior interno, silhueta de gato preta e número do nível branco (Nunito 900, 18 px) — fiel ao HTML de referência do criador; lê `Player3D.level` **diretamente** (sem estado duplicado) e pulsa (escala+brilho, ~0,35 s) a cada mudança de nível; o som de level-up usa o baú (`chest_open.mp3`). **Layout superior refeito:** corações à direita do círculo na metade superior (crescem para a direita conforme o máximo de vida aumenta); **Crunchies na metade inferior** do espaço ao lado do círculo, **sem fundo escuro**, com "+N" flutuante abaixo do contador por 1,5 s (alfa menor) a cada coleta (baús e inimigos); barra de postura reposicionada para baixo do bloco; **hotbar principal (espada) REMOVIDA** (a espada é visível no modelo; o inventário ganhará um seletor de equipados — PD-54); **hotbar secundária (arco) mantida** (PD-52).

**Progressão:** `add_xp()` passa a aplicar a `PROGRESSION_XP_TABLE` **PROVISÓRIA** (níveis 2–10; acima disso sem progressão até a curva definitiva — O32/PD-40): cada nível concede 1 ponto de habilidade (G22) e emite `level_gained`. Saves antigos são promovidos ao derivado do XP ao carregar (diferença vira pontos; nível nunca é rebaixado). A compra na árvore de habilidades segue **não implementada**; o indicador reage a qualquer mudança de nível por ler `player.level` (PD-53).

**Feedback de combate:** inimigo atingido → branco puro por ~3 frames (0,05 s) + **hit-stop de 0,12 s** (IA/timers param; knockback continua integrando) + **6 linhas de velocidade radiais por 0,25 s** (`CombatFx3D.speed_lines`); inimigo derrotado → **18 linhas radiais** (0,25 s); Neko atingido → corpo **vermelho a ~90%** com flicker e fade em 0,3 s (corações já tinham shake + rachadura — mantido); **spawn de inimigo** → fumaça (núcleo ≈0,6 u + 8 puffs radiais até ≈0,78 u, fade em 0,45 s — `CombatFx3D.smoke_burst`).

**Tutorial:** dica movida para **dentro do card** ("F avançar - ESC pular", fonte menor); avanço pela ação `interact` (F — G46); retrato do Sabu a **2×** (152×192) vazando pela borda esquerda e alternando entre os 2 quadros em ritmo lento (~2,2 s por quadro), não um piscar realista; pergaminho (`ui_dialog_background.png`) marcado como **OFICIAL do tutorial** — o banco de descanso receberá fundo próprio no futuro (PD-55).

**Crunchies:** ícone mantido (peixe oficial D14/D18) com fundo removido na HUD; **substituição por ícone de alta qualidade pendente (do criador — PD-51)**.

**Docs:** G65 (DECISIONS), PD-51..PD-55 (PENDING_DECISIONS), UI_UX/ASSET_REGISTRY/GAME_BALANCE atualizados; `decisions.json` e `CANON_SUMMARY.md` regenerados; testes estendidos (`smoke_flow3d` cobre o nível derivado do XP). **Testes:** unitários, proto3d, fluxo 3D e Novo Jogo verdes; `--quit-after 300` sem `SCRIPT ERROR`. **Playtest manual pendente** (sensação dos novos feedbacks).

**Achado corrigido de passagem:** `hud_3d.gd` tinha `player = player` no `setup()` (sombreamento do parâmetro — o membro nunca era atribuído; barras de postura de inimigo dependiam dele); corrigido para `self.player = player`.

## 2026-12-06 — Áudio MP3, museu de pendências e lote de decisões do criador (rodada 2)

**Áudio:** os **18 áudios procedurais em `assets/audio/**` foram convertidos de WAV para MP3 pelo criador** (mesmo conteúdo, ~90% de redução — ex.: cutscene 2,73 MB → 245 KB). `.wav` removidos do repositório; `.import` regenerados; referências de código/cenas/docs atualizadas (cenas `.tscn` passaram a `AudioStreamMP3`). Menu, abertura e Kirigakure seguem válidos (suítes verdes).

**Combate (PD-15/G64):** atraso de recuperação de postura **0,8 → 1,6 s** (taxa 12/s mantida) — Q4 preservado: quebra no **2º parry perfeito** consecutivo. `POSTURE_RECOVERY_DELAY` em `combat_defaults.gd` (constante compartilhada jogador/inimigo); replay `quebra_postura_2_parrys.json` regravado e verde (substitui `quebra_postura_3_parrys.json`).

**Narrativa (respostas do criador):** **N38** — sachês NÃO desaparecem na morte de Sabu (supersede a cláusula de Q14); **N39** — voltar a Sorypez não resolveria a ameaça de Ryco nem o destino dos sachês (não é impossibilidade de portal; o custo de vitalidade dos portais permanece regra independente); **N40** — Ryco pertence à humanidade (Q15 mantida) mas exclui a si mesmo do alvo do próprio desejo; **N41 (PD-20 parcial)** — Neko recebe o sachê de Sabu no fim do arco de Ourobor (cena da revelação, N28), com Sabu vivo; posse ≠ sucessão (N30); PD-20 segue ABERTA (reinos dos nove sábios; posição/poder de cada um — O31). NARRATIVE/CHARACTERS atualizados (NARRATIVE §3.2, §3.4, §3.5, §3.10, §6.1).

**Documentação viva:** `decisions.json` e `CANON_SUMMARY.md` regenerados; `tools/generate_decisions.py`/`validate_decisions.py` passam a indexar também `PENDING_DECISIONS_RESOLVED.md` (fonte adicional) — validador íntegro.

## 2026-12-06 — Cutscene de abertura v2: GATE 0 respondido e Fase 1 (infraestrutura)

**GATE 0 (respostas do criador):** sem epílogo (fade direto para a casa, ≈3:38); sachê **dourado `#D9A53F`** (G63); Ryco em **contraluz** com reflexo metálico nas próteses; **poderes dourados genéricos**; **SFX mudo** (G51 preservado); tremor sutil 0,02–0,04 m e clarões ≤0,25 de alfa com `reduce_flash`, sem strobe (Q25/AK-063); duração "ótima" (198 s); manequins UAL2 em **resolução cheia, sem decimação** ("o foco é detalhe e fluidez visual/fidelidade"); barra de progresso **por tempo**. Registro completo no storyboard §9.

**Fase 1 (branch `glm/2026-12-06-cutscene-v2`, sem push):** controlador único de timeline (5 atos — 34/32/44/42/46 s; F só completa o texto do bloco; ESC → fade único → casa — AK-147/AK-148); cenários 100% procedurais (`opening_sets.gd`) substituíveis ato a ato na Fase 2; pool de áudio (`cine_audio_pool.gd`); barra de progresso por tempo e `flash_white` com alfa limitado quando `reduce_flash` ativo; **persistência de `accessibility`/`ambience` em `settings.cfg`** (antes só em memória); smoke v2 reescrito (198 s, marcas `music_*`, caminho de pulo) e **bateria completa verde** (unitários, proto3d, cutscene, fluxo 3D, Novo Jogo, `--quit-after 300` sem `SCRIPT ERROR`).

**Achados:** `main_menu.gd` referencia `ui_hover.mp3` inexistente (arquivo real: `.wav`) → **PD-50** (pré-existente, não corrigido nesta branch); vazamentos/avisos do `smoke_proto3d` pré-existentes (exit 0). Pendente: **GATE 1**; depois Fase 2 (assets ato por ato, com spike prévio de export glTF com esqueleto no Blender 5.3).

## 2026-12-07 — Layout da HUD, ícones do criador, remoção de hotbars e PDs resolvidas

**HUD:** círculo de nível reduzido para **64×64** (diâmetro cobre do topo dos corações à base dos Crunchies); posicionado em (14, 26); corações à direita na metade superior; Crunchies na metade inferior sem fundo; **pílulas medicinais movidas abaixo dos Crunchies** (mesmo alinhamento à direita); **todas as hotbars removidas da tela** — principal (espada, já removida em G65) e secundária (arco, PD-52 — Neko ainda não recebeu arco). Barra de postura mantida abaixo do bloco. Código de hotbars deixado como placeholder (_build_hotbars()/_add_frame_with_icon() sem efeito).

**Ícones do criador integrados (07/12/2026):** currency_crunchie_bite.png (512×512, de ssets/temp/) → ssets/sprites/ui_crunchies_icon.png; item_healing_potion.png (512×512, de ssets/temp/) → ssets/ui/hud/pill_placeholder.png. Ambos de alta qualidade, substituindo placeholders antigos. (PD-51 resolvida.)

**Sprites excluídos do repositório (07/12/2026):** MenuButton.png, Container1.png, item_bow.png, ui_hotbar_primary.png, ui_hotbar_secondary.png — não usados em lugar nenhum do jogo. Referências no código removidas (ui_theme.gd, inventory_ui.gd, hud_3d.gd). (PD-12 parcialmente resolvida.)

**PDs resolvidas/descartadas (07/12/2026):** PD-01 (Yarn Spinner descartada — sem necessidade de diálogos ramificados; incompatível com GDScript-only); PD-02 (design do diálogo aprovado); PD-51 (ícones do criador integrados); PD-52 (hotbar secundária fora da tela). Movidas para PENDING_DECISIONS_RESOLVED.md.

**Testes:** unitários, proto3d, fluxo 3D e Novo Jogo verdes; --quit-after 300 sem SCRIPT ERROR. Playtest manual dos novos feedbacks pendente.

## 2026-12-07 â€” CorreÃ§Ãµes de layout da HUD (cÃ­rculo XP proporcional e pÃ­lulas ao lado dos Crunchies)

**CÃ­rculo de nÃ­vel (XpIndicator):** o diÃ¢metro nÃ£o Ã© mais fixo em 64Ã—64. Agora Ã© calculado proporcionalmente Ã  altura vertical ocupada pelos elementos adjacentes (do topo dos coraÃ§Ãµes Ã  base dos Crunchies), usando â‰ˆ85% desse espaÃ§o, centralizado verticalmente e sem ultrapassar os limites. XpIndicator aceita indicator_size configurÃ¡vel.

**PÃ­lulas medicinais:** reposicionadas para logo abaixo dos Crunchies (mesmo alinhamento Ã  direita, parte inferior do HUD), aproximando visualmente consumÃ­veis e recursos do jogador.

**Testes:** unitÃ¡rios, proto3d, fluxo 3D, Novo Jogo e --quit-after 300 verdes.
