# GLM_HANDOFF — estado entre sessões (atualizado por cada sessão)

> **Última atualização:** 06/12/2026 — **Cutscene de abertura v2: Fase 1 (infraestrutura) implementada e validada; AGUARDANDO GATE 1.** GATE 0 respondido pelo criador (registro no storyboard §9); branch `glm/2026-12-06-cutscene-v2` (criada de `master` @ `b323c0a`, que contém o storyboard da Fase 0)
> **Branch:** `glm/2026-12-06-cutscene-v2` — **NÃO fazer push** (regra 1)
> **Próximo passo exato:** GATE 1 (o criador valida a Fase 1). Após aprovado: Fase 2 (assets ato por ato), começando OBRIGATORIAMENTE pelo spike de export glTF com esqueleto no Blender 5.3 (risco bloqueante conhecido; `export_glb` da lib cai para OBJ, que não carrega armature). Fase 3 = montagem/captura; Fase 4 = polimento. Plano completo em `docs/narrative/OPENING_CUTSCENE_V2_STORYBOARD.md` (§8–§9)
> **Conteúdo da Fase 1:** `opening_cutscene_3d.gd` reescrito (5 atos, ~198 s; F só completa o texto; ESC → fade único → `house.tscn` — AK-147/AK-148); `opening_sets.gd` e `cine_audio_pool.gd` novos (cenários procedurais substituíveis na Fase 2; pool de áudio); `narrator_bar.gd` (barra por tempo, `configure_acts`, flash ≤0,25 com `reduce_flash`); `game_settings.gd` (persiste `audio.ambience`, `accessibility.reduce_shake/reduce_flash/ui_scale/subtitles` — antes só em memória); smoke v2 (198 s, marcas `music_*`, pulo) + bateria completa VERDE (unitários, proto3d, cutscene, fluxo 3D, Novo Jogo, `--quit-after 300` sem SCRIPT ERROR)
> **Contexto abaixo é histórico (≤ 28/11/2026)** — o estado atual é este cabeçalho; a sessão atual não alterou o master nem fez push
> **HEAD na criação:** `931841a`
>
> **Detalhes da Fase 1 (06/12/2026):** GATE 0 respondido — sem epílogo (fade direto para a casa, ≈3:38), sachê dourado `#D9A53F` (**G63**), Ryco em contraluz, poderes dourados genéricos, SFX mudo (G51), tremor 0,02–0,04 m / clarão ≤0,25 de alfa com `reduce_flash`, barra por tempo, manequins UAL2 em resolução cheia (sem decimação). Persistência de settings verificada em processo novo (set em um processo, lido em outro, backup restaurado). **Ajustes pós-feedback (06/12/2026):** texto da abertura 2× mais rápido; tutorial com o retrato do Sabu do criador com piscar alternado (PD-31 encerrada); **PD-50 resolvida**; `PENDING_DECISIONS.md` enxuto (encerradas → `PENDING_DECISIONS_RESOLVED.md`). **Rodada 2 (06/12/2026):** 18 áudios WAV→MP3 pelo criador (registro atualizado, suítes verdes); **G64/PD-15** — recuperação de postura 0,8→1,6 s (Q4 preservado, replay regravado `quebra_postura_2_parrys.json`); **N38–N41** (sachês não somem na morte de Sabu; voltar a Sorypez não resolve o conflito; Ryco exclui a si mesmo do próprio desejo; PD-20 parcial — entrega do sachê de Sabu = fim do arco de Ourobor); PD-50 resolvida e arquivada; validador de decisões íntegro com o novo arquivo de resolvidas. Pendente do criador: GATE 1. **Nenhum push**; master intacto (`22073cd`).

## Estado
- **SESSÃO A CONCLUÍDA (21/11):** Fase 0 (bateria verde, tempos em docs/archive/GLM_REPORT_2026-11-20.md §SESSÃO A) + Fase 1 (23 linhas de varredura: classe A corrigida — ROADMAP/SCOPE/ADRs/PRODUCT/DECISIONS O26+O32/N32 anotações/SAVE_SCHEMA v4/PENDING PR19; classe B — PD-39 + consolidação 'Decisões que bloqueiam'; classes C/D verificadas). Commits:  (casas espalhadas),  (Fase 1). **Próximo passo exato: SESSÃO B** (auditoria técnica — ler o handoff item 1B.1).
- Working tree LIMPA ✓ (todos os lotes anteriores commitados em master antes do branch).
- Push: origin/master sincronizado até `3550c76` (18/11); `931841a` (barras G41) + este branch estão SEM push — NÃO fazer push (regra 1).

## Feito antes do branch (já em master — NÃO refazer)
- Menu reconstruído conforme o index.html do criador (G40; `9c23504`): botões menores/centralizados, hover amarelo+som SEM glow, placa cinza do título, novo tema (2:24, loop inteiro, fade-in 1,8 s).
- Varredura documental parcial (19/11, `b58bb43`): ROADMAP (PR19 resolvido), TEST_PLAN (live 51 checks), TD §16 (Q19), AUDIO_BIBLE (tema novo), STYLE_GUIDE §5, ITEMS (sachê N33), THIRD_PARTY/BACKLOG (kit medieval removido), PD-36/37/38 criadas.
- FASE 4 concluída (espada/torii/cajado/cinta/10 casas — `f4ff489`); FASE 5 iniciada (3 variações de Neko — `e295001`).
- **Barras de postura G41 implementadas** (`931841a`): hud_3d.gd (barra de Neko + barra de inimigo em screen-space via unproject), nós antigos removidos do tscn. PD-02/04/06/19/31/33/34/35/10 REGISTRADAS como respondidas; G41 em DECISIONS.
- Correções críticas na lib Blender (`0db51fe`): writer OBJ com UV/mtllib; join_all remove fontes (geometria dupla corrigida; espada/torii/cajado/cinta re-exportados).

## SESSÃO C 2.7 (CONCLUÍDA 21/11/2026 — ver histórico abaixo)
- A re-ancoragem da live foi INSERIDA (gate baú→tutorial antes das seções
  de combate) mas o run TRAVA no skip do carrossel em janela real
  (ui_accept em loop; o mesmo skip funciona headless no smoke). Diagnosticar
  o TutorialCarousel em janela (roteamento de input), então re-executar a
  live (expectativa: 51/51). Depois: SESSÃO C 2.1 (AK-124/125/130),
  SESSÃO D (buses L8, AK-141, .gitattributes, export presets).

## SESSÃO B (CONCLUÍDA 21/11/2026)
1. Fase 0: bateria completa (contagens reais por suíte) — **esperado**: todas verdes exceto live_validation 39/51 (12 âncoras desalinhadas com o mundo G38 — baseline documentado em DIAGNOSTICO_VISUAL.md; a re-ancoragem é SESSÃO C 2.7).
2. Fase 1: varredura dos 13 itens do prompt (AUDIO_BIBLE ×D17, localização ×D16, SCOPE ×R8/ADR-001/G39, ADR-005..009 corpo, lançamento/Steam, PRODUCT_DEFINITION, O26/O32, N32×N13 + objetivo de Ryco, pendências resolvidas ainda abertas, SAVE_SCHEMA v2×código (REAL: SAVE_VERSION=4 — confirmar em scripts/save/save_manager.gd), higiene de ~~riscados~~/cabeçalhos, Input Map×CONTROLS, contagens de testes). Classe A corrige; B registra; C investiga; D registra.
3. **IDs:** próximo achado AK-207; PD-36/37/38 JÁ EXISTEM (criadas em 18/11) — **próxima PD: PD-39**.
4. Novo desde o prompt: PD-04 RESOLVIDA (G41 — spec das barras recebida; barras implementadas); PD-33/34 RESOLVIDAS; PD-19 RESOLVIDA (NOITE); PD-10 parcial ("distinção de sons ok").

## Riscos
- live_validation: 12 âncoras desalinhadas (39/51) — NÃO relaxar asserts; a re-ancoragem é Sessão C 2.7.
- O addon glTF do Blender 5.3 segfaulta o processo (além do AttributeError) — o `export_glb` da lib vai DIRETO ao OBJ (formato do pipeline).
- Blender EEVEE crasha nativamente nas fotos de alguns assets (casas/neko) — fotos puladas (photos=False) e a prova visual é feita em Godot.
- ~2.4k assets órfãos foram removidos em 18/11 (−305 MB) — se um doc citar arquivo removido, verifique ASSET_REGISTRY/CHANGELOG antes de restaurar.
