# GLM_HANDOFF — estado entre sessões (atualizado por cada sessão)

> **Última atualização:** 28/11/2026 (G57–G59 no master: input replay determinístico + overlays + sistema de mapas Fases 1–3 — SAVE v6, mapa real de Kirigakure com marcadores/%, C alterna Zephyros PROVISÓRIO; **Fase 4 BLOQUEADA** no layout de Zephyros do criador; push do G59 local aguarda autorização)
> **Branch:** `glm/2026-11-20-fase1` (criada de `master` @ `0db51fe` + barras G41 `931841a`)
> **Próximo passo exato:** NENHUM — as sessões A/B/C 2.7 foram CONCLUÍDAS no master (commits 4b78990/99b79a4/eb79506/ebb79506/d2a7c79... ver CHANGELOG 21/11) e as rodadas G43–G51 do criador consumiram os temas da SESSÃO D (buses, AK-141, AK-208-writer, remapeamento PD-21). A SESSÃO D resta apenas para: export presets/ícone (AK-083), .gitattributes e o que restar do inventário de UI
> **HEAD na criação:** `931841a`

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
