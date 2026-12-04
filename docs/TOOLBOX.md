# Adventure Kitty — Toolbox (ferramentas por área — G55)

> **Registro da orientação do criador (27/11/2026):** ferramentas e práticas
> por área, com estado e gate de adoção. **Nada aqui adota sozinho** —
> avaliação de dependência segue PROJECT_RULES §10; orçamento R$ 0,00;
> veto a NC (Q20); procedência sempre registrada (ASSET_REGISTRY).
> Licenças marcadas **[verificado 27/11/2026]** foram checadas na fonte;
> as demais continuam a verificar no momento da adoção.

## 1. Level design e mundo

| Ferramenta | Estado | Gate | Licença/termos | Observação |
|---|---|---|---|---|
| CSG + GridMap nativos (greybox) | **CONFIRMED** (prática do projeto) | — | Godot (MIT) | Blockout do 1º reino sem ferramenta extra; coerente com D9 e G35 |
| TrenchBroom | PROPOSED | Só na Fase 5, SE 9 reinos à mão em .tscn virar gargalo | GPL-3 [verificado 27/11/2026] | Editor de brushes — código não entra no jogo; adiciona pipeline |
| Func Godot | PROPOSED | Junto do TrenchBroom (mesma condição) | **MIT [verificado 27/11/2026]** (func-godot/func_godot_plugin) | .map → cena Godot 4; sucessor do Qodot; MIT confirma a integração |
| Mermaid em Markdown | PROPOSED | Diagramas de progressão/fast travel quando surgirem | MIT | Renderiza no GitHub — custo zero |
| Excalidraw / draw.io | PROPOSED | Mesmo gate acima | MIT / Apache-2.0 | TECHNICAL_DESIGN já cita draw.io |
| The Level Design Book | **CONFIRMED** (referência de leitura) | — | gratuito, online | Pacing, linha de visão, ensino de mecânicas |
| Game Programming Patterns | **CONFIRMED** (referência de leitura) | — | gratuito, online (leitura) | State/Command úteis na FSM existente |
| Telemetria local (CSV de mortes: posição/causa) | PROPOSED — prioridade média | Após validar combate, para ajustar dificuldade dos reinos | própria (GDScript) | Mapa de calor sem serviço externo; nada implementado ainda |

## 2. Interfaces

| Ferramenta | Estado | Gate | Licença/termos | Observação |
|---|---|---|---|---|
| Penpot | PROPOSED | Só se o criador quiser prototipar specs fora do assistente de design | open source, gratuito | Specs atuais são HTML — talvez desnecessário |
| Figma (plano gratuito) | PROPOSED | Mesmo gate acima | plano gratuito | Alternativa não-FOSS |
| Verificador de contraste WebAIM | **CONFIRMED** (validação Q25) | Cada nova tela/cor | gratuito, web | "Informação não dependente só de cor" |
| Color Oracle | **CONFIRMED** (validação Q25) | Cada nova paleta | gratuito | Simulador de daltonismo; vida/postura hoje diferem por cor (AK-173) |
| Kenney (ícones) | **CONFIRMED** | — | CC0 [verificado — pack já em uso] | Fonte preferencial de ícones |
| game-icons.net | PROPOSED | Só se Kenney não cobrir | **CC BY 3.0 [verificado 27/11/2026]** — atribuição OBRIGATÓRIA | Registrar crédito em THIRD_PARTY_LICENSES se usado |
| Capturas 1280×720 e 1920×1080 no live_validation | **CONFIRMED** (prática) | — | própria | Legibilidade em duas resoluções |

## 3. Programação

| Ferramenta | Estado | Gate | Licença/termos | Observação |
|---|---|---|---|---|
| ripgrep / fd / jq | **CONFIRMED** (uso de agente) | — | MIT/Apache — ferramentas locais | Buscar antes de ler inteiro (PROJECT_RULES §3.1.1) |
| Input replay determinístico | **FEITO (G57)** | — | própria (GDScript) | `tests/replay/replay_runner.gd` + replays JSON em `tests/replays/` (parry perfeito/imperfeito em frames exatos, determinismo verificado por diff de trace); suíte 8.5 no TEST_PLAN e no CI |
| Overlay de debug de frames (estado, janela de parry, i-frames) | **FEITO (G57)** | — | própria (GDScript) | `AK_DEBUG=1 godot --path .` — CombatDebugHud (estado/postura/vida/janela do parry + inimigo mais próximo); no headless o replay escreve CSV (--trace) |
| RenderDoc | PROPOSED | Validação de desempenho do O24 | Apache-2.0, gratuito | Medir custo do outline/toon no Compatibility (OpenGL) |
| Profilers nativos da Godot | **CONFIRMED** | — | Godot (MIT) | Monitores + profiler de scripts, sem plugin |

## 4. Arte e assets 3D

| Ferramenta | Estado | Gate | Licença/termos | Observação |
|---|---|---|---|---|
| Poly Haven | PROPOSED | Produção de texturas de casas/chão | CC0 | Fonte de texturas/HDRIs no lugar de recortes de kits |
| ambientCG | PROPOSED | Idem | CC0 | Idem |
| Material Maker | PROPOSED | Tiling da grama (proteção de fundação) | **MIT [verificado 27/11/2026]** (RodZilla) | Texturas tileáveis próprias, procedural |
| Rigify | PROPOSED | Fase 5 (rig do Neko, Sabu, Ryco) | GPL-2 (addon Blender, dentro do Blender) | Rig NÃO entra no jogo; + retarget nativo (BoneMap — ENGINE_API.md) |
| Sketchfab (filtro CC0) | PROPOSED | Referência/props pontuais | por-asset — filtrar CC0 | Veto NC (Q20) vale |
| godotshaders.com | PROPOSED | Referência outline/toon | por-shader: CC0/MIT/GPLv3; **ports de Shadertoy = CC BY-NC-SA → VETADOS (Q20)** [verificado 27/11/2026] | Registrar a licença DE CADA shader usado |
| Mixamo | REJEITADO | — | termos pendentes (Q20) | UAL2 + retarget nativo cobrem; reabrir só se Q20 mudar |

## 5. Áudio

| Ferramenta | Estado | Gate | Licença/termos | Observação |
|---|---|---|---|---|
| Bfxr / jsfxr / ChipTone + Audacity | **CONFIRMED** (já previstos) | — | ver AUDIO_BIBLE/D15 | Pipeline de SFX atual |
| Cakewalk ou LMMS (DAW) | PROPOSED | Composição (G33/Q21 — termos a verificar) | gratuito (BandLab) / GPL-2 | Verificação de termos pendente (Q21) |
| Spitfire LABS + BBC SO Discover | PROPOSED | Idem — registro por EULA | gratuitos com conta; termos a verificar (Q21) | Conforme AUDIO_BIBLE |
| Surge XT / Vital (sintetizadores) | PROPOSED | Idem | GPLv3 / gratuito (Vital Pro é pago — usar o free) [verificar limites] | Complemento |
| Sonniss #GameAudioGDC | PROPOSED | Fonte extra de SFX | royalty-free, sem atribuição, comercial OK; **PROIBIDO redistribuir os arquivos crus** [verificado 27/11/2026] | Incorporado ao jogo = OK |
| Freesound (filtro CC0) | PROPOSED | Fonte extra | por-asset — filtrar CC0 [verificar termos por som] | Procedência sempre |
| FMOD / Wwise | **REJEITADO** | — | proprietários/recorrentes | Violam PR9 e o orçamento; AudioStreamInteractive nativo cobre (ENGINE_API.md) |

## 6. Economia e balanceamento

| Ferramenta | Estado | Gate | Licença/termos | Observação |
|---|---|---|---|---|
| Planilha (LibreOffice/Sheets) ou script Python para a curva de XP | **CONFIRMED** (abordagem) | Antes de fechar SKILL_TREE_DESIGN §8 | própria | 53 pontos/nível 54/XP×2/preços precisam de MODELO, não de chute |
| Simulação Python do orçamento (Crunchies por reino × preços × perda de 5%) | PROPOSED — prioridade alta | Com o modelo acima | própria | 1000 execuções mostram se a economia trava ou fica trivial |
| Machinations.io | PROPOSED — opcional | Só para visualizar laços de feedback | plano gratuito limitado [verificar limites] | Descartável |
| Dados de balanceamento em .tres/CSV | **CONFIRMED** — já é regra | — | própria | PROJECT_RULES §4.4; nada de valores em script |

## 7. Narrativa e diálogo

| Ferramenta | Estado | Gate | Licença/termos | Observação |
|---|---|---|---|---|
| DialogueSequence atual | **CONFIRMED** — manter | — | própria | PD-01/PR20 BLOCKED seguem valendo |
| Ink (inkle) | PROPOSED | SOMENTE se ramificação virar necessidade (PD-01 — gatilhos, merge G61) | **MIT [verificado 27/11/2026]** (inkle/ink) | **Cuidado:** godot-ink (paulloz) usa runtime C# → MESMO bloqueio do Yarn (build .NET); via viável GDScript-only = **inkgd** (ephread), sem release oficial — reavaliar então |
| LanguageTool | PROPOSED | Revisão de diálogos/narração | gratuito, pt-BR | Uso pontual, não integração |
| Obsidian | PROPOSED | Visualizador dos docs (busca/backlinks) | gratuito para uso pessoal | Navegar o corpus de IDs sem gastar tokens de agente |

## 8. QA e playtest

| Ferramenta | Estado | Gate | Licença/termos | Observação |
|---|---|---|---|---|
| OBS Studio (gravar playtest) | **CONFIRMED** (prática do criador) | — | GPL-2 | Rever leitura de telegraph |
| Formulário de playtest por caso do gate de combate (TEST_PLAN §4.1 — nota 1–5 por sensação) | **AÇÃO DO CRIADOR** | Próximo playtest | própria | O agente pode gerar o formulário quando pedido |
| Golden image (regressão visual com Pillow) | PROPOSED | Depois do input replay | MIT (Pillow) | Comparar capturas do live_validation |

## 9. Economia de tokens de agente

| Prática | Estado | Observação |
|---|---|---|
| Docs enxutos + INDEX + canon resumido | **FEITO (G54)** | O maior ganho já realizado |
| rg/fd/jq antes de ler inteiro | **CONFIRMED** | PROJECT_RULES §3.1.1 |
| Diffs/str_replace, nunca arquivos completos | **CONFIRMED** | Prática padrão do agente |
| Relatório curto para tarefas pequenas | **FEITO (G55)** | PROJECT_RULES §14.1 |
| Roteamento de modelos (barato p/ mecânica, forte p/ arquitetura) | **AÇÃO DO CRIADOR** | Configuração do harness de cada sessão |
| GLM_HANDOFF.md curto | **CONFIRMED** | Não virar diário |
| Medidor de consumo (ex.: ccusage) | **AÇÃO DO CRIADOR** | Depende do harness [verificar disponibilidade] |
| Ler por intervalo de linhas | **CONFIRMED** | §3.1.1 |

## 10. Backup e propriedade intelectual — **AÇÃO DO CRIADOR**

Originais insubstituíveis possivelmente fora do Git: **specs HTML, concept
art, músicas, desenhos do Sabu, arquivos de proveniência (PD-30)**.
Checklist 3-2-1:

1. **3 cópias:** o repo Git + disco externo + nuvem.
2. **2 mídias:** local (outro disco) + uma remota.
3. **1 offsite:** nuvem (OneDrive/Google Drive no plano gratuito) ou Syncthing
   para um segundo dispositivo — termos a conferir no plano escolhido.
4. Prioridade imediata: os MP3s originais do criador e os desenhos à mão
   (PD-31) — se a pasta temporária foi apagada, a única cópia pode estar no
   Downloads.

## 11. Descartados (não adotar sem nova decisão do criador)

| Item | Motivo |
|---|---|
| FMOD, Wwise, Substance, Aseprite (pago), serviços recorrentes | Violam o orçamento R$ 0,00 e/ou a simplicidade (PR9) |
| Geração de assets por IA | P1/Q20 deprecaram o fluxo; risco de licença e de consistência de estilo (G39) |
| GUT, gdUnit4, Phantom Camera, Dialogic | Decisões tomadas (ADR-007 harness nativo, câmera própria, DialogueSequence); reabrir só com problema concreto |
| Notion, Jira, Linear | O sistema PD no repositório cumpre o papel; segundo rastreador = divergência |
| MCPs de Godot da comunidade | Qualidade variável; ampliam a superfície de ação num projeto com regras estritas — avaliar caso a caso |
