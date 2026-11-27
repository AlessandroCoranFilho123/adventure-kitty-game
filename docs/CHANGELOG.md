# Adventure Kitty — Changelog

> **Projeto:** Adventure Kitty
> **Formato:** alterações documentais e de build, por data
> **Versões de jogo:** semantic versioning proposto (RELEASE_PLAN.md 6)

---

## 2026-11-27

### Side task G54 — reestruturação para agentes (registro estruturado, higiene de docs, CI, Godot nativo, cobertura de assets)

- **Registro de decisões:** `decisions.json` (265 registros) + validador + `CANON_SUMMARY.md` (200 canon) — o markdown segue sendo a fonte; correções de fundo: G48 duplicado removido, **G51/G52/G53 e O29 registradas** no DECISIONS (faltavam).
- **Higiene:** `docs/INDEX.md` (uma linha por doc + "ler quando"); `docs/archive/` com README e GLM_REPORT_2026-11-20 movido para lá; `.agentignore` na raiz.
- **Peso de contexto:** `tools/doc_weight.py` — top 5 e total do corpus (~143K tokens).
- **Godot nativo:** warnings GDScript como erro (sem nenhum warning de compilação no corpus; suítes revalidadas); sonda `tools/probe_godot_api.gd` confirma AudioStreamInteractive/Synchronized/Polyphonic e BoneMap/SkeletonProfile em 4.7.2; `docs/ENGINE_API.md` com o dump da extension API.
- **Infra:** `.gitattributes`; CI headless em `.github/workflows/validate.yml`; worktree por sessão (PROJECT_RULES §9.3); markdownlint/cspell/lychee configurados (18 violações corrigidas — 0 issues).
- **Context7:** MCP no workspace (`.zcode/config.json`); repository ID `6fc573dde9684532` (indexação pendente).
- **Assets:** `tools/asset_coverage.py` — cobertura 100% (42 arquivos registrados em ASSET_REGISTRY §2.5.1); gate `--gate` para PD-12/PD-30 (16 não-redistribuíveis).

### Replays adicionais + modelo de XP/economia (G58)

- **+3 replays determinísticos (23 expectativas, todas passando):** `esquiva_iframes` (G19), `bloqueio_puro` (custo 4.0/D2) e `quebra_postura_3_parrys` — **confirma por input real a estimativa §C-25/PD-15 (quebra no 3º parry perfeito consecutivo)**. CI roda todos os `tests/replays/*.json`.
- **`tools/xp_economy_model.py` (PROPOSTO):** curvas por nível (53 pontos/nível 54), oferta por cenário de inimigos e Monte Carlo de 1000 execuções — perda de 5% nunca trava o orçamento (10–15% com mortes casuais); **preço > ganho do reino = grind forçado** — insumo para O32/PENDING §6.

### Input replay determinístico + overlay de debug (G57)

- **`tests/replay/replay_runner.gd`:** regressão de combate em frames EXATOS — input JSON por frame de física, expectativas de estado (G3 end-to-end via input real: parry perfeito = postura de Neko intacta, +20 no inimigo, FLINCHED; imperfeito = custo 3.0 sem flinch). Determinismo verificado (traces idênticos).
- **`tests/replays/`:** `parry_perfeito_basico`, `parry_imperfeito_bloqueio`, `calibracao_ia` (recalibração de frames).
- **Overlay `AK_DEBUG=1`:** `CombatDebugHud` (estado FSM, postura, vida, janela/cooldown do parry, inimigo mais próximo).
- Suíte 8.5 no TEST_PLAN; passo novo no CI; TOOLBOX: os 2 itens de prioridade máxima do criador → FEITO.

### Context7 — fonte pública gratuita (G56)

- **Docs7 descartado:** plano pago para repo privado; tornar o repo público vetado pelo gate PD-12/PD-30.
- **Publicação:** corpus `docs/` (sem archive) espelhado no site público + `llms.txt` (43 docs) — commit `2e0ceb1`.
- **Índice:** libraryId `/llmstxt/adventure-kitty_vercel_app_llms_txt` (~198K tokens, parse completo, consulta verificada).
- **Manutenção:** docs são snapshot — copiar `docs/` para o site + push + refresh da fonte após alterações.

### Rodadas 9–11 (G51–G53) — implementadas em 27/11, registradas no DECISIONS nesta sessão

- **G51:** trilhas novas (`japanese.mp3`/`cutscene.mp3`), aba Acessibilidade (Q25) + bus Ambience + escala de UI, página da Pílula Curativa no carrossel, design da árvore de habilidades enviado (§8 pendente).
- **G52:** sons de hover (`UiTheme.add_button_sounds`) + auditoria documental blocos A/E e B-01..B-14 + fixes D-01..D-03 (LB(9)/RB(10), tecla K do block, snap_2d removido).
- **G53:** carrossel somente-Enter, aba Missões (P10), chips sem indicador de override + popups com tema unificado, AGENTS/README/SKILL (blocos F/G/H).

## 2026-11-21

### Rodada 8 (G50) — vida total no resumo, diálogo e cutscene réplica dos HTMLs

- **Resumo (item 1):** Vida = **corações TOTAIS** (hearts_max, não o HP do momento); **Localização (item 2)** = somente o nome do reino.
- **Diálogo de NPC = réplica do `dialogue.html` (item 3):** moldura escura na base com filete laranja à esquerda (dentro de um HBox — como filho direto do PanelContainer o ColorRect era esticado), chip do falante sobreposto ao topo seguindo a moldura via `resized`, rodapé "F · CONTINUAR ›" com chip de tecla dinâmico; `dialogue_box.tscn` reduzido ao CanvasLayer (UI em código).
- **Cutscene = réplica do `cutscene_dialog.html` (item 3):** letterboxes cinematográficas, legenda centralizada, chip persistente "ESC · Pular cena", "F · AVANÇAR" dinâmico e barra de progresso por atos (`_bump_act`); a dica de 2 s da G46 foi substituída pelos chips persistentes.
- **Corrida (item 7, rodada anterior):** verificado com teclas reais (Ctrl+W → running=true) — o teste do criador falhava por scene-cache do editor (**reabrir o Godot resolve**).
- **Validação:** live 54/54 (1 rodada com 4 flakes de timing conhecidos — passa no re-run), flow ACEITAÇÃO OK, smoke ✓, unitários ✓, headless ✓; probes: diálogo/cutscene/resumo.

### Rodada 7 (G49) — resumo exato, grama do torii e corrida verificada

- **Resumo (Tab) EXATO conforme resumo.html (item 1):** 5 linhas (Vida, EXP TOTAL, Tempo de jogo, Localização, Progresso); valores na segunda coluna do grid alinhados à esquerda (não na borda direita).
- **Grama com colisão ACHADA por query física (item 2):** `Small35` estava DENTRO do collider do pilar direito do torii (a grama escondia o pilar fino → "parede"); movida para (2,95, 13,35). Query física nas 49 peças de vegetação confirma que nenhuma outra toca collider ilegítimo.
- **Correr verificado com teclas REAIS (item 7):** Ctrl (keycode 4194326) + W físico → `running=true` com velocity ×1,45 no jogo real com o settings.cfg atual do criador — o código funciona; o teste dele falhou por scene-cache do editor desatualizado (**reabrir o Godot** resolve).
- **Validação:** live 54/54, flow ACEITAÇÃO OK, smoke ✓, unitários ✓, headless ✓.

### Rodada 6 (G48) — softlock da espada, resumo réplica, prompts dinâmicos, montanhas re-posicionadas

- **SOFTLOCK REAL (item 5):** continuar um save anterior à espada não recriava o baú da mata — agora o baú da espada existe SEMPRE que Neko está sem espada (novo jogo OU load), com objetivo e inimigos escondidos; baú de teste genérico só com a espada obtida.
- **Resumo (Tab) = réplica do `resumo.html` (item 6):** "RESUMO" Cinzel centrado com borda, linhas rótulo→valor (Vida/EXP em laranja-claro), "Voltar" centralizado.
- **Prompts dinâmicos (itens 5/10):** banco com `binding_text` (o tscn tinha "E" fixo); baú já dinâmico.
- **OBJETIVO alinhado (item 4):** RichTextLabel único com baseline comum (o alinhamento da G47 tinha se perdido no restore do hud_3d).
- **Montanhas (item 2):** 60 montanhas (28+32) com jitter reduzido e colliders = raio visual ×1,05 (ombros cobertos); borda interna mínima 111,4 m.
- **Grama (item 1):** probe de penetração confirma NENHUM collider próprio na vegetação — contatos próximos são legítimos (terraço/paredes/troncos visíveis); a colisão relatada era o build anterior (correção da G47 ainda não enviada).
- **KINGDOMS §7 (item 3):** modelo de ficha de reino ganhou a linha "Baús" (Kirigakure fechado — G38).
- **Validação:** live 54/54, flow ACEITAÇÃO OK, smoke ✓, unitários ✓, headless ✓; corrida com teclas REAIS verificada (Ctrl+W → running=true).

### Rodada 5 (G47) — montanhas cel shading, mapa ilustrado, correções de UI e bug de pipeline OBJ

- **Grama com "parede" (item 1) + montanhas (item 2) — mesma causa:** os colliders cilíndricos das colinas invadiam a área jogável (parede invisível em |x|≈90, dentro do bounds ±110). Montanhas REFEITAS via pipeline Blender (`kirigakure_mountains.py`, 3 variantes trabalhadas com paleta da carta ilustrada: rocha/grama/neve + neve nos picos), **cel shading Wind Waker aplicado de fato no mundo** (toon.gdshader com `albedo_color` + outline 0,09), anel COMPLETO de 56 montanhas (26+30, bases sobrepostas, sem frechas) e colliders FORA do bounds (menor borda interna 112,3 m — verificado por probe).
- **Mapa (item 3):** minimapa REMOVIDO do HUD; pergaminho `ui_map_locked` aposentado; aba Mapa do inventário = **réplica do `map.html`** com a arte SVG importada (`assets/ui/map_kirigakure.svg`) + selo/bússola/cartucho como controles Godot.
- **Inventário (itens 4/6/7):** música abafada com o inventário aberto (como na pausa); removidos "ADVENTURE KITTY", "Selecione um item", "Seus itens e recursos" e o rodapé — **"Fechar" no cabeçalho com a função de fechar**.
- **Ajustes (itens 8/9/10/11):** banner OBJETIVO com texto alinhado verticalmente; confirmação de sobrescrita compacta (painel abraça o conteúdo, botões com respiro); prompt dos baús dinâmico (mostrava "E" fixo — agora a tecla real); **correr = Control + movimento** (ação `run_modifier`, Shift volta a ser só esquiva; chip "Correr" remapeável e sem o estilo de madeira do disabled).
- **BUG de pipeline REAL (AK-208):** o writer OBJ escrevia `usemtl` apenas do material[0] — **todos os assets multi-material colapsavam para a PRIMEIRA textura** (as casas renderizavam só com HouseBeam). Writer reagrupa as faces por material e o MTL lista todos os slots; casas e montanhas regeneradas (casas recuperaram as 4 texturas). Reforço do gotcha: renomear OBJ no copy exige corrigir o `mtllib`.
- **Validação:** live **54/54 OK** (1 flake de timing conhecido no dodge do gamepad — passa no re-run), flow ACEITAÇÃO OK (correr re-ancorado a Control+W), smoke ✓, unitários ✓, headless ✓; probes: montanhas com neve/outline, vila com texturas, mapa ilustrado, banner alinhado.

### Rodada 4 (G46) — objetivo no HUD, remapeamento completo, mapa no inventário, cutscene, pausa/inventário réplica

- **Banner de OBJETIVO (item 1):** ao sair da casa de Sabu, "OBJETIVO: Encontre uma espada" aparece no topo da tela por 2 s e some (padrões dos menus: painel escuro + Cinzel/Nunito); `HUD.show_objective()`.
- **Defaults de controles (item 2):** interagir = **F** (era E), inventário = **E** (era R), **usar cura = R**; roda do mouse trava o alvo (Q11 resolvida); WASD/setas, Shift (esquiva), Shift segurado (correr — **já implementado no G37, sem custos, corrida infinita**), Espaço (pulo), Tab (resumo), Esc (pausa) confirmados.
- **REMAPEAMENTO COMPLETO (item 5 — PD-21 resolvida):** Configurações → Controle → páginas por dispositivo com **chips clicáveis** — clicar e pressionar a nova tecla/botão (mouse conta na página de teclado; gamepad aceita botão/eixo); overrides persistem em `settings.cfg` e aplicam no InputMap em TEMPO REAL (`GameSettings.apply_bindings`); dicas do jogo dinâmicas via `GameSettings.binding_text` ("F para interagir" → "J para interagir" na hora); Esc cancela a captura; "Configuração Padrão" por dispositivo (`reset_bindings_for_device`); conflitos não são tratados.
- **Mapa (item 4):** ação `open_map` REMOVIDA (M/dpad↑); o minimapa do HUD fica fixo (sem toggle) e o mapa completo vive na **aba Mapa do inventário** (pergaminho + marcos + ponto de Neko, quadrado centralizado para o overlay mapear com precisão).
- **Cutscene (item 6):** somente a tecla de interagir acelera e ESC pula (clique do mouse/ui_accept não aceleram mais); dica "F para acelerar · ESC para pular" por 2 s (dinâmica) substitui o `SkipHint` fixo do tscn.
- **Pausa e Inventário = réplica dos specs `pause.html`/`inventario.html`:** pausa "Pausado" com Retomar primária/Configurações/separador/Salvar e sair + "ESC · Voltar ao jogo"; inventário com abas Itens/Mapa, grade 5×3, painel de detalhes (ícone/nome/tipo/descrição/quantidade) e footer "ADVENTURE KITTY" — sem assets de madeira.
- **Validação:** live **55/55 OK** (checks do M-toggle removidos; "inventário abre pela ação (E por padrão)"; "Salvar e sair" re-ancorado ao texto do HTML), flow ACEITAÇÃO OK, smoke ✓, headless ✓; probes: banner objetivo, abas do inventário, captura de remapeamento F→J→F com `binding_text` atualizando em tempo real.

### Rodada 3 (G45) — hover sem movimento + tela de slots conforme newGame.html

- **Configurações — "← Voltar para Controle" não se move mais no hover:** o stylebox de hover (StyleBoxEmpty) não tinha as margens de conteúdo do normal e deslocava o texto; regra aplicada a TODOS os botões customizados (hover/focus/pressed preservam as margens do normal — só a cor muda).
- **Tela de slots (Novo Jogo/Selecionar Jogo) redesenhada como réplica do `newGame.html`:** card de título "Selecionar Jogo" + subtítulo, 3 slots empilhados com número em caixa, **seleção por destaque** (borda/barra/fundo laranja + status "Selecionado"; estados "Vazio"/"Salvo"/"Corrompido"), ações "‹ Voltar" / "Iniciar Jornada" (primária laranja; "Carregar" em LOAD/MANAGE) e dica "Selecione um espaço para continuar"; sobrescrita de slot ocupado/corrompido mantém confirmação (D11) e **AK-144 resolvido** — a confirmação agora tem bloqueador de tela inteira.
- **Live 57/57 OK** (checks re-ancorados ao novo fluxo: slot por meta `slot_index` + botão "Iniciar Jornada"); capturas em `build/captures/probe/10..12`; bateria verde (import, unitários, flow ACEITAÇÃO OK, smoke, headless).

### Rodada 2 (G44) — amarelo exclusivo do hover + Configurações réplica exata do settings.html

- **Tela inicial:** o foco não pinta mais as opções de amarelo (`font_focus_color` volta ao branco) — o bug "opção selecionada sem o mouse por cima" vinha do foco residual de cliques e do `grab_focus` ao fechar overlays; amarelo = somente hover, sumindo ao sair.
- **Configurações redesenhadas como RÉPLICA EXATA do settings.html do criador** (substitui a versão intermediária da G43): cards independentes (barra lateral Vídeo/Áudio/Controle + card de título Cinzel centralizado + card de conteúdo com rolagem), select de Resolução com **Automática** + 5 resoluções, **toggle switch** de Tela Cheia (trilha cinza→laranja, botão branco), sliders com acento laranja (grabbers gerados em runtime, sem assets), **"Configuração Padrão" por aba**, cartões Teclado/Mouse e Controle abrindo páginas de ligações por dispositivo com **chips amarelos** (valores reais do InputMap — display-only, PD-21) e "← Voltar para Controle"; **nenhum asset de madeira** — todo controle em StyleBoxFlat próprio (escala: HTML px ÷ 2, base 640×360).
- **Defaults conforme o HTML:** Tela Cheia LIGADA e Resolução Automática (só para novas configurações; `settings.cfg` existente é preservado).
- **BUG REAL de binding (descoberto no redesign):** o lock-on no gamepad apontava `button_index 7`, que neste runtime (4.7.2) é **L3** — JoyButton: LSTICK=7/RSTICK=8/LB=9/RS=10, ordem DIFERENTE da documentada. Corrigido para **8 = R3**, conforme D6/CONTROLS §4/settings.html.
- **Live de aceitação 57/57 OK** (check AK-204 no "← Voltar"); capturas por página em `build/captures/probe/` comparadas contra o HTML; bateria completa verde (import, unitários 3 suítes, smoke, flow ACEITAÇÃO OK, headless sem SCRIPT ERROR).

### Lote G43 — UI (pausa/configurações/menu), áudio (buses, ciclo de faixa, abafamento), HUD e mundo (colinas, telhados, colisores)

- **Menu de pausa (G43/AK-141):** agora **Retomar / Configurações / Salvar e Sair**; rótulo "Slot atual: N" removido (mensagem só para erro de save); sinal `summary_requested` removido (Resumo segue via Tab); **Configurações abre como overlay dentro da pausa** (mesmo padrão AK-204 do menu); música da região segue tocando **abafada** com a pausa aberta (`GameSettings.set_music_muffled`: dip −4 dB + passe-baixa 900 Hz no bus Music).
- **Configurações redesign (spec settings.html do criador):** painel com **menu lateral Vídeo / Áudio / Controle**; título branco sem contorno; **Vídeo:** Resolução (4 opções 16:9, PROVISÓRIO) + Tela cheia; **Áudio:** sliders Master/Música/SFX (0–100%); **Controle:** sensibilidade, inversão Y e cartões **Teclado e mouse / Controle** com ligações lidas do InputMap (**display-only** — PD-21); **Restaurar padrão** atualiza os controles in-place; aviso "As opções são salvas automaticamente." removido (persistência implícita em `settings.cfg`).
- **Áudio estrutural (AK-080 parcial):** buses **Music/SFX** criados por `GameSettings.ensure_audio_buses()`; tema do menu e música de região no bus Music; `SfxPlayer`/`EventSfx`/hover no bus SFX; `apply_all()` no boot do menu aplica vídeo/áudio salvos (resolução/tela cheia).
- **Música de região (G43):** `RegionMusic` toca a faixa **POR INTEIRO** (`loop=false`), cooldown de **30 s** em silêncio e recomeço com fades; geração-guarda contra recomeço duplicado; tema de Kirigakure em **−6 dB**; o nó roda em PROCESS_MODE_ALWAYS para a música sobreviver à pausa (abafada).
- **HUD (emenda à G41):** texto "POSTURA X / 60" removido — barra com marcas, alerta >75% e quebra permanecem.
- **Menu principal:** opções com fonte maior (9→13 design px) e coluna centrada por grow BOTH — "Selecionar Jogo" no **meio vertical exato**.
- **Mundo de Kirigakure:** 24 montanhas-cone substituídas por **24 colinas** (esferas achatadas em 2 anéis, paleta japonesa musgo→névoa) com **StaticBody + CylinderShape por colina** (não escaláveis); **bug real corrigido:** os colisores das 10 casas tinham `size` DUPLICADO no .tscn (a linha gigante vencia no parser — colisores de 10,87×8×15) e as casas tinham `rotation.y` duplicado; agora os colisores justos da N33 (4,6×2,5×3,2 etc.) valem de fato.
- **Telhado das casas corrigido:** os taludes subiam para fora (beiral acima da borda interna — "V" invertido, confirmado numericamente); gerador corrigido (sinal da rotação + centro no vão cumeeira→beiral) e 3 variantes regeneradas (validador PASS 3/3: largura/altura/pivô/tris).
- **Correção de pipeline (Blender 5.3):** `transform_apply(scale=True)` também assa `location` (default) e `_finish()` re-seta `obj.location` → posições DOBRADAS no `join_all`; `add_box` agora assa somente a escala (`location=False, rotation=False`) e `join_all` força `view_layer.update()` antes de ler `matrix_world` (matriz vencida para objetos com transformação crua).
- **Documentação:** DECISIONS G43 (+ emendas à G41/G36), AUDIO_BIBLE (ciclo de faixa, −6 dB, bus Music, abafamento), UI_UX (pausa, Configurações §9, tabela de telas), TEST_PLAN (live 57/57), TECHNICAL_AUDIT (AK-141 CORRIGIDO, AK-080 CORRIGIDO parcial, AK-205 SUPERADO pela G43).
- **Live de aceitação re-ancorada à G43: 57/57 OK** — check AK-204 passou a procurar o OptionButton da aba Vídeo (a tela padrão das novas Configurações não tem slider); os 2 checks do fluxo Resumo-sobre-a-pausa (AK-205) foram removidos com o botão; a seção da pausa valida o novo menu (foco AK-023, Esc AK-021, Salvar e Sair).

### Sessão C 2.7 concluída (commits 43d3c7b/d2a7c79)

- **Live re-ancorada ao mundo G38: 59/59 OK** — gate baú→tutorial inserido antes das seções de combate/UI (inimigos só voltam após o tutorial, que pausa o jogo), movimento em terreno livre, baú 9c com baú de teste dedicado; o travamento no skip do carrossel era colisão de variável no escopo do teste, não bug do carrossel.
- **FASE 3 (3.1–3.6):** cargas de cura, descanso/respawn, postura G16, golpe carregado + arco, pulo, progressão (tabela de XP) — constants provisórias centralizadas em `combat_defaults.gd`; save v5 com migração v4→v5.

## 2026-11-17

### Narração oficial v2 da cutscene (N32 — criador) + revisão literária

- **DIA-02 encerrado:** o criador reescreveu `opening_narration.tres` (5 blocos); revisão do agente aprovada com correções aplicadas: "maligno" (acento), "as posições de sábios", concisão nos blocos 2 e 4 (sem mudar sentido), e queda dos nove reformulada ("um após o outro, nove dos dez sábios foram derrotados" — mescla das duas formulações do criador).
- **Deltas de canon (N32):** queda dos nove = derrota em batalha ao longo de anos de guerra (atualiza "peso dos próprios poderes" da v1.1); objetivo de Ryco revelado na abertura (mistério abandonado); nomes dos anciões permanecem canon mas não são mais narrados.
- **Cutscene:** será refeita do zero contra a nova narração (cenas da v1.1 marcadas HISTÓRICAS em OPENING_CUTSCENE.md v1.3 §0; atos 6–8 mudos temporariamente). Cutscene 8 atos revalidada após as edições.
- **Pipeline de assets (Fases 0–1 do PROMPT visual):** criados `docs/asset_production/DIAGNOSTICO_VISUAL.md` (iluminação/materiais pesam mais que modelagem) e `docs/asset_production/ASSET_BACKLOG.md` (inventário A/B/C com canon citado) — aguardando aprovação do criador para a Fase 2 (guia de estilo).
- Correção técnica: cabeçalho `load_steps` do .tres sincronizado (stale da era de 7 blocos — `b3a06e9`).

### Menu no spec do criador + novo tema + varredura documental + FASE 5 iniciada (19/11/2026)

- **Menu conforme `assets/temp/index.html` do criador:** botões menores (9/19 design px), texto centralizado, coluna vertical central à direita; hover = **amarelo + som (glow removido)**; foco pinta amarelo (focus-visible); título sobre **placa cinza translúcida** (sem sublinhado).
- **Novo tema da tela inicial** (`Tela inicial.mp3`, 2:24): substitui o anterior; loop toca a faixa INTEIRA; fade-in 1,8 s; pasta temp removida.
- **Varredura documental:** ROADMAP (PR19 resolvido; bloqueio da Vertical Slice atualizado), TEST_PLAN (live 51 checks + re-ancoragem pendente), TECHNICAL_DESIGN §16 (renderer CONFIRMED/Q19), AUDIO_BIBLE (tema novo), STYLE_GUIDE §5 CONFIRMED, ITEMS 3.4 (formato do sachê — N33), BLENDER_PIPELINE/THIRD_PARTY_LICENSES/ASSET_BACKLOG (refs a arquivos removidos sincronizadas); **PD-36/37/38 criadas**.
- **FASE 5 iniciada:** 3 variações de proporção de Neko (blockouts com a paleta oficial) para ESCOLHA do criador — `tests/pilot_neko_variants.tscn`; posições das 10 casas ajustadas (spacing ≥8 m).

### FASE 4 — 10 casas de Kirigakure reconstruídas com texturas (A-08/N33)

- **3 variantes machiya paramétricas** (`tools/blender/assets/kirigakure_houses.py`: worker 3,6 m / shop 4,2 m / grande 4,6 m — piso, paredes com porta/janelas, oitões, telhado de 2 taludes + cumeeira) — **validador PASS** (~84 tris por casa; pivô na base; frente −Z).
- **Texturas do kit Pixel Fantasy (CC0)**: 4 crops tileáveis (`house_wall_wood/plaster/roof_tiles/beam_wood.png`) aplicados via **map_Kd no MTL** — o writer OBJ da lib ganhou **UVs (vt) com escala ~1 tile/1,5 m**.
- **Correções estruturais na lib (bug classes inteiras):** (1) `join_all` não deletava as peças-fonte — **todos os OBJs anteriores tinham geometria DUPLICADA** (partes + cópia unida); re-exportados: espada, torii, cajado, cinta; (2) o writer não escrevia `mtllib` — os materiais não resolviam; (3) **índice de UV fora dos limites** (f-line somava +1 sobre índice já 1-based — `valid=false` no import) — corrigido; (4) vistas com alvo explícito.
- **Integração: 10 casas na vila** (4 worker + 3 shop + 3 grande; posições PROVISÓRIAS) — assemblies antigos removidos; **colisores JUSTOS ao corpo** (3,6×2,35×2,8 etc. na altura das paredes — antes: caixas em y 4.07 flutuando).
- **Correção de altura:** telhado 32°→26° (total 3,4–3,7 m); faixa do validador recalibrada (3,1–3,8).
- Validação: import ✓, smoke_newgame_flow ACEITAÇÃO OK ✓, smoke_proto3d ✓, menu headless 0 SCRIPT ERROR ✓, captura da vila `build/captures/pilot/05_vila_casas.png`.

### FASE 4 — Torii vermelho + cajado e cinta de Sabu (pipeline, 18/11/2026)

- **Torii vermelho** (`tools/blender/assets/torii.py`): myōjin simplificado (pilares com leve inclinação, nuki, gakuzuka, shimaki + kasagi com pontas erguidas, bases de pedra); valida 3,76 m × 3,30 m / 824 tris ≤3000; prova toon em `build/captures/pilot/03_torii_toon.png`. Locação (quantidade/onde) permanece OPEN (N33 — mapa não pronto).
- **Cajado-bengala de Sabu** (A-11: madeira simples, ponta em espiral — dois anéis sobrepostos ao topo, 1,06 m) e **Cinta com 1 frasco verde** (A-12: faixa achatada pendurada + dobra + frasco), em `tools/blender/assets/sabu_staff_sash.py`. Ambos **sem bevel** (sub-pixel em prop pequeno — o outline do toon define as arestas; registrado no script). Prova: `build/captures/pilot/04_sabu_kit_toon.png`.
- **Refino da lib:** `render_review` aceita vistas com **alvo explícito** (3-tuplas nome/câmera/alvo) — props pequenos/privados de enquadramento corrigidos.
- Ambos os assets: pivô na base, frente −Z, paleta do guia, validador PASS; fotos em `build/blender_review/`.

### FASE 4 — Espada Comum reconstruída pelo guia de estilo (cel shading WW)

- `tools/blender/assets/common_sword.py`: reconstrução da Espada Comum pelo STYLE_GUIDE (paleta Metal: lâmina #B9C0C6, guarda #5F6870, cabo dourado #D9A53F; lâmina encorpada WW; bevel; pivô na empunhadura; frente −Z — convenção do WeaponPivot preservada). Validador: 1,00 m / 936 tris (≤1500) / paleta / escala — PASS.
- Loop de crítica com fotos próprias de arma (perfil/lado oposto/diagonal/topo/close da guarda): `render_review` da lib ganhou `views` e `scale_ref_pos` paramétricos (objetos não verticais).
- Export: OBJ (fallback — o addon glTF do 5.3 falhou nas 3 combinações de flags; lib tenta glb→obj automaticamente). `common_sword.obj` substitui o glb no WeaponPivot (`player_3d.tscn`: PackedScene → Mesh); glb antigo removido; script antigo (`export_common_sword.py`) removido pelo novo.
- Prova toon+outline no Compatibility: `tests/pilot_toon_sword.tscn` → `build/captures/pilot/02_espada_toon.png`.
- Validação: import ✓, smoke_newgame_flow ACEITAÇÃO OK ✓, smoke_proto3d ✓ (a espada nova carrega no fluxo real).

### Refinamentos do menu + telas minimalistas + varredura de assets órfãos (G40 — criador, 18/11/2026)

- **Título:** duas linhas — "Adventure" branco / "Kitty" laranja (recuo próprio), **sem contorno preto**, menor (30 px) e **com sublinhado**; subtítulo e "protótipo técnico · Godot 4.7.2" removidos; **nenhuma opção nasce pintada como selecionada** (sem foco inicial; foco de teclado fica neutro).
- **Telas de slots/configurações:** painel **cinza arredondado no centro** (sem dim de tela cheia — os cantos mostram a tela inicial), cartões e botões minimalistas no mesmo idioma do menu.
- **BUG corrigido:** o overlay de Configurações não era liberado ao fechar (ficava morto sobre o menu restaurado — mesmo padrão do AK-100 dos slots); `queue_free` no fechamento + **check de regressão** na suíte de aceitação.
- **VARREDURA DE ASSETS ÓRFÃOS (limpeza pesada):** ~2.240 arquivos removidos (**~305 MB**): kit Medieval Village inteiro (PD-14 encerrada pela remoção), módulos/presets não usados dos packs (nature 68→23, furniture 156→13 em uso, pixel fantasy só os 3 assemblies), sprites de UI não usados (RoundMenuButton/SquareMenuButton/Map/Setting menu), pesos de fonte duplicados/não usados (restam Cinzel-Bold + Nunito variable + licenças OFL/README), pasta `assets/ui/fonts` obsoleta. Whitelist por referências reais com fechamento de URIs dos .gltf; **validação completa verde** (import, unitários 3/3, smoke_proto3d, smoke_newgame_flow ACEITAÇÃO OK, cutscene).
- **Incidente documentado:** a primeira varredura (blacklist por strings, com bug de separador `/`×`\` na comparação) deletou assets EM USO — restaurados pelo Git (`git checkout --` seletivo) antes de qualquer commit; a versão final é whitelist por categoria com verificação de críticos antes/depois.

### Menu oficial minimalista (G40) + Blockbench adotado + STYLE_GUIDE aprovado (criador, 17/11/2026)

- **Fundo do menu = imagem oficial do criador** (`assets/ui/main_screen.png`) com **vinheta + blur nas bordas respirando** (sobe e desce no tempo — `assets/shaders/menu_background.gdshader`, 8-tap radial). O backdrop 3D procedural do menu foi REMOVIDO.
- **Interface minimalista (G40):** botões **somente texto na lateral direita** (sem background de madeira), hover com **glow radial partindo do meio** (fade 0,14 s) + **som de hover** (`ui_hover.mp3` — Options.mp3 do criador), foco inicial aceso (mesmo feedback). Áudio do tema: **alvo −8 dB + fade-in 1,8 s começando zerado**.
- **Blockbench CONFIRMADO** (instalado pelo criador em `C:\Users\Alessandro\AppData\Local\Programs\Blockbench`; GPL-3.0 verificada) — fluxo documentado em **`docs/BLOCKBENCH_PIPELINE.md`** (Blender forma → Blockbench pinta → Godot ilumina); ART_BIBLE §7/SKILL.md atualizados.
- **STYLE_GUIDE v1.1 CONFIRMED** (todas as 5 perguntas §10 respondidas: paleta ✓ outline ✓ orçamentos ✓ Blockbench ✓ caminho ✓) — **Fases 3–4 liberadas**.
- Validação: import ✓, menu headless 0 SCRIPT ERROR ✓, smoke_newgame_flow ACEITAÇÃO OK ✓, smoke_flow3d SMOKE OK ✓, live com captura do menu novo ✓.

### Pipeline de assets Fase 2: STYLE_GUIDE + piloto lanterna de pedra (PROPOSED — aguarda aprovação)

- **`docs/asset_production/STYLE_GUIDE.md`** (Fase 2 do PROMPT visual): linguagem cel shading Wind Waker (G39), paleta hex por categoria, regra de materiais (1–3 por asset, flat), orçamentos de triângulos (prop pequeno ≤600 etc.), convenções (nomes, frente −Z, pivô na base), regras de silhueta/legibilidade de combate — **PROPOSED, aguardando aprovação escrita do criador**.
- **Pipeline em `tools/blender/`**: `lib_ak.py` (reset, materiais da paleta, primitivas, bevel, join via bmesh — o `bpy.ops.object.join` falha sem contexto de janela no 5.3 —, validador, export glb→fallback OBJ, render de revisão com 4 ângulos + close + silhueta + manequim 1,80 m) e `assets/stone_lantern.py` (reprodutível).
- **Piloto aprovado pelo validador**: lanterna de pedra 1,63 m, **572 tris** (≤600), origem na base, paleta do guia; 4 iterações do loop de crítica (silhueta/coluna/telhado/janelas/triângulos). Fotos: `build/blender_review/stone_lantern/`.
- **Prova do toon no Compatibility**: `assets/shaders/toon.gdshader` (2 bandas) + `outline.gdshader` (inverted hull) aplicados ao piloto — screenshot `build/captures/pilot/01_piloto_toon.png`; import sem erros.
- Registado no ASSET_REGISTRY (piloto + shaders, origem: scripts do projeto).

### Estilo visual OFICIAL + respostas do backlog (G39/N33 — criador)

- **G39: cel shading inspirado em The Legend of Zelda: The Wind Waker = técnica de estilo OFICIAL** (encerra O26): toon shading em bandas + outline, cores saturadas, **sem chibi** (escala humana G14 preservada); shader toon próprio no Compatibility (sem migração — Q19). ART_BIBLE/SKILL.md atualizados.
- **N33 — detalhes visuais canon:** Neko (sem roupa; bainha na cintura lado esquerdo — destro; focinho preto; barriga laranja claro), Sabu (cansado/velho, ~1,75 m, capuz, acento ao lado do roxo, símbolos abstratos), arco nas costas ~1,5 m, cajado de madeira com ponta em espiral, cinta com 1 frasco verde, sachê tipo "pacote de Whiskas", portal oval azul escuro, 10 casas em Kirigakure (corrigir colisores errados; texturas CC0 a selecionar pelo agente), torii vermelho (locação OPEN), baú mantém o visual atual.
- **Regra permanente registrada (SKILL.md workflow):** toda instrução do criador gera atualização documental na MESMA rodada.
- **Lote de Environment APROVADO** (diagnóstico §2 — casa/menu/Kirigakure) para rodar antes das Fases 2–4; Fase 2 (STYLE_GUIDE + piloto lanterna) autorizada a propor.

## 2026-11-16

### Kirigakure completa: 7 baús, parkour, santuário do boss e minibosses (G38)

- **7 baús no reino** (G38): Espada Comum (mata — G35), 5 Crunchies (parkour de pedras flutuantes ao sul sobre água — cair respawna no início; PROVISÓRIO até nadar G32/PD-34), 10 Crunchies (atrás de uma casa), 15 Crunchies (3 monstros surgem no spawn após o 1º descanso; baú trancado que desespawna 3 s após aberto), 1 Chave (3 inimigos), 1 Chave Especial (miniboss) e 50 Crunchies (miniboss a oeste). Sistema de baús estendido: `reward_crunchies` (moeda direta — Q7), `locked`/`unlock()` e `banner_text` (chest.gd).
- **Santuário do boss ao norte** modelado por script Blender (`tools/blender/build_sabu_sanctuary.py` → OBJ+MTL manual; o addon glTF do 5.3 continua quebrado) com colisores Godot-side (terraço, rampa, muros com vãos, altar). Orquestração (`scripts/world/sanctuary.gd`): entrar fecha a entrada → 3 inimigos → baú da Chave → porta 2 → miniboss → baú da Chave Especial → porta do boss; morrer reseta tudo (arena chama `reset()`).
- **Minibosses (Q18)**: `set_miniboss()` no inimigo (vida 90, escala 1,35, dano ×1,5 — PROVISÓRIO PR10, centralizado em combat_defaults; ataques próprios PROPOSTOS — PD-33).
- **Correções estruturais encontradas pela suíte:** (1) handlers conectados com `.bind()` ao signal `opened(reward_name)` recebiam 2 argumentos e falhavam silenciosamente (santuário, baús do mundo e baú pós-descanso) — assinaturas corrigidas; (2) **tween de sentar/levantar brigava pela posição** — o tween de sentar congelava com a pausa do menu do banco e o de levantar pousava Neko de volta no banco, sobrescrevendo teleportes (respawn incluído): tweens de assento agora são membros matados na troca de estado, o de sentar é imune à pausa (TWEEN_PAUSE_PROCESS) e `cancel_seat_tween()` existe para teleportes programáticos.
- **Save v4 fica do commit anterior (G37); sem migração** — saves todos novos (decisão do criador).
- **Documentação:** DECISIONS G38; PD-33/34/35 abertas; GAME_BALANCE §4 (miniboss + recompensas); TEST_PLAN suíte 6; ASSET_REGISTRY (santuário).
- **Validação:** bateria headless verde — import, unitários 3/3, smoke_proto3d, smoke_flow3d, **smoke_newgame_flow ACEITAÇÃO OK (18 checks, incl. santuário completo 2 fases e corrida G37)**, cutscene 8 atos, menu sem SCRIPT ERROR.

### Piloto de modelagem por script — Espada Comum em Blender (PR19 confirmado)

- **Blender 5.3 instalado pelo criador**; novo fluxo de props: scripts Python versionados (`tools/blender/`) executados headless (`blender --background --python`) exportam glb direto para `assets/environment/props/`.
- **Piloto: Espada Comum** (`common_sword.glb` — punho/guarda/lâmina/ponta com materiais metálicos; ~0,95 m): substitui os meshes procedurais no WeaponPivot do player (`SwordBlade/Guard/Grip` ocultas; swoosh e animação preservados) — verificado em screenshot.
- **PR19 → CONFIRMED/IMPLEMENTADO** (DECISIONS): modelagem por script cobre props/hard-surface; orgânico/personagens seguem modelagem própria (Q20).

### Viajar (fast travel), persistência v3 e fades de região (G36 — respostas do criador)

- **"Viajar" implementado no menu do banco (PD-32 resolvida):** painel no estilo Sekiro — reinos à esquerda, pontos desbloqueados à direita (ex.: Kirigakure → "Floresta de Kirigakure"); **só pontos desbloqueados aparecem** (o desbloqueio pelo E é o que libera o teletransporte) e **o ponto atual aparece bloqueado**; viajar levanta Neko direto no destino. Registro de pontos: REST_POINTS (`rest_menu.gd`) — novos bancos entram conforme criados.
- **Persistência v3 do save (SAVE_VERSION 3):** `player.has_sword`, `world.map_unlocked` e `world.rest_points` persistidos — espada, desbloqueio do mapa e pontos de descanso sobrevivem a load (fecha a lacuna G30 apontada); migração v2→v3 com defaults (espada equipada, nada desbloqueado). SAVE_SCHEMA.md atualizado.
- **Fades de música:** novo `RegionMusic` (`scripts/core/`) — fade-in suave ao começar e fade-out antes de qualquer troca de cena (mundo ↔ casa ↔ menu sem cortes secos; resposta ao feedback do criador sobre reinício de faixa).
- **Testes:** smoke_newgame_flow cobre painel de viagem (ponto atual bloqueado), ESC volta ao banco e a persistência v3 (espada/mapa/pontos no save re-lido) — ACEITAÇÃO OK; bateria headless verde (unit 3/3, smoke 11/11, fluxo, cutscene 8 atos, menu 0 SCRIPT ERROR).
- **Vila de Kirigakure:** 3 casas montadas com os assemblies pré-prontos do kit (casa de Sabu atrás do spawn, casa de trabalhador e loja ladeando a trilha — placeholders legíveis, com colisores); LEVEL_DESIGN/KINGDOMS detalhes permanecem OPEN.
- **Inimigos retornam pós-tutorial:** na fase de abertura as transforms originais dos inimigos são guardadas e eles são removidos; ao terminar o carrossel de combate são recriados nas mesmas posições (o mundo volta a ter monstros — G36).

### Banco de descanso, casa mobiliada e tema da região (G36/N31 — criador)

- **Novos assets do criador integrados (staging excluído):** `1.jpg` → `assets/environment/kirigakure/sabu_house_floor.jpg` (piso da casa, tiling 4×3); `Kirigakure.mp3` → `assets/audio/music/kirigakure_theme.mp3` (tema da região em loop no mundo E na casa); **pacote de mobília 3D** (156 gltf + bins + atlas T_Trim_*) → `assets/environment/furniture/` — proveniência a confirmar (PD-30; sem licença/readme no pack).
- **Casa de Sabu mobiliada:** mesa grande com castiçal e poções, cama, cabideiro/armário com pergaminhos, estante com livros, vaso e lanterna acesa sobre a mesa (Kirigakure).
- **Banco de descanso ("ídolo do escultor" — G36):** surge perto do baú junto com a dica pós-tutorial ("Quando se sentir cansado, pode usar o banco para descansar" — não obrigatória, fecha com E); interagir → animação rápida de sentar → menu **Descansar / Árvore de habilidades / Sair**; Descansar segue G25 (vida + auto-save; cargas da cura ainda não aplicáveis); Árvore abre o **visualizador de leitura** (30 habilidades D20 com custos; compra/efeitos OPEN); fora da abertura o banco é mobília fixa do mundo.
- **Minimapa desbloqueado na primeira interação com o banco:** vista 2D de topo sobre o pergaminho com marcos fixos e **ponto laranja = Neko** (G36 refina G28 para este primeiro ponto).
- **Testes:** smoke_newgame_flow estendido (dica → banco → sentar → menu → árvore → minimapa → sair; Descansar cura e salva após Continuar) — ACEITAÇÃO OK; bateria headless verde (unit 3/3, smoke 11/11, fluxo, cutscene 8 atos, menu 0 SCRIPT ERROR).
- ~~Pendências novas: PD-32 (fast travel ausente no menu do banco — G25/G27);~~ resolvida no mesmo dia (Viajar implementado) · desbloqueio do mapa/espada não persistidos (lacuna G30) → **persistidos na v3 (16/11)** · ~~proveniência do pacote de mobília (PD-30)~~ **resolvida: Fantasy Props MegaKit (Standard), @Quaternius, CC0 1.0** — licença preservada em `docs/licenses/assets-3d-pack/quaternius_fantasy_props_megakit_standard_license.txt` e registrada em ASSET_REGISTRY/THIRD_PARTY_LICENSES (PD-30 segue aberta só para os assets ainda sem origem).

## 2026-11-15

### Documentação — sincronização documental (auditoria documental, lotes A1–I)

- **A1 (autorização explícita do criador):** `PROJECT_RULES.md` §2 — `docs/decisions/DECISIONS.md` inserido na hierarquia imediatamente abaixo das decisões do criador, com a regra de propagação ("uma decisão só é considerada propagada quando todos os documentos que a mencionam foram atualizados ou receberam banner `SUPERSEDED POR <ID>`"); §3.2 — estado `BLOCKED` adicionado à tabela e a menção a `APPROVED` (inexistente na tabela) substituída por `CONFIRMED`.
- **Lote B (C-01):** PRODUCT_DEFINITION §6.4 e GDD §2.2/§12.2 corrigidos para "sachê conforme N25/Q13 — nem todo reino possui" (os demais trechos citados pela auditoria já estavam corrigidos).
- **Lote C:** "melhorias de vida" removida das listas de loja (G13 — a vida só sobe por minibosses); perda na morte agora é "exatamente 5% do carregado (G23)" em GDD/ITEMS/LEVEL_DESIGN/DECISIONS (G7); registro de assets corrigido para o nome real `Kibble.png`; exemplos de ID na documentação passam a `item_crunchies` (chave de save `kibble` preservada — D14/A3).
- **Lote D:** dano residual 0% (Q2), cooldown 0,5 s adotado (Q1 — playtest só para ajuste), Pílula Curativa sem OPENs remanescentes (Q5), ataque carregado/arco/tipos de dano conforme Q10/Q9; estimativa de quebra de postura do inimigo registrada em GAME_BALANCE §8 (divergência de Q4 → PD-15; Q4 não alterado).
- **Lote E:** bloco Comercial do SCOPE §12 e preço do PRODUCT_DEFINITION §2.1 marcados SUPERSEDED POR D15; ROADMAP Fase 10 completado; RELEASE_PLAN ganhou seção de reversibilidade; redação neutra sobre o site (WS-000) em NARRATIVE/RELEASE_PLAN/WEBSITE_FUTURE_IMPROVEMENTS.
- **Lote F:** OPENs vencidos fechados em ACCESSIBILITY (dedupe + G29/D6), KINGDOMS (G27), GDD (§3.2/§19/§20/§22.2/§26 + 11.5/11.7/16.3), PRODUCT_DEFINITION §16, TECHNICAL_DESIGN §21 (renderizador CONFIRMED Q19; autoloads reais = só SaveManager — PR9 conforme) e DECISIONS PR4.
- **Lote G:** ASSET_REGISTRY §2.0.2/§2.1.1/§2.5/§2.6 criados (sprites de autoria confirmada, MP3s de eventos, packs 3D, política Q20); THIRD_PARTY_LICENSES conferida contra os arquivos de licença reais (UAL = modelos por @Quaternius; Nature Kit 2.1 = Kenney; 176 módulos medievais sem origem comprovada — PD-14); copyrights das fontes conforme os OFL.txt reais.
- **Lote H:** criados `docs/CONTROLS.md`, `docs/GLOSSARY.md`, `docs/CAMPAIGN_BEATS.md` e `docs/SAVE_SCHEMA.md` (somente conteúdo CONFIRMADO; resto OPEN/PD).
- **Lote I:** DECISIONS — G34 reescrito em linha válida (referência G11→T3), Q1–Q17 movidos para a nova seção 2.6, índice Q18–Q26, PR19/PR20 em ordem, D14 com coluna Fonte; CHANGELOG reordenado cronologicamente + backfill 08–09/11 (L0/L1/L4/D7/D1–D13) com hashes reais do `git log`, "Registered"→"Registrado", nota de correção da "cena principal"; OPENING_CUTSCENE sem o rodapé obsoleto e com typos corrigidos fora das narrações; TEST_PLAN consolidado numa lista única + classificações do COMBAT_GATE no §4; ENEMIES 8.1 reposicionada; ROADMAP Fase 0 marcado com evidências e smoke 8→11; PENDING com PD-12..PD-29.
- Verificações de leitura (sem alteração de código): autoloads = só `SaveManager` (PR9 conforme); renderizador Compatibility confirmado; pausa tem "Salvar e Sair" e "Menu Principal" sai sem salvar/confirmação (C-26 — relatado, não corrigido); protótipo usa 10 XP e postura de inimigo 40; nenhum uso de "kibble" fora da chave legada; sem `export_presets.cfg`, sem ícone de projeto e sem `.gitattributes` (AK-083).

### Assets — integração do staging do criador (assets/temp/ → estrutura definitiva; pasta temp excluída)

- **Renomeação para o padrão do projeto (snake_case):** `grass_assets.png` → `grass_kirigakure_ground.png`; `TelaInicial.mp3` → `main_menu_theme.mp3`; `treasure-chest.glb` → `treasure_chest.glb`; `fallen-woodland-oak-log.glb`/`hollow-veteran-oak-stump.glb` → snake_case; `Dialog.png` → `ui_dialog_background.png`; pasta `pixel-fantasy-modular-home-kit/` → `pixel_fantasy_modular_home_kit/` (arquivos internos do kit mantêm os nomes originais — proveniência).
- **Tema do menu** (`assets/audio/music/main_menu_theme.mp3`): loop no menu principal (`main_menu.gd _setup_menu_theme`); encerra ao entrar no mundo (novo jogo/continuar) ou ao sair — a troca de cena libera o nó.
- **Baú real** (`assets/environment/props/treasure_chest.glb`): substitui os meshes procedurais em `chest.tscn`; a tampa é o nó `ChestLid` do GLB (origem na dobradiça) — mesma animação/fluxo de interação; colisão ajustada ao modelo.
- **Decoração de Kirigakure:** 2 instâncias do tronco caído e 2 do toco em `kirigakure_environment.tscn` (sem colisão por enquanto — pendência de medição/ajuste).
- **Chão de Kirigakure:** `grass_kirigakure_ground.png` como albedo do `grassmat` com tiling 16×16.
- **Fundo de diálogo pergaminho** (`ui_dialog_background.png`): DialogueBox e Barra do Cronista passam a usar o pergaminho do criador (textura esticada proporcionalmente ao painel — o 9-slice deformava os furos do desenho) com texto em tinta escura (a estrutura OoT — nome no canto superior esquerdo, texto centralizado — é mantida); PD-02 atualizada para aprovação da composição final.
- **Kit modular de casas** (`pixel_fantasy_modular_home_kit/`, CC0 comprovado pelo LICENSE.txt do pack): movido para `assets/environment/buildings/` — montagem das casas continua pendente de level design.
- **Proveniência:** registrada em ASSET_REGISTRY §2.0.3/§2.5 e PD-30 (autoria original a confirmar arquivo a arquivo; kit = CC0 comprovado). `assets/temp/` excluída e adicionada ao `.gitignore` como padrão de staging futuro.

### Diálogo oficial da casa + fluxo de abertura da campanha (G35/N31)

- **house_intro.tres OFICIAL (DIA-01 resolvido):** roteiro de 10 falas entregue pelo criador (editado direto no .tres); fixes mecânicos sem tocar no texto criativo — escape das aspas internas da fala 8 (quebrava o parse do .tres) e "pacifico"→"pacífico". Canon registrado em DECISIONS N31 (portal de Sorypez exclusivamente por poder de sachê — o do portador atual ou o desejo dos 10; dispositivo de comunicação entregue por Sabu).
- **Fase de abertura implementada (G35):** fim do diálogo → controle de Neko dentro da casa (colisões, porta com gatilho de saída); sair pela porta → Kirigakure ampliado (terreno 55→220 = 4×, montanhas-placeholder escondendo a barreira, +40 árvores com colisão de tronco, trilha estendida); **sem monstros** e **ataque bloqueado sem espada** (`player_3d.has_sword`; visual da espada oculto).
- **Baú da espada na mata:** `weapon_common_sword` — "Espada Comum" (ITEMS §3.2); ao abrir, banner "Espada Comum Encontrada" na HUD e **tutorial carrossel G11 recriado na fundação 3D** (`tutorial_carousel.gd` — 6 páginas com retrato do Sabu; primeira página com a frase oficial do criador; pulável com ESC; textos provisórios — DIA-04).
- **Testes:** `smoke_newgame_flow` e `live_validation` atualizados ao novo fluxo (casa → porta → fase de abertura → baú → tutorial); bateria headless verde (unit 3/3, smoke 11/11, cutscene 8 atos, fluxo, aceitação, menu 0 SCRIPT ERROR).
- Pendências novas: PD-31 (retrato do Sabu — placeholder da era 2D); props sem colisão; estado da espada não persistido (lacuna G30 — equipamentos).

### Correções do criador (15/11/2026 — tutorial e menu)

- **DIA-04 resolvido:** os textos oficiais das páginas 2–6 do tutorial foram entregues pelo criador e substituem os provisórios em `tutorial_carousel.gd` (página 1 segue com a frase oficial de G35).
- **Bug visual do menu corrigido:** "Selecionar Jogo" → "Voltar" apenas emitiam `canceled` — ninguém fechava o overlay de slots, que permanecia sobre o menu (com `_ui_root` oculto). O menu agora fecha o overlay, restaura a interface e devolve o foco (`_on_slots_canceled`).
- **Crash de foco corrigido:** abrir "Selecionar Jogo" sem nenhum save derrubava `_focus_first_usable()` em `_back_button.grab_focus()` (null — `_rebuild_slots` roda antes de `_back_button` existir e era o único caminho que chegava até lá). Guard + chamada de foco ao final do `_ready` da tela de slots.
- **Regressão no teste de aceitação:** novo bloco "Selecionar Jogo → Voltar fecha os slots e devolve o menu" (`smoke_newgame_flow`).

## 2026-11-14

### Combate — Parte E (GRUPO 5, PROMPT v2; D22)

- **Caso 6 do COMBAT_GATE (parry imperfeito difícil):** a janela de parry agora cumpre sua duração completa (0,30 s) mesmo com o botão solto no meio — um toque segue defendendo até o fim da janela; antes, soltar encerrava a defesa e o golpe seguinte era dano total. Regra de resolução do `CombatResolver` intacta; D3/Q1 (cooldown de 0,5 s) preservados (`player_3d.gd`).
- **Caso 11 (postura desce rápido):** custos defensivos padrão rebaixados de 6/6 (O5/Q3) para **parry imperfeito 3 / bloqueio 4** (`combat_defaults.gd`); mecanismo de custo fixo + override por `AttackData` preservado. Valores PROVISÓRIOS até o re-playtest do gate (gate segue PASS CONDICIONAL).
- Novo instrumento de medição `tests/measure_defense_sweep.gd`: varredura do desfecho de cada instante de golpe (segurando × soltando) contra o `CombatResolver` real — registrou a defesa de ~0,05 s do toque antes da correção e os 0,30 s completos depois.
- Hardening do passo de lock-on do `smoke_proto3d` (falha preexistente, mesma classe da correção do live_validation em 30a0027): Neko é posicionado entre os dois inimigos vivos mais próximos antes de adquirir, garantindo 2 candidatos no raio — da posição de origem só o EnemyA ficava dentro dos 11 m e a troca não tinha par.
- Documentação: D22 (DECISIONS.md), nota de divergência provisória no canon O5/Q3 e revisão da Parte E (GAME_BALANCE.md §4/§7), regra do alerta vermelho (ENEMIES.md §5 e BOSSES.md §5 — caso 4 aprovado), apontamento de execução no R2.

### Documentação (PROMPT v2 — GRUPOS 3 e 4)
- GRUPO 3: sincronização documental C1–C13 sem novas decisões — ART_BIBLE (estilo 3D CONFIRMED G31; referência Eastward e geração de imagem encerradas), AUDIO_BIBLE (direção musical CONFIRMED G33; FamiStudio histórico), Pílula Curativa consolidada em GDD/ITEMS/PD, PRODUCT_DEFINITION §16 reclassificada, reinos nomeados (M6) e estrutura híbrida (M4/Q17), ROADMAP Fase 5 (sachês por N25/Q13/R6), LEVEL_DESIGN (Q17), GAME_BALANCE reestruturada, TECHNICAL_AUDIT L9 re-verificado, NARRATIVE §3.2 (R6), AGENTS.md alinhado, cabeçalhos atualizados (6e73cae).
- GRUPO 4: `SKILL_TREE_DESIGN.md` criado (30 habilidades CONFIRMED em três ramificações, 18 pontos/árvore, 53 a gastar, teto 54 derivado de Q8, acesso R1/pontos de descanso, referência visual Sekiro); A6 propagada (Ignis desbloqueia a árvore de Espada e concede E01 de graça; Postura/Movimentação em Ourobor) em GDD 8.4/CHARACTERS/PRODUCT_DEFINITION/SCOPE/UI_UX/TECHNICAL_DESIGN; Ignis registrado em BOSSES 4.1 e KINGDOMS 2 (D.5); ROADMAP D.4 — ordem de produção (Kirigakure primeiro) e bloqueios válidos da Vertical Slice (6c112e9).

### Fechamento (GRUPO 6)
- `PENDING_DECISIONS.md` reformulado: PD-05/PD-08/PD-09 resolvidos registrados; novas pendências PD-10 (re-playtest do gate após a Parte E), PD-11 (equipamento de Zuleida — D21) e PR19 (ferramenta 3D que bloqueia a Vertical Slice); seção da árvore de habilidades com os itens abertos da própria spec; nota de que os valores da Parte E ficam fora da classificação de "referência atual"; spec de lojas como próxima entrega.

## 2026-11-13

### Combate e protótipo
- Colisão nos 19 troncos de Kirigakure (`CollisionShape3D` vazios — bug do gerador); dash refeito como corrida frontal (a rolagem 360° parecia queda); live_validation com verificação endurecida da troca por roda (Neko teleportado entre os dois inimigos vivos mais próximos) e novo check de colisão de tronco — live 59/59 (30a0027).

### Documentação (PROMPT v2 — GRUPOS 1 e 2)
- GRUPO 1: decisões D16–D21 — sem localização (A1), sem dublagem/vozes/blips (A2), ícone do Crunchies definitivo (A3/D18), reafirmação de não-comercialização (A4/D19), árvore em três ramificações (A5/D20), Ignis e desbloqueio de árvores por reino (A6/D21) — e anotações R1–R8 do playtest do gate (f2f2aa9).
- GRUPO 2: resíduos comerciais e referências obsoletas limpos em ACCESSIBILITY, PRODUCT_DEFINITION, RELEASE_PLAN, SCOPE, WEBSITE_FUTURE_IMPROVEMENTS, GDD e AGENTS.md (268477d).

## 2026-11-12

### Combate e mundo (respostas Q1–Q12)
- Ajustes conforme Q1–Q12: cooldown do parry contado do início da tentativa (Q1), dano residual 0% com `chip_damage_ratio` opcional (Q2), override de custo de bloqueio por `AttackData` (Q3), postura de inimigo fraco 40 (Q4), enum mínimo de dano FÍSICO/PROJÉTIL/ESPECIAL (Q9), debounce da roda ~150 ms (Q11), política de segundo plano (Q12) (7fdf51f).
- Céu procedural e neblina da arena corrigidos (AK-176) (4fed014).
- Packs 3D CC0 integrados à estrutura definitiva — progresso 2/3 (ad2e189).
- Kirigakure reformulada com os assets 3D integrados (casa de Sabu, troncos, arena) — progresso 3/3 (e7b8540).

### Documentação
- Definições Q13–Q17 (Kirigakure/Zuleida sem sachê, sachês por chefe R6, estrutura híbrida M4/Q17, ordem das revelações Q16), classificação dos parâmetros e Pílula Curativa (e46b132, 463fdfd, 98e8313).
- Bloco C: decisões Q18–Q26 (ataque carregado e arco Q10, segundo plano, backup de saves `.bak` Q26 etc.) e registro do COMBAT_GATE (Q24) com o playtest do criador — caso 4 aprovado, casos 6 e 11 reprovados (f510f22).

## 2026-11-11

### Protótipo
- Escopo de uso pessoal (D15); pipeline de áudio por eventos (`EventSfx`: início de jogo, game over, baú), tela de Fim de Jogo e baú estilo Zelda (a047ebb).
- UI de diálogo conforme a referência OoT Remake + avaliação do Yarn Spinner (PR20) (e21b94e).

### Documentação
- Backlog permanente do site oficial (`WEBSITE_FUTURE_IMPROVEMENTS.md`) (fd539b8).
- Yarn Spinner registrado como BLOCKED (PD-01) e critérios de playtest do cooldown do parry (PD-07) (477e441).
- Licenças dos packs 3D preservadas (`docs/licenses/assets-3d-pack/`); `assets/temporario/` removido; skill do projeto atualizada (c3b6266).
- GDD (morte/baú/música) e asserts de áudio (f421654); auditoria Gemini Parte 4 — cross-check contra o tracker (b21f13b).

## 2026-11-10

### Protótipo (lotes de auditoria L3/L5/L9)
- Núcleo de combate D1–D4 em 3D: postura por golpe (AK-001), stagger priorizado (AK-002), hitbox única por ataque (AK-003), cadáver (AK-004), buffer de entrada (AK-120) (db6db73).
- Legibilidade de UI (AK-100..107/041/042/115) e sprites de UI do criador integrados; Kibble → **Crunchies** (D14) (6479429, bd4fb4f).
- Navegação de menus sem recarregar cena (AK-204/205/145) e minimapa com o pergaminho travado (96caccf, 832fb4d).
- Correções: layout responsivo da tela de ajustes (AK-206), filtro linear explícito no canvas (AK-107).

### Documentação
- Auditoria parte 3 (AK-200..206), alinhamento de repositório/documentação (L9/AK-200..203) e registro das texturas de UI derivadas (bd264db, 363a873, 3aaca13).
- Avaliação da ferramenta de modelagem 3D adicionada ao ROADMAP (PR19) (9da22b3).

## 2026-11-09

### Protótipo
- Governança de input D5/D6 (AK-020..024): ações canônicas do Input Map, remapeamento e gamepad (76fc982).
- Testes: slots do `smoke_flow3d` isolados dos saves compartilhados (6913a2d).

### Documentação
- Tracker de auditoria: L2 (input) marcada como corrigida (43aa7c7).

### Persistência, fontes e decisões da auditoria (backfill 15/11/2026 — hashes do `git log`)

- **L4 — persistência durável (AK-030..035, 133, 137, 138):** escrita atômica (.tmp → rename com validação por re-leitura), cópia `.bak` por slot, ponto único de serialização (`Player3D.to_save_data`/`load_save_data` com sinais), quarentena `.corrupt`, sanitização de não-finitos e clamps (9c58fb9).
- **L1 — fontes reais (AK-040/110/111/043):** Nunito Sans variável com pesos 500/600 via `FontVariation` + Cinzel Bold nos títulos; HUD e `Label3D` com fonte (b3dbabd).
- **D1–D13 consolidados** no DECISIONS §2.5 — respostas do criador às 13 questões da auditoria técnica (b602d94).
- **D7 (AK-082):** resolução nativa com `aspect=expand`; escala inteira removida (148a73d).
- Auditoria técnica arquivada em `docs/TECHNICAL_AUDIT.md` com rastreador vivo de status por lote (4113da3); suíte de SaveManager + uid (6913a2d, 7f82a27).
## 2026-11-08

### Testes (backfill 15/11/2026 — hash do `git log`)

- **L0 (AK-036):** suítes de teste isoladas em `user://test_saves` (`SaveManager.save_dir` injetável) — o save real fica intacto (ec7d639).

## 2026-11-07 — Captura visual do jogo e redesign do menu principal

- **Movie Maker como ferramenta de visão:** o jogo agora pode ser capturado em frames PNG (`--write-movie`) e inspecionado — descobriu-se assim que a arena renderizava vermelho no run com janela: burst inicial de mouse girava a câmera e o SpringArm empurrava a câmera para dentro do corpo do Neko. Corrigido no `CameraRig` (delta gigante ignorado; player excluído da colisão da mola).
- **Redesign do menu principal** com composição em terços: título/subtítulo e coluna de botões à esquerda; cenário respirando à direita (torii, caminho, lanternas em postes com luz, Neko em 3/4 com respiração). Iterado por capturas até o enquadramento.
- **Infraestrutura de assets de UI:** `assets/ui/fonts/` (main.ttf/title.ttf aplicados automaticamente pelo `UiTheme` se presentes) e `assets/ui/` para texturas de interface — o criador pode soltar fontes próprias sem tocar em código.
- Removido o scaffolding de diagnóstico da arena; `build/` ignorado pelo Git.

## 2026-11-07 — Consolidação de decisões (N25–N30, G14–G34) e esquiva/dash

- **DECISIONS.md:** N25 (distribuição definitiva dos 10 sachês; N6 deprecada), N26 (revelação dos 3 de Ryco após o 6º sachê), N27 (chefes caninos: pitbull preto/Phra-Siam, pinscher marrom-claro/Skalheim), N28 (revelação de Sabu no fim do arco de Ourobor), N29 (sacrifício detalhado), N30 (posição/poder/sachê independentes + resistência à transferência); G14–G34 (resolução nativa + escala 1,80 m, câmera, postura com redução de 50% por abate e recuperação segurando defesa, quebra de postura, cura com cargas, esquiva/dash, arco, categorias de inventário, XP/níveis/pontos, Crunchies=XP×2 e 5% na morte, árvore em 4 ramos, pontos de descanso=fast travel, exploração por categorias, controles, saves, direção visual, traversal, música, distribuição paga); O1–O4/O6/O9–O13/O15/O16/O18/O21/O26–O28 encerrados ou atualizados; PR5 deprecada (ADR-013).
- **Documentos atualizados:** NARRATIVE, CHARACTERS, KINGDOMS, GAME_BALANCE, GDD, ITEMS, ENEMIES, LEVEL_DESIGN, UI_UX, TEST_PLAN, SCOPE, PRODUCT_DEFINITION, ARCHITECTURE_DECISIONS (ADR-013), OPENING_CUTSCENE, SKILL.md.
- **Implementação:** esquiva/dash remapeada para **Shift** (G19) com suíte de testes no smoke do protótipo.

## 2026-11-07 — Tipografia (Cinzel + Nunito Sans), sprites de UI e Crunchies na HUD

- **Tipografia centralizada no UiTheme:** Cinzel Bold nos títulos ("ADVENTURE KITTY", telas, cabeçalhos) e Nunito Sans Variable nos textos (botões, diálogos, HUD, descrições); carregadas de `assets/fontes/` (OFL) com fallback seguro.
- **Sprites de UI integrados:** MenuButton (nine-patch dos botões de menu), Container1 (painéis de pausa/inventário/resumo/descrição), SquareMenuButton (slots do inventário), Selected.png (indicador de seleção), MenuButton2 (barra de descrição). Texto sobre madeira em marrom-escuro.
- **Contador de Crunchies na HUD** (canto inferior direito, ícone + quantidade), alimentado pela economia real G23 (Crunchies = XP × 2, creditado automaticamente; −5% na morte).
- **Bug corrigido:** a caixa de diálogo nunca ficava visível (painel oculto no `_ready` sem reexibição no `start`).
- Registrado: ASSET_REGISTRY §2.0/§2.0.1, THIRD_PARTY_LICENSES §4.1 (OFL).
- Não utilizados com justificativa: RoundMenuButton (reservado), Hotbar (reservado), Map (tela de mapa futura), Setting menu.png (texto pré-renderizado em inglês, conflito com tipografia própria).
## 2026-11-06 — Camada visual e de animação do protótipo 3D

### Protótipo

- Rigs placeholder articulados e animação 100% procedural (ART_BIBLE 6): poses de guarda alta (janela de parry), guarda de bloqueio com agachamento, golpe em três fases (antecipação → corte com rastro → follow-through), flick de deflexão em parry/perfeito, rolamento de esquiva, cambalhota de postura quebrada, quedas de morte, corrida e idle com cauda; cabeça de Neko acompanha o alvo travado.
- Inimigo com windup legível reforçado: garra erguida com pulso emissivo além do "!" em Label3D; arco de golpe; flinch, stagger e desmoronamento.
- Efeitos one-shot (`CombatFx3D`): faíscas de parry (dourado/perfeito, azul/normal, cinza/bloqueio), anel de choque do parry perfeito e impactos.
- Marcador de lock-on ("▼" dourado) sobre o alvo travado, controlado pelo LockOnComponent.
- Arena ambientada com o tema do Reino 1 (Japão — M5): torii vermelho no spawn, lanternas de pedra emissivas, caminho de terra, tufos de grama, sol mais quente.
- FSMs, tempos de combate e regras inalterados — a camada visual apenas apresenta o estado (smoke 3D com 8 verificações segue passando, agora sem nenhum erro de runtime).

## 2026-11-06 — Roteiro da cutscene de abertura (documentação)

- Criado `docs/narrative/OPENING_CUTSCENE.md` (v1.0, aguardando aprovação): roteiro narrativo e cinematográfico completo em 6 partes (conceito, 8 cenas detalhadas com direção de câmera/trilha/interface, narração contínua, sugestões pendentes, contradições e avaliação crítica). Nada implementado no Godot.
- Canon novo do criador registrado em DECISIONS.md: Zephyros e Sorypez (N9), Ryco e próteses (N10), aparência de Sabu (N11), mitologia dos sábios em gerações sucessivas (N12), nomes dos dez anciões (N13). Contradição N8×N12 registrada como O29.

## 2026-11-06 — Resolução das contradições da cutscene (decisões do criador)

- **N14 (novo):** mitologia oficial das posições — dez posições permanentes de sábios; os dez primeiros criaram os dez sachês (um por sábio, armazenando o próprio poder); poderes permanentes vinculados às posições, herdados pelos sucessores escolhidos pelo destino; o destino escolhe sábios, não Neko. **Encerra O29** (contradição N8×N12); N8 atualizado com o texto refinado.
- **NARRATIVE.md:** nova seção 3.7 (instituição dos sábios); mistério 4 reformulado (fate macro dos nove anciões é público desde a abertura); proposta 6.1 revisada — "Sabu é o último ancião" deixou de ser revelação do fim da campanha (apresentada na cutscene); o segredo do transporte de Neko permanece.
- **PRODUCT_DEFINITION.md 6.3 e CHARACTERS.md:** criação dos sachês atribuída aos dez primeiros sábios; nomes dos dez anciões; aparência de Sabu (N11) e apresentação de Ryco (N10) absorvidas nas fichas; origem de Neko = Sorypez (N9).
- **OPENING_CUTSCENE.md v1.1:** narração da CENA 3 reescrita (criação + herança das posições); frase final da CENA 8 reformulada (sem predestinação de Neko); Parte V com as três contradições marcadas como resolvidas. Duração estimada: ≈4:30.

## 2026-11-06 — N15: destino dos sachês após a morte do sábio

- **N15 (novo, criador):** quando um sábio morre, seu sachê permanece fisicamente com ele; o sucessor recebe apenas o poder da posição vaga; os sachês podem ser protegidos, roubados ou encontrados independentemente dos sábios; Ryco pode reuni-los sem derrotar os sábios atuais. Sucessão de poderes e localização dos sachês são processos independentes.
- Registrado em NARRATIVE.md 3.7 e no mistério 4 (§4) — mecanismo macro da distribuição definido; histórico específico de cada sachê permanece em aberto.

## 2026-11-06 — Implementação da cutscene de abertura (protótipo 3D)

- Nova cutscene 3D jogável (`scenes/cinematics3d/opening_cutscene_3d.tscn`) implementando o roteiro OPENING_CUTSCENE.md v1.1: 8 atos construídos proceduralmente (preto/poeira, voo sobre dois reinos, mural dos sábios, guerras, geração dos anciões, Ryco, decisão de Sabu com a visão dimensional, estrela + título).
- Diretor cinematográfico por código (`opening_cutscene_3d.gd`): câmera com movimentos scriptados, humor visual por ato (ambiente/luz), narração sincronizada via `DialogueSequence` (`data/dialogue/opening_narration.tres` — padrão PR18).
- Interface "Barra do Cronista" (`narrator_bar.gd` — SUGESTÃO aguardando aprovação): barra dourada com revelação palavra a palavra, fades, cartela de título e dica de controles.
- Controles: E/Enter/clique aceleram o bloco; ESC pula tudo; ao terminar, transição para a arena do protótipo. **Cena principal do projeto agora é a cutscene** (flow: abertura → arena). *(Registro histórico de 06/11; atualmente a cena principal é o menu principal — `scenes/ui3d/main_menu.tscn`, verificado no `project.godot` em 15/11/2026.)*
- SFX cinematográficos sintéticos (`generate_cinematic_sfx.py`: bell, bell_deep, drone_dark, whoosh_long, chime, thud) registrados no ASSET_REGISTRY; trilha musical continua OPEN (O18) — nenhum tema implementado.
- Smoke test `tests/smoke_cutscene3d.gd`: cutscene completa os 8 atos em velocidade acelerada sem erros de runtime.

## 2026-11-06 — Atualização narrativa: final oficial, ciclo dos sábios, XP e árvore

- **DECISIONS.md:** N16–N24 registrados (ciclo dos sábios, transferência dos sachês no encerramento da geração, final oficial único, sacrifício de Sabu, limitações de Sabu, Ryco e os dois mundos, estrutura 7+2+1 da campanha, nove futuros sábios, XP e árvore de habilidades); O30–O32 abertos; N15 anotado como válido para vagas durante a geração.
- **NARRATIVE.md:** §3.2 (limitações), §3.4 (dois mundos), §3.6 (7+2+1, chefes servos), §3.7 (regra de transferência atualizada), novas seções 3.8 (ciclo/encerramento de geração e sacrifício de Sabu), 3.9 (desejo e dispersão dos sachês) e 3.10 (final oficial único); mistérios atualizados (10 resolvido; 11–14 novos); eventos fixos anotados em 6.1.
- **CHARACTERS.md:** Neko (defeitos, evolução, potencial detalhado, destino — 2.4/2.5); Sabu (personalidade, participação, arco final com sacrifício); Ryco (personalidade, seguidores, conhecimento dos dois mundos); nova seção 5.1 (os nove futuros sábios, conceito coletivo); chefes como servos leais (§6).
- **GDD.md:** nova seção 8.4 (experiência e árvore de habilidades — CONFIRMED; detalhes OPEN); §26 atualizado.
- **PRODUCT_DEFINITION.md:** escopo de progressão atualizado (12.1).

## 2026-11-06 — Consolidação documental: O5 e O25 confirmados

- **O5 CONFIRMED (G13):** vida em corações (inicial 5 = 10 meios; máxima 20 = 40 meios) com itens de +1 coração de minibosses (reinos 1–5: dois por reino; 6–10: um por reino — 15 corações no 5º reino, 20 no final); espada inicial 10 de dano; inimigos fracos iniciais 30 HP; postura máxima de Neko fixa em 60 (sem progressão); parry imperfeito e bloqueio consomem 6 de postura; parry perfeito sem custo de postura e sem dano de vida; **sem armaduras e sem atributo de defesa separado**; dano residual em bloqueios permanece OPEN.
- **O25 CONFIRMED (M6):** nomes e ordem oficial dos dez reinos (Kirigakure/Japão → Ourobor/Austrália → Brasa-Verde/Brasil → Zuleida/Marrocos → Kazlora/Chile → Khem-Amun/Egito → Elderglen/Irlanda → Veridia/Costa Rica → Phra-Siam/Tailândia → Skalheim/Noruega).
- **N18 complementado:** Neko pode visitar Sorypez após o final — um dos novos sábios herdou o poder dos portais (identidade OPEN).
- Atualizados: DECISIONS (O5/O25 movidos para CONFIRMED; G6 sem defesa; M5/M6; N18/N24), GDD (4.6/4.7/4.8, 5.2, 6.1, 7.3, 8.4, 26), GAME_BALANCE (§2/§3 reformulados; nova §7 valores confirmados com nota de divergência do protótipo), KINGDOMS (§2.1 tabela oficial), NARRATIVE (3.10), CHARACTERS (2.5/5.1), PRODUCT_DEFINITION (8.2/8.3/6.6/16), SCOPE, BOSSES, UI_UX (corações no HUD), OPENING_CUTSCENE (pendência de nomes resolvida).
- Auditoria global de consistência executada (resíduos de "defesa"/"armadura"/"barra de vida"/nomes de reinos OPEN: zero após correções).

## 2026-11-06 — Protótipo alinhado ao O5 + sistema de XP

- Vida de Neko migrada para corações (10 meios iniciais = 5 corações; máxima 40 meios = 20 corações via `HealthComponent.increase_max`, pronto para itens de miniboss); HUD redesenhada em grade de corações com metades.
- Postura de Neko fixa em 60 (O5); parry imperfeito e bloqueio mantido passam a consumir custo fixo de 6 (O5) — `CombatResolver` atualizado e testes unitários ajustados ao novo comportamento documentado.
- Inimigo de teste com 30 HP (O5); dano do ataque inimigo reescalado para 4 meios-corações (PROPOSTO — O5 não define dano inimigo).
- XP (N24): morte de monstro contabiliza XP diretamente no jogador (`Player3D.add_xp`) com indicador flutuante "+500 EXP" acima do derrotado (valor PROPOSTO — exemplo ilustrativo de formato; o valor adotado de referência para inimigo fraco é 10 XP, Q8); árvore de habilidades permanece bloqueada — XP só acumula.
- Smoke do protótipo ampliado para 9 verificações (XP + valores do O5). GAME_BALANCE atualizado (§4 alinhado; §7 nota de alinhamento).

## 2026-11-06 — Sessão intensiva: menu, saves v2, casa, diálogos, morte de inimigos, inventário

- **Menu principal** com fundo 3D (torii, lanternas, Neko ao entardecer) e botões funcionais: Novo Jogo, Continuar (habilita com save existente), Selecionar Jogo, Configurações (sensibilidade/inversão Y persistidas em settings.cfg, aplicadas ao CameraRig) e Sair.
- **Saves v2** (SaveManager): 3 slots com metadados (personagem, localização, progresso, tempo de jogo, data), playtime por sessão, has_any_save/most_recent_slot, migração v1→v2.
- **Fluxo completo:** Menu → Novo Jogo (slot) → cutscene → **casa de Sabu** (interior 3D procedural com móveis, janela, vela e os dois personagens) → **primeiro diálogo Neko↔Sabu** (10 falas provisórias via DialogueBox compartilhada) → arena. Continuar → arena com estado restaurado (posição, corações, XP).
- **Morte de inimigos corrigida (§8):** colisão física e detecção desativadas na morte (o jogador atravessa o corpo), corpo permanece 6 s e desvanece com remoção controlada; garra do inimigo ganhou material próprio (brilho de telegraph agora funciona).
- **Inventário (I)** funcional: grade 4×3, seleção por teclado/mouse, descrição, estado vazio legível, pausa o jogo; `Inventory` component com add/remove/roundtrip de save. **Resumo** (via pausa): corações, XP, tempo, localização, progresso, itens, inimigos derrotados. **Pausa (ESC)**: Retomar/Resumo/Salvar no slot da sessão/Menu Principal.
- **Arena expandida** (40→55): platô elevado com rampa, 10 rochas, 14 árvores, 26 tufos, caminho de terra — distribuição determinística (semente fixa) evitando spawn/combate.
- **Tema de UI centralizado** (`UiTheme`): painéis, botões e tipografia padronizados em todos os menus e caixas.
- Smoke de fluxo novo (`tests/smoke_flow3d.tscn`): menu, saves v2, casa/diálogo, morte+colisão, inventário, valores O5. Suíte completa verde (unit 2/2, smoke 9/9, cutscene 8/8, fluxo, headless).

## 2026-11-06 — Correção do fluxo de Novo Jogo (adendo crítico)

- **Causa raiz do crash no Novo Jogo:** em `main_menu.gd`, o `SaveSlotsUi` (CanvasLayer) era atribuído a uma variável tipada `Control` — erro de tipo em runtime abortava o handler e a troca de cena nunca ocorria. Corrigido na origem (tipagem correta) e varrido o projeto: nenhum outro ponto com o mesmo padrão.
- Teste de aceitação do fluxo completo (`tests/smoke_newgame_flow.tscn`): menu → Novo Jogo → slot → cutscene → **casa com Sabu fisicamente presente** (manto roxo nomeado na cena) → diálogo começa/avança/finaliza → arena com controle ao jogador → reinício volta ao menu → **Continuar** restaura posição/corações/XP do slot 1 e os slots permanecem independentes. 12 verificações passando.
- Nodes da casa nomeados (Robe/Head/Sash/Staff/Body/Head) para inspeção e testes.

## 2026-11-05

### Protótipo — atualização 2 (tutorial e controles)

- Ataque remapeado para o botão esquerdo do mouse (substitui a tecla J; action `attack` inalterada — código não muda).
- Novo tutorial de abertura: carrossel de pop-ups (`TutorialCarousel`) pausando o jogo, navegável (Voltar/Avançar/Enter) e pulável (ESC/botão); abre em jogo novo, não repete em load de save.
- Textos de comando do tutorial derivam do InputMap — remapear atualiza o tutorial automaticamente.
- Barra de comandos fixa removida do HUD; cutscene de abertura agora avança também com clique do mouse ("Clique / E / Enter").
- Decisões G10 e G11 registradas (DECISIONS.md 2.2); tela de tutorial adicionada a UI_UX.md 3.

### Protótipo

- Preparação para desenvolvimento dirigido por placeholders (conteúdo temporário sem acoplamento):
  - Áudio data-driven: novo `SfxPlayer` (`scripts/core/sfx_player.gd`); mapeamento nome → stream definido na cena (`player.tscn`, `test_enemy.tscn`); scripts não fazem mais `preload` de WAVs; áudio ausente é ignorado em silêncio.
  - Diálogo data-driven: `DialogueLine`/`DialogueSequence` (`scripts/dialogue/`); roteiro da cutscene de abertura movido para `data/dialogue/intro_cutscene.tres` (texto provisório preservado; última linha corrigida de "arena de teste" para "vila", refletindo o fluxo real).
  - Limites de mapa exportados (`room_half_size`) em `village.gd`/`arena.gd` — novos mapas de teste não exigem editar script.
  - Convenção de placeholders documentada (ASSET_REGISTRY.md 5) e decisão PR18 registrada (DECISIONS.md 3).

## 2026-11-05 — Migração 2D→3D (ADR-012)

### Decisão

- O criador definiu definitivamente: Adventure Kitty é um **jogo 3D de ação-aventura em terceira pessoa**, com câmera atrás de Neko, controle livre de câmera e lock-on nos combates. Referência de experiência: Sekiro, com identidade própria. Engine, linguagem, plataforma, orçamento e modelo de distribuição permanecem (G12, ADR-012).

### Protótipo

- Nova fundação 3D jogável (`scenes/prototype3d/`): `Player3D` (movimento relativo à câmera com aceleração, FSM de combate preservada), `CameraRig3D` (SpringArm3D + mouse + enquadramento de lock-on), `LockOnComponent` (adquirir/trocar/soltar), `Enemy3D` (telegraph Label3D, barras billboard, postura), `Hitbox3D` (Area3D), `Arena3D` e HUD.
- Regras de combate reutilizadas sem alteração: CombatResolver, Health/Posture, AttackData, tempos de combate — regra G3 (parry perfeito) intacta.
- Remapeamento: ataque = botão esquerdo do mouse; bloqueio = K ou botão direito; lock-on = Q/botão do meio; troca de alvo = Tab; câmera no mouse.
- Implementação 2D removida da árvore ativa (cenas, scripts, sprites, smokes) — preservada no histórico Git.
- Smoke test 3D (`tests/smoke_proto3d.gd`): 8 verificações headless passando (movimento, câmera, lock-on, detecção espacial, G3, i-frames, quebra de postura, cadeia de IA).

### Documentação

- PRODUCT_DEFINITION, GDD, TECHNICAL_DESIGN, SCOPE, ROADMAP, ART_BIBLE, LEVEL_DESIGN, ENEMIES, BOSSES, GAME_BALANCE, UI_UX, ACCESSIBILITY, TEST_PLAN, ASSET_REGISTRY, PROJECT_RULES (via AGENTS.md), README e SKILL.md atualizados para 3D.
- DECISIONS.md: G12 (migração) CONFIRMED; O26/O27/O28 abertos; G4/V4/O2 movidas para DEPRECATED com justificativa.
- ARCHITECTURE_DECISIONS.md: ADR-012 adicionado.

## 2026-11-04

### Documentação

- Criados os documentos fundamentais do projeto (v1.0): `PRODUCT_DEFINITION.md`, `GDD.md`, `SCOPE.md`, `PROJECT_RULES.md`, `ROADMAP.md`, `TECHNICAL_DESIGN.md`.
- Criados os documentos complementares: `NARRATIVE.md`, `CHARACTERS.md`, `KINGDOMS.md`, `ART_BIBLE.md`, `AUDIO_BIBLE.md`, `GAME_BALANCE.md`, `LEVEL_DESIGN.md`, `ENEMIES.md`, `BOSSES.md`, `ITEMS.md`, `QUESTS.md`, `UI_UX.md`, `ACCESSIBILITY.md`, `TEST_PLAN.md`, `ASSET_REGISTRY.md`, `THIRD_PARTY_LICENSES.md`, `RELEASE_PLAN.md`, `ARCHITECTURE_DECISIONS.md`.
- Criado o registro central de decisões: `decisions/DECISIONS.md`.
- Criado `AGENTS.md` (instruções para agentes de IA) e `.agents/skills/adventure-kitty/SKILL.md`.
- Atualizado `ROADMAP.md` (marcados como concluídos os documentos existentes da Fase 0).
- Atualizado `PRODUCT_DEFINITION.md` e `TECHNICAL_DESIGN.md`: status da engine elevado para CONFIRMED após verificação do binário Godot 4.7.2.stable.official no ambiente.
- Criado `README.md` raiz.

### Ambiente e protótipo

- Inicializado repositório Git do projeto (ADR-010) e criado `.gitignore`.
- Criado projeto Godot 4.7.2 (renderizador Compatibility proposto, 640×360 provisório, nearest, stretch canvas_items).
- Implementado protótipo técnico: movimento em oito direções, câmera, colisões, ataque básico, bloqueio, parry, parry perfeito, esquiva com i-frames, postura (jogador e inimigo), quebra de postura, inimigo de teste com telegraph, arena de testes e HUD provisória.
- Arquitetura de combate: componentes de vida/postura, hitbox/hurtbox e `CombatResolver` central (ADR-005).
- Gerados placeholders de áudio sintéticos para feedback de combate (registrados em ASSET_REGISTRY.md).
- Harness de testes nativo headless (`tests/run_tests.gd`) com testes unitários de postura e regras de combate.

## 2026-11-04 — Atualização 2 (plataforma, arte, apresentação)

### Decisão de plataforma (criador)

- **Plataforma mínima: Windows 10 22H2 ou superior** (ADR-011). Windows 7/8/8.1 fora do escopo; compatibilidade adicional só com aprovação. Validação em hardware pendente.
- Atualizados: PRODUCT_DEFINITION, SCOPE, TECHNICAL_DESIGN, PROJECT_RULES, RELEASE_PLAN, decisions/DECISIONS (T3, O24), ARCHITECTURE_DECISIONS (ADR-011; nota no ADR-003).
- Inconsistência registrada: site ainda anuncia Windows 7 — página deve ser atualizada (RELEASE_PLAN §4).

### Arte e apresentação

- Pixel art gerada programaticamente (`tools/asset_generation/generate_sprites.py`): Neko (8 direções × 13 linhas com espada embutida), Sabu, inimigo de teste, tiles de grama/pedra e rocha — registrados em ASSET_REGISTRY.
- Sprites integrados ao player, inimigo e arena (animações por estado; seleção de frame por direção/ângulo).
- **Tela inicial** (`scenes/main/main_menu.tscn`): título, botões iniciar/sair com navegação por teclado/controle; cena principal do projeto.
- **Sistema de cutscene** provisório (`scenes/cinematics/intro_cutscene.tscn`): sequência de texto com typewriter, retratos, letterbox, avanço (J/E/Enter) e skip (ESC). Roteiro demonstrativo baseado apenas na premissa oficial — não é canon; produção definitiva depende de roteiro aprovado.
- Fluxo: menu → cutscene (pulável) → arena → ESC volta ao menu.
- Validação completa reaplicada: import, testes unitários, smoke de combate, runs headless de menu/cutscene/arena — sem erros.

## 2026-11-04 — Atualização 3 (playtest, vila do Reino 1, saves)

### Feedback de playtest do criador — tratado

- **Respawn após morte** (antes o jogo travava sem renascer): volta ao ponto de spawn da vila após 1,5 s, com vida/postura restauradas.
- **Tela de pausa** (ESC): Continuar / Salvar jogo / Voltar ao menu.
- **Tela de saves**: 3 slots com local/data, salvar pela pausa e **Continuar** no menu principal (SaveManager, JSON versionado em `user://saves/`, primeiro autoload do projeto — ADR-009 atualizado).
- **Quebra de postura reforçada**: stagger 1,0 s (Neko, com piscar) / 2,0 s (inimigo), dano recebido ×1,5 durante stagger, barra de postura pulsa perto da quebra (HUD e sobre o inimigo).
- **Parry e telegraphs legíveis**: janelas ampliadas (parry 0,30 s, perfeito 0,15 s), windup do inimigo em 2 fases de animação + indicador "!" + direção travada nos primeiros 40% — o golpe agora é antecipável pela animação.

### Reino 1 — Aldeia (temática Japão, CONFIRMED pelo criador)

- Novo spawn da campanha (`scenes/world/village.tscn`): torii no portal, casas machiya, cerejeiras, lanternas de papel, caminhos de terra, baú, campo cercado com 3 inimigos e 2 aldeões gatos (NPCs com idle/walk em 8 direções).
- Fluxo: menu → cutscene → **vila** → (ESC) pausa. Arena mantida como sala de teste.
- Decisões registradas: M5 (Reino 1 = Japão), O25 (nome do reino).

### Assets

- **Derivação de packs do criador** (`tools/asset_generation/derive_from_packs.py` + `png_io.py`): casa machiya, sakura, cercas e baú recoloridos como versões próprias; packs originais não-redistributivos nunca commitados e pasta temporária excluída (ASSET_REGISTRY §2.3, THIRD_PARTY_LICENSES §4.1).
- Novos props gerados: tile de terra, lanterna, torii; gatos NPC.
- Neko refinado (cabeça maior, brilho nos olhos, arco de corte no ataque); inimigo com 2 fases de windup.
- Validação: import, testes unitários, smoke de combate, **smoke da vila** (spawn seguro, save/load, respawn) e runs headless — sem erros.

