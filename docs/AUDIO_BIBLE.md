# Adventure Kitty — Audio Bible

> **Projeto:** Adventure Kitty
> **Documento:** Audio Bible
> **Versão:** 1.1
> **Última atualização:** 15/11/2026
> **Status:** Requisitos confirmados + direção musical CONFIRMED (G33) + pipeline Q21/Q22
> **Referências:** GDD.md, TECHNICAL_DESIGN.md, ASSET_REGISTRY.md

---

# 1. Objetivo

Este documento define a direção sonora de Adventure Kitty. A identidade musical detalhada ainda não foi definida; este documento registra os requisitos de sistema e as prioridades confirmadas.

# 2. Requisitos confirmados

**Status: CONFIRMED**

- O áudio deve apoiar uma aventura de fantasia com personalidade própria.
- Cada reino deve possuir identidade sonora coerente com sua ambientação.
- Os efeitos de **parry** e **parry perfeito** são especialmente importantes: devem transmitir precisão e satisfação, e o parry perfeito deve possuir identidade sonora facilmente reconhecível.
- O combate deve possuir efeitos distintos para: ataque, impacto, bloqueio, parry, parry perfeito, quebra de postura, dano recebido e morte.
- O sistema de áudio deve suportar canais separados de volume: **Master, Music, SFX e Ambience**.
- O orçamento de áudio é R$ 0,00: priorizar ferramentas gratuitas e recursos com licença compatível com o escopo (N34, 03/12/2026: jogo público e gratuito — sem exigência comercial).
- Não utilizar músicas ou efeitos protegidos como assets de produção.
- Manter registro de origem e licença de todo áudio de terceiros em ASSET_REGISTRY.md e THIRD_PARTY_LICENSES.md.

# 3. Estrutura de categorias

**Status: CONFIRMED — sistema; conteúdo OPEN**

| Categoria | Conteúdo previsto |
|---|---|
| Música | Tema principal, temas de reinos, exploração, combate, chefes, menus, momentos narrativos |
| Ambiência | Sons naturais e ambientais por região |
| SFX de combate | Ataques, impactos, bloqueio, parry, parry perfeito, quebra de postura, dano, morte |
| SFX de mundo | Inimigos, NPCs, ambiente interativo, coleta |
| SFX de interface | Menus, confirmação, erro, notificações |
| Áudio de chefes | ~~Vocais/assinaturas próprias~~ **NÃO haverá vocais (PD-39 resolvida 21/11/2026 — o criador: 'por enquanto não quero nada'; D17 reforçado: vocalizações não verbais = SFX, sem fala)** |

# 4. Em aberto

**Status: CONFIRMED (G33, 07/11/2026) — orquestral + acústica + elementos culturais dos reinos; trilha dinâmica; composição própria pelo criador (Q21), com cadeia gratuita: DAW + bibliotecas orquestrais gratuitas (licença comercial verificada — verificação dos termos oficiais dos candidatos pendente: BBCSO Discover/Spitfire LABS/VSCO CE; DAWs candidatas: Cakewalk/LMMS)** *(a direção está confirmada; os itens abaixo são o que permanece em aberto)*

- Direção musical (instrumentação, gêneros, referências sonoras).
- Método de produção (composição própria, ferramentas, contratação).
- Temas por reino.
- Tema principal.
- Vozes ou vocalizações de personagens.
- Regras de transição e crossfade entre trilhas.
- Concorrência de sons e prioridades de mixagem.

# 5. Sistema técnico

**Status: CONFIRMED — requisitos; implementação segue TECHNICAL_DESIGN.md**

- Buses de áudio separados com controle independente de volume (Master, Music, SFX, Ambience).
- Opção de mutar canais individualmente.
- Efeitos sonoros de combate responsivos (latência mínima entre input e som).
- Prevenção de clipping e consistência de volume entre efeitos.
- Considerar transições musicais coerentes com o estado do jogo (exploração → combate → chefe).

# 6. Placeholders do protótipo

**Status: CONFIRMED — política**

O protótipo técnico utiliza efeitos sonoros sintéticos gerados programaticamente (WAVs simples, sem origem externa). Eles servem apenas para validar feedback de combate e não representam a identidade sonora final. Todos estão registrados em ASSET_REGISTRY.md.

# 7. Ferramentas candidatas

**Status: PROPOSED — todas gratuitas**

- Audacity: edição e conversão de áudio.
- ~~FamiStudio: trilhas em estilo chiptune~~ (incompatível com a direção G33 — orquestral; registrado como histórico)
- Ferramentas nativas da Godot para buses e mixagem.

# 8. Regras de manutenção

1. Nenhum asset de áudio entra no projeto sem registro de proveniência.
2. A identidade sonora do parry perfeito deve ser preservada em qualquer produção futura de áudio.
3. Definições musicais por reino devem acompanhar o desenvolvimento de cada reino em KINGDOMS.md.


# Pipeline de SFX e eventos (10/11/2026 — D15/spec do criador)

**Fontes autorizadas:** Bfxr (síntese procedural de efeitos simples — pulo,
coletas, feedbacks curtos; **verificado 11/11/2026: open-source (bfxr2, sem Flash), exporta WAV (compatível com o pipeline), a página não declara termos sobre os sons criados — tratá-los como obra do autor do projeto**), Pixabay e FreeGameAssets (bibliotecas de
consulta e obtenção). A trilha musical segue G33 (composição própria,
com referências/materiais de jogos antigos — ex. Zelda — permitidos por
D15, com origem registrada; ausência de comercialização não autoriza
direitos autorais automaticamente).

**Q21 (12/11/2026) — cadeia de produção musical:** o criador será o compositor
(G33 mantido). Cadeia **inteiramente gratuita** a definir: DAW (candidatos:
Cakewalk by BandLab, LMMS) + bibliotecas orquestrais gratuitas (candidatos:
BBC Symphony Orchestra Discover, Spitfire LABS, VSCO Community Edition) +
plugins/formatos de exportação compatíveis com a Godot (WAV/OGG).
**Critério de licença mantido conservador (Q21): licença comercial verificada
por biblioteca — a verificação oficial dos termos de cada candidato está
PENDENTE (próxima rodada); não relaxar (N34, 03/12/2026: jogo público e gratuito, sem exigência comercial).**
G33 não proíbe bibliotecas — a decisão atual é incorporá-las ao pipeline.

**Eventos integrados (arquivos em `assets/audio/sfx/events/`, tocados via
`EventSfx`):**

| Evento | Arquivo | Momento |
|---|---|---|
| Início de jogo | `game_start.mp3` | Ao abrir um save OU criar um novo save e entrar no mundo (nunca no executável/menu) |
| Fim de Jogo | `game_over.mp3` | Na morte de Neko, com a apresentação animada da tela de Fim de Jogo |
| Abertura de baú | `chest_open.mp3` | Interação E com o baú (animação da tampa + obtenção do item — sem janela de baú) |

Origem dos três arquivos: fornecidos pelo criador (`assets/temporario/sons/`,
mantidos como backup). Formato MP3; durações 2,88/3,08/3,29 s.

**Música integrada (15/11/2026):**

| Evento | Arquivo | Momento |
|---|---|---|
| Tema do menu principal | `assets/audio/music/main_menu_theme.mp3` | **NOVO tema do criador (18/11/2026 — "Tela inicial.mp3", 2:24; substitui o anterior, removido)** — loop toca a faixa INTEIRA; entra zerado com fade-in de 1,8 s até −8 dB (G40); encerra ao entrar no mundo (novo jogo OU continuar) ou ao sair do jogo — a troca de cena libera o nó de áudio, sem stop manual |
| Música da cutscene | `assets/audio/music/cutscene.mp3` | **G51 (22/11/2026):** toca durante TODA a cutscene de abertura (RegionMusic, −8 dB, fade-out no _finish); os SFX da cutscene foram REMOVIDOS |

Origem: fornecido pelo criador — proveniência original a confirmar (PD-30). Reprodução no bus **Music** (AK-080 resolvido parcialmente em 21/11/2026: buses Music/SFX criados por `GameSettings`; bus Ambience aguarda conteúdo).

**Música por região (16/11/2026):**

| Evento | Arquivo | Momento |
|---|---|---|
| Tema de Kirigakure | `assets/audio/music/japanese.mp3` | No mundo de Kirigakure E na casa de Sabu (G36). **Ciclo (G43 — criador, 21/11/2026):** a faixa toca POR INTEIRO (sem loop contínuo), com cooldown de 30 s em silêncio antes de recomeçar com fade-in; em **−12 dB** (G51 — volume normalizado); no bus **Music**. Com o jogo pausado, a música segue tocando **abafada** (dip de volume + passe-baixa no bus Music via `GameSettings.set_music_muffled`). A troca de cena reinicia a faixa — sem gestor de música global enquanto PR9 veta autoloads além do SaveManager |

Origem: fornecido pelo criador — proveniência original a confirmar (PD-30). Reprodução no bus **Music**. **Fades (criador, 16/11/2026):** as faixas de região usam `RegionMusic` — fade-in suave ao começar e fade-out antes de qualquer troca de cena (sem cortes secos). **Ciclo por faixa inteira (G43, 21/11/2026):** `loop = false`; ao terminar, fade-out natural + cooldown de 30 s + recomeço — o tema não cola em loop contínuo.
