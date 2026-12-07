# Adventure Kitty — UI/UX

> **Projeto:** Adventure Kitty
> **Documento:** UI/UX
> **Versão:** 1.5 (spec de sprites incorporada — Fusão 5c do plano de docs, 04/12/2026; ex-SPRITE_INTEGRATION_SPEC.md na tag `docs-pre-cleanup` e no git log)
> **Última atualização:** 04/12/2026
> **Status:** Requisitos confirmados + layouts indefinidos
> **Referências:** GDD.md, LEVEL_DESIGN.md, CONTROLS_AND_ACCESSIBILITY.md, ART_BIBLE.md, DECISIONS.md (D1–D13)

---

# 1. Objetivo

Este documento define os requisitos de interface de Adventure Kitty. Os layouts definitivos ainda não foram definidos; da identidade visual da UI, a tipografia já está definida (D12, seção 2.2) — molduras e cores permanecem OPEN.

# 2. Princípios

**Status: CONFIRMED**

- A interface deve possuir a mesma identidade visual do jogo.
- Legibilidade e hierarquia clara de informação.
- A interface não deve ocupar espaço desnecessário nem prejudicar a leitura dos combates.
- Feedback claro para ações importantes; confirmação para ações irreversíveis (ex.: compras, sobrescrever save).
- Suporte a teclado e controles com navegação consistente.
- Evitar poluição visual desnecessária.

## 2.1. Resolução e adaptação de telas (D7 — CONFIRMED)

- Resolução **nativa do monitor** com `aspect = expand`, adaptando a interface às diferentes proporções de tela; a estratégia fixa 640×360 com escala inteira é abandonada (atualiza G14/PR5).
- Usar anchors, containers e margens adequados; adaptar a HUD e as telas às diferentes áreas disponíveis.
- Evitar cortes, sobreposições e posições absolutas inadequadas.
- A decisão não determina sozinha os demais parâmetros de renderização — nenhuma configuração adicional de viewport/stretch está aprovada além do registrado aqui.

## 2.2. Tipografia (D12 — CONFIRMED)

- **Cinzel:** logotipo Adventure Kitty, títulos e cabeçalhos das telas.
- **Nunito Sans:** menus, botões, diálogos, HUD, descrições e demais textos funcionais.
- Configuração **centralizada no Theme** do Godot; preservar a distinção entre hierarquia visual e legibilidade.
- Os problemas de carregamento e peso da Nunito Sans identificados pela auditoria (AK-040/AK-110) são **ponto de validação técnica**, não uma nova decisão tipográfica.

# 3. Telas previstas

**Status: CONFIRMED — necessidade; layouts OPEN**

| Tela | Função |
|---|---|
| Splash | Identidade do jogo / estúdio |
| Menu principal | Novo jogo, continuar, configurações |
| Tutorial de combate | Carrossel de pop-ups com o retrato do Sabu ao lado (G35 — abre ao pegar a Espada Comum na mata); **avança com F (tecla de interação, G46) e pula com ESC** — a dica fica **dentro do card** ("F avançar - ESC pular", fonte menor); pausa o jogo; textos provisórios (DIA-04) — recriado na fundação 3D em 15/11/2026 (`tutorial_carousel.gd`); retrato 2× vazando pela borda esquerda e alternando entre os 2 quadros em ritmo lento (06/12/2026) |
| Seleção de save | **Réplica do `newGame.html` do criador (G45 — 21/11/2026):** card de título "Selecionar Jogo" + subtítulo; **três slots sempre empilhados verticalmente** (D8) com número em caixa e **seleção por destaque** (borda/barra/fundo laranja + status "Selecionado"; não selecionado = "Vazio"/"Salvo"/"Corrompido" — corrompido não carrega, AK-033, sobrescrita mediante confirmação, D11); ações "‹ Voltar" / "Iniciar Jornada" (primária laranja; "Carregar" em LOAD/MANAGE); confirmação com bloqueador de tela inteira (AK-144) |
| HUD | Informação em jogo — inclui o **banner de OBJETIVO** (G46): no topo da tela, painel escuro com "OBJETIVO" em Cinzel + texto em Nunito; aparece com fade ao ganhar um objetivo e some após 2 s (ex.: "OBJETIVO: Encontre uma espada" ao sair da casa de Sabu). **Sem minimapa no HUD (G47)** — o mapa vive só no inventário |
| Equipamentos | Gerenciamento de equipamentos |
| Mapa | Visualização de áreas, exploração, fast travel |
| Log de missões | Objetivos e progresso |
| Diálogo | Conversas com NPCs e eventos |
| Pausa | **Réplica do `pause.html` do criador (G46 — 21/11/2026):** painel escuro "Pausado" (Cinzel) + "A jornada está em espera"; **Retomar** (primária laranja), **Configurações** (overlay AK-141), separador e **Salvar e sair** (persiste e volta ao menu — G30); dica "ESC · Voltar ao jogo"; sem rótulo de slot; a música da região segue tocando **abafada** enquanto a pausa está aberta; o Resumo continua acessível via Tab (G29) |
| Resumo do jogador | Vida, XP, tempo de jogo, progresso, itens e abates — aberto via Tab/pausa (G29) |
| Inventário | **Réplica do `inventario.html` do criador (G46 — 21/11/2026):** painel escuro com **abas Itens / Mapa** (sublinhado laranja); aba Itens = grade de 5 colunas + painel de detalhes (ícone, nome, tipo, descrição, quantidade); aba **Mapa = a CARTA ILUSTRADA do `map.html` (G47)** — arte SVG importada (`map_kirigakure.svg`): oceano, ilha com floresta/montanhas/vila/torii/caminhos, selo "ZEPHYROS · CARTA ILUSTRADA", bússola e cartucho "KIRIGAKURE"; o pergaminho `ui_map_locked` e o minimapa do HUD foram REMOVIDOS; **música abafada com o inventário aberto** (G47, como na pausa); abre via **E** (G46; gamepad Y — D6) e pausa o jogo. **Atualização (G59, 28/11/2026):** sem títulos internos duplicados nas abas (o nome está na ABA); o nome do reino ("Domínio de Kirigakure") fica CENTRALIZADO na aba Mapa; o marcador ilustrativo sem posição canônica saiu do SVG. **Sistema de mapas (G59):** mapa POR REINO — comprado (G28/GDD 11.4; Kirigakure único liberado), reino sem mapa = névoa que impede leitura/zoom/seleção; marcadores de baú/miniboss SEMPRE visíveis desde a posse (check AO LADO do ícone quando concluídos), marcador de Neko (posição/orientação reais) e pontos de descanso descobertos (G25); % de exploração do reino visível sem cobrir o mapa (fórmula GDD 11.5 emendada); **C** (`map_toggle_scope`) alterna reino ↔ Zephyros e volta ao último reino; mapa-base real capturado da geometria da cena (Fase 2) substitui a ilustração |
| Configurações | **Réplica exata do `settings.html` do criador (G44 — 21/11/2026):** cards independentes (lateral Vídeo/Áudio/Controle, título Cinzel, conteúdo com rolagem), select de Resolução com Automática, toggle de Tela Cheia, sliders laranja, "Configuração Padrão" por aba e páginas de ligações por dispositivo (chips display-only) — aplicação e persistência imediatas (`settings.cfg` via GameSettings) |
| Game over | **Tela de Fim de Jogo** (spec 10/11/2026): overlay escuro animado, texto "Fim de Jogo" centralizado em Cinzel, áudio de game over; dissolve ao renascer — substitui o antigo texto "Neko caiu..." |
| Baú | Sem janela convencional: interação E → animação da tampa → animação de obtenção do item sobre Neko → item no inventário (fluxo inspirado em Zelda) |
| Árvore de habilidades | **Acessível somente em pontos de descanso (R1/G25); não faz parte do inventário.** Interface: menu superior com três guias (ref. Sekiro — imagem enviada pelo criador); estados bloqueada/disponível/adquirida; spec em SKILL_TREE_DESIGN.md (D20) |
| Banco de descanso | **Menu do banco** (G36): sentar → Descansar (G25: vida + auto-save) / Árvore de habilidades (visualizador D20) / Sair; pergaminho do diálogo; pausa o jogo |
| Dica de tutorial | Aviso não obrigatório no canto superior (pergaminho; fecha com E) — ex.: dica do banco pós-tutorial (G36) |

# 4. HUD

**Status: CONFIRMED — elementos; layout OPEN**

Elementos principais:

- **Indicador de nível (G65, 06/12/2026)** no canto superior esquerdo: círculo âmbar `#FFCA52`→`#F59E0B`→`#D97706` (gradiente radial) com borda `#92400E`, anel externo discreto, sombra projetada, brilho superior interno, silhueta de gato preta e número do nível branco (Nunito 900, 18 px) — fiel ao HTML de referência do criador; lê `Player3D.level` diretamente (sem estado duplicado) e pulsa (escala+brilho, ~0,35 s) a cada mudança de nível; o som de level-up usa o baú (`chest_open.mp3`). O **diâmetro é proporcional à altura entre o topo dos corações e a base dos Crunchies** (≈85% desse espaço, centralizado verticalmente, sem ultrapassar os limites).
- Vida de Neko representada em **corações com metades** (O5) — sprites do criador (`ui_heart_full/half/empty.png`), à **direita do indicador de nível, na metade superior** (crescem para a direita conforme o máximo de vida aumenta; spec: seção 12).
- **Minimapa** no canto inferior esquerdo (`ui_map_locked.png`, pergaminho-base),
  alternável com M/dpad↑ (D6) — conteúdo descoberto conforme G28. **A primeira
  interação com o banco de descanso desbloqueia a vista 2D de topo** (G36):
  pontos dos marcos + ponto laranja = Neko sobre o pergaminho.
- **Sem hotbars na HUD** (07/12/2026): a hotbar principal (espada) foi removida (G65, 06/12/2026) — a espada é visível no modelo de Neko; a hotbar secundária (arco) também está fora da tela por enquanto (PD-52) — Neko ainda não recebeu arco, não faz sentido exibir. O inventário ganhará um seletor de equipados (spec pendente do criador — PD-54).
- Barra de postura de Neko (sob o bloco círculo+corações).
- **Crunchies** (D14) à direita do círculo, na metade inferior (06/12/2026): ícone + número, **sem fundo escuro**; a cada coleta (baús e inimigos), um "+N" flutuante aparece abaixo do contador por 1,5 s com alfa reduzido.
- Indicador de Crunchies com ícone **do criador** (`ui_crunchies_icon.png` — D14/A3, 512×512, `currency_crunchie_bite.png`), junto à quantidade **à direita do círculo de nível, metade inferior** (06/12/2026), sem fundo; consistente em todas as telas que exibem Crunchies; economia inalterada (G23). (O36 resolvido — o criador entregou o ícone; PD-51 resolvida em 07/12/2026.)
- **Pílulas medicinais** abaixo dos Crunchies (mesmo alinhamento à direita, 07/12/2026): ícone `pill_placeholder.png` (512×512, `item_healing_potion.png`) + cargas restantes.
- Barra de postura de inimigos/chefes durante confrontos (formato a definir).
- **Banner de item encontrado** (G35): nome do item em destaque no topo (Cinzel) com fade — ex.: "Espada Comum Encontrada".
- Informações contextuais de combate (ex.: feedback de parry perfeito).
- Dicas de interação (interagir, comprar, conversar).

O parry perfeito deve ter reconhecimento visual imediato, coerente com o feedback sonoro.

# 5. Interface do mapa

**Status: CONFIRMED — regras; layout OPEN**

Regras confirmadas (LEVEL_DESIGN.md):

1. Áreas sem mapa comprado não são exibidas.
2. A compra do mapa libera a visualização da área correspondente.
3. O mapa exibe porcentagem de exploração, quando solicitado.
4. Deve permitir identificar: áreas conhecidas, áreas exploradas, pontos de interesse e pontos de fast travel.

**PROPOSED:** diferenciação visual entre área conhecida, área explorada, área desconhecida, pontos de interesse, pontos de viagem rápida e objetivos relevantes.

# 6. Interface de inventário e equipamentos

**Status: CONFIRMED — requisitos; layout OPEN**

- Uma entrada por tipo de item, com quantidade acumulada.
- Organização por categorias ou sistema equivalente com navegação eficiente.
- Gerenciamento de equipamentos com efeitos visíveis.
- Descrição dos itens acessível.

# 7. Interface de lojas

**Status: CONFIRMED — requisitos**

- Consulta de produtos e preços.
- Crunchies disponível sempre visível.
- Compra com feedback claro; evitar compras acidentais.
- Itens vendáveis podem ser vendidos ao mercador (permissão definida por item).

# 8. Diálogos

**Status: CONFIRMED — requisitos**

- Apresentação clara de falantes e texto.
- Avanço controlado pelo jogador; opção de acelerar/saltar onde apropriado.
- Legendas conforme CONTROLS_AND_ACCESSIBILITY.md (Parte II).
- Não interromper o controle de Neko além do necessário para a cena.

# 9. Configurações

**Status: CONFIRMED — réplica exata do `settings.html` do criador (G44, 21/11/2026)**

- **Layout:** cards independentes — barra lateral (Vídeo / Áudio / Controle + "← Voltar" centralizado), card de título "Configurações" (Cinzel, branco) e card de conteúdo com rolagem vertical. Sem assets de madeira (todo controle em StyleBoxFlat); escala = HTML px ÷ 2 (base 640×360).
- **Vídeo:** Resolução — select com **Automática** (usa a resolução atual do monitor) + 1920×1080, 1680×1050, 1600×900, 1366×768, 1280×720; Tela Cheia — **toggle switch** (trilha cinza→laranja). "Configuração Padrão" da aba restaura Automática + tela cheia LIGADA (defaults do HTML).
- **Áudio:** Volume Principal / Música / Efeitos Sonoros — sliders com acento laranja + rótulo "100%"; "Configuração Padrão" restaura 100% nos três (bus Ambience aguarda conteúdo — AK-080 parcial).
- **Controle:** cartões **Teclado / Mouse** e **Controle** ("Configurar →") abrem páginas de ligações por dispositivo — **cada ligação é um chip CLICÁVEL** (G46 — PD-21 resolvida): clicar e pressionar a nova tecla/botão remapeia em tempo real (persistem em `settings.cfg`; as dicas do jogo, tipo "F para interagir", acompanham; mouse conta na página de teclado; Esc cancela a captura); "Configuração Padrão" da página restaura os defaults; conflitos não são tratados. "← Voltar para Controle" retorna.
- Aplicação e persistência imediatas (`settings.cfg` via GameSettings), sem aviso de salvamento.
- Remapeamento de controles, quando viável (CONTROLS_AND_ACCESSIBILITY.md, Parte II).
- Opções de acessibilidade listadas em CONTROLS_AND_ACCESSIBILITY.md (Parte II).

# 10. Em aberto

**Status: OPEN**

- Layouts e wireframes de todas as telas.
- Identidade visual da UI (molduras e cores — as fontes foram definidas em D12, seção 2.2).
- Formato da barra de postura de chefes.
- Fluxo de game over → checkpoint.
- Animações de transição entre telas.

# 11. Regras de manutenção

1. Protótipos de tela devem ser validados contra os princípios da seção 2.
2. A UI do protótipo técnico é funcional/placeholder e não define o layout final.
3. Nenhum layout definitivo deve ser implementado sem validação visual.

---

# 12. Especificação de integração dos sprites de interface (ex-SPRITE_INTEGRATION_SPEC.md — incorporada na Fusão 5c do plano de docs, 04/12/2026)

> Revisão 04/12/2026 registrada no ASSET_REGISTRY §2.0.2: os corações foram substituídos por
> pixel art nova do criador (mesmos caminhos, 32×32) e acrescentado `ui_heart_crack.png`
> (transição de dano animada — `HeartSlot`/`HeartsRow` em `scripts/ui3d/`).
> **Projeto:** Adventure Kitty
> **Documento:** Registro de integração dos sprites de UI do criador (LibreSprite, pixel art)
> **Versão:** 1.1
> **Última atualização:** 15/11/2026
> **Status:** Integrado e validado (ver fonte: pedido do criador de 10/11/2026)

## 12.1. Inspeção verificada (10/11/2026)

Todos os arquivos existem em `assets/sprites/`, RGBA 8-bit, com as dimensões
da especificação e margem transparente de 1 px confirmada nas bordas
(sonda: alpha das bordas = 0; folha de contato em `build/captures/audit/sprites_spec_sheet.png`).
A meia-vida (`ui_heart_half.png`) tem a **metade esquerda preenchida**, como especificado.

## 12.2. Registro por sprite

| Arquivo | Dimensões | Uso | Local | Estado |
|---|---|---|---|---|
| `ui_hotbar_primary.png` | 96×96 | Moldura do equipamento principal (espada) | ~~HUD canto superior direito~~ — **REMOVIDA da HUD (06/12/2026 — G65; hotbar principal excluída; asset permanece no disco)** | **Integrado/validado** (sem uso na HUD) |
| `ui_hotbar_secondary.png` | 80×80 | Moldura do equipamento secundário (arco), canto superior direito | HUD canto superior direito | **Integrado/validado** |
| `item_sword.png` | 64×64 | Ícone independente da espada dentro da moldura principal | — (moldura principal removida da HUD em G65); inventário (futuro, por item) | **Integrado** (sem sistema de troca de equipamento — o ícone é estático até lá) |
| `item_bow.png` | 64×64 | Ícone independente do arco dentro da moldura secundária | HUD | **Integrado** (idem — G20 confirma o arco como ferramenta à distância futura) |
| `ui_heart_full.png` | 32×32 | Coração cheio (2 meios de vida) | HUD — à direita do círculo de nível, metade superior | **Integrado/validado** |
| `ui_heart_half.png` | 32×32 | Coração meio (metade esquerda preenchida, direita cinza) | HUD — idem | **Integrado/validado** |
| `ui_heart_empty.png` | 32×32 | Coração vazio (paleta cinza) | HUD — idem | **Integrado/validado** |
| `ui_crunchies_icon.png` | 32×32 | Ícone da moeda **Crunchies** (peixe — D14; substitui o antigo Kibble.png) | HUD — à direita do círculo de nível, metade inferior, sem fundo (06/12/2026) | **Integrado/validado** — **substituição por ícone de alta qualidade pendente (PD-51)** |
| `ui_dialog_background.png` | 1090×330 | Fundo pergaminho do DialogueBox e da barra de narração da cutscene — textura esticada proporcionalmente ao painel (9-slice deformava os furos do desenho), texto em tinta escura (0.24,0.12,0.06) sobre o pergaminho. **OFICIAL para o tutorial (06/12/2026)**; o banco de descanso receberá fundo próprio no futuro (PD-55) | Caixa de diálogo (casa/NPCs); Barra do Cronista; Tutorial; Banco de descanso (até a substituição) | **Integrado** (15/11/2026 — entrega do criador; proveniência a confirmar — PD-30) |

### 12.2.1. `ui_map_locked.png` — integrado como minimapa (10/11/2026) **(G49: o minimapa do HUD foi removido; o asset permanece como base da carta ilustrada no inventário)**

512×512, pergaminho-base com cantos ornamentados (conteúdo bloqueado —
G28). Exibido como **minimapa** no canto inferior esquerdo da HUD em
128×128 (escala uniforme 4:1, NEAREST), alternável com M/dpad↑
(`open_map`). Os marcadores de áreas descobertas serão desenhados sobre
o pergaminho quando o sistema de mapa existir.
`Kibble.png` (48×48) — **REMOVIDO (17/11/2026 — lixo não utilizado)** (substituído por
`ui_crunchies_icon.png`); mantido como histórico do criador.

## 12.3. Regras de integração aplicadas

- Molduras e ícones são elementos independentes (HUD: `Frame` + `ItemIcon`;
  inventário: uma instância da moldura por slot).
- Nenhum sprite foi redesenhado, recortado ou deformado; exibição com
  **escala uniforme 0,5** (96→48, 32→16) e filtro **NEAREST** (pixel art).
- Margens transparentes de 1 px respeitadas pelo layout.
- Corações dinâmicos: cálculo a partir de vida atual/máxima reais
  (cheio/meio/vazio por coração), sem quantidade fixa.
- Crunchies: número dinâmico (Nunito Sans/Theme), nunca incorporado à
  imagem; economia inalterada (moeda = XP × 2, −5% na morte — D14/G23).
- Barras de postura: **implementadas na G41 com sprites gerados pelo agente (PD-04)**

## 12.4. Limitações e pendências

- Troca de equipamento não existe ainda: os ícones da espada/arco são os
  dois equipamentos confirmados (G1/G20) exibidos de forma estática até o
  sistema de equipamento ser implementado.
- Ícones de inventário por item (usar `item_sword`/`item_bow` dentro dos
  slots) entraram quando houver itens concedidos pelo gameplay.
